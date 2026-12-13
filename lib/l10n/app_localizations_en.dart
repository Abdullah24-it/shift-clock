// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get clockEnterCode => 'Enter your personal code';

  @override
  String get clockOk => 'OK';

  @override
  String get clockClear => 'Clear';

  @override
  String get clockBackspace => 'Delete';

  @override
  String clockHello(String name) {
    return 'Hi $name';
  }

  @override
  String get clockStatusNotClockedIn => 'You are not clocked in';

  @override
  String get clockStatusWorking => 'You are working';

  @override
  String get clockStatusOnBreak => 'You are on a break';

  @override
  String get clockActionClockIn => 'Clock in';

  @override
  String get clockActionStartBreak => 'Start break';

  @override
  String get clockActionEndBreak => 'End break';

  @override
  String get clockActionClockOut => 'Clock out';

  @override
  String get clockDoneClockIn => 'Clocked in';

  @override
  String get clockDoneStartBreak => 'Break started';

  @override
  String get clockDoneEndBreak => 'Back to work';

  @override
  String get clockDoneClockOut => 'Clocked out';

  @override
  String clockAtTime(String time) {
    return 'at $time';
  }

  @override
  String get clockInvalidCode => 'Unknown code. Please try again.';

  @override
  String get clockCodeTooShort => 'A code has 4 to 6 digits.';

  @override
  String clockLocked(int seconds) {
    return 'Too many wrong attempts. Please wait $seconds seconds.';
  }

  @override
  String get clockDuplicate => 'This was already recorded a moment ago.';

  @override
  String get clockNotAllowed =>
      'Your status has changed. Please enter your code again.';

  @override
  String get clockError =>
      'Something went wrong. Please try again or tell the owner.';

  @override
  String get cancel => 'Cancel';

  @override
  String get adminButton => 'Admin';

  @override
  String get pinEnterTitle => 'Owner PIN';

  @override
  String get pinWrong => 'Wrong PIN.';

  @override
  String get pinSetupTitle => 'Choose an owner PIN';

  @override
  String get pinSetupHint =>
      '4 to 6 digits. You need it to open the admin area.';

  @override
  String get pinRepeatTitle => 'Repeat the PIN';

  @override
  String get pinMismatch => 'The PINs do not match. Start again.';

  @override
  String get adminTitle => 'Admin';

  @override
  String get adminLoadDemo => 'Load demo data';

  @override
  String adminDemoLoaded(int workers, int shifts) {
    return 'Demo data loaded: $workers workers, $shifts shifts.';
  }

  @override
  String adminDemoCodes(String codes) {
    return 'Demo codes: $codes';
  }

  @override
  String get adminLanguage => 'Language';

  @override
  String get adminBackToClock => 'Back to clock';

  @override
  String get save => 'Save';

  @override
  String get hourShort => 'hour';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navAttendance => 'Attendance';

  @override
  String get navWorkers => 'Workers';

  @override
  String get navSettings => 'Settings';

  @override
  String get attentionTitle => 'Needs attention';

  @override
  String get attentionNone => 'Nothing to fix. All shifts look fine.';

  @override
  String get attentionFix => 'Edit/Fix';

  @override
  String get issueMissingClockOut => 'Forgot to clock out';

  @override
  String get issueBreakNotEnded => 'Break never ended';

  @override
  String get issueShiftOpenTooLong => 'Shift open too long';

  @override
  String get issueBreakTooLong => 'Very long break';

  @override
  String get issueNoBreak => 'Long shift without break';

  @override
  String get dashWorkingNow => 'Clocked in now';

  @override
  String get dashOnBreak => 'On break now';

  @override
  String get dashTodayTotal => 'Paid hours today so far';

  @override
  String get dashHoursPerWorker => 'Hours per worker';

  @override
  String get dashFlaggedExcluded =>
      'Shifts that need fixing are not counted until fixed.';

  @override
  String get colDate => 'Date';

  @override
  String get colWorker => 'Worker';

  @override
  String get colStatus => 'Status';

  @override
  String get colToday => 'Today';

  @override
  String get colThisMonth => 'This month';

  @override
  String get colIn => 'In';

  @override
  String get colOut => 'Out';

  @override
  String get colTotal => 'Total';

  @override
  String get colBreak => 'Break';

  @override
  String get colPaid => 'Paid';

  @override
  String get statusOpen => 'open';

  @override
  String get badgeEdited => 'Edited';

  @override
  String get allWorkers => 'All workers';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get dateRange => 'Date range';

  @override
  String get attendanceAddShift => 'Add shift';

  @override
  String get attendanceEmpty => 'No shifts in this period.';

  @override
  String attendanceSummary(int count, String paid, int excluded) {
    return '$count shifts · paid $paid · $excluded not counted (open or needs fixing)';
  }

  @override
  String editorTitle(String name, String date) {
    return 'Shift $name · $date';
  }

  @override
  String get editorNewTitle => 'Add missing shift';

  @override
  String get editorNotFound => 'This shift no longer exists.';

  @override
  String get editorClockIn => 'Clock in';

  @override
  String get editorClockOut => 'Clock out';

  @override
  String get editorChooseDate => 'Choose date';

  @override
  String get editorStillWorking => 'Empty = still working';

  @override
  String get editorEnterRealClockOut =>
      'Enter the actual clock-out time. There is no suggestion on purpose.';

  @override
  String get editorBreaks => 'Breaks';

  @override
  String get editorBreakStart => 'Break start';

  @override
  String get editorBreakEnd => 'Break end';

  @override
  String get editorAddBreak => 'Add break';

  @override
  String get editorDeleteBreak => 'Delete break';

  @override
  String get editorNote => 'Note (optional)';

  @override
  String get editorReason => 'Reason for this change';

  @override
  String get editorReasonHelp => 'Required. Saved in the edit history.';

  @override
  String get editorReasonRequired => 'Please enter a reason for this change.';

  @override
  String get editorPickWorker => 'Choose a worker.';

  @override
  String get editorClockInRequired => 'Clock-in date and time are required.';

  @override
  String get editorIncomplete =>
      'Some times are incomplete. Fill in both date and time (HH:MM), or clear the field.';

  @override
  String get editorBreakNeedsStart => 'A break needs a start time.';

  @override
  String get editorMarkCorrect => 'Mark as correct';

  @override
  String get editorVoid => 'Void shift';

  @override
  String get editorVoidTitle => 'Void this shift?';

  @override
  String get editorVoidBody =>
      'The shift is removed from all lists and totals. It stays in the edit history.';

  @override
  String get editorSaved => 'Saved.';

  @override
  String get editorVoided => 'Shift voided.';

  @override
  String get editorHistory => 'Edit history';

  @override
  String get logCreated => 'Added';

  @override
  String get logUpdated => 'Changed';

  @override
  String get logAcknowledged => 'Marked as correct';

  @override
  String get logVoided => 'Voided';

  @override
  String get logBefore => 'Before';

  @override
  String get logAfter => 'After';

  @override
  String get valClockOutBeforeIn => 'Clock-out must be after clock-in.';

  @override
  String get valInFuture => 'Times cannot be in the future.';

  @override
  String get valBreakEndBeforeStart => 'A break must end after it starts.';

  @override
  String get valBreakOutsideShift => 'Breaks must be within the shift.';

  @override
  String get valBreaksOverlap => 'Breaks overlap each other.';

  @override
  String get valOpenBreakClosedShift =>
      'A finished shift cannot have a break without an end time.';

  @override
  String get valTwoOpenBreaks => 'Only one break can be running.';

  @override
  String get valOverlapsOtherShift =>
      'This overlaps another shift of the same worker.';

  @override
  String get workersAdd => 'Add worker';

  @override
  String get workersEdit => 'Edit worker';

  @override
  String get workersEmpty => 'No workers yet. Add the first one.';

  @override
  String get workersName => 'Name';

  @override
  String get workersCode => 'Code';

  @override
  String get workersCodeHelp => '4 to 6 digits, unique';

  @override
  String get workersGenerate => 'Generate';

  @override
  String get workersRate => 'Hourly rate (optional)';

  @override
  String get workersRateHelp => 'For reference only';

  @override
  String get workersRateInvalid => 'Enter a valid amount, e.g. 13,50.';

  @override
  String get workersActive => 'Active';

  @override
  String get workersActiveHelp =>
      'Inactive workers cannot clock in. Their records are kept.';

  @override
  String get workersInactive => 'Inactive';

  @override
  String get workersNameRequired => 'Enter a name.';

  @override
  String get workersCodeInvalid => 'The code must be 4 to 6 digits.';

  @override
  String get workersCodeTaken => 'This code is already in use.';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsRestaurantName => 'Restaurant name';

  @override
  String get settingsRounding => 'Rounding';

  @override
  String get settingsRoundingHelp =>
      'Paid time per shift is rounded to the nearest:';

  @override
  String get settingsRoundingNone => 'None';

  @override
  String get settingsLimits => 'Needs attention limits';

  @override
  String get settingsMaxOpenShift => 'Flag a shift open longer than';

  @override
  String get settingsMaxBreak => 'Flag a break longer than';

  @override
  String get settingsNoBreakWarn =>
      'Warn about a shift without break longer than';

  @override
  String get settingsSecurity => 'Security';

  @override
  String get settingsChangePin => 'Change owner PIN';

  @override
  String get settingsCurrentPin => 'Current PIN';

  @override
  String get settingsNewPin => 'New PIN';

  @override
  String get settingsPinChanged => 'Owner PIN changed.';

  @override
  String get settingsDemo => 'Demo data';

  @override
  String get navReports => 'Reports';

  @override
  String reportTitle(String month) {
    return 'Paid hours $month';
  }

  @override
  String reportGenerated(String date) {
    return 'Generated $date';
  }

  @override
  String reportRounding(int minutes) {
    return 'Paid time per shift rounded to the nearest $minutes min';
  }

  @override
  String get reportRoundingNone => 'No rounding';

  @override
  String reportExcludedNote(int count) {
    return '$count shifts are open or need fixing and are not included.';
  }

  @override
  String get reportSummarySheet => 'Summary';

  @override
  String get reportShifts => 'Shifts';

  @override
  String get reportTotalTime => 'Total time';

  @override
  String get reportBreakDeducted => 'Break deducted';

  @override
  String get reportPaidHhMm => 'Paid (h:mm)';

  @override
  String get reportPaidDecimal => 'Paid (hours)';

  @override
  String get reportTotal => 'Total';

  @override
  String get reportRemark => 'Remark';

  @override
  String get reportNotCounted => 'not counted';

  @override
  String get reportTapWorker => 'Tap a worker to see each day.';

  @override
  String get reportExportExcel => 'Export Excel';

  @override
  String get reportExportPdf => 'Export PDF';

  @override
  String reportExportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get reportFilePrefix => 'hours';

  @override
  String reportFixTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shifts need fixing',
      one: '1 shift needs fixing',
    );
    return '$_temp0';
  }

  @override
  String get reportFixBody =>
      'Open or flagged shifts are not in the totals. Fix them first so the hours are complete.';

  @override
  String get reportGoFix => 'Go fix them';

  @override
  String get reportExportAnyway => 'Export anyway';

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupHelp =>
      'A backup is a copy of all data. Save it to Files, Google Drive or email it to yourself, so nothing is lost if the tablet is reset or the browser data is cleared.';

  @override
  String get backupMake => 'Make backup';

  @override
  String get backupNever => 'No backup made yet.';

  @override
  String backupLast(String date) {
    return 'Last backup: $date';
  }

  @override
  String get backupReminderTitle => 'Time for a backup';

  @override
  String get backupDone => 'Backup created.';

  @override
  String backupFailed(String error) {
    return 'Backup failed: $error';
  }

  @override
  String get restoreButton => 'Restore backup';

  @override
  String get restoreConfirmTitle => 'Restore this backup?';

  @override
  String restoreConfirmBody(String file) {
    return 'All current data on this device (workers, shifts, settings) is replaced by \"$file\". Make a backup first if you are not sure.';
  }

  @override
  String get restoreConfirm => 'Restore';

  @override
  String get restoreInvalid => 'This file is not a ShiftClock backup.';

  @override
  String get restoreDone => 'Backup restored.';

  @override
  String restoreFailed(String error) {
    return 'Restore failed, nothing was changed: $error';
  }

  @override
  String fileSaved(String path) {
    return 'Saved: $path';
  }

  @override
  String get workersDelete => 'Delete';

  @override
  String workersDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get workersDeleteBody => 'This cannot be undone.';

  @override
  String workersHasRecordsTitle(String name) {
    return '$name has recorded hours';
  }

  @override
  String workersHasRecordsBody(String name) {
    return 'To keep the reports correct, a worker with recorded hours cannot be deleted. Make $name inactive instead: they can no longer clock in, and their hours stay in the reports.';
  }

  @override
  String get workersMakeInactive => 'Make inactive';
}
