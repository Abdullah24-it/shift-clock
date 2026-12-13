import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/duration_format.dart';
import '../../../core/format/time_format.dart';
import '../../../core/providers.dart';
import '../../../core/time/amsterdam.dart';
import '../../../l10n/app_localizations.dart';
import '../../admin/presentation/admin_providers.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
import '../domain/attention_rules.dart';
import 'attendance_texts.dart';
import 'shift_editor_screen.dart';

/// All recorded shifts, filtered by worker and month or date range.
class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key, this.initialMonth});

  /// First day of the month to show; defaults to the current month.
  final DateTime? initialMonth;

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  int? _workerId;
  late DateTime _month; // first day of the selected local month
  DateTimeRange? _range; // local dates, inclusive; overrides the month

  @override
  void initState() {
    super.initState();
    final today = Amsterdam.dayOf(ref.read(clockProvider).nowUtc());
    _month = widget.initialMonth ?? DateTime(today.year, today.month);
  }

  bool _inFilter(DateTime day) {
    final range = _range;
    if (range != null) {
      return !day.isBefore(range.start) && !day.isAfter(range.end);
    }
    return day.year == _month.year && day.month == _month.month;
  }

  Future<void> _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: _range,
    );
    if (picked != null) setState(() => _range = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final workers = ref.watch(workersProvider).value ?? const [];
    final shifts = ref.watch(allShiftsProvider);
    final settings = ref.watch(settingsProvider).value;
    final now = ref.watch(nowTickerProvider).value ?? DateTime.now().toUtc();
    final names = {for (final w in workers) w.id: w.name};

    final range = _range;
    final periodLabel = range == null
        ? formatMonth(_month.year, _month.month, locale)
        : '${formatDay(range.start, locale)} – ${formatDay(range.end, locale)}';

    final evaluations = [
      for (final s in (shifts.value ?? const []).reversed)
        if ((_workerId == null || s.shift.workerId == _workerId) &&
            _inFilter(s.businessDay))
          ShiftEvaluation.of(
            s,
            now: now,
            limits: settings?.limits ?? const AttentionLimits(),
            roundingMinutes: settings?.roundingMinutes ?? 0,
          ),
    ];
    final counted = evaluations.where((e) => e.countsInTotals);
    final paidTotal = counted.fold(
      Duration.zero,
      (sum, e) => sum + e.totals!.paid,
    );
    final excluded = evaluations.length - counted.length;

    return Scaffold(
      appBar: AppBar(title: Text(l.navAttendance)),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text(l.attendanceAddShift),
        onPressed: () =>
            Navigator.of(context)
                .push(ShiftEditorScreen.route(workerId: _workerId)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Wrap(
              spacing: 16,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 260,
                  child: DropdownButtonFormField<int?>(
                    isExpanded: true,
                    initialValue: _workerId,
                    decoration: InputDecoration(labelText: l.colWorker),
                    items: [
                      DropdownMenuItem(value: null, child: Text(l.allWorkers)),
                      for (final w in workers)
                        DropdownMenuItem(value: w.id, child: Text(w.name)),
                    ],
                    onChanged: (v) => setState(() => _workerId = v),
                  ),
                ),
                IconButton(
                  tooltip: l.previousMonth,
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => setState(() {
                    _range = null;
                    _month = DateTime(_month.year, _month.month - 1);
                  }),
                ),
                Text(
                  periodLabel,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                IconButton(
                  tooltip: l.nextMonth,
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => setState(() {
                    _range = null;
                    _month = DateTime(_month.year, _month.month + 1);
                  }),
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.date_range),
                  label: Text(l.dateRange),
                  onPressed: _pickRange,
                ),
              ],
            ),
          ),
          const _HeaderRow(),
          const Divider(height: 1),
          Expanded(
            child: evaluations.isEmpty
                ? Center(child: Text(l.attendanceEmpty))
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: evaluations.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) => _ShiftRow(
                      evaluation: evaluations[i],
                      workerName:
                          names[evaluations[i].shift.shift.workerId] ?? '?',
                    ),
                  ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l.attendanceSummary(
                  evaluations.length,
                  hoursText(paidTotal),
                  excluded,
                ),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const _widths = [130.0, 120.0, 64.0, 64.0, null, 72.0, 72.0, 110.0];

class _Cells extends StatelessWidget {
  const _Cells(this.cells, {this.style});

  final List<Widget> cells;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => DefaultTextStyle.merge(
    style: style,
    child: Row(
      children: [
        for (var i = 0; i < cells.length; i++)
          _widths[i] == null
              ? Expanded(child: cells[i])
              : SizedBox(width: _widths[i], child: cells[i]),
      ],
    ),
  );
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: _Cells([
        Text(l.colDate),
        Text(l.colWorker),
        Text(l.colIn),
        Text(l.colOut),
        Text(l.editorBreaks),
        Text(l.colTotal),
        Text(l.colBreak),
        Text(l.colPaid),
      ], style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}

class _ShiftRow extends StatelessWidget {
  const _ShiftRow({required this.evaluation, required this.workerName});

  final ShiftEvaluation evaluation;
  final String workerName;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final s = evaluation.shift;
    final totals = evaluation.totals;
    final blocking = evaluation.hasBlockingIssue;
    final soft = !blocking && evaluation.issues.isNotEmpty;
    final clockOut = s.shift.clockOut;

    String paid() {
      if (totals == null) return l.statusOpen;
      final text =
          '${formatHhMm(totals.paid)} (${formatDecimalHours(totals.paid)})';
      return blocking ? '($text)' : text;
    }

    return Material(
      color: blocking ? flagRed.withValues(alpha: 0.08) : null,
      child: InkWell(
        onTap: () =>
            Navigator.of(context).push(ShiftEditorScreen.route(shiftId: s.id)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Cells([
                Text(formatShortDate(s.shift.clockIn, locale)),
                Text(workerName, overflow: TextOverflow.ellipsis),
                Text(formatTime(s.shift.clockIn)),
                Text(clockOut == null ? '—' : formatTime(clockOut)),
                Text(
                  s.breaks
                      .map(
                        (b) =>
                            '${formatTime(b.breakStart)}–'
                            '${b.breakEnd == null ? '…' : formatTime(b.breakEnd!)}',
                      )
                      .join(', '),
                ),
                Text(totals == null ? '' : formatHhMm(totals.total)),
                Text(totals == null ? '' : formatHhMm(totals.breaks)),
                Text(
                  paid(),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ], style: TextStyle(color: blocking ? flagRed : null)),
              if (blocking || soft || s.shift.isManuallyEdited)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final t
                          in evaluation.issues.map((i) => i.type).toSet())
                        _Tag(
                          issueText(l, t),
                          color: t.isBlocking ? flagRed : flagAmber,
                        ),
                      if (s.shift.isManuallyEdited)
                        _Tag(l.badgeEdited, color: Colors.blueGrey),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text, {required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: color),
    ),
    child: Text(text, style: TextStyle(color: color, fontSize: 13)),
  );
}
