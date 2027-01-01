// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Aquarist PRO';

  @override
  String get loginWelcome => 'Willkommen zurück';

  @override
  String get createAccount => 'Konto erstellen';

  @override
  String get loginSubtitle =>
      'Melde dich an, um zu deinem Aquarium zurückzukehren.';

  @override
  String get registerSubtitle =>
      'Starte mit Sicherheit in die Pflege deines Aquariums.';

  @override
  String get email => 'E-Mail-Adresse';

  @override
  String get emailRequired => 'Gib deine E-Mail-Adresse ein.';

  @override
  String get password => 'Passwort';

  @override
  String get confirmPassword => 'Passwort bestätigen';

  @override
  String get login => 'Anmelden';

  @override
  String get signInWithGoogle => 'Mit Google anmelden';

  @override
  String get orContinueWith => 'oder weiter mit';

  @override
  String get signedInAccount => 'Angemeldetes Konto';

  @override
  String get googleSignInConfigurationError =>
      'Google-Anmeldung ist für diese App nicht konfiguriert. Konfiguriere die Google-OAuth-Clients in Firebase und gib die Web-Client-ID beim Build an.';

  @override
  String get googleSignInUnsupported =>
      'Google-Anmeldung ist auf dieser Plattform nicht verfügbar.';

  @override
  String get googleSignInFailed =>
      'Google-Anmeldung fehlgeschlagen. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get googleConfigurationHint =>
      'Für die Google-Anmeldung werden der aktivierte Google-Anbieter in Firebase Authentication, die Android-SHA-Fingerabdrücke und eine Web-OAuth-Client-ID benötigt. Für iOS konfiguriere den iOS-OAuth-Client und das URL-Schema.';

  @override
  String get googleDiagnosticTitle => 'Diagnose Google-Anmeldung';

  @override
  String get googleDiagnosticCopy => 'Diagnose kopieren';

  @override
  String get googleDiagnosticCopied => 'Diagnose kopiert.';

  @override
  String get forgotPassword => 'Passwort vergessen?';

  @override
  String get alreadyHaveAccount => 'Ich habe bereits ein Konto';

  @override
  String get createNewAccount => 'Neues Konto erstellen';

  @override
  String get dashboard => 'Übersicht';

  @override
  String get journal => 'Tagebuch';

  @override
  String get tools => 'Werkzeuge';

  @override
  String get profile => 'Profil';

  @override
  String get notifications => 'Benachrichtigungen';

  @override
  String get settings => 'Einstellungen';

  @override
  String get theme => 'App-Design';

  @override
  String get language => 'App-Sprache';

  @override
  String get system => 'System';

  @override
  String get light => 'Hell';

  @override
  String get dark => 'Dunkel';

  @override
  String get polish => 'Polski (PL)';

  @override
  String get english => 'English (EN)';

  @override
  String get german => 'Deutsch (DE)';

  @override
  String get activeAquarium => 'Aktives Aquarium';

  @override
  String get addNewAquarium => 'Neues Aquarium hinzufügen';

  @override
  String get freePlan => 'Free-Tarif: 1 Aquarium';

  @override
  String get proPlan => 'PRO-Tarif: unbegrenzte Aquarien';

  @override
  String get aquariumManagement => 'Aquarien und Besatz';

  @override
  String get fauna => 'Fauna';

  @override
  String get flora => 'Flora';

  @override
  String get searchSpecies => 'Art oder Sorte suchen';

  @override
  String get invalidEmail => 'Die E-Mail-Adresse ist ungültig.';

  @override
  String get invalidCredentials => 'Ungültige E-Mail oder falsches Passwort.';

  @override
  String get userDisabled => 'Dieses Konto wurde deaktiviert.';

  @override
  String get emailAlreadyInUse =>
      'Ein Konto mit dieser E-Mail existiert bereits.';

  @override
  String get networkError =>
      'Keine Internetverbindung. Prüfe dein Netzwerk und versuche es erneut.';

  @override
  String get authError =>
      'Es gab ein Problem bei der Anmeldung. Versuche es erneut.';

  @override
  String get passwordTooShort =>
      'Das Passwort muss mindestens 6 Zeichen lang sein.';

  @override
  String get passwordsMustMatch => 'Die Passwörter müssen übereinstimmen.';

  @override
  String get yourDashboard => 'Deine Übersicht';

  @override
  String get dashboardSubtitle => 'Alles Wichtige für dein Aquarium.';

  @override
  String get appUpdateTitle => 'Eine neue Version ist verfügbar';

  @override
  String get appUpdateDescription =>
      'Aktualisiere Aquarist PRO für die neuesten Fehlerbehebungen und Verbesserungen.';

  @override
  String get appUpdateRequiredTitle => 'Update erforderlich';

  @override
  String get appUpdateRequiredDescription =>
      'Diese App-Version muss aktualisiert werden, um sicher fortzufahren.';

  @override
  String appUpdateVersion(String version) {
    return 'Version $version';
  }

  @override
  String appUpdateBuild(int build) {
    return 'Build $build';
  }

  @override
  String get laterAction => 'Später';

  @override
  String get updateNowAction => 'Aktualisieren';

  @override
  String get appUpdateDownloading =>
      'Das Update wird heruntergeladen. Du kannst die App weiter nutzen.';

  @override
  String get appUpdateStoreOpened =>
      'Google Play wurde geöffnet. Führe das Update im Store fort.';

  @override
  String get appUpdateStoreOpenedAppStore =>
      'Der App Store wurde geöffnet. Führe das Update im Store fort.';

  @override
  String get appUpdateStartFailed =>
      'Das Update konnte nicht gestartet werden. Prüfe Google Play und versuche es erneut.';

  @override
  String get appUpdateStartFailedAppStore =>
      'Das Update konnte nicht gestartet werden. Prüfe den App Store und versuche es erneut.';

  @override
  String get appUpdateCheckAction => 'Nach Updates suchen';

  @override
  String get appUpdateCheckSubtitle =>
      'Prüfen, ob du die neueste Version nutzt';

  @override
  String get appUpdateLatest => 'Du hast die neueste Version der App';

  @override
  String get appUpdateCheckFailed =>
      'Updates konnten nicht geprüft werden. Versuche es erneut.';

  @override
  String get appUpdateUnsupported =>
      'Die Update-Prüfung ist auf Android und iOS verfügbar.';

  @override
  String get appUpdateCheckInProgress => 'Eine Update-Prüfung läuft bereits.';

  @override
  String get helloUser => 'Hallo, Slawek! 👋';

  @override
  String get noNewNotifications => 'Keine neuen Benachrichtigungen';

  @override
  String get aquariumStatus => 'Aquarienstatus';

  @override
  String get lastTest => 'Letzter Test';

  @override
  String get noData => 'Keine Daten';

  @override
  String get addFirstTest => 'Ersten Test hinzufügen';

  @override
  String parametersCount(int count) {
    return '$count gemessene Parameter';
  }

  @override
  String get waterChange => 'Wasserwechsel';

  @override
  String get waterChangeLiters => 'Liter';

  @override
  String get waterChangePercent => 'Prozent';

  @override
  String waterChangeEquivalent(String liters) {
    return '≈ $liters L';
  }

  @override
  String get waterChangeSimulatorTitle => 'Wasserwechsel-Simulator';

  @override
  String get waterChangeSimulatorDescription =>
      'Prüfe Wechselmenge und geschätzte NO3-Reduzierung vor dem Wasserwechsel.';

  @override
  String get waterChangeAmount => 'Wechselmenge';

  @override
  String get waterChangeLitersToReplace => 'Zu wechselndes Wasser';

  @override
  String get waterChangeNo3Preview => 'Geschätzte NO3-Wirkung';

  @override
  String get waterChangeCurrentNo3 => 'NO3 vorher';

  @override
  String get waterChangeCurrentNo3Hint => 'Letzter Messwert';

  @override
  String get waterChangeReplacementNo3 => 'NO3 im Wechselwasser';

  @override
  String get waterChangeReplacementHint => 'Standard: 0';

  @override
  String get waterChangeBefore => 'Vorher';

  @override
  String get waterChangeAfter => 'Nach dem Wechsel';

  @override
  String get waterChangeSimulatorMissingVolume =>
      'Liter können nicht berechnet werden – ergänze das Nettovolumen des Aquariums.';

  @override
  String get waterChangeSimulatorMissingNo3 =>
      'Gib gültige NO3-Werte ein, um die Verdünnung zu berechnen.';

  @override
  String get waterChangeSimulatorZeroChange =>
      'Wähle mehr als 0 %, um die Konzentrationsänderung zu sehen.';

  @override
  String get waterChangeSimulatorRoutineAdvice =>
      'Ein Routinewechsel. Fülle das angeglichene Frischwasser langsam ein.';

  @override
  String get waterChangeSimulatorCautionAdvice =>
      'Ein großer Wechsel – gleiche Temperatur und Wasserwerte an und beobachte den Besatz.';

  @override
  String get waterChangeSimulatorLargeAdvice =>
      'Ein sehr großer Wechsel erhöht das Risiko starker Werteschwankungen. Erwäge kleinere Teilwechsel.';

  @override
  String get waterChangeSimulatorNotes => 'Notiz zum Wasserwechsel';

  @override
  String get waterChangeSaveAction => 'Wasserwechsel speichern';

  @override
  String get waterChangeSaved =>
      'Der Wasserwechsel wurde im Verlauf gespeichert.';

  @override
  String get waterChangeSavedLocal =>
      'Wasserwechsel hinzugefügt. Der Verlauf wird synchronisiert, sobald eine Verbindung besteht.';

  @override
  String waterChangeSaveFailed(String error) {
    return 'Wasserwechsel konnte nicht gespeichert werden: $error';
  }

  @override
  String waterChangeSimulatorSavedNote(int percent) {
    return '$percent % Wasserwechsel aus dem Simulator';
  }

  @override
  String get saving => 'Speichern…';

  @override
  String get vacationModeTitle => 'Urlaub / Abwesenheit';

  @override
  String get vacationModeDescription =>
      'Bereite dein Aquarium und eine einfache Anleitung für die Urlaubsvertretung vor.';

  @override
  String get vacationOpenMode => 'Urlaub vorbereiten';

  @override
  String get vacationDurationTitle => 'Dauer der Abwesenheit';

  @override
  String get vacationDurationShort => '2–3 Tage';

  @override
  String get vacationDurationWeek => '1 Woche';

  @override
  String get vacationDurationLong => '2 Wochen';

  @override
  String get vacationChecklistTitle => 'Checkliste vor der Abreise';

  @override
  String vacationChecklistProgress(int done, int total) {
    return 'Erledigt: $done von $total';
  }

  @override
  String get vacationLongStayHint => 'Empfohlen bei längerer Abwesenheit.';

  @override
  String get vacationCheckWater =>
      'Einen kleinen Wasserwechsel durchführen und die Wasserwerte prüfen.';

  @override
  String get vacationCheckFilter =>
      'Filterdurchfluss und Medien prüfen, ohne die biologische Filterung komplett auszuwaschen.';

  @override
  String get vacationCheckHeater =>
      'Prüfen, ob der Heizer funktioniert und die Temperatur stabil ist.';

  @override
  String get vacationCheckAeration =>
      'Belüftung, Pumpe und freien Wasserdurchfluss kontrollieren.';

  @override
  String get vacationCheckWaterLevel =>
      'Wasser nachfüllen und den Soll-Wasserstand markieren.';

  @override
  String get vacationCheckFeed =>
      'Futterportionen abmessen und nach Tagen beschriften.';

  @override
  String get vacationCheckEquipment =>
      'Zeitschaltuhr, Kabel und Technik klar beschriften.';

  @override
  String get vacationCheckLongVisit =>
      'Eine kurze Kontrolle etwa zur Hälfte der Reise organisieren.';

  @override
  String get vacationCheckEmergencyContact =>
      'Telefonnummer und klare Anweisungen für Notfälle hinterlassen.';

  @override
  String get vacationCaretakerTitle => 'Anleitung für die Betreuung';

  @override
  String get vacationCopyInstruction => 'Anleitung kopieren';

  @override
  String get vacationShareInstruction => 'Teilen';

  @override
  String get vacationInstructionCopied => 'Die Anleitung wurde kopiert.';

  @override
  String get vacationInstructionCopyFailed =>
      'Anleitung konnte nicht kopiert werden. Bitte manuell markieren und kopieren.';

  @override
  String vacationInstructionTitle(String name, int days) {
    return 'Pflegeanleitung — $name ($days Tage)';
  }

  @override
  String vacationInstructionProfile(
    String volume,
    String type,
    String temperature,
  ) {
    return 'Aquarium: $volume L, Typ: $type, Zieltemperatur: $temperature.';
  }

  @override
  String get vacationInstructionUnknownProfile =>
      'Volumen oder Temperatur ist unvollständig. Bitte vor der Abreise in der App prüfen.';

  @override
  String vacationInstructionStock(String names) {
    return 'Besatz: $names.';
  }

  @override
  String vacationInstructionBeforeLeaving(String tasks) {
    return 'Vor der Abreise erledigt: $tasks.';
  }

  @override
  String get vacationDoneWater => 'kleiner Wasserwechsel und Wassertest';

  @override
  String get vacationDoneFilter => 'Filterkontrolle';

  @override
  String get vacationDoneHeater => 'Heizer- und Temperaturkontrolle';

  @override
  String get vacationDoneAeration => 'Belüftung und Strömung geprüft';

  @override
  String get vacationDoneWaterLevel => 'Wasserstand aufgefüllt';

  @override
  String get vacationDoneFeed => 'Futterportionen vorbereitet';

  @override
  String get vacationDoneEquipment => 'Technik beschriftet';

  @override
  String get vacationDoneLongVisit => 'Zwischenkontrolle organisiert';

  @override
  String get vacationDoneEmergencyContact =>
      'Notfallnummer und Hinweise hinterlassen';

  @override
  String get vacationCaretakerDetailsTitle => 'Angaben für die Betreuung';

  @override
  String get vacationPhoneLabel => 'Notfall-Telefonnummer';

  @override
  String get vacationNotesLabel => 'Weitere Hinweise / Fütterung';

  @override
  String vacationInstructionNotes(String notes) {
    return 'Weitere Hinweise: $notes';
  }

  @override
  String get vacationInstructionDaily =>
      'Prüfe täglich, ob die Fische normal atmen, der Filter läuft und die Heizung normal arbeitet. Keine Einstellungen verändern.';

  @override
  String get vacationInstructionFeeding => 'Fütterung:';

  @override
  String get vacationInstructionFeedShort =>
      'Kurzer Urlaub: nur eine vorbereitete Portion pro Tag füttern. 1–2 Tage ohne Futter sind meist sicherer als Überfüttern.';

  @override
  String get vacationInstructionFeedWeek =>
      'Eine Woche: nur die für den jeweiligen Tag markierte Portion geben. Wenn nicht gefressen wird, nicht nachfüttern.';

  @override
  String get vacationInstructionFeedLong =>
      'Längerer Urlaub: nur kleine, abgemessene Portionen füttern. Zur Hälfte der Zeit sollte jemand nach dem Becken sehen.';

  @override
  String get vacationInstructionEmergency =>
      'Wenn der Filter steht, das Wasser deutlich trüb ist oder viele Fische an der Oberfläche hängen: nicht alles Wasser wechseln, sondern sofort anrufen.';

  @override
  String vacationInstructionContact(String phone) {
    return 'Notfallnummer des Besitzers: $phone';
  }

  @override
  String get invalidWaterChangeAmount =>
      'Gib einen positiven Wert ein. Prozent maximal 100 %, Liter maximal das Nettovolumen des Beckens.';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get freshWater => 'Wasser ist frisch';

  @override
  String get timeForWaterChange => 'Zeit für einen Wasserwechsel';

  @override
  String get recentParameters => 'Aktuelle Wasserwerte';

  @override
  String get quickActions => 'Schnellaktionen';

  @override
  String get dashboardQuickMeasure => 'Messen';

  @override
  String get dashboardQuickWaterChange => 'Wasserwechsel';

  @override
  String get dashboardQuickAi => 'KI-Scanner';

  @override
  String get dashboardFullSchedule => 'Gesamter Plan';

  @override
  String get dashboardAllGood => 'Alles im grünen Bereich';

  @override
  String get dashboardAllGoodDescription =>
      'Die Basispflege ist aktuell. Fahre mit deiner gewohnten Routine fort.';

  @override
  String get dashboardPriorityNoTest => 'Erste Messung hinzufügen';

  @override
  String get dashboardPriorityNoTestDescription =>
      'Aktuelle Wasserwerte werden benötigt, um den Zustand des Aquariums zu bewerten.';

  @override
  String get dashboardReviewAction => 'Werte prüfen';

  @override
  String get dashboardSetupGuideTitle => 'Grundeinrichtung abschließen';

  @override
  String get dashboardSetupGuideSubtitle =>
      'Aufklappen, um die ersten Schritte für dein Aquarium abzuschließen.';

  @override
  String get openAquariumDetailsAction => 'Aquariendetails öffnen';

  @override
  String get enterWaterTest => 'Wassertest eintragen';

  @override
  String get saveTankParameters => 'Aktuelle Wasserwerte speichern';

  @override
  String get addWaterChange => 'Wasserwechsel hinzufügen';

  @override
  String get saveVolumeAndNote => 'Menge und Notiz speichern';

  @override
  String get historyOfTank => 'BECKENVERLAUF';

  @override
  String get journalSubtitle => 'Der komplette Pflegeverlauf deines Aquariums.';

  @override
  String get recentEntries => 'Letzte Einträge';

  @override
  String get showOlderEntries => 'Ältere Einträge anzeigen';

  @override
  String get archivedTank => 'Archiviert';

  @override
  String get endDateLabel => 'Enddatum';

  @override
  String get archivedHistoryNotice =>
      'Dieses Aquarium ist archiviert. Du siehst den Verlauf; neue Messungen und Wasserwechsel sind deaktiviert.';

  @override
  String archivedEndDate(String date) {
    return 'Archiviert · $date';
  }

  @override
  String get journalEmpty => 'Das Tagebuch ist noch leer';

  @override
  String get addFirstWaterEntry =>
      'Füge deinen ersten Wassertest oder Wasserwechsel hinzu.';

  @override
  String get toolsCenter => 'WERKZEUGE';

  @override
  String get toolsSubtitle => 'Praktische Tools für jeden Aquarianer.';

  @override
  String get account => 'DEIN KONTO';

  @override
  String get profileTitle => 'Profil und PRO';

  @override
  String get profileSubtitle =>
      'Verwalte dein Aquarium und deine Kontoeinstellungen.';

  @override
  String get aquariumName => 'Name';

  @override
  String get tankDetails => '112 Liter · Pflanzenbecken';

  @override
  String get notificationsSubtitle =>
      'Erinnerungen für Tests und Wasserwechsel';

  @override
  String get syncData => 'Datensynchronisation';

  @override
  String get syncSubtitle => 'Vorbereitet für Firebase oder Supabase';

  @override
  String get syncComingSoon =>
      'Synchronisation wird in einem späteren Schritt angebunden';

  @override
  String get logOut => 'Abmelden';

  @override
  String get logOutSubtitle => 'Aktuelle Sitzung auf diesem Gerät beenden';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get add => 'Hinzufügen';

  @override
  String get netVolume => 'Nettovolumen';

  @override
  String get grossVolume => 'Bruttovolumen';

  @override
  String get setupDateLabel => 'Einrichtungsdatum';

  @override
  String get tankType => 'Beckentyp';

  @override
  String get freshwater => 'Süßwasser';

  @override
  String get saltwater => 'Meerwasser';

  @override
  String get brackish => 'Brackwasser';

  @override
  String netVolumeShort(num volume) {
    return '$volume L netto';
  }

  @override
  String litersCount(num volume) {
    return '$volume Liter';
  }

  @override
  String inhabitantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bewohner',
      one: '1 Bewohner',
      zero: '0 Bewohner',
    );
    return '$_temp0';
  }

  @override
  String get save => 'Speichern';

  @override
  String get volume => 'Volumen';

  @override
  String get note => 'Notiz';

  @override
  String get newActivity => 'Neue Aktivität';

  @override
  String get title => 'Titel';

  @override
  String get activityType => 'Aktivitätstyp';

  @override
  String get waterReplaced => 'Gewechseltes Wasser';

  @override
  String get liters => 'Liter';

  @override
  String get diagnosisSaved => 'Diagnose im Tagebuch gespeichert';

  @override
  String get saveToJournal => 'Im Tagebuch speichern';

  @override
  String get tanksAndStock => 'Aquarien und Besatz';

  @override
  String get tanksAndStockDescription =>
      'Zwischen Becken wechseln und Fauna/Flora verwalten.';

  @override
  String get openManagement => 'Verwaltung öffnen';

  @override
  String get waterTests => 'Wassertests';

  @override
  String get waterTestsDescription =>
      'pH, NO3, PO4, Fe, KH, GH und Temperatur erfassen.';

  @override
  String get openTests => 'Tests öffnen';

  @override
  String get knowledgeBase => 'Wissensdatenbank & Atlas';

  @override
  String get knowledgeBaseDescription =>
      'Alles über Fische, Pflanzen und Algenbekämpfung.';

  @override
  String get openAtlas => 'Atlas öffnen';

  @override
  String get fertilizerCalculator => 'Düngerechner';

  @override
  String get fertilizerDescription =>
      'Tages- und Wochendosen für dein Becken berechnen.';

  @override
  String get openCalculator => 'Rechner öffnen';

  @override
  String get calculatorsTitle => 'Aquarienrechner';

  @override
  String get volumeTab => 'Volumen';

  @override
  String get co2Tab => 'CO2';

  @override
  String get fertilizersTab => 'Dünger';

  @override
  String get biologicalProductsTab => 'Bakterien / Biopräparate';

  @override
  String get biologicalProductsDescription =>
      'Starterbakterien, biologische Zusätze oder Filterhilfen dokumentieren.';

  @override
  String get biologicalEntryDefaultTitle => 'Bakterienzugabe';

  @override
  String get biologicalEntryAdded => 'Biopräparat im Tagebuch gespeichert.';

  @override
  String get biologicalProductLabel => 'Name des Biopräparats';

  @override
  String get biologicalDoseLabel => 'Dosis';

  @override
  String get biologicalUnitLabel => 'Einheit';

  @override
  String get biologicalProductRequired => 'Gib den Namen des Biopräparats ein.';

  @override
  String get waterTreatmentTab => 'Aufbereiter / Wasserzusätze';

  @override
  String get waterTreatmentDescription =>
      'Wasseraufbereiter, Stabilisatoren oder Chlorentferner erfassen.';

  @override
  String get waterTreatmentDefaultTitle => 'Wasseraufbereitung';

  @override
  String get waterTreatmentAdded =>
      'Wasseraufbereiter im Tagebuch gespeichert.';

  @override
  String get waterTreatmentProductLabel => 'Name des Aufbereiters';

  @override
  String get waterTreatmentProductRequired =>
      'Gib den Namen des Wasseraufbereiters ein.';

  @override
  String get addAnotherPreparation => 'Weiteres Präparat hinzufügen';

  @override
  String preparationNumber(int number) {
    return 'Präparat $number';
  }

  @override
  String get preparationProductLabel => 'Produktname';

  @override
  String get usedPreparations => 'Verwendete Präparate';

  @override
  String get chlorineParameterLabel => 'Chlor';

  @override
  String get chlorineNonDetectableTarget =>
      'Chlor sollte im Wechselwasser nicht nachweisbar sein.';

  @override
  String dashboardWaterFreshness(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Letzter Wasserwechsel: vor $days Tagen',
      one: 'Letzter Wasserwechsel: vor 1 Tag',
      zero: 'Letzter Wasserwechsel: heute',
    );
    return '$_temp0';
  }

  @override
  String get dashboardWaterStatusFresh => 'Wasser ist frisch';

  @override
  String get dashboardWaterStatusFreshDescription =>
      'Aktuell ist kein Wasserwechsel nötig.';

  @override
  String get dashboardWaterStatusApproaching => 'Wasserwechsel steht bald an';

  @override
  String get dashboardWaterStatusApproachingDescription =>
      'Bereite den nächsten Wasserwechsel vor.';

  @override
  String get dashboardWaterStatusApproachingTomorrow =>
      'Der nächste Wechsel ist morgen fällig.';

  @override
  String dashboardWaterStatusApproachingDays(int days) {
    return 'Der nächste Wechsel ist in etwa $days Tagen fällig.';
  }

  @override
  String get dashboardWaterStatusDue => 'Wasserwechsel empfohlen';

  @override
  String dashboardWaterStatusDueDescription(int days) {
    return 'Der letzte Wechsel ist $days Tage her. Plane ihn bald ein.';
  }

  @override
  String get dashboardWaterStatusMissing =>
      'Es wurde noch kein Wasserwechsel erfasst. Trage das letzte Datum ein oder führe einen Wechsel durch.';

  @override
  String get dashboardWaterStatusOverdue => 'Wasserwechsel überfällig';

  @override
  String dashboardWaterStatusOverdueDescription(int days) {
    return 'Der letzte Wechsel ist $days Tage her. Prüfe die Werte und wechsle Wasser.';
  }

  @override
  String get dashboardWeekTasks => 'Nächste 7 Tage';

  @override
  String get quickPreparations => 'Präparate';

  @override
  String get volumeCalculator => 'Beckenvolumen';

  @override
  String get volumeCalculatorSubtitle =>
      'Bruttovolumen mit dem tatsächlichen Wasservolumen vergleichen.';

  @override
  String get length => 'Länge';

  @override
  String get width => 'Breite';

  @override
  String get height => 'Höhe';

  @override
  String get glassThickness => 'Glasstärke';

  @override
  String get substrateThickness => 'Bodengrundhöhe';

  @override
  String get decorationsAndEquipment => 'Deko und Technik';

  @override
  String get saveNetDefault => 'Nettovolumen als Standard speichern';

  @override
  String get co2Calculator => 'CO2-Rechner';

  @override
  String get co2CalculatorSubtitle =>
      'Wähle pH und KH, um den gelösten CO2-Gehalt zu berechnen.';

  @override
  String get fertilizerCalculatorTitle => 'Düngerdosierung';

  @override
  String get fertilizerCalculatorSubtitle =>
      'Berechne, wie viel Nährstoff jeder Milliliter Lösung hinzufügt.';

  @override
  String get netCapacity => 'Nettovolumen';

  @override
  String get solutionCapacity => 'Lösungsmenge';

  @override
  String get saltAmount => 'Zugegebenes Salz';

  @override
  String get baseSalt => 'Nährsalz';

  @override
  String get weeklyTarget => 'Wochenziel';

  @override
  String freshWaterLastChange(int count) {
    return 'Wasser ist frisch. Der letzte Wechsel war vor $count Tagen.';
  }

  @override
  String get scheduleNextChange =>
      'Zeit, den nächsten Wasserwechsel zu planen.';

  @override
  String get noSavedMeasurements => 'Keine gespeicherten Messungen';

  @override
  String get addFirstTestTrack =>
      'Füge deinen ersten Test hinzu, um die Wasserwerte zu verfolgen.';

  @override
  String get addFirstMeasurement => 'Erste Messung hinzufügen';

  @override
  String get actualWaterVolume => 'Tatsächliches Wasservolumen';

  @override
  String get netWater => 'Netto-Wasser';

  @override
  String get substrate => 'Bodengrund';

  @override
  String grossVolumeValue(String value) {
    return 'Brutto: $value l';
  }

  @override
  String get rocksWood => 'Steine / Holz';

  @override
  String get glass => 'Glas';

  @override
  String estimatedTotalWeight(String value) {
    return 'Geschätztes Gesamtgewicht: $value kg';
  }

  @override
  String get co2Low => 'Niedriges CO2 – schwaches Pflanzenwachstum';

  @override
  String get co2Optimal => 'Optimaler Wert – sicher für Fische';

  @override
  String get co2High => 'Hohes CO2 – Risiko von Sauerstoffmangel';

  @override
  String get co2Deficit => 'Mangel';

  @override
  String get co2Optimum => 'Optimum';

  @override
  String get co2Risk => 'Risiko';

  @override
  String get proActive => 'Aquarist PRO (Aktiv)';

  @override
  String get proName => 'Aquarist PRO';

  @override
  String get allPremiumUnlocked =>
      'Alle Premium-Funktionen sind freigeschaltet';

  @override
  String get unlockPremium =>
      'Schalte KI, Diagramme und unbegrenzte Aquarien frei.';

  @override
  String get proPlanUnlimitedAquariums => 'PRO-Tarif: unbegrenzte Aquarien';

  @override
  String get knowledgeBaseTitle => 'Wissensdatenbank & Atlas';

  @override
  String get knowledgeBaseDesc =>
      'Alles über Fische, Pflanzen und Algenbekämpfung.';

  @override
  String get fertilizerCalcTitle => 'Düngerechner';

  @override
  String get fertilizerCalcDesc =>
      'Tages- und Wochendosen für dein Becken berechnen.';

  @override
  String get aquaristProActive => 'Aquarist PRO (Aktiv)';

  @override
  String get allFeaturesUnlocked =>
      'Alle Premium-Funktionen sind freigeschaltet';

  @override
  String get navTools => 'Werkzeuge';

  @override
  String get navJournal => 'Tagebuch';

  @override
  String get navDashboard => 'Übersicht';

  @override
  String get navProfile => 'Profil';

  @override
  String get tabTimeline => 'Zeitachse';

  @override
  String get tabCalendar => 'Kalender';

  @override
  String get forToday => 'Für heute';

  @override
  String get selectedDay => 'Gewählter Tag';

  @override
  String get aiScannerTitle => 'KI-Fisch- und Pflanzenscanner';

  @override
  String get aiScannerDesc =>
      'Erkenne Arten per Foto und erfahre ihre Bedürfnisse.';

  @override
  String get tryPro => 'Abonnieren';

  @override
  String get algaeAssistantTitle => 'Algen-Assistent';

  @override
  String get algaeAssistantDesc =>
      'Diagnose erstellen und konkreten Maßnahmenplan erhalten.';

  @override
  String get startDiagnosis => 'Diagnose starten';

  @override
  String get timeline => 'Zeitachse';

  @override
  String get calendar => 'Kalender';

  @override
  String get allEntries => 'Alle';

  @override
  String get noEntriesForFilter => 'Keine Einträge für den gewählten Filter.';

  @override
  String get searchAtlas => 'Atlas durchsuchen';

  @override
  String get knowledgeForStableTank => 'Wissen für ein stabiles Aquarium';

  @override
  String get proPaywallTitle => 'Volles Potenzial mit Aquarist PRO';

  @override
  String get proPaywallSubtitle =>
      'Entspannte Aquarienpflege mit Tools für anspruchsvolle Becken.';

  @override
  String get featureUnlimitedCharts => 'Unbegrenzte Diagramme und Werteverlauf';

  @override
  String get featureFertilizerCalc => 'Düngerechner und Nährsalz-Rezepte';

  @override
  String get featureReminders => 'SMS- und Push-Benachrichtigungen';

  @override
  String get featureExportPdf => 'Berichte als PDF exportieren';

  @override
  String get trial7Days => 'PRO 7 Tage kostenlos testen';

  @override
  String get maybeLater => 'Vielleicht später';

  @override
  String get algaeQuestion => 'Was siehst du im Aquarium?';

  @override
  String get algaeBba => 'Pinselalgen / BBA';

  @override
  String get algaeGreen => 'Grünalgen';

  @override
  String get algaeCyanobacteria => 'Blaualgen / Cyanobakterien';

  @override
  String get algaeDiatoms => 'Kieselalgen';

  @override
  String get algaeDust => 'Staubalgen an der Scheibe';

  @override
  String get algaeThread => 'Fadenalgen';

  @override
  String get addAlgaePhotoOptional => 'Algenfoto hinzufügen (optional)';

  @override
  String get recentWaterParams => 'Letzte Wasserwerte';

  @override
  String get paramsLoadedInfo =>
      'Werte aus dem letzten Test geladen. Du kannst sie vor der Analyse anpassen.';

  @override
  String get tankConditions => 'Beckenbedingungen';

  @override
  String get lightHours => 'Beleuchtung';

  @override
  String get substrateType => 'Bodengrund';

  @override
  String get gravelSand => 'Kies / Sand';

  @override
  String get saveMeasurement => 'Messung speichern';

  @override
  String get journalTitle => 'Aquarianer-Tagebuch';

  @override
  String get filterWaterChange => 'Wasserwechsel';

  @override
  String get filterFilter => 'Filter';

  @override
  String get filterTrimming => 'Rückschnitt';

  @override
  String get filterMeds => 'Medikamente';

  @override
  String get filterCleaning => 'Reinigung';

  @override
  String get upcomingTasks => 'Anstehende Aufgaben';

  @override
  String get noTasksForDay => 'Keine Aufgaben für diesen Tag.';

  @override
  String get tanksAndStockTitle => 'Aquarien & Besatz';

  @override
  String get aquariumManagementActions => 'Weitere Aquarien-Tools';

  @override
  String get activeAquariumBadge => 'AKTIV';

  @override
  String get editAquariumAction => 'Aquarium bearbeiten';

  @override
  String get volumePerAnimal => 'Liter / Tier';

  @override
  String get addTank => 'Aquarium hinzufügen';

  @override
  String get addNewTank => 'Neues Aquarium hinzufügen';

  @override
  String get speciesCount => 'Arten';

  @override
  String get itemCount => 'Stk.';

  @override
  String get searchSpeciesOrVar => 'Art oder Sorte suchen';

  @override
  String get noEntriesInCategory => 'Keine Einträge in dieser Kategorie.';

  @override
  String get idealForYourTank => 'Ideal für dein Aquarium';

  @override
  String get co2Dosing => 'CO2-Düngung';

  @override
  String get includeCo2InDiagnosis => 'CO2-Anlage in Diagnose berücksichtigen';

  @override
  String get diagnoseProblem => 'Problem diagnostizieren';

  @override
  String get waterTestTitle => 'Wassertest';

  @override
  String get waterParameters => 'Wasserwerte';

  @override
  String get waterTestInfo =>
      'Nicht gemessene Werte leer lassen. Gib mindestens einen Wert ein; die Messung wird mit aktuellem Datum und Uhrzeit gespeichert.';

  @override
  String get waterParameterConfigTitle => 'Messparameter konfigurieren';

  @override
  String get waterParameterConfigDescription =>
      'Wähle aus, was du misst. Deaktivierte Parameter erscheinen nicht in Formularen, der Übersicht oder Bewertungen.';

  @override
  String get waterParameterConfigDefault => 'Volles Set (Standard)';

  @override
  String waterParameterConfigCount(int count) {
    return 'Aktive Parameter: $count';
  }

  @override
  String get waterPresetBasic => 'Basis';

  @override
  String get waterPresetFull => 'Vollständig';

  @override
  String get waterPresetNone => 'Keine Tests';

  @override
  String get waterTestsDisabledHint =>
      'Wassertests sind für dieses Becken deaktiviert. Die Übersicht konzentriert sich auf Wasserwechsel, Aufgaben und Präparate.';

  @override
  String get waterAtLeastOneParameter => 'Gib mindestens einen Wasserwert ein.';

  @override
  String get waterTestDeleteTitle => 'Wassertest löschen?';

  @override
  String get waterTestDeletePrompt =>
      'Dieser Wassertest und sein Verlaufseintrag werden dauerhaft gelöscht.';

  @override
  String get waterTestDeletedMessage => 'Wassertest gelöscht.';

  @override
  String get waterTestDeleteFailed =>
      'Wassertest konnte nicht gelöscht werden. Bitte erneut versuchen.';

  @override
  String get dailyDose => 'Tagesdosis';

  @override
  String get weeklyDose => 'Wochendosis';

  @override
  String get addFishOrPlantPhoto => 'Fisch- oder Pflanzenfoto hinzufügen';

  @override
  String get tapToSelectCameraOrGallery => 'Tippen für Kamera oder Galerie';

  @override
  String get runRecognition => 'Erkennung starten';

  @override
  String get smartDiagnosis => 'Smarte Diagnose';

  @override
  String get smartDiagnosisSubtitle =>
      'Gib aktuelle Werte ein, um einen Maßnahmenplan zu erstellen.';

  @override
  String get currentPh => 'Aktueller pH-Wert';

  @override
  String get previousPh => 'pH-Wert der letzten Messung';

  @override
  String get lightingTime => 'Beleuchtungsdauer';

  @override
  String get runProDiagnosis => 'PRO-Diagnose starten';

  @override
  String get temperature => 'Temperatur';

  @override
  String get changeAquariumTooltip => 'Aquarium wechseln';

  @override
  String get notificationSettings => 'Benachrichtigungseinstellungen';

  @override
  String get promoNotificationsToggleTitle => 'Neuigkeiten & Angebote';

  @override
  String get promoNotificationsToggleSubtitle =>
      'Ich bin einverstanden, Push-Nachrichten über Neuigkeiten, Angebote und Aktionen zu erhalten. Dies kann jederzeit hier widerrufen werden.';

  @override
  String get notificationDiagnosticsTitle => 'Benachrichtigungs-Diagnose';

  @override
  String get refreshNotificationDiagnostics => 'Diagnose aktualisieren';

  @override
  String get notificationPermissionStatus => 'Systembenachrichtigungen';

  @override
  String get exactAlarmPermissionStatus => 'Genaue Alarme';

  @override
  String get deviceTimezone => 'Zeitzone des Geräts';

  @override
  String get pendingNotificationsCount => 'Geplante Benachrichtigungen';

  @override
  String get enableNotifications => 'Benachrichtigungen erlauben';

  @override
  String get openSystemNotificationSettings => 'Systemeinstellungen';

  @override
  String get enableExactAlarms => 'Genaue Alarme aktivieren';

  @override
  String get sendTestNotification => 'Test senden';

  @override
  String get notificationPermissionDenied =>
      'Benachrichtigungen sind deaktiviert. Aktiviere sie in den Systemeinstellungen.';

  @override
  String get notificationPermissionGranted =>
      'Benachrichtigungsberechtigung wurde erteilt.';

  @override
  String get exactAlarmPermissionDenied =>
      'Genaue Alarme sind noch deaktiviert. Benachrichtigungen können verzögert erscheinen.';

  @override
  String get notificationTestScheduled =>
      'Die Testbenachrichtigung wurde für in wenigen Sekunden geplant.';

  @override
  String notificationRemindersRestored(int count) {
    return '$count Benachrichtigungen wiederhergestellt.';
  }

  @override
  String get notificationRemindersRestoreFailed =>
      'Nicht alle geplanten Benachrichtigungen konnten wiederhergestellt werden.';

  @override
  String get notificationSettingsOpenFailed =>
      'Systemeinstellungen konnten nicht geöffnet werden.';

  @override
  String get diagnosticActive => 'Aktiviert';

  @override
  String get diagnosticInactive => 'Deaktiviert';

  @override
  String get taskReminders => 'Aufgaben-Erinnerungen';

  @override
  String get taskRemindersSubtitle => 'Wasserwechsel, Filterpflege und Routine';

  @override
  String get waterTestReminders => 'Wassertest-Erinnerungen';

  @override
  String get waterTestRemindersSubtitle =>
      'Erinnerungen für regelmäßige Messungen';

  @override
  String get weeklySummary => 'Wochenübersicht';

  @override
  String get weeklySummarySubtitle =>
      'Wichtige Änderungen und Highlights in deinem Becken';

  @override
  String get proNotificationsNote =>
      'PRO-Benachrichtigungen sind auf diesem Gerät aktiv.';

  @override
  String get atlasSearchPlaceholder => 'z. B. Neon, Anubias, Grünalgen';

  @override
  String get proNotificationsRequired =>
      'Wiederkehrende Zeitpläne und als PRO markierte Pflege-Erinnerungen erfordern einen aktiven PRO-Tarif. Neuigkeiten und Angebote sind auch im Free-Tarif verfügbar.';

  @override
  String get setProfileName => 'Profilnamen festlegen';

  @override
  String get geminiApiKeyLabel => 'Gemini API-Schlüssel';

  @override
  String get aiScannerConfig => 'Konfiguration KI-Fotoscanner';

  @override
  String get cloudBackupSyncTitle => 'Cloud-Backup & Sync';

  @override
  String get cloudBackupSyncSubtitle =>
      'Automatisches Speichern und Sichern in der Cloud';

  @override
  String get photoJournalTitle => 'Fototagebuch';

  @override
  String get addFirstPhotoOfAquarium =>
      'Füge das erste Foto deines Aquariums hinzu.';

  @override
  String get addPhoto => 'Foto hinzufügen';

  @override
  String get aquariumLivestockTitle => 'Aquarienbesatz';

  @override
  String compatibilityPercent(int score) {
    return '$score % Kompatibilität';
  }

  @override
  String get livestockWithinRange => 'Der Besatz liegt im geprüften Bereich.';

  @override
  String get noSpeciesAddedOpenAtlas =>
      'Keine Arten hinzugefügt. Öffne den Atlas, um Besatz hinzuzufügen.';

  @override
  String get addSpecies => 'Art hinzufügen';

  @override
  String get addSpeciesToStock => 'Art zum Besatz hinzufügen';

  @override
  String get newReminder => 'Neue Erinnerung';

  @override
  String get taskName => 'Aufgabenname';

  @override
  String get reminderTaskPreset => 'Aufgabentyp';

  @override
  String get reminderCustomNameRequired =>
      'Gib einen Namen für die eigene Aufgabe ein.';

  @override
  String get reminderInvalidInterval =>
      'Gib ein ganzzahliges Intervall größer als null ein.';

  @override
  String get dueDate => 'Fälligkeitsdatum';

  @override
  String get repeatCyclically => 'Regelmäßig wiederholen';

  @override
  String get autoScheduleNextDate => 'Nächsten Termin automatisch planen';

  @override
  String get proBenefitUnlimitedAquariums => 'Unbegrenzte Aquarien';

  @override
  String get proBenefitAiScannerDiagnostics => 'KI-Scanner und Diagnose';

  @override
  String get proBenefitFullPhotoHistory => 'Voller Fotoverlauf';

  @override
  String get proBenefitNoAds => 'Keine Werbung';

  @override
  String get unlockProHeadline => 'Aquarist PRO freischalten';

  @override
  String get experienceMode => 'App-Ansicht';

  @override
  String get experienceModeSubtitle =>
      'Wechsle die Ansicht jederzeit. Aquariendaten und Einstellungen bleiben unverändert.';

  @override
  String get beginnerMode => 'Einsteiger';

  @override
  String get advancedMode => 'Fortgeschritten';

  @override
  String get beginnerModeDescription =>
      'Wichtige Tipps, einfache Wasserübersicht und weniger Felder. Alle Optionen sind nur einen Klick entfernt.';

  @override
  String get advancedModeDescription =>
      'Alle Parameter (KH, GH, Fe, Chlor), Trenddiagramme und detaillierte Diagnosen.';

  @override
  String get beginnerModeGuidance =>
      'Zeigt Schritt-für-Schritt-Grundlagen, eine kürzere Parameterliste und Einrichtungshilfen.';

  @override
  String get advancedModeGuidance => 'Plus Rechner und alle Werkzeuge.';

  @override
  String get experienceModeIncludes => 'Dieser Modus enthält';

  @override
  String get modeOnboardingTitle => 'Wie möchtest du die App nutzen?';

  @override
  String get modeOnboardingDescription =>
      'Wähle die Ansicht, die zu dir passt. Das schränkt weder Daten noch PRO-Funktionen ein – du kannst jederzeit wechseln.';

  @override
  String get modeChangeAnytimeHint =>
      'Später änderbar unter Profil → App-Ansicht.';

  @override
  String get modeOnboardingContinue => 'Weiter';

  @override
  String get beginnerModeActiveTitle => 'Einsteiger-Modus ist aktiv';

  @override
  String get beginnerModeActiveDescription =>
      'Wir zeigen ein vereinfachtes Formular und die wichtigsten Infos. Alle Parameter, Diagramme und Analysen erhältst du per Moduswechsel.';

  @override
  String get switchToAdvancedMode => 'Zu Fortgeschritten wechseln';

  @override
  String get experienceModeChanged => 'App-Ansicht geändert.';

  @override
  String get experienceModeSaveFailed =>
      'App-Ansicht konnte nicht gespeichert werden.';

  @override
  String get templatesTitle => 'Vorlagen & Routinen';

  @override
  String get templatesSubtitle =>
      'Fertige Pläne für den Start und die Pflege eines stabilen Aquariums.';

  @override
  String get templatesOpen => 'Plan ansehen';

  @override
  String templatesStepsCount(int count) {
    return '$count Schritte';
  }

  @override
  String get routineScheduleTitle => 'Schritt-für-Schritt-Plan';

  @override
  String routineProgress(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String get routineDayToday => 'Heute';

  @override
  String routineDayNumber(int day) {
    return 'Tag $day';
  }

  @override
  String get routineCompleted => 'Erledigt';

  @override
  String taskCompletionRecurring(String date) {
    return 'Erledigt · nächster Termin: $date';
  }

  @override
  String get taskCompletedOneTime => 'Aufgabe erledigt.';

  @override
  String taskCompletedNext(String date) {
    return 'Aufgabe erledigt. Nächster Termin: $date.';
  }

  @override
  String get routineAddAll =>
      'Gesamten Plan in Tagebuch und Erinnerungen übernehmen';

  @override
  String get routineAddStepReminder => 'Erinnerung hinzufügen';

  @override
  String get routineAddStepJournal => 'Im Tagebuch speichern';

  @override
  String get routineAddedAll =>
      'Der Plan wurde zu Tagebuch und Erinnerungen hinzugefügt.';

  @override
  String get routineAddedReminder => 'Erinnerung hinzugefügt.';

  @override
  String get routineAddedJournal => 'Eintrag im Tagebuch gespeichert.';

  @override
  String get routineAddError =>
      'Plan konnte nicht hinzugefügt werden. Versuche es erneut.';

  @override
  String get routineProgressSaveError =>
      'Fortschritt konnte nicht gespeichert werden.';

  @override
  String get routineNoAquarium =>
      'Wähle oder erstelle ein Aquarium, bevor du einen Plan zuweist.';

  @override
  String get routineNitrogenTitle =>
      'Neues Aquarium – Einlaufphase (Stickstoffkreislauf)';

  @override
  String get routineNitrogenDescription =>
      'Ein kontrollierter Plan zum Aufbau der biologischen Filterung und zur Überwachung von Ammoniak, Nitrit und Nitrat.';

  @override
  String get routineNitrogenDuration => '3–4 Wochen';

  @override
  String get routineNitrogenStep1Title => 'Becken und Bodengrund vorbereiten';

  @override
  String get routineNitrogenStep1Description =>
      'Aquarium aufstellen, Bodengrund ohne Reinigungsmittel spülen, Filter und Heizer installieren.';

  @override
  String get routineNitrogenStep2Title => 'Filterung und Strömung starten';

  @override
  String get routineNitrogenStep2Description =>
      'Mit aufbereitetem Wasser füllen, Filter starten und Durchfluss prüfen. Temperatur und Volumen notieren.';

  @override
  String get routineNitrogenStep3Title =>
      'Kontrollierte Stickstoffquelle einbringen';

  @override
  String get routineNitrogenStep3Description =>
      'Anleitung des gewählten Starterprodukts befolgen. Fische niemals nur zum Einfahren einsetzen.';

  @override
  String get routineNitrogenStep4Title => 'Peaks beobachten';

  @override
  String get routineNitrogenStep4Description =>
      'Ammoniak, Nitrit und Nitrat regelmäßig messen. Keine abrupten Änderungen vornehmen.';

  @override
  String get routineNitrogenStep5Title => 'Biologische Stabilität bestätigen';

  @override
  String get routineNitrogenStep5Description =>
      'Besatz erst nach stabilen, sicheren Werten in kleinen Gruppen einsetzen.';

  @override
  String get routineWeeklyTitle => 'Wöchentliche Routine – stabiles Becken';

  @override
  String get routineWeeklyDescription =>
      'Ein leichter Plan für Kontrollen, Wasserwechsel und Pflege.';

  @override
  String get routineWeeklyDuration => '7 Tage · wiederholbar';

  @override
  String get routineWeeklyStep1Title => 'Aquarium kontrollieren';

  @override
  String get routineWeeklyStep1Description =>
      'Verhalten der Tiere, Pflanzen, Temperatur, Wasserstand, Geruch und Technik prüfen.';

  @override
  String get routineWeeklyStep2Title => 'Wassertest erfassen';

  @override
  String get routineWeeklyStep2Description =>
      'Die wichtigsten Parameter messen und mit der Vorwoche vergleichen.';

  @override
  String get routineWeeklyStep3Title => 'Geplanten Wasserwechsel durchführen';

  @override
  String get routineWeeklyStep3Description =>
      'Einen moderaten Wechsel durchführen und Frischwasser aufbereiten.';

  @override
  String get routineWeeklyStep4Title => 'Filter und Pflanzen prüfen';

  @override
  String get routineWeeklyStep4Description =>
      'Durchfluss prüfen, groben Schmutz entfernen und abgestorbene Blätter schneiden. Nie alle Filtermedien gleichzeitig reinigen.';

  @override
  String get routineWeeklyStep5Title => 'Wochenrückblick';

  @override
  String get routineWeeklyStep5Description =>
      'Kurzen Tagebucheintrag über Änderungen und den Plan für nächste Woche schreiben.';

  @override
  String get routineRestartTitle => 'Neustart – biologische Erholung';

  @override
  String get routineRestartDescription =>
      'Sicherer Plan nach Stromausfall, langer Pause oder zu intensiver Filterreinigung.';

  @override
  String get routineRestartDuration => '7–14 Tage';

  @override
  String get routineRestartStep1Title => 'Zustand bewerten';

  @override
  String get routineRestartStep1Description =>
      'Temperatur, Ammoniak und Nitrit messen. Weniger füttern und keine neuen Tiere einsetzen.';

  @override
  String get routineRestartStep2Title => 'Biologische Medien schützen';

  @override
  String get routineRestartStep2Description =>
      'Filtermedien in sauerstoffreichem Aquarienwasser aufbewahren, nicht austrocknen lassen oder mit Chlorwasser spülen.';

  @override
  String get routineRestartStep3Title => 'Aufbereitung und Durchfluss sichern';

  @override
  String get routineRestartStep3Description =>
      'Funktionierenden Filter starten, Wasser aufbereiten und gezielte Teilwechsel durchführen.';

  @override
  String get routineRestartStep4Title => 'Kurzzeitig täglich testen';

  @override
  String get routineRestartStep4Description =>
      'In den ersten Tagen Ammoniak und Nitrit häufiger prüfen und dokumentieren.';

  @override
  String get routineRestartStep5Title => 'Zur Routine zurückkehren';

  @override
  String get routineRestartStep5Description =>
      'Sobald die Werte stabil sind, Fütterung und Wochenplan schrittweise normalisieren.';

  @override
  String additionalWaterAlerts(int count) {
    return '+ $count weitere Parameter außerhalb des Bereichs';
  }

  @override
  String get waterParameterDetails => 'Parameterdetails';

  @override
  String get measuredValue => 'Messwert';

  @override
  String get recommendedRange => 'Empfohlener Bereich';

  @override
  String get assessmentStatus => 'Bewertung';

  @override
  String get parameterAdvice => 'Empfohlene Korrektur';

  @override
  String get parameterTooLow => 'Zu niedrig';

  @override
  String get parameterTooHigh => 'Zu hoch';

  @override
  String get parameterCritical => 'Kritisch';

  @override
  String get noUniversalRange => 'Kein universeller Zielbereich';

  @override
  String get communityTitle => 'Galerie & Tipps';

  @override
  String get communityDescription =>
      'Teile Becken, stelle Fragen und hilf anderen Aquarianern.';

  @override
  String get communityOpen => 'Galerie öffnen';

  @override
  String get communityAll => 'Alle';

  @override
  String get communityAquariums => 'Aquarien';

  @override
  String get communityTips => 'Tipps';

  @override
  String get communityAquarium => 'Aquarium-Vorstellung';

  @override
  String get communityQuestion => 'Frage';

  @override
  String get communityPublish => 'Veröffentlichen';

  @override
  String get communityPublished => 'Beitrag veröffentlicht.';

  @override
  String get communityLoadError =>
      'Community-Inhalte konnten nicht geladen werden.';

  @override
  String get communityEmpty =>
      'Noch keine Beiträge. Teile das erste Becken oder stelle eine Frage.';

  @override
  String get communityShareAquarium => 'In Galerie teilen';

  @override
  String get communityAddPhoto => 'Foto hinzufügen';

  @override
  String get communityChangePhoto => 'Foto ändern';

  @override
  String get communityAiHint => 'Erster Tipp';

  @override
  String communityAnswersCount(int count) {
    return 'Antworten: $count';
  }

  @override
  String get communityWriteAnswer => 'Antwort schreiben';

  @override
  String get communityReportContent => 'Inhalt melden';

  @override
  String get communityHideUser => 'Nutzer ausblenden';

  @override
  String get communityReportReason => 'Meldegrund';

  @override
  String get communityReportSpam => 'Spam oder Werbung';

  @override
  String get communityReportHarmful => 'Schädlicher oder beleidigender Inhalt';

  @override
  String get communityReportOther => 'Anderer Grund';

  @override
  String get communityReportSent => 'Meldung gesendet.';

  @override
  String get viewAllWaterAlerts => 'Alle auffälligen Parameter';

  @override
  String get faqModesTitle =>
      'Was ist der Unterschied zwischen Einsteiger und Fortgeschritten?';

  @override
  String get faqModesAnswer =>
      'Einsteiger reduziert die Felder und zeigt die wichtigsten Tipps. Fortgeschritten ergänzt alle Parameter, Diagramme, Trends und Analysen. Jederzeit änderbar unter Profil → App-Ansicht.';

  @override
  String get beginnerGuideTitle => 'Schritt für Schritt starten';

  @override
  String get beginnerGuideIntro =>
      'Du musst nicht jeden Wert kennen. Starte mit diesen vier Grundlagen.';

  @override
  String get beginnerStepDimensions => 'Beckengröße & Volumen';

  @override
  String get beginnerStepDimensionsDescription =>
      'Miss Länge, Breite und Höhe. Notiere, wie viel Wasser tatsächlich eingefüllt wird.';

  @override
  String get beginnerStepWater => 'Leitungswasser';

  @override
  String get beginnerStepWaterDescription =>
      'Leitungswasser vor dem Einsetzen von Tieren testen und nach Anleitung aufbereiten.';

  @override
  String get beginnerStepLighting => 'Beleuchtung';

  @override
  String get beginnerStepLightingDescription =>
      'Mit einer moderaten Beleuchtungszeit starten und je nach Pflanzen- und Algenwuchs anpassen.';

  @override
  String get beginnerStepPlants => 'Einfache Pflanzen';

  @override
  String get beginnerStepPlantsDescription =>
      'Wähle robuste Pflanzen wie Anubias, Cryptocoryne oder Hornkraut.';

  @override
  String maintenanceTaskDeleteConfirm(String title) {
    return 'Möchtest du die Aufgabe „$title“ wirklich löschen?';
  }

  @override
  String get beginnerNextStep => 'Nächster Schritt';

  @override
  String get beginnerPreviousStep => 'Zurück';

  @override
  String get beginnerFinishGuide => 'Anleitung abschließen';

  @override
  String get beginnerGuideSaveFailed =>
      'Abschluss konnte nicht gespeichert werden. Bitte erneut versuchen.';

  @override
  String get beginnerDimensionsAction => 'Becken öffnen';

  @override
  String get beginnerLightingAction => 'Beleuchtungstipps ansehen';

  @override
  String get editAquariumTitle => 'Aquarium bearbeiten';

  @override
  String get hoursPerDayShort => 'Std./Tag';

  @override
  String get beginnerWaterStatusNoData =>
      'Füge deinen ersten Test hinzu, um das Wasser zu prüfen.';

  @override
  String get beginnerWaterStatusGood =>
      'Der letzte Test zeigt kein dringendes Problem.';

  @override
  String get beginnerWaterStatusNeedsAttention =>
      'Prüfe den letzten Test und führe Änderungen langsam durch.';

  @override
  String get beginnerTestSaved => 'Test gespeichert.';

  @override
  String get beginnerWaterMeasurementsHint =>
      'Trage nur tatsächlich gemessene Werte ein. Alle anderen Felder können leer bleiben.';

  @override
  String get beginnerDimensionHint =>
      'Gib die Innenmaße in Zentimetern ein. Wir schätzen das Volumen für dich.';

  @override
  String get tankLength => 'Länge';

  @override
  String get tankWidth => 'Breite';

  @override
  String get tankHeight => 'Höhe';

  @override
  String beginnerCalculatedCapacity(String liters) {
    return 'Geschätztes Bruttovolumen: $liters L';
  }

  @override
  String get invalidTankDimensions => 'Maße müssen positive Zahlen sein.';

  @override
  String get invalidNetVolume => 'Gib eine gültige positive Wassermenge ein.';

  @override
  String get beginnerNetVolumeHint =>
      'Schätze die Wassermenge im Becken. Du musst kein Bruttovolumen berechnen.';

  @override
  String get monthlyPlan => 'Monatlich';

  @override
  String get monthlyPlanDescription =>
      'Monatliche Abrechnung. Jederzeit im Store kündbar.';

  @override
  String get yearlyPlan => 'Jährlich';

  @override
  String get yearlyPlanDescription =>
      'Eine jährliche Zahlung mit geringerem Monatspreis.';

  @override
  String get lifetimePlan => 'Lifetime';

  @override
  String get lifetimePlanDescription =>
      'Einmaliger Kauf ohne Abo-Verlängerung.';

  @override
  String get lifetimeBadge => 'Einmalig';

  @override
  String get buyLifetime => 'Lifetime kaufen';

  @override
  String get mostPopularBadge => 'Beliebt';

  @override
  String get activatingEllipsis => 'Verarbeitung…';

  @override
  String get proActivatedMessage => 'Dein Aquarist PRO-Abonnement ist aktiv.';

  @override
  String proActivationFailed(String error) {
    return 'PRO konnte nicht aktiviert werden: $error';
  }

  @override
  String get speciesAtlasTitle => 'Artenatlas';

  @override
  String get searchSpeciesLabel => 'Art suchen';

  @override
  String get filterAll => 'Alle';

  @override
  String get filterFish => 'Fische';

  @override
  String get filterPlants => 'Pflanzen';

  @override
  String get filterInvertebrates => 'Wirbellose';

  @override
  String get noSpeciesFound => 'Keine Arten gefunden.';

  @override
  String noSpeciesFoundFor(String query) {
    return 'Keine Treffer für „$query“. Versuche einen kürzeren Namen, den wissenschaftlichen Namen oder lösche den Filter.';
  }

  @override
  String noLivestockSearchResults(String query) {
    return 'Kein Besatz entspricht „$query“.';
  }

  @override
  String get clearSpeciesFilter => 'Filter zurücksetzen';

  @override
  String get speciesGroupCatfish => 'Panzerwelse & Welse';

  @override
  String get speciesGroupSchooling => 'Schwarmfische';

  @override
  String get speciesGroupCichlids => 'Buntbarsche';

  @override
  String get speciesGroupLabyrinth => 'Labyrinthfische & Lebendgebärende';

  @override
  String get careNotesLabel => 'Pflegehinweise';

  @override
  String minTankVolumeLabel(int value) {
    return 'Mindestvolumen: $value L';
  }

  @override
  String temperatureRangeLabel(num min, num max) {
    return 'Temperatur: $min–$max°C';
  }

  @override
  String phRangeLabel(num min, num max) {
    return 'pH: $min–$max';
  }

  @override
  String ghRangeLabel(num min, num max) {
    return 'GH: $min–$max';
  }

  @override
  String difficultyLabel(String value) {
    return 'Schwierigkeit: $value';
  }

  @override
  String swimmingZoneLabel(String value) {
    return 'Schwimmzone: $value';
  }

  @override
  String get plantsTabTitle => 'Pflanzen';

  @override
  String get animalsTabTitle => 'Fische und Wirbellose';

  @override
  String plantTargetHeightLabel(num min, num max) {
    return 'Endhöhe: $min–$max cm';
  }

  @override
  String plantPositionDetailsLabel(String value) {
    return 'Position im Aquarium: $value';
  }

  @override
  String plantKhRangeLabel(num min, num max) {
    return 'KH-Bereich: $min–$max dKH';
  }

  @override
  String plantCo2Label(String value) {
    return 'CO2-Bedarf: $value';
  }

  @override
  String plantLightingPowerLabel(String value) {
    return 'Mindestbeleuchtung: $value W/L';
  }

  @override
  String plantVarietiesLabel(String value) {
    return 'Sorten: $value';
  }

  @override
  String get plantLightingPowerNote =>
      'Ungefähre LED-Äquivalenz; die tatsächliche Lichtstärke hängt von Lampe und Beckentiefe ab.';

  @override
  String get co2Required => 'Erforderlich';

  @override
  String get plantCareDataUnavailable =>
      'Pflanzen-Pflegedaten sind noch nicht verfügbar.';

  @override
  String compatibleWithAquarium(String name) {
    return 'Kompatibel mit Aquarium „$name“';
  }

  @override
  String warningsForAquarium(String name) {
    return 'Hinweise für Aquarium „$name“';
  }

  @override
  String get addToMyAquarium => 'Zu meinem Aquarium hinzufügen';

  @override
  String get loginToAddSpecies =>
      'Melde dich an, um eine Art zu deinem Aquarium hinzuzufügen.';

  @override
  String get chooseAquarium => 'Aquarium wählen';

  @override
  String get noAquariumYet =>
      'Du hast noch kein Aquarium. Erstelle eines, um Besatz hinzuzufügen.';

  @override
  String get createAquariumAction => 'Aquarium erstellen';

  @override
  String get createNewAquariumAction => 'Neues Aquarium erstellen';

  @override
  String get openManagementToCreateAquarium =>
      'Öffne die Aquarienverwaltung, um ein Aquarium zu erstellen.';

  @override
  String addedSpeciesToAquarium(String species, String aquarium) {
    return '$species zu Aquarium $aquarium hinzugefügt';
  }

  @override
  String get viewLivestock => 'Besatz ansehen';

  @override
  String get difficultyVeryEasy => 'sehr einfach';

  @override
  String get difficultyEasy => 'einfach';

  @override
  String get difficultyMedium => 'mittel';

  @override
  String get difficultyHard => 'anspruchsvoll';

  @override
  String get zoneBottom => 'unten';

  @override
  String get zoneMiddle => 'Mitte';

  @override
  String get zoneTop => 'oben';

  @override
  String get zoneAll => 'gesamtes Becken';

  @override
  String addSpeciesDialogTitle(String name) {
    return '$name hinzufügen';
  }

  @override
  String get additionDateLabel => 'Hinzugefügt am';

  @override
  String get notesOptionalLabel => 'Notizen (optional)';

  @override
  String get nameDisplayedOnDashboard => 'Anzeigename in der Übersicht';

  @override
  String get apiKeyLabel => 'API-Schlüssel';

  @override
  String get apiKeyHint => 'Leer lassen, um den Standardschlüssel zu nutzen';

  @override
  String get geminiApiKeyManualHint =>
      'Gib einen Gemini API-Schlüssel ein, um den KI-Scanner zu aktivieren.';

  @override
  String get testApiKey => 'API-Schlüssel testen';

  @override
  String get useDefaultKey => 'Standardschlüssel nutzen';

  @override
  String get cloudSyncDescription =>
      'Deine Daten werden sicher in der Cloud synchronisiert';

  @override
  String get editProfileName => 'Profilname';

  @override
  String get profileNameLabel => 'Name';

  @override
  String profileNameSaved(String name) {
    return 'Profilname gespeichert: $name';
  }

  @override
  String profileNameSaveFailed(String error) {
    return 'Profilname konnte nicht gespeichert werden: $error';
  }

  @override
  String get signInToChangeProfileName =>
      'Melde dich an, um deinen Profilnamen zu ändern.';

  @override
  String get referralSubtitle =>
      'Freunde werben und 1 Monat PRO gratis erhalten';

  @override
  String get helpCenterSubtitle => 'FAQ, neue Tickets und Kontaktverlauf';

  @override
  String get activeAquariumSection => 'Aktives Aquarium';

  @override
  String get noActiveAquarium => 'Kein aktives Aquarium';

  @override
  String get addAquariumToStart => 'Füge ein Aquarium hinzu, um zu starten';

  @override
  String get freshwaterType => 'Süßwasser';

  @override
  String get saltwaterType => 'Meerwasser';

  @override
  String get plantedTankType => 'Pflanzen / Holländisch';

  @override
  String get biotopeTankType => 'Biotop';

  @override
  String get shrimpTankType => 'Garnelenbecken';

  @override
  String get dashboardNoAquarium =>
      'Du hast noch kein Aquarium. Füge eines hinzu, um die Übersicht zu sehen.';

  @override
  String get noScheduledTasks => 'Keine geplanten Aufgaben.';

  @override
  String get unnamedReminder => 'Erinnerung';

  @override
  String get manageTaskReminders => 'Aufgaben-Erinnerungen verwalten';

  @override
  String get remindersScreenTitle => 'Aufgaben-Erinnerungen';

  @override
  String get activateProForReminders =>
      'Aktiviere PRO, um Erinnerungen zu verwalten';

  @override
  String get addReminder => 'Erinnerung hinzufügen';

  @override
  String get remindersLoadError => 'Erinnerungen konnten nicht geladen werden.';

  @override
  String get overdueTasks => 'Überfällig';

  @override
  String get todayAndUpcomingTasks => 'Heute und demnächst';

  @override
  String get completedTasks => 'Erledigt';

  @override
  String get snoozeOneDay => 'Um 1 Tag verschieben';

  @override
  String get markReminderIncomplete => 'Als unerledigt markieren';

  @override
  String get markReminderComplete => 'Als erledigt markieren';

  @override
  String get editReminder => 'Aufgabe bearbeiten';

  @override
  String get editReminderDialogTitle => 'Aufgabe bearbeiten';

  @override
  String get showMoreTasks => 'Mehr Aufgaben anzeigen';

  @override
  String get showFewerTasks => 'Weniger Aufgaben anzeigen';

  @override
  String get ammoniaParameterLabel => 'Ammonium/Ammoniak (NH3/NH4)';

  @override
  String get waterChangesSyncFailed =>
      'Wasserwechsel-Verlauf konnte nicht synchronisiert werden. Lokal gespeichert – erneuter Versuch bei Verbindung.';

  @override
  String get addReminderDialogTitle => 'Erinnerung hinzufügen';

  @override
  String get taskTypeLabel => 'Aufgabentyp';

  @override
  String get repeatLabel => 'Wiederholen';

  @override
  String get oneTime => 'Einmalig';

  @override
  String get dailyRecurrence => 'Täglich';

  @override
  String get everyXDays => 'Alle X Tage';

  @override
  String get weeklyRecurrence => 'Wöchentlich';

  @override
  String get monthlyRecurrence => 'Monatlich';

  @override
  String get aquariumTaskSaveFailed =>
      'Aufgabe konnte nicht gespeichert werden. Bitte erneut versuchen.';

  @override
  String get aquariumTaskUpdateFailed =>
      'Aufgabe konnte nicht aktualisiert werden. Bitte erneut versuchen.';

  @override
  String get repeatEveryDays => 'Wiederholen alle (Tage)';

  @override
  String get daysProFeature => 'Tage · PRO-Funktion';

  @override
  String get daysUnit => 'Tage';

  @override
  String get enterPositiveDays => 'Gib eine ganze Zahl größer als null ein.';

  @override
  String everyDays(int days) {
    return 'Alle $days Tage';
  }

  @override
  String get reminderTaskWaterChange => 'Wasserwechsel';

  @override
  String get reminderTaskFilterClean => 'Filter reinigen';

  @override
  String get reminderTaskWaterTest => 'Wassertest';

  @override
  String get reminderTaskFertilizer => 'Düngung';

  @override
  String get quickFertilizing => 'Düngung';

  @override
  String get quickFertilizingSubtitle =>
      'Dosis zum aktiven Aquarium hinzufügen';

  @override
  String get repeatLastFertilizing => 'Letzte Düngung wiederholen';

  @override
  String get repeatLastFertilizingSubtitle =>
      'Formular mit letztem Produkt und Dosis öffnen';

  @override
  String get fertilizerProductLabel => 'Dünger / Produkt';

  @override
  String get fertilizerDoseLabel => 'Dosis';

  @override
  String get fertilizerUnitLabel => 'Einheit';

  @override
  String get fertilizerProductRequired =>
      'Gib den Namen des Düngers oder Produkts ein.';

  @override
  String get noPreviousFertilizingEntry =>
      'Für dieses Aquarium gibt es noch keinen früheren Düngeeintrag.';

  @override
  String get fertilizingEntryAdded => 'Düngeeintrag hinzugefügt.';

  @override
  String get reminderTaskCustom => 'Eigene Aufgabe';

  @override
  String get scheduledAquariumTaskNotification => 'Geplante Aquarienaufgabe';

  @override
  String get localNotificationScheduleFailed =>
      'Benachrichtigung konnte nicht geplant werden.';

  @override
  String get chartHistoryTitle => 'Verlauf der Wasserwerte';

  @override
  String get chartTrendsTitle => 'Trends der Wasserwerte';

  @override
  String get chartTrendsShort => 'Diagramme';

  @override
  String get chartTrendsDescription =>
      'Sieh dir Verlauf und Trends aller gespeicherten Messungen an.';

  @override
  String get chartAddMeasurement => 'Messung hinzufügen';

  @override
  String get chartLoadError =>
      'Messungen konnten nicht geladen werden. Bitte erneut versuchen.';

  @override
  String chartSaveError(String error) {
    return 'Messung konnte nicht gespeichert werden: $error';
  }

  @override
  String chartNoParameterData(String parameter) {
    return 'Keine gespeicherten Messungen für $parameter.';
  }

  @override
  String chartNoParameterDataInRange(String parameter) {
    return 'Keine $parameter-Messungen im gewählten Zeitraum.';
  }

  @override
  String get chartChooseParameter => 'Parameter wählen';

  @override
  String chartChangeOverTime(String parameter) {
    return 'Verlauf · $parameter';
  }

  @override
  String chartOptimalRange(String min, String max, String unit) {
    return 'Optimaler Bereich $min–$max $unit';
  }

  @override
  String get chartAddAnotherMeasurement => 'Weitere Messung hinzufügen';

  @override
  String chartLastMeasurement(String parameter) {
    return 'Letzte Messung · $parameter';
  }

  @override
  String get chartNoPreviousMeasurement => 'Keine vorherige Messung';

  @override
  String get chartStableTrend => 'Stabil im Vergleich zur Vorwert';

  @override
  String get chartRisingTrend => 'Steigend im Vergleich zur Vorwert';

  @override
  String get chartFallingTrend => 'Fallend im Vergleich zur Vorwert';

  @override
  String get chartBelowRange => 'Unter dem Bereich';

  @override
  String get chartAboveRange => 'Über dem Bereich';

  @override
  String get chartWithinRange => 'Im Bereich';

  @override
  String chartStatus(String status) {
    return 'Status: $status';
  }

  @override
  String get chartEmptyTitle => 'Keine Wassermessungen';

  @override
  String get chartEmptyDescription =>
      'Füge deine erste Messung hinzu, um Trends zu sehen.';

  @override
  String get chartAddFirstMeasurement => 'Erste Messung hinzufügen';

  @override
  String get chartRange7Days => '7 Tage';

  @override
  String get chartRange30Days => '30 Tage';

  @override
  String get chartRange90Days => '90 Tage';

  @override
  String get chartRangeAll => 'Gesamt';

  @override
  String get chartNewMeasurement => 'Neue Wassermessung';

  @override
  String get measurementDateTime => 'Datum und Uhrzeit der Messung';

  @override
  String get measurementDateTimeTooOld =>
      'Das Messdatum darf nicht älter als 5 Jahre sein.';

  @override
  String get measurementDateTimeInFuture =>
      'Das Messdatum darf maximal 5 Minuten in der Zukunft liegen.';

  @override
  String get chartOptionalNote => 'Notiz (optional)';

  @override
  String get chartEnterValue => 'Gib einen Wert ein.';

  @override
  String get chartInvalidNumber => 'Gib eine gültige Zahl ein.';

  @override
  String get chartSaving => 'Speichern…';

  @override
  String get chartTwoMeasurementsRequired =>
      'Füge mindestens zwei Messungen hinzu, um das Diagramm zu sehen.';

  @override
  String get chartCompareWith => 'Vergleichen mit…';

  @override
  String get chartCompareNone => 'Kein Vergleich';

  @override
  String get chartCompareNoData =>
      'Keine Messungen für den Vergleichsparameter in diesem Zeitraum.';

  @override
  String get chartShareAction => 'Diagramm teilen';

  @override
  String get chartShareNoData =>
      'Füge zuerst mindestens eine Messung für den gewählten Parameter hinzu.';

  @override
  String get chartShareFailed =>
      'Diagramm konnte nicht vorbereitet oder geteilt werden.';

  @override
  String get chartSharePreparing => 'Bild wird vorbereitet…';

  @override
  String get chartShareSubject => 'Wasserwerte-Diagramm';

  @override
  String get chartShareMinimum => 'Minimum';

  @override
  String get chartShareMaximum => 'Maximum';

  @override
  String get chartShareLatest => 'Aktuell';

  @override
  String get repeatEveryLabel => 'Wiederholen alle';

  @override
  String lastPerformedOn(String date) {
    return 'Zuletzt durchgeführt: $date';
  }

  @override
  String get optionalLabel => 'optional';

  @override
  String speciesMinimumVolumeFrom(int liters) {
    return 'ab $liters L';
  }

  @override
  String deleteLivestockConfirmation(String speciesName) {
    return '$speciesName aus diesem Aquarium entfernen?';
  }

  @override
  String get proFeatureTrialHeadline => 'PRO-Funktion – kostenlos testen';

  @override
  String get geminiConnectionSucceeded => 'Gemini-Verbindung funktioniert.';

  @override
  String get plantQuantityUnit => 'Einheit für Pflanzenmenge';

  @override
  String get quantityPieces => 'Stk.';

  @override
  String get quantityPortions => 'Portionen';

  @override
  String get quantityBaskets => 'Töpfe';

  @override
  String get equipmentTitle => 'Technik und Pflege';

  @override
  String get equipmentLighting => 'Beleuchtung';

  @override
  String get equipmentLightingPower => 'Beleuchtungsleistung';

  @override
  String get equipmentPhotoperiod => 'Tägliche Beleuchtungszeit';

  @override
  String get equipmentCo2System => 'CO2-Anlage';

  @override
  String get equipmentCo2Bubbles => 'CO2-Blasen pro Sekunde';

  @override
  String get equipmentFeeding => 'Fütterungshinweise';

  @override
  String get equipmentNotConfigured =>
      'Noch keine Technik- oder Pflegeinfos hinterlegt.';

  @override
  String get equipmentSaved => 'Technik- und Pflegeinfos gespeichert.';

  @override
  String get equipmentInvalidNumber => 'Gib eine gültige Zahl ein.';

  @override
  String compatibilityVolumeWarning(int actual, int minimum) {
    return 'Das Aquarium ist zu klein: $actual L; empfohlen sind mindestens $minimum L.';
  }

  @override
  String compatibilityPhWarning(num value, num min, num max) {
    return 'Der pH-Wert ($value) liegt außerhalb des empfohlenen Bereichs $min-$max.';
  }

  @override
  String compatibilityTemperatureWarning(num value, num min, num max) {
    return 'Die Temperatur ($value°C) liegt außerhalb des empfohlenen Bereichs $min-$max°C.';
  }

  @override
  String get compatibilityGoodMatch => 'Gute Übereinstimmung';

  @override
  String get compatibilityReviewMatch => 'Vorsicht – bitte prüfen';

  @override
  String get compatibilityConflict => 'Nicht empfohlen – Konflikt erkannt';

  @override
  String compatibilityForAquarium(String name) {
    return 'Bewertung für: $name';
  }

  @override
  String get compatibilityFilterTitle => 'Passend zum Aquarium';

  @override
  String compatibilityFilterDescription(String name) {
    return 'Arten mit Konflikten für „$name“ ausblenden. Arten mit Hinweisen bleiben sichtbar.';
  }

  @override
  String get compatibilityFilterNoAquarium =>
      'Füge ein Aquarium hinzu oder wähle eines aus, um den Filter zu nutzen.';

  @override
  String get compatibilityFilterEnabled => 'Ohne erkannte Konflikte';

  @override
  String get compatibilityFilterDisabled => 'Alle Arten';

  @override
  String get compatibilityNoAquarium =>
      'Füge ein Aquarium hinzu, um Volumen, Wasserwerte und Besatz zu prüfen.';

  @override
  String get compatibilityMissingVolume =>
      'Das Nettovolumen fehlt. Bitte vor dem Kauf ergänzen.';

  @override
  String get compatibilityMissingParameters =>
      'pH-, Temperatur- oder GH-Werte fehlen. Dies ist eine vorläufige Einschätzung.';

  @override
  String compatibilityGhWarning(num value, num min, num max) {
    return 'Der GH-Wert ($value) liegt außerhalb des empfohlenen Bereichs $min-$max.';
  }

  @override
  String compatibilityGroupWarning(int actual, int minimum) {
    return 'Du hast $actual Tiere gewählt; diese Art sollte in einer Gruppe von mindestens $minimum gehalten werden.';
  }

  @override
  String get compatibilityMarineTankWarning =>
      'Der Katalog enthält vorwiegend Süßwasserarten. Bei Meerwasser bitte individuell prüfen.';

  @override
  String get compatibilityShrimpTankFishWarning =>
      'Du fügst einem Garnelenbecken einen Fisch hinzu. Prüfe Größe, Temperament und Risiko für Junggarnelen.';

  @override
  String compatibilityPredatorRisk(String other) {
    return 'Diese Art könnte empfindlichen Besatz wie $other jagen. Trenne die Tiere oder wähle friedlichere Begleiter.';
  }

  @override
  String compatibilityTemperatureStockWarning(String other) {
    return 'Der Temperaturbereich überschneidet sich nicht mit $other im aktuellen Besatz.';
  }

  @override
  String compatibilityPhStockWarning(String other) {
    return 'Der pH-Bereich überschneidet sich nicht mit $other im aktuellen Besatz.';
  }

  @override
  String compatibilityTerritorialRisk(String other) {
    return '$other beansprucht möglicherweise ähnliche Reviere. Biete Verstecke und beobachte das Verhalten.';
  }

  @override
  String compatibilityUnverifiedStock(String other) {
    return '$other wurde im Katalog nicht erkannt. Vergleiche die Ansprüche bitte manuell.';
  }

  @override
  String get compatibilityStockUnavailable =>
      'Der vollständige Besatz konnte noch nicht geprüft werden. Bitte manuell gegenprüfen.';

  @override
  String get compatibilityAcknowledgeWarnings =>
      'Ich verstehe die Warnungen und möchte fortfahren.';

  @override
  String get compatibilityAddWithWarning => 'Trotz Warnung hinzufügen';

  @override
  String get speciesRequirementsTitle => 'Wichtige Ansprüche';

  @override
  String get speciesPurchaseTipsTitle => 'Vor dem Kauf';

  @override
  String get speciesMinimumGroupLabel => 'Empfohlene Gruppe';

  @override
  String speciesMinimumGroupValue(int count) {
    return 'mindestens $count';
  }

  @override
  String speciesPurchaseTipGroup(int count) {
    return 'Halte mindestens $count Tiere – Einzeltiere können gestresst werden.';
  }

  @override
  String get speciesPurchaseTipQuarantine =>
      'Plane eine Quarantäne und Beobachtungszeit vor dem Einsetzen ein.';

  @override
  String get speciesPurchaseTipMeasurements =>
      'Prüfe vor dem Kauf Temperatur, pH, GH und die Stabilität des Beckens.';

  @override
  String get speciesPurchaseTipPlants =>
      'Prüfe Position, Lichtbedarf, Endhöhe und Pflanzmethode.';

  @override
  String get speciesStockReady =>
      'Volumen, Wasserwerte und erkannter Besatz wurden geprüft.';

  @override
  String get compatibilityFilterEmpty =>
      'Keine Arten ohne erkannte Konflikte passen zu dieser Suche.';

  @override
  String get waterAssessmentCritical => 'Kritisch';

  @override
  String get waterAssessmentWarning => 'Warnung';

  @override
  String get waterAssessmentOutsideOptimum => 'Außerhalb Optimum';

  @override
  String get waterAssessmentNormal => 'Im Bereich';

  @override
  String get waterTestsSyncFailed =>
      'Wassertest-Verlauf konnte nicht synchronisiert werden. Prüfe Verbindung und Anmeldung.';

  @override
  String get waterAssessmentCriticalNo3 =>
      'Kritischer NO3-Wert. Ein 30 %-Wasserwechsel wird empfohlen.';

  @override
  String get waterAssessmentPhOutsideSafeRange =>
      'pH liegt außerhalb des sicheren Bereichs von 6,0–8,0.';

  @override
  String get waterAssessmentHighNo3 =>
      'Hoher NO3-Wert. Ein 30 %-Wasserwechsel wird empfohlen.';

  @override
  String get waterAssessmentLowPo4 =>
      'Niedriger PO4-Wert erhöht das Risiko von Grünalgen.';

  @override
  String get waterAssessmentHighPo4 =>
      'Hoher PO4-Wert erhöht das Risiko von Rotalgen.';

  @override
  String waterAssessmentOutsideMeasurementRange(String parameter) {
    return '$parameter liegt außerhalb des Messbereichs.';
  }

  @override
  String waterAssessmentOutsideOptimalRange(
    String parameter,
    num min,
    num max,
    String unit,
  ) {
    return '$parameter liegt außerhalb des Optimums von $min–$max$unit.';
  }

  @override
  String get waterAssessmentWithinOptimalRange =>
      'Der Parameter liegt im optimalen Bereich.';

  @override
  String get waterAssessmentRedfieldRatio =>
      'Das NO3:PO4-Verhältnis liegt außerhalb des empfohlenen Bereichs 10:1–16:1.';

  @override
  String get diagnosticCyanobacteriaRiskTitle => 'Risiko für Cyanobakterien';

  @override
  String get diagnosticCyanobacteriaRiskMessage =>
      'Sehr niedriges NO3 bei aktuellem PO4 kann Blaualgen begünstigen.';

  @override
  String get diagnosticGreenAlgaeRiskTitle => 'Risiko für Grünalgen';

  @override
  String get diagnosticGreenAlgaeRiskMessage =>
      'Niedriges PO4 bei höherem NO3 kann Grünalgen fördern.';

  @override
  String get diagnosticDangerousCo2Title => 'Gefährlich hohes CO2';

  @override
  String get diagnosticDangerousCo2Message =>
      'CO2 über 30 ppm kann zu Sauerstoffmangel bei Fischen führen.';

  @override
  String get diagnosticLowCo2Title => 'Niedriges oder instabiles CO2';

  @override
  String get diagnosticLowCo2Message =>
      'Wenig CO2 schwächt Pflanzen und fördert Rotalgen.';

  @override
  String get diagnosticRedAlgaeRiskTitle => 'Risiko für Rotalgen';

  @override
  String get diagnosticRedAlgaeRiskMessage =>
      'pH-/CO2-Schwankungen schwächen Pflanzen und fördern Rotalgen.';

  @override
  String get diagnosticExcessiveLightingTitle => 'Zu lange Beleuchtungsdauer';

  @override
  String get diagnosticExcessiveLightingMessage =>
      'Mehr als 9 Stunden Licht können Algenwuchs verstärken.';

  @override
  String get diagnosticStableParametersTitle => 'Werte wirken stabil';

  @override
  String get diagnosticStableParametersMessage =>
      'Keine typischen Anzeichen eines Ungleichgewichts gefunden.';

  @override
  String get diagnosticActionStabilizeNo3 =>
      'Messbaren, stabilen NO3-Wert langsam wiederherstellen.';

  @override
  String get diagnosticActionSupplementPo4 =>
      'PO4 prüfen und schrittweise unter NO3-Kontrolle erhöhen.';

  @override
  String get diagnosticActionReduceCo2AndIncreaseSurfaceMovement =>
      'CO2 sofort reduzieren und Oberflächenbewegung erhöhen.';

  @override
  String get diagnosticActionStabilizeCo2 =>
      'CO2-Zufuhr stabilisieren und die Pflanzenreaktion beobachten.';

  @override
  String get diagnosticActionStabilizeCo2AndCirculation =>
      'CO2 konstant halten und die Strömung im Becken verbessern.';

  @override
  String get diagnosticActionReduceLighting =>
      'Während der Stabilisierung das Licht auf 6–8 Stunden reduzieren.';

  @override
  String get diagnosticActionContinueRegularTesting =>
      'Weiterhin regelmäßig testen und Wasserwechsel beibehalten.';

  @override
  String get diagnosticActionMaintainRedfieldRatio =>
      'NO3:PO4 stabil bei etwa 10–20:1 halten.';

  @override
  String get diagnosticRedfieldRatioNoData => 'NO3:PO4-Verhältnis: keine Daten';

  @override
  String diagnosticRedfieldRatio(String ratio) {
    return 'NO3:PO4-Verhältnis: $ratio:1';
  }

  @override
  String get diagnosticActionPlanTitle => 'Maßnahmenplan';

  @override
  String get lastSyncLabel => 'Letzte Sync:';

  @override
  String get lastSyncNone => 'keine gespeicherten Daten';

  @override
  String get done => 'Fertig';

  @override
  String get editAction => 'Bearbeiten';

  @override
  String get deleteAction => 'Löschen';

  @override
  String get referralTitle => 'Empfehlungsprogramm';

  @override
  String get referralHeroTitle => 'Aquarist PRO empfehlen & gratis nutzen!';

  @override
  String get referralHeroDescription =>
      'Erhalte 1 Monat PRO für je 3 geworbene Freunde. Deine Freunde erhalten 50 % Rabatt aufs erste Jahr.';

  @override
  String get referralCodeSection => 'Dein Code';

  @override
  String get copyCode => 'Kopieren';

  @override
  String get shareLink => 'Teilen';

  @override
  String get codeCopied => 'Code in die Zwischenablage kopiert!';

  @override
  String referralProgress(int count) {
    return '$count / 3 erfolgreiche Empfehlungen';
  }

  @override
  String get invitedUsers => 'Eingeladene Nutzer';

  @override
  String get noReferrals => 'Noch keine Empfehlungen.';

  @override
  String get referralAccepted => 'Registrierung angenommen';

  @override
  String get activePro => 'Aktives PRO';

  @override
  String get referralCompleted => 'Empfehlung abgeschlossen';

  @override
  String get awaitingProActivation => 'Wartet auf PRO-Aktivierung';

  @override
  String get referralGoalReached =>
      'Ziel erreicht! Dein Gratis-Monat PRO ist bereit.';

  @override
  String get referralProgressHint =>
      'Jede aktive Empfehlung bringt dich dem Gratis-Monat PRO näher.';

  @override
  String get referralLoadErrorTitle => 'Programm konnte nicht geladen werden';

  @override
  String get connectionRetry =>
      'Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get refreshReferrals => 'Empfehlungen aktualisieren';

  @override
  String referralShareText(String code) {
    return 'Komm zu Aquarist PRO und sichere dir 50 % Rabatt auf das erste Jahr! Mein Code: $code';
  }

  @override
  String get referralCodeTooShort => 'Der Code ist zu kurz.';

  @override
  String get referralInvalidCode => 'Kein Empfehlungscode gefunden.';

  @override
  String get referralSelfReferral =>
      'Du kannst deinen eigenen Code nicht verwenden.';

  @override
  String get referralDeviceUsed =>
      'Dieser Code wurde auf diesem Gerät bereits genutzt.';

  @override
  String get referralAlreadyReferred =>
      'Diesem Konto ist bereits ein Code zugewiesen.';

  @override
  String get referralEmailUnverified =>
      'Bestätige deine E-Mail-Adresse, um die Empfehlung abzuschließen.';

  @override
  String get referralOperationUnavailable =>
      'Diese Aktion ist derzeit nicht verfügbar.';

  @override
  String get referralUnauthenticated =>
      'Deine Sitzung ist abgelaufen. Melde dich erneut an.';

  @override
  String get referralUnavailable =>
      'Das Empfehlungsprogramm ist vorübergehend nicht verfügbar.';

  @override
  String get referralInternal =>
      'Der Code konnte nicht erstellt werden. Bitte erneut versuchen.';

  @override
  String get referralGenericError => 'Aktion fehlgeschlagen.';

  @override
  String get helpCenterTitle => 'Hilfe-Center';

  @override
  String get helpHeroTitle => 'Wir helfen dir gerne';

  @override
  String get helpHeroDescription =>
      'Beschreibe dein Anliegen – das Aquarist PRO-Team meldet sich bei dir.';

  @override
  String get createTicket => 'Neues Ticket erstellen';

  @override
  String myTicketsCount(int count) {
    return 'Meine Tickets ($count)';
  }

  @override
  String get quickAnswers => 'Schnelle Antworten';

  @override
  String get faqAiTitle => 'Was kann der KI-Scanner und welche Limits gelten?';

  @override
  String faqAiAnswer(int scans, int days, int entries) {
    return 'Vor dem Senden wählst du das Ziel: Arterkennung, Problemdiagnose (z. B. Mängel, Algen, Blattverlust) oder beides. Im Free-Tarif ist $scans Scan pro $days Tage inklusive und die letzten $entries Scans werden als vollständige Karten angezeigt. Ältere Scans bleiben stets abrufbar. PRO entfernt das Limit und schaltet den vollen Verlauf frei.';
  }

  @override
  String get faqNo3Title => 'Was tun bei zu hohem Nitratwert (NO3)?';

  @override
  String get faqNo3Answer =>
      'Führe einen Teilwasserwechsel durch, vermeide Überfütterung und prüfe die biologische Filterung. Danach erneut messen statt NO3 abrupt zu senken.';

  @override
  String get faqRemindersTitle =>
      'Wie funktionieren Erinnerungen und Benachrichtigungen?';

  @override
  String get faqRemindersAnswer =>
      'Erinnerungen für Wasserwechsel, Düngung und Aufgaben werden lokal auf deinem Gerät geplant – es wird nur die Systemberechtigung benötigt.';

  @override
  String get faqTransferTitle =>
      'Wie übertrage ich meine Daten auf ein neues Gerät?';

  @override
  String get faqTransferAnswer =>
      'Melde dich auf dem neuen Gerät mit demselben Konto an. Die Cloud-Daten werden automatisch synchronisiert.';

  @override
  String get faqSubscriptionTitle => 'Wie verwalte ich mein PRO-Abo?';

  @override
  String get faqSubscriptionAnswer =>
      'Kündige oder ändere dein Abo in Google Play (Zahlungen & Abos → Abos). Die App enthält weder in Free noch in PRO Werbung.';

  @override
  String get faqMultipleAquariumsTitle =>
      'Wie viele Aquarien kann ich verwalten?';

  @override
  String faqMultipleAquariumsAnswer(int limit) {
    return 'Der Free-Tarif umfasst $limit Aquarium; PRO ist unbegrenzt. Bestehende Becken bleiben auch nach Ende von PRO einsehbar und bearbeitbar.';
  }

  @override
  String get newTicketTitle => 'Neues Ticket';

  @override
  String get ticketCategory => 'Kategorie';

  @override
  String get adminDashboardTitle => 'Admin-Dashboard';

  @override
  String get adminDashboardSubtitle =>
      'Nutzer, Tickets und Abonnements verwalten';

  @override
  String get adminStatsTab => 'Statistiken';

  @override
  String get adminTicketsTab => 'Tickets';

  @override
  String get adminUsersTab => 'Nutzer';

  @override
  String get adminPartnersTab => 'Partner';

  @override
  String get adminSubscriptionsTab => 'Abos';

  @override
  String get adminSortUsers => 'Nutzer sortieren';

  @override
  String get adminSortLastActive => 'Zuletzt aktiv';

  @override
  String get adminSortNewest => 'Zuletzt registriert';

  @override
  String get adminSortAlphabetical => 'Alphabetisch (A–Z)';

  @override
  String get adminAccessDenied => 'Administratorzugriff erforderlich.';

  @override
  String get adminLoading => 'Admin-Daten werden geladen…';

  @override
  String adminLoadError(String error) {
    return 'Admin-Daten konnten nicht geladen werden: $error';
  }

  @override
  String get adminRetry => 'Erneut versuchen';

  @override
  String get adminTotalUsers => 'Registrierte Nutzer';

  @override
  String get adminActivePro => 'Aktive PRO';

  @override
  String get adminMonthlyPlans => 'Monatsabos';

  @override
  String get adminYearlyPlans => 'Jahresabos';

  @override
  String get adminLifetimePlans => 'Lifetime-Pläne';

  @override
  String get adminProConversion => 'PRO-Konversion';

  @override
  String get adminManualGrants => 'Manuelle Freigaben';

  @override
  String get adminTotalTickets => 'Alle Tickets';

  @override
  String get adminOpenTickets => 'Offene Tickets';

  @override
  String get adminSuccessfulReferrals => 'Erfolgreiche Empfehlungen';

  @override
  String get adminFilterAll => 'Alle';

  @override
  String get adminFilterOpen => 'Offen';

  @override
  String get adminFilterInProgress => 'In Bearbeitung';

  @override
  String get adminFilterResolved => 'Gelöst';

  @override
  String get adminFilterClosed => 'Geschlossen';

  @override
  String get adminTicketNoReply => 'Keine Antwort';

  @override
  String get adminTicketReplied => 'Beantwortet';

  @override
  String get adminTicketReplyRead => 'Antwort gelesen';

  @override
  String get adminDeleteTicket => 'Ticket löschen';

  @override
  String get adminDeleteTicketTitle => 'Ticket löschen?';

  @override
  String adminDeleteTicketBody(String subject) {
    return 'Das Ticket „$subject“ wird dauerhaft gelöscht.';
  }

  @override
  String get adminDeleteTicketConfirm => 'Löschen';

  @override
  String get adminTicketDeleted => 'Ticket gelöscht.';

  @override
  String adminTicketDeleteError(String error) {
    return 'Ticket konnte nicht gelöscht werden: $error';
  }

  @override
  String get adminNoTickets => 'Keine Tickets vorhanden.';

  @override
  String get adminStatusOpen => 'Offen';

  @override
  String get adminStatusInProgress => 'In Bearbeitung';

  @override
  String get adminStatusResolved => 'Gelöst';

  @override
  String get adminStatusClosed => 'Geschlossen';

  @override
  String get adminTicketDetails => 'Ticket-Details';

  @override
  String get adminTicketDescription => 'Nachricht';

  @override
  String get adminTicketEmail => 'E-Mail des Melders';

  @override
  String get adminTicketCategory => 'Kategorie';

  @override
  String adminTicketCreated(String date) {
    return 'Erstellt: $date';
  }

  @override
  String get adminTicketAttachment => 'Anhang';

  @override
  String get adminSupportReply => 'Support-Antwort';

  @override
  String get adminSaveTicket => 'Ticket speichern';

  @override
  String get adminTicketSaved => 'Ticket aktualisiert.';

  @override
  String get adminSearchUsers => 'Nach Name oder E-Mail suchen';

  @override
  String get adminNoUsers => 'Keine Nutzer gefunden.';

  @override
  String get adminFreePlan => 'Free';

  @override
  String get adminProPlan => 'PRO';

  @override
  String adminReferralsCount(int count) {
    return '$count erfolgreiche Empfehlungen';
  }

  @override
  String get adminUserDetails => 'Nutzerdetails';

  @override
  String get adminUserEmail => 'E-Mail';

  @override
  String get adminSubscriptionPlan => 'Abo-Tarif';

  @override
  String adminExpiryDate(String date) {
    return 'Läuft ab: $date';
  }

  @override
  String get adminNoExpiry => 'Kein Ablaufdatum';

  @override
  String adminSubscriptionsAll(int count) {
    return 'Alle ($count)';
  }

  @override
  String adminSubscriptionsMonthly(int active, int count) {
    return 'Monatlich · $active/$count';
  }

  @override
  String adminSubscriptionsYearly(int active, int count) {
    return 'Jährlich · $active/$count';
  }

  @override
  String adminSubscriptionsExpiring(int count) {
    return 'Läuft in 7 Tagen ab ($count)';
  }

  @override
  String adminSubscriptionsCanceled(int count) {
    return 'Gekündigt ($count)';
  }

  @override
  String get adminExpiringSoon => 'Läuft bald ab';

  @override
  String adminCanceledActiveUntil(String date) {
    return 'Gekündigt · aktiv bis $date';
  }

  @override
  String adminTimeRemainingDays(int days, int hours) {
    return 'Verbleibend: $days Tage, $hours Std.';
  }

  @override
  String adminTimeRemainingHours(int hours, int minutes) {
    return 'Verbleibend: $hours Std., $minutes Min.';
  }

  @override
  String get adminNoSubscriptions => 'Keine gekauften Tarife vorhanden.';

  @override
  String get adminExpires => 'Gültig bis';

  @override
  String get adminOrderId => 'Bestell-ID';

  @override
  String get adminCopyOrderId => 'Bestell-ID kopieren';

  @override
  String get adminOrderIdCopied => 'Bestell-ID kopiert.';

  @override
  String get adminSubscriptionPaymentTitle => 'Abo und Zahlung';

  @override
  String get adminPurchasedAt => 'Gekauft am';

  @override
  String get adminValidUntil => 'Abo-Gültigkeit';

  @override
  String get adminLastVerified => 'Letzte Prüfung';

  @override
  String get adminNoGooglePlayPurchase => 'Kein Google-Play-Kauf';

  @override
  String get adminPaymentGooglePlay => 'Zahlung bestätigt';

  @override
  String get adminPaymentTrial => 'Testzeitraum';

  @override
  String get adminPaymentGranted => 'Freigegeben / Empfehlung';

  @override
  String get adminPaymentExpired => 'Abgelaufen / unbezahlt';

  @override
  String get adminPaymentUnsynced => 'Aktiv (nicht mit Store synchronisiert)';

  @override
  String get adminPlanMonthly => 'Monatlich';

  @override
  String get adminPlanYearly => 'Jährlich';

  @override
  String get adminGrantPro => 'PRO gewähren';

  @override
  String get adminRevokePro => 'PRO entziehen';

  @override
  String get adminGrantProTitle => 'PRO-Zugang gewähren';

  @override
  String get adminGrantDuration => 'Dauer wählen';

  @override
  String get adminDuration7Days => '7 Tage';

  @override
  String get adminDuration1Day => '1 Tag (24 Stunden)';

  @override
  String get adminDuration14Days => '14 Tage';

  @override
  String get adminDuration1Month => '1 Monat';

  @override
  String get adminDuration1Year => '1 Jahr';

  @override
  String get adminDurationIndefinite => 'Unbefristet';

  @override
  String get adminGrantSuccess => 'PRO-Zugang gewährt.';

  @override
  String get adminRevokeSuccess => 'PRO-Zugang entzogen.';

  @override
  String get adminInvitedUsers => 'Eingeladene Personen';

  @override
  String get adminNoInvitedUsers => 'Noch keine eingeladenen Nutzer.';

  @override
  String get adminReferralPending => 'Ausstehend';

  @override
  String get adminReferralCompleted => 'Abgeschlossen';

  @override
  String get adminNameUnavailable => 'Name nicht verfügbar';

  @override
  String get adminConfirmRevokeTitle => 'PRO-Zugang entziehen?';

  @override
  String get adminConfirmRevokeBody =>
      'Dieser Nutzer verliert sofort den PRO-Zugang.';

  @override
  String get adminConfirm => 'Bestätigen';

  @override
  String get adminCancel => 'Abbrechen';

  @override
  String get adminAddPartner => 'Partner hinzufügen';

  @override
  String get adminEditPartner => 'Partner bearbeiten';

  @override
  String get adminNoPartners => 'Noch keine Partner vorhanden.';

  @override
  String get adminPartnerVisibility => 'Für Nutzer sichtbar';

  @override
  String get adminPartnerVisibilityHint =>
      'Versteckte Partner bleiben im Admin-Bereich sichtbar.';

  @override
  String get adminPartnerVisibilitySaved => 'Sichtbarkeit gespeichert.';

  @override
  String get adminPartnerName => 'Name';

  @override
  String get adminPartnerCategory => 'Kategorie';

  @override
  String get adminPartnerSubtitle => 'Untertitel (optional)';

  @override
  String get adminPartnerDescription => 'Beschreibung';

  @override
  String get adminPartnerUrl => 'URL';

  @override
  String get adminPartnerPromoCode => 'Rabattcode (optional)';

  @override
  String get adminPartnerPromoText => 'Aktionstext (optional)';

  @override
  String get adminPartnerTip => 'Partnertipp (optional)';

  @override
  String get adminPartnerOrderLabel => 'Reihenfolge';

  @override
  String adminPartnerOrder(int order) {
    return 'Reihenfolge: $order';
  }

  @override
  String get adminPartnerRequired => 'Pflichtfeld.';

  @override
  String get adminPartnerInvalidUrl =>
      'Gib eine gültige URL mit http:// oder https:// ein.';

  @override
  String get adminPartnerOrderInvalid => 'Gib eine gültige ganze Zahl ein.';

  @override
  String get adminRegisteredAt => 'Registrierungsdatum';

  @override
  String get adminLastActiveAt => 'Zuletzt aktiv';

  @override
  String get adminNoData => 'Keine Daten';

  @override
  String get adminSendPasswordReset => 'Passwort-Reset senden';

  @override
  String get adminPasswordResetSent => 'Link zum Zurücksetzen gesendet.';

  @override
  String get adminPasswordResetGoogleOnly =>
      'Dieses Konto nutzt Google-Anmeldung und hat kein Passwort.';

  @override
  String get adminDeleteAccount => 'Konto löschen';

  @override
  String get adminDeleteAccountTitle => 'Unwiderrufliche Kontolöschung';

  @override
  String get adminDeleteAccountBody =>
      'Löscht Konto, Nutzerdaten, Dateien und zugehörige Dokumente dauerhaft.';

  @override
  String get adminDeleteAccountSecondTitle => 'Diesen Nutzer löschen?';

  @override
  String adminDeleteAccountSecondBody(String email) {
    return 'Bestätige die Löschung von $email erneut.';
  }

  @override
  String get adminDeleteAccountSuccess => 'Nutzerkonto wurde gelöscht.';

  @override
  String get adminEmailUnavailable => 'Keine E-Mail-Adresse verfügbar.';

  @override
  String get adminAccountProvidersLoadError =>
      'Anmeldemethode konnte nicht ermittelt werden.';

  @override
  String get journalEntryDetails => 'Eintragsdetails';

  @override
  String get journalEntryDate => 'Eintragsdatum';

  @override
  String get journalEntryParameters => 'Zugehörige Parameter';

  @override
  String get journalEditEntry => 'Eintrag bearbeiten';

  @override
  String get journalEntryUpdated => 'Eintrag aktualisiert.';

  @override
  String get journalDeleteEntryTitle => 'Eintrag löschen?';

  @override
  String journalDeleteEntryBody(String title) {
    return 'Eintrag „$title“ wird dauerhaft gelöscht.';
  }

  @override
  String get journalEntryDeleted => 'Eintrag gelöscht.';

  @override
  String get journalEntryDeleteError => 'Eintrag konnte nicht gelöscht werden.';

  @override
  String get journalEntryUpdateError =>
      'Eintrag konnte nicht aktualisiert werden.';

  @override
  String get ticketBugCategory => '🐛 Fehler melden';

  @override
  String get ticketFeatureCategory => '💡 Neue Funktion / Idee';

  @override
  String get ticketSubscriptionCategory => '💳 Zahlung / PRO-Abo';

  @override
  String get ticketBusinessCategory => '🤝 Partnerschaft / Kontakt';

  @override
  String get ticketOtherCategory => '❓ Sonstige Frage';

  @override
  String get ticketSubject => 'Betreff';

  @override
  String get ticketSubjectHint => 'Problem kurz beschreiben';

  @override
  String get ticketDescription => 'Ausführliche Beschreibung';

  @override
  String get ticketDescriptionHint =>
      'Was ist passiert? Wie lässt es sich reproduzieren?';

  @override
  String get ticketDescriptionMin =>
      'Die Beschreibung muss mindestens 15 Zeichen haben.';

  @override
  String get ticketSubjectRequired => 'Gib einen Betreff ein.';

  @override
  String get ticketAuthRequired => 'Melde dich an, um ein Ticket zu senden.';

  @override
  String get ticketPermissionError =>
      'Kein Zugriff auf Tickets. Melde dich erneut an.';

  @override
  String get ticketOfflineError => 'Keine Internetverbindung.';

  @override
  String get ticketIndexError =>
      'Tickets konnten nicht geladen werden (Firestore-Index fehlt).';

  @override
  String get ticketGenericError =>
      'Aktion fehlgeschlagen. Bitte erneut versuchen.';

  @override
  String get attachImage => 'Foto / Screenshot anhängen';

  @override
  String changeAttachment(String name) {
    return 'Anhang ändern: $name';
  }

  @override
  String get removeAttachment => 'Anhang entfernen';

  @override
  String get sendingTicket => 'Senden…';

  @override
  String get sendTicket => 'Ticket senden';

  @override
  String get ticketSent => 'Ticket erfolgreich gesendet.';

  @override
  String ticketPhotoReadError(String error) {
    return 'Foto konnte nicht gelesen werden: $error';
  }

  @override
  String get myTicketsTitle => 'Meine Tickets';

  @override
  String get noTickets => 'Noch keine Tickets';

  @override
  String get ticketDetails => 'Ticket-Details';

  @override
  String get ticketSupportReply => 'Support-Antwort';

  @override
  String ticketCreatedAt(String date) {
    return 'Erstellt: $date';
  }

  @override
  String get ticketDescriptionSection => 'Beschreibung';

  @override
  String get ticketTechnicalInfo => 'Technische Infos';

  @override
  String get ticketAttachmentError => 'Anhang konnte nicht angezeigt werden.';

  @override
  String get ticketStatusOpen => 'Offen';

  @override
  String get ticketStatusInProgress => 'In Bearbeitung';

  @override
  String get ticketStatusResolved => 'Gelöst';

  @override
  String get ticketStatusClosed => 'Geschlossen';

  @override
  String get categoryShrimp => 'Garnelen';

  @override
  String get categorySnails => 'Schnecken';

  @override
  String get categoryCrabs => 'Krabben';

  @override
  String get categoryCorals => 'Korallen';

  @override
  String get feedingNotes => 'Fütterung';

  @override
  String get behaviorNotes => 'Verhalten';

  @override
  String get careNotes => 'Pflegeansprüche';

  @override
  String get compatibilityNotChecked => 'Unvollständige Prüfung';

  @override
  String livestockUnverifiedSpecies(int count) {
    return '$count Einträge sind nicht im Katalog. Bitte manuell prüfen.';
  }

  @override
  String get categoryOther => 'Sonstiges';

  @override
  String get categoryFauna => 'Fauna';

  @override
  String get categoryFlora => 'Flora';

  @override
  String get speciesCategoryLabel => 'Art';

  @override
  String get category => 'Kategorie';

  @override
  String livestockCount(int count) {
    return 'Anzahl: $count';
  }

  @override
  String get plantPositionForeground => 'Vordergrund';

  @override
  String get plantPositionMidground => 'Mittelgrund';

  @override
  String get plantPositionBackground => 'Hintergrund';

  @override
  String get plantPositionEpiphyte => 'Aufsitzer';

  @override
  String get plantPositionFloating => 'Schwimmpflanze';

  @override
  String get plantPositionFieldLabel => 'Position';

  @override
  String get journalCategoryObservation => 'Beobachtung';

  @override
  String get journalCategoryFishHealth => 'Fischgesundheit';

  @override
  String get journalCategoryPlantGrowth => 'Pflanzenwuchs';

  @override
  String get journalCategoryAlgae => 'Algen';

  @override
  String get journalCategoryEquipment => 'Technik / Upgrades';

  @override
  String get aquariumsSectionTitle => 'Meine Aquarien';

  @override
  String get cloudSyncSubtitle => 'Daten in der Cloud synchronisiert';

  @override
  String get addAquariumTooltip => 'Aquarium hinzufügen';

  @override
  String get aquariumAddedMessage => 'Aquarium hinzugefügt.';

  @override
  String get aquariumUpdatedMessage => 'Aquarium gespeichert.';

  @override
  String get deleteAquariumTitle => 'Aquarium löschen?';

  @override
  String deleteAquariumPrompt(String name) {
    return 'Aquarium „$name“ und alle Messungen werden gelöscht.';
  }

  @override
  String get aquariumDeletedMessage => 'Aquarium gelöscht.';

  @override
  String get aquariumLoadError => 'Aquarien konnten nicht geladen werden.';

  @override
  String aquariumPickerLoadError(String error) {
    return 'Aquarien konnten nicht geladen werden: $error';
  }

  @override
  String aquariumEstablishedOn(String date) {
    return 'Eingerichtet am $date';
  }

  @override
  String get addAquariumTitle => 'Aquarium hinzufügen';

  @override
  String get aquariumNameLabel => 'Name des Aquariums';

  @override
  String get aquariumNameRequired => 'Gib einen Namen ein.';

  @override
  String get aquariumCapacityLabel => 'Volumen';

  @override
  String get aquariumCapacityInvalid => 'Gib ein Volumen größer als null ein.';

  @override
  String get aquariumTypeLabel => 'Aquarientyp';

  @override
  String get aquariumSetupDateLabel => 'Einrichtungsdatum';

  @override
  String get aquariumOptionsTooltip => 'Optionen';

  @override
  String get noAquariumsAdded => 'Noch keine Aquarien';

  @override
  String get addFirstAquariumAction => 'Erstes Aquarium hinzufügen';

  @override
  String get aquariumDetailsTitle => 'Aquariendetails';

  @override
  String get aquariumDetailsLoadError =>
      'Details konnten nicht geladen werden.';

  @override
  String get noWaterMeasurements => 'Keine Wassermessungen.';

  @override
  String get reportPdfAction => 'PDF-Bericht';

  @override
  String get reportPdfMaintenanceAction => 'PDF-Bericht & Pflegeplan';

  @override
  String get reportProHeadline =>
      'Exportiere Wasserwerte, Düngung und Pflegeverlauf mit Aquarist PRO als PDF.';

  @override
  String get reportRangeTitle => 'Verlaufsbericht';

  @override
  String get reportRangeDescription =>
      'Wähle den Zeitraum für den PDF-Bericht.';

  @override
  String reportRangeDays(int days) {
    return 'Letzte $days Tage';
  }

  @override
  String get reportGenerateAction => 'Erstellen und teilen';

  @override
  String reportGenerationError(String error) {
    return 'Bericht konnte nicht erstellt werden: $error';
  }

  @override
  String get estimatedWeightLabel => 'Geschätztes Gewicht';

  @override
  String get browseSpeciesAtlas => 'Artenatlas öffnen';

  @override
  String get addCustomSpecies => 'Eigene Art hinzufügen';

  @override
  String get speciesNameLabel => 'Artname';

  @override
  String get speciesNameRequired => 'Gib einen Artnamen ein.';

  @override
  String get latinNameOptionalLabel => 'Lateinischer Name (optional)';

  @override
  String get speciesCountLabel => 'Anzahl';

  @override
  String get positiveCountRequired => 'Gib eine Zahl größer als null ein.';

  @override
  String get addFirstSpecies => 'Erste Art hinzufügen';

  @override
  String get livestockLoadError => 'Besatz konnte nicht geladen werden.';

  @override
  String livestockSyncError(String error) {
    return 'Besatz konnte nicht synchronisiert werden: $error';
  }

  @override
  String get signInToViewLivestock => 'Melde dich an, um den Besatz zu sehen.';

  @override
  String get unknownSpecies => 'Unbekannte Art';

  @override
  String addedOnDate(String date) {
    return 'Hinzugefügt: $date';
  }

  @override
  String get decreaseQuantityTooltip => 'Anzahl verringern';

  @override
  String get increaseQuantityTooltip => 'Anzahl erhöhen';

  @override
  String get stockHealthTitle => 'Gesundheit & Kompatibilität';

  @override
  String get livestockWarnings => 'Warnungen';

  @override
  String get livestockCompatible => 'Kompatibel';

  @override
  String minimumVolumeForStock(int required, String capacity) {
    return 'Mindestvolumen für Besatz: $required L / $capacity L';
  }

  @override
  String stockCapacityExceeded(int liters) {
    return 'Der Besatz überschreitet das Beckenvolumen um $liters L.';
  }

  @override
  String noSharedRangeFor(String conflicts) {
    return 'Kein gemeinsamer Bereich für: $conflicts';
  }

  @override
  String get calendarTasksTitle => 'Aufgabenkalender';

  @override
  String get addTask => 'Aufgabe hinzufügen';

  @override
  String get newTask => 'Neue Aufgabe';

  @override
  String get taskTitleLabel => 'Titel';

  @override
  String get descriptionLabel => 'Beschreibung';

  @override
  String get reminderTimeLabel => 'Erinnerungszeit';

  @override
  String get noteLabel => 'Notiz';

  @override
  String get tagsCommaSeparated => 'Tags, durch Kommas getrennt';

  @override
  String get attachLatestWaterMeasurement => 'Letzte Wassermessung anhängen';

  @override
  String photosReadyToSave(int count) {
    return '$count Fotos bereit';
  }

  @override
  String get entryAddedMessage => 'Eintrag hinzugefügt.';

  @override
  String get reminderAddedMessage => 'Erinnerung hinzugefügt.';

  @override
  String get addEntryTooltip => 'Eintrag hinzufügen';

  @override
  String get addReminderTooltip => 'Erinnerung hinzufügen';

  @override
  String get calendarLoadError => 'Kalender konnte nicht geladen werden.';

  @override
  String get journalLoadError => 'Tagebuch konnte nicht geladen werden.';

  @override
  String get noJournalEntries => 'Noch keine Einträge.';

  @override
  String get compareBeforeAfterTitle => 'Vorher / Nachher';

  @override
  String get photoCompareMinimumCount =>
      'Füge mindestens zwei Fotos zum Tagebuch hinzu.';

  @override
  String get photoThen => 'Vorher';

  @override
  String get photoNow => 'Nachher';

  @override
  String get showPassword => 'Passwort anzeigen';

  @override
  String get hidePassword => 'Passwort verbergen';

  @override
  String get back => 'Zurück';

  @override
  String get referralCodeOptional => 'Empfehlungscode? (optional)';

  @override
  String get firebaseGenericError => 'Verbindung zu Firebase fehlgeschlagen.';

  @override
  String get resetPasswordTitle => 'Passwort zurücksetzen';

  @override
  String get emailAddressLabel => 'E-Mail-Adresse';

  @override
  String get sendResetLinkAction => 'Link senden';

  @override
  String get passwordResetSuccess => 'Link zum Zurücksetzen gesendet.';

  @override
  String get signInToViewPhotos => 'Melde dich an, um Fotos zu sehen.';

  @override
  String get photoLoadError => 'Fotos konnten nicht geladen werden.';

  @override
  String get compareFirstLatestPhotos => 'Erstes und letztes Foto vergleichen';

  @override
  String get unlimitedPhotoJournal => 'Unbegrenztes Fototagebuch';

  @override
  String get photoSavedMessage => 'Foto gespeichert.';

  @override
  String get photoCaptionTitle => 'Bildbeschreibung';

  @override
  String get optionalPhotoDescription => 'Optionale Beschreibung';

  @override
  String get mainPhoto => 'Hauptfoto';

  @override
  String get setAsAquariumCover => 'Als Titelbild festlegen';

  @override
  String get twoPhotosRequired => 'Mindestens zwei Fotos erforderlich.';

  @override
  String get compareProgressTitle => 'Fortschritt vergleichen';

  @override
  String get maintenanceScheduleTitle => 'Pflegeplan';

  @override
  String get maintenanceLoadError => 'Pflegeplan konnte nicht geladen werden.';

  @override
  String get maintenanceEmpty => 'Noch keine Pflegeaufgaben.';

  @override
  String maintenanceTaskAddedError(String error) {
    return 'Aufgabe konnte nicht hinzugefügt werden: $error';
  }

  @override
  String maintenanceTaskUpdateError(String error) {
    return 'Aufgabe konnte nicht aktualisiert werden: $error';
  }

  @override
  String maintenanceTaskCompleted(String title) {
    return 'Erledigt: $title';
  }

  @override
  String get editTaskTooltip => 'Aufgabe bearbeiten';

  @override
  String get performTask => 'Erledigen';

  @override
  String get taskOverdue => 'Überfällig';

  @override
  String taskDueInDays(int days) {
    return 'In $days Tagen';
  }

  @override
  String get maintenanceTaskTypeLabel => 'Aufgabentyp';

  @override
  String get maintenanceLastPerformed => 'Zuletzt durchgeführt';

  @override
  String get maintenanceTaskFeeding => 'Fütterung';

  @override
  String get maintenanceTaskWaterChange => 'Wasserwechsel';

  @override
  String get maintenanceTaskFilterCleaning => 'Filter reinigen';

  @override
  String get maintenanceTaskPlantTrimming => 'Pflanzen schneiden';

  @override
  String get maintenanceTaskFertilizing => 'Düngen';

  @override
  String get maintenanceTaskQuickCheck => 'Kurzcheck';

  @override
  String get maintenanceTaskCustom => 'Andere Aufgabe';

  @override
  String get editMaintenanceTask => 'Aufgabe bearbeiten';

  @override
  String get addMaintenanceTask => 'Pflegeaufgabe hinzufügen';

  @override
  String get fertilizerDoseInstructions =>
      'Gib das Beckenvolumen ein und wähle einen Düngertyp.';

  @override
  String get fertilizerVolumeExample => 'z. B. 100';

  @override
  String get litersUnit => 'Liter';

  @override
  String get fertilizerTypeLabel => 'Düngertyp';

  @override
  String get fertilizerMicro => 'Mikrodünger';

  @override
  String get fertilizerMacroNpk => 'Makrodünger (NPK)';

  @override
  String get fertilizerPotassium => 'Kalium (K)';

  @override
  String get calculateDoseAction => 'Dosis berechnen';

  @override
  String get enterAquariumVolume => 'Gib das Beckenvolumen ein.';

  @override
  String get enterPositiveNumber => 'Gib eine Zahl größer als null ein.';

  @override
  String get calculatorInvalidValues => 'Prüfe die eingegebenen Werte.';

  @override
  String netCapacitySaved(String liters) {
    return 'Nettovolumen gespeichert: $liters L';
  }

  @override
  String get ammoniaNonDetectableTarget => 'Ziel: nicht nachweisbar (0 mg/L)';

  @override
  String get nitriteNonDetectableTarget => 'Ziel: nicht nachweisbar (0 mg/L)';

  @override
  String get waterAssessmentNitriteDetected =>
      'NO2 nachgewiesen. Nitrit ist schädlich für Fische – bitte zeitnah handeln.';

  @override
  String get waterAssessmentAmmoniaDetected =>
      'NH3/NH4 nachgewiesen. Selbst geringe Werte können je nach pH und Temperatur gefährlich sein.';

  @override
  String get waterAssessmentReferenceOnly => 'Nur Richtwert';

  @override
  String get tdsNoUniversalTarget =>
      'Kein universeller Zielwert – mit Besatz und Ausgangswasser vergleichen.';

  @override
  String get knowledgeBaseAddAquariumPrompt =>
      'Füge ein Aquarium hinzu, um die Kompatibilität zu prüfen.';

  @override
  String get diagnoseWithProTooltip => 'PRO-Diagnose';

  @override
  String get knowledgeCategoryAlgae => 'Algen';

  @override
  String temperamentLabel(String value) {
    return 'Temperament: $value';
  }

  @override
  String get plantRequirementsTitle => 'Pflanzenansprüche';

  @override
  String get lightLabel => 'Licht';

  @override
  String get co2Label => 'CO2';

  @override
  String get growthRateLabel => 'Wachstum';

  @override
  String get positionLabel => 'Position';

  @override
  String get algaeSymptomsTitle => 'Symptome & Bekämpfung';

  @override
  String get causesLabel => 'Ursachen';

  @override
  String get symptomsLabel => 'Symptome';

  @override
  String get controlPlanLabel => 'Plan';

  @override
  String get difficultyAdvanced => 'fortgeschritten';

  @override
  String get temperamentShoalingPeaceful => 'friedlich, gesellig';

  @override
  String get temperamentShoalingPeacefulFeminine => 'friedlich, gesellig';

  @override
  String get daysUnitShort => 'Tage';

  @override
  String get weeksUnit => 'Wochen';

  @override
  String get monthsUnit => 'Monate';

  @override
  String recurrenceDayUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tage',
      one: 'Tag',
    );
    return '$_temp0';
  }

  @override
  String recurrenceWeekUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wochen',
      one: 'Woche',
    );
    return '$_temp0';
  }

  @override
  String recurrenceMonthUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Monate',
      one: 'Monat',
    );
    return '$_temp0';
  }

  @override
  String get intervalUnitLabel => 'Einheit';

  @override
  String get savedNetCapacityLabel => 'Gespeichertes Nettovolumen';

  @override
  String get useSavedNetCapacity => 'Gespeichertes Volumen nutzen';

  @override
  String get loadSavedNetCapacity => 'In Rechner laden';

  @override
  String get applyCalculatorVolume => 'Auf Aquarium anwenden';

  @override
  String get upcomingSummaryTitle => 'Plan für den nächsten Zeitraum';

  @override
  String get oneMonthHorizon => '1 Monat';

  @override
  String get twoMonthsHorizon => '2 Monate';

  @override
  String occurrencesCount(int count) {
    return 'Termine im Zeitraum: $count';
  }

  @override
  String get noUpcomingTasksInHorizon => 'Keine Termine im gewählten Zeitraum.';

  @override
  String get editTankDetails => 'Aquariendetails ergänzen';

  @override
  String get temperamentActivePeaceful => 'friedlich, aktiv';

  @override
  String get temperamentTerritorialPeaceful => 'friedlich, revierbildend';

  @override
  String get temperamentTerritorialMale => 'Männchen revierbildend';

  @override
  String get lightLow => 'Wenig';

  @override
  String get lightLowMedium => 'Wenig bis mittel';

  @override
  String get lightMedium => 'Mittel';

  @override
  String get lightMediumHigh => 'Mittel bis hoch';

  @override
  String get co2NotRequired => 'Nicht nötig';

  @override
  String get co2Optional => 'Optional';

  @override
  String get co2Recommended => 'Empfohlen';

  @override
  String get growthSlow => 'Langsam';

  @override
  String get growthMedium => 'Mittel';

  @override
  String get growthFast => 'Schnell';

  @override
  String get plantPositionMiddleRoot => 'Mittelgrund / Wurzel';

  @override
  String get plantPositionMiddleBackground => 'Mittelgrund / Hintergrund';

  @override
  String get plantPositionMiddle => 'Mittelgrund';

  @override
  String get plantPositionBack => 'Hintergrund';

  @override
  String get plantPositionFront => 'Vordergrund';

  @override
  String get plantPositionCarpet => 'Bodendecker';

  @override
  String get algaeNameBlackBeard => 'Pinselalgen';

  @override
  String get algaeNameGreen => 'Grünalgen';

  @override
  String get algaeNameCyanobacteria => 'Cyanobakterien';

  @override
  String get algaeNameDiatoms => 'Kieselalgen';

  @override
  String get algaeCauseCo2Fluctuations => 'CO2-Schwankungen';

  @override
  String get algaeCausePoorCirculation => 'Schwache Strömung';

  @override
  String get algaeCauseUnstableFertilization => 'Unregelmäßige Düngung';

  @override
  String get algaeCauseExcessLight => 'Zu viel Licht';

  @override
  String get algaeCausePo4Deficiency => 'PO4-Mangel';

  @override
  String get algaeCauseUnstableCo2 => 'Instabiles CO2';

  @override
  String get algaeCauseNo3Deficiency => 'Kein NO3';

  @override
  String get algaeCauseStagnantWater => 'Stehendes Wasser';

  @override
  String get algaeCauseOrganicMatter => 'Zu viel organischer Abfall';

  @override
  String get algaeCauseNewTank => 'Neues Aquarium';

  @override
  String get algaeCauseSilicates => 'Silikate im Wasser';

  @override
  String get algaeCauseImmatureFilter => 'Uneingefahrener Filter';

  @override
  String get algaeSymptomBlackTufts =>
      'Schwarze oder rötliche Büschel an Blättern und Deko';

  @override
  String get algaeSymptomGreenFilm =>
      'Grüner Belag an Scheiben oder Punkte auf Blättern';

  @override
  String get algaeSymptomCyanobacteriaMat =>
      'Schleimiger blaugrüner Belag mit typischem Geruch';

  @override
  String get algaeSymptomBrownDust =>
      'Brauner Staub auf Scheiben, Bodengrund und Deko';

  @override
  String get algaeActionStabilizeCo2 =>
      'CO2-Zufuhr stabilisieren und Strömung verbessern.';

  @override
  String get algaeActionRemoveAffected =>
      'Befallene Blätter und Deko entfernen.';

  @override
  String get algaeActionReduceLight =>
      'Licht auf 6–8 Stunden begrenzen und eine Woche beobachten.';

  @override
  String get algaeActionCleanGlass =>
      'Licht reduzieren und Scheiben regelmäßig reinigen.';

  @override
  String get algaeActionSupplementPo4 => 'PO4 prüfen und langsam erhöhen.';

  @override
  String get algaeActionAddFastPlants =>
      'Mehr schnellwachsende Pflanzen einsetzen.';

  @override
  String get algaeActionRemoveMat =>
      'Belag mechanisch entfernen und größeren Wasserwechsel durchführen.';

  @override
  String get algaeActionRestoreNo3 =>
      'Messbaren NO3-Wert herstellen und Strömung verbessern.';

  @override
  String get algaeActionReduceFeeding =>
      'Licht und Fütterung bis zur Stabilisierung reduzieren.';

  @override
  String get algaeActionCleanDiatoms =>
      'Belag beim Wasserwechsel entfernen und regelmäßig pflegen.';

  @override
  String get algaeActionMatureFilter =>
      'Biofilter reifen lassen; nie alle Medien auf einmal reinigen.';

  @override
  String get algaeActionCheckSilicates =>
      'Bei anhaltendem Problem Silikatwert im Leitungswasser prüfen.';

  @override
  String get substrateActiveSoil => 'Soil (aktiv)';

  @override
  String get substrateMineral => 'Mineralischer Bodengrund';

  @override
  String get substrateOther => 'Sonstiges';

  @override
  String get changeAlgaePhoto => 'Algenfoto ändern';

  @override
  String get analyzingConditions => 'Bedingungen werden analysiert…';

  @override
  String get analyzingAlgaeAndParameters =>
      'Algen und Wasserwerte werden analysiert…';

  @override
  String algaeDiagnosisTitle(String name) {
    return 'Algendiagnose: $name';
  }

  @override
  String get actionPlanTitle => 'Maßnahmenplan';

  @override
  String get scannerAnalyzingPhoto => 'Foto wird analysiert…';

  @override
  String get scannerAnalyzingSpecies =>
      'Fisch- oder Pflanzenfoto wird analysiert…';

  @override
  String scannerPhotoOpenError(String error) {
    return 'Foto konnte nicht geöffnet werden: $error';
  }

  @override
  String get scannerAnalysisTimeout =>
      'Die Analyse hat zu lange gedauert. Prüfe deine Verbindung.';

  @override
  String get scannerLockedTitle => 'Intelligenten KI-Scanner freischalten';

  @override
  String get scannerLockedDescription =>
      'PRO analysiert Fischgesundheit, Pflanzenprobleme und Algen anhand von Fotos.';

  @override
  String get scannerUnlockPro => 'PRO-Scanner freischalten';

  @override
  String get scannerIntro =>
      'Fotografiere einen Fisch, eine Pflanze oder Algen für eine erste KI-Einschätzung.';

  @override
  String get scannerTakePhoto => 'Foto aufnehmen';

  @override
  String get scannerChoosePhoto => 'Aus Galerie wählen';

  @override
  String get scannerNoPhotoSelected =>
      'Wähle oder fotografiere ein Motiv, um zu starten.';

  @override
  String get scannerSelectingPhoto => 'Foto wird geladen…';

  @override
  String get scannerAnalyzeAction => 'Foto analysieren';

  @override
  String get scannerNewAnalysis => 'Neue Analyse starten';

  @override
  String get scannerLoadingTitle => 'Bild und Symptome werden analysiert…';

  @override
  String get scannerLoadingDescription =>
      'Die KI prüft sichtbare Merkmale. Das dauert einen Moment.';

  @override
  String get scannerErrorTitle => 'Analyse fehlgeschlagen';

  @override
  String get scannerTryAgain => 'Erneut versuchen';

  @override
  String get scannerCameraPermissionDenied =>
      'Kamerazugriff verweigert. Erlaube ihn in den Einstellungen oder wähle ein Galeriefoto.';

  @override
  String get scannerCameraUnavailable =>
      'Kamera nicht verfügbar. Bitte wähle ein Foto aus der Galerie.';

  @override
  String get scannerPhotoPickerFailure =>
      'Foto konnte nicht ausgewählt werden. Prüfe die Berechtigungen.';

  @override
  String get scannerInvalidImage =>
      'Das Bild ist leer oder konnte nicht gelesen werden.';

  @override
  String get scannerUnsupportedImage =>
      'Wähle ein Bild als JPEG, PNG, WebP oder GIF.';

  @override
  String get scannerAuthenticationRequired =>
      'Sitzung abgelaufen. Melde dich erneut an.';

  @override
  String get scannerProRequired =>
      'Der KI-Scanner erfordert ein aktives PRO-Abo.';

  @override
  String get scannerBackendConfiguration =>
      'Der KI-Dienst ist momentan nicht korrekt konfiguriert.';

  @override
  String get scannerDebugDetails => 'Diagnosedetails';

  @override
  String get scannerApiKeyMissing =>
      'KI-Scanner vorübergehend nicht verfügbar.';

  @override
  String get scannerApiKeyInvalid => 'KI-Dienst vorübergehend nicht verfügbar.';

  @override
  String get scannerNetworkFailure => 'Keine Verbindung zum KI-Dienst.';

  @override
  String get scannerServiceBusy =>
      'KI-Dienst ist momentan ausgelastet. Bitte gleich erneut versuchen.';

  @override
  String get scannerServiceUnavailable =>
      'KI-Dienst vorübergehend nicht erreichbar.';

  @override
  String get scannerInvalidResponse =>
      'Unlesbares Ergebnis. Versuche ein schärferes Foto.';

  @override
  String get scannerRequestFailure => 'KI-Anfrage fehlgeschlagen.';

  @override
  String get scannerUnexpectedFailure => 'Unerwarteter Fehler bei der Analyse.';

  @override
  String get scannerImageTooLarge =>
      'Das Foto ist zu groß. Bitte kleineres Bild wählen.';

  @override
  String get scannerGalleryPermissionDenied =>
      'Galeriezugriff verweigert. Erlaube ihn in den Einstellungen.';

  @override
  String get scannerServerError =>
      'Interner Serverfehler bei der Analyse. Versuche es gleich noch einmal.';

  @override
  String get scannerOpenSettings => 'Einstellungen öffnen';

  @override
  String scannerErrorCode(String code) {
    return 'Fehlercode: $code';
  }

  @override
  String scannerConfidence(int percent) {
    return 'Sicherheit: $percent %';
  }

  @override
  String get scannerCategoryFishDisease => 'Mögliches Gesundheitsproblem';

  @override
  String get scannerCategoryPlantIssue => 'Pflanzenproblem';

  @override
  String get scannerCategoryAlgae => 'Algen';

  @override
  String get scannerCategoryOther => 'Allgemeine Beobachtung';

  @override
  String get scannerCareNotice =>
      'Die KI-Einschätzung ist keine tierärztliche Diagnose. Symptome und Wasserwerte vor einer Behandlung prüfen.';

  @override
  String get aiCaseSaveToAquarium => 'KI-Fall im Aquarium speichern';

  @override
  String get aiCaseLoginRequired =>
      'Melde dich an, um einen Fall zu speichern.';

  @override
  String get aiCaseNoAquarium => 'Füge zuerst ein Aquarium hinzu.';

  @override
  String get aiCaseScheduleControl => 'Kontrolltermin planen';

  @override
  String get aiCaseScheduleControlHint =>
      'Die Erinnerung erscheint auch im Pflegeplan.';

  @override
  String get aiCaseReminderAfter => 'Kontrolldatum';

  @override
  String aiCaseReminderDays(int days) {
    return 'in $days Tagen';
  }

  @override
  String aiCaseReminderTitle(String problem) {
    return 'KI-Kontrolle: $problem';
  }

  @override
  String aiCaseReminderBody(String name) {
    return 'Vergleiche den aktuellen Zustand mit dem früheren Scan von „$name“.';
  }

  @override
  String get aiCaseSaved => 'KI-Fall und Foto wurden gespeichert.';

  @override
  String get aiCaseSavedPhotoPending =>
      'Fall gespeichert. Foto wartet noch auf den Upload.';

  @override
  String get aiCaseSavedReminderPending =>
      'Fall gespeichert, aber Erinnerung konnte nicht erstellt werden.';

  @override
  String aiCaseSaveFailed(String error) {
    return 'Fall konnte nicht gespeichert werden: $error';
  }

  @override
  String get aiCaseHistoryTitle => 'KI-Kontrollverlauf';

  @override
  String get aiCaseHistoryEmpty => 'Noch keine KI-Fälle für dieses Aquarium.';

  @override
  String get aiCaseHistoryLoadError =>
      'KI-Verlauf konnte nicht geladen werden.';

  @override
  String get aiCaseStatusLabel => 'Status';

  @override
  String get aiCaseStatusObserving => 'Unter Beobachtung';

  @override
  String get aiCaseStatusImproving => 'Bessert sich';

  @override
  String get aiCaseStatusResolved => 'Gelöst';

  @override
  String aiCaseNextCheck(String date) {
    return 'Geplante Kontrolle: $date';
  }

  @override
  String get aiCaseAddFollowUp => 'Kontrolle hinzufügen';

  @override
  String get aiCaseFollowUpNote => 'Notiz zur Kontrolle';

  @override
  String get aiCaseFollowUps => 'Kontrolltermine';

  @override
  String get aiCaseFollowUpSaved => 'Kontrolle gespeichert.';

  @override
  String get aiCaseFollowUpPhotoPending =>
      'Notiz gespeichert, Foto-Upload noch ausstehend.';

  @override
  String get aiCaseBefore => 'Erster Scan';

  @override
  String get aiCaseAfter => 'Letzte Kontrolle';

  @override
  String get aiCaseSavedPhoto => 'Gespeichertes Foto';

  @override
  String get purchaseNotConfigured => 'Tarif nicht verfügbar';

  @override
  String get loadingSubscriptionPrices => 'Preise werden geladen…';

  @override
  String get subscriptionStoreUnavailable =>
      'Store nicht verfügbar. Bitte später erneut versuchen.';

  @override
  String get subscriptionPurchasePending => 'Warte auf Kaufbestätigung…';

  @override
  String get subscriptionPurchaseCancelled => 'Kauf abgebrochen.';

  @override
  String get subscriptionPurchaseFailed => 'Kauf fehlgeschlagen.';

  @override
  String get mockAiUnavailable => 'Demo-Ergebnis. KI-Endpunkt nicht verfügbar.';

  @override
  String recognizedSpecies(String name) {
    return 'Erkannt: $name';
  }

  @override
  String get livestockCompatibilityTitle => 'Besatz-Kompatibilität';

  @override
  String get closeAction => 'Schließen';

  @override
  String compatibilityIncompatibleTemperatureRanges(
    String first,
    String second,
  ) {
    return '$first und $second haben keinen gemeinsamen Temperaturbereich.';
  }

  @override
  String get journalSearchHint => 'Einträge, Tags und Beobachtungen suchen';

  @override
  String get newJournalEntry => 'Neuer Tagebucheintrag';

  @override
  String get galleryAction => 'Galerie';

  @override
  String get cameraAction => 'Kamera';

  @override
  String get photoAdded => 'Foto hinzugefügt';

  @override
  String get selectAquariumFirst => 'Wähle zuerst ein Aquarium.';

  @override
  String get healthy => 'Gesund';

  @override
  String get reminderOptionsTooltip => 'Optionen';

  @override
  String get reminderTaskFilter => 'Filter reinigen';

  @override
  String get partnersTitle => 'Partner & Creator';

  @override
  String get partnersDescription =>
      'Empfohlene Aquaristik-Creator, Shops und Tipps.';

  @override
  String get partnersOpen => 'Partner ansehen';

  @override
  String get partnersAll => 'Alle';

  @override
  String get partnersCreators => 'Creator';

  @override
  String get partnersShops => 'Shops';

  @override
  String get partnersEmpty => 'Bald findest du hier unsere ersten Partner.';

  @override
  String get partnersLoadError => 'Partner konnten nicht geladen werden.';

  @override
  String get partnerCreator => 'Creator';

  @override
  String get partnerShop => 'Shop';

  @override
  String get partnerBreeder => 'Züchter';

  @override
  String get partnersPromo => 'Partnerangebot';

  @override
  String get copyPromoCode => 'Code kopieren';

  @override
  String get promoCodeCopied => 'Rabattcode kopiert.';

  @override
  String get partnersTip => 'Partnertipp';

  @override
  String get partnersOpenWebsite => 'Website öffnen';

  @override
  String get partnersInvalidLink => 'Link konnte nicht geöffnet werden.';

  @override
  String get moduleVisibilityTitle => 'Ansicht anpassen';

  @override
  String get moduleVisibilitySubtitle =>
      'Wähle sichtbare Module für Übersicht, Tagebuch und Werkzeuge.';

  @override
  String get moduleVisibilityDescription =>
      'Blende ungenutzte Module aus. Daten bleiben gespeichert.';

  @override
  String get moduleVisibilityShowAll => 'Alle anzeigen';

  @override
  String get fertilizerCatalogTitle => 'Meine Dünger';

  @override
  String get fertilizerCatalogOpen => 'Düngerkatalog öffnen';

  @override
  String get fertilizerCatalogSearch => 'Dünger suchen';

  @override
  String get fertilizerCatalogAll => 'Alle Kategorien';

  @override
  String get fertilizerCatalogEmpty => 'Keine passenden Dünger gefunden.';

  @override
  String get fertilizerCatalogNew => 'Neuer Dünger';

  @override
  String get fertilizerCatalogName => 'Produktname';

  @override
  String get fertilizerCatalogUnit => 'Einheit';

  @override
  String get fertilizerCatalogMode => 'Typ';

  @override
  String get fertilizerCatalogBottle => 'Fertige Flasche';

  @override
  String get fertilizerCatalogSolution => 'Lösung aus Rechner';

  @override
  String get fertilizerCatalogFromCalculator => 'Aus Lösungsrechner erstellen';

  @override
  String get fertilizerCatalogSaveCalculation => 'Lösung speichern';

  @override
  String get fertilizerCatalogUseCalculation => 'Diese Lösung nutzen';

  @override
  String get fertilizerCatalogMacro => 'Makro';

  @override
  String get fertilizerCatalogMicro => 'Mikro';

  @override
  String get fertilizerCatalogCarbon => 'Kohlenstoff (CO2)';

  @override
  String get fertilizerCatalogConditioner => 'Aufbereiter';

  @override
  String get fertilizerCatalogOther => 'Sonstiges';

  @override
  String get fertilizerCatalogArchive => 'Archivieren';

  @override
  String get fertilizerCatalogRestore => 'Wiederherstellen';

  @override
  String get fertilizerCatalogShowArchived => 'Archivierte anzeigen';

  @override
  String get fertilizerCatalogDuplicate => 'Duplizieren';

  @override
  String fertilizerCatalogCopyName(String name) {
    return '$name (Kopie)';
  }

  @override
  String fertilizerCatalogDeletePrompt(String name) {
    return '„$name“ löschen? Tagebucheinträge bleiben erhalten.';
  }

  @override
  String get fertilizerCatalogRequired => 'Pflichtfeld.';

  @override
  String fertilizerCatalogTooLong(int count) {
    return 'Maximal $count Zeichen.';
  }

  @override
  String fertilizerCatalogFreeInfo(int count, int limit) {
    return 'Free: $count/$limit aktive Einträge. PRO: unbegrenzt.';
  }

  @override
  String get fertilizerCatalogLimit =>
      'Limit erreicht. Archiviere einen Eintrag oder wähle PRO.';

  @override
  String get fertilizerCatalogProDetails => 'PRO entdecken';

  @override
  String get fertilizerCatalogLocal => 'Lokaler Katalog auf diesem Gerät.';

  @override
  String get fertilizerCatalogPending => 'Lokal gespeichert. Wartet auf Sync.';

  @override
  String get fertilizerCatalogSynced => 'Kontokatalog – aktuell.';

  @override
  String fertilizerCatalogError(String error) {
    return 'Katalogfehler: $error';
  }

  @override
  String fertilizerCatalogConcentration(String value) {
    return 'Konzentration: $value mg/ml';
  }

  @override
  String fertilizerCatalogNormalized(String value) {
    return '1 ml auf 100 l erhöht um $value mg/l';
  }

  @override
  String get fertilizerCatalogNoSolution => 'Keine verknüpfte Berechnung.';

  @override
  String get fertScheduleTitle => 'Düngeplan';

  @override
  String get fertScheduleOpen => 'Plan öffnen';

  @override
  String get fertScheduleTodayTitle => 'Heute düngen';

  @override
  String get fertScheduleTodayAllDone => 'Alle Dosen für heute erledigt.';

  @override
  String fertScheduleTodayDueCount(int count) {
    return 'Heute fällig: $count';
  }

  @override
  String get fertScheduleSkippedWaterChange =>
      'Übersprungen – Wasserwechseltag';

  @override
  String get fertScheduleRecord => 'Düngung erfassen';

  @override
  String get fertScheduleRecorded => 'Düngung im Tagebuch gespeichert.';

  @override
  String get fertScheduleQueued => 'Offline gespeichert – Sync erfolgt online.';

  @override
  String get fertScheduleJournalTitle => 'Geplante Düngung';

  @override
  String get fertScheduleWeeklyTitle => 'Wochenübersicht';

  @override
  String fertScheduleWeeklyRow(
    int count,
    String dose,
    String unit,
    String total,
  ) {
    return '$count× $dose $unit = $total $unit';
  }

  @override
  String fertScheduleWeeklyTotal(String value) {
    return 'Gesamt: $value';
  }

  @override
  String get fertScheduleWeeklyNote => 'Plan für die nächsten 7 Tage.';

  @override
  String get fertScheduleEntriesTitle => 'Planeinträge';

  @override
  String get fertScheduleEmpty => 'Noch kein Düngeplan für dieses Becken.';

  @override
  String get fertScheduleAdd => 'Eintrag hinzufügen';

  @override
  String get fertScheduleEdit => 'Eintrag bearbeiten';

  @override
  String get fertScheduleCopy => 'Plan von anderem Becken kopieren';

  @override
  String get fertScheduleCopyPick => 'Quellbecken wählen';

  @override
  String get fertScheduleCopyNoTanks => 'Keine anderen Becken vorhanden.';

  @override
  String fertScheduleCopied(int count) {
    return 'Kopierte Einträge: $count';
  }

  @override
  String get fertScheduleCadence => 'Häufigkeit';

  @override
  String get fertScheduleDaily => 'Täglich';

  @override
  String get fertScheduleEveryNDaysOption => 'Alle N Tage';

  @override
  String fertScheduleEveryNDays(int count) {
    return 'Alle $count Tage';
  }

  @override
  String get fertScheduleWeekdays => 'Bestimmte Wochentage';

  @override
  String get fertScheduleInterval => 'Intervall in Tagen';

  @override
  String get fertScheduleDose => 'Dosis';

  @override
  String get fertScheduleFertilizer => 'Dünger aus Katalog';

  @override
  String get fertScheduleFertilizerManual => 'Anderer – Name eingeben';

  @override
  String get fertScheduleSkipOnWaterChange =>
      'An Wasserwechseltagen überspringen';

  @override
  String get fertScheduleInvalidDose =>
      'Gib eine Dosis über 0 ein (max. 10000).';

  @override
  String get fertScheduleInvalidInterval => 'Gib 1 bis 365 Tage ein.';

  @override
  String get fertScheduleWeekdaysRequired => 'Wähle mindestens einen Tag.';

  @override
  String get fertScheduleQuickDose => 'Dosis schnell anpassen';

  @override
  String get fertSchedulePaused => 'Pausiert';

  @override
  String fertScheduleLastApplied(String date) {
    return 'Zuletzt: $date';
  }

  @override
  String fertScheduleDeletePrompt(String name) {
    return '„$name“ aus dem Plan entfernen?';
  }

  @override
  String get fertScheduleAllTanksTitle => 'Düngung heute';

  @override
  String get fertScheduleAllTanksDescription => 'Heutige Dosen aller Becken.';

  @override
  String get fertScheduleNoTanks => 'Füge ein Aquarium hinzu, um zu planen.';

  @override
  String get fertScheduleNothingToday => 'Heute nichts zu düngen.';

  @override
  String get fertScheduleCopyProInfo =>
      'PRO: fertigen Plan mit einem Tipp kopieren.';

  @override
  String get careScheduleTitle => 'Wasserwechsel-Plan';

  @override
  String get careNoSchedule => 'Kein Wasserwechsel-Plan';

  @override
  String get careNoScheduleHint =>
      'Für Becken ohne Wasserwechsel: keine Erinnerungen.';

  @override
  String get careIntervalLabel => 'Alle wie viele Tage (1–30)';

  @override
  String careIntervalDays(int days) {
    return 'Alle $days Tage';
  }

  @override
  String get careIntervalDaily => 'Täglich';

  @override
  String get careIntervalError => 'Gib eine Zahl zwischen 1 und 30 ein';

  @override
  String get careStartDay => 'Wasserwechseltag';

  @override
  String get careReminderTime => 'Erinnerungszeit';

  @override
  String get careFixedCycle => 'Fester Zyklus ab gewähltem Tag';

  @override
  String get careFixedCycleHint =>
      'PRO: Termine verschieben sich nicht bei früherem/späterem Wechsel.';

  @override
  String get careWaterReminders => 'Wasserwechsel-Erinnerung';

  @override
  String get careFertilizerReminders => 'Sammelerinnerung Düngung';

  @override
  String get careFertilizerTime => 'Uhrzeit Dünge-Erinnerung';

  @override
  String get careFreeNote =>
      'Free: Erinnerungen fürs aktive Becken. PRO: alle Becken und fester Zyklus.';

  @override
  String get careSaved => 'Plan gespeichert.';

  @override
  String get careSavedOffline => 'Plan offline gespeichert.';

  @override
  String careNextChange(String date) {
    return 'Nächster Wasserwechsel: $date';
  }

  @override
  String careOverdueSince(String date) {
    return 'Überfällig seit $date';
  }

  @override
  String get careDefaultSchedule => 'Kein Plan – Standard: alle 7 Tage.';

  @override
  String get careEditSchedule => 'Plan bearbeiten';

  @override
  String careAfterSaveNext(String date) {
    return 'Nächster Wasserwechsel: $date';
  }

  @override
  String get careAfterSaveNoSchedule => 'Kein nächster Wasserwechsel geplant.';

  @override
  String careSkippedFertilizers(String names) {
    return 'Heute übersprungen (Wasserwechseltag): $names';
  }

  @override
  String get careFertilizerNotificationTitle => 'Düngung heute';

  @override
  String careWaterNotificationTitle(String tank) {
    return 'Wasserwechsel: $tank';
  }

  @override
  String get careWaterNotificationBody => 'Zeit für einen Wasserwechsel.';

  @override
  String get careRemindersAction => 'Erinnerungen & Wasserwechsel';

  @override
  String get plantScanGoalLabel => 'Scan-Ziel';

  @override
  String get plantScanGoalIdentify => 'Art';

  @override
  String get plantScanGoalDiagnose => 'Diagnose';

  @override
  String get plantScanGoalBoth => 'Beides';

  @override
  String get plantScanGoalIdentifyHint =>
      'KI bestimmt die Fisch-, Wirbellosen- oder Pflanzenart.';

  @override
  String get plantScanGoalDiagnoseHint =>
      'KI prüft Zustand, Krankheiten, Mängel und Algen.';

  @override
  String get plantScanGoalBothHint =>
      'Art und Zustand in getrennten Bereichen.';

  @override
  String get plantScanIntro =>
      'Mache ein scharfes Foto bei gutem Licht und wähle das Ziel.';

  @override
  String get plantScanSpeciesSection => 'Erkannte Art';

  @override
  String get plantScanDiagnosisSection => 'Diagnose & Zustand';

  @override
  String get plantScanQuickActionsSection => 'Schnellaktionen';

  @override
  String get plantScanAlternatives => 'Weitere mögliche Arten';

  @override
  String get plantScanNoSpecies => 'Art konnte nicht sicher erkannt werden.';

  @override
  String get plantScanNoDiagnosis => 'Keine Zustandseinschätzung vorhanden.';

  @override
  String get plantScanConditionHealthy => 'Sieht gesund aus';

  @override
  String get plantScanConditionMinor => 'Leichte Auffälligkeiten';

  @override
  String get plantScanConditionAttention => 'Handlungsbedarf';

  @override
  String get plantScanConditionUnknown => 'Zustand unklar';

  @override
  String get plantScanIssueDeficiency => 'Mängel';

  @override
  String get plantScanIssueAlgae => 'Algen';

  @override
  String get plantScanIssueLeafLoss => 'Blattverlust';

  @override
  String get plantScanIssuePest => 'Schädlinge / Parasiten';

  @override
  String get plantScanIssueOther => 'Sonstige Beobachtungen';

  @override
  String get plantScanNoIssues => 'Keine klaren Probleme erkannt.';

  @override
  String get plantScanRecommendedActions => 'Empfohlene Schritte';

  @override
  String get plantScanPinToTank => 'An Becken anheften';

  @override
  String get plantScanOpenCalculator => 'Düngerechner';

  @override
  String get plantScanOpenSchedule => 'Düngeplan';

  @override
  String get plantScanOpenWaterParameters => 'Wasserwerte';

  @override
  String get plantScanOpenStocking => 'Besatz';

  @override
  String plantScanPinned(String tank) {
    return 'Scan an „$tank“ angeheftet.';
  }

  @override
  String get plantScanPinMonitor => 'Problem verfolgen (KI-Fall & Erinnerung)';

  @override
  String get plantScanNote => 'Notiz';

  @override
  String get plantScanDemoBadge => 'Demo-Ergebnis';

  @override
  String plantScanQuotaFree(int remaining, int limit) {
    return 'Free: noch $remaining von $limit Scans diese Woche';
  }

  @override
  String plantScanQuotaRenews(String date) {
    return 'Nächster Gratis-Scan: $date';
  }

  @override
  String get plantScanQuotaPro => 'PRO: unbegrenzte Scans';

  @override
  String get plantScanQuotaExhaustedTitle =>
      'Gratis-Scan dieser Woche verbraucht';

  @override
  String get plantScanProBenefits =>
      'PRO: unbegrenzte Scans, voller Verlauf und Vergleich.';

  @override
  String get plantScanSeePro => 'PRO-Vorteile ansehen';

  @override
  String plantScanFreeLimitReached(String date) {
    return 'Wöchentlicher Gratis-Scan verbraucht. Nächster: $date.';
  }

  @override
  String get plantScanFreeLimitReachedNoDate =>
      'Wöchentlicher Gratis-Scan verbraucht.';

  @override
  String get plantScanHistoryTitle => 'Scan-Verlauf';

  @override
  String get plantScanHistoryEmpty => 'Noch keine gespeicherten Scans.';

  @override
  String get plantScanHistoryLoadError =>
      'Verlauf konnte nicht geladen werden.';

  @override
  String plantScanHistoryOlder(int count) {
    return 'Ältere Scans ($count)';
  }

  @override
  String get plantScanHistoryAllTanks => 'Alle Becken';

  @override
  String get plantScanNoTank => 'Kein Becken';

  @override
  String get plantScanCompare => 'Zeitvergleich';

  @override
  String get plantScanCompareTitle => 'Scan-Vergleich';

  @override
  String get plantScanCompareNeedsTwo => 'Mindestens zwei Scans nötig.';

  @override
  String get plantScanEarlier => 'Früher';

  @override
  String get plantScanLater => 'Später';

  @override
  String get plantScanEditNote => 'Notiz bearbeiten';

  @override
  String get plantScanNoteSaved => 'Notiz gespeichert.';

  @override
  String get plantScanResultUnavailable => 'Ergebnis nicht verfügbar.';

  @override
  String get plantScanSaveFailed => 'Speichern fehlgeschlagen.';

  @override
  String get plantScanLoginForHistory => 'Melde dich an für den Scan-Verlauf.';

  @override
  String get plantScanClose => 'Schließen';

  @override
  String fertilizerCatalogDescription(int limit) {
    return 'Deine Produkte und Rezepte. Bis zu $limit aktive Einträge kostenlos.';
  }

  @override
  String fertilizerCatalogOverLimit(int count, int limit) {
    return 'Du hast $count aktive Einträge. Alle bleiben einsehbar und bearbeitbar.';
  }

  @override
  String get fertilizerCatalogErrorGeneric => 'Katalogaktion fehlgeschlagen.';

  @override
  String plantScanHistoryFreeHint(int count) {
    return 'Free zeigt die $count neuesten Scans als volle Karten.';
  }

  @override
  String get proActivationFailedGeneric =>
      'Kauf konnte nicht bestätigt werden. Nutze ggf. „Käufe wiederherstellen“.';

  @override
  String get proRestorePurchases => 'Käufe wiederherstellen';

  @override
  String get proRestoreInProgress => 'Käufe werden geprüft…';

  @override
  String get proRestoreNothingFound => 'Keine aktiven PRO-Käufe gefunden.';

  @override
  String get proRestoreFailed => 'Wiederherstellung fehlgeschlagen.';

  @override
  String get proActiveTitle => 'Aquarist PRO ist aktiv';

  @override
  String get proActiveDescription =>
      'Du hast Zugriff auf alle PRO-Funktionen. Danke für deine Unterstützung!';

  @override
  String get proFreeStatusTitle => 'Du nutzt den Free-Tarif';

  @override
  String get proFreeStatusDescription =>
      'Die Basisfunktionen sind dauerhaft kostenlos.';

  @override
  String get proDataNeverBlocked => 'Deine Daten bleiben immer zugänglich.';

  @override
  String get proNoAdsNote => 'Keine Werbung – weder in Free noch in PRO.';

  @override
  String get proBenefitsTitle => 'PRO-Vorteile';

  @override
  String get proBenefitsSubtitle =>
      'Tarifvergleich, Kauf und Wiederherstellung';

  @override
  String get proChoosePlan => 'PRO-Tarif wählen';

  @override
  String get planCompareTitle => 'Tarifvergleich';

  @override
  String get planCompareFeature => 'Funktion';

  @override
  String get planUnlimited => 'Unbegrenzt';

  @override
  String get planIncluded => 'Enthalten';

  @override
  String get planNotIncluded => 'Nicht enthalten';

  @override
  String get planRowAquariums => 'Aquarien';

  @override
  String planRowAquariumsFree(int limit) {
    return 'Bis zu $limit';
  }

  @override
  String get planRowCatalog => 'Düngerkatalog';

  @override
  String planRowCatalogFree(int limit) {
    return 'Bis zu $limit aktiv';
  }

  @override
  String get planRowCatalogPro => 'Unbegrenzt + Rechner-Import';

  @override
  String get planRowSolutionCalculator => 'Dünger- & Lösungsrechner';

  @override
  String get planRowSchedules => 'Düngepläne';

  @override
  String get planRowSchedulesFree => 'Für jedes Becken';

  @override
  String get planRowSchedulesPro => '+ zwischen Becken kopieren';

  @override
  String get planRowReminders => 'Erinnerungen';

  @override
  String planRowRemindersFree(int limit) {
    return 'Aktives Becken, bis zu $limit';
  }

  @override
  String get planRowRemindersPro =>
      'Alle Becken\nSerientermine\nWasserwechsel-Zyklen';

  @override
  String get planRowScanner => 'KI-Scanner';

  @override
  String planRowScannerFree(int scans, int days, int entries) {
    return '$scans Scan / $days Tage\n$entries Verlaufskarten';
  }

  @override
  String get planRowScannerPro =>
      'Unbegrenzte Scans\nVoller Verlauf\nZeitvergleich';

  @override
  String get planRowPhotos => 'Fototagebuch';

  @override
  String planRowPhotosFree(int limit) {
    return 'Bis zu $limit Fotos / Becken';
  }

  @override
  String get planRowAtlas => 'Artenatlas & Beckendiagnose';

  @override
  String get planRowReports => 'PDF-Berichte';

  @override
  String get planRowSharing => 'Ergebniskarten teilen';

  @override
  String get shareSummaryAction => 'Ergebnis teilen';

  @override
  String get shareSummaryPreviewTitle => 'Kartenvorschau';

  @override
  String get shareSummaryFailed => 'Karte konnte nicht geteilt werden.';

  @override
  String get shareSummaryTextOnly =>
      'Bild konnte nicht erstellt werden – als Text geteilt.';

  @override
  String get plantScanShareTitle => 'KI-Scan-Ergebnis';

  @override
  String calculatorShareConcentrationPerMl(String element) {
    return '$element pro 1 ml';
  }

  @override
  String get adminTicketStatusField => 'Ticket-Status';

  @override
  String get adminReplyNotSent => 'Nicht gesendet';

  @override
  String get adminReplyNotSentHint => 'Noch keine Antwort gesendet.';

  @override
  String get adminReplyUnsaved => 'Ungespeicherte Änderungen';

  @override
  String get adminReplyUnsavedHint =>
      'Ticket speichern, um Änderungen anzuzeigen.';

  @override
  String adminReplySentAt(String date) {
    return 'Gesendet: $date';
  }

  @override
  String adminReplySentApprox(String date) {
    return 'Gesendet (ca.): $date';
  }

  @override
  String adminReplyRead(String date) {
    return 'Gelesen: $date';
  }

  @override
  String get adminReplyUnread => 'Noch ungelesen';

  @override
  String get adminTicketSavedState => 'Gespeichert';

  @override
  String get adminTicketDevice => 'Gerät & App';

  @override
  String get adminAppVersion => 'App-Version';

  @override
  String get adminPlatform => 'Plattform';

  @override
  String get adminDeviceModel => 'Gerät';

  @override
  String get adminUsageSummary => 'Nutzung';

  @override
  String adminTanksCount(int count) {
    return 'Becken: $count';
  }

  @override
  String get adminTicketUserUnavailable => 'Nutzerdaten nicht verfügbar.';

  @override
  String get adminActivitySegment => 'Aktivität';

  @override
  String get adminSegmentRegular => 'Regelmäßig';

  @override
  String get adminSegmentOccasional => 'Gelegentlich';

  @override
  String get adminSegmentOneTime => 'Einmalig';

  @override
  String get adminSegmentNew => 'Neu';

  @override
  String get adminSegmentUnknown => 'Keine Daten';

  @override
  String get adminSummaryAll => 'Alle';

  @override
  String get adminSummaryRegular => 'Regelmäßig';

  @override
  String get adminSummaryOccasional => 'Gelegentlich';

  @override
  String get adminSummaryOneTime => 'Einmalig';

  @override
  String get adminSummaryNew => 'Neu';

  @override
  String adminActiveDays(int count) {
    return 'Aktive Tage: $count';
  }

  @override
  String adminActiveDaysEstimated(int count) {
    return 'Aktive Tage: ~$count';
  }

  @override
  String get adminSortActivity => 'Aktivität';

  @override
  String get adminNoUsersInSegment => 'Keine Nutzer in diesem Segment.';

  @override
  String adminSegmentLegend(int newDays, int regularDays, int recentDays) {
    return 'Neu: < $newDays Tage. Regelmäßig: ≥ $regularDays aktive Tage in letzten $recentDays Tagen.';
  }

  @override
  String get adminPaywallStatsTitle => 'PRO-Paywall: Aufrufe & Klicks';

  @override
  String adminPaywallRangeDays(int days) {
    return '$days Tage';
  }

  @override
  String get adminPaywallLoadError =>
      'Paywall-Statistiken konnten nicht geladen werden.';

  @override
  String get adminPaywallEmpty => 'Keine Aufrufe im gewählten Zeitraum.';

  @override
  String get adminPaywallFootnote => 'Tage in UTC. CTR = Klicks / Aufrufe.';

  @override
  String get adminPaywallSource => 'Quelle';

  @override
  String get adminPaywallViews => 'Aufrufe';

  @override
  String get adminPaywallClicks => 'Klicks';

  @override
  String get adminPaywallCtr => 'CTR';

  @override
  String get adminPaywallTotal => 'Gesamt';

  @override
  String get adminPaywallSourceAiScanner => 'KI-Scanner';

  @override
  String get adminPaywallSourceFertilizerCatalog => 'Düngerkatalog';

  @override
  String get adminPaywallSourceFertilizerSchedule => 'Düngeplan';

  @override
  String get adminPaywallSourceWaterChangeSchedule => 'Wasserwechsel-Plan';

  @override
  String get adminPaywallSourceProfileBanner => 'Profil / PRO-Banner';

  @override
  String get adminPaywallSourceOther => 'Sonstiges';

  @override
  String get reviewRateAppTitle => 'App bewerten';

  @override
  String get reviewRateAppSubtitle => 'Teile dein ehrliches Feedback im Store';

  @override
  String get reviewPromptsToggleTitle => 'Bewertungsanfragen';

  @override
  String get reviewPromptsToggleSubtitle =>
      'Selten nach erfolgreicher Aktion (max. alle 90 Tage).';

  @override
  String get reviewStoreOpenFailed => 'Store konnte nicht geöffnet werden.';

  @override
  String get reactivationReminderToggleTitle =>
      'Erinnerung nach längerer Pause';

  @override
  String get reactivationReminderToggleSubtitle =>
      'Eine kurze Pflege-Erinnerung nach ca. 18 Tagen Inaktivität.';

  @override
  String reactivationNotificationTitle(String tank) {
    return '$tank: Zeit für einen Kurzcheck';
  }

  @override
  String reactivationNotificationBodyWaterChange(int days) {
    return 'Der letzte Wasserwechsel ist $days Tage her.';
  }

  @override
  String get reactivationNotificationBodyGeneric =>
      'Schau kurz nach Wasserwerten, Pflanzen und Wasserwechsel.';

  @override
  String get quickSlotFertilizingToday => 'Düngung heute';

  @override
  String get quickSlotCalculators => 'Rechner';

  @override
  String get quickSlotFertilizerCatalog => 'Meine Dünger';

  @override
  String get quickSlotPhotoJournal => 'Fototagebuch';

  @override
  String get quickSlotReminders => 'Erinnerungen';

  @override
  String get quickSlotVacationMode => 'Urlaubsmodus';

  @override
  String get quickSlotAquarium => 'Mein Becken';

  @override
  String get quickSlotCustomize => '6. Kachel anpassen';

  @override
  String get quickSlotSheetTitle => '6. Schnellaktions-Kachel';

  @override
  String get quickSlotSheetSubtitle =>
      'Wähle den Zielbildschirm der letzten Kachel.';

  @override
  String get quickSlotFreeHint =>
      'Mit PRO kannst du die letzte Kachel frei belegen.';

  @override
  String get quickSlotDefaultBadge => 'Standard';

  @override
  String get quickSlotProHeadline => 'Schnellaktionen mit PRO anpassen';

  @override
  String quickSlotSaved(String label) {
    return 'Verknüpfung gespeichert: $label';
  }

  @override
  String get faqFertilizerCatalogTitle =>
      'Wie viele Dünger kann ich speichern?';

  @override
  String faqFertilizerCatalogAnswer(int limit) {
    return 'Free: $limit aktive Einträge. PRO: unbegrenzt.';
  }

  @override
  String get proRestoreUnavailableHint =>
      'Die Wiederherstellung funktioniert in der Store-Version.';

  @override
  String get appVersionDetailsTitle => 'Technische Details';

  @override
  String get appVersionDetailsHint => 'Versionsdetails anzeigen';

  @override
  String get appVersionLabel => 'Version';

  @override
  String get appBuildNumberLabel => 'Build-Nummer';

  @override
  String get appPackageNameLabel => 'Paket-ID';

  @override
  String get adminReplyReadUnknown => 'Keine Lesebestätigung';

  @override
  String get communityOpenImage => 'Foto im Vollbild öffnen';

  @override
  String get adminPromoTitle => 'Globale PRO-Aktion';

  @override
  String get adminPromoDescription =>
      'Schaltet PRO im gewählten Zeitraum für alle Nutzer frei.';

  @override
  String get adminPromoEnabled => 'Aktion aktivieren';

  @override
  String get adminPromoStart => 'Von';

  @override
  String get adminPromoEnd => 'Bis';

  @override
  String get adminPromoBannerLabel => 'Bannertext (optional)';

  @override
  String get adminPromoBannerHint => 'z. B. Weihnachtsgeschenk: PRO gratis!';

  @override
  String get adminPromoSaved => 'Aktionseinstellungen gespeichert';

  @override
  String adminPromoSaveError(String error) {
    return 'Fehler beim Speichern: $error';
  }

  @override
  String get adminPromoInvalidRange => '„Bis“ muss nach „Von“ liegen.';

  @override
  String get adminPromoStatusActive => 'Aktiv';

  @override
  String get adminPromoStatusScheduled => 'Geplant';

  @override
  String get adminPromoStatusEnded => 'Beendet';

  @override
  String get adminPromoStatusOff => 'Aus';

  @override
  String promoBannerDefault(String date) {
    return 'Aktion: alle PRO-Funktionen gratis bis $date';
  }

  @override
  String get promoActiveTitle => 'PRO-Aktion aktiv';

  @override
  String promoActiveDescription(String date) {
    return 'PRO ist bis $date freigeschaltet.';
  }

  @override
  String get fertScheduleStartDate => 'Startdatum';

  @override
  String fertScheduleStartsOn(String date) {
    return 'Startet am $date';
  }

  @override
  String fertCalendarPlannedDose(String dose) {
    return 'Geplante Dosis: $dose';
  }

  @override
  String get partnerTagRootTabs => 'Düngekugeln / Kapseln';

  @override
  String get partnerTagMicroFertilizer => 'Mikrodünger';

  @override
  String get partnerTagMacroFertilizer => 'Makrodünger';

  @override
  String get partnerTagWaterTests => 'Wassertests';

  @override
  String get partnerTagAlgaeControl => 'Algenmittel';

  @override
  String get partnerTagCo2Accessories => 'CO₂-Zubehör';

  @override
  String get partnerTagBacteriaStarter => 'Starterbakterien';

  @override
  String get partnerTagWaterConditioner => 'Wasseraufbereiter';

  @override
  String get partnerOffersSectionTitle => 'Empfohlene Produkte';

  @override
  String get partnerOffersDisclosure =>
      'Partnerlinks – Käufe unterstützen die App ohne Mehrkosten.';

  @override
  String partnerOfferCodeCopied(String code) {
    return 'Code $code kopiert. Shop wird geöffnet…';
  }

  @override
  String get partnerOfferLinkFailed =>
      'Partnerlink konnte nicht geöffnet werden.';

  @override
  String get partnerOfferOpenShop => 'Im Shop ansehen';

  @override
  String get partnerOfferProDiscountDefault => 'PRO-Rabatt';

  @override
  String partnerOfferCodeLabel(String code) {
    return 'PRO-Code: $code';
  }

  @override
  String get partnerOfferCopyAndOpen => 'Code kopieren & Shop öffnen';

  @override
  String get partnerOfferProHook =>
      'Mit Aquarist PRO erhältst du zusätzlich einen Rabattcode';

  @override
  String get partnerCouponsTitle => 'Partner-Rabattcodes';

  @override
  String get partnerCouponsDescriptionPro =>
      'Deine Rabattcodes werden vor dem Öffnen automatisch kopiert.';

  @override
  String get partnerCouponsDescriptionFree =>
      'PRO schaltet Rabattcodes bei Partner-Shops frei.';

  @override
  String get partnerCouponsUnlock => 'Codes mit PRO freischalten';

  @override
  String get waterAdvisorTitle => 'KI-Wasserberater';

  @override
  String get waterAdvisorEntryTitle => 'Wasserwerte mit KI analysieren';

  @override
  String get waterAdvisorEntrySubtitle =>
      'Auswertung deiner letzten Messungen mit konkreten Schritten.';

  @override
  String get waterAdvisorEntryNoData =>
      'Füge eine Messung hinzu, um die KI-Analyse zu nutzen.';

  @override
  String waterAdvisorIntro(int count) {
    return 'Die Analyse nutzt die letzten Messungen: $count (max. 6).';
  }

  @override
  String get waterAdvisorQuotaFree =>
      'Free: 1 Analyse / Woche · PRO: unbegrenzt';

  @override
  String waterAdvisorQuotaNext(String date) {
    return 'Nächste Gratis-Analyse: $date. Unbegrenzt mit PRO.';
  }

  @override
  String get waterAdvisorQuotaPro => 'PRO: unbegrenzte Analysen';

  @override
  String get waterAdvisorAnalyze => 'Werte analysieren';

  @override
  String get waterAdvisorAnalyzeAgain => 'Erneut analysieren';

  @override
  String get waterAdvisorLoading => 'Messungen werden analysiert…';

  @override
  String get waterAdvisorNoData => 'Keine Messungen zum Analysieren vorhanden.';

  @override
  String get waterAdvisorFairUse =>
      'Tageslimit erreicht. Bitte morgen erneut versuchen.';

  @override
  String get waterAdvisorFreeLimit =>
      'Wöchentliche Gratis-Analyse verbraucht. Mit PRO unbegrenzt.';

  @override
  String waterAdvisorFreeLimitUntil(String date) {
    return 'Gratis-Analyse verbraucht. Nächste ab $date.';
  }

  @override
  String get waterAdvisorUnlockPro => 'Mit PRO unbegrenzt nutzen';

  @override
  String get waterAdvisorStatusOptimal => 'Optimal';

  @override
  String get waterAdvisorStatusAttention => 'Achtung';

  @override
  String get waterAdvisorStatusCritical => 'Kritisch';

  @override
  String get waterAdvisorFindingsTitle => 'Wichtige Erkenntnisse';

  @override
  String get waterAdvisorActionsTitle => 'Empfohlene Schritte';

  @override
  String get waterAdvisorDisclaimer =>
      'Die KI-Analyse dient nur als Orientierung. Bei akuten Notfällen (NO₂/NH₃) sofort Wasser wechseln.';

  @override
  String get adminPartnerOffersTab => 'Angebote & Codes';

  @override
  String adminPartnerOffersSummary(int total, int active) {
    return 'Angebote: $total · aktiv: $active';
  }

  @override
  String get adminPartnerOffersAdd => 'Angebot hinzufügen';

  @override
  String get adminPartnerOffersAllLocales => 'Alle Sprachen';

  @override
  String get adminPartnerOffersEmpty => 'Keine Angebote für diesen Filter.';

  @override
  String adminPartnerOfferPriorityShort(int priority) {
    return 'Priorität $priority';
  }

  @override
  String get adminPartnerOfferEdit => 'Bearbeiten';

  @override
  String get adminPartnerOfferDelete => 'Löschen';

  @override
  String get adminPartnerOfferDeleteTitle => 'Angebot löschen?';

  @override
  String adminPartnerOfferDeleteMessage(String title) {
    return 'Das Angebot „$title“ wird entfernt.';
  }

  @override
  String get adminPartnerOfferDeleted => 'Angebot gelöscht.';

  @override
  String get adminPartnerOfferSaved => 'Angebot gespeichert.';

  @override
  String adminPartnerOfferSaveError(String error) {
    return 'Fehler beim Speichern: $error';
  }

  @override
  String get adminPartnerOfferNewTitle => 'Neues Partnerangebot';

  @override
  String get adminPartnerOfferEditTitle => 'Partnerangebot bearbeiten';

  @override
  String get adminPartnerOfferFieldTitle => 'Titel';

  @override
  String get adminPartnerOfferFieldSubtitle => 'Untertitel (optional)';

  @override
  String get adminPartnerOfferFieldPartner => 'Partnername';

  @override
  String get adminPartnerOfferFieldUrl => 'Link (https://)';

  @override
  String get adminPartnerOfferFieldCta => 'Button-Text (optional)';

  @override
  String get adminPartnerOfferFieldLocale => 'Sprache';

  @override
  String get adminPartnerOfferFieldTags => 'Tags';

  @override
  String get adminPartnerOfferFieldCoupon => 'PRO-Rabattcode (optional)';

  @override
  String get adminPartnerOfferCouponHint =>
      'Wird in Großbuchstaben gespeichert.';

  @override
  String get adminPartnerOfferFieldDiscount => 'Rabatttext (z. B. -10%)';

  @override
  String get adminPartnerOfferFieldPriority => 'Priorität';

  @override
  String get adminPartnerOfferPriorityHint =>
      'Höher = weiter oben (Standard: 10).';

  @override
  String get adminPartnerOfferPriorityInvalid => 'Gib eine ganze Zahl ein.';

  @override
  String get adminPartnerOfferFieldActive => 'Aktiv';

  @override
  String get adminPartnerOfferRequired => 'Pflichtfeld.';

  @override
  String get adminPartnerOfferUrlInvalid => 'Muss mit https:// beginnen.';

  @override
  String get adminPartnerOfferTagsRequired => 'Mindestens ein Tag wählen.';

  @override
  String get adminPartnerOfferPreviewPro => 'Vorschau: PRO-Nutzer';

  @override
  String get adminPartnerOfferPreviewFree => 'Vorschau: Free-Nutzer';

  @override
  String get signInWithApple => 'Mit Apple anmelden';

  @override
  String get appleSignInFailed => 'Apple-Anmeldung fehlgeschlagen.';

  @override
  String get proAutoRenewDisclosureAppStore =>
      'Monats- und Jahresabos verlängern sich automatisch zum angegebenen Preis, sofern sie nicht mindestens 24 Stunden vor Ablauf gekündigt werden. Verwaltung in den App-Store-Einstellungen. Lifetime ist eine Einmalzahlung.';

  @override
  String get proAutoRenewDisclosureGooglePlay =>
      'Monats- und Jahresabos verlängern sich automatisch zum angegebenen Preis bis zur Kündigung in Google Play (Zahlungen & Abos → Abos). Lifetime ist eine Einmalzahlung.';

  @override
  String get legalPrivacyPolicy => 'Datenschutz';

  @override
  String get legalTermsOfUse => 'Nutzungsbedingungen (EULA)';

  @override
  String get legalPrivacyPolicySubtitle =>
      'Wie wir deine Daten verarbeiten und schützen';

  @override
  String get legalTermsOfUseSubtitle => 'Bedingungen für App und Abonnements';

  @override
  String get legalLinkOpenFailed => 'Link konnte nicht geöffnet werden.';

  @override
  String get deleteAccountTitle => 'Konto löschen';

  @override
  String get deleteAccountSubtitle =>
      'Konto und alle gespeicherten Daten dauerhaft löschen';

  @override
  String get deleteAccountConfirmTitle => 'Konto wirklich löschen?';

  @override
  String get deleteAccountConfirmBody =>
      'Dein Konto und alle Daten (Becken, Tagebuch, Dünger, Pläne, Scans, Fotos und Tickets) werden unwiderruflich gelöscht.';

  @override
  String get deleteAccountSubscriptionNote =>
      'Das Löschen des Kontos kündigt kein aktives Store-Abo. Bitte kündige es separat im App Store oder in Google Play.';

  @override
  String get deleteAccountConfirmAction => 'Dauerhaft löschen';

  @override
  String get deleteAccountInProgress => 'Konto wird gelöscht…';

  @override
  String get deleteAccountSuccess => 'Dein Konto wurde gelöscht.';

  @override
  String get deleteAccountFailed => 'Konto konnte nicht gelöscht werden.';

  @override
  String get faqSubscriptionAnswerAppStore =>
      'Kündige oder ändere dein PRO-Abo in den iPhone-Einstellungen (dein Name → Abonnements) oder im App Store.';

  @override
  String get journalTypeAi => 'KI';

  @override
  String aiJournalAdvisorTitle(String headline) {
    return 'KI-Berater: $headline';
  }

  @override
  String aiJournalScanTitle(String headline) {
    return 'KI-Scanner: $headline';
  }

  @override
  String aiJournalSaved(String tank) {
    return 'Analyse im Tagebuch gespeichert: $tank.';
  }

  @override
  String get aiJournalSaveFailed => 'Analyse konnte nicht gespeichert werden.';

  @override
  String get plantScanAutoJournal => 'Analyse im Tagebuch speichern';

  @override
  String plantScanAutoJournalTank(String tank) {
    return 'Becken: $tank';
  }

  @override
  String get plantScanSaveToJournal => 'Im Tagebuch speichern';

  @override
  String get plantScanPickTank => 'Becken wählen';

  @override
  String get widgetFertTitle => 'Düngung';

  @override
  String get widgetFertDone => 'Alle Dosen erledigt';

  @override
  String get widgetFertNone => 'Heute keine Dosen';

  @override
  String get widgetFertSkipped => 'Heute übersprungen – Wasserwechsel';

  @override
  String get widgetFertNoSchedule => 'Noch kein Düngeplan';

  @override
  String get widgetFertNoTank => 'Aquarium in der App hinzufügen';

  @override
  String widgetFertNext(String date) {
    return 'Nächste: $date';
  }

  @override
  String get widgetFertTomorrow => 'morgen';

  @override
  String widgetFertMore(int count) {
    return '+$count weitere';
  }

  @override
  String get widgetFertConfirm => 'Bestätigen';

  @override
  String get widgetFertOpen => 'Öffnen';

  @override
  String get widgetFertStale => 'App zum Aktualisieren öffnen';

  @override
  String get shareAsImageAction => 'Als Bild teilen';

  @override
  String get shareCardTankKicker => 'Mein Aquarium';

  @override
  String get shareCardDiagnosisKicker => 'KI-Diagnose';

  @override
  String get shareCardParametersTitle => 'Letzte Wasserwerte';

  @override
  String shareCardMeasuredAt(String date) {
    return 'Gemessen: $date';
  }

  @override
  String get shareCardNoParameters => 'Noch keine Wassermessungen';

  @override
  String get shareCardStatusLabel => 'Status';

  @override
  String get shareCardStatusOk => 'OK';

  @override
  String get shareCardStatusAttention => 'Achtung';

  @override
  String get shareCardRecommendationsTitle => 'Wichtige Empfehlungen';

  @override
  String get shareCardAiDisclaimer => 'KI-Analyse dient nur als Orientierung';
}
