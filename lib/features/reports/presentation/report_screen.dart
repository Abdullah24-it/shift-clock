import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/duration_format.dart';
import '../../../core/providers.dart';
import '../../../core/share/file_sharer.dart';
import '../../../core/time/amsterdam.dart';
import '../../../l10n/app_localizations.dart';
import '../../admin/presentation/admin_providers.dart';
import '../domain/monthly_report.dart';
import '../export/pdf_exporter.dart';
import '../export/report_text.dart';
import '../export/xlsx_exporter.dart';
import 'worker_report_screen.dart';

enum ExportFormat { xlsx, pdf }

/// Monthly totals per worker, with Excel and PDF export for the accountant.
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key, required this.onGoFix});

  /// Opens the attendance list on the given month.
  final ValueChanged<DateTime> onGoFix;

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  late DateTime _month;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    // Default to last month: that is the one sent to the accountant.
    final today = Amsterdam.dayOf(ref.read(clockProvider).nowUtc());
    _month = DateTime(today.year, today.month - 1);
  }

  Future<void> _export(MonthlyReport r, ExportFormat format) async {
    final l = AppLocalizations.of(context);
    if (r.needsFixingCount > 0) {
      final choice = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          icon: const Icon(Icons.warning_amber, size: 40),
          title: Text(l.reportFixTitle(r.needsFixingCount)),
          content: Text(l.reportFixBody),
          actions: [
            TextButton(
              key: const Key('exportAnyway'),
              onPressed: () => Navigator.pop(c, true),
              child: Text(l.reportExportAnyway),
            ),
            FilledButton(
              key: const Key('goFix'),
              onPressed: () => Navigator.pop(c, false),
              child: Text(l.reportGoFix),
            ),
          ],
        ),
      );
      if (choice == null) return;
      if (!choice) {
        widget.onGoFix(_month);
        return;
      }
    }
    if (!mounted) return;

    final text = ReportText(l, Localizations.localeOf(context).languageCode);
    final base =
        '${FileSharer.safeName(r.restaurantName)}_${l.reportFilePrefix}_'
        '${r.year}-${r.month.toString().padLeft(2, '0')}';
    setState(() => _exporting = true);
    try {
      final ShareResult result;
      switch (format) {
        case ExportFormat.xlsx:
          result = await FileSharer.shareBytes(
            context,
            Uint8List.fromList(XlsxExporter.build(r, text)),
            fileName: '$base.xlsx',
            mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            subject: '${r.restaurantName} ${text.month(r)}',
          );
        case ExportFormat.pdf:
          final pdf = await PdfExporter.build(r, text);
          if (!mounted) return;
          result = await FileSharer.shareBytes(
            context,
            pdf,
            fileName: '$base.pdf',
            mimeType: 'application/pdf',
            subject: '${r.restaurantName} ${text.month(r)}',
          );
      }
      if (mounted &&
          FileSharer.savesToFolder &&
          result.status == ShareResultStatus.success) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.fileSaved(result.raw))));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.reportExportFailed('$e'))));
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final r = ref.watch(monthlyReportProvider(_month));

    return Scaffold(
      appBar: AppBar(title: Text(l.navReports)),
      body: r == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: l.previousMonth,
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () => setState(
                        () => _month = DateTime(_month.year, _month.month - 1),
                      ),
                    ),
                    Text(
                      ReportText(l, locale).month(r),
                      style: theme.textTheme.headlineSmall,
                    ),
                    IconButton(
                      tooltip: l.nextMonth,
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () => setState(
                        () => _month = DateTime(_month.year, _month.month + 1),
                      ),
                    ),
                  ],
                ),
                if (r.needsFixingCount > 0)
                  Card(
                    color: theme.colorScheme.errorContainer,
                    child: ListTile(
                      leading: const Icon(Icons.warning_amber),
                      title: Text(l.reportFixTitle(r.needsFixingCount)),
                      subtitle: Text(l.reportFixBody),
                      trailing: TextButton(
                        onPressed: () => widget.onGoFix(_month),
                        child: Text(l.reportGoFix),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    showCheckboxColumn: false,
                    columns: [
                      DataColumn(label: Text(l.colWorker)),
                      DataColumn(label: Text(l.reportShifts), numeric: true),
                      DataColumn(label: Text(l.reportTotalTime), numeric: true),
                      DataColumn(
                        label: Text(l.reportBreakDeducted),
                        numeric: true,
                      ),
                      DataColumn(label: Text(l.reportPaidHhMm), numeric: true),
                      DataColumn(
                        label: Text(l.reportPaidDecimal),
                        numeric: true,
                      ),
                    ],
                    rows: [
                      for (final w in r.workers)
                        DataRow(
                          onSelectChanged: (_) => Navigator.of(
                            context,
                          ).push(WorkerReportScreen.route(_month, w.worker.id)),
                          cells: [
                            DataCell(Text(w.worker.name)),
                            DataCell(Text('${w.shiftCount}')),
                            DataCell(Text(formatHhMm(w.total))),
                            DataCell(Text(formatHhMm(w.breaks))),
                            DataCell(
                              Text(
                                formatHhMm(w.paid),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            DataCell(Text(formatDecimalHours(w.paid))),
                          ],
                        ),
                      DataRow(
                        cells: [
                          DataCell(
                            Text(
                              l.reportTotal,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              '${r.workers.fold(0, (n, w) => n + w.shiftCount)}',
                            ),
                          ),
                          const DataCell(Text('')),
                          const DataCell(Text('')),
                          DataCell(
                            Text(
                              formatHhMm(r.paidTotal),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          DataCell(Text(formatDecimalHours(r.paidTotal))),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(l.reportTapWorker),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    FilledButton.icon(
                      key: const Key('exportXlsx'),
                      icon: const Icon(Icons.table_chart_outlined),
                      label: Text(l.reportExportExcel),
                      onPressed: _exporting
                          ? null
                          : () => _export(r, ExportFormat.xlsx),
                    ),
                    FilledButton.icon(
                      key: const Key('exportPdf'),
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: Text(l.reportExportPdf),
                      onPressed: _exporting
                          ? null
                          : () => _export(r, ExportFormat.pdf),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
