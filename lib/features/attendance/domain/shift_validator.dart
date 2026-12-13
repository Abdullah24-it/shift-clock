import 'shift_with_breaks.dart';

/// What the admin wants a shift to look like after editing.
class ShiftDraft {
  const ShiftDraft({
    required this.clockIn,
    this.clockOut,
    this.breaks = const [],
    this.note,
  });

  final DateTime clockIn;
  final DateTime? clockOut;
  final List<TimeRange> breaks;
  final String? note;
}

enum ShiftValidationError {
  clockOutNotAfterClockIn,
  timeInFuture,
  breakEndNotAfterStart,
  breakOutsideShift,
  breaksOverlap,
  openBreakOnClosedShift,
  moreThanOneOpenBreak,
  overlapsOtherShift,
}

abstract final class ShiftValidator {
  /// [otherShifts] are the worker's other (non-voided) shifts; an open one
  /// is treated as the single instant it started.
  static List<ShiftValidationError> validate(
    ShiftDraft d, {
    required DateTime now,
    List<TimeRange> otherShifts = const [],
  }) {
    final errors = <ShiftValidationError>{};
    final clockOut = d.clockOut;

    if (clockOut != null && !clockOut.isAfter(d.clockIn)) {
      errors.add(ShiftValidationError.clockOutNotAfterClockIn);
    }
    final times = [
      d.clockIn,
      ?clockOut,
      for (final b in d.breaks) ...[b.start, ?b.end],
    ];
    if (times.any((t) => t.isAfter(now))) {
      errors.add(ShiftValidationError.timeInFuture);
    }

    final shiftEnd = clockOut ?? now;
    var openBreaks = 0;
    for (final b in d.breaks) {
      final end = b.end;
      if (end == null) {
        openBreaks++;
        if (clockOut != null) {
          errors.add(ShiftValidationError.openBreakOnClosedShift);
        }
      } else if (!end.isAfter(b.start)) {
        errors.add(ShiftValidationError.breakEndNotAfterStart);
      }
      if (b.start.isBefore(d.clockIn) ||
          b.start.isAfter(shiftEnd) ||
          (end != null && end.isAfter(shiftEnd))) {
        errors.add(ShiftValidationError.breakOutsideShift);
      }
    }
    if (openBreaks > 1) errors.add(ShiftValidationError.moreThanOneOpenBreak);

    final sorted = [...d.breaks]..sort((a, b) => a.start.compareTo(b.start));
    for (var i = 1; i < sorted.length; i++) {
      final prevEnd = sorted[i - 1].end ?? shiftEnd;
      if (sorted[i].start.isBefore(prevEnd)) {
        errors.add(ShiftValidationError.breaksOverlap);
      }
    }

    for (final other in otherShifts) {
      final otherEnd = other.end ?? other.start;
      final overlaps =
          other.start.isBefore(shiftEnd) && otherEnd.isAfter(d.clockIn);
      final openInside =
          other.end == null &&
          !other.start.isBefore(d.clockIn) &&
          other.start.isBefore(shiftEnd);
      if (overlaps || openInside) {
        errors.add(ShiftValidationError.overlapsOtherShift);
      }
    }
    return errors.toList();
  }
}
