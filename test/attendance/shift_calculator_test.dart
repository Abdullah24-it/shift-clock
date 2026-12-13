import 'package:flutter_test/flutter_test.dart';
import 'package:toko_frederik_clock/core/format/duration_format.dart';
import 'package:toko_frederik_clock/core/time/amsterdam.dart';
import 'package:toko_frederik_clock/features/attendance/domain/shift_calculator.dart';

import '../helpers.dart';

void main() {
  Amsterdam.init();

  ShiftTotals calc(
    DateTime clockIn,
    DateTime clockOut, {
    List<({DateTime start, DateTime? end})> breaks = const [],
    int rounding = 0,
  }) => ShiftCalculator.calculate(
    clockIn: clockIn,
    clockOut: clockOut,
    breaks: breaks,
    roundingMinutes: rounding,
  );

  group('paid time', () {
    test('shift without breaks is fully paid', () {
      final t = calc(ams(2026, 3, 10, 9), ams(2026, 3, 10, 17));
      expect(t.total, const Duration(hours: 8));
      expect(t.breaks, Duration.zero);
      expect(t.paid, const Duration(hours: 8));
    });

    test('breaks are deducted', () {
      final t = calc(
        ams(2026, 3, 10, 9),
        ams(2026, 3, 10, 17),
        breaks: [
          br(ams(2026, 3, 10, 12), ams(2026, 3, 10, 12, 30)),
          br(ams(2026, 3, 10, 15), ams(2026, 3, 10, 15, 15)),
        ],
      );
      expect(t.breaks, const Duration(minutes: 45));
      expect(t.paid, const Duration(hours: 7, minutes: 15));
    });

    test('overlapping breaks are only deducted once', () {
      final t = calc(
        ams(2026, 3, 10, 9),
        ams(2026, 3, 10, 17),
        breaks: [
          br(ams(2026, 3, 10, 12), ams(2026, 3, 10, 13)),
          br(ams(2026, 3, 10, 12, 30), ams(2026, 3, 10, 13, 30)),
        ],
      );
      expect(t.breaks, const Duration(minutes: 90));
    });

    test('break parts outside the shift are clipped', () {
      final t = calc(
        ams(2026, 3, 10, 9),
        ams(2026, 3, 10, 17),
        breaks: [br(ams(2026, 3, 10, 16, 30), ams(2026, 3, 10, 18))],
      );
      expect(t.breaks, const Duration(minutes: 30));
    });

    test('break still open at clock-out ends at clock-out', () {
      final t = calc(
        ams(2026, 3, 10, 9),
        ams(2026, 3, 10, 17),
        breaks: [br(ams(2026, 3, 10, 16))],
      );
      expect(t.breaks, const Duration(hours: 1));
      expect(t.paid, const Duration(hours: 7));
    });

    test('clock-out before clock-in gives zero, never negative', () {
      final t = calc(ams(2026, 3, 10, 17), ams(2026, 3, 10, 9));
      expect(t.paid, Duration.zero);
    });
  });

  group('midnight and DST', () {
    test('shift crossing midnight', () {
      final s = shiftOf(
        clockIn: ams(2026, 3, 10, 18),
        clockOut: ams(2026, 3, 11, 2),
        breaks: [br(ams(2026, 3, 10, 23, 45), ams(2026, 3, 11, 0, 15))],
      );
      final t = ShiftCalculator.forShift(s)!;
      expect(t.total, const Duration(hours: 8));
      expect(t.paid, const Duration(hours: 7, minutes: 30));
      expect(s.businessDay, DateTime(2026, 3, 10));
    });

    test('shift during DST start counts real elapsed time', () {
      // 29 March 2026: clocks go 02:00 -> 03:00, so 22:00-06:00 is 7h.
      final t = calc(ams(2026, 3, 28, 22), ams(2026, 3, 29, 6));
      expect(t.total, const Duration(hours: 7));
    });

    test('business day is the local start date, not the UTC date', () {
      // 00:30 in Amsterdam (summer) is 22:30 UTC the day before.
      final s = shiftOf(clockIn: ams(2026, 7, 1, 0, 30));
      expect(s.shift.clockIn.toUtc().day, 30);
      expect(s.businessDay, DateTime(2026, 7, 1));
    });
  });

  group('rounding', () {
    Duration round(int minutes, int seconds, int unit) =>
        ShiftCalculator.roundToNearest(
          Duration(minutes: minutes, seconds: seconds),
          unit,
        );

    test('none keeps exact time', () {
      expect(round(427, 31, 0), const Duration(minutes: 427, seconds: 31));
    });

    test('nearest 1 minute', () {
      expect(round(427, 29, 1), const Duration(minutes: 427));
      expect(round(427, 30, 1), const Duration(minutes: 428));
    });

    test('nearest 5 minutes', () {
      expect(round(452, 0, 5), const Duration(minutes: 450)); // 7:32 -> 7:30
      expect(round(453, 0, 5), const Duration(minutes: 455)); // 7:33 -> 7:35
    });

    test('nearest 15 minutes, half rounds up', () {
      expect(round(457, 29, 15), const Duration(minutes: 450)); // 7:37 -> 7:30
      expect(
        round(457, 30, 15),
        const Duration(minutes: 465),
      ); // 7:37:30 -> 7:45
    });

    test('rounding applies to paid time only, after deducting breaks', () {
      final t = calc(
        ams(2026, 3, 10, 9),
        ams(2026, 3, 10, 17, 8),
        breaks: [br(ams(2026, 3, 10, 12), ams(2026, 3, 10, 12, 31))],
        rounding: 15,
      );
      expect(t.total, const Duration(hours: 8, minutes: 8));
      expect(t.paidUnrounded, const Duration(hours: 7, minutes: 37));
      expect(t.paid, const Duration(hours: 7, minutes: 30));
    });
  });

  group('open shifts', () {
    test('open shift has no totals unless measured until now', () {
      final s = shiftOf(
        clockIn: ams(2026, 3, 10, 9),
        breaks: [br(ams(2026, 3, 10, 11))],
      );
      expect(ShiftCalculator.forShift(s), isNull);
      final soFar = ShiftCalculator.forShift(s, now: ams(2026, 3, 10, 12))!;
      expect(soFar.paid, const Duration(hours: 2));
    });
  });

  group('formatting', () {
    test('HH:MM and decimal', () {
      const d = Duration(hours: 7, minutes: 30);
      expect(formatHhMm(d), '7:30');
      expect(formatDecimalHours(d), '7.50');
      expect(formatHhMm(const Duration(hours: 152, minutes: 5)), '152:05');
      expect(formatDecimalHours(const Duration(minutes: 20)), '0.33');
    });
  });
}
