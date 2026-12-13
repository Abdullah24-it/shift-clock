import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/duration_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../admin/presentation/admin_providers.dart';
import '../../attendance/presentation/shift_editor_screen.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
import '../export/report_text.dart';

/// Each day of one worker's month: in, out, breaks, paid.
/// Updates live, so a shift fixed from here shows up corrected.
class WorkerReportScreen extends ConsumerWidget {
  const WorkerReportScreen({
    super.key,
    required this.month,
    required this.workerId,
  });

  final DateTime month;
  final int workerId;

  static Route<void> route(DateTime month, int workerId) => MaterialPageRoute(
    builder: (_) => WorkerReportScreen(month: month, workerId: workerId),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = ReportText(l, Localizations.localeOf(context).languageCode);
    final report = ref.watch(monthlyReportProvider(month));
    final w = report?.workers.where((w) => w.worker.id == workerId).firstOrNull;
    if (report == null || w == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('${w.worker.name} · ${t.month(report)}')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            '${l.colPaid}: ${formatHhMm(w.paid)} '
            '(${formatDecimalHours(w.paid)}) · '
            '${l.reportShifts}: ${w.shiftCount}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          if (w.lines.isEmpty) Text(l.attendanceEmpty),
          if (w.lines.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                showCheckboxColumn: false,
                columns: [
                  DataColumn(label: Text(l.colDate)),
                  DataColumn(label: Text(l.colIn)),
                  DataColumn(label: Text(l.colOut)),
                  DataColumn(label: Text(l.editorBreaks)),
                  DataColumn(label: Text(l.colPaid), numeric: true),
                  DataColumn(label: Text(l.reportRemark)),
                ],
                rows: [
                  for (final line in w.lines)
                    DataRow(
                      color: line.counted
                          ? null
                          : WidgetStatePropertyAll(
                              flagRed.withValues(alpha: 0.08),
                            ),
                      // Admin can jump straight to the shift to fix it.
                      onSelectChanged: (_) => Navigator.of(
                        context,
                      ).push(ShiftEditorScreen.route(shiftId: line.shift.id)),
                      cells: [
                        DataCell(Text(t.date(line))),
                        DataCell(Text(t.clockIn(line))),
                        DataCell(Text(t.clockOut(line))),
                        DataCell(Text(t.breaks(line))),
                        DataCell(
                          Text(
                            line.counted
                                ? formatHhMm(line.evaluation.totals!.paid)
                                : '',
                          ),
                        ),
                        DataCell(Text(t.remark(line))),
                      ],
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
