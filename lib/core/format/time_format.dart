import 'package:intl/intl.dart';

import '../time/amsterdam.dart';

/// 09:05 in Amsterdam time.
String formatTime(DateTime instant) =>
    DateFormat.Hm().format(Amsterdam.toLocal(instant));

/// 09:05:12 in Amsterdam time.
String formatTimeWithSeconds(DateTime instant) =>
    DateFormat.Hms().format(Amsterdam.toLocal(instant));

/// "dinsdag 3 november 2026" / "Tuesday, November 3, 2026".
String formatLongDate(DateTime instant, String locale) =>
    DateFormat.yMMMMEEEEd(locale).format(Amsterdam.toLocal(instant));

/// "di 3 nov" / "Tue 3 Nov".
String formatShortDate(DateTime instant, String locale) =>
    DateFormat('EEE d MMM', locale).format(Amsterdam.toLocal(instant));

/// Same as [formatShortDate] for a date-only local day.
String formatDay(DateTime localDay, String locale) =>
    DateFormat('EEE d MMM yyyy', locale).format(localDay);

/// "november 2026".
String formatMonth(int year, int month, String locale) =>
    DateFormat.yMMMM(locale).format(DateTime(year, month));

/// "3 nov 2026 09:05".
String formatDateTime(DateTime instant, String locale) =>
    DateFormat('d MMM yyyy HH:mm', locale).format(Amsterdam.toLocal(instant));
