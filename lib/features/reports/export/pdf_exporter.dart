import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/format/duration_format.dart';
import '../domain/monthly_report.dart';
import 'report_text.dart';

/// Printable A4 report. Page 1 is the overview for the bookkeeper: per
/// worker the total time, the breaks deducted and the hours to pay. After
/// that, every worker gets a page with each day. Workers without hours this
/// month (no shifts at all) are left out.
abstract final class PdfExporter {
  static Iterable<WorkerMonth> _withHours(MonthlyReport r) =>
      r.workers.where((w) => w.lines.isNotEmpty);

  /// Overview rows: name, total time, breaks, paid hours; then the totals.
  static List<List<String>> rows(MonthlyReport r, ReportText t) {
    final workers = _withHours(r).toList();
    Duration sum(Duration Function(WorkerMonth) f) =>
        workers.fold(Duration.zero, (a, w) => a + f(w));
    return [
      for (final w in workers)
        [
          w.worker.name,
          formatHhMm(w.total),
          formatHhMm(w.breaks),
          t.hours(w.paid),
        ],
      [
        t.l.reportTotal,
        formatHhMm(sum((w) => w.total)),
        formatHhMm(sum((w) => w.breaks)),
        t.hours(r.paidTotal),
      ],
    ];
  }

  static Future<Uint8List> build(MonthlyReport r, ReportText t) {
    final l = t.l;
    final doc = pw.Document(
      title: '${r.restaurantName} ${t.month(r)}',
      creator: r.restaurantName,
    );
    final header = pw.TextStyle(fontWeight: pw.FontWeight.bold);
    const small = pw.TextStyle(fontSize: 9);

    pw.Widget table(List<String> headers, List<List<String>> rows) =>
        pw.TableHelper.fromTextArray(
          headers: headers.map(_safe).toList(),
          data: [for (final row in rows) row.map(_safe).toList()],
          headerStyle: header.copyWith(fontSize: 9),
          cellStyle: small,
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
          cellAlignments: {
            for (var i = 1; i < headers.length; i++)
              i: pw.Alignment.centerRight,
          },
          border: pw.TableBorder.all(color: PdfColors.grey500, width: 0.5),
        );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(_safe(r.restaurantName), style: header),
            pw.Text(_safe(t.month(r))),
          ],
        ),
        footer: (context) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(_safe(t.generated(r)), style: small),
            pw.Text(
              '${context.pageNumber} / ${context.pagesCount}',
              style: small,
            ),
          ],
        ),
        build: (context) => [
          pw.SizedBox(height: 12),
          pw.Text(
            _safe(l.reportTitle(t.month(r))),
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(_safe(t.rounding(r)), style: small),
          if (r.needsFixingCount > 0)
            pw.Text(
              _safe(l.reportExcludedNote(r.needsFixingCount)),
              style: small.copyWith(color: PdfColors.red800),
            ),
          pw.SizedBox(height: 12),
          table([
            l.colWorker,
            l.reportTotalTime,
            l.reportBreakDeducted,
            l.reportPaidDecimal,
          ], rows(r, t)),
          for (final w in _withHours(r)) ...[
            pw.NewPage(),
            pw.Text(
              _safe(
                '${w.worker.name} - ${l.colPaid}: ${formatHhMm(w.paid)} '
                '(${t.hours(w.paid)})',
              ),
              style: header.copyWith(fontSize: 13),
            ),
            pw.SizedBox(height: 6),
            table(
              [
                l.colDate,
                l.colIn,
                l.colOut,
                l.editorBreaks,
                l.colTotal,
                l.colBreak,
                l.colPaid,
                l.reportRemark,
              ],
              [
                for (final line in w.lines)
                  () {
                    final totals = line.counted
                        ? line.evaluation.totals
                        : null;
                    return [
                      t.date(line),
                      t.clockIn(line),
                      t.clockOut(line),
                      t.breaks(line),
                      totals == null ? '' : formatHhMm(totals.total),
                      totals == null ? '' : formatHhMm(totals.breaks),
                      totals == null ? '' : formatHhMm(totals.paid),
                      t.remark(line),
                    ];
                  }(),
              ],
            ),
          ],
        ],
      ),
    );
    return doc.save();
  }

  /// The built-in PDF fonts only cover Latin-1; replace anything else so a
  /// name with an unusual character never breaks the export.
  static String _safe(String s) => String.fromCharCodes(
    s.runes.map(
      (c) => switch (c) {
        0x2013 || 0x2014 => 0x2D, // dashes -> '-'
        0x00B7 => 0x2D, // middle dot -> '-'
        _ when c > 0xFF => 0x3F, // '?'
        _ => c,
      },
    ),
  );
}
