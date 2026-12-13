import 'package:excel/excel.dart';

import '../../../core/format/duration_format.dart';
import '../domain/monthly_report.dart';
import 'report_text.dart';

/// Sheet 1: paid hours per worker. One more sheet per worker with each day.
/// Times are written as text (H:MM) and paid hours also as a decimal number.
abstract final class XlsxExporter {
  static List<int> build(MonthlyReport r, ReportText t) {
    final l = t.l;
    final excel = Excel.createExcel();
    final used = <String>{};
    final summaryName = _sheetName(l.reportSummarySheet, used);
    excel.rename(excel.getDefaultSheet()!, summaryName);
    final summary = excel[summaryName];
    final bold = CellStyle(bold: true);

    var row = 0;
    void put(Sheet sheet, List<CellValue?> values, {bool isBold = false}) {
      for (var c = 0; c < values.length; c++) {
        sheet.updateCell(
          CellIndex.indexByColumnRow(columnIndex: c, rowIndex: row),
          values[c],
          cellStyle: isBold ? bold : null,
        );
      }
      row++;
    }

    TextCellValue text(String s) => TextCellValue(s);
    DoubleCellValue hours(Duration d) => DoubleCellValue(toDecimalHours(d));

    put(summary, [text(r.restaurantName)], isBold: true);
    put(summary, [text(l.reportTitle(t.month(r)))]);
    put(summary, [text(t.generated(r))]);
    put(summary, [text(t.rounding(r))]);
    if (r.needsFixingCount > 0) {
      put(summary, [text(l.reportExcludedNote(r.needsFixingCount))]);
    }
    row++;
    put(summary, [
      text(l.colWorker),
      text(l.reportShifts),
      text(l.reportTotalTime),
      text(l.reportBreakDeducted),
      text(l.reportPaidHhMm),
      text(l.reportPaidDecimal),
    ], isBold: true);
    for (final w in r.workers) {
      put(summary, [
        text(w.worker.name),
        IntCellValue(w.shiftCount),
        text(formatHhMm(w.total)),
        text(formatHhMm(w.breaks)),
        text(formatHhMm(w.paid)),
        hours(w.paid),
      ]);
    }
    put(summary, [
      text(l.reportTotal),
      IntCellValue(r.workers.fold(0, (n, w) => n + w.shiftCount)),
      null,
      null,
      text(formatHhMm(r.paidTotal)),
      hours(r.paidTotal),
    ], isBold: true);
    summary.setColumnWidth(0, 24);
    for (var c = 1; c <= 5; c++) {
      summary.setColumnWidth(c, 16);
    }

    for (final w in r.workers) {
      final sheet = excel[_sheetName(w.worker.name, used)];
      row = 0;
      put(sheet, [text(w.worker.name)], isBold: true);
      put(sheet, [text(t.month(r))]);
      row++;
      put(sheet, [
        text(l.colDate),
        text(l.colIn),
        text(l.colOut),
        text(l.editorBreaks),
        text(l.colTotal),
        text(l.colBreak),
        text(l.reportPaidHhMm),
        text(l.reportPaidDecimal),
        text(l.reportRemark),
      ], isBold: true);
      for (final line in w.lines) {
        final totals = line.counted ? line.evaluation.totals : null;
        put(sheet, [
          text(t.date(line)),
          text(t.clockIn(line)),
          text(t.clockOut(line)),
          text(t.breaks(line)),
          totals == null ? null : text(formatHhMm(totals.total)),
          totals == null ? null : text(formatHhMm(totals.breaks)),
          totals == null ? null : text(formatHhMm(totals.paid)),
          totals == null ? null : hours(totals.paid),
          text(t.remark(line)),
        ]);
      }
      put(sheet, [
        text(l.reportTotal),
        null,
        null,
        null,
        text(formatHhMm(w.total)),
        text(formatHhMm(w.breaks)),
        text(formatHhMm(w.paid)),
        hours(w.paid),
      ], isBold: true);
      sheet.setColumnWidth(0, 16);
      sheet.setColumnWidth(3, 28);
      sheet.setColumnWidth(8, 40);
    }

    excel.setDefaultSheet(summaryName);
    return excel.encode()!;
  }

  /// Excel sheet names: max 31 chars, no []:*?/\ and unique.
  static String _sheetName(String name, Set<String> used) {
    var base = name.replaceAll(RegExp(r'[\[\]:*?/\\]'), ' ').trim();
    if (base.isEmpty) base = 'Sheet';
    if (base.length > 28) base = base.substring(0, 28);
    var candidate = base;
    for (var i = 2; used.contains(candidate.toLowerCase()); i++) {
      candidate = '$base ($i)';
    }
    used.add(candidate.toLowerCase());
    return candidate;
  }
}
