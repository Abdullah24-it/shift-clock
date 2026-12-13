import 'package:intl/intl.dart';

import '../../../core/format/duration_format.dart';
import '../../../core/format/time_format.dart';
import '../../../core/time/amsterdam.dart';
import '../../../l10n/app_localizations.dart';
import '../../attendance/presentation/attendance_texts.dart';
import '../domain/monthly_report.dart';

/// Text pieces shared by the report screen, Excel and PDF.
class ReportText {
  ReportText(this.l, this.locale);

  final AppLocalizations l;
  final String locale;

  String month(MonthlyReport r) => formatMonth(r.year, r.month, locale);

  /// Hours as a decimal number with the locale's separator: "118,10" in
  /// Dutch, "118.10" in English.
  String hours(Duration d) {
    final s = formatDecimalHours(d);
    return locale.startsWith('nl') ? s.replaceAll('.', ',') : s;
  }

  String generated(MonthlyReport r) =>
      l.reportGenerated(formatDateTime(r.generatedAt, locale));

  String date(ReportLine line) =>
      DateFormat('EEE d-M-yyyy', locale).format(line.day);

  String clockIn(ReportLine line) => formatTime(line.shift.shift.clockIn);

  String clockOut(ReportLine line) {
    final out = line.shift.shift.clockOut;
    if (out == null) return '';
    // Mark shifts that end on a later day, e.g. "01:30 (+1)".
    final days = Amsterdam.dayOf(out).difference(line.day).inDays;
    return days > 0 ? '${formatTime(out)} (+$days)' : formatTime(out);
  }

  String breaks(ReportLine line) => line.shift.breaks
      .map(
        (b) =>
            '${formatTime(b.breakStart)}-'
            '${b.breakEnd == null ? '?' : formatTime(b.breakEnd!)}',
      )
      .join(', ');

  /// Why a line is not counted, or that it was edited.
  String remark(ReportLine line) {
    final parts = <String>[
      if (!line.counted)
        line.shift.isOpen && line.evaluation.issues.isEmpty
            ? l.statusOpen
            : l.reportNotCounted,
      for (final t in line.evaluation.issues.map((i) => i.type).toSet())
        issueText(l, t),
      if (line.shift.shift.isManuallyEdited) l.badgeEdited,
    ];
    return parts.join('; ');
  }

  String rounding(MonthlyReport r) => r.roundingMinutes == 0
      ? l.reportRoundingNone
      : l.reportRounding(r.roundingMinutes);
}
