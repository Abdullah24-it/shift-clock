import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../domain/monthly_report.dart';
import 'report_text.dart';

/// Printable A4 list for the bookkeeper: each worker's name and the hours
/// to pay, plus the total. The day-by-day detail is in the Excel export.
abstract final class PdfExporter {
  /// Name and paid hours of every worker who has hours this month, then the
  /// total.
  static List<List<String>> rows(MonthlyReport r, ReportText t) => [
    for (final w in r.workers)
      if (w.paid > Duration.zero) [w.worker.name, t.hours(w.paid)],
    [t.l.reportTotal, t.hours(r.paidTotal)],
  ];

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
          table([l.colWorker, l.reportPaidDecimal], rows(r, t)),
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
