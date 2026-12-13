import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/time_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../admin/presentation/admin_providers.dart';
import '../../attendance/presentation/attendance_texts.dart';
import '../../backup/presentation/backup_actions.dart';
import '../../attendance/presentation/shift_editor_screen.dart';
import '../domain/dashboard_summary.dart';

const flagRed = Color(0xFFC62828);
const flagAmber = Color(0xFFEF8F00);

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final summary = ref.watch(dashboardProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.navDashboard)),
      body: summary.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (s) => ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const BackupReminder(),
            _NeedsAttention(items: s.attention),
            const SizedBox(height: 24),
            _Stats(summary: s),
            const SizedBox(height: 24),
            _WorkerTable(rows: s.rows),
          ],
        ),
      ),
    );
  }
}

class _NeedsAttention extends StatelessWidget {
  const _NeedsAttention({required this.items});

  final List<AttentionItem> items;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    return Card(
      key: const Key('needsAttention'),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: items.isEmpty ? theme.dividerColor : flagRed,
          width: items.isEmpty ? 1 : 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(l.attentionTitle, style: theme.textTheme.titleLarge),
                const SizedBox(width: 12),
                if (items.isNotEmpty)
                  Badge(
                    backgroundColor: flagRed,
                    largeSize: 28,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    label: Text(
                      '${items.length}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (items.isEmpty)
              Row(
                children: [
                  const Icon(Icons.check_circle, color: Color(0xFF2E7D32)),
                  const SizedBox(width: 8),
                  Text(l.attentionNone, style: theme.textTheme.titleMedium),
                ],
              ),
            for (final item in items)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  item.isBlocking ? Icons.error : Icons.warning_amber,
                  color: item.isBlocking ? flagRed : flagAmber,
                  size: 32,
                ),
                title: Text(
                  '${item.worker.name} · '
                  '${formatShortDate(item.evaluation.shift.shift.clockIn, locale)} '
                  '${formatTime(item.evaluation.shift.shift.clockIn)}',
                ),
                subtitle: Text(
                  item.evaluation.issues
                      .map((i) => i.type)
                      .toSet()
                      .map((t) => issueText(l, t))
                      .join(' · '),
                ),
                trailing: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(120, 48),
                    textStyle: const TextStyle(fontSize: 16),
                  ),
                  icon: const Icon(Icons.edit),
                  label: Text(l.attentionFix),
                  onPressed: () => Navigator.of(context).push(
                    ShiftEditorScreen.route(shiftId: item.evaluation.shift.id),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final working = summary.rows.where((r) => r.isClockedIn).toList();
    final onBreak = working.where((r) => r.isOnBreak).toList();

    Widget tile(
      String label,
      String value,
      IconData icon,
      List<String> names,
    ) => SizedBox(
      width: 260,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon),
                  const SizedBox(width: 8),
                  Expanded(child: Text(label)),
                ],
              ),
              const SizedBox(height: 8),
              Text(value, style: Theme.of(context).textTheme.headlineMedium),
              if (names.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(names.join(', ')),
              ],
            ],
          ),
        ),
      ),
    );

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        tile(l.dashWorkingNow, '${working.length}', Icons.work_outline, [
          for (final r in working)
            '${r.worker.name} (${formatTime(r.currentShift!.shift.clockIn)})',
        ]),
        tile(
          l.dashOnBreak,
          '${onBreak.length}',
          Icons.free_breakfast_outlined,
          [for (final r in onBreak) r.worker.name],
        ),
        tile(
          l.dashTodayTotal,
          hoursText(summary.todayTotal),
          Icons.timer_outlined,
          const [],
        ),
      ],
    );
  }
}

class _WorkerTable extends StatelessWidget {
  const _WorkerTable({required this.rows});

  final List<WorkerTotals> rows;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String status(WorkerTotals r) => r.isOnBreak
        ? l.clockStatusOnBreak
        : r.isClockedIn
        ? l.clockStatusWorking
        : '';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.dashHoursPerWorker,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(l.dashFlaggedExcluded),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [
                  DataColumn(label: Text(l.colWorker)),
                  DataColumn(label: Text(l.colStatus)),
                  DataColumn(label: Text(l.colToday), numeric: true),
                  DataColumn(label: Text(l.colThisMonth), numeric: true),
                ],
                rows: [
                  for (final r in rows)
                    DataRow(
                      cells: [
                        DataCell(Text(r.worker.name)),
                        DataCell(Text(status(r))),
                        DataCell(Text(hoursText(r.today))),
                        DataCell(Text(hoursText(r.month))),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
