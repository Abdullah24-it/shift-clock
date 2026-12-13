import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_nl.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('nl'),
  ];

  /// No description provided for @clockEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter your personal code'**
  String get clockEnterCode;

  /// No description provided for @clockOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get clockOk;

  /// No description provided for @clockClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clockClear;

  /// No description provided for @clockBackspace.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get clockBackspace;

  /// No description provided for @clockHello.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}'**
  String clockHello(String name);

  /// No description provided for @clockStatusNotClockedIn.
  ///
  /// In en, this message translates to:
  /// **'You are not clocked in'**
  String get clockStatusNotClockedIn;

  /// No description provided for @clockStatusWorking.
  ///
  /// In en, this message translates to:
  /// **'You are working'**
  String get clockStatusWorking;

  /// No description provided for @clockStatusOnBreak.
  ///
  /// In en, this message translates to:
  /// **'You are on a break'**
  String get clockStatusOnBreak;

  /// No description provided for @clockActionClockIn.
  ///
  /// In en, this message translates to:
  /// **'Clock in'**
  String get clockActionClockIn;

  /// No description provided for @clockActionStartBreak.
  ///
  /// In en, this message translates to:
  /// **'Start break'**
  String get clockActionStartBreak;

  /// No description provided for @clockActionEndBreak.
  ///
  /// In en, this message translates to:
  /// **'End break'**
  String get clockActionEndBreak;

  /// No description provided for @clockActionClockOut.
  ///
  /// In en, this message translates to:
  /// **'Clock out'**
  String get clockActionClockOut;

  /// No description provided for @clockDoneClockIn.
  ///
  /// In en, this message translates to:
  /// **'Clocked in'**
  String get clockDoneClockIn;

  /// No description provided for @clockDoneStartBreak.
  ///
  /// In en, this message translates to:
  /// **'Break started'**
  String get clockDoneStartBreak;

  /// No description provided for @clockDoneEndBreak.
  ///
  /// In en, this message translates to:
  /// **'Back to work'**
  String get clockDoneEndBreak;

  /// No description provided for @clockDoneClockOut.
  ///
  /// In en, this message translates to:
  /// **'Clocked out'**
  String get clockDoneClockOut;

  /// No description provided for @clockAtTime.
  ///
  /// In en, this message translates to:
  /// **'at {time}'**
  String clockAtTime(String time);

  /// No description provided for @clockInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'Unknown code. Please try again.'**
  String get clockInvalidCode;

  /// No description provided for @clockCodeTooShort.
  ///
  /// In en, this message translates to:
  /// **'A code has 4 to 6 digits.'**
  String get clockCodeTooShort;

  /// No description provided for @clockLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong attempts. Please wait {seconds} seconds.'**
  String clockLocked(int seconds);

  /// No description provided for @clockDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This was already recorded a moment ago.'**
  String get clockDuplicate;

  /// No description provided for @clockNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Your status has changed. Please enter your code again.'**
  String get clockNotAllowed;

  /// No description provided for @clockError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again or tell the owner.'**
  String get clockError;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @adminButton.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get adminButton;

  /// No description provided for @pinEnterTitle.
  ///
  /// In en, this message translates to:
  /// **'Owner PIN'**
  String get pinEnterTitle;

  /// No description provided for @pinWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN.'**
  String get pinWrong;

  /// No description provided for @pinSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an owner PIN'**
  String get pinSetupTitle;

  /// No description provided for @pinSetupHint.
  ///
  /// In en, this message translates to:
  /// **'4 to 6 digits. You need it to open the admin area.'**
  String get pinSetupHint;

  /// No description provided for @pinRepeatTitle.
  ///
  /// In en, this message translates to:
  /// **'Repeat the PIN'**
  String get pinRepeatTitle;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The PINs do not match. Start again.'**
  String get pinMismatch;

  /// No description provided for @adminTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get adminTitle;

  /// No description provided for @adminLoadDemo.
  ///
  /// In en, this message translates to:
  /// **'Load demo data'**
  String get adminLoadDemo;

  /// No description provided for @adminDemoLoaded.
  ///
  /// In en, this message translates to:
  /// **'Demo data loaded: {workers} workers, {shifts} shifts.'**
  String adminDemoLoaded(int workers, int shifts);

  /// No description provided for @adminDemoCodes.
  ///
  /// In en, this message translates to:
  /// **'Demo codes: {codes}'**
  String adminDemoCodes(String codes);

  /// No description provided for @adminLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get adminLanguage;

  /// No description provided for @adminBackToClock.
  ///
  /// In en, this message translates to:
  /// **'Back to clock'**
  String get adminBackToClock;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @hourShort.
  ///
  /// In en, this message translates to:
  /// **'hour'**
  String get hourShort;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get navAttendance;

  /// No description provided for @navWorkers.
  ///
  /// In en, this message translates to:
  /// **'Workers'**
  String get navWorkers;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @attentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get attentionTitle;

  /// No description provided for @attentionNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing to fix. All shifts look fine.'**
  String get attentionNone;

  /// No description provided for @attentionFix.
  ///
  /// In en, this message translates to:
  /// **'Edit/Fix'**
  String get attentionFix;

  /// No description provided for @issueMissingClockOut.
  ///
  /// In en, this message translates to:
  /// **'Forgot to clock out'**
  String get issueMissingClockOut;

  /// No description provided for @issueBreakNotEnded.
  ///
  /// In en, this message translates to:
  /// **'Break never ended'**
  String get issueBreakNotEnded;

  /// No description provided for @issueShiftOpenTooLong.
  ///
  /// In en, this message translates to:
  /// **'Shift open too long'**
  String get issueShiftOpenTooLong;

  /// No description provided for @issueBreakTooLong.
  ///
  /// In en, this message translates to:
  /// **'Very long break'**
  String get issueBreakTooLong;

  /// No description provided for @issueNoBreak.
  ///
  /// In en, this message translates to:
  /// **'Long shift without break'**
  String get issueNoBreak;

  /// No description provided for @dashWorkingNow.
  ///
  /// In en, this message translates to:
  /// **'Clocked in now'**
  String get dashWorkingNow;

  /// No description provided for @dashOnBreak.
  ///
  /// In en, this message translates to:
  /// **'On break now'**
  String get dashOnBreak;

  /// No description provided for @dashTodayTotal.
  ///
  /// In en, this message translates to:
  /// **'Paid hours today so far'**
  String get dashTodayTotal;

  /// No description provided for @dashHoursPerWorker.
  ///
  /// In en, this message translates to:
  /// **'Hours per worker'**
  String get dashHoursPerWorker;

  /// No description provided for @dashFlaggedExcluded.
  ///
  /// In en, this message translates to:
  /// **'Shifts that need fixing are not counted until fixed.'**
  String get dashFlaggedExcluded;

  /// No description provided for @colDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get colDate;

  /// No description provided for @colWorker.
  ///
  /// In en, this message translates to:
  /// **'Worker'**
  String get colWorker;

  /// No description provided for @colStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get colStatus;

  /// No description provided for @colToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get colToday;

  /// No description provided for @colThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get colThisMonth;

  /// No description provided for @colIn.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get colIn;

  /// No description provided for @colOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get colOut;

  /// No description provided for @colTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get colTotal;

  /// No description provided for @colBreak.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get colBreak;

  /// No description provided for @colPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get colPaid;

  /// No description provided for @statusOpen.
  ///
  /// In en, this message translates to:
  /// **'open'**
  String get statusOpen;

  /// No description provided for @badgeEdited.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get badgeEdited;

  /// No description provided for @allWorkers.
  ///
  /// In en, this message translates to:
  /// **'All workers'**
  String get allWorkers;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get dateRange;

  /// No description provided for @attendanceAddShift.
  ///
  /// In en, this message translates to:
  /// **'Add shift'**
  String get attendanceAddShift;

  /// No description provided for @attendanceEmpty.
  ///
  /// In en, this message translates to:
  /// **'No shifts in this period.'**
  String get attendanceEmpty;

  /// No description provided for @attendanceSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} shifts · paid {paid} · {excluded} not counted (open or needs fixing)'**
  String attendanceSummary(int count, String paid, int excluded);

  /// No description provided for @editorTitle.
  ///
  /// In en, this message translates to:
  /// **'Shift {name} · {date}'**
  String editorTitle(String name, String date);

  /// No description provided for @editorNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Add missing shift'**
  String get editorNewTitle;

  /// No description provided for @editorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This shift no longer exists.'**
  String get editorNotFound;

  /// No description provided for @editorClockIn.
  ///
  /// In en, this message translates to:
  /// **'Clock in'**
  String get editorClockIn;

  /// No description provided for @editorClockOut.
  ///
  /// In en, this message translates to:
  /// **'Clock out'**
  String get editorClockOut;

  /// No description provided for @editorChooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose date'**
  String get editorChooseDate;

  /// No description provided for @editorStillWorking.
  ///
  /// In en, this message translates to:
  /// **'Empty = still working'**
  String get editorStillWorking;

  /// No description provided for @editorEnterRealClockOut.
  ///
  /// In en, this message translates to:
  /// **'Enter the actual clock-out time. There is no suggestion on purpose.'**
  String get editorEnterRealClockOut;

  /// No description provided for @editorBreaks.
  ///
  /// In en, this message translates to:
  /// **'Breaks'**
  String get editorBreaks;

  /// No description provided for @editorBreakStart.
  ///
  /// In en, this message translates to:
  /// **'Break start'**
  String get editorBreakStart;

  /// No description provided for @editorBreakEnd.
  ///
  /// In en, this message translates to:
  /// **'Break end'**
  String get editorBreakEnd;

  /// No description provided for @editorAddBreak.
  ///
  /// In en, this message translates to:
  /// **'Add break'**
  String get editorAddBreak;

  /// No description provided for @editorDeleteBreak.
  ///
  /// In en, this message translates to:
  /// **'Delete break'**
  String get editorDeleteBreak;

  /// No description provided for @editorNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get editorNote;

  /// No description provided for @editorReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for this change'**
  String get editorReason;

  /// No description provided for @editorReasonHelp.
  ///
  /// In en, this message translates to:
  /// **'Required. Saved in the edit history.'**
  String get editorReasonHelp;

  /// No description provided for @editorReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a reason for this change.'**
  String get editorReasonRequired;

  /// No description provided for @editorPickWorker.
  ///
  /// In en, this message translates to:
  /// **'Choose a worker.'**
  String get editorPickWorker;

  /// No description provided for @editorClockInRequired.
  ///
  /// In en, this message translates to:
  /// **'Clock-in date and time are required.'**
  String get editorClockInRequired;

  /// No description provided for @editorIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Some times are incomplete. Fill in both date and time (HH:MM), or clear the field.'**
  String get editorIncomplete;

  /// No description provided for @editorBreakNeedsStart.
  ///
  /// In en, this message translates to:
  /// **'A break needs a start time.'**
  String get editorBreakNeedsStart;

  /// No description provided for @editorMarkCorrect.
  ///
  /// In en, this message translates to:
  /// **'Mark as correct'**
  String get editorMarkCorrect;

  /// No description provided for @editorVoid.
  ///
  /// In en, this message translates to:
  /// **'Void shift'**
  String get editorVoid;

  /// No description provided for @editorVoidTitle.
  ///
  /// In en, this message translates to:
  /// **'Void this shift?'**
  String get editorVoidTitle;

  /// No description provided for @editorVoidBody.
  ///
  /// In en, this message translates to:
  /// **'The shift is removed from all lists and totals. It stays in the edit history.'**
  String get editorVoidBody;

  /// No description provided for @editorSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get editorSaved;

  /// No description provided for @editorVoided.
  ///
  /// In en, this message translates to:
  /// **'Shift voided.'**
  String get editorVoided;

  /// No description provided for @editorHistory.
  ///
  /// In en, this message translates to:
  /// **'Edit history'**
  String get editorHistory;

  /// No description provided for @logCreated.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get logCreated;

  /// No description provided for @logUpdated.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get logUpdated;

  /// No description provided for @logAcknowledged.
  ///
  /// In en, this message translates to:
  /// **'Marked as correct'**
  String get logAcknowledged;

  /// No description provided for @logVoided.
  ///
  /// In en, this message translates to:
  /// **'Voided'**
  String get logVoided;

  /// No description provided for @logBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get logBefore;

  /// No description provided for @logAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get logAfter;

  /// No description provided for @valClockOutBeforeIn.
  ///
  /// In en, this message translates to:
  /// **'Clock-out must be after clock-in.'**
  String get valClockOutBeforeIn;

  /// No description provided for @valInFuture.
  ///
  /// In en, this message translates to:
  /// **'Times cannot be in the future.'**
  String get valInFuture;

  /// No description provided for @valBreakEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'A break must end after it starts.'**
  String get valBreakEndBeforeStart;

  /// No description provided for @valBreakOutsideShift.
  ///
  /// In en, this message translates to:
  /// **'Breaks must be within the shift.'**
  String get valBreakOutsideShift;

  /// No description provided for @valBreaksOverlap.
  ///
  /// In en, this message translates to:
  /// **'Breaks overlap each other.'**
  String get valBreaksOverlap;

  /// No description provided for @valOpenBreakClosedShift.
  ///
  /// In en, this message translates to:
  /// **'A finished shift cannot have a break without an end time.'**
  String get valOpenBreakClosedShift;

  /// No description provided for @valTwoOpenBreaks.
  ///
  /// In en, this message translates to:
  /// **'Only one break can be running.'**
  String get valTwoOpenBreaks;

  /// No description provided for @valOverlapsOtherShift.
  ///
  /// In en, this message translates to:
  /// **'This overlaps another shift of the same worker.'**
  String get valOverlapsOtherShift;

  /// No description provided for @workersAdd.
  ///
  /// In en, this message translates to:
  /// **'Add worker'**
  String get workersAdd;

  /// No description provided for @workersEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit worker'**
  String get workersEdit;

  /// No description provided for @workersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No workers yet. Add the first one.'**
  String get workersEmpty;

  /// No description provided for @workersName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get workersName;

  /// No description provided for @workersCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get workersCode;

  /// No description provided for @workersCodeHelp.
  ///
  /// In en, this message translates to:
  /// **'4 to 6 digits, unique'**
  String get workersCodeHelp;

  /// No description provided for @workersGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get workersGenerate;

  /// No description provided for @workersRate.
  ///
  /// In en, this message translates to:
  /// **'Hourly rate (optional)'**
  String get workersRate;

  /// No description provided for @workersRateHelp.
  ///
  /// In en, this message translates to:
  /// **'For reference only'**
  String get workersRateHelp;

  /// No description provided for @workersRateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount, e.g. 13,50.'**
  String get workersRateInvalid;

  /// No description provided for @workersActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get workersActive;

  /// No description provided for @workersActiveHelp.
  ///
  /// In en, this message translates to:
  /// **'Inactive workers cannot clock in. Their records are kept.'**
  String get workersActiveHelp;

  /// No description provided for @workersInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get workersInactive;

  /// No description provided for @workersNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get workersNameRequired;

  /// No description provided for @workersCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The code must be 4 to 6 digits.'**
  String get workersCodeInvalid;

  /// No description provided for @workersCodeTaken.
  ///
  /// In en, this message translates to:
  /// **'This code is already in use.'**
  String get workersCodeTaken;

  /// No description provided for @settingsGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneral;

  /// No description provided for @settingsRestaurantName.
  ///
  /// In en, this message translates to:
  /// **'Restaurant name'**
  String get settingsRestaurantName;

  /// No description provided for @settingsRounding.
  ///
  /// In en, this message translates to:
  /// **'Rounding'**
  String get settingsRounding;

  /// No description provided for @settingsRoundingHelp.
  ///
  /// In en, this message translates to:
  /// **'Paid time per shift is rounded to the nearest:'**
  String get settingsRoundingHelp;

  /// No description provided for @settingsRoundingNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get settingsRoundingNone;

  /// No description provided for @settingsLimits.
  ///
  /// In en, this message translates to:
  /// **'Needs attention limits'**
  String get settingsLimits;

  /// No description provided for @settingsMaxOpenShift.
  ///
  /// In en, this message translates to:
  /// **'Flag a shift open longer than'**
  String get settingsMaxOpenShift;

  /// No description provided for @settingsMaxBreak.
  ///
  /// In en, this message translates to:
  /// **'Flag a break longer than'**
  String get settingsMaxBreak;

  /// No description provided for @settingsNoBreakWarn.
  ///
  /// In en, this message translates to:
  /// **'Warn about a shift without break longer than'**
  String get settingsNoBreakWarn;

  /// No description provided for @settingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecurity;

  /// No description provided for @settingsChangePin.
  ///
  /// In en, this message translates to:
  /// **'Change owner PIN'**
  String get settingsChangePin;

  /// No description provided for @settingsCurrentPin.
  ///
  /// In en, this message translates to:
  /// **'Current PIN'**
  String get settingsCurrentPin;

  /// No description provided for @settingsNewPin.
  ///
  /// In en, this message translates to:
  /// **'New PIN'**
  String get settingsNewPin;

  /// No description provided for @settingsPinChanged.
  ///
  /// In en, this message translates to:
  /// **'Owner PIN changed.'**
  String get settingsPinChanged;

  /// No description provided for @settingsDemo.
  ///
  /// In en, this message translates to:
  /// **'Demo data'**
  String get settingsDemo;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Paid hours {month}'**
  String reportTitle(String month);

  /// No description provided for @reportGenerated.
  ///
  /// In en, this message translates to:
  /// **'Generated {date}'**
  String reportGenerated(String date);

  /// No description provided for @reportRounding.
  ///
  /// In en, this message translates to:
  /// **'Paid time per shift rounded to the nearest {minutes} min'**
  String reportRounding(int minutes);

  /// No description provided for @reportRoundingNone.
  ///
  /// In en, this message translates to:
  /// **'No rounding'**
  String get reportRoundingNone;

  /// No description provided for @reportExcludedNote.
  ///
  /// In en, this message translates to:
  /// **'{count} shifts are open or need fixing and are not included.'**
  String reportExcludedNote(int count);

  /// No description provided for @reportSummarySheet.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get reportSummarySheet;

  /// No description provided for @reportShifts.
  ///
  /// In en, this message translates to:
  /// **'Shifts'**
  String get reportShifts;

  /// No description provided for @reportTotalTime.
  ///
  /// In en, this message translates to:
  /// **'Total time'**
  String get reportTotalTime;

  /// No description provided for @reportBreakDeducted.
  ///
  /// In en, this message translates to:
  /// **'Break deducted'**
  String get reportBreakDeducted;

  /// No description provided for @reportPaidHhMm.
  ///
  /// In en, this message translates to:
  /// **'Paid (h:mm)'**
  String get reportPaidHhMm;

  /// No description provided for @reportPaidDecimal.
  ///
  /// In en, this message translates to:
  /// **'Paid (hours)'**
  String get reportPaidDecimal;

  /// No description provided for @reportTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get reportTotal;

  /// No description provided for @reportRemark.
  ///
  /// In en, this message translates to:
  /// **'Remark'**
  String get reportRemark;

  /// No description provided for @reportNotCounted.
  ///
  /// In en, this message translates to:
  /// **'not counted'**
  String get reportNotCounted;

  /// No description provided for @reportTapWorker.
  ///
  /// In en, this message translates to:
  /// **'Tap a worker to see each day.'**
  String get reportTapWorker;

  /// No description provided for @reportExportExcel.
  ///
  /// In en, this message translates to:
  /// **'Export Excel'**
  String get reportExportExcel;

  /// No description provided for @reportExportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get reportExportPdf;

  /// No description provided for @reportExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String reportExportFailed(String error);

  /// No description provided for @reportFilePrefix.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get reportFilePrefix;

  /// No description provided for @reportFixTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 shift needs fixing} other{{count} shifts need fixing}}'**
  String reportFixTitle(int count);

  /// No description provided for @reportFixBody.
  ///
  /// In en, this message translates to:
  /// **'Open or flagged shifts are not in the totals. Fix them first so the hours are complete.'**
  String get reportFixBody;

  /// No description provided for @reportGoFix.
  ///
  /// In en, this message translates to:
  /// **'Go fix them'**
  String get reportGoFix;

  /// No description provided for @reportExportAnyway.
  ///
  /// In en, this message translates to:
  /// **'Export anyway'**
  String get reportExportAnyway;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupTitle;

  /// No description provided for @backupHelp.
  ///
  /// In en, this message translates to:
  /// **'A backup is a copy of all data. Save it to Files, Google Drive or email it to yourself, so nothing is lost if the tablet is reset or the browser data is cleared.'**
  String get backupHelp;

  /// No description provided for @backupMake.
  ///
  /// In en, this message translates to:
  /// **'Make backup'**
  String get backupMake;

  /// No description provided for @backupNever.
  ///
  /// In en, this message translates to:
  /// **'No backup made yet.'**
  String get backupNever;

  /// No description provided for @backupLast.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}'**
  String backupLast(String date);

  /// No description provided for @backupReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for a backup'**
  String get backupReminderTitle;

  /// No description provided for @backupDone.
  ///
  /// In en, this message translates to:
  /// **'Backup created.'**
  String get backupDone;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed: {error}'**
  String backupFailed(String error);

  /// No description provided for @restoreButton.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get restoreButton;

  /// No description provided for @restoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get restoreConfirmTitle;

  /// No description provided for @restoreConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'All current data on this device (workers, shifts, settings) is replaced by \"{file}\". Make a backup first if you are not sure.'**
  String restoreConfirmBody(String file);

  /// No description provided for @restoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreConfirm;

  /// No description provided for @restoreInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file is not a ShiftClock backup.'**
  String get restoreInvalid;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Backup restored.'**
  String get restoreDone;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed, nothing was changed: {error}'**
  String restoreFailed(String error);

  /// After saving an export on a computer.
  ///
  /// In en, this message translates to:
  /// **'Saved: {path}'**
  String fileSaved(String path);

  /// No description provided for @workersDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get workersDelete;

  /// No description provided for @workersDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String workersDeleteTitle(String name);

  /// No description provided for @workersDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get workersDeleteBody;

  /// No description provided for @workersHasRecordsTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} has recorded hours'**
  String workersHasRecordsTitle(String name);

  /// No description provided for @workersHasRecordsBody.
  ///
  /// In en, this message translates to:
  /// **'To keep the reports correct, a worker with recorded hours cannot be deleted. Make {name} inactive instead: they can no longer clock in, and their hours stay in the reports.'**
  String workersHasRecordsBody(String name);

  /// No description provided for @workersMakeInactive.
  ///
  /// In en, this message translates to:
  /// **'Make inactive'**
  String get workersMakeInactive;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'nl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'nl':
      return AppLocalizationsNl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
