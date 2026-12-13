import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../../core/providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../admin/presentation/admin_providers.dart';
import '../data/worker_repository.dart';

/// Add, edit, (de)activate and delete workers. Only workers without any
/// recorded shifts can be deleted.
class WorkersScreen extends ConsumerWidget {
  const WorkersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final workers = ref.watch(workersProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text(l.navWorkers)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addWorker'),
        icon: const Icon(Icons.person_add),
        label: Text(l.workersAdd),
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => const WorkerFormDialog(),
        ),
      ),
      body: workers.isEmpty
          ? Center(child: Text(l.workersEmpty))
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: workers.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final w = workers[i];
                final rate = w.hourlyRateCents;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 4,
                  ),
                  leading: CircleAvatar(
                    child: Text(w.name.characters.first.toUpperCase()),
                  ),
                  title: Text(
                    w.name,
                    style: TextStyle(
                      fontSize: 20,
                      color: w.isActive ? null : Colors.grey,
                    ),
                  ),
                  subtitle: Text(
                    [
                      '${l.workersCode}: ${w.code}',
                      if (rate != null)
                        '€ ${formatEuro(rate)} / ${l.hourShort}',
                    ].join('   ·   '),
                  ),
                  trailing: w.isActive
                      ? null
                      : Chip(label: Text(l.workersInactive)),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => WorkerFormDialog(worker: w),
                  ),
                );
              },
            ),
    );
  }
}

String formatEuro(int cents) =>
    '${cents ~/ 100},${(cents % 100).toString().padLeft(2, '0')}';

/// "13,50" or "13.50" -> 1350. Empty -> null. Invalid -> -1.
int? parseEuroCents(String text) {
  final t = text.trim().replaceAll(',', '.');
  if (t.isEmpty) return null;
  final v = double.tryParse(t);
  if (v == null || v < 0) return -1;
  return (v * 100).round();
}

class WorkerFormDialog extends ConsumerStatefulWidget {
  const WorkerFormDialog({super.key, this.worker});

  final Worker? worker;

  @override
  ConsumerState<WorkerFormDialog> createState() => _WorkerFormDialogState();
}

class _WorkerFormDialogState extends ConsumerState<WorkerFormDialog> {
  late final _name = TextEditingController(text: widget.worker?.name);
  late final _code = TextEditingController(text: widget.worker?.code);
  late final _rate = TextEditingController(
    text: switch (widget.worker?.hourlyRateCents) {
      final c? => formatEuro(c),
      null => '',
    },
  );
  late bool _active = widget.worker?.isActive ?? true;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.worker == null) _generate();
  }

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _rate.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    final code = await ref.read(workerRepositoryProvider).generateUniqueCode();
    if (mounted) setState(() => _code.text = code);
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final rate = parseEuroCents(_rate.text);
    if (rate == -1) {
      setState(() => _error = l.workersRateInvalid);
      return;
    }
    setState(() => _saving = true);
    final repo = ref.read(workerRepositoryProvider);
    final w = widget.worker;
    try {
      if (w == null) {
        await repo.add(
          name: _name.text,
          code: _code.text.trim(),
          hourlyRateCents: rate,
        );
      } else {
        await repo.update(
          w.id,
          name: _name.text,
          code: _code.text.trim(),
          hourlyRateCents: rate,
        );
        if (_active != w.isActive) await repo.setActive(w.id, active: _active);
      }
      if (mounted) Navigator.of(context).pop();
    } on WorkerException catch (e) {
      setState(() {
        _saving = false;
        _error = switch (e.error) {
          WorkerError.emptyName => l.workersNameRequired,
          WorkerError.invalidCode => l.workersCodeInvalid,
          WorkerError.codeTaken => l.workersCodeTaken,
          WorkerError.notFound => l.editorNotFound,
          WorkerError.hasRecords => l.workersHasRecordsTitle(_name.text),
        };
      });
    }
  }

  Future<void> _delete(Worker w) async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(workerRepositoryProvider);
    final navigator = Navigator.of(context);
    if (await repo.hasShifts(w.id)) {
      if (!mounted) return;
      final deactivate = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l.workersHasRecordsTitle(w.name)),
          content: Text(l.workersHasRecordsBody(w.name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l.cancel),
            ),
            if (w.isActive)
              FilledButton(
                key: const Key('makeInactive'),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l.workersMakeInactive),
              ),
          ],
        ),
      );
      if (deactivate != true) return;
      await repo.setActive(w.id, active: false);
      navigator.pop();
      return;
    }
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.workersDeleteTitle(w.name)),
        content: Text(l.workersDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            key: const Key('confirmDeleteWorker'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.workersDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await repo.delete(w.id);
      navigator.pop();
    } on WorkerException catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final worker = widget.worker;
    return AlertDialog(
      title: Text(widget.worker == null ? l.workersAdd : l.workersEdit),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('workerName'),
              controller: _name,
              autofocus: widget.worker == null,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l.workersName),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('workerCode'),
                    controller: _code,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: InputDecoration(
                      labelText: l.workersCode,
                      helperText: l.workersCodeHelp,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  icon: const Icon(Icons.casino_outlined),
                  label: Text(l.workersGenerate),
                  onPressed: _generate,
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _rate,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l.workersRate,
                helperText: l.workersRateHelp,
                prefixText: '€ ',
              ),
            ),
            if (widget.worker != null)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.workersActive),
                subtitle: Text(l.workersActiveHelp),
                value: _active,
                onChanged: (v) => setState(() => _active = v),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _error!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      actions: [
        if (worker != null)
          TextButton.icon(
            key: const Key('deleteWorker'),
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
            ),
            icon: const Icon(Icons.delete_outline),
            label: Text(l.workersDelete),
            onPressed: _saving ? null : () => _delete(worker),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          key: const Key('saveWorker'),
          onPressed: _saving ? null : _save,
          child: Text(l.save),
        ),
      ],
    );
  }
}
