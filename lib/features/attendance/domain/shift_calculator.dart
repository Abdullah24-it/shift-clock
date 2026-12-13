import 'shift_with_breaks.dart';

class ShiftTotals {
  const ShiftTotals({
    required this.total,
    required this.breaks,
    required this.paidUnrounded,
    required this.paid,
  });

  /// clockOut - clockIn
  final Duration total;

  /// Unpaid break time inside the shift.
  final Duration breaks;

  /// total - breaks, before rounding.
  final Duration paidUnrounded;

  /// Paid time after the per-shift rounding setting.
  final Duration paid;
}

abstract final class ShiftCalculator {
  /// Totals for a shift. An open shift returns null unless [now] is given,
  /// in which case it is measured up to [now] (e.g. "today so far").
  static ShiftTotals? forShift(
    ShiftWithBreaks s, {
    int roundingMinutes = 0,
    DateTime? now,
  }) {
    final end = s.shift.clockOut ?? now;
    if (end == null) return null;
    return calculate(
      clockIn: s.shift.clockIn,
      clockOut: end,
      breaks: s.breakRanges,
      roundingMinutes: roundingMinutes,
    );
  }

  /// Paid = (clockOut - clockIn) - breaks, rounded once at the end.
  ///
  /// Breaks are clipped to the shift and merged where they overlap, so no
  /// time is ever deducted twice. A break without an end is treated as
  /// ending at [clockOut] (clocking out during a break ends the break).
  static ShiftTotals calculate({
    required DateTime clockIn,
    required DateTime clockOut,
    required List<TimeRange> breaks,
    int roundingMinutes = 0,
  }) {
    if (!clockOut.isAfter(clockIn)) {
      return const ShiftTotals(
        total: Duration.zero,
        breaks: Duration.zero,
        paidUnrounded: Duration.zero,
        paid: Duration.zero,
      );
    }
    final total = clockOut.difference(clockIn);
    final breakTime = _mergedBreakTime(clockIn, clockOut, breaks);
    final paid = total - breakTime;
    return ShiftTotals(
      total: total,
      breaks: breakTime,
      paidUnrounded: paid,
      paid: roundToNearest(paid, roundingMinutes),
    );
  }

  /// Rounds to the nearest [minutes] (halves round up). 0 = no rounding.
  static Duration roundToNearest(Duration d, int minutes) {
    if (minutes <= 0) return d;
    final unit = minutes * 60;
    final seconds = d.inSeconds;
    return Duration(seconds: ((seconds + unit ~/ 2) ~/ unit) * unit);
  }

  static Duration _mergedBreakTime(
    DateTime clockIn,
    DateTime clockOut,
    List<TimeRange> breaks,
  ) {
    final clipped = <(DateTime, DateTime)>[];
    for (final b in breaks) {
      final start = b.start.isBefore(clockIn) ? clockIn : b.start;
      final rawEnd = b.end ?? clockOut;
      final end = rawEnd.isAfter(clockOut) ? clockOut : rawEnd;
      if (end.isAfter(start)) clipped.add((start, end));
    }
    clipped.sort((a, b) => a.$1.compareTo(b.$1));

    var sum = Duration.zero;
    DateTime? curStart;
    DateTime? curEnd;
    for (final (start, end) in clipped) {
      if (curEnd == null || start.isAfter(curEnd)) {
        if (curStart != null) sum += curEnd!.difference(curStart);
        curStart = start;
        curEnd = end;
      } else if (end.isAfter(curEnd)) {
        curEnd = end;
      }
    }
    if (curStart != null) sum += curEnd!.difference(curStart);
    return sum;
  }
}
