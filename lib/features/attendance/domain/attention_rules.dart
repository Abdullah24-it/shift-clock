import '../../../core/time/amsterdam.dart';
import 'shift_calculator.dart';
import 'shift_with_breaks.dart';

class AttentionLimits {
  const AttentionLimits({
    this.maxOpenShift = const Duration(hours: 12),
    this.maxBreak = const Duration(hours: 2),
    this.noBreakWarn = const Duration(hours: 6),
  });

  final Duration maxOpenShift;
  final Duration maxBreak;
  final Duration noBreakWarn;
}

enum AttentionType {
  /// 1. Shift from a previous day that was never clocked out.
  missingClockOut,

  /// 2. Break started but never ended.
  breakNotEnded,

  /// 3. Shift open for longer than the limit.
  shiftOpenTooLong,

  /// 4. Break longer than the limit.
  breakTooLong,

  /// 5. Long shift without any break (soft warning).
  longShiftWithoutBreak;

  /// Blocking issues keep the shift out of totals until fixed.
  bool get isBlocking => this != AttentionType.longShiftWithoutBreak;

  /// Issues the admin may clear by confirming the data is correct.
  /// Open shifts/breaks (1-3) can only be cleared by entering the end time.
  bool get canAcknowledge =>
      this == AttentionType.breakTooLong ||
      this == AttentionType.longShiftWithoutBreak;
}

class AttentionIssue {
  const AttentionIssue(this.type, {required this.shiftId, this.breakId});

  final AttentionType type;
  final int shiftId;
  final int? breakId;

  @override
  bool operator ==(Object other) =>
      other is AttentionIssue &&
      other.type == type &&
      other.shiftId == shiftId &&
      other.breakId == breakId;

  @override
  int get hashCode => Object.hash(type, shiftId, breakId);

  @override
  String toString() => 'AttentionIssue($type, shift $shiftId, break $breakId)';
}

abstract final class AttentionRules {
  /// Until this local hour on the next day an open shift/break still counts
  /// as "today", so late-night shifts aren't flagged right after midnight.
  static const dayRolloverHour = 5;

  static List<AttentionIssue> evaluate(
    ShiftWithBreaks s, {
    required DateTime now,
    AttentionLimits limits = const AttentionLimits(),
  }) {
    final issues = <AttentionIssue>[];
    final shift = s.shift;
    final acknowledged = shift.attentionAcknowledgedAt != null;

    if (s.isOpen) {
      if (_isFromPreviousDay(shift.clockIn, now)) {
        issues.add(
          AttentionIssue(AttentionType.missingClockOut, shiftId: s.id),
        );
      }
      if (now.difference(shift.clockIn) > limits.maxOpenShift) {
        issues.add(
          AttentionIssue(AttentionType.shiftOpenTooLong, shiftId: s.id),
        );
      }
    }

    for (final b in s.breaks) {
      final end = b.breakEnd;
      if (end == null && (!s.isOpen || _isFromPreviousDay(b.breakStart, now))) {
        issues.add(
          AttentionIssue(
            AttentionType.breakNotEnded,
            shiftId: s.id,
            breakId: b.id,
          ),
        );
      }
      final length = (end ?? shift.clockOut ?? now).difference(b.breakStart);
      if (!acknowledged && length > limits.maxBreak) {
        issues.add(
          AttentionIssue(
            AttentionType.breakTooLong,
            shiftId: s.id,
            breakId: b.id,
          ),
        );
      }
    }

    final clockOut = shift.clockOut;
    if (!acknowledged &&
        clockOut != null &&
        s.breaks.isEmpty &&
        clockOut.difference(shift.clockIn) > limits.noBreakWarn) {
      issues.add(
        AttentionIssue(AttentionType.longShiftWithoutBreak, shiftId: s.id),
      );
    }
    return issues;
  }

  /// True once it is past [dayRolloverHour] on the local day after [start].
  static bool _isFromPreviousDay(DateTime start, DateTime now) {
    final day = Amsterdam.dayOf(start);
    final cutoff = Amsterdam.fromLocal(
      day.year,
      day.month,
      day.day + 1,
      dayRolloverHour,
    );
    return !now.isBefore(cutoff);
  }
}

/// A shift together with its totals and attention issues.
class ShiftEvaluation {
  ShiftEvaluation._(this.shift, this.totals, this.issues);

  factory ShiftEvaluation.of(
    ShiftWithBreaks s, {
    required DateTime now,
    AttentionLimits limits = const AttentionLimits(),
    int roundingMinutes = 0,
  }) => ShiftEvaluation._(
    s,
    ShiftCalculator.forShift(s, roundingMinutes: roundingMinutes),
    AttentionRules.evaluate(s, now: now, limits: limits),
  );

  final ShiftWithBreaks shift;

  /// Null while the shift is open.
  final ShiftTotals? totals;
  final List<AttentionIssue> issues;

  bool get hasBlockingIssue => issues.any((i) => i.type.isBlocking);

  /// Open or flagged shifts are left out of totals until fixed.
  bool get countsInTotals => totals != null && !hasBlockingIssue;
}
