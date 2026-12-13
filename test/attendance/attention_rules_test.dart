import 'package:flutter_test/flutter_test.dart';
import 'package:toko_frederik_clock/core/time/amsterdam.dart';
import 'package:toko_frederik_clock/features/attendance/domain/attention_rules.dart';
import 'package:toko_frederik_clock/features/attendance/domain/shift_with_breaks.dart';

import '../helpers.dart';

void main() {
  Amsterdam.init();

  List<AttentionType> types(
    ShiftWithBreaks shift,
    DateTime now, [
    AttentionLimits limits = const AttentionLimits(),
  ]) => AttentionRules.evaluate(
    shift,
    now: now,
    limits: limits,
  ).map((i) => i.type).toList();

  test('normal finished shift has no issues and counts', () {
    final s = shiftOf(
      clockIn: ams(2026, 3, 10, 9),
      clockOut: ams(2026, 3, 10, 17),
      breaks: [br(ams(2026, 3, 10, 12), ams(2026, 3, 10, 12, 30))],
    );
    final e = ShiftEvaluation.of(s, now: ams(2026, 3, 11, 10));
    expect(e.issues, isEmpty);
    expect(e.countsInTotals, isTrue);
  });

  group('1. missing clock-out', () {
    final s = shiftOf(clockIn: ams(2026, 3, 10, 18));

    test('not flagged the same evening', () {
      expect(types(s, ams(2026, 3, 10, 23)), isEmpty);
    });

    test('not flagged just after midnight (late shift)', () {
      expect(types(s, ams(2026, 3, 11, 1)), isEmpty);
    });

    test('flagged from 05:00 the next day', () {
      expect(
        types(s, ams(2026, 3, 11, 5)),
        contains(AttentionType.missingClockOut),
      );
    });

    test('works across month end', () {
      final late = shiftOf(clockIn: ams(2026, 10, 31, 18));
      expect(types(late, ams(2026, 11, 1, 4, 59)), isEmpty);
      expect(
        types(late, ams(2026, 11, 1, 5)),
        contains(AttentionType.missingClockOut),
      );
    });
  });

  test('2. break never ended on a previous day', () {
    final s = shiftOf(
      clockIn: ams(2026, 3, 10, 9),
      breaks: [br(ams(2026, 3, 10, 12))],
    );
    expect(types(s, ams(2026, 3, 10, 12, 30)), isEmpty);
    expect(
      types(s, ams(2026, 3, 11, 9)),
      contains(AttentionType.breakNotEnded),
    );
  });

  test('3. shift open longer than limit', () {
    final s = shiftOf(clockIn: ams(2026, 3, 10, 8));
    expect(types(s, ams(2026, 3, 10, 20)), isEmpty);
    expect(
      types(s, ams(2026, 3, 10, 20, 1)),
      contains(AttentionType.shiftOpenTooLong),
    );
    const custom = AttentionLimits(maxOpenShift: Duration(hours: 10));
    expect(
      types(s, ams(2026, 3, 10, 18, 1), custom),
      contains(AttentionType.shiftOpenTooLong),
    );
  });

  group('4. long break', () {
    final closed = shiftOf(
      clockIn: ams(2026, 3, 10, 9),
      clockOut: ams(2026, 3, 10, 18),
      breaks: [br(ams(2026, 3, 10, 12), ams(2026, 3, 10, 14, 30))],
    );

    test('finished break over limit is flagged and blocks totals', () {
      final e = ShiftEvaluation.of(closed, now: ams(2026, 3, 11, 9));
      expect(e.issues.map((i) => i.type), [AttentionType.breakTooLong]);
      expect(e.countsInTotals, isFalse);
    });

    test('running break over limit is flagged', () {
      final s = shiftOf(
        clockIn: ams(2026, 3, 10, 9),
        breaks: [br(ams(2026, 3, 10, 12))],
      );
      expect(types(s, ams(2026, 3, 10, 14)), isEmpty);
      expect(types(s, ams(2026, 3, 10, 14, 1)), [AttentionType.breakTooLong]);
    });

    test('acknowledged by admin clears the flag', () {
      final ack = shiftOf(
        clockIn: closed.shift.clockIn,
        clockOut: closed.shift.clockOut,
        breaks: closed.breakRanges,
        acknowledgedAt: ams(2026, 3, 11, 9),
      );
      final e = ShiftEvaluation.of(ack, now: ams(2026, 3, 11, 10));
      expect(e.issues, isEmpty);
      expect(e.countsInTotals, isTrue);
    });
  });

  group('5. long shift without break', () {
    final s = shiftOf(
      clockIn: ams(2026, 3, 10, 9),
      clockOut: ams(2026, 3, 10, 15, 1),
    );

    test('is a soft warning that still counts in totals', () {
      final e = ShiftEvaluation.of(s, now: ams(2026, 3, 11, 9));
      expect(e.issues.map((i) => i.type), [
        AttentionType.longShiftWithoutBreak,
      ]);
      expect(e.hasBlockingIssue, isFalse);
      expect(e.countsInTotals, isTrue);
    });

    test('exactly 6 hours is fine', () {
      final six = shiftOf(
        clockIn: ams(2026, 3, 10, 9),
        clockOut: ams(2026, 3, 10, 15),
      );
      expect(types(six, ams(2026, 3, 11, 9)), isEmpty);
    });
  });

  test('open shift never counts in totals', () {
    final s = shiftOf(clockIn: ams(2026, 3, 10, 9));
    final e = ShiftEvaluation.of(s, now: ams(2026, 3, 10, 10));
    expect(e.issues, isEmpty);
    expect(e.countsInTotals, isFalse);
  });
}
