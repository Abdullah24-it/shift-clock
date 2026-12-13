import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../../core/format/time_format.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/date_time_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../admin/presentation/admin_providers.dart';
import '../data/shift_repository.dart';
import '../domain/attention_rules.dart';
import '../domain/shift_calculator.dart';
import '../domain/shift_validator.dart';
import '../domain/shift_with_breaks.dart';
import 'attendance_texts.dart';

/// Edit an existing shift ([shiftId]) or add a missing one.
/// Every save needs a reason and is written to the edit log.
class ShiftEditorScreen extends ConsumerStatefulWidget {
  const ShiftEditorScreen({super.key, this.shiftId, this.workerId});

  final int? shiftId;

  /// Preselected worker for a new shift.
  final int? workerId;

  static Route<bool> route({int? shiftId, int? workerId}) => MaterialPageRoute(
    builder: (_) => ShiftEditorScreen(shiftId: shiftId, workerId: workerId),
  );

  @override
  ConsumerState<ShiftEditorScreen> createState() => _ShiftEditorScreenState();
}

class _BreakRow {
  _BreakRow(this.id, BreakEntry? entry)
    : start = DateTimeInput.of(entry?.breakStart),
      end = DateTimeInput.of(entry?.breakEnd),
      initialStart = entry?.breakStart,
      initialEnd = entry?.breakEnd;

  final int id; // widget key only
  final DateTime? initialStart;
  final DateTime? initialEnd;
  DateTimeInput start;
  DateTimeInput end;
}

class _ShiftEditorScreenState extends ConsumerState<ShiftEditorScreen> {
  bool _loading = true;
  ShiftWithBreaks? _original;
  int? _workerId;
  DateTimeInput _clockIn = const DateTimeInput.empty();
  DateTimeInput _clockOut = const DateTimeInput.empty();
  final _breaks = <_BreakRow>[];
  var _nextBreakId = 0;
  final _note = TextEditingController();
  final _reason = TextEditingController();
  List<String> _errors = const [];
  bool _saving = false;

  bool get _isNew => widget.shiftId == null;

  @override
  void initState() {
    super.initState();
    _workerId = widget.workerId;
    _load();
  }

  Future<void> _load() async {
    final id = widget.shiftId;
    if (id != null) {
      final s = await ref.read(shiftRepositoryProvider).byId(id);
      if (s != null) {
        _original = s;
        _workerId = s.shift.workerId;
        _clockIn = DateTimeInput.of(s.shift.clockIn);
        _clockOut = DateTimeInput.of(s.shift.clockOut);
        _note.text = s.shift.note ?? '';
        for (final b in s.breaks) {
          _breaks.add(_BreakRow(_nextBreakId++, b));
        }
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _note.dispose();
    _reason.dispose();
    super.dispose();
  }

  ShiftDraft? _draftOrErrors(AppLocalizations l) {
    final errors = <String>[];
    if (_workerId == null) errors.add(l.editorPickWorker);
    final clockIn = _clockIn.value;
    if (clockIn == null) errors.add(l.editorClockInRequired);
    final fields = [
      _clockOut,
      for (final b in _breaks) ...[b.start, b.end],
    ];
    if (fields.any((f) => f.isIncomplete)) errors.add(l.editorIncomplete);
    if (_breaks.any((b) => b.start.isEmpty && !b.end.isEmpty)) {
      errors.add(l.editorBreakNeedsStart);
    }
    if (errors.isNotEmpty) {
      setState(() => _errors = errors);
      return null;
    }
    final note = _note.text.trim();
    return ShiftDraft(
      clockIn: clockIn!,
      clockOut: _clockOut.value,
      breaks: [
        for (final b in _breaks)
          if (b.start.value != null) (start: b.start.value!, end: b.end.value),
      ],
      note: note.isEmpty ? null : note,
    );
  }

  bool _checkReason(AppLocalizations l) {
    if (_reason.text.trim().isNotEmpty) return true;
    setState(() => _errors = [l.editorReasonRequired]);
    return false;
  }

  Future<void> _run(Future<void> Function() action, String done) async {
    final l = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _errors = const [];
    });
    try {
      await action();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(done)));
      Navigator.of(context).pop(true);
    } on ShiftValidationException catch (e) {
      setState(
        () => _errors = [for (final x in e.errors) validationText(l, x)],
      );
    } catch (e) {
      setState(() => _errors = ['$e']);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final draft = _draftOrErrors(l);
    if (draft == null || !_checkReason(l)) return;
    final repo = ref.read(shiftRepositoryProvider);
    final reason = _reason.text;
    await _run(
      () => _isNew
          ? repo.addManualShift(_workerId!, draft, reason: reason)
          : repo.updateShift(widget.shiftId!, draft, reason: reason),
      l.editorSaved,
    );
  }

  Future<void> _acknowledge() async {
    final l = AppLocalizations.of(context);
    if (!_checkReason(l)) return;
    await _run(
      () => ref
          .read(shiftRepositoryProvider)
          .acknowledge(widget.shiftId!, reason: _reason.text),
      l.editorSaved,
    );
  }

  Future<void> _void() async {
    final l = AppLocalizations.of(context);
    if (!_checkReason(l)) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.editorVoidTitle),
        content: Text(l.editorVoidBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l.editorVoid),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _run(
      () => ref
          .read(shiftRepositoryProvider)
          .voidShift(widget.shiftId!, reason: _reason.text),
      l.editorVoided,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final workers = ref.watch(workersProvider).value ?? const [];
    final settings = ref.watch(settingsProvider).value;
    final now = ref.read(clockProvider).nowUtc();

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final original = _original;
    if (!_isNew && original == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l.editorNotFound)),
      );
    }

    final issues = original == null || settings == null
        ? const <AttentionIssue>[]
        : AttentionRules.evaluate(original, now: now, limits: settings.limits);
    final canAcknowledge = issues.any((i) => i.type.canAcknowledge);
    final workerName = workers
        .where((w) => w.id == _workerId)
        .map((w) => w.name)
        .firstOrNull;

    // Live preview of the result.
    final clockIn = _clockIn.value;
    final clockOut = _clockOut.value;
    final preview = clockIn != null && clockOut != null
        ? ShiftCalculator.calculate(
            clockIn: clockIn,
            clockOut: clockOut,
            breaks: [
              for (final b in _breaks)
                if (b.start.value != null)
                  (start: b.start.value!, end: b.end.value),
            ],
            roundingMinutes: settings?.roundingMinutes ?? 0,
          )
        : null;

    Widget dateTime(
      String label,
      DateTime? initial,
      ValueChanged<DateTimeInput> onChanged, {
      Key? key,
    }) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: DateTimeField(
        key: key,
        label: label,
        initial: initial,
        pickerStartDate: clockIn ?? now,
        chooseDateLabel: l.editorChooseDate,
        onChanged: (v) => setState(() => onChanged(v)),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isNew
              ? l.editorNewTitle
              : l.editorTitle(
                  workerName ?? '',
                  formatShortDate(original!.shift.clockIn, locale),
                ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (issues.isNotEmpty)
            Card(
              color: theme.colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final t in issues.map((i) => i.type).toSet())
                      Text(
                        '• ${issueText(l, t)}',
                        style: theme.textTheme.titleMedium,
                      ),
                    if (issues.any(
                      (i) => i.type == AttentionType.missingClockOut,
                    ))
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(l.editorEnterRealClockOut),
                      ),
                  ],
                ),
              ),
            ),
          if (original?.shift.isManuallyEdited ?? false)
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(label: Text(l.badgeEdited)),
            ),
          const SizedBox(height: 8),
          if (_isNew)
            DropdownButtonFormField<int>(
              initialValue: _workerId,
              decoration: InputDecoration(labelText: l.colWorker),
              items: [
                for (final w in workers.where((w) => w.isActive))
                  DropdownMenuItem(value: w.id, child: Text(w.name)),
              ],
              onChanged: (v) => setState(() => _workerId = v),
            ),
          dateTime(
            l.editorClockIn,
            original?.shift.clockIn,
            (v) => _clockIn = v,
            key: const Key('clockInField'),
          ),
          dateTime(
            l.editorClockOut,
            original?.shift.clockOut,
            (v) => _clockOut = v,
            key: const Key('clockOutField'),
          ),
          if (clockOut == null && _clockOut.isEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 140),
              child: Text(l.editorStillWorking),
            ),
          const SizedBox(height: 16),
          Text(l.editorBreaks, style: theme.textTheme.titleLarge),
          for (final b in _breaks)
            Card(
              key: ValueKey(b.id),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          dateTime(
                            l.editorBreakStart,
                            b.initialStart,
                            (v) => b.start = v,
                          ),
                          dateTime(
                            l.editorBreakEnd,
                            b.initialEnd,
                            (v) => b.end = v,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l.editorDeleteBreak,
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => setState(() => _breaks.remove(b)),
                    ),
                  ],
                ),
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.add),
              label: Text(l.editorAddBreak),
              onPressed: () =>
                  setState(() => _breaks.add(_BreakRow(_nextBreakId++, null))),
            ),
          ),
          if (preview != null) ...[
            const SizedBox(height: 8),
            Text(
              '${l.colTotal}: ${hoursText(preview.total)}   '
              '${l.colBreak}: ${hoursText(preview.breaks)}   '
              '${l.colPaid}: ${hoursText(preview.paid)}',
              style: theme.textTheme.titleMedium,
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            decoration: InputDecoration(
              labelText: l.editorNote,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('reasonField'),
            controller: _reason,
            decoration: InputDecoration(
              labelText: l.editorReason,
              helperText: l.editorReasonHelp,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          for (final e in _errors)
            Text(
              e,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              FilledButton.icon(
                key: const Key('saveShift'),
                icon: const Icon(Icons.save),
                label: Text(l.save),
                onPressed: _saving ? null : _save,
              ),
              if (canAcknowledge)
                OutlinedButton.icon(
                  icon: const Icon(Icons.verified_outlined),
                  label: Text(l.editorMarkCorrect),
                  onPressed: _saving ? null : _acknowledge,
                ),
              if (!_isNew)
                OutlinedButton.icon(
                  icon: const Icon(Icons.block),
                  label: Text(l.editorVoid),
                  onPressed: _saving ? null : _void,
                ),
            ],
          ),
          if (!_isNew) ...[
            const SizedBox(height: 32),
            _EditHistory(shiftId: widget.shiftId!),
          ],
        ],
      ),
    );
  }
}

class _EditHistory extends ConsumerWidget {
  const _EditHistory({required this.shiftId});

  final int shiftId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    String times(String? json) {
      if (json == null) return '—';
      final map = jsonDecode(json) as Map<String, dynamic>;
      String t(Object? iso) => iso == null
          ? '…'
          : formatDateTime(DateTime.parse(iso as String), locale);
      if (!map.containsKey('clockIn')) return '';
      final breaks = (map['breaks'] as List? ?? const [])
          .map((b) => '${t(b['start'])}–${t(b['end'])}')
          .join(', ');
      return '${t(map['clockIn'])} → ${t(map['clockOut'])}'
          '${breaks.isEmpty ? '' : ' (${l.editorBreaks}: $breaks)'}';
    }

    String action(String a) => switch (a) {
      'created' => l.logCreated,
      'updated' => l.logUpdated,
      'acknowledged' => l.logAcknowledged,
      'voided' => l.logVoided,
      _ => a,
    };

    return FutureBuilder<List<ShiftEditLog>>(
      future: ref.read(shiftRepositoryProvider).editLog(shiftId),
      builder: (context, snap) {
        final log = snap.data ?? const [];
        if (log.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.editorHistory,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            for (final e in log.reversed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${formatDateTime(e.editedAt, locale)} · '
                  '${action(e.action)} · ${e.reason}',
                ),
                subtitle: e.action == 'updated'
                    ? Text(
                        '${l.logBefore}: ${times(e.oldValues)}\n'
                        '${l.logAfter}: ${times(e.newValues)}',
                      )
                    : null,
              ),
          ],
        );
      },
    );
  }
}
