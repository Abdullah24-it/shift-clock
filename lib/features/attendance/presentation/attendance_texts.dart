import '../../../core/format/duration_format.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/attention_rules.dart';
import '../domain/shift_validator.dart';

String issueText(AppLocalizations l, AttentionType t) => switch (t) {
  AttentionType.missingClockOut => l.issueMissingClockOut,
  AttentionType.breakNotEnded => l.issueBreakNotEnded,
  AttentionType.shiftOpenTooLong => l.issueShiftOpenTooLong,
  AttentionType.breakTooLong => l.issueBreakTooLong,
  AttentionType.longShiftWithoutBreak => l.issueNoBreak,
};

String validationText(AppLocalizations l, ShiftValidationError e) =>
    switch (e) {
      ShiftValidationError.clockOutNotAfterClockIn => l.valClockOutBeforeIn,
      ShiftValidationError.timeInFuture => l.valInFuture,
      ShiftValidationError.breakEndNotAfterStart => l.valBreakEndBeforeStart,
      ShiftValidationError.breakOutsideShift => l.valBreakOutsideShift,
      ShiftValidationError.breaksOverlap => l.valBreaksOverlap,
      ShiftValidationError.openBreakOnClosedShift => l.valOpenBreakClosedShift,
      ShiftValidationError.moreThanOneOpenBreak => l.valTwoOpenBreaks,
      ShiftValidationError.overlapsOtherShift => l.valOverlapsOtherShift,
    };

/// "7:30 (7.50)"
String hoursText(Duration d) => '${formatHhMm(d)} (${formatDecimalHours(d)})';
