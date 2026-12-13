/// 7h30m -> "7:30" (hours are not capped at 24, so monthly totals work).
String formatHhMm(Duration d) {
  final negative = d.isNegative;
  final minutes = d.inMinutes.abs();
  final text = '${minutes ~/ 60}:${(minutes % 60).toString().padLeft(2, '0')}';
  return negative ? '-$text' : text;
}

/// 7h30m -> 7.5 (rounded to two decimals, based on whole minutes).
double toDecimalHours(Duration d) =>
    (d.inMinutes / 60 * 100).roundToDouble() / 100;

/// 7h30m -> "7.50"
String formatDecimalHours(Duration d) => toDecimalHours(d).toStringAsFixed(2);
