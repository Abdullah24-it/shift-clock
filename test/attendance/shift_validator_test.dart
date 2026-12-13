import 'package:flutter_test/flutter_test.dart';
import 'package:toko_frederik_clock/core/time/amsterdam.dart';
import 'package:toko_frederik_clock/features/attendance/domain/shift_validator.dart';
import 'package:toko_frederik_clock/features/attendance/domain/shift_with_breaks.dart';

import '../helpers.dart';

void main() {
  Amsterdam.init();
  final now = ams(2026, 3, 20, 12);

  List<ShiftValidationError> check(
    DateTime clockIn,
    DateTime? clockOut, {
    List<TimeRange> breaks = const [],
    List<TimeRange> others = const [],
  }) => ShiftValidator.validate(
    ShiftDraft(clockIn: clockIn, clockOut: clockOut, breaks: breaks),
    now: now,
    otherShifts: others,
  );

  test('valid shift', () {
    expect(
      check(
        ams(2026, 3, 10, 9),
        ams(2026, 3, 10, 17),
        breaks: [br(ams(2026, 3, 10, 12), ams(2026, 3, 10, 12, 30))],
      ),
      isEmpty,
    );
  });

  test('clock-out must be after clock-in', () {
    expect(
      check(ams(2026, 3, 10, 17), ams(2026, 3, 10, 9)),
      contains(ShiftValidationError.clockOutNotAfterClockIn),
    );
  });

  test('no times in the future', () {
    expect(
      check(ams(2026, 3, 20, 9), ams(2026, 3, 20, 17)),
      contains(ShiftValidationError.timeInFuture),
    );
  });

  test('breaks must be inside the shift and not overlap', () {
    expect(
      check(
        ams(2026, 3, 10, 9),
        ams(2026, 3, 10, 17),
        breaks: [br(ams(2026, 3, 10, 8), ams(2026, 3, 10, 9, 30))],
      ),
      contains(ShiftValidationError.breakOutsideShift),
    );
    expect(
      check(
        ams(2026, 3, 10, 9),
        ams(2026, 3, 10, 17),
        breaks: [
          br(ams(2026, 3, 10, 12), ams(2026, 3, 10, 13)),
          br(ams(2026, 3, 10, 12, 30), ams(2026, 3, 10, 14)),
        ],
      ),
      contains(ShiftValidationError.breaksOverlap),
    );
  });

  test('closed shift cannot have an open break', () {
    expect(
      check(
        ams(2026, 3, 10, 9),
        ams(2026, 3, 10, 17),
        breaks: [br(ams(2026, 3, 10, 12))],
      ),
      contains(ShiftValidationError.openBreakOnClosedShift),
    );
  });

  test('must not overlap another shift of the same worker', () {
    expect(
      check(
        ams(2026, 3, 10, 9),
        ams(2026, 3, 10, 17),
        others: [br(ams(2026, 3, 10, 16), ams(2026, 3, 10, 20))],
      ),
      [ShiftValidationError.overlapsOtherShift],
    );
    expect(
      check(
        ams(2026, 3, 10, 9),
        ams(2026, 3, 10, 17),
        others: [br(ams(2026, 3, 10, 17), ams(2026, 3, 10, 20))],
      ),
      isEmpty,
    );
  });
}
