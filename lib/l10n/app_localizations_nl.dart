// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get clockEnterCode => 'Voer je persoonlijke code in';

  @override
  String get clockOk => 'OK';

  @override
  String get clockClear => 'Wissen';

  @override
  String get clockBackspace => 'Verwijderen';

  @override
  String clockHello(String name) {
    return 'Hoi $name';
  }

  @override
  String get clockStatusNotClockedIn => 'Je bent niet ingeklokt';

  @override
  String get clockStatusWorking => 'Je bent aan het werk';

  @override
  String get clockStatusOnBreak => 'Je hebt pauze';

  @override
  String get clockActionClockIn => 'Inklokken';

  @override
  String get clockActionStartBreak => 'Pauze starten';

  @override
  String get clockActionEndBreak => 'Pauze beëindigen';

  @override
  String get clockActionClockOut => 'Uitklokken';

  @override
  String get clockDoneClockIn => 'Ingeklokt';

  @override
  String get clockDoneStartBreak => 'Pauze gestart';

  @override
  String get clockDoneEndBreak => 'Weer aan het werk';

  @override
  String get clockDoneClockOut => 'Uitgeklokt';

  @override
  String clockAtTime(String time) {
    return 'om $time';
  }

  @override
  String get clockInvalidCode => 'Onbekende code. Probeer het opnieuw.';

  @override
  String get clockCodeTooShort => 'Een code heeft 4 tot 6 cijfers.';

  @override
  String clockLocked(int seconds) {
    return 'Te veel verkeerde pogingen. Wacht $seconds seconden.';
  }

  @override
  String get clockDuplicate => 'Dit is zojuist al geregistreerd.';

  @override
  String get clockNotAllowed =>
      'Je status is veranderd. Voer je code opnieuw in.';

  @override
  String get clockError =>
      'Er ging iets mis. Probeer het opnieuw of meld het bij de eigenaar.';

  @override
  String get cancel => 'Annuleren';

  @override
  String get adminButton => 'Beheer';

  @override
  String get pinEnterTitle => 'Eigenaar-PIN';

  @override
  String get pinWrong => 'Onjuiste PIN.';

  @override
  String get pinSetupTitle => 'Kies een eigenaar-PIN';

  @override
  String get pinSetupHint => '4 tot 6 cijfers. Hiermee open je het beheer.';

  @override
  String get pinRepeatTitle => 'Herhaal de PIN';

  @override
  String get pinMismatch => 'De PIN-codes komen niet overeen. Begin opnieuw.';

  @override
  String get adminTitle => 'Beheer';

  @override
  String get adminLoadDemo => 'Demogegevens laden';

  @override
  String adminDemoLoaded(int workers, int shifts) {
    return 'Demogegevens geladen: $workers medewerkers, $shifts diensten.';
  }

  @override
  String adminDemoCodes(String codes) {
    return 'Democodes: $codes';
  }

  @override
  String get adminLanguage => 'Taal';

  @override
  String get adminBackToClock => 'Terug naar de klok';

  @override
  String get save => 'Opslaan';

  @override
  String get hourShort => 'uur';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navAttendance => 'Registraties';

  @override
  String get navWorkers => 'Medewerkers';

  @override
  String get navSettings => 'Instellingen';

  @override
  String get attentionTitle => 'Aandacht nodig';

  @override
  String get attentionNone =>
      'Niets te herstellen. Alle diensten zien er goed uit.';

  @override
  String get attentionFix => 'Bewerken';

  @override
  String get issueMissingClockOut => 'Vergeten uit te klokken';

  @override
  String get issueBreakNotEnded => 'Pauze nooit beëindigd';

  @override
  String get issueShiftOpenTooLong => 'Dienst te lang open';

  @override
  String get issueBreakTooLong => 'Erg lange pauze';

  @override
  String get issueNoBreak => 'Lange dienst zonder pauze';

  @override
  String get dashWorkingNow => 'Nu ingeklokt';

  @override
  String get dashOnBreak => 'Nu met pauze';

  @override
  String get dashTodayTotal => 'Betaalde uren vandaag tot nu toe';

  @override
  String get dashHoursPerWorker => 'Uren per medewerker';

  @override
  String get dashFlaggedExcluded =>
      'Diensten die hersteld moeten worden tellen pas mee na herstel.';

  @override
  String get colDate => 'Datum';

  @override
  String get colWorker => 'Medewerker';

  @override
  String get colStatus => 'Status';

  @override
  String get colToday => 'Vandaag';

  @override
  String get colThisMonth => 'Deze maand';

  @override
  String get colIn => 'In';

  @override
  String get colOut => 'Uit';

  @override
  String get colTotal => 'Totaal';

  @override
  String get colBreak => 'Pauze';

  @override
  String get colPaid => 'Betaald';

  @override
  String get statusOpen => 'open';

  @override
  String get badgeEdited => 'Bewerkt';

  @override
  String get allWorkers => 'Alle medewerkers';

  @override
  String get previousMonth => 'Vorige maand';

  @override
  String get nextMonth => 'Volgende maand';

  @override
  String get dateRange => 'Periode';

  @override
  String get attendanceAddShift => 'Dienst toevoegen';

  @override
  String get attendanceEmpty => 'Geen diensten in deze periode.';

  @override
  String attendanceSummary(int count, String paid, int excluded) {
    return '$count diensten · betaald $paid · $excluded telt niet mee (open of moet hersteld)';
  }

  @override
  String editorTitle(String name, String date) {
    return 'Dienst $name · $date';
  }

  @override
  String get editorNewTitle => 'Ontbrekende dienst toevoegen';

  @override
  String get editorNotFound => 'Deze dienst bestaat niet meer.';

  @override
  String get editorClockIn => 'Ingeklokt';

  @override
  String get editorClockOut => 'Uitgeklokt';

  @override
  String get editorChooseDate => 'Kies datum';

  @override
  String get editorStillWorking => 'Leeg = nog aan het werk';

  @override
  String get editorEnterRealClockOut =>
      'Vul de echte uitkloktijd in. Er is bewust geen voorstel.';

  @override
  String get editorBreaks => 'Pauzes';

  @override
  String get editorBreakStart => 'Pauze begin';

  @override
  String get editorBreakEnd => 'Pauze einde';

  @override
  String get editorAddBreak => 'Pauze toevoegen';

  @override
  String get editorDeleteBreak => 'Pauze verwijderen';

  @override
  String get editorNote => 'Notitie (optioneel)';

  @override
  String get editorReason => 'Reden van deze wijziging';

  @override
  String get editorReasonHelp =>
      'Verplicht. Wordt bewaard in de wijzigingsgeschiedenis.';

  @override
  String get editorReasonRequired => 'Vul een reden in voor deze wijziging.';

  @override
  String get editorPickWorker => 'Kies een medewerker.';

  @override
  String get editorClockInRequired =>
      'Datum en tijd van inklokken zijn verplicht.';

  @override
  String get editorIncomplete =>
      'Sommige tijden zijn niet compleet. Vul datum en tijd (UU:MM) in, of maak het veld leeg.';

  @override
  String get editorBreakNeedsStart => 'Een pauze heeft een begintijd nodig.';

  @override
  String get editorMarkCorrect => 'Markeren als correct';

  @override
  String get editorVoid => 'Dienst ongeldig maken';

  @override
  String get editorVoidTitle => 'Deze dienst ongeldig maken?';

  @override
  String get editorVoidBody =>
      'De dienst verdwijnt uit alle lijsten en totalen. Hij blijft in de wijzigingsgeschiedenis staan.';

  @override
  String get editorSaved => 'Opgeslagen.';

  @override
  String get editorVoided => 'Dienst ongeldig gemaakt.';

  @override
  String get editorHistory => 'Wijzigingsgeschiedenis';

  @override
  String get logCreated => 'Toegevoegd';

  @override
  String get logUpdated => 'Gewijzigd';

  @override
  String get logAcknowledged => 'Gemarkeerd als correct';

  @override
  String get logVoided => 'Ongeldig gemaakt';

  @override
  String get logBefore => 'Voor';

  @override
  String get logAfter => 'Na';

  @override
  String get valClockOutBeforeIn => 'Uitklokken moet na inklokken zijn.';

  @override
  String get valInFuture => 'Tijden kunnen niet in de toekomst liggen.';

  @override
  String get valBreakEndBeforeStart => 'Een pauze moet eindigen na het begin.';

  @override
  String get valBreakOutsideShift => 'Pauzes moeten binnen de dienst vallen.';

  @override
  String get valBreaksOverlap => 'Pauzes overlappen elkaar.';

  @override
  String get valOpenBreakClosedShift =>
      'Een afgesloten dienst kan geen pauze zonder eindtijd hebben.';

  @override
  String get valTwoOpenBreaks => 'Er kan maar één pauze tegelijk lopen.';

  @override
  String get valOverlapsOtherShift =>
      'Dit overlapt met een andere dienst van dezelfde medewerker.';

  @override
  String get workersAdd => 'Medewerker toevoegen';

  @override
  String get workersEdit => 'Medewerker bewerken';

  @override
  String get workersEmpty => 'Nog geen medewerkers. Voeg de eerste toe.';

  @override
  String get workersName => 'Naam';

  @override
  String get workersCode => 'Code';

  @override
  String get workersCodeHelp => '4 tot 6 cijfers, uniek';

  @override
  String get workersGenerate => 'Genereer';

  @override
  String get workersRate => 'Uurloon (optioneel)';

  @override
  String get workersRateHelp => 'Alleen ter referentie';

  @override
  String get workersRateInvalid => 'Vul een geldig bedrag in, bijv. 13,50.';

  @override
  String get workersActive => 'Actief';

  @override
  String get workersActiveHelp =>
      'Inactieve medewerkers kunnen niet inklokken. Hun registraties blijven bewaard.';

  @override
  String get workersInactive => 'Inactief';

  @override
  String get workersNameRequired => 'Vul een naam in.';

  @override
  String get workersCodeInvalid => 'De code moet 4 tot 6 cijfers zijn.';

  @override
  String get workersCodeTaken => 'Deze code is al in gebruik.';

  @override
  String get settingsGeneral => 'Algemeen';

  @override
  String get settingsRestaurantName => 'Naam restaurant';

  @override
  String get settingsRounding => 'Afronding';

  @override
  String get settingsRoundingHelp =>
      'Betaalde tijd per dienst wordt afgerond op de dichtstbijzijnde:';

  @override
  String get settingsRoundingNone => 'Geen';

  @override
  String get settingsLimits => 'Grenzen voor \'Aandacht nodig\'';

  @override
  String get settingsMaxOpenShift =>
      'Markeer een dienst die langer open is dan';

  @override
  String get settingsMaxBreak => 'Markeer een pauze langer dan';

  @override
  String get settingsNoBreakWarn =>
      'Waarschuw bij een dienst zonder pauze langer dan';

  @override
  String get settingsSecurity => 'Beveiliging';

  @override
  String get settingsChangePin => 'Eigenaar-PIN wijzigen';

  @override
  String get settingsCurrentPin => 'Huidige PIN';

  @override
  String get settingsNewPin => 'Nieuwe PIN';

  @override
  String get settingsPinChanged => 'Eigenaar-PIN gewijzigd.';

  @override
  String get settingsDemo => 'Demogegevens';

  @override
  String get navReports => 'Rapporten';

  @override
  String reportTitle(String month) {
    return 'Betaalde uren $month';
  }

  @override
  String reportGenerated(String date) {
    return 'Gemaakt op $date';
  }

  @override
  String reportRounding(int minutes) {
    return 'Betaalde tijd per dienst afgerond op $minutes min';
  }

  @override
  String get reportRoundingNone => 'Geen afronding';

  @override
  String reportExcludedNote(int count) {
    return '$count diensten zijn open of moeten hersteld worden en tellen niet mee.';
  }

  @override
  String get reportSummarySheet => 'Overzicht';

  @override
  String get reportShifts => 'Diensten';

  @override
  String get reportTotalTime => 'Totale tijd';

  @override
  String get reportBreakDeducted => 'Pauze afgetrokken';

  @override
  String get reportPaidHhMm => 'Betaald (u:mm)';

  @override
  String get reportPaidDecimal => 'Betaald (uren)';

  @override
  String get reportTotal => 'Totaal';

  @override
  String get reportRemark => 'Opmerking';

  @override
  String get reportNotCounted => 'telt niet mee';

  @override
  String get reportTapWorker => 'Tik op een medewerker om elke dag te zien.';

  @override
  String get reportExportExcel => 'Excel exporteren';

  @override
  String get reportExportPdf => 'PDF exporteren';

  @override
  String reportExportFailed(String error) {
    return 'Exporteren mislukt: $error';
  }

  @override
  String get reportFilePrefix => 'uren';

  @override
  String reportFixTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count diensten moeten hersteld worden',
      one: '1 dienst moet hersteld worden',
    );
    return '$_temp0';
  }

  @override
  String get reportFixBody =>
      'Open of gemarkeerde diensten tellen niet mee in de totalen. Herstel ze eerst, dan zijn de uren compleet.';

  @override
  String get reportGoFix => 'Nu herstellen';

  @override
  String get reportExportAnyway => 'Toch exporteren';

  @override
  String get backupTitle => 'Back-up';

  @override
  String get backupHelp =>
      'Een back-up is een kopie van alle gegevens. Bewaar hem in Bestanden, Google Drive of mail hem naar jezelf, zodat er niets verloren gaat als de tablet gereset wordt of de browsergegevens gewist worden.';

  @override
  String get backupMake => 'Back-up maken';

  @override
  String get backupNever => 'Nog geen back-up gemaakt.';

  @override
  String backupLast(String date) {
    return 'Laatste back-up: $date';
  }

  @override
  String get backupReminderTitle => 'Tijd voor een back-up';

  @override
  String get backupDone => 'Back-up gemaakt.';

  @override
  String backupFailed(String error) {
    return 'Back-up mislukt: $error';
  }

  @override
  String get restoreButton => 'Back-up terugzetten';

  @override
  String get restoreConfirmTitle => 'Deze back-up terugzetten?';

  @override
  String restoreConfirmBody(String file) {
    return 'Alle huidige gegevens op dit apparaat (medewerkers, diensten, instellingen) worden vervangen door \"$file\". Maak eerst een back-up als je twijfelt.';
  }

  @override
  String get restoreConfirm => 'Terugzetten';

  @override
  String get restoreInvalid => 'Dit bestand is geen ShiftClock-back-up.';

  @override
  String get restoreDone => 'Back-up teruggezet.';

  @override
  String restoreFailed(String error) {
    return 'Terugzetten mislukt, er is niets veranderd: $error';
  }

  @override
  String fileSaved(String path) {
    return 'Opgeslagen: $path';
  }

  @override
  String get workersDelete => 'Verwijderen';

  @override
  String workersDeleteTitle(String name) {
    return '$name verwijderen?';
  }

  @override
  String get workersDeleteBody => 'Dit kan niet ongedaan worden gemaakt.';

  @override
  String workersHasRecordsTitle(String name) {
    return '$name heeft geregistreerde uren';
  }

  @override
  String workersHasRecordsBody(String name) {
    return 'Om de rapporten kloppend te houden kan een medewerker met geregistreerde uren niet worden verwijderd. Maak $name inactief: dan kan $name niet meer inklokken en blijven de uren in de rapporten.';
  }

  @override
  String get workersMakeInactive => 'Inactief maken';
}
