// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Akwarysta PRO';

  @override
  String get loginWelcome => 'Witaj ponownie';

  @override
  String get createAccount => 'Utwórz konto';

  @override
  String get loginSubtitle => 'Zaloguj się, aby wrócić do swojego akwarium.';

  @override
  String get registerSubtitle => 'Zacznij spokojnie dbać o swoje akwarium.';

  @override
  String get email => 'Adres e-mail';

  @override
  String get emailRequired => 'Wpisz adres e-mail.';

  @override
  String get password => 'Hasło';

  @override
  String get confirmPassword => 'Powtórz hasło';

  @override
  String get login => 'Zaloguj się';

  @override
  String get signInWithGoogle => 'Zaloguj się przez Google';

  @override
  String get orContinueWith => 'lub kontynuuj przez';

  @override
  String get signedInAccount => 'Zalogowane konto';

  @override
  String get googleSignInConfigurationError =>
      'Logowanie Google nie jest skonfigurowane. Skonfiguruj klientów OAuth w Firebase i podaj identyfikator klienta web podczas budowania aplikacji.';

  @override
  String get googleSignInUnsupported =>
      'Logowanie Google nie jest dostępne na tej platformie.';

  @override
  String get googleSignInFailed =>
      'Logowanie przez Google nie powiodło się. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get googleConfigurationHint =>
      'Logowanie Google wymaga włączenia dostawcy Google w Firebase Authentication, odcisków SHA podpisu Androida i identyfikatora klienta OAuth web. Dla iOS skonfiguruj klienta OAuth i schemat URL.';

  @override
  String get googleDiagnosticTitle => 'Diagnostyka logowania Google';

  @override
  String get googleDiagnosticCopy => 'Kopiuj diagnostykę';

  @override
  String get googleDiagnosticCopied => 'Diagnostyka została skopiowana.';

  @override
  String get forgotPassword => 'Zapomniałeś hasła?';

  @override
  String get alreadyHaveAccount => 'Mam już konto';

  @override
  String get createNewAccount => 'Utwórz nowe konto';

  @override
  String get dashboard => 'Pulpit';

  @override
  String get journal => 'Dziennik';

  @override
  String get tools => 'Narzędzia';

  @override
  String get profile => 'Profil';

  @override
  String get notifications => 'Powiadomienia';

  @override
  String get settings => 'Ustawienia';

  @override
  String get theme => 'Motyw aplikacji';

  @override
  String get language => 'Język aplikacji';

  @override
  String get system => 'Systemowy';

  @override
  String get light => 'Jasny';

  @override
  String get dark => 'Ciemny';

  @override
  String get polish => 'Polski (PL)';

  @override
  String get english => 'English (EN)';

  @override
  String get german => 'Deutsch (DE)';

  @override
  String get activeAquarium => 'Aktywne akwarium';

  @override
  String get addNewAquarium => 'Dodaj nowe akwarium';

  @override
  String get freePlan => 'Plan Free: 1 akwarium';

  @override
  String get proPlan => 'Plan PRO: nielimitowana liczba akwariów';

  @override
  String get aquariumManagement => 'Akwaria i obsada';

  @override
  String get fauna => 'Fauna';

  @override
  String get flora => 'Flora';

  @override
  String get searchSpecies => 'Szukaj gatunku lub odmiany';

  @override
  String get invalidEmail => 'Podany adres e-mail jest nieprawidłowy.';

  @override
  String get invalidCredentials => 'Nieprawidłowy e-mail lub hasło.';

  @override
  String get userDisabled => 'To konto zostało wyłączone.';

  @override
  String get emailAlreadyInUse => 'Konto z tym adresem e-mail już istnieje.';

  @override
  String get networkError =>
      'Brak połączenia z internetem. Sprawdź sieć i spróbuj ponownie.';

  @override
  String get authError => 'Wystąpił problem z autoryzacją. Spróbuj ponownie.';

  @override
  String get passwordTooShort => 'Hasło musi mieć co najmniej 6 znaków.';

  @override
  String get passwordsMustMatch => 'Hasła muszą być identyczne.';

  @override
  String get yourDashboard => 'Twój pulpit';

  @override
  String get dashboardSubtitle => 'Wszystko, co ważne dla Twojego akwarium.';

  @override
  String get appUpdateTitle => 'Dostępna nowa wersja';

  @override
  String get appUpdateDescription =>
      'Zaktualizuj Akwarysta PRO, aby korzystać z najnowszych poprawek i usprawnień.';

  @override
  String get appUpdateRequiredTitle => 'Wymagana aktualizacja';

  @override
  String get appUpdateRequiredDescription =>
      'Ta wersja aplikacji wymaga aktualizacji, aby kontynuować bezpieczne korzystanie.';

  @override
  String appUpdateVersion(String version) {
    return 'Wersja $version';
  }

  @override
  String appUpdateBuild(int build) {
    return 'build $build';
  }

  @override
  String get laterAction => 'Później';

  @override
  String get updateNowAction => 'Aktualizuj';

  @override
  String get appUpdateDownloading =>
      'Aktualizacja jest pobierana. Możesz dalej korzystać z aplikacji.';

  @override
  String get appUpdateStoreOpened =>
      'Otwarto Google Play. Kontynuuj aktualizację w sklepie.';

  @override
  String get appUpdateStoreOpenedAppStore =>
      'Otwarto App Store. Kontynuuj aktualizację w sklepie.';

  @override
  String get appUpdateStartFailed =>
      'Nie udało się uruchomić aktualizacji. Sprawdź Google Play i spróbuj ponownie.';

  @override
  String get appUpdateStartFailedAppStore =>
      'Nie udało się uruchomić aktualizacji. Sprawdź App Store i spróbuj ponownie.';

  @override
  String get appUpdateCheckAction => 'Sprawdź aktualizacje';

  @override
  String get appUpdateCheckSubtitle => 'Weryfikuj dostępność najnowszej wersji';

  @override
  String get appUpdateLatest => 'Masz najnowszą wersję aplikacji';

  @override
  String get appUpdateCheckFailed =>
      'Nie udało się sprawdzić aktualizacji. Spróbuj ponownie.';

  @override
  String get appUpdateUnsupported =>
      'Sprawdzanie aktualizacji jest dostępne na Androidzie i iOS.';

  @override
  String get appUpdateCheckInProgress =>
      'Sprawdzanie aktualizacji jest już w toku.';

  @override
  String get helloUser => 'Cześć, Sławek! 👋';

  @override
  String get noNewNotifications => 'Brak nowych powiadomień';

  @override
  String get aquariumStatus => 'Status akwarium';

  @override
  String get lastTest => 'Ostatni test';

  @override
  String get noData => 'Brak danych';

  @override
  String get addFirstTest => 'Dodaj pierwszy test';

  @override
  String parametersCount(int count) {
    return 'Liczba zmierzonych parametrów: $count';
  }

  @override
  String get waterChange => 'Podmiana';

  @override
  String get waterChangeLiters => 'Litry';

  @override
  String get waterChangePercent => 'Procentowo';

  @override
  String waterChangeEquivalent(String liters) {
    return '≈ $liters l';
  }

  @override
  String get waterChangeSimulatorTitle => 'Symulator podmiany wody';

  @override
  String get waterChangeSimulatorDescription =>
      'Sprawdź objętość wody i szacowany spadek NO3 przed wykonaniem podmiany.';

  @override
  String get waterChangeAmount => 'Zakres podmiany';

  @override
  String get waterChangeLitersToReplace => 'Woda do wymiany';

  @override
  String get waterChangeNo3Preview => 'Efekt na NO3';

  @override
  String get waterChangeCurrentNo3 => 'NO3 przed';

  @override
  String get waterChangeCurrentNo3Hint => 'Ostatni pomiar';

  @override
  String get waterChangeReplacementNo3 => 'NO3 w dolewanej wodzie';

  @override
  String get waterChangeReplacementHint => 'Domyślnie 0';

  @override
  String get waterChangeBefore => 'Przed';

  @override
  String get waterChangeAfter => 'Po podmianie';

  @override
  String get waterChangeSimulatorMissingVolume =>
      'Nie można obliczyć litrów — uzupełnij pojemność netto akwarium.';

  @override
  String get waterChangeSimulatorMissingNo3 =>
      'Wpisz poprawne wartości NO3, aby zobaczyć szacowany efekt rozcieńczenia.';

  @override
  String get waterChangeSimulatorZeroChange =>
      'Ustaw podmianę większą niż 0%, aby zobaczyć zmianę stężenia.';

  @override
  String get waterChangeSimulatorRoutineAdvice =>
      'Standardowa podmiana. Wprowadzaj wodę powoli i uzdatnij ją przed dolaniem.';

  @override
  String get waterChangeSimulatorCautionAdvice =>
      'Duża podmiana — dopasuj temperaturę i parametry dolanej wody, a obsadę obserwuj po zmianie.';

  @override
  String get waterChangeSimulatorLargeAdvice =>
      'Bardzo duża podmiana. Zwiększa ryzyko gwałtownej zmiany warunków — rozważ mniejsze etapy.';

  @override
  String get waterChangeSimulatorNotes => 'Notatka do podmiany';

  @override
  String get waterChangeSaveAction => 'Zapisz podmianę';

  @override
  String get waterChangeSaved =>
      'Podmiana została zapisana w historii akwarium.';

  @override
  String get waterChangeSavedLocal =>
      'Podmiana dodana. Historia jest synchronizowana z kontem po przywróceniu połączenia.';

  @override
  String waterChangeSaveFailed(String error) {
    return 'Nie udało się zapisać podmiany: $error';
  }

  @override
  String waterChangeSimulatorSavedNote(int percent) {
    return 'Podmiana $percent% z symulatora';
  }

  @override
  String get saving => 'Zapisywanie…';

  @override
  String get vacationModeTitle => 'Wyjazd / Urlop';

  @override
  String get vacationModeDescription =>
      'Przygotuj akwarium i prostą instrukcję dla opiekuna przed wyjazdem.';

  @override
  String get vacationOpenMode => 'Przygotuj wyjazd';

  @override
  String get vacationDurationTitle => 'Długość nieobecności';

  @override
  String get vacationDurationShort => '2–3 dni';

  @override
  String get vacationDurationWeek => 'Tydzień';

  @override
  String get vacationDurationLong => '2 tygodnie';

  @override
  String get vacationChecklistTitle => 'Lista przed wyjazdem';

  @override
  String vacationChecklistProgress(int done, int total) {
    return 'Ukończono: $done z $total';
  }

  @override
  String get vacationLongStayHint => 'Zalecane przy dłuższej nieobecności.';

  @override
  String get vacationCheckWater =>
      'Wykonaj lekką podmianę i sprawdź parametry wody.';

  @override
  String get vacationCheckFilter =>
      'Sprawdź przepływ filtra i czystość wkładów bez mycia całej filtracji.';

  @override
  String get vacationCheckHeater =>
      'Potwierdź działanie grzałki i stabilną temperaturę.';

  @override
  String get vacationCheckAeration =>
      'Sprawdź napowietrzanie, pompę i swobodny przepływ wody.';

  @override
  String get vacationCheckWaterLevel =>
      'Uzupełnij poziom wody i zaznacz prawidłowy poziom dla opiekuna.';

  @override
  String get vacationCheckFeed =>
      'Przygotuj dokładnie odmierzone porcje karmy i oznacz każdy dzień.';

  @override
  String get vacationCheckEquipment =>
      'Oznacz timer, przewody i podstawowe wyposażenie prostymi etykietami.';

  @override
  String get vacationCheckLongVisit =>
      'Ustal osobę, która sprawdzi akwarium w połowie dłuższego wyjazdu.';

  @override
  String get vacationCheckEmergencyContact =>
      'Zostaw numer kontaktowy i instrukcję, kiedy trzeba zadzwonić.';

  @override
  String get vacationCaretakerTitle => 'Instrukcja dla opiekuna';

  @override
  String get vacationCopyInstruction => 'Kopiuj instrukcję';

  @override
  String get vacationShareInstruction => 'Udostępnij';

  @override
  String get vacationInstructionCopied => 'Instrukcja została skopiowana.';

  @override
  String get vacationInstructionCopyFailed =>
      'Nie udało się skopiować instrukcji. Zaznacz tekst i skopiuj go ręcznie.';

  @override
  String vacationInstructionTitle(String name, int days) {
    return 'Instrukcja opieki — $name ($days dni)';
  }

  @override
  String vacationInstructionProfile(
    String volume,
    String type,
    String temperature,
  ) {
    return 'Zbiornik: $volume l, typ: $type, docelowa temperatura: $temperature.';
  }

  @override
  String get vacationInstructionUnknownProfile =>
      'Litraż lub temperatura nie są w pełni zapisane. Sprawdź je w aplikacji przed wyjazdem.';

  @override
  String vacationInstructionStock(String names) {
    return 'Obsada: $names.';
  }

  @override
  String vacationInstructionBeforeLeaving(String tasks) {
    return 'Przed moim wyjazdem wykonane: $tasks.';
  }

  @override
  String get vacationDoneWater => 'lekka podmiana i test wody';

  @override
  String get vacationDoneFilter => 'kontrola filtra';

  @override
  String get vacationDoneHeater => 'kontrola grzałki i temperatury';

  @override
  String get vacationDoneAeration => 'kontrola napowietrzania i przepływu';

  @override
  String get vacationDoneWaterLevel => 'uzupełniony poziom wody';

  @override
  String get vacationDoneFeed => 'przygotowane porcje karmy';

  @override
  String get vacationDoneEquipment => 'oznaczone wyposażenie';

  @override
  String get vacationDoneLongVisit => 'umówiona kontrola w połowie wyjazdu';

  @override
  String get vacationDoneEmergencyContact =>
      'zostawiony numer kontaktowy i instrukcja alarmowa';

  @override
  String get vacationCaretakerDetailsTitle => 'Informacje dla opiekuna';

  @override
  String get vacationPhoneLabel => 'Numer telefonu alarmowego';

  @override
  String get vacationNotesLabel => 'Dodatkowe uwagi / karmienie';

  @override
  String vacationInstructionNotes(String notes) {
    return 'Dodatkowe uwagi: $notes';
  }

  @override
  String get vacationInstructionDaily =>
      'Każdego dnia sprawdź, czy ryby oddychają normalnie, filtr pracuje i grzałka świeci tak jak zwykle. Nie zmieniaj ustawień.';

  @override
  String get vacationInstructionFeeding => 'Karmienie:';

  @override
  String get vacationInstructionFeedShort =>
      'Krótki wyjazd: użyj wyłącznie jednej przygotowanej porcji dziennie. Brak karmy przez 1–2 dni jest zwykle bezpieczniejszy niż przekarmienie.';

  @override
  String get vacationInstructionFeedWeek =>
      'Tydzień: podaj tylko porcję oznaczoną dla danego dnia. Jeśli ryby odmawiają jedzenia, nie dodawaj więcej.';

  @override
  String get vacationInstructionFeedLong =>
      'Dłuższy wyjazd: karm tak samo, małymi porcjami. Przyjedź lub poproś kogoś o kontrolę akwarium w połowie wyjazdu.';

  @override
  String get vacationInstructionEmergency =>
      'Jeśli filtr przestał pracować, woda jest wyraźnie mętna albo wiele ryb przebywa przy powierzchni: nie przelewaj całej wody. Zadzwoń od razu.';

  @override
  String vacationInstructionContact(String phone) {
    return 'Numer alarmowy właściciela: $phone';
  }

  @override
  String get invalidWaterChangeAmount =>
      'Wpisz dodatnią wartość. Procent nie może przekraczać 100%, a litry nie mogą przekraczać pojemności netto akwarium.';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dni',
      one: '1 dzień',
    );
    return '$_temp0';
  }

  @override
  String get freshWater => 'Woda świeża';

  @override
  String get timeForWaterChange => 'Czas na podmianę';

  @override
  String get recentParameters => 'Ostatnie parametry';

  @override
  String get quickActions => 'Szybkie akcje';

  @override
  String get dashboardQuickMeasure => 'Pomiar';

  @override
  String get dashboardQuickWaterChange => 'Podmiana';

  @override
  String get dashboardQuickAi => 'Skaner AI';

  @override
  String get dashboardFullSchedule => 'Pełny harmonogram';

  @override
  String get dashboardAllGood => 'Priorytety pod kontrolą';

  @override
  String get dashboardAllGoodDescription =>
      'Podstawowe czynności są aktualne. Możesz kontynuować regularną obsługę zbiornika.';

  @override
  String get dashboardPriorityNoTest => 'Dodaj pierwszy pomiar';

  @override
  String get dashboardPriorityNoTestDescription =>
      'Brakuje aktualnych parametrów do oceny kondycji zbiornika.';

  @override
  String get dashboardReviewAction => 'Sprawdź parametry';

  @override
  String get dashboardSetupGuideTitle => 'Uzupełnij podstawową konfigurację';

  @override
  String get dashboardSetupGuideSubtitle =>
      'Rozwiń, aby przejść przez krótkie kroki konfiguracji akwarium.';

  @override
  String get openAquariumDetailsAction => 'Otwórz dane zbiornika';

  @override
  String get enterWaterTest => 'Wpisz wyniki testu wody';

  @override
  String get saveTankParameters => 'Zapisz aktualne parametry zbiornika';

  @override
  String get addWaterChange => 'Dodaj podmianę wody';

  @override
  String get saveVolumeAndNote => 'Zapisz litraż i notatkę';

  @override
  String get historyOfTank => 'HISTORIA ZBIORNIKA';

  @override
  String get journalSubtitle => 'Pełna historia opieki nad akwarium.';

  @override
  String get recentEntries => 'Ostatnie wpisy';

  @override
  String get showOlderEntries => 'Pokaż starsze wpisy';

  @override
  String get archivedTank => 'Archiwalne';

  @override
  String get endDateLabel => 'Data likwidacji';

  @override
  String get archivedHistoryNotice =>
      'To akwarium jest archiwalne. Przeglądasz jego historię; dodawanie pomiarów i podmian jest wyłączone.';

  @override
  String archivedEndDate(String date) {
    return 'Archiwalne · $date';
  }

  @override
  String get journalEmpty => 'Dziennik jest jeszcze pusty';

  @override
  String get addFirstWaterEntry => 'Dodaj pierwszy test wody lub podmianę.';

  @override
  String get toolsCenter => 'CENTRUM NARZĘDZI';

  @override
  String get toolsSubtitle => 'Praktyczne funkcje dla każdego akwarysty.';

  @override
  String get account => 'TWOJE KONTO';

  @override
  String get profileTitle => 'Profil i PRO';

  @override
  String get profileSubtitle => 'Zarządzaj akwarium oraz ustawieniami konta.';

  @override
  String get aquariumName => 'Nazwa';

  @override
  String get tankDetails => '112 litrów · Roślinne';

  @override
  String get notificationsSubtitle => 'Przypomnienia o testach i podmianach';

  @override
  String get syncData => 'Synchronizacja danych';

  @override
  String get syncSubtitle => 'Przygotowane pod Firebase lub Supabase';

  @override
  String get syncComingSoon =>
      'Synchronizacja zostanie podłączona w kolejnym etapie';

  @override
  String get logOut => 'Wyloguj się';

  @override
  String get logOutSubtitle => 'Zakończ bieżącą sesję na tym urządzeniu';

  @override
  String get cancel => 'Anuluj';

  @override
  String get add => 'Dodaj';

  @override
  String get netVolume => 'Pojemność netto';

  @override
  String get grossVolume => 'Pojemność brutto';

  @override
  String get setupDateLabel => 'Data założenia';

  @override
  String get tankType => 'Typ zbiornika';

  @override
  String get freshwater => 'Słodkowodne';

  @override
  String get saltwater => 'Morskie';

  @override
  String get brackish => 'Brackawe';

  @override
  String netVolumeShort(num volume) {
    return '$volume l netto';
  }

  @override
  String litersCount(num volume) {
    return '$volume litrów';
  }

  @override
  String inhabitantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mieszkańców',
      many: '$count mieszkańców',
      few: '$count mieszkańców',
      one: '1 mieszkańiec',
      zero: '0 mieszkańców',
    );
    return '$_temp0';
  }

  @override
  String get save => 'Zapisz';

  @override
  String get volume => 'Objętość';

  @override
  String get note => 'Notatka';

  @override
  String get newActivity => 'Nowa czynność';

  @override
  String get title => 'Tytuł';

  @override
  String get activityType => 'Typ czynności';

  @override
  String get waterReplaced => 'Podmieniona woda';

  @override
  String get liters => 'litrów';

  @override
  String get diagnosisSaved => 'Diagnoza została zapisana w dzienniku';

  @override
  String get saveToJournal => 'Zapisz do Dziennika';

  @override
  String get tanksAndStock => 'Akwaria i obsada';

  @override
  String get tanksAndStockDescription =>
      'Przełącz zbiornik i zarządzaj fauną oraz florą.';

  @override
  String get openManagement => 'Otwórz zarządzanie';

  @override
  String get waterTests => 'Testy wody';

  @override
  String get waterTestsDescription =>
      'Zapisuj pH, NO3, PO4, Fe, KH, GH i temperaturę.';

  @override
  String get openTests => 'Otwórz testy';

  @override
  String get knowledgeBase => 'Baza wiedzy i Atlas';

  @override
  String get knowledgeBaseDescription =>
      'Poznaj ryby, rośliny i sposoby walki z glonami.';

  @override
  String get openAtlas => 'Otwórz Atlas';

  @override
  String get fertilizerCalculator => 'Kalkulator nawożenia';

  @override
  String get fertilizerDescription =>
      'Oblicz dawki dzienne i tygodniowe dla zbiornika.';

  @override
  String get openCalculator => 'Otwórz kalkulator';

  @override
  String get calculatorsTitle => 'Kalkulatory akwarystyczne';

  @override
  String get volumeTab => 'Objętość';

  @override
  String get co2Tab => 'CO2';

  @override
  String get fertilizersTab => 'Nawozy';

  @override
  String get biologicalProductsTab => 'Bakterie / preparaty biologiczne';

  @override
  String get biologicalProductsDescription =>
      'Dodaj start bakterii, suplement biologiczny lub preparat do filtracji.';

  @override
  String get biologicalEntryDefaultTitle => 'Uzupełnienie bakterii';

  @override
  String get biologicalEntryAdded =>
      'Zapisano preparat biologiczny w dzienniku.';

  @override
  String get biologicalProductLabel => 'Nazwa preparatu biologicznego';

  @override
  String get biologicalDoseLabel => 'Dawka';

  @override
  String get biologicalUnitLabel => 'Jednostka';

  @override
  String get biologicalProductRequired =>
      'Podaj nazwę preparatu biologicznego.';

  @override
  String get waterTreatmentTab => 'Uzdatniacze / kondycjonery wody';

  @override
  String get waterTreatmentDescription =>
      'Zapisz uzdatniacz, stabilizator wody lub neutralizator chloru.';

  @override
  String get waterTreatmentDefaultTitle => 'Uzdatnienie wody';

  @override
  String get waterTreatmentAdded => 'Zapisano uzdatniacz w dzienniku.';

  @override
  String get waterTreatmentProductLabel => 'Nazwa uzdatniacza';

  @override
  String get waterTreatmentProductRequired => 'Podaj nazwę uzdatniacza.';

  @override
  String get addAnotherPreparation => 'Dodaj kolejny preparat';

  @override
  String preparationNumber(int number) {
    return 'Preparat $number';
  }

  @override
  String get preparationProductLabel => 'Nazwa preparatu';

  @override
  String get usedPreparations => 'Użyte preparaty';

  @override
  String get chlorineParameterLabel => 'Chlor';

  @override
  String get chlorineNonDetectableTarget =>
      'Chlor w wodzie dolanej do akwarium powinien być niewykrywalny.';

  @override
  String dashboardWaterFreshness(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ostatnia podmiana: $days dni temu',
      one: 'Ostatnia podmiana: 1 dzień temu',
      zero: 'Ostatnia podmiana: dzisiaj',
    );
    return '$_temp0';
  }

  @override
  String get dashboardWaterStatusFresh => 'Woda świeża';

  @override
  String get dashboardWaterStatusFreshDescription =>
      'Podmiana nie jest teraz potrzebna.';

  @override
  String get dashboardWaterStatusApproaching => 'Termin podmiany się zbliża';

  @override
  String get dashboardWaterStatusApproachingDescription =>
      'Przygotuj kolejną podmianę wody.';

  @override
  String get dashboardWaterStatusApproachingTomorrow =>
      'Planowana podmiana jutro.';

  @override
  String dashboardWaterStatusApproachingDays(int days) {
    return 'Planowana podmiana za około $days dni.';
  }

  @override
  String get dashboardWaterStatusDue => 'Podmiana wskazana';

  @override
  String dashboardWaterStatusDueDescription(int days) {
    return 'Od ostatniej podmiany minęło $days dni. Zaplanuj ją w najbliższym czasie.';
  }

  @override
  String get dashboardWaterStatusMissing =>
      'Brak zapisanej podmiany. Dodaj ostatnią datę lub wykonaj podmianę.';

  @override
  String get dashboardWaterStatusOverdue => 'Podmiana zaległa';

  @override
  String dashboardWaterStatusOverdueDescription(int days) {
    return 'Minęło $days dni od ostatniej podmiany. Warto sprawdzić parametry i odświeżyć wodę.';
  }

  @override
  String get dashboardWeekTasks => 'Najbliższe 7 dni';

  @override
  String get quickPreparations => 'Preparaty';

  @override
  String get volumeCalculator => 'Objętość zbiornika';

  @override
  String get volumeCalculatorSubtitle =>
      'Porównaj pojemność brutto z realną ilością wody.';

  @override
  String get length => 'Długość';

  @override
  String get width => 'Szerokość';

  @override
  String get height => 'Wysokość';

  @override
  String get glassThickness => 'Grubość szkła';

  @override
  String get substrateThickness => 'Grubość podłoża';

  @override
  String get decorationsAndEquipment => 'Dekoracje i sprzęt';

  @override
  String get saveNetDefault => 'Zapisz netto jako domyślne';

  @override
  String get co2Calculator => 'Kalkulator CO2';

  @override
  String get co2CalculatorSubtitle =>
      'Wybierz pH i KH, aby sprawdzić stężenie rozpuszczonego CO2.';

  @override
  String get fertilizerCalculatorTitle => 'Dawkowanie nawozów';

  @override
  String get fertilizerCalculatorSubtitle =>
      'Sprawdź, ile pierwiastka wnosi każdy mililitr roztworu.';

  @override
  String get netCapacity => 'Pojemność netto';

  @override
  String get solutionCapacity => 'Pojemność roztworu';

  @override
  String get saltAmount => 'Wsypana sól';

  @override
  String get baseSalt => 'Sól bazowa';

  @override
  String get weeklyTarget => 'Cel tygodniowy';

  @override
  String freshWaterLastChange(int count) {
    return 'Woda jest świeża. Ostatnia podmiana była $count dni temu.';
  }

  @override
  String get scheduleNextChange => 'Czas zaplanować kolejną podmianę wody.';

  @override
  String get noSavedMeasurements => 'Brak zapisanych pomiarów';

  @override
  String get addFirstTestTrack =>
      'Dodaj pierwszy test, aby śledzić kondycję wody.';

  @override
  String get addFirstMeasurement => 'Dodaj pierwszy pomiar';

  @override
  String get actualWaterVolume => 'Rzeczywista objętość wody';

  @override
  String get netWater => 'Woda netto';

  @override
  String get substrate => 'Podłoże';

  @override
  String grossVolumeValue(String value) {
    return 'Brutto: $value l';
  }

  @override
  String get rocksWood => 'Skały / drewno';

  @override
  String get glass => 'Szkło';

  @override
  String estimatedTotalWeight(String value) {
    return 'Szacowany ciężar całkowity: $value kg';
  }

  @override
  String get co2Low => 'Niedobór CO2 - słaby wzrost roślin';

  @override
  String get co2Optimal => 'Poziom optymalny - bezpieczny dla ryb';

  @override
  String get co2High => 'Nadmiar CO2 - ryzyko przyduchy dla ryb';

  @override
  String get co2Deficit => 'niedobór';

  @override
  String get co2Optimum => 'optimum';

  @override
  String get co2Risk => 'ryzyko';

  @override
  String get proActive => 'Akwarysta PRO (aktywny)';

  @override
  String get proName => 'Akwarysta PRO';

  @override
  String get allPremiumUnlocked => 'Wszystkie funkcje premium są odblokowane';

  @override
  String get unlockPremium => 'Odblokuj AI, wykresy i nielimitowane akwaria.';

  @override
  String get proPlanUnlimitedAquariums =>
      'Plan PRO: nielimitowana liczba akwariów';

  @override
  String get knowledgeBaseTitle => 'Baza wiedzy i Atlas';

  @override
  String get knowledgeBaseDesc =>
      'Poznaj ryby, rośliny i metody zwalczania glonów.';

  @override
  String get fertilizerCalcTitle => 'Kalkulator nawozów';

  @override
  String get fertilizerCalcDesc =>
      'Oblicz dzienne i tygodniowe dawki dla swojego akwarium.';

  @override
  String get aquaristProActive => 'Akwarysta PRO (aktywny)';

  @override
  String get allFeaturesUnlocked => 'Wszystkie funkcje premium są odblokowane';

  @override
  String get navTools => 'Narzędzia';

  @override
  String get navJournal => 'Dziennik';

  @override
  String get navDashboard => 'Pulpit';

  @override
  String get navProfile => 'Profil';

  @override
  String get tabTimeline => 'Oś czasu';

  @override
  String get tabCalendar => 'Kalendarz';

  @override
  String get forToday => 'Na dziś';

  @override
  String get selectedDay => 'Wybrany dzień';

  @override
  String get aiScannerTitle => 'Skaner AI ryb i roślin';

  @override
  String get aiScannerDesc =>
      'Rozpoznaj gatunek ze zdjęcia i poznaj jego wymagania.';

  @override
  String get tryPro => 'Subskrybuj';

  @override
  String get algaeAssistantTitle => 'Asystent glonów';

  @override
  String get algaeAssistantDesc =>
      'Zdiagnozuj problem i otrzymaj plan działania.';

  @override
  String get startDiagnosis => 'Rozpocznij diagnozę';

  @override
  String get timeline => 'Oś czasu';

  @override
  String get calendar => 'Kalendarz';

  @override
  String get allEntries => 'Wszystkie';

  @override
  String get noEntriesForFilter => 'Brak wpisów dla wybranego filtra.';

  @override
  String get searchAtlas => 'Szukaj w Atlasie';

  @override
  String get knowledgeForStableTank => 'Wiedza dla stabilnego zbiornika';

  @override
  String get proPaywallTitle => 'Odblokuj Pełny Potencjał Akwarysta PRO';

  @override
  String get proPaywallSubtitle =>
      'Spokojniejsza opieka nad akwarium dzięki funkcjom dla wymagających zbiorników.';

  @override
  String get featureUnlimitedCharts =>
      'Nielimitowane wykresy i historia parametrów';

  @override
  String get featureFertilizerCalc => 'Kalkulator nawożenia i receptury soli';

  @override
  String get featureReminders => 'Przypomnienia SMS i Push';

  @override
  String get featureExportPdf => 'Eksport raportów do PDF';

  @override
  String get trial7Days => 'Wypróbuj PRO przez 7 dni za darmo';

  @override
  String get maybeLater => 'Później';

  @override
  String get algaeQuestion => 'Co widzisz w akwarium?';

  @override
  String get algaeBba => 'Krasnorosty / BBA';

  @override
  String get algaeGreen => 'Zielenice';

  @override
  String get algaeCyanobacteria => 'Sinice / cyjanobakterie';

  @override
  String get algaeDiatoms => 'Okrzemki';

  @override
  String get algaeDust => 'Pył na szybie';

  @override
  String get algaeThread => 'Nitkowate';

  @override
  String get addAlgaePhotoOptional => 'Dodaj zdjęcie glonu (opcjonalnie)';

  @override
  String get recentWaterParams => 'Ostatnie parametry wody';

  @override
  String get paramsLoadedInfo =>
      'Wartości zostały wczytane z najnowszego testu. Możesz je poprawić przed analizą.';

  @override
  String get tankConditions => 'Warunki w akwarium';

  @override
  String get lightHours => 'Światło';

  @override
  String get substrateType => 'Podłoże';

  @override
  String get gravelSand => 'Żwirek / piasek';

  @override
  String get saveMeasurement => 'Zapisz pomiar';

  @override
  String get journalTitle => 'Dziennik akwarysty';

  @override
  String get filterWaterChange => 'Podmiana wody';

  @override
  String get filterFilter => 'Filtr';

  @override
  String get filterTrimming => 'Przycinanie';

  @override
  String get filterMeds => 'Leki';

  @override
  String get filterCleaning => 'Czyszczenie';

  @override
  String get upcomingTasks => 'Nadchodzące zadania';

  @override
  String get noTasksForDay => 'Brak zadań na ten dzień.';

  @override
  String get tanksAndStockTitle => 'Akwaria i obsada';

  @override
  String get aquariumManagementActions => 'Więcej narzędzi akwarium';

  @override
  String get activeAquariumBadge => 'AKTYWNE';

  @override
  String get editAquariumAction => 'Edytuj zbiornik';

  @override
  String get volumePerAnimal => 'L / zwierzę';

  @override
  String get addTank => 'Dodaj akwarium';

  @override
  String get addNewTank => 'Dodaj nowe akwarium';

  @override
  String get speciesCount => 'Gatunki';

  @override
  String get itemCount => 'Sztuki';

  @override
  String get searchSpeciesOrVar => 'Szukaj gatunku lub odmiany';

  @override
  String get noEntriesInCategory => 'Brak wpisów w tej kategorii.';

  @override
  String get idealForYourTank => 'Idealne do Twojego akwarium';

  @override
  String get co2Dosing => 'Podawanie CO2';

  @override
  String get includeCo2InDiagnosis => 'Uwzględnij instalację CO2 w diagnozie';

  @override
  String get diagnoseProblem => 'Zdiagnozuj problem';

  @override
  String get waterTestTitle => 'Test wody';

  @override
  String get waterParameters => 'Parametry wody';

  @override
  String get waterTestInfo =>
      'Pomiń niewykonane testy, pozostawiając pola puste. Wpisz co najmniej jeden parametr; pomiar zapisze się z aktualną datą i godziną.';

  @override
  String get waterParameterConfigTitle => 'Parametry pomiarów wody';

  @override
  String get waterParameterConfigDescription =>
      'Wybierz, czego używasz. Wyłączone parametry nie będą pojawiać się w formularzu, na Pulpicie ani w ocenie kondycji.';

  @override
  String get waterParameterConfigDefault =>
      'Pełny zestaw (ustawienie domyślne)';

  @override
  String waterParameterConfigCount(int count) {
    return 'Aktywnych parametrów: $count';
  }

  @override
  String get waterPresetBasic => 'Podstawowy';

  @override
  String get waterPresetFull => 'Pełny';

  @override
  String get waterPresetNone => 'Bez testów';

  @override
  String get waterTestsDisabledHint =>
      'Testy wody są wyłączone dla tego zbiornika. Pulpit pozostaje skupiony na podmianach, zadaniach i preparatach.';

  @override
  String get waterAtLeastOneParameter =>
      'Wpisz co najmniej jeden parametr wody.';

  @override
  String get waterTestDeleteTitle => 'Usunąć test wody?';

  @override
  String get waterTestDeletePrompt =>
      'Ten test wody i jego wpis w historii zostaną trwale usunięte.';

  @override
  String get waterTestDeletedMessage => 'Test wody został usunięty.';

  @override
  String get waterTestDeleteFailed =>
      'Nie udało się usunąć testu wody. Spróbuj ponownie.';

  @override
  String get dailyDose => 'Dawka dzienna';

  @override
  String get weeklyDose => 'Dawka tygodniowa';

  @override
  String get addFishOrPlantPhoto => 'Dodaj zdjęcie ryby lub rośliny';

  @override
  String get tapToSelectCameraOrGallery =>
      'Dotknij, aby wybrać Aparat lub Galerię';

  @override
  String get runRecognition => 'Uruchom rozpoznawanie';

  @override
  String get smartDiagnosis => 'Inteligentna diagnoza';

  @override
  String get smartDiagnosisSubtitle =>
      'Wprowadź aktualne dane, aby otrzymać plan działania.';

  @override
  String get currentPh => 'Aktualne pH';

  @override
  String get previousPh => 'pH z poprzedniego pomiaru';

  @override
  String get lightingTime => 'Czas świecenia';

  @override
  String get runProDiagnosis => 'Uruchom diagnozę PRO';

  @override
  String get temperature => 'Temperatura';

  @override
  String get changeAquariumTooltip => 'Zmień akwarium';

  @override
  String get notificationSettings => 'Ustawienia powiadomień';

  @override
  String get promoNotificationsToggleTitle => 'Nowości i promocje';

  @override
  String get promoNotificationsToggleSubtitle =>
      'Zgadzam się na powiadomienia push o nowościach, ofertach i promocjach. Zgodę możesz w każdej chwili wycofać tym przełącznikiem.';

  @override
  String get notificationDiagnosticsTitle => 'Diagnostyka powiadomień';

  @override
  String get refreshNotificationDiagnostics => 'Odśwież diagnostykę';

  @override
  String get notificationPermissionStatus => 'Powiadomienia systemowe';

  @override
  String get exactAlarmPermissionStatus => 'Dokładne alarmy';

  @override
  String get deviceTimezone => 'Strefa czasowa urządzenia';

  @override
  String get pendingNotificationsCount => 'Zaplanowane powiadomienia';

  @override
  String get enableNotifications => 'Zezwól na powiadomienia';

  @override
  String get openSystemNotificationSettings => 'Ustawienia systemowe';

  @override
  String get enableExactAlarms => 'Włącz dokładne alarmy';

  @override
  String get sendTestNotification => 'Wyślij test';

  @override
  String get notificationPermissionDenied =>
      'Brak zgody na powiadomienia. Włącz ją w ustawieniach systemu.';

  @override
  String get notificationPermissionGranted =>
      'Zezwolenie na powiadomienia zostało przyznane.';

  @override
  String get exactAlarmPermissionDenied =>
      'Dokładne alarmy są nadal wyłączone. Powiadomienia mogą pojawić się z opóźnieniem.';

  @override
  String get notificationTestScheduled =>
      'Powiadomienie testowe zostało zaplanowane na kilka sekund.';

  @override
  String notificationRemindersRestored(int count) {
    return 'Odtworzono $count powiadomień.';
  }

  @override
  String get notificationRemindersRestoreFailed =>
      'Nie udało się odtworzyć wszystkich zaplanowanych powiadomień.';

  @override
  String get notificationSettingsOpenFailed =>
      'Nie udało się otworzyć ustawień systemowych.';

  @override
  String get diagnosticActive => 'Aktywne';

  @override
  String get diagnosticInactive => 'Nieaktywne';

  @override
  String get taskReminders => 'Przypomnienia o zadaniach';

  @override
  String get taskRemindersSubtitle => 'Podmiany, filtr i pielęgnacja';

  @override
  String get waterTestReminders => 'Pomiary wody';

  @override
  String get waterTestRemindersSubtitle => 'Przypomnienie o regularnym teście';

  @override
  String get weeklySummary => 'Tygodniowe podsumowanie';

  @override
  String get weeklySummarySubtitle => 'Najważniejsze zmiany w akwarium';

  @override
  String get proNotificationsNote =>
      'Powiadomienia PRO są aktywne dla tego urządzenia.';

  @override
  String get atlasSearchPlaceholder => 'np. neon, anubias, zielenice';

  @override
  String get proNotificationsRequired =>
      'Cykliczne harmonogramy i przypomnienia o opiece oznaczone PRO wymagają aktywnego planu PRO. Powiadomienia o nowościach i promocjach są dostępne także w planie Free.';

  @override
  String get setProfileName => 'Ustaw imię profilu';

  @override
  String get geminiApiKeyLabel => 'Klucz API Gemini';

  @override
  String get aiScannerConfig => 'Konfiguracja skanera zdjęć AI';

  @override
  String get cloudBackupSyncTitle => 'Kopia w chmurze i synchronizacja';

  @override
  String get cloudBackupSyncSubtitle =>
      'Automatyczny zapis i tworzenie kopii zapasowej w chmurze';

  @override
  String get photoJournalTitle => 'Dziennik zdjęć';

  @override
  String get addFirstPhotoOfAquarium => 'Dodaj pierwsze zdjęcie akwarium.';

  @override
  String get addPhoto => 'Dodaj zdjęcie';

  @override
  String get aquariumLivestockTitle => 'Obsada akwarium';

  @override
  String compatibilityPercent(int score) {
    return '$score% kompatybilności';
  }

  @override
  String get livestockWithinRange =>
      'Obsada mieści się w sprawdzonych zakresach.';

  @override
  String get noSpeciesAddedOpenAtlas =>
      'Brak dodanych gatunków. Otwórz atlas, aby dodać obsadę.';

  @override
  String get addSpecies => 'Dodaj gatunek';

  @override
  String get addSpeciesToStock => 'Dodaj gatunek do obsady';

  @override
  String get newReminder => 'Nowe przypomnienie';

  @override
  String get taskName => 'Nazwa zadania';

  @override
  String get reminderTaskPreset => 'Rodzaj zadania';

  @override
  String get reminderCustomNameRequired => 'Wpisz nazwę własnego zadania.';

  @override
  String get reminderInvalidInterval =>
      'Podaj całkowity interwał powtarzania większy od zera.';

  @override
  String get dueDate => 'Termin';

  @override
  String get repeatCyclically => 'Powtarzaj cyklicznie';

  @override
  String get autoScheduleNextDate => 'Automatycznie planuj kolejny termin';

  @override
  String get proBenefitUnlimitedAquariums => 'Nielimitowane akwaria';

  @override
  String get proBenefitAiScannerDiagnostics => 'Skaner AI i diagnostyka';

  @override
  String get proBenefitFullPhotoHistory => 'Pełna historia zdjęć';

  @override
  String get proBenefitNoAds => 'Brak reklam';

  @override
  String get unlockProHeadline => 'Odblokuj Akwarysta PRO';

  @override
  String get experienceMode => 'Tryb korzystania z aplikacji';

  @override
  String get experienceModeSubtitle =>
      'Przełączaj widok w dowolnym momencie. Dane i ustawienia akwarium pozostają bez zmian.';

  @override
  String get beginnerMode => 'Początkujący';

  @override
  String get advancedMode => 'Zaawansowany';

  @override
  String get beginnerModeDescription =>
      'Najważniejsze wskazówki, prosty podgląd wody i mniej pól. Pełne opcje można włączyć jednym przełączeniem.';

  @override
  String get advancedModeDescription =>
      'Wszystkie parametry (KH, GH, Fe, chlor), wykresy trendów i szczegółowa diagnostyka.';

  @override
  String get beginnerModeGuidance =>
      'Pokazujemy podstawy krok po kroku, krótszą listę parametrów i podpowiedzi przy pierwszej konfiguracji.';

  @override
  String get advancedModeGuidance =>
      'Dodatkowo kalkulatory i pełny zestaw narzędzi.';

  @override
  String get experienceModeIncludes => 'Ten tryb obejmuje';

  @override
  String get modeOnboardingTitle => 'Jak chcesz korzystać z aplikacji?';

  @override
  String get modeOnboardingDescription =>
      'Wybierz widok, który najlepiej pasuje do Ciebie. To nie ogranicza danych ani funkcji PRO — tryb możesz zmienić jednym kliknięciem.';

  @override
  String get modeChangeAnytimeHint =>
      'Zmienisz tryb później w Profilu → Tryb korzystania z aplikacji.';

  @override
  String get modeOnboardingContinue => 'Przejdź dalej';

  @override
  String get beginnerModeActiveTitle => 'Jesteś w trybie Początkujący';

  @override
  String get beginnerModeActiveDescription =>
      'Pokazujemy uproszczony formularz i najważniejsze informacje. Pełne parametry, wykresy i analizy są dostępne po przełączeniu trybu.';

  @override
  String get switchToAdvancedMode => 'Przełącz na Zaawansowany';

  @override
  String get experienceModeChanged => 'Tryb korzystania został zmieniony.';

  @override
  String get experienceModeSaveFailed =>
      'Nie udało się zapisać trybu korzystania.';

  @override
  String get templatesTitle => 'Szablony i Rutyny';

  @override
  String get templatesSubtitle =>
      'Gotowe plany, które ułatwiają rozpoczęcie pracy i utrzymanie stabilnego akwarium.';

  @override
  String get templatesOpen => 'Zobacz harmonogram';

  @override
  String templatesStepsCount(int count) {
    return '$count kroków';
  }

  @override
  String get routineScheduleTitle => 'Harmonogram krok po kroku';

  @override
  String routineProgress(int done, int total) {
    return 'Ukończono $done z $total';
  }

  @override
  String get routineDayToday => 'Dzisiaj';

  @override
  String routineDayNumber(int day) {
    return 'Dzień $day';
  }

  @override
  String get routineCompleted => 'Wykonane';

  @override
  String taskCompletionRecurring(String date) {
    return 'Wykonano · następny termin: $date';
  }

  @override
  String get taskCompletedOneTime => 'Zadanie wykonane.';

  @override
  String taskCompletedNext(String date) {
    return 'Zadanie wykonano. Kolejny termin: $date.';
  }

  @override
  String get routineAddAll => 'Dodaj cały plan do Dziennika i przypomnień';

  @override
  String get routineAddStepReminder => 'Dodaj przypomnienie';

  @override
  String get routineAddStepJournal => 'Zapisz w Dzienniku';

  @override
  String get routineAddedAll => 'Plan dodano do Dziennika i przypomnień.';

  @override
  String get routineAddedReminder => 'Przypomnienie zostało dodane.';

  @override
  String get routineAddedJournal => 'Wpis został zapisany w Dzienniku.';

  @override
  String get routineAddError => 'Nie udało się dodać planu. Spróbuj ponownie.';

  @override
  String get routineProgressSaveError =>
      'Nie udało się zapisać postępu rutyny.';

  @override
  String get routineNoAquarium =>
      'Najpierw wybierz lub dodaj akwarium, do którego przypiszesz plan.';

  @override
  String get routineNitrogenTitle => 'Start nowego akwarium — cykl azotowy';

  @override
  String get routineNitrogenDescription =>
      'Kontrolowany plan uruchomienia filtracji biologicznej i obserwacji amoniaku, azotynów oraz azotanów przed dodaniem wrażliwej obsady.';

  @override
  String get routineNitrogenDuration => '3–4 tygodnie';

  @override
  String get routineNitrogenStep1Title => 'Przygotuj zbiornik i podłoże';

  @override
  String get routineNitrogenStep1Description =>
      'Ustaw akwarium, płucz podłoże bez detergentów, zamontuj filtr i grzałkę. Zadbaj o bezpieczną temperaturę właściwą dla planowanej obsady.';

  @override
  String get routineNitrogenStep2Title => 'Uruchom filtr i cyrkulację';

  @override
  String get routineNitrogenStep2Description =>
      'Napełnij zbiornik uzdatnioną wodą, uruchom filtr i sprawdź przepływ. Uzupełnij zapis o temperaturę i pojemność.';

  @override
  String get routineNitrogenStep3Title => 'Wprowadź kontrolowane źródło azotu';

  @override
  String get routineNitrogenStep3Description =>
      'Postępuj zgodnie z instrukcją wybranego źródła amoniaku lub programu startowego. Nie dodawaj ryb tylko po to, aby przyspieszyć cykl.';

  @override
  String get routineNitrogenStep4Title => 'Monitoruj szczyty cyklu';

  @override
  String get routineNitrogenStep4Description =>
      'Regularnie zapisuj amoniak, azotyny i azotany. Nie wykonuj gwałtownych zmian wszystkich parametrów jednocześnie.';

  @override
  String get routineNitrogenStep5Title => 'Potwierdź stabilność biologii';

  @override
  String get routineNitrogenStep5Description =>
      'Dodawaj obsadę dopiero po stabilnych, bezpiecznych wynikach i utrzymującym się przepływie. Wprowadzaj gatunki małymi partiami.';

  @override
  String get routineWeeklyTitle => 'Rutyna tygodniowa — stabilny zbiornik';

  @override
  String get routineWeeklyDescription =>
      'Lekki plan kontroli, podmiany i pielęgnacji, który pomaga wykrywać zmiany zanim staną się problemem.';

  @override
  String get routineWeeklyDuration => '7 dni · plan powtarzalny';

  @override
  String get routineWeeklyStep1Title => 'Obejrzyj akwarium';

  @override
  String get routineWeeklyStep1Description =>
      'Sprawdź zachowanie zwierząt, rośliny, temperaturę, poziom wody, zapach i pracę urządzeń.';

  @override
  String get routineWeeklyStep2Title => 'Zapisz pomiar wody';

  @override
  String get routineWeeklyStep2Description =>
      'Sprawdź co najmniej parametry najważniejsze dla zbiornika. Porównaj wynik z poprzednim tygodniem.';

  @override
  String get routineWeeklyStep3Title => 'Wykonaj planowaną podmianę';

  @override
  String get routineWeeklyStep3Description =>
      'Wykonaj umiarkowaną podmianę dopasowaną do obsady i wyników pomiarów. Uzdatnij dolewaną wodę.';

  @override
  String get routineWeeklyStep4Title => 'Sprawdź filtr i rośliny';

  @override
  String get routineWeeklyStep4Description =>
      'Oceń przepływ, ostrożnie usuń widoczne zabrudzenia oraz przytnij liście wymagające pielęgnacji. Nie czyść wszystkich mediów naraz.';

  @override
  String get routineWeeklyStep5Title => 'Podsumuj tydzień';

  @override
  String get routineWeeklyStep5Description =>
      'Dodaj krótki wpis do dziennika: co zmieniono, jak reagowały rośliny i zwierzęta oraz co zaplanować na następny tydzień.';

  @override
  String get routineRestartTitle => 'Restart zbiornika — odbudowa biologii';

  @override
  String get routineRestartDescription =>
      'Bezpieczniejszy plan po awarii, długiej przerwie lub dużym czyszczeniu, gdy filtracja biologiczna mogła zostać osłabiona.';

  @override
  String get routineRestartDuration => '7–14 dni';

  @override
  String get routineRestartStep1Title => 'Oceń stan po awarii';

  @override
  String get routineRestartStep1Description =>
      'Zmierz temperaturę, amoniak i azotyny. Ogranicz karmienie, jeśli wyniki wskazują problem, i nie dodawaj nowej obsady.';

  @override
  String get routineRestartStep2Title => 'Zabezpiecz media biologiczne';

  @override
  String get routineRestartStep2Description =>
      'Zachowaj dostępne aktywne media w natlenionej wodzie z akwarium. Nie spłukuj ich wodą chlorowaną i nie susz.';

  @override
  String get routineRestartStep3Title => 'Przywróć uzdatnianie i przepływ';

  @override
  String get routineRestartStep3Description =>
      'Uruchom sprawny filtr, uzdatniaj dolaną wodę i wykonuj kontrolowane podmiany zgodnie z pomiarami.';

  @override
  String get routineRestartStep4Title => 'Mierz codziennie przejściowo';

  @override
  String get routineRestartStep4Description =>
      'Przez pierwsze dni obserwuj amoniak i azotyny częściej niż zwykle. Zapisuj wyniki, aby zauważyć trend.';

  @override
  String get routineRestartStep5Title => 'Wróć do stabilnej rutyny';

  @override
  String get routineRestartStep5Description =>
      'Po ustabilizowaniu wyników przywracaj normalne karmienie i tygodniowy harmonogram stopniowo, obserwując reakcję obsady.';

  @override
  String additionalWaterAlerts(int count) {
    return '+ $count inne parametry poza normą';
  }

  @override
  String get waterParameterDetails => 'Szczegóły parametru';

  @override
  String get measuredValue => 'Zmierzona wartość';

  @override
  String get recommendedRange => 'Zalecany zakres';

  @override
  String get assessmentStatus => 'Ocena';

  @override
  String get parameterAdvice => 'Jak skorygować';

  @override
  String get parameterTooLow => 'Za niski';

  @override
  String get parameterTooHigh => 'Podwyższony';

  @override
  String get parameterCritical => 'Krytycznie przekroczony';

  @override
  String get noUniversalRange => 'Brak uniwersalnego zakresu';

  @override
  String get communityTitle => 'Galeria i porady';

  @override
  String get communityDescription =>
      'Pokazuj akwaria, zadawaj pytania i pomagaj innym akwarystom.';

  @override
  String get communityOpen => 'Otwórz galerię';

  @override
  String get communityAll => 'Wszystkie';

  @override
  String get communityAquariums => 'Akwaria';

  @override
  String get communityTips => 'Porady';

  @override
  String get communityAquarium => 'Pokaz akwarium';

  @override
  String get communityQuestion => 'Pytanie';

  @override
  String get communityPublish => 'Opublikuj';

  @override
  String get communityPublished => 'Post został opublikowany.';

  @override
  String get communityLoadError => 'Nie udało się wczytać treści społeczności.';

  @override
  String get communityEmpty =>
      'Brak postów. Pokaż pierwszy zbiornik lub dodaj pytanie.';

  @override
  String get communityShareAquarium => 'Udostępnij w galerii';

  @override
  String get communityAddPhoto => 'Dodaj zdjęcie';

  @override
  String get communityChangePhoto => 'Zmień zdjęcie';

  @override
  String get communityAiHint => 'Wstępna podpowiedź';

  @override
  String communityAnswersCount(int count) {
    return 'Odpowiedzi: $count';
  }

  @override
  String get communityWriteAnswer => 'Napisz odpowiedź';

  @override
  String get communityReportContent => 'Zgłoś treść';

  @override
  String get communityHideUser => 'Ukryj użytkownika';

  @override
  String get communityReportReason => 'Powód zgłoszenia';

  @override
  String get communityReportSpam => 'Spam lub reklama';

  @override
  String get communityReportHarmful => 'Niebezpieczna lub obraźliwa treść';

  @override
  String get communityReportOther => 'Inny powód';

  @override
  String get communityReportSent => 'Zgłoszenie zostało wysłane.';

  @override
  String get viewAllWaterAlerts => 'Wszystkie parametry poza normą';

  @override
  String get faqModesTitle =>
      'Jaka jest różnica między trybem Początkujący i Zaawansowany?';

  @override
  String get faqModesAnswer =>
      'Początkujący ogranicza liczbę pól i pokazuje najważniejsze wskazówki. Zaawansowany dodaje pełny zestaw parametrów, wykresy, trendy i analizy. Zmiana jest możliwa w każdej chwili w Profilu → Tryb korzystania z aplikacji i nie usuwa żadnych danych.';

  @override
  String get beginnerGuideTitle => 'Zacznij krok po kroku';

  @override
  String get beginnerGuideIntro =>
      'Nie musisz znać wszystkich parametrów. Zacznij od tych czterech podstaw.';

  @override
  String get beginnerStepDimensions => 'Wymiary i pojemność';

  @override
  String get beginnerStepDimensionsDescription =>
      'Zmierz długość, szerokość i wysokość akwarium. Zanotuj, ile wody rzeczywiście wlewasz.';

  @override
  String get beginnerStepWater => 'Woda kranowa';

  @override
  String get beginnerStepWaterDescription =>
      'Przed wpuszczeniem zwierząt zbadaj wodę i uzdatnij ją zgodnie z instrukcją preparatu.';

  @override
  String get beginnerStepLighting => 'Oświetlenie';

  @override
  String get beginnerStepLightingDescription =>
      'Zacznij od umiarkowanego czasu świecenia i zmieniaj go stopniowo, obserwując rośliny i glony.';

  @override
  String get beginnerStepPlants => 'Łatwe rośliny';

  @override
  String get beginnerStepPlantsDescription =>
      'Wybierz niewymagające rośliny, na przykład anubiasy, kryptokoryny lub rogatek.';

  @override
  String maintenanceTaskDeleteConfirm(String title) {
    return 'Czy na pewno chcesz usunąć zadanie „$title”?';
  }

  @override
  String get beginnerNextStep => 'Następny krok';

  @override
  String get beginnerPreviousStep => 'Poprzedni krok';

  @override
  String get beginnerFinishGuide => 'Zakończ samouczek';

  @override
  String get beginnerGuideSaveFailed =>
      'Nie udało się zapisać ukończenia samouczka. Spróbuj ponownie.';

  @override
  String get beginnerDimensionsAction => 'Otwórz akwarium';

  @override
  String get beginnerLightingAction => 'Zobacz wskazówki';

  @override
  String get editAquariumTitle => 'Edytuj akwarium';

  @override
  String get hoursPerDayShort => 'godz./dzień';

  @override
  String get beginnerWaterStatusNoData =>
      'Dodaj pierwszy pomiar, aby sprawdzić kondycję wody.';

  @override
  String get beginnerWaterStatusGood =>
      'Ostatni pomiar nie wskazuje pilnego problemu.';

  @override
  String get beginnerWaterStatusNeedsAttention =>
      'Warto sprawdzić ostatni pomiar i wprowadzić zalecane zmiany stopniowo.';

  @override
  String get beginnerTestSaved => 'Pomiar zapisany.';

  @override
  String get beginnerWaterMeasurementsHint =>
      'Wpisuj tylko wyniki, które udało Ci się zmierzyć. Pozostałe pola możesz pominąć.';

  @override
  String get beginnerDimensionHint =>
      'Podaj wewnętrzne wymiary akwarium w centymetrach. Przybliżoną pojemność obliczymy za Ciebie.';

  @override
  String get tankLength => 'Długość';

  @override
  String get tankWidth => 'Szerokość';

  @override
  String get tankHeight => 'Wysokość';

  @override
  String beginnerCalculatedCapacity(String liters) {
    return 'Przybliżona pojemność brutto: $liters l';
  }

  @override
  String get invalidTankDimensions => 'Wymiary muszą być dodatnimi liczbami.';

  @override
  String get invalidNetVolume =>
      'Podaj prawidłową, dodatnią ilość wody w zbiorniku.';

  @override
  String get beginnerNetVolumeHint =>
      'Wpisz przybliżoną ilość wody w zbiorniku. Nie musisz obliczać pojemności brutto.';

  @override
  String get monthlyPlan => 'Miesięczny';

  @override
  String get monthlyPlanDescription =>
      'Opłata co miesiąc. Możesz anulować w sklepie.';

  @override
  String get yearlyPlan => 'Roczny';

  @override
  String get yearlyPlanDescription =>
      'Jedna opłata roczna z niższym kosztem miesiąca.';

  @override
  String get lifetimePlan => 'Na zawsze';

  @override
  String get lifetimePlanDescription =>
      'Jednorazowy zakup bez odnawiania subskrypcji.';

  @override
  String get lifetimeBadge => 'Jednorazowo';

  @override
  String get buyLifetime => 'Kup na zawsze';

  @override
  String get mostPopularBadge => 'Najpopularniejszy';

  @override
  String get activatingEllipsis => 'Przetwarzanie…';

  @override
  String get proActivatedMessage =>
      'Subskrypcja Akwarysta PRO została aktywowana.';

  @override
  String proActivationFailed(String error) {
    return 'Nie udało się aktywować PRO: $error';
  }

  @override
  String get speciesAtlasTitle => 'Atlas gatunków';

  @override
  String get searchSpeciesLabel => 'Szukaj gatunku';

  @override
  String get filterAll => 'Wszystkie';

  @override
  String get filterFish => 'Ryby';

  @override
  String get filterPlants => 'Rośliny';

  @override
  String get filterInvertebrates => 'Bezkręgowce';

  @override
  String get noSpeciesFound => 'Nie znaleziono gatunków.';

  @override
  String noSpeciesFoundFor(String query) {
    return 'Nie znaleziono gatunków dla „$query”. Spróbuj krótszej nazwy, nazwy łacińskiej lub usuń filtr.';
  }

  @override
  String noLivestockSearchResults(String query) {
    return 'Brak mieszkańców pasujących do „$query”.';
  }

  @override
  String get clearSpeciesFilter => 'Wyczyść filtr';

  @override
  String get speciesGroupCatfish => 'Kiryski i sumiki';

  @override
  String get speciesGroupSchooling => 'Ławicowe';

  @override
  String get speciesGroupCichlids => 'Pielęgniczki';

  @override
  String get speciesGroupLabyrinth => 'Labiryntowe i żyworodne';

  @override
  String get careNotesLabel => 'Wskazówki pielęgnacyjne';

  @override
  String minTankVolumeLabel(int value) {
    return 'Minimum akwarium: $value l';
  }

  @override
  String temperatureRangeLabel(num min, num max) {
    return 'Temperatura: $min–$max°C';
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
    return 'Trudność: $value';
  }

  @override
  String swimmingZoneLabel(String value) {
    return 'Strefa pływania: $value';
  }

  @override
  String get plantsTabTitle => 'Rośliny';

  @override
  String get animalsTabTitle => 'Ryby i bezkręgowce';

  @override
  String plantTargetHeightLabel(num min, num max) {
    return 'Docelowa wysokość: $min–$max cm';
  }

  @override
  String plantPositionDetailsLabel(String value) {
    return 'Pozycja w akwarium: $value';
  }

  @override
  String plantKhRangeLabel(num min, num max) {
    return 'Zakres KH: $min–$max dKH';
  }

  @override
  String plantCo2Label(String value) {
    return 'Wymagania CO2: $value';
  }

  @override
  String plantLightingPowerLabel(String value) {
    return 'Minimalna moc oświetlenia: $value W/L';
  }

  @override
  String plantVarietiesLabel(String value) {
    return 'Odmiany: $value';
  }

  @override
  String get plantLightingPowerNote =>
      'Orientacyjna moc dla oświetlenia LED; rzeczywista intensywność zależy od lampy i głębokości zbiornika.';

  @override
  String get co2Required => 'Wymagane';

  @override
  String get plantCareDataUnavailable =>
      'Brak danych pielęgnacyjnych dla tej rośliny.';

  @override
  String compatibleWithAquarium(String name) {
    return 'Dopasowany do akwarium \"$name\"';
  }

  @override
  String warningsForAquarium(String name) {
    return 'Ostrzeżenia dla akwarium \"$name\"';
  }

  @override
  String get addToMyAquarium => 'Dodaj do mojego akwarium';

  @override
  String get loginToAddSpecies => 'Zaloguj się, aby dodać gatunek do akwarium.';

  @override
  String get chooseAquarium => 'Wybierz akwarium';

  @override
  String get noAquariumYet =>
      'Nie masz jeszcze żadnego akwarium. Utwórz akwarium, aby dodać do niego gatunek';

  @override
  String get createAquariumAction => 'Utwórz akwarium';

  @override
  String get createNewAquariumAction => 'Utwórz nowe akwarium';

  @override
  String get openManagementToCreateAquarium =>
      'Otwórz zarządzanie akwariami, aby utworzyć akwarium.';

  @override
  String addedSpeciesToAquarium(String species, String aquarium) {
    return 'Dodano $species do akwarium $aquarium';
  }

  @override
  String get viewLivestock => 'Zobacz obsadę';

  @override
  String get difficultyVeryEasy => 'bardzo łatwa';

  @override
  String get difficultyEasy => 'łatwa';

  @override
  String get difficultyMedium => 'średnia';

  @override
  String get difficultyHard => 'trudna';

  @override
  String get zoneBottom => 'dno';

  @override
  String get zoneMiddle => 'środek';

  @override
  String get zoneTop => 'powierzchnia';

  @override
  String get zoneAll => 'cały zbiornik';

  @override
  String addSpeciesDialogTitle(String name) {
    return 'Dodaj $name';
  }

  @override
  String get additionDateLabel => 'Data dodania';

  @override
  String get notesOptionalLabel => 'Notatki (opcjonalnie)';

  @override
  String get nameDisplayedOnDashboard => 'Imię wyświetlane na pulpicie';

  @override
  String get apiKeyLabel => 'Klucz API';

  @override
  String get apiKeyHint => 'Pozostaw puste, aby użyć klucza domyślnego';

  @override
  String get geminiApiKeyManualHint =>
      'Wprowadź klucz API Gemini, aby włączyć skaner AI.';

  @override
  String get testApiKey => 'Testuj klucz API';

  @override
  String get useDefaultKey => 'Użyj domyślnego klucza';

  @override
  String get cloudSyncDescription =>
      'Twoje dane są bezpiecznie synchronizowane w chmurze';

  @override
  String get editProfileName => 'Imię profilu';

  @override
  String get profileNameLabel => 'Imię';

  @override
  String profileNameSaved(String name) {
    return 'Zapisano imię profilu: $name';
  }

  @override
  String profileNameSaveFailed(String error) {
    return 'Nie udało się zapisać imienia: $error';
  }

  @override
  String get signInToChangeProfileName =>
      'Zaloguj się, aby zmienić imię profilu.';

  @override
  String get referralSubtitle =>
      'Poleć znajomych i odbierz darmowy miesiąc PRO';

  @override
  String get helpCenterSubtitle => 'FAQ, nowe zgłoszenia i historia kontaktu';

  @override
  String get activeAquariumSection => 'Aktywne akwarium';

  @override
  String get noActiveAquarium => 'Brak aktywnego akwarium';

  @override
  String get addAquariumToStart => 'Dodaj akwarium, aby rozpocząć';

  @override
  String get freshwaterType => 'Słodkowodne';

  @override
  String get saltwaterType => 'Morskie';

  @override
  String get plantedTankType => 'Roślinne / holenderskie';

  @override
  String get biotopeTankType => 'Biotopowe';

  @override
  String get shrimpTankType => 'Krewetkarium';

  @override
  String get dashboardNoAquarium =>
      'Nie masz jeszcze akwarium. Dodaj akwarium, aby zobaczyć jego pulpit.';

  @override
  String get noScheduledTasks => 'Brak zaplanowanych zadań.';

  @override
  String get unnamedReminder => 'Przypomnienie';

  @override
  String get manageTaskReminders => 'Zarządzaj przypomnieniami zadań';

  @override
  String get remindersScreenTitle => 'Przypomnienia zadań';

  @override
  String get activateProForReminders =>
      'Aktywuj PRO, aby zarządzać przypomnieniami';

  @override
  String get addReminder => 'Dodaj przypomnienie';

  @override
  String get remindersLoadError => 'Nie udało się wczytać przypomnień.';

  @override
  String get overdueTasks => 'Zaległe';

  @override
  String get todayAndUpcomingTasks => 'Dzisiaj i nadchodzące';

  @override
  String get completedTasks => 'Wykonane';

  @override
  String get snoozeOneDay => 'Odłóż o 1 dzień';

  @override
  String get markReminderIncomplete => 'Oznacz jako niewykonane';

  @override
  String get markReminderComplete => 'Oznacz jako wykonane';

  @override
  String get editReminder => 'Edytuj zadanie';

  @override
  String get editReminderDialogTitle => 'Edytuj zadanie';

  @override
  String get showMoreTasks => 'Pokaż więcej zadań';

  @override
  String get showFewerTasks => 'Pokaż mniej zadań';

  @override
  String get ammoniaParameterLabel => 'Amoniak (NH3/NH4)';

  @override
  String get waterChangesSyncFailed =>
      'Nie udało się zsynchronizować historii podmian. Wpis zapisano lokalnie i ponowi się po przywróceniu połączenia.';

  @override
  String get addReminderDialogTitle => 'Dodaj przypomnienie';

  @override
  String get taskTypeLabel => 'Typ zadania';

  @override
  String get repeatLabel => 'Powtarzaj';

  @override
  String get oneTime => 'Jednorazowo';

  @override
  String get dailyRecurrence => 'Codziennie';

  @override
  String get everyXDays => 'Co X dni';

  @override
  String get weeklyRecurrence => 'Co tydzień';

  @override
  String get monthlyRecurrence => 'Co miesiąc';

  @override
  String get aquariumTaskSaveFailed =>
      'Nie udało się zapisać zadania. Spróbuj ponownie.';

  @override
  String get aquariumTaskUpdateFailed =>
      'Nie udało się zaktualizować zadania. Spróbuj ponownie.';

  @override
  String get repeatEveryDays => 'Powtarzaj co ile dni';

  @override
  String get daysProFeature => 'dni · funkcja PRO';

  @override
  String get daysUnit => 'dni';

  @override
  String get enterPositiveDays => 'Wpisz liczbę całkowitą większą od zera.';

  @override
  String everyDays(int days) {
    return 'Co $days dni';
  }

  @override
  String get reminderTaskWaterChange => 'Podmiana wody';

  @override
  String get reminderTaskFilterClean => 'Czyszczenie filtra';

  @override
  String get reminderTaskWaterTest => 'Test parametrów';

  @override
  String get reminderTaskFertilizer => 'Nawożenie';

  @override
  String get quickFertilizing => 'Nawożenie';

  @override
  String get quickFertilizingSubtitle =>
      'Dodaj dawkowanie do aktywnego akwarium';

  @override
  String get repeatLastFertilizing => 'Powtórz ostatnie nawożenie';

  @override
  String get repeatLastFertilizingSubtitle =>
      'Otwórz formularz z ostatnim preparatem i dawką';

  @override
  String get fertilizerProductLabel => 'Nawóz / preparat';

  @override
  String get fertilizerDoseLabel => 'Dawka';

  @override
  String get fertilizerUnitLabel => 'Jednostka';

  @override
  String get fertilizerProductRequired => 'Wpisz nazwę nawozu lub preparatu.';

  @override
  String get noPreviousFertilizingEntry =>
      'Dla tego akwarium nie ma jeszcze wpisu nawożenia.';

  @override
  String get fertilizingEntryAdded => 'Dodano wpis nawożenia.';

  @override
  String get reminderTaskCustom => 'Własne zadanie';

  @override
  String get scheduledAquariumTaskNotification =>
      'Zaplanowane zadanie akwarystyczne';

  @override
  String get localNotificationScheduleFailed =>
      'Nie udało się zaplanować powiadomienia.';

  @override
  String get chartHistoryTitle => 'Historia parametrów wody';

  @override
  String get chartTrendsTitle => 'Trendy parametrów wody';

  @override
  String get chartTrendsShort => 'Wykresy';

  @override
  String get chartTrendsDescription =>
      'Zobacz historię i trendy wszystkich zapisanych pomiarów.';

  @override
  String get chartAddMeasurement => 'Dodaj pomiar';

  @override
  String get chartLoadError =>
      'Nie udało się wczytać pomiarów. Spróbuj ponownie.';

  @override
  String chartSaveError(String error) {
    return 'Nie udało się zapisać pomiaru: $error';
  }

  @override
  String chartNoParameterData(String parameter) {
    return 'Brak zapisanych pomiarów parametru $parameter.';
  }

  @override
  String chartNoParameterDataInRange(String parameter) {
    return 'Brak pomiarów parametru $parameter w wybranym zakresie.';
  }

  @override
  String get chartChooseParameter => 'Wybierz parametr';

  @override
  String chartChangeOverTime(String parameter) {
    return 'Zmiana w czasie · $parameter';
  }

  @override
  String chartOptimalRange(String min, String max, String unit) {
    return 'Optimum $min–$max $unit';
  }

  @override
  String get chartAddAnotherMeasurement => 'Dodaj kolejny pomiar';

  @override
  String chartLastMeasurement(String parameter) {
    return 'Ostatni pomiar · $parameter';
  }

  @override
  String get chartNoPreviousMeasurement => 'Brak wcześniejszego pomiaru';

  @override
  String get chartStableTrend => 'Stabilnie względem poprzedniego';

  @override
  String get chartRisingTrend => 'Wzrost względem poprzedniego';

  @override
  String get chartFallingTrend => 'Spadek względem poprzedniego';

  @override
  String get chartBelowRange => 'Poniżej zakresu';

  @override
  String get chartAboveRange => 'Powyżej zakresu';

  @override
  String get chartWithinRange => 'W zakresie';

  @override
  String chartStatus(String status) {
    return 'Status: $status';
  }

  @override
  String get chartEmptyTitle => 'Brak pomiarów wody';

  @override
  String get chartEmptyDescription =>
      'Dodaj pierwszy pomiar, aby zobaczyć trendy parametrów.';

  @override
  String get chartAddFirstMeasurement => 'Dodaj pierwszy pomiar';

  @override
  String get chartRange7Days => '7 dni';

  @override
  String get chartRange30Days => '30 dni';

  @override
  String get chartRange90Days => '90 dni';

  @override
  String get chartRangeAll => 'Wszystko';

  @override
  String get chartNewMeasurement => 'Nowy pomiar wody';

  @override
  String get measurementDateTime => 'Data i godzina pomiaru';

  @override
  String get measurementDateTimeTooOld =>
      'Data pomiaru nie może być starsza niż 5 lat.';

  @override
  String get measurementDateTimeInFuture =>
      'Data pomiaru nie może być późniejsza o więcej niż 5 minut od aktualnej daty i godziny.';

  @override
  String get chartOptionalNote => 'Notatka (opcjonalnie)';

  @override
  String get chartEnterValue => 'Wpisz wartość.';

  @override
  String get chartInvalidNumber => 'Wpisz poprawną liczbę.';

  @override
  String get chartSaving => 'Zapisywanie...';

  @override
  String get chartTwoMeasurementsRequired =>
      'Dodaj co najmniej dwa pomiary, aby zobaczyć wykres.';

  @override
  String get chartCompareWith => 'Porównaj z…';

  @override
  String get chartCompareNone => 'Brak porównania';

  @override
  String get chartCompareNoData =>
      'Brak pomiarów dla wybranego parametru w tym okresie.';

  @override
  String get chartShareAction => 'Udostępnij wykres';

  @override
  String get chartShareNoData =>
      'Najpierw dodaj co najmniej jeden pomiar dla wybranego parametru.';

  @override
  String get chartShareFailed =>
      'Nie udało się przygotować lub udostępnić wykresu.';

  @override
  String get chartSharePreparing => 'Przygotowywanie grafiki…';

  @override
  String get chartShareSubject => 'Wykres parametrów wody';

  @override
  String get chartShareMinimum => 'Minimum';

  @override
  String get chartShareMaximum => 'Maksimum';

  @override
  String get chartShareLatest => 'Ostatni';

  @override
  String get repeatEveryLabel => 'Powtarzaj co';

  @override
  String lastPerformedOn(String date) {
    return 'Ostatnio: $date';
  }

  @override
  String get optionalLabel => 'opcjonalnie';

  @override
  String speciesMinimumVolumeFrom(int liters) {
    return 'od $liters l';
  }

  @override
  String deleteLivestockConfirmation(String speciesName) {
    return 'Czy na pewno usunąć $speciesName z obsady akwarium?';
  }

  @override
  String get proFeatureTrialHeadline =>
      'Funkcja PRO - aktywuj darmowy okres próbny';

  @override
  String get geminiConnectionSucceeded => 'Połączenie z Gemini działa.';

  @override
  String get plantQuantityUnit => 'Jednostka ilości roślin';

  @override
  String get quantityPieces => 'szt.';

  @override
  String get quantityPortions => 'porcje';

  @override
  String get quantityBaskets => 'koszyki';

  @override
  String get equipmentTitle => 'Sprzęt i pielęgnacja';

  @override
  String get equipmentLighting => 'Oświetlenie';

  @override
  String get equipmentLightingPower => 'Moc oświetlenia';

  @override
  String get equipmentPhotoperiod => 'Czas świecenia dziennie';

  @override
  String get equipmentCo2System => 'System CO2';

  @override
  String get equipmentCo2Bubbles => 'Bąbelki CO2 na sekundę';

  @override
  String get equipmentFeeding => 'Informacje o karmieniu';

  @override
  String get equipmentNotConfigured =>
      'Nie dodano jeszcze informacji o sprzęcie ani pielęgnacji.';

  @override
  String get equipmentSaved => 'Zapisano informacje o sprzęcie i pielęgnacji.';

  @override
  String get equipmentInvalidNumber => 'Wpisz poprawną liczbę.';

  @override
  String compatibilityVolumeWarning(int actual, int minimum) {
    return 'Pojemność akwarium jest za mała: $actual l; wymagane minimum to $minimum l.';
  }

  @override
  String compatibilityPhWarning(num value, num min, num max) {
    return 'pH akwarium ($value) jest poza zalecanym zakresem $min-$max.';
  }

  @override
  String compatibilityTemperatureWarning(num value, num min, num max) {
    return 'Temperatura akwarium ($value°C) jest poza zalecanym zakresem $min-$max°C.';
  }

  @override
  String get compatibilityGoodMatch => 'Dobre dopasowanie';

  @override
  String get compatibilityReviewMatch => 'Uwaga — do sprawdzenia';

  @override
  String get compatibilityConflict => 'Niezalecane — wykryto konflikt';

  @override
  String compatibilityForAquarium(String name) {
    return 'Ocena dla: $name';
  }

  @override
  String get compatibilityFilterTitle => 'Dopasowanie do zbiornika';

  @override
  String compatibilityFilterDescription(String name) {
    return 'Ukryj gatunki z konfliktem dla „$name”. Gatunki wymagające sprawdzenia pozostaną widoczne.';
  }

  @override
  String get compatibilityFilterNoAquarium =>
      'Dodaj lub wybierz akwarium, aby włączyć filtr dopasowania.';

  @override
  String get compatibilityFilterEnabled => 'Bez wykrytych konfliktów';

  @override
  String get compatibilityFilterDisabled => 'Wszystkie gatunki';

  @override
  String get compatibilityNoAquarium =>
      'Dodaj akwarium, aby sprawdzić zgodność gatunku z litrażem, parametrami i obecną obsadą.';

  @override
  String get compatibilityMissingVolume =>
      'Nie podano litrażu netto akwarium. Przed zakupem uzupełnij tę wartość.';

  @override
  String get compatibilityMissingParameters =>
      'Brakuje pomiarów pH, temperatury lub GH. Ocena jest wstępna.';

  @override
  String compatibilityGhWarning(num value, num min, num max) {
    return 'GH akwarium ($value) jest poza zalecanym zakresem $min-$max.';
  }

  @override
  String compatibilityGroupWarning(int actual, int minimum) {
    return 'Wybrano $actual szt., ale ten gatunek najlepiej trzymać w grupie co najmniej $minimum sztuk.';
  }

  @override
  String get compatibilityMarineTankWarning =>
      'Katalog zawiera głównie gatunki słodkowodne. Dla akwarium morskiego potrzebne jest potwierdzenie indywidualnej zgodności.';

  @override
  String get compatibilityShrimpTankFishWarning =>
      'Do zbiornika dla krewetek dodajesz rybę. Sprawdź jej rozmiar, temperament i bezpieczeństwo młodych krewetek.';

  @override
  String compatibilityPredatorRisk(String other) {
    return 'Gatunek może polować na delikatną obsadę, m.in. na $other. Rozdziel obsadę lub wybierz bezpieczniejszego towarzysza.';
  }

  @override
  String compatibilityTemperatureStockWarning(String other) {
    return 'Zakres temperatury nie pokrywa się z gatunkiem $other obecnym w akwarium.';
  }

  @override
  String compatibilityPhStockWarning(String other) {
    return 'Zakres pH nie pokrywa się z gatunkiem $other obecnym w akwarium.';
  }

  @override
  String compatibilityTerritorialRisk(String other) {
    return 'Gatunek $other może mieć podobne potrzeby terytorialne. Zaplanuj kryjówki i obserwuj zachowanie po wprowadzeniu.';
  }

  @override
  String compatibilityUnverifiedStock(String other) {
    return 'Gatunek $other nie został rozpoznany w katalogu. Porównaj jego wymagania ręcznie przed dodaniem.';
  }

  @override
  String get compatibilityStockUnavailable =>
      'Nie udało się jeszcze sprawdzić całej aktualnej obsady. Zweryfikuj zachowanie i potrzeby pozostałych gatunków ręcznie.';

  @override
  String get compatibilityAcknowledgeWarnings =>
      'Rozumiem ostrzeżenia i chcę kontynuować.';

  @override
  String get compatibilityAddWithWarning => 'Dodaj mimo ostrzeżenia';

  @override
  String get speciesRequirementsTitle => 'Najważniejsze wymagania';

  @override
  String get speciesPurchaseTipsTitle => 'Przed zakupem';

  @override
  String get speciesMinimumGroupLabel => 'Zalecana grupa';

  @override
  String speciesMinimumGroupValue(int count) {
    return 'od $count szt.';
  }

  @override
  String speciesPurchaseTipGroup(int count) {
    return 'Kup gatunek od razu w grupie co najmniej $count szt. — pojedyncze osobniki mogą być zestresowane.';
  }

  @override
  String get speciesPurchaseTipQuarantine =>
      'Zaplanuj kwarantannę i obserwację przed połączeniem nowego gatunku z istniejącą obsadą.';

  @override
  String get speciesPurchaseTipMeasurements =>
      'Przed zakupem potwierdź aktualną temperaturę, pH i GH oraz stabilność zbiornika.';

  @override
  String get speciesPurchaseTipPlants =>
      'Sprawdź miejsce, światło, wysokość docelową i sposób sadzenia rośliny.';

  @override
  String get speciesStockReady =>
      'Sprawdzono litraż, parametry i rozpoznaną obsadę.';

  @override
  String get compatibilityFilterEmpty =>
      'Brak gatunków bez wykrytych konfliktów dla tego wyszukiwania.';

  @override
  String get waterAssessmentCritical => 'Krytyczny';

  @override
  String get waterAssessmentWarning => 'Uwaga';

  @override
  String get waterAssessmentOutsideOptimum => 'Poza optimum';

  @override
  String get waterAssessmentNormal => 'W normie';

  @override
  String get waterTestsSyncFailed =>
      'Nie udało się zsynchronizować historii pomiarów wody. Sprawdź połączenie i logowanie.';

  @override
  String get waterAssessmentCriticalNo3 =>
      'Krytyczny poziom NO3. Zalecana podmiana 30% wody.';

  @override
  String get waterAssessmentPhOutsideSafeRange =>
      'pH poza bezpiecznym zakresem 6,0-8,0.';

  @override
  String get waterAssessmentHighNo3 =>
      'Wysoki poziom NO3. Zalecana podmiana 30% wody.';

  @override
  String get waterAssessmentLowPo4 => 'Niski PO4 zwiększa ryzyko zielenic.';

  @override
  String get waterAssessmentHighPo4 =>
      'Wysoki PO4 zwiększa ryzyko krasnorostów.';

  @override
  String waterAssessmentOutsideMeasurementRange(String parameter) {
    return '$parameter poza zakresem pomiarowym.';
  }

  @override
  String waterAssessmentOutsideOptimalRange(
    String parameter,
    num min,
    num max,
    String unit,
  ) {
    return '$parameter poza optimum $min-$max$unit.';
  }

  @override
  String get waterAssessmentWithinOptimalRange =>
      'Parametr znajduje się w optymalnym zakresie.';

  @override
  String get waterAssessmentRedfieldRatio =>
      'Stosunek NO3:PO4 poza sugerowanym zakresem 10:1-16:1.';

  @override
  String get diagnosticCyanobacteriaRiskTitle => 'Ryzyko sinic';

  @override
  String get diagnosticCyanobacteriaRiskMessage =>
      'Bardzo niski NO3 przy obecnym PO4 może sprzyjać sinicom.';

  @override
  String get diagnosticGreenAlgaeRiskTitle => 'Ryzyko zielenic';

  @override
  String get diagnosticGreenAlgaeRiskMessage =>
      'Niski PO4 przy wyższym NO3 może sprzyjać zielenicom.';

  @override
  String get diagnosticDangerousCo2Title => 'Niebezpieczny poziom CO2';

  @override
  String get diagnosticDangerousCo2Message =>
      'CO2 powyżej 30 ppm może powodować przyduchę ryb.';

  @override
  String get diagnosticLowCo2Title => 'Niestabilne lub niskie CO2';

  @override
  String get diagnosticLowCo2Message =>
      'Niski poziom CO2 może osłabiać rośliny i sprzyjać krasnorostom.';

  @override
  String get diagnosticRedAlgaeRiskTitle => 'Ryzyko krasnorostów';

  @override
  String get diagnosticRedAlgaeRiskMessage =>
      'Wahania pH/CO2 osłabiają rośliny i sprzyjają krasnorostom.';

  @override
  String get diagnosticExcessiveLightingTitle => 'Długi czas świecenia';

  @override
  String get diagnosticExcessiveLightingMessage =>
      'Ponad 9 godzin światła może wzmacniać presję glonów.';

  @override
  String get diagnosticStableParametersTitle => 'Parametry wyglądają stabilnie';

  @override
  String get diagnosticStableParametersMessage =>
      'Nie znaleziono typowych sygnałów nierównowagi.';

  @override
  String get diagnosticActionStabilizeNo3 =>
      'Przywróć mierzalny, stabilny poziom NO3 bez gwałtownego nawożenia.';

  @override
  String get diagnosticActionSupplementPo4 =>
      'Sprawdź i uzupełniaj PO4 stopniowo, kontrolując NO3.';

  @override
  String get diagnosticActionReduceCo2AndIncreaseSurfaceMovement =>
      'Natychmiast ogranicz CO2 i zwiększ ruch tafli wody.';

  @override
  String get diagnosticActionStabilizeCo2 =>
      'Ustabilizuj podawanie CO2 i obserwuj reakcję roślin przez kilka dni.';

  @override
  String get diagnosticActionStabilizeCo2AndCirculation =>
      'Utrzymuj stałe CO2 oraz popraw cyrkulację w całym zbiorniku.';

  @override
  String get diagnosticActionReduceLighting =>
      'Na czas stabilizacji skróć świecenie do 6-8 godzin.';

  @override
  String get diagnosticActionContinueRegularTesting =>
      'Kontynuuj regularne pomiary i utrzymuj stały harmonogram podmian.';

  @override
  String get diagnosticActionMaintainRedfieldRatio =>
      'Utrzymuj NO3:PO4 w stabilnym zakresie około 10-20:1.';

  @override
  String get diagnosticRedfieldRatioNoData => 'Stosunek NO3:PO4: brak danych';

  @override
  String diagnosticRedfieldRatio(String ratio) {
    return 'Stosunek NO3:PO4: $ratio:1';
  }

  @override
  String get diagnosticActionPlanTitle => 'Plan działania';

  @override
  String get lastSyncLabel => 'Ostatnia synchronizacja:';

  @override
  String get lastSyncNone => 'brak zapisanych danych';

  @override
  String get done => 'Gotowe';

  @override
  String get editAction => 'Edytuj';

  @override
  String get deleteAction => 'Usuń';

  @override
  String get referralTitle => 'Program poleceń';

  @override
  String get referralHeroTitle =>
      'Polecaj Akwarysta PRO i zyskaj darmowy dostęp!';

  @override
  String get referralHeroDescription =>
      'Zyskaj 1 miesiąc PRO za każde 3 zaproszone osoby. Twoi znajomi otrzymają 50% zniżki na pierwszy rok.';

  @override
  String get referralCodeSection => 'Twój kod';

  @override
  String get copyCode => 'Kopiuj';

  @override
  String get shareLink => 'Udostępnij';

  @override
  String get codeCopied => 'Kod został skopiowany do schowka!';

  @override
  String referralProgress(int count) {
    return '$count / 3 zaliczonych poleceń';
  }

  @override
  String get invitedUsers => 'Zaproszone osoby';

  @override
  String get noReferrals => 'Nie masz jeszcze żadnych poleceń.';

  @override
  String get referralAccepted => 'Rejestracja zaakceptowana';

  @override
  String get activePro => 'Aktywne PRO';

  @override
  String get referralCompleted => 'Polecenie zaliczone';

  @override
  String get awaitingProActivation => 'Oczekuje na aktywację PRO';

  @override
  String get referralGoalReached =>
      'Cel osiągnięty! Twój darmowy miesiąc PRO jest gotowy.';

  @override
  String get referralProgressHint =>
      'Każde aktywne polecenie przybliża Cię do darmowego miesiąca PRO.';

  @override
  String get referralLoadErrorTitle => 'Nie udało się załadować programu';

  @override
  String get connectionRetry => 'Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get retry => 'Spróbuj ponownie';

  @override
  String get refreshReferrals => 'Odśwież polecenia';

  @override
  String referralShareText(String code) {
    return 'Dołącz do mnie w Akwarysta PRO i zgarnij 50% zniżki na pierwszy rok! Użyj mojego kodu: $code';
  }

  @override
  String get referralCodeTooShort => 'Kod jest za krótki.';

  @override
  String get referralInvalidCode => 'Nie znaleziono takiego kodu polecającego.';

  @override
  String get referralSelfReferral =>
      'Nie możesz użyć własnego kodu polecającego.';

  @override
  String get referralDeviceUsed =>
      'Ten kod został już wykorzystany na tym urządzeniu.';

  @override
  String get referralAlreadyReferred =>
      'To konto ma już przypisany kod polecający.';

  @override
  String get referralEmailUnverified =>
      'Potwierdź adres e-mail, aby zaliczyć polecenie.';

  @override
  String get referralOperationUnavailable =>
      'Nie można teraz wykonać tej operacji.';

  @override
  String get referralUnauthenticated => 'Sesja wygasła. Zaloguj się ponownie.';

  @override
  String get referralUnavailable =>
      'Program poleceń jest chwilowo niedostępny. Spróbuj ponownie.';

  @override
  String get referralInternal =>
      'Nie udało się przygotować kodu. Spróbuj ponownie.';

  @override
  String get referralGenericError =>
      'Nie udało się wykonać operacji programu poleceń.';

  @override
  String get helpCenterTitle => 'Centrum pomocy';

  @override
  String get helpHeroTitle => 'Jesteśmy tu, żeby pomóc';

  @override
  String get helpHeroDescription =>
      'Opisz problem, a zespół Akwarysta PRO wróci do Ciebie z odpowiedzią.';

  @override
  String get createTicket => 'Utwórz nowe zgłoszenie';

  @override
  String myTicketsCount(int count) {
    return 'Moje zgłoszenia ($count)';
  }

  @override
  String get quickAnswers => 'Szybkie odpowiedzi';

  @override
  String get faqAiTitle => 'Co potrafi skaner AI i jakie ma limity?';

  @override
  String faqAiAnswer(int scans, int days, int entries) {
    return 'Przed wysłaniem zdjęcia wybierasz cel skanu: identyfikację gatunku, diagnostykę problemów (np. niedobory, glony, gubienie liści) albo oba naraz. W planie Free przysługuje $scans skan na $days dni, a historia pokazuje pełne karty $entries najnowszych skanów. Starsze skany nie są blokowane ani usuwane — otworzysz je z listy w historii. PRO znosi limit skanów i dodaje pełną historię z porównaniem w czasie.';
  }

  @override
  String get faqNo3Title => 'Co zrobić, gdy azotany (NO3) są za wysokie?';

  @override
  String get faqNo3Answer =>
      'Wykonaj częściową podmianę wody, ogranicz przekarmianie i sprawdź filtrację biologiczną. Powtarzaj pomiary po podmianie, zamiast obniżać NO3 gwałtownie.';

  @override
  String get faqRemindersTitle => 'Jak działają przypomnienia i powiadomienia?';

  @override
  String get faqRemindersAnswer =>
      'Przypomnienia o podmianie wody, nawożeniu i zadaniach z dziennika są planowane lokalnie na urządzeniu — wystarczy zgoda systemu na powiadomienia. Harmonogram podmian i nawożenia ustawisz osobno dla każdego zbiornika. W Ustawieniach powiadomień znajdziesz też osobny przełącznik „Przypomnienie po dłuższej przerwie” — możesz go w każdej chwili wyłączyć.';

  @override
  String get faqTransferTitle => 'Jak przenieść dane na nowe urządzenie?';

  @override
  String get faqTransferAnswer =>
      'Zaloguj się na nowym urządzeniu tym samym kontem. Dane zapisane w chmurze zostaną zsynchronizowane po chwili.';

  @override
  String get faqSubscriptionTitle => 'Jak zarządzać subskrypcją PRO?';

  @override
  String get faqSubscriptionAnswer =>
      'Subskrypcję PRO anulujesz lub zmienisz w Google Play (Płatności i subskrypcje → Subskrypcje). Aplikacja nie wyświetla reklam ani w planie Free, ani w PRO. Po powrocie do planu Free Twoje dane zostają: zbiorniki, nawozy, skany i wpisy nadal możesz przeglądać, edytować i archiwizować — limity dotyczą tylko dodawania nowych pozycji.';

  @override
  String get faqMultipleAquariumsTitle => 'Ile akwariów mogę prowadzić?';

  @override
  String faqMultipleAquariumsAnswer(int limit) {
    return 'Plan Free obejmuje $limit zbiornik, PRO nie ogranicza ich liczby. Aktywne akwarium przełączasz w zarządzaniu akwariami. Jeśli masz więcej zbiorników niż pozwala plan Free (np. po zakończeniu PRO), wszystkie pozostają dostępne do podglądu, edycji i archiwizacji.';
  }

  @override
  String get newTicketTitle => 'Nowe zgłoszenie';

  @override
  String get ticketCategory => 'Kategoria';

  @override
  String get adminDashboardTitle => 'Panel administratora';

  @override
  String get adminDashboardSubtitle =>
      'Zarządzaj użytkownikami, zgłoszeniami i subskrypcjami';

  @override
  String get adminStatsTab => 'Statystyki';

  @override
  String get adminTicketsTab => 'Zgłoszenia';

  @override
  String get adminUsersTab => 'Użytkownicy';

  @override
  String get adminPartnersTab => 'Partnerzy';

  @override
  String get adminSubscriptionsTab => 'Subskrypcje';

  @override
  String get adminSortUsers => 'Sortuj użytkowników';

  @override
  String get adminSortLastActive => 'Ostatnio aktywni';

  @override
  String get adminSortNewest => 'Ostatnio zarejestrowani';

  @override
  String get adminSortAlphabetical => 'Alfabetycznie (A–Z)';

  @override
  String get adminAccessDenied => 'Wymagany dostęp administratora.';

  @override
  String get adminLoading => 'Wczytywanie danych administratora...';

  @override
  String adminLoadError(String error) {
    return 'Nie udało się wczytać danych administratora: $error';
  }

  @override
  String get adminRetry => 'Spróbuj ponownie';

  @override
  String get adminTotalUsers => 'Zarejestrowani użytkownicy';

  @override
  String get adminActivePro => 'Aktywne PRO';

  @override
  String get adminMonthlyPlans => 'Plany miesięczne';

  @override
  String get adminYearlyPlans => 'Plany roczne';

  @override
  String get adminLifetimePlans => 'Plany na stałe';

  @override
  String get adminProConversion => 'Konwersja PRO';

  @override
  String get adminManualGrants => 'Ręczne nadania';

  @override
  String get adminTotalTickets => 'Wszystkie zgłoszenia';

  @override
  String get adminOpenTickets => 'Otwarte zgłoszenia';

  @override
  String get adminSuccessfulReferrals => 'Pomyślne polecenia';

  @override
  String get adminFilterAll => 'Wszystkie';

  @override
  String get adminFilterOpen => 'Otwarte';

  @override
  String get adminFilterInProgress => 'W trakcie';

  @override
  String get adminFilterResolved => 'Rozwiązane';

  @override
  String get adminFilterClosed => 'Zamknięte';

  @override
  String get adminTicketNoReply => 'Bez odpowiedzi';

  @override
  String get adminTicketReplied => 'Odpowiedziano';

  @override
  String get adminTicketReplyRead => 'Odpowiedź odczytana';

  @override
  String get adminDeleteTicket => 'Usuń zgłoszenie';

  @override
  String get adminDeleteTicketTitle => 'Usunąć zgłoszenie?';

  @override
  String adminDeleteTicketBody(String subject) {
    return 'Zgłoszenie „$subject” zostanie trwale usunięte, także z listy użytkownika. Tej operacji nie można cofnąć.';
  }

  @override
  String get adminDeleteTicketConfirm => 'Usuń';

  @override
  String get adminTicketDeleted => 'Zgłoszenie zostało usunięte.';

  @override
  String adminTicketDeleteError(String error) {
    return 'Nie udało się usunąć zgłoszenia: $error';
  }

  @override
  String get adminNoTickets => 'Brak zgłoszeń do wyświetlenia.';

  @override
  String get adminStatusOpen => 'Otwarte';

  @override
  String get adminStatusInProgress => 'W trakcie';

  @override
  String get adminStatusResolved => 'Rozwiązane';

  @override
  String get adminStatusClosed => 'Zamknięte';

  @override
  String get adminTicketDetails => 'Szczegóły zgłoszenia';

  @override
  String get adminTicketDescription => 'Treść zgłoszenia';

  @override
  String get adminTicketEmail => 'E-mail zgłaszającego';

  @override
  String get adminTicketCategory => 'Kategoria';

  @override
  String adminTicketCreated(String date) {
    return 'Utworzono: $date';
  }

  @override
  String get adminTicketAttachment => 'Załącznik';

  @override
  String get adminSupportReply => 'Odpowiedź wsparcia';

  @override
  String get adminSaveTicket => 'Zapisz zgłoszenie';

  @override
  String get adminTicketSaved => 'Zgłoszenie zostało zaktualizowane.';

  @override
  String get adminSearchUsers => 'Szukaj po imieniu lub e-mailu';

  @override
  String get adminNoUsers => 'Nie znaleziono użytkowników.';

  @override
  String get adminFreePlan => 'Darmowe';

  @override
  String get adminProPlan => 'PRO';

  @override
  String adminReferralsCount(int count) {
    return '$count pomyślnych poleceń';
  }

  @override
  String get adminUserDetails => 'Szczegóły użytkownika';

  @override
  String get adminUserEmail => 'E-mail';

  @override
  String get adminSubscriptionPlan => 'Plan subskrypcji';

  @override
  String adminExpiryDate(String date) {
    return 'Wygasa: $date';
  }

  @override
  String get adminNoExpiry => 'Bezterminowo';

  @override
  String adminSubscriptionsAll(int count) {
    return 'Wszystkie ($count)';
  }

  @override
  String adminSubscriptionsMonthly(int active, int count) {
    return 'Miesięczne · $active/$count';
  }

  @override
  String adminSubscriptionsYearly(int active, int count) {
    return 'Roczne · $active/$count';
  }

  @override
  String adminSubscriptionsExpiring(int count) {
    return 'Wygasa w 7 dni ($count)';
  }

  @override
  String adminSubscriptionsCanceled(int count) {
    return 'Anulowane ($count)';
  }

  @override
  String get adminExpiringSoon => 'Wygasa wkrótce';

  @override
  String adminCanceledActiveUntil(String date) {
    return 'Anulowana · ważna do $date';
  }

  @override
  String adminTimeRemainingDays(int days, int hours) {
    return 'Pozostało: $days dni, $hours godz.';
  }

  @override
  String adminTimeRemainingHours(int hours, int minutes) {
    return 'Pozostało: $hours godz., $minutes min';
  }

  @override
  String get adminNoSubscriptions => 'Brak zakupionych planów do wyświetlenia.';

  @override
  String get adminExpires => 'Ważne do';

  @override
  String get adminOrderId => 'ID zamówienia';

  @override
  String get adminCopyOrderId => 'Kopiuj ID zamówienia';

  @override
  String get adminOrderIdCopied => 'ID zamówienia skopiowano.';

  @override
  String get adminSubscriptionPaymentTitle => 'Subskrypcja i płatność';

  @override
  String get adminPurchasedAt => 'Kiedy kupił subskrypcję';

  @override
  String get adminValidUntil => 'Ważność subskrypcji';

  @override
  String get adminLastVerified => 'Ostatnia weryfikacja';

  @override
  String get adminNoGooglePlayPurchase => 'Brak zakupu w Google Play';

  @override
  String get adminPaymentGooglePlay => 'Płatność zweryfikowana';

  @override
  String get adminPaymentTrial => 'Okres próbny';

  @override
  String get adminPaymentGranted => 'Nadane ręcznie / polecenie';

  @override
  String get adminPaymentExpired => 'Wygasła / nieopłacona';

  @override
  String get adminPaymentUnsynced => 'Aktywna (brak synchronizacji ze sklepem)';

  @override
  String get adminPlanMonthly => 'Miesięczny';

  @override
  String get adminPlanYearly => 'Roczny';

  @override
  String get adminGrantPro => 'Nadaj PRO';

  @override
  String get adminRevokePro => 'Odbierz PRO';

  @override
  String get adminGrantProTitle => 'Przyznaj dostęp PRO';

  @override
  String get adminGrantDuration => 'Wybierz czas dostępu';

  @override
  String get adminDuration7Days => '7 dni';

  @override
  String get adminDuration1Day => '1 dzień (24 godziny)';

  @override
  String get adminDuration14Days => '14 dni';

  @override
  String get adminDuration1Month => '1 miesiąc';

  @override
  String get adminDuration1Year => '1 rok';

  @override
  String get adminDurationIndefinite => 'Bezterminowo';

  @override
  String get adminGrantSuccess => 'Dostęp PRO został przyznany.';

  @override
  String get adminRevokeSuccess => 'Dostęp PRO został odebrany.';

  @override
  String get adminInvitedUsers => 'Zaproszone osoby';

  @override
  String get adminNoInvitedUsers => 'Brak zaproszonych osób.';

  @override
  String get adminReferralPending => 'Oczekujące';

  @override
  String get adminReferralCompleted => 'Zakończone';

  @override
  String get adminNameUnavailable => 'Brak nazwy';

  @override
  String get adminConfirmRevokeTitle => 'Odebrać dostęp PRO?';

  @override
  String get adminConfirmRevokeBody =>
      'Użytkownik natychmiast utraci dostęp PRO.';

  @override
  String get adminConfirm => 'Potwierdź';

  @override
  String get adminCancel => 'Anuluj';

  @override
  String get adminAddPartner => 'Dodaj partnera';

  @override
  String get adminEditPartner => 'Edytuj partnera';

  @override
  String get adminNoPartners =>
      'Nie ma jeszcze partnerów. Dodaj pierwszy wpis.';

  @override
  String get adminPartnerVisibility => 'Widoczny dla użytkowników';

  @override
  String get adminPartnerVisibilityHint =>
      'Ukryci partnerzy pozostają dostępni w panelu administratora.';

  @override
  String get adminPartnerVisibilitySaved => 'Zapisano widoczność partnera.';

  @override
  String get adminPartnerName => 'Nazwa';

  @override
  String get adminPartnerCategory => 'Kategoria';

  @override
  String get adminPartnerSubtitle => 'Krótki podtytuł (opcjonalnie)';

  @override
  String get adminPartnerDescription => 'Opis';

  @override
  String get adminPartnerUrl => 'Adres URL';

  @override
  String get adminPartnerPromoCode => 'Kod rabatowy (opcjonalnie)';

  @override
  String get adminPartnerPromoText => 'Tekst promocji (opcjonalnie)';

  @override
  String get adminPartnerTip => 'Porada partnera (opcjonalnie)';

  @override
  String get adminPartnerOrderLabel => 'Kolejność';

  @override
  String adminPartnerOrder(int order) {
    return 'Kolejność: $order';
  }

  @override
  String get adminPartnerRequired => 'To pole jest wymagane.';

  @override
  String get adminPartnerInvalidUrl =>
      'Wpisz poprawny adres zaczynający się od http:// lub https://.';

  @override
  String get adminPartnerOrderInvalid => 'Wpisz prawidłową liczbę całkowitą.';

  @override
  String get adminRegisteredAt => 'Data rejestracji';

  @override
  String get adminLastActiveAt => 'Ostatnia aktywność';

  @override
  String get adminNoData => 'Brak danych';

  @override
  String get adminSendPasswordReset => 'Wyślij link do resetu hasła';

  @override
  String get adminPasswordResetSent => 'Link do resetu hasła został wysłany.';

  @override
  String get adminPasswordResetGoogleOnly =>
      'To konto korzysta z logowania Google i nie ma hasła do zresetowania.';

  @override
  String get adminDeleteAccount => 'Usuń konto';

  @override
  String get adminDeleteAccountTitle => 'Nieodwracalne usunięcie konta';

  @override
  String get adminDeleteAccountBody =>
      'Usunięcie obejmie konto logowania, dane użytkownika, pliki i powiązane dokumenty. Tej operacji nie można cofnąć.';

  @override
  String get adminDeleteAccountSecondTitle =>
      'Czy na pewno usunąć użytkownika?';

  @override
  String adminDeleteAccountSecondBody(String email) {
    return 'Potwierdź ponownie usunięcie konta $email.';
  }

  @override
  String get adminDeleteAccountSuccess => 'Konto użytkownika zostało usunięte.';

  @override
  String get adminEmailUnavailable => 'Brak adresu e-mail dla tego konta.';

  @override
  String get adminAccountProvidersLoadError =>
      'Nie udało się sprawdzić metody logowania użytkownika.';

  @override
  String get journalEntryDetails => 'Szczegóły wpisu';

  @override
  String get journalEntryDate => 'Data wpisu';

  @override
  String get journalEntryParameters => 'Powiązane parametry';

  @override
  String get journalEditEntry => 'Edytuj wpis';

  @override
  String get journalEntryUpdated => 'Wpis został zaktualizowany.';

  @override
  String get journalDeleteEntryTitle => 'Usunąć wpis?';

  @override
  String journalDeleteEntryBody(String title) {
    return 'Wpis „$title” zostanie trwale usunięty.';
  }

  @override
  String get journalEntryDeleted => 'Wpis został usunięty.';

  @override
  String get journalEntryDeleteError => 'Nie udało się usunąć wpisu.';

  @override
  String get journalEntryUpdateError => 'Nie udało się zaktualizować wpisu.';

  @override
  String get ticketBugCategory => '🐛 Zgłoś błąd w aplikacji';

  @override
  String get ticketFeatureCategory => '💡 Propozycja funkcji / pomysł';

  @override
  String get ticketSubscriptionCategory =>
      '💳 Problem z płatnością / subskrypcją PRO';

  @override
  String get ticketBusinessCategory => '🤝 Współpraca / kontakt biznesowy';

  @override
  String get ticketOtherCategory => '❓ Inne zapytanie';

  @override
  String get ticketSubject => 'Tytuł';

  @override
  String get ticketSubjectHint => 'Krótko opisz problem';

  @override
  String get ticketDescription => 'Szczegółowy opis';

  @override
  String get ticketDescriptionHint =>
      'Co się wydarzyło? Jak można odtworzyć problem?';

  @override
  String get ticketDescriptionMin => 'Opis musi mieć co najmniej 15 znaków.';

  @override
  String get ticketSubjectRequired => 'Wpisz tytuł zgłoszenia.';

  @override
  String get ticketAuthRequired => 'Zaloguj się, aby wysłać zgłoszenie.';

  @override
  String get ticketPermissionError =>
      'Brak uprawnień do zgłoszeń. Zaloguj się ponownie.';

  @override
  String get ticketOfflineError =>
      'Brak połączenia z internetem. Sprawdź sieć i spróbuj ponownie.';

  @override
  String get ticketIndexError =>
      'Nie można pobrać zgłoszeń. Baza danych wymaga indeksu Firestore.';

  @override
  String get ticketGenericError =>
      'Nie udało się wykonać operacji. Spróbuj ponownie.';

  @override
  String get attachImage => 'Załącz zdjęcie / zrzut ekranu';

  @override
  String changeAttachment(String name) {
    return 'Zmień załącznik: $name';
  }

  @override
  String get removeAttachment => 'Usuń załącznik';

  @override
  String get sendingTicket => 'Wysyłanie...';

  @override
  String get sendTicket => 'Wyślij zgłoszenie';

  @override
  String get ticketSent => 'Zgłoszenie zostało wysłane.';

  @override
  String ticketPhotoReadError(String error) {
    return 'Nie udało się odczytać zdjęcia: $error';
  }

  @override
  String get myTicketsTitle => 'Moje zgłoszenia';

  @override
  String get noTickets => 'Nie masz jeszcze żadnych zgłoszeń.';

  @override
  String get ticketDetails => 'Szczegóły zgłoszenia';

  @override
  String get ticketSupportReply => 'Odpowiedź od wsparcia';

  @override
  String ticketCreatedAt(String date) {
    return 'Utworzono: $date';
  }

  @override
  String get ticketDescriptionSection => 'Opis zgłoszenia';

  @override
  String get ticketTechnicalInfo => 'Informacje techniczne';

  @override
  String get ticketAttachmentError => 'Nie udało się wyświetlić załącznika.';

  @override
  String get ticketStatusOpen => 'Otwarte';

  @override
  String get ticketStatusInProgress => 'W trakcie';

  @override
  String get ticketStatusResolved => 'Rozwiązane';

  @override
  String get ticketStatusClosed => 'Zamknięte';

  @override
  String get categoryShrimp => 'Krewetki';

  @override
  String get categorySnails => 'Ślimaki';

  @override
  String get categoryCrabs => 'Kraby';

  @override
  String get categoryCorals => 'Korale';

  @override
  String get feedingNotes => 'Karmienie';

  @override
  String get behaviorNotes => 'Zachowanie';

  @override
  String get careNotes => 'Wymagania pielęgnacyjne';

  @override
  String get compatibilityNotChecked => 'Niepełna ocena';

  @override
  String livestockUnverifiedSpecies(int count) {
    return 'Nie oceniono $count pozycji spoza katalogu. Sprawdź ich wymagania ręcznie.';
  }

  @override
  String get categoryOther => 'Inne';

  @override
  String get categoryFauna => 'Fauna';

  @override
  String get categoryFlora => 'Flora';

  @override
  String get speciesCategoryLabel => 'Gatunki';

  @override
  String get category => 'Kategoria';

  @override
  String livestockCount(int count) {
    return 'Liczba: $count';
  }

  @override
  String get plantPositionForeground => 'I plan';

  @override
  String get plantPositionMidground => 'II plan';

  @override
  String get plantPositionBackground => 'III plan';

  @override
  String get plantPositionEpiphyte => 'Epifit';

  @override
  String get plantPositionFloating => 'Pływająca';

  @override
  String get plantPositionFieldLabel => 'Pozycja rośliny';

  @override
  String get journalCategoryObservation => 'Obserwacja';

  @override
  String get journalCategoryFishHealth => 'Zdrowie ryb';

  @override
  String get journalCategoryPlantGrowth => 'Wzrost roślin';

  @override
  String get journalCategoryAlgae => 'Glony';

  @override
  String get journalCategoryEquipment => 'Sprzęt / inwestycje';

  @override
  String get aquariumsSectionTitle => 'Moje akwaria';

  @override
  String get cloudSyncSubtitle => 'Dane synchronizowane w chmurze';

  @override
  String get addAquariumTooltip => 'Dodaj akwarium';

  @override
  String get aquariumAddedMessage => 'Akwarium zostało dodane.';

  @override
  String get aquariumUpdatedMessage => 'Akwarium zostało zapisane.';

  @override
  String get deleteAquariumTitle => 'Usunąć akwarium?';

  @override
  String deleteAquariumPrompt(String name) {
    return 'Akwarium „$name” i wszystkie jego pomiary zostaną usunięte.';
  }

  @override
  String get aquariumDeletedMessage => 'Akwarium zostało usunięte.';

  @override
  String get aquariumLoadError =>
      'Nie udało się wczytać akwariów. Spróbuj ponownie.';

  @override
  String aquariumPickerLoadError(String error) {
    return 'Nie udało się wczytać akwariów: $error';
  }

  @override
  String aquariumEstablishedOn(String date) {
    return 'Założone $date';
  }

  @override
  String get addAquariumTitle => 'Dodaj akwarium';

  @override
  String get aquariumNameLabel => 'Nazwa akwarium';

  @override
  String get aquariumNameRequired => 'Podaj nazwę akwarium.';

  @override
  String get aquariumCapacityLabel => 'Pojemność';

  @override
  String get aquariumCapacityInvalid => 'Podaj pojemność większą od zera.';

  @override
  String get aquariumTypeLabel => 'Typ akwarium';

  @override
  String get aquariumSetupDateLabel => 'Data założenia';

  @override
  String get aquariumOptionsTooltip => 'Opcje akwarium';

  @override
  String get noAquariumsAdded => 'Brak dodanych akwariów';

  @override
  String get addFirstAquariumAction => 'Dodaj pierwsze akwarium';

  @override
  String get aquariumDetailsTitle => 'Szczegóły akwarium';

  @override
  String get aquariumDetailsLoadError =>
      'Nie udało się wczytać szczegółów akwarium.';

  @override
  String get noWaterMeasurements => 'Brak pomiarów parametrów wody.';

  @override
  String get reportPdfAction => 'Raport PDF';

  @override
  String get reportPdfMaintenanceAction => 'Raport PDF i plan konserwacji';

  @override
  String get reportProHeadline =>
      'Eksportuj historię parametrów, nawożenia i prac przy zbiorniku do PDF w Akwarysta PRO.';

  @override
  String get reportRangeTitle => 'Raport historii zbiornika';

  @override
  String get reportRangeDescription =>
      'Wybierz okres pomiarów i czynności uwzględnionych w raporcie PDF.';

  @override
  String reportRangeDays(int days) {
    return 'Ostatnie $days dni';
  }

  @override
  String get reportGenerateAction => 'Generuj i udostępnij';

  @override
  String reportGenerationError(String error) {
    return 'Nie udało się wygenerować raportu: $error';
  }

  @override
  String get estimatedWeightLabel => 'Szacowana waga';

  @override
  String get browseSpeciesAtlas => 'Przeglądaj atlas gatunków';

  @override
  String get addCustomSpecies => 'Dodaj własny gatunek';

  @override
  String get speciesNameLabel => 'Nazwa gatunkowa';

  @override
  String get speciesNameRequired => 'Wpisz nazwę gatunku.';

  @override
  String get latinNameOptionalLabel => 'Nazwa łacińska (opcjonalnie)';

  @override
  String get speciesCountLabel => 'Liczba sztuk';

  @override
  String get positiveCountRequired => 'Wpisz liczbę większą od zera.';

  @override
  String get addFirstSpecies => 'Dodaj pierwszy gatunek';

  @override
  String get livestockLoadError => 'Nie udało się wczytać obsady akwarium.';

  @override
  String livestockSyncError(String error) {
    return 'Nie udało się zsynchronizować obsady: $error';
  }

  @override
  String get signInToViewLivestock => 'Zaloguj się, aby zobaczyć obsadę.';

  @override
  String get unknownSpecies => 'Nieznany gatunek';

  @override
  String addedOnDate(String date) {
    return 'Dodano: $date';
  }

  @override
  String get decreaseQuantityTooltip => 'Zmniejsz ilość';

  @override
  String get increaseQuantityTooltip => 'Zwiększ ilość';

  @override
  String get stockHealthTitle => 'Zdrowie i zgodność obsady';

  @override
  String get livestockWarnings => 'Ostrzeżenia';

  @override
  String get livestockCompatible => 'Zgodna';

  @override
  String minimumVolumeForStock(int required, String capacity) {
    return 'Minimalna objętość dla obsady: $required l / $capacity l';
  }

  @override
  String stockCapacityExceeded(int liters) {
    return 'Wymagania obsady przekraczają pojemność akwarium o $liters l.';
  }

  @override
  String noSharedRangeFor(String conflicts) {
    return 'Brak wspólnego zakresu dla: $conflicts';
  }

  @override
  String get calendarTasksTitle => 'Kalendarz zadań';

  @override
  String get addTask => 'Dodaj zadanie';

  @override
  String get newTask => 'Nowe zadanie';

  @override
  String get taskTitleLabel => 'Tytuł';

  @override
  String get descriptionLabel => 'Opis';

  @override
  String get reminderTimeLabel => 'Godzina przypomnienia';

  @override
  String get noteLabel => 'Notatka';

  @override
  String get tagsCommaSeparated => 'Tagi, oddziel przecinkami';

  @override
  String get attachLatestWaterMeasurement => 'Podepnij ostatni pomiar wody';

  @override
  String photosReadyToSave(int count) {
    return '$count zdjęć gotowych do zapisu';
  }

  @override
  String get entryAddedMessage => 'Wpis został dodany.';

  @override
  String get reminderAddedMessage => 'Przypomnienie zostało dodane.';

  @override
  String get addEntryTooltip => 'Dodaj wpis';

  @override
  String get addReminderTooltip => 'Dodaj przypomnienie';

  @override
  String get calendarLoadError =>
      'Nie udało się wczytać kalendarza. Spróbuj ponownie później.';

  @override
  String get journalLoadError => 'Nie udało się wczytać dziennika.';

  @override
  String get noJournalEntries => 'Brak wpisów. Dodaj pierwszą obserwację.';

  @override
  String get compareBeforeAfterTitle => 'Porównywarka przed / po';

  @override
  String get photoCompareMinimumCount =>
      'Dodaj co najmniej dwa zdjęcia do dziennika.';

  @override
  String get photoThen => 'Wtedy';

  @override
  String get photoNow => 'Teraz';

  @override
  String get showPassword => 'Pokaż hasło';

  @override
  String get hidePassword => 'Ukryj hasło';

  @override
  String get back => 'Wróć';

  @override
  String get referralCodeOptional => 'Masz kod polecający? (opcjonalnie)';

  @override
  String get firebaseGenericError => 'Nie udało się połączyć z Firebase.';

  @override
  String get resetPasswordTitle => 'Resetowanie hasła';

  @override
  String get emailAddressLabel => 'Adres e-mail';

  @override
  String get sendResetLinkAction => 'Wyślij link';

  @override
  String get passwordResetSuccess => 'Link do resetu hasła został wysłany.';

  @override
  String get signInToViewPhotos => 'Zaloguj się, aby zobaczyć zdjęcia.';

  @override
  String get photoLoadError => 'Nie udało się wczytać zdjęć.';

  @override
  String get compareFirstLatestPhotos =>
      'Porównaj pierwsze i najnowsze zdjęcie';

  @override
  String get unlimitedPhotoJournal => 'Nielimitowany dziennik zdjęć';

  @override
  String get photoSavedMessage => 'Zdjęcie zostało zapisane.';

  @override
  String get photoCaptionTitle => 'Opis zdjęcia';

  @override
  String get optionalPhotoDescription => 'Opcjonalny opis';

  @override
  String get mainPhoto => 'Zdjęcie główne';

  @override
  String get setAsAquariumCover => 'Ustaw jako okładkę akwarium';

  @override
  String get twoPhotosRequired => 'Potrzebujesz co najmniej dwóch zdjęć.';

  @override
  String get compareProgressTitle => 'Porównaj postęp';

  @override
  String get maintenanceScheduleTitle => 'Harmonogram pielęgnacji';

  @override
  String get maintenanceLoadError => 'Nie udało się wczytać harmonogramu.';

  @override
  String get maintenanceEmpty => 'Nie dodano jeszcze zadań pielęgnacyjnych.';

  @override
  String maintenanceTaskAddedError(String error) {
    return 'Nie udało się dodać zadania: $error';
  }

  @override
  String maintenanceTaskUpdateError(String error) {
    return 'Nie udało się zaktualizować zadania: $error';
  }

  @override
  String maintenanceTaskCompleted(String title) {
    return 'Wykonano: $title';
  }

  @override
  String get editTaskTooltip => 'Edytuj zadanie';

  @override
  String get performTask => 'Wykonaj';

  @override
  String get taskOverdue => 'Po terminie!';

  @override
  String taskDueInDays(int days) {
    return 'Za $days dni';
  }

  @override
  String get maintenanceTaskTypeLabel => 'Rodzaj zadania';

  @override
  String get maintenanceLastPerformed => 'Ostatnio wykonano';

  @override
  String get maintenanceTaskFeeding => 'Karmienie';

  @override
  String get maintenanceTaskWaterChange => 'Podmiana wody';

  @override
  String get maintenanceTaskFilterCleaning => 'Czyszczenie filtra';

  @override
  String get maintenanceTaskPlantTrimming => 'Przycinanie roślin';

  @override
  String get maintenanceTaskFertilizing => 'Nawożenie';

  @override
  String get maintenanceTaskQuickCheck => 'Szybka kontrola';

  @override
  String get maintenanceTaskCustom => 'Inne zadanie';

  @override
  String get editMaintenanceTask => 'Edytuj zadanie';

  @override
  String get addMaintenanceTask => 'Dodaj zadanie pielęgnacyjne';

  @override
  String get fertilizerDoseInstructions =>
      'Podaj pojemność akwarium i wybierz rodzaj nawozu.';

  @override
  String get fertilizerVolumeExample => 'np. 100';

  @override
  String get litersUnit => 'litrów';

  @override
  String get fertilizerTypeLabel => 'Rodzaj nawozu';

  @override
  String get fertilizerMicro => 'Nawóz Mikro';

  @override
  String get fertilizerMacroNpk => 'Nawóz Makro (NPK)';

  @override
  String get fertilizerPotassium => 'Potas (K)';

  @override
  String get calculateDoseAction => 'Oblicz dawkę';

  @override
  String get enterAquariumVolume => 'Wpisz pojemność akwarium.';

  @override
  String get enterPositiveNumber => 'Wpisz liczbę większą od zera.';

  @override
  String get calculatorInvalidValues =>
      'Sprawdź wpisane wartości. Wymiary i objętość akwarium muszą być prawidłowe.';

  @override
  String netCapacitySaved(String liters) {
    return 'Zapisano pojemność netto: $liters l';
  }

  @override
  String get ammoniaNonDetectableTarget => 'Cel: poziom niewykrywalny (0 mg/L)';

  @override
  String get nitriteNonDetectableTarget => 'Cel: poziom niewykrywalny (0 mg/L)';

  @override
  String get waterAssessmentNitriteDetected =>
      'Wykryto NO2. Azotyny są szkodliwe dla ryb; sprawdź pomiar i zareaguj szybko.';

  @override
  String get waterAssessmentAmmoniaDetected =>
      'Wykryto NH3/NH4. Nawet niskie stężenie może szkodzić; ryzyko zależy od pH i temperatury.';

  @override
  String get waterAssessmentReferenceOnly => 'Informacja orientacyjna';

  @override
  String get tdsNoUniversalTarget =>
      'TDS nie ma uniwersalnego zakresu — porównuj z potrzebami obsady i wodą źródłową.';

  @override
  String get knowledgeBaseAddAquariumPrompt =>
      'Dodaj akwarium, aby sprawdzić zgodność gatunków.';

  @override
  String get diagnoseWithProTooltip => 'Diagnostyka PRO';

  @override
  String get knowledgeCategoryAlgae => 'Glony';

  @override
  String temperamentLabel(String value) {
    return 'Usposobienie: $value';
  }

  @override
  String get plantRequirementsTitle => 'Wymagania rośliny';

  @override
  String get lightLabel => 'Światło';

  @override
  String get co2Label => 'CO2';

  @override
  String get growthRateLabel => 'Tempo wzrostu';

  @override
  String get positionLabel => 'Pozycja';

  @override
  String get algaeSymptomsTitle => 'Objawy i zwalczanie';

  @override
  String get causesLabel => 'Przyczyny';

  @override
  String get symptomsLabel => 'Objawy';

  @override
  String get controlPlanLabel => 'Plan';

  @override
  String get difficultyAdvanced => 'zaawansowana';

  @override
  String get temperamentShoalingPeaceful => 'łagodny, stadny';

  @override
  String get temperamentShoalingPeacefulFeminine => 'łagodna, stadna';

  @override
  String get daysUnitShort => 'dni';

  @override
  String get weeksUnit => 'tygodnie';

  @override
  String get monthsUnit => 'miesiące';

  @override
  String recurrenceDayUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dni',
      one: 'dzień',
    );
    return '$_temp0';
  }

  @override
  String recurrenceWeekUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tygodni',
      many: 'tygodni',
      few: 'tygodnie',
      one: 'tydzień',
    );
    return '$_temp0';
  }

  @override
  String recurrenceMonthUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'miesięcy',
      many: 'miesięcy',
      few: 'miesiące',
      one: 'miesiąc',
    );
    return '$_temp0';
  }

  @override
  String get intervalUnitLabel => 'Jednostka';

  @override
  String get savedNetCapacityLabel => 'Zapisana pojemność netto';

  @override
  String get useSavedNetCapacity => 'Użyj zapisanej pojemności';

  @override
  String get loadSavedNetCapacity => 'Wczytaj do kalkulatora';

  @override
  String get applyCalculatorVolume => 'Zastosuj w akwarium';

  @override
  String get upcomingSummaryTitle => 'Plan na najbliższy okres';

  @override
  String get oneMonthHorizon => '1 miesiąc';

  @override
  String get twoMonthsHorizon => '2 miesiące';

  @override
  String occurrencesCount(int count) {
    return 'Terminów w okresie: $count';
  }

  @override
  String get noUpcomingTasksInHorizon => 'Brak terminów w wybranym okresie.';

  @override
  String get editTankDetails => 'Uzupełnij dane akwarium';

  @override
  String get temperamentActivePeaceful => 'łagodny, aktywny';

  @override
  String get temperamentTerritorialPeaceful => 'spokojna, terytorialna';

  @override
  String get temperamentTerritorialMale => 'samiec terytorialny';

  @override
  String get lightLow => 'Niskie';

  @override
  String get lightLowMedium => 'Niskie do średniego';

  @override
  String get lightMedium => 'Średnie';

  @override
  String get lightMediumHigh => 'Średnie do wysokiego';

  @override
  String get co2NotRequired => 'Niewymagane';

  @override
  String get co2Optional => 'Opcjonalne';

  @override
  String get co2Recommended => 'Zalecane';

  @override
  String get growthSlow => 'Wolne';

  @override
  String get growthMedium => 'Średnie';

  @override
  String get growthFast => 'Szybkie';

  @override
  String get plantPositionMiddleRoot => 'Środek / korzeń';

  @override
  String get plantPositionMiddleBackground => 'Środek / tył';

  @override
  String get plantPositionMiddle => 'Środek';

  @override
  String get plantPositionBack => 'Tył';

  @override
  String get plantPositionFront => 'Przód';

  @override
  String get plantPositionCarpet => 'Trawnik';

  @override
  String get algaeNameBlackBeard => 'Krasnorosty';

  @override
  String get algaeNameGreen => 'Zielenice';

  @override
  String get algaeNameCyanobacteria => 'Sinice';

  @override
  String get algaeNameDiatoms => 'Okrzemki';

  @override
  String get algaeCauseCo2Fluctuations => 'Wahania CO2';

  @override
  String get algaeCausePoorCirculation => 'Słaba cyrkulacja';

  @override
  String get algaeCauseUnstableFertilization => 'Niestabilne nawożenie';

  @override
  String get algaeCauseExcessLight => 'Nadmiar światła';

  @override
  String get algaeCausePo4Deficiency => 'Niedobór PO4';

  @override
  String get algaeCauseUnstableCo2 => 'Niestabilne CO2';

  @override
  String get algaeCauseNo3Deficiency => 'Brak NO3';

  @override
  String get algaeCauseStagnantWater => 'Zastoiny wody';

  @override
  String get algaeCauseOrganicMatter => 'Nadmiar materii organicznej';

  @override
  String get algaeCauseNewTank => 'Nowy zbiornik';

  @override
  String get algaeCauseSilicates => 'Krzemiany w wodzie';

  @override
  String get algaeCauseImmatureFilter => 'Niedojrzały filtr';

  @override
  String get algaeSymptomBlackTufts =>
      'Czarne lub czerwone kępki na liściach i dekoracjach';

  @override
  String get algaeSymptomGreenFilm =>
      'Zielony nalot na szybach lub punktowe plamy na liściach';

  @override
  String get algaeSymptomCyanobacteriaMat =>
      'Śluzowata niebieskozielona warstwa o charakterystycznym zapachu';

  @override
  String get algaeSymptomBrownDust =>
      'Brązowy pył na szybach, podłożu i dekoracjach';

  @override
  String get algaeActionStabilizeCo2 =>
      'Ustabilizuj podawanie CO2 i popraw cyrkulację.';

  @override
  String get algaeActionRemoveAffected =>
      'Usuń mechanicznie porażone liście i dekoracje.';

  @override
  String get algaeActionReduceLight =>
      'Ogranicz światło do 6–8 godzin i obserwuj zbiornik przez tydzień.';

  @override
  String get algaeActionCleanGlass =>
      'Skróć świecenie i regularnie czyść szyby.';

  @override
  String get algaeActionSupplementPo4 =>
      'Sprawdź PO4 i uzupełniaj je stopniowo.';

  @override
  String get algaeActionAddFastPlants =>
      'Zwiększ masę szybko rosnących roślin.';

  @override
  String get algaeActionRemoveMat =>
      'Usuń matę mechanicznie i wykonaj większą podmianę wody.';

  @override
  String get algaeActionRestoreNo3 =>
      'Przywróć mierzalny poziom NO3 i popraw przepływ.';

  @override
  String get algaeActionReduceFeeding =>
      'Ogranicz światło oraz karmienie do czasu ustabilizowania zbiornika.';

  @override
  String get algaeActionCleanDiatoms =>
      'Usuwaj nalot przy podmianach i utrzymuj regularność prac.';

  @override
  String get algaeActionMatureFilter =>
      'Daj biologii czas na dojrzewanie i nie myj całego wkładu naraz.';

  @override
  String get algaeActionCheckSilicates =>
      'Sprawdź krzemiany w wodzie kranowej, jeśli problem trwa długo.';

  @override
  String get substrateActiveSoil => 'Soil aktywny';

  @override
  String get substrateMineral => 'Podłoże mineralne';

  @override
  String get substrateOther => 'Inne';

  @override
  String get changeAlgaePhoto => 'Zmień zdjęcie glonu';

  @override
  String get analyzingConditions => 'Analizuję warunki...';

  @override
  String get analyzingAlgaeAndParameters =>
      'Analizuję glony i parametry akwarium...';

  @override
  String algaeDiagnosisTitle(String name) {
    return 'Diagnoza glonów: $name';
  }

  @override
  String get actionPlanTitle => 'Plan działania';

  @override
  String get scannerAnalyzingPhoto => 'Analizuję zdjęcie...';

  @override
  String get scannerAnalyzingSpecies => 'Analizuję zdjęcie ryby/rośliny...';

  @override
  String scannerPhotoOpenError(String error) {
    return 'Nie udało się otworzyć zdjęcia: $error';
  }

  @override
  String get scannerAnalysisTimeout =>
      'Analiza trwała zbyt długo. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get scannerLockedTitle => 'Odblokuj inteligentny skaner AI';

  @override
  String get scannerLockedDescription =>
      'PRO analizuje zdrowie ryb, problemy roślin i glony na zdjęciach akwarium oraz proponuje konkretne dalsze kroki.';

  @override
  String get scannerUnlockPro => 'Odblokuj skaner PRO';

  @override
  String get scannerIntro =>
      'Zrób zdjęcie ryby, rośliny lub glonów, aby uzyskać ostrożną ocenę AI i zalecane działania.';

  @override
  String get scannerTakePhoto => 'Zrób zdjęcie';

  @override
  String get scannerChoosePhoto => 'Wybierz z galerii';

  @override
  String get scannerNoPhotoSelected =>
      'Wybierz lub zrób zdjęcie akwarium, aby rozpocząć.';

  @override
  String get scannerSelectingPhoto => 'Wczytuję wybrane zdjęcie...';

  @override
  String get scannerAnalyzeAction => 'Analizuj zdjęcie';

  @override
  String get scannerNewAnalysis => 'Rozpocznij nową analizę';

  @override
  String get scannerLoadingTitle => 'Analizuję obraz i objawy w akwarium...';

  @override
  String get scannerLoadingDescription =>
      'AI sprawdza widoczne oznaki. To może chwilę potrwać.';

  @override
  String get scannerErrorTitle => 'Nie udało się zakończyć analizy';

  @override
  String get scannerTryAgain => 'Spróbuj ponownie';

  @override
  String get scannerCameraPermissionDenied =>
      'Brak dostępu do aparatu. Zezwól na dostęp w ustawieniach urządzenia lub wybierz zdjęcie z galerii.';

  @override
  String get scannerCameraUnavailable =>
      'Aparat jest niedostępny na tym urządzeniu. Wybierz zdjęcie z galerii.';

  @override
  String get scannerPhotoPickerFailure =>
      'Nie udało się wybrać zdjęcia. Sprawdź uprawnienia i spróbuj ponownie.';

  @override
  String get scannerInvalidImage =>
      'Wybrane zdjęcie jest puste lub nie można go odczytać.';

  @override
  String get scannerUnsupportedImage =>
      'Wybierz zdjęcie w formacie JPEG, PNG, WebP lub GIF.';

  @override
  String get scannerAuthenticationRequired =>
      'Twoja sesja wygasła. Zaloguj się ponownie i spróbuj jeszcze raz.';

  @override
  String get scannerProRequired => 'Skaner AI wymaga aktywnego planu PRO.';

  @override
  String get scannerBackendConfiguration =>
      'Usługa AI nie jest obecnie prawidłowo skonfigurowana. Spróbuj ponownie później.';

  @override
  String get scannerDebugDetails => 'Szczegóły diagnostyczne';

  @override
  String get scannerApiKeyMissing =>
      'Skaner AI jest chwilowo niedostępny. Spróbuj ponownie później.';

  @override
  String get scannerApiKeyInvalid =>
      'Usługa AI jest chwilowo niedostępna. Spróbuj ponownie później.';

  @override
  String get scannerNetworkFailure =>
      'Nie udało się połączyć z usługą AI. Sprawdź internet i spróbuj ponownie.';

  @override
  String get scannerServiceBusy =>
      'Usługa AI jest chwilowo zajęta. Spróbuj ponownie za chwilę.';

  @override
  String get scannerServiceUnavailable =>
      'Usługa AI odpowiadała, ale jest chwilowo niedostępna. Spróbuj ponownie za chwilę.';

  @override
  String get scannerInvalidResponse =>
      'Usługa AI zwróciła nieczytelny wynik. Spróbuj zrobić wyraźniejsze zdjęcie.';

  @override
  String get scannerRequestFailure =>
      'Żądanie do AI nie powiodło się. Spróbuj ponownie.';

  @override
  String get scannerUnexpectedFailure =>
      'Wystąpił nieoczekiwany błąd podczas analizy zdjęcia.';

  @override
  String get scannerImageTooLarge =>
      'Zdjęcie jest zbyt duże, aby je wysłać. Zrób je ponownie lub wybierz mniejsze.';

  @override
  String get scannerGalleryPermissionDenied =>
      'Brak dostępu do zdjęć. Zezwól na dostęp w ustawieniach urządzenia lub zrób zdjęcie aparatem.';

  @override
  String get scannerServerError =>
      'Serwer skanera AI zgłosił błąd wewnętrzny podczas przetwarzania zdjęcia. Spróbuj ponownie za chwilę. Jeśli problem się powtarza, przekaż kod błędu pomocy technicznej.';

  @override
  String get scannerOpenSettings => 'Otwórz ustawienia';

  @override
  String scannerErrorCode(String code) {
    return 'Kod błędu: $code';
  }

  @override
  String scannerConfidence(int percent) {
    return 'Pewność: $percent%';
  }

  @override
  String get scannerCategoryFishDisease => 'Możliwy problem zdrowotny ryby';

  @override
  String get scannerCategoryPlantIssue => 'Problem rośliny';

  @override
  String get scannerCategoryAlgae => 'Glony';

  @override
  String get scannerCategoryOther => 'Ogólna obserwacja';

  @override
  String get scannerCareNotice =>
      'Wskazówki AI to wstępna ocena, nie diagnoza weterynaryjna. Przed leczeniem potwierdź objawy i parametry wody.';

  @override
  String get aiCaseSaveToAquarium => 'Zapisz przypadek AI do akwarium';

  @override
  String get aiCaseLoginRequired =>
      'Zaloguj się, aby zapisać przypadek diagnostyczny.';

  @override
  String get aiCaseNoAquarium =>
      'Najpierw dodaj akwarium. Przypadek AI musi być przypisany do konkretnego zbiornika.';

  @override
  String get aiCaseScheduleControl => 'Zaplanuj kontrolę';

  @override
  String get aiCaseScheduleControlHint =>
      'Przypomnienie pojawi się także w harmonogramie akwarium.';

  @override
  String get aiCaseReminderAfter => 'Termin kontroli';

  @override
  String aiCaseReminderDays(int days) {
    return 'za $days dni';
  }

  @override
  String aiCaseReminderTitle(String problem) {
    return 'Kontrola po analizie AI: $problem';
  }

  @override
  String aiCaseReminderBody(String name) {
    return 'Porównaj obecny stan z wcześniejszym skanem akwarium „$name”.';
  }

  @override
  String get aiCaseSaved =>
      'Przypadek AI i zdjęcie zostały zapisane w akwarium.';

  @override
  String get aiCaseSavedPhotoPending =>
      'Przypadek AI został zapisany. Zdjęcie nie wysłało się jeszcze — sprawdź połączenie.';

  @override
  String get aiCaseSavedReminderPending =>
      'Przypadek zapisano, ale nie udało się dodać przypomnienia. Możesz utworzyć je później w harmonogramie.';

  @override
  String aiCaseSaveFailed(String error) {
    return 'Nie udało się zapisać przypadku AI: $error';
  }

  @override
  String get aiCaseHistoryTitle => 'Historia kontroli AI';

  @override
  String get aiCaseHistoryEmpty =>
      'Brak zapisanych przypadków AI dla tego akwarium.';

  @override
  String get aiCaseHistoryLoadError =>
      'Nie udało się wczytać historii AI. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get aiCaseStatusLabel => 'Status przypadku';

  @override
  String get aiCaseStatusObserving => 'W trakcie obserwacji';

  @override
  String get aiCaseStatusImproving => 'Poprawa';

  @override
  String get aiCaseStatusResolved => 'Rozwiązane';

  @override
  String aiCaseNextCheck(String date) {
    return 'Planowana kontrola: $date';
  }

  @override
  String get aiCaseAddFollowUp => 'Dodaj kontrolę';

  @override
  String get aiCaseFollowUpNote => 'Notatka kontrolna';

  @override
  String get aiCaseFollowUps => 'Kolejne kontrole';

  @override
  String get aiCaseFollowUpSaved => 'Kontrola została zapisana.';

  @override
  String get aiCaseFollowUpPhotoPending =>
      'Notatkę zapisano, ale zdjęcia nie udało się wysłać. Sprawdź połączenie.';

  @override
  String get aiCaseBefore => 'Pierwszy skan';

  @override
  String get aiCaseAfter => 'Ostatnia kontrola';

  @override
  String get aiCaseSavedPhoto => 'Zapisane zdjęcie';

  @override
  String get purchaseNotConfigured => 'Plan niedostępny';

  @override
  String get loadingSubscriptionPrices => 'Pobieranie cen…';

  @override
  String get subscriptionStoreUnavailable =>
      'Sklep jest niedostępny. Spróbuj ponownie później.';

  @override
  String get subscriptionPurchasePending =>
      'Oczekiwanie na potwierdzenie zakupu…';

  @override
  String get subscriptionPurchaseCancelled => 'Zakup został anulowany.';

  @override
  String get subscriptionPurchaseFailed =>
      'Zakup nie powiódł się. Spróbuj ponownie.';

  @override
  String get mockAiUnavailable =>
      'Wynik demonstracyjny. Endpoint AI nie jest dostępny.';

  @override
  String recognizedSpecies(String name) {
    return 'Rozpoznano: $name';
  }

  @override
  String get livestockCompatibilityTitle => 'Zgodność z obsadą';

  @override
  String get closeAction => 'Zamknij';

  @override
  String compatibilityIncompatibleTemperatureRanges(
    String first,
    String second,
  ) {
    return '$first i $second nie mają wspólnego zakresu temperatur.';
  }

  @override
  String get journalSearchHint => 'Szukaj wpisów, tagów i obserwacji';

  @override
  String get newJournalEntry => 'Nowy wpis dziennika';

  @override
  String get galleryAction => 'Galeria';

  @override
  String get cameraAction => 'Aparat';

  @override
  String get photoAdded => 'Zdjęcie dodane';

  @override
  String get selectAquariumFirst => 'Najpierw wybierz akwarium.';

  @override
  String get healthy => 'Zdrowe';

  @override
  String get reminderOptionsTooltip => 'Opcje przypomnienia';

  @override
  String get reminderTaskFilter => 'Czyszczenie filtra';

  @override
  String get partnersTitle => 'Partnerzy i Twórcy';

  @override
  String get partnersDescription =>
      'Polecani twórcy akwarystyczni, sklepy i praktyczne porady.';

  @override
  String get partnersOpen => 'Zobacz partnerów';

  @override
  String get partnersAll => 'Wszystkie';

  @override
  String get partnersCreators => 'Twórcy';

  @override
  String get partnersShops => 'Sklepy';

  @override
  String get partnersEmpty =>
      'Wkrótce pojawią się pierwsi twórcy i sklepy partnerskie.';

  @override
  String get partnersLoadError =>
      'Nie udało się wczytać partnerów. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get partnerCreator => 'Twórca';

  @override
  String get partnerShop => 'Sklep';

  @override
  String get partnerBreeder => 'Hodowca';

  @override
  String get partnersPromo => 'Oferta partnera';

  @override
  String get copyPromoCode => 'Kopiuj kod';

  @override
  String get promoCodeCopied => 'Kod rabatowy został skopiowany.';

  @override
  String get partnersTip => 'Porada partnera';

  @override
  String get partnersOpenWebsite => 'Odwiedź stronę';

  @override
  String get partnersInvalidLink => 'Nie udało się otworzyć linku partnera.';

  @override
  String get moduleVisibilityTitle => 'Dostosuj widok';

  @override
  String get moduleVisibilitySubtitle =>
      'Wybierz moduły widoczne na Pulpicie, w Dzienniku i Narzędziach.';

  @override
  String get moduleVisibilityDescription =>
      'Wyłącz moduły, których nie używasz. Ich dane pozostaną zapisane i możesz przywrócić widok w dowolnym momencie.';

  @override
  String get moduleVisibilityShowAll => 'Przywróć wszystkie';

  @override
  String get fertilizerCatalogTitle => 'Moje nawozy';

  @override
  String get fertilizerCatalogOpen => 'Otwórz katalog nawozów';

  @override
  String get fertilizerCatalogSearch => 'Szukaj nawozu';

  @override
  String get fertilizerCatalogAll => 'Wszystkie kategorie';

  @override
  String get fertilizerCatalogEmpty =>
      'Brak pasujących nawozów. Dodaj własny preparat lub utwórz go z kalkulatora.';

  @override
  String get fertilizerCatalogNew => 'Nowy nawóz';

  @override
  String get fertilizerCatalogName => 'Nazwa preparatu';

  @override
  String get fertilizerCatalogUnit => 'Jednostka';

  @override
  String get fertilizerCatalogMode => 'Tryb';

  @override
  String get fertilizerCatalogBottle => 'Gotowa butelka';

  @override
  String get fertilizerCatalogSolution => 'Roztwór z kalkulatora';

  @override
  String get fertilizerCatalogFromCalculator =>
      'Utwórz z kalkulatora roztworów';

  @override
  String get fertilizerCatalogSaveCalculation =>
      'Zapisz roztwór w Moich nawozach';

  @override
  String get fertilizerCatalogUseCalculation => 'Użyj tego roztworu';

  @override
  String get fertilizerCatalogMacro => 'Makro';

  @override
  String get fertilizerCatalogMicro => 'Mikro';

  @override
  String get fertilizerCatalogCarbon => 'Węgiel';

  @override
  String get fertilizerCatalogConditioner => 'Uzdatniacz';

  @override
  String get fertilizerCatalogOther => 'Inny';

  @override
  String get fertilizerCatalogArchive => 'Archiwizuj';

  @override
  String get fertilizerCatalogRestore => 'Przywróć';

  @override
  String get fertilizerCatalogShowArchived => 'Pokaż archiwalne';

  @override
  String get fertilizerCatalogDuplicate => 'Duplikuj';

  @override
  String fertilizerCatalogCopyName(String name) {
    return '$name (kopia)';
  }

  @override
  String fertilizerCatalogDeletePrompt(String name) {
    return 'Usunąć „$name”? Wpisy w dzienniku pozostaną bez zmian.';
  }

  @override
  String get fertilizerCatalogRequired => 'Wypełnij to pole.';

  @override
  String fertilizerCatalogTooLong(int count) {
    return 'Maksymalnie $count znaków.';
  }

  @override
  String fertilizerCatalogFreeInfo(int count, int limit) {
    return 'Plan darmowy: $count/$limit aktywnych pozycji. Archiwalne nie zajmują limitu. PRO: nielimitowany katalog i kalkulator roztworów. Edycja i archiwizacja zawsze dostępne.';
  }

  @override
  String get fertilizerCatalogLimit =>
      'Osiągnięto limit aktywnych nawozów. Zarchiwizuj pozycję lub wybierz PRO. Nadal możesz edytować istniejące wpisy.';

  @override
  String get fertilizerCatalogProDetails => 'Poznaj PRO';

  @override
  String get fertilizerCatalogLocal =>
      'Katalog lokalny na tym urządzeniu. Dane gościa nie są automatycznie przenoszone na konto.';

  @override
  String get fertilizerCatalogPending =>
      'Zapisano lokalnie. Zmiany oczekują na synchronizację.';

  @override
  String get fertilizerCatalogSynced =>
      'Katalog konta — brak oczekujących zmian.';

  @override
  String fertilizerCatalogError(String error) {
    return 'Błąd katalogu: $error. Dane oczekujące na synchronizację pozostają na urządzeniu.';
  }

  @override
  String fertilizerCatalogConcentration(String value) {
    return 'Stężenie pierwiastka/jonu: $value mg/ml roztworu';
  }

  @override
  String fertilizerCatalogNormalized(String value) {
    return '1 ml w 100 l podnosi stężenie o $value mg/l';
  }

  @override
  String get fertilizerCatalogNoSolution =>
      'Brak powiązanych obliczeń. Parametry można dołączyć przez akcję „Utwórz z kalkulatora roztworów”.';

  @override
  String get fertScheduleTitle => 'Harmonogram nawożenia';

  @override
  String get fertScheduleOpen => 'Otwórz harmonogram';

  @override
  String get fertScheduleTodayTitle => 'Do podania dzisiaj';

  @override
  String get fertScheduleTodayAllDone => 'Na dziś wszystko podane.';

  @override
  String fertScheduleTodayDueCount(int count) {
    return 'Do podania dziś: $count';
  }

  @override
  String get fertScheduleSkippedWaterChange =>
      'Pominięte — dzień podmiany wody';

  @override
  String get fertScheduleRecord => 'Zapisz podanie';

  @override
  String get fertScheduleRecorded => 'Zapisano podanie w dzienniku.';

  @override
  String get fertScheduleQueued =>
      'Zapisano offline — synchronizacja nastąpi po połączeniu.';

  @override
  String get fertScheduleJournalTitle => 'Nawożenie wg harmonogramu';

  @override
  String get fertScheduleWeeklyTitle => 'Podsumowanie tygodnia';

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
    return 'Razem: $value';
  }

  @override
  String get fertScheduleWeeklyNote =>
      'Plan na 7 dni od dziś. Pominięcia w dniu podmiany nie są prognozowane.';

  @override
  String get fertScheduleEntriesTitle => 'Pozycje harmonogramu';

  @override
  String get fertScheduleEmpty =>
      'Ten zbiornik nie ma jeszcze harmonogramu nawożenia. Dodaj pierwszą pozycję lub skopiuj harmonogram z innego zbiornika.';

  @override
  String get fertScheduleAdd => 'Dodaj pozycję';

  @override
  String get fertScheduleEdit => 'Edytuj pozycję';

  @override
  String get fertScheduleCopy => 'Kopiuj harmonogram z innego zbiornika';

  @override
  String get fertScheduleCopyPick => 'Wybierz zbiornik źródłowy';

  @override
  String get fertScheduleCopyNoTanks =>
      'Brak innych zbiorników do skopiowania.';

  @override
  String fertScheduleCopied(int count) {
    return 'Skopiowano pozycje: $count';
  }

  @override
  String get fertScheduleCadence => 'Częstotliwość';

  @override
  String get fertScheduleDaily => 'Codziennie';

  @override
  String get fertScheduleEveryNDaysOption => 'Co N dni';

  @override
  String fertScheduleEveryNDays(int count) {
    return 'Co $count dni';
  }

  @override
  String get fertScheduleWeekdays => 'Wybrane dni tygodnia';

  @override
  String get fertScheduleInterval => 'Co ile dni';

  @override
  String get fertScheduleDose => 'Dawka';

  @override
  String get fertScheduleFertilizer => 'Nawóz z katalogu';

  @override
  String get fertScheduleFertilizerManual => 'Inny — wpisz nazwę';

  @override
  String get fertScheduleSkipOnWaterChange => 'Pomijaj w dniu podmiany wody';

  @override
  String get fertScheduleInvalidDose =>
      'Podaj dawkę większą od 0 (maks. 10000).';

  @override
  String get fertScheduleInvalidInterval => 'Podaj liczbę dni od 1 do 365.';

  @override
  String get fertScheduleWeekdaysRequired => 'Wybierz co najmniej jeden dzień.';

  @override
  String get fertScheduleQuickDose => 'Szybka zmiana dawki';

  @override
  String get fertSchedulePaused => 'Wstrzymana';

  @override
  String fertScheduleLastApplied(String date) {
    return 'Ostatnio: $date';
  }

  @override
  String fertScheduleDeletePrompt(String name) {
    return 'Usunąć „$name” z harmonogramu? Wpisy w dzienniku pozostaną.';
  }

  @override
  String get fertScheduleAllTanksTitle => 'Nawożenie dziś';

  @override
  String get fertScheduleAllTanksDescription =>
      'Dawki do podania dziś we wszystkich zbiornikach, z zapisem do dziennika.';

  @override
  String get fertScheduleNoTanks => 'Dodaj akwarium, aby planować nawożenie.';

  @override
  String get fertScheduleNothingToday => 'Brak dawek do podania dziś.';

  @override
  String get fertScheduleCopyProInfo =>
      'PRO: skopiuj gotowy harmonogram do kolejnego zbiornika jednym dotknięciem.';

  @override
  String get careScheduleTitle => 'Harmonogram podmian wody';

  @override
  String get careNoSchedule => 'Bez harmonogramu podmian';

  @override
  String get careNoScheduleHint =>
      'Dla zbiorników prowadzonych bez podmian: brak przypomnień o podmianie i brak pomijania nawozów.';

  @override
  String get careIntervalLabel => 'Co ile dni (1–30)';

  @override
  String careIntervalDays(int days) {
    return 'Co $days dni';
  }

  @override
  String get careIntervalDaily => 'Codziennie';

  @override
  String get careIntervalError => 'Podaj liczbę dni od 1 do 30';

  @override
  String get careStartDay => 'Dzień podmiany';

  @override
  String get careReminderTime => 'Godzina przypomnienia';

  @override
  String get careFixedCycle => 'Stały cykl od wybranego dnia';

  @override
  String get careFixedCycleHint =>
      'PRO: terminy nie przesuwają się, gdy podmiana odbędzie się wcześniej lub później.';

  @override
  String get careWaterReminders => 'Przypomnienie o podmianie';

  @override
  String get careFertilizerReminders => 'Zbiorcze przypomnienie o nawożeniu';

  @override
  String get careFertilizerTime => 'Godzina przypomnienia o nawożeniu';

  @override
  String get careFreeNote =>
      'Plan darmowy: przypomnienia dla aktywnego zbiornika. PRO: przypomnienia dla wszystkich zbiorników i stały cykl podmian.';

  @override
  String get careSaved => 'Harmonogram zapisany.';

  @override
  String get careSavedOffline =>
      'Harmonogram zapisany na urządzeniu. Zsynchronizuje się po przywróceniu połączenia.';

  @override
  String careNextChange(String date) {
    return 'Następna podmiana: $date';
  }

  @override
  String careOverdueSince(String date) {
    return 'Podmiana zaległa od $date';
  }

  @override
  String get careDefaultSchedule =>
      'Nie ustawiono harmonogramu – pulpit przyjmuje podmianę co 7 dni.';

  @override
  String get careEditSchedule => 'Ustaw harmonogram';

  @override
  String careAfterSaveNext(String date) {
    return 'Kolejna podmiana: $date';
  }

  @override
  String get careAfterSaveNoSchedule =>
      'Zbiornik bez harmonogramu podmian – nie planujemy kolejnego terminu.';

  @override
  String careSkippedFertilizers(String names) {
    return 'Pominięte dziś (dzień podmiany): $names';
  }

  @override
  String get careFertilizerNotificationTitle => 'Nawożenie dziś';

  @override
  String careWaterNotificationTitle(String tank) {
    return 'Podmiana wody: $tank';
  }

  @override
  String get careWaterNotificationBody =>
      'Czas na podmianę wody. Dotknij, aby ją zapisać.';

  @override
  String get careRemindersAction => 'Przypomnienia i podmiany';

  @override
  String get plantScanGoalLabel => 'Cel skanu';

  @override
  String get plantScanGoalIdentify => 'Gatunek';

  @override
  String get plantScanGoalDiagnose => 'Diagnoza';

  @override
  String get plantScanGoalBoth => 'Oba';

  @override
  String get plantScanGoalIdentifyHint =>
      'AI rozpozna gatunek ryby, bezkręgowca lub rośliny i poda możliwe alternatywy.';

  @override
  String get plantScanGoalDiagnoseHint =>
      'AI oceni kondycję: objawy chorób i pasożytów u ryb, a u roślin niedobory, glony i gubienie liści.';

  @override
  String get plantScanGoalBothHint =>
      'Gatunek i kondycja w osobnych sekcjach wyniku.';

  @override
  String get plantScanIntro =>
      'Zrób wyraźne zdjęcie ryby lub rośliny w dobrym świetle i wybierz cel skanu przed analizą.';

  @override
  String get plantScanSpeciesSection => 'Rozpoznany gatunek';

  @override
  String get plantScanDiagnosisSection => 'Diagnostyka i kondycja';

  @override
  String get plantScanQuickActionsSection => 'Szybkie akcje';

  @override
  String get plantScanAlternatives => 'Inne możliwe gatunki';

  @override
  String get plantScanNoSpecies =>
      'Nie udało się pewnie rozpoznać gatunku. Spróbuj zdjęcia z bliska.';

  @override
  String get plantScanNoDiagnosis => 'Odpowiedź nie zawiera oceny kondycji.';

  @override
  String get plantScanConditionHealthy => 'Wygląda zdrowo';

  @override
  String get plantScanConditionMinor => 'Drobne problemy';

  @override
  String get plantScanConditionAttention => 'Wymaga uwagi';

  @override
  String get plantScanConditionUnknown => 'Kondycja nieokreślona';

  @override
  String get plantScanIssueDeficiency => 'Niedobory';

  @override
  String get plantScanIssueAlgae => 'Glony';

  @override
  String get plantScanIssueLeafLoss => 'Gubienie liści';

  @override
  String get plantScanIssuePest => 'Szkodniki / pasożyty';

  @override
  String get plantScanIssueOther => 'Inne obserwacje';

  @override
  String get plantScanNoIssues => 'Nie wykryto wyraźnych problemów.';

  @override
  String get plantScanRecommendedActions => 'Zalecane działania';

  @override
  String get plantScanPinToTank => 'Przypnij do zbiornika';

  @override
  String get plantScanOpenCalculator => 'Kalkulator nawozów';

  @override
  String get plantScanOpenSchedule => 'Harmonogram nawożenia';

  @override
  String get plantScanOpenWaterParameters => 'Parametry wody';

  @override
  String get plantScanOpenStocking => 'Obsada';

  @override
  String plantScanPinned(String tank) {
    return 'Przypięto skan do zbiornika „$tank”.';
  }

  @override
  String get plantScanPinMonitor =>
      'Monitoruj problem (przypadek AI i przypomnienie)';

  @override
  String get plantScanNote => 'Notatka';

  @override
  String get plantScanDemoBadge => 'Wynik demonstracyjny';

  @override
  String plantScanQuotaFree(int remaining, int limit) {
    return 'Plan Free: pozostało $remaining z $limit skanów w tym tygodniu';
  }

  @override
  String plantScanQuotaRenews(String date) {
    return 'Kolejny darmowy skan: $date';
  }

  @override
  String get plantScanQuotaPro => 'PRO: skany bez limitu';

  @override
  String get plantScanQuotaExhaustedTitle =>
      'Darmowy skan w tym tygodniu został wykorzystany';

  @override
  String get plantScanProBenefits =>
      'PRO: skany bez limitu, pełna historia z miniaturami i porównanie zmian w czasie.';

  @override
  String get plantScanSeePro => 'Zobacz korzyści PRO';

  @override
  String plantScanFreeLimitReached(String date) {
    return 'Darmowy skan w tym tygodniu został już wykorzystany. Kolejny: $date.';
  }

  @override
  String get plantScanFreeLimitReachedNoDate =>
      'Darmowy skan w tym tygodniu został już wykorzystany.';

  @override
  String get plantScanHistoryTitle => 'Historia skanów';

  @override
  String get plantScanHistoryEmpty =>
      'Brak zapisanych skanów. Wyniki zapisują się automatycznie po zalogowaniu.';

  @override
  String get plantScanHistoryLoadError =>
      'Nie udało się wczytać historii skanów.';

  @override
  String plantScanHistoryOlder(int count) {
    return 'Starsze skany ($count)';
  }

  @override
  String get plantScanHistoryAllTanks => 'Wszystkie zbiorniki';

  @override
  String get plantScanNoTank => 'Bez zbiornika';

  @override
  String get plantScanCompare => 'Porównaj w czasie';

  @override
  String get plantScanCompareTitle => 'Porównanie skanów';

  @override
  String get plantScanCompareNeedsTwo =>
      'Do porównania potrzebne są co najmniej dwa skany.';

  @override
  String get plantScanEarlier => 'Wcześniej';

  @override
  String get plantScanLater => 'Później';

  @override
  String get plantScanEditNote => 'Edytuj notatkę';

  @override
  String get plantScanNoteSaved => 'Notatka zapisana.';

  @override
  String get plantScanResultUnavailable =>
      'Wynik tego skanu jest niedostępny (starszy lub niekompletny zapis).';

  @override
  String get plantScanSaveFailed =>
      'Nie udało się zapisać. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get plantScanLoginForHistory =>
      'Zaloguj się, aby zapisywać historię skanów.';

  @override
  String get plantScanClose => 'Zamknij';

  @override
  String fertilizerCatalogDescription(int limit) {
    return 'Własne preparaty i receptury. Za darmo do $limit aktywnych pozycji; archiwizacja i edycja zawsze dostępne.';
  }

  @override
  String fertilizerCatalogOverLimit(int count, int limit) {
    return 'Masz $count aktywnych pozycji z czasu wcześniejszego limitu. Wszystkie pozostają dostępne do podglądu, edycji i archiwizacji. Nową pozycję dodasz, gdy aktywnych będzie mniej niż $limit.';
  }

  @override
  String get fertilizerCatalogErrorGeneric =>
      'Nie udało się wykonać operacji w katalogu. Dane oczekujące na synchronizację pozostają na urządzeniu.';

  @override
  String plantScanHistoryFreeHint(int count) {
    return 'Plan Free pokazuje pełne karty $count ostatnich skanów. Starsze otworzysz z listy poniżej.';
  }

  @override
  String get proActivationFailedGeneric =>
      'Nie udało się potwierdzić zakupu. Jeśli płatność została pobrana, użyj opcji „Przywróć zakupy” lub spróbuj ponownie później.';

  @override
  String get proRestorePurchases => 'Przywróć zakupy';

  @override
  String get proRestoreInProgress => 'Sprawdzanie zakupów…';

  @override
  String get proRestoreNothingFound =>
      'Nie znaleziono aktywnych zakupów PRO na tym koncie sklepu.';

  @override
  String get proRestoreFailed =>
      'Nie udało się przywrócić zakupów. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get proActiveTitle => 'Akwarysta PRO jest aktywny';

  @override
  String get proActiveDescription =>
      'Masz dostęp do wszystkich funkcji PRO. Dziękujemy za wsparcie!';

  @override
  String get proFreeStatusTitle => 'Korzystasz z planu Free';

  @override
  String get proFreeStatusDescription =>
      'Podstawowe funkcje są darmowe bez ograniczeń czasowych. PRO znosi limity i dodaje zaawansowane narzędzia.';

  @override
  String get proDataNeverBlocked =>
      'Twoje dane zawsze pozostają dostępne: istniejące wpisy przejrzysz, edytujesz i zarchiwizujesz w każdym planie, także powyżej limitu Free.';

  @override
  String get proNoAdsNote =>
      'Aplikacja nie wyświetla reklam — ani w planie Free, ani w PRO.';

  @override
  String get proBenefitsTitle => 'Korzyści PRO';

  @override
  String get proBenefitsSubtitle =>
      'Porównanie planów, zakup i przywracanie zakupów';

  @override
  String get proChoosePlan => 'Wybierz plan PRO';

  @override
  String get planCompareTitle => 'Porównanie planów';

  @override
  String get planCompareFeature => 'Funkcja';

  @override
  String get planUnlimited => 'Bez limitu';

  @override
  String get planIncluded => 'Dostępne';

  @override
  String get planNotIncluded => 'Niedostępne';

  @override
  String get planRowAquariums => 'Akwaria';

  @override
  String planRowAquariumsFree(int limit) {
    return 'Do $limit';
  }

  @override
  String get planRowCatalog => 'Katalog nawozów';

  @override
  String planRowCatalogFree(int limit) {
    return 'Do $limit aktywnych pozycji';
  }

  @override
  String get planRowCatalogPro => 'Bez limitu + import z kalkulatora';

  @override
  String get planRowSolutionCalculator => 'Kalkulator nawozów i roztworów';

  @override
  String get planRowSchedules => 'Harmonogramy nawożenia';

  @override
  String get planRowSchedulesFree => 'Dla każdego zbiornika';

  @override
  String get planRowSchedulesPro => '+ kopiowanie między zbiornikami';

  @override
  String get planRowReminders => 'Przypomnienia';

  @override
  String planRowRemindersFree(int limit) {
    return 'Aktywny zbiornik, do $limit przypomnień w dzienniku';
  }

  @override
  String get planRowRemindersPro =>
      'Wszystkie zbiorniki\nCykliczne alerty\ni podmiany';

  @override
  String get planRowScanner => 'Skaner AI';

  @override
  String planRowScannerFree(int scans, int days, int entries) {
    return '$scans skan na $days dni\n$entries pełne karty w historii';
  }

  @override
  String get planRowScannerPro =>
      'Bez limitu skanów\nPełna historia\nPorównanie w czasie';

  @override
  String get planRowPhotos => 'Dziennik zdjęć';

  @override
  String planRowPhotosFree(int limit) {
    return 'Do $limit zdjęć na zbiornik';
  }

  @override
  String get planRowAtlas => 'Atlas gatunków i diagnostyka zbiornika';

  @override
  String get planRowReports => 'Raporty PDF';

  @override
  String get planRowSharing => 'Udostępnianie kart wyników';

  @override
  String get shareSummaryAction => 'Udostępnij wynik';

  @override
  String get shareSummaryPreviewTitle => 'Podgląd karty';

  @override
  String get shareSummaryFailed =>
      'Nie udało się udostępnić karty. Spróbuj ponownie.';

  @override
  String get shareSummaryTextOnly =>
      'Nie udało się przygotować obrazu — udostępniono wersję tekstową.';

  @override
  String get plantScanShareTitle => 'Wynik skanu AI';

  @override
  String calculatorShareConcentrationPerMl(String element) {
    return '$element po 1 ml';
  }

  @override
  String get adminTicketStatusField => 'Status zgłoszenia';

  @override
  String get adminReplyNotSent => 'Nie wysłano';

  @override
  String get adminReplyNotSentHint =>
      'Użytkownik nie otrzymał jeszcze odpowiedzi.';

  @override
  String get adminReplyUnsaved => 'Niezapisane zmiany';

  @override
  String get adminReplyUnsavedHint =>
      'Zapisz zgłoszenie, aby użytkownik zobaczył zmiany.';

  @override
  String adminReplySentAt(String date) {
    return 'Wysłano: $date';
  }

  @override
  String adminReplySentApprox(String date) {
    return 'Wysłano (wg ostatniej zmiany): $date';
  }

  @override
  String adminReplyRead(String date) {
    return 'Odczytano: $date';
  }

  @override
  String get adminReplyUnread => 'Jeszcze nieodczytana';

  @override
  String get adminTicketSavedState => 'Zapisano';

  @override
  String get adminTicketDevice => 'Urządzenie i aplikacja';

  @override
  String get adminAppVersion => 'Wersja aplikacji';

  @override
  String get adminPlatform => 'Platforma';

  @override
  String get adminDeviceModel => 'Urządzenie';

  @override
  String get adminUsageSummary => 'Użycie';

  @override
  String adminTanksCount(int count) {
    return 'Zbiorniki: $count';
  }

  @override
  String get adminTicketUserUnavailable => 'Brak danych konta użytkownika.';

  @override
  String get adminActivitySegment => 'Aktywność';

  @override
  String get adminSegmentRegular => 'Regularny';

  @override
  String get adminSegmentOccasional => 'Sporadyczny';

  @override
  String get adminSegmentOneTime => 'Jednorazowy';

  @override
  String get adminSegmentNew => 'Nowy';

  @override
  String get adminSegmentUnknown => 'Brak danych';

  @override
  String get adminSummaryAll => 'Wszyscy';

  @override
  String get adminSummaryRegular => 'Regularni';

  @override
  String get adminSummaryOccasional => 'Sporadyczni';

  @override
  String get adminSummaryOneTime => 'Jednorazowi';

  @override
  String get adminSummaryNew => 'Nowi';

  @override
  String adminActiveDays(int count) {
    return 'Aktywne dni: $count';
  }

  @override
  String adminActiveDaysEstimated(int count) {
    return 'Aktywne dni: ~$count (szacunek dla starszego konta)';
  }

  @override
  String get adminSortActivity => 'Aktywność';

  @override
  String get adminNoUsersInSegment => 'Brak użytkowników w tym segmencie.';

  @override
  String adminSegmentLegend(int newDays, int regularDays, int recentDays) {
    return 'Nowy: konto młodsze niż $newDays dni. Regularny: co najmniej $regularDays dni aktywności i aktywność w ostatnich $recentDays dniach. Jednorazowy: 1 dzień aktywności. Sporadyczny: pozostali.';
  }

  @override
  String get adminPaywallStatsTitle => 'Paywall PRO: otwarcia i kliknięcia';

  @override
  String adminPaywallRangeDays(int days) {
    return '$days dni';
  }

  @override
  String get adminPaywallLoadError =>
      'Nie udało się wczytać statystyk paywalla. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get adminPaywallEmpty => 'Brak otwarć paywalla w wybranym okresie.';

  @override
  String get adminPaywallFootnote =>
      'Dni liczone w UTC. Kliknięcie = rozpoczęcie zakupu PRO. CTR = kliknięcia / otwarcia.';

  @override
  String get adminPaywallSource => 'Źródło';

  @override
  String get adminPaywallViews => 'Otwarcia';

  @override
  String get adminPaywallClicks => 'Kliknięcia';

  @override
  String get adminPaywallCtr => 'CTR';

  @override
  String get adminPaywallTotal => 'Razem';

  @override
  String get adminPaywallSourceAiScanner => 'Skaner AI';

  @override
  String get adminPaywallSourceFertilizerCatalog => 'Katalog nawozów';

  @override
  String get adminPaywallSourceFertilizerSchedule => 'Harmonogram nawożenia';

  @override
  String get adminPaywallSourceWaterChangeSchedule => 'Harmonogram podmian';

  @override
  String get adminPaywallSourceProfileBanner => 'Profil / baner PRO';

  @override
  String get adminPaywallSourceOther => 'Inne';

  @override
  String get reviewRateAppTitle => 'Oceń aplikację';

  @override
  String get reviewRateAppSubtitle =>
      'Podziel się szczerą opinią w sklepie — każda pomaga nam ulepszać aplikację';

  @override
  String get reviewPromptsToggleTitle => 'Prośby o opinię';

  @override
  String get reviewPromptsToggleSubtitle =>
      'Rzadko, po udanej akcji (najwyżej raz na 90 dni). Wyłącz, aby nie pytać ponownie.';

  @override
  String get reviewStoreOpenFailed =>
      'Nie udało się otworzyć sklepu. Spróbuj ponownie później.';

  @override
  String get reactivationReminderToggleTitle =>
      'Przypomnienie po dłuższej przerwie';

  @override
  String get reactivationReminderToggleSubtitle =>
      'Jedno delikatne przypomnienie o opiece nad zbiornikiem po ok. 18 dniach bez zaglądania do aplikacji — najwyżej raz na 30 dni, a po 2 nieotwartych milkniemy.';

  @override
  String reactivationNotificationTitle(String tank) {
    return '$tank: czas na przegląd akwarium';
  }

  @override
  String reactivationNotificationBodyWaterChange(int days) {
    return 'Od ostatniej podmiany minęło $days dni. Sprawdź parametry wody i zaplanuj podmianę.';
  }

  @override
  String get reactivationNotificationBodyGeneric =>
      'Zajrzyj do zbiornika: sprawdź parametry wody, stan roślin i termin podmiany.';

  @override
  String get quickSlotFertilizingToday => 'Nawożenie dziś';

  @override
  String get quickSlotCalculators => 'Kalkulatory';

  @override
  String get quickSlotFertilizerCatalog => 'Moje nawozy';

  @override
  String get quickSlotPhotoJournal => 'Dziennik zdjęć';

  @override
  String get quickSlotReminders => 'Przypomnienia';

  @override
  String get quickSlotVacationMode => 'Tryb urlopowy';

  @override
  String get quickSlotAquarium => 'Mój zbiornik';

  @override
  String get quickSlotCustomize => 'Dostosuj 6. kafelek';

  @override
  String get quickSlotSheetTitle => 'Szósty kafelek Szybkich akcji';

  @override
  String get quickSlotSheetSubtitle =>
      'Wybierz ekran, który ma się otwierać z ostatniego kafelka.';

  @override
  String get quickSlotFreeHint =>
      'W planie Free ostatni kafelek to bezpieczny skrót domyślny. W PRO możesz podmienić go na inny ekran.';

  @override
  String get quickSlotDefaultBadge => 'Domyślny';

  @override
  String get quickSlotProHeadline => 'Personalizuj Szybkie akcje z PRO';

  @override
  String quickSlotSaved(String label) {
    return 'Zapisano skrót: $label';
  }

  @override
  String get faqFertilizerCatalogTitle =>
      'Ile nawozów mogę zapisać w katalogu?';

  @override
  String faqFertilizerCatalogAnswer(int limit) {
    return 'W planie Free katalog „Moje nawozy” mieści $limit aktywne pozycje; zarchiwizowane nie wliczają się do limitu. W PRO liczba pozycji jest nieograniczona. Istniejące nawozy zawsze możesz edytować i archiwizować — także gdy masz ich więcej niż limit Free.';
  }

  @override
  String get proRestoreUnavailableHint =>
      'Przywracanie zakupów działa w aplikacji zainstalowanej z Google Play lub App Store.';

  @override
  String get appVersionDetailsTitle => 'Informacje techniczne';

  @override
  String get appVersionDetailsHint => 'Pokaż szczegóły wersji';

  @override
  String get appVersionLabel => 'Wersja';

  @override
  String get appBuildNumberLabel => 'Numer kompilacji';

  @override
  String get appPackageNameLabel => 'Identyfikator pakietu';

  @override
  String get adminReplyReadUnknown =>
      'Brak potwierdzenia odczytu (starsze zgłoszenie)';

  @override
  String get communityOpenImage => 'Otwórz zdjęcie na pełnym ekranie';

  @override
  String get adminPromoTitle => 'Globalna promocja PRO';

  @override
  String get adminPromoDescription =>
      'Odblokowuje funkcje PRO wszystkim użytkownikom (obecnym i nowym) w wybranym czasie. Nie zmienia kont ani subskrypcji Google Play.';

  @override
  String get adminPromoEnabled => 'Włącz promocję';

  @override
  String get adminPromoStart => 'Od';

  @override
  String get adminPromoEnd => 'Do';

  @override
  String get adminPromoBannerLabel => 'Tekst banera (opcjonalnie)';

  @override
  String get adminPromoBannerHint =>
      'np. Świąteczny prezent: masz PRO za darmo!';

  @override
  String get adminPromoSaved => 'Zapisano ustawienia promocji';

  @override
  String adminPromoSaveError(String error) {
    return 'Nie udało się zapisać promocji: $error';
  }

  @override
  String get adminPromoInvalidRange =>
      'Data „Do” musi być późniejsza niż data „Od”.';

  @override
  String get adminPromoStatusActive => 'Aktywna teraz';

  @override
  String get adminPromoStatusScheduled => 'Zaplanowana';

  @override
  String get adminPromoStatusEnded => 'Zakończona';

  @override
  String get adminPromoStatusOff => 'Wyłączona';

  @override
  String promoBannerDefault(String date) {
    return 'Promocja: wszystkie funkcje PRO odblokowane do $date';
  }

  @override
  String get promoActiveTitle => 'Promocja PRO aktywna';

  @override
  String promoActiveDescription(String date) {
    return 'Funkcje PRO są odblokowane do $date. Twoje dane i ewentualna subskrypcja pozostają bez zmian.';
  }

  @override
  String get fertScheduleStartDate => 'Data rozpoczęcia';

  @override
  String fertScheduleStartsOn(String date) {
    return 'Start: $date';
  }

  @override
  String fertCalendarPlannedDose(String dose) {
    return 'Zaplanowane nawożenie: $dose';
  }

  @override
  String get partnerTagRootTabs => 'Kapsułki pod korzenie';

  @override
  String get partnerTagMicroFertilizer => 'Nawozy mikro';

  @override
  String get partnerTagMacroFertilizer => 'Nawozy makro';

  @override
  String get partnerTagWaterTests => 'Testy wody';

  @override
  String get partnerTagAlgaeControl => 'Walka z glonami';

  @override
  String get partnerTagCo2Accessories => 'Akcesoria CO₂';

  @override
  String get partnerTagBacteriaStarter => 'Bakterie startowe';

  @override
  String get partnerTagWaterConditioner => 'Uzdatniacze wody';

  @override
  String get partnerOffersSectionTitle => 'Polecane produkty';

  @override
  String get partnerOffersDisclosure =>
      'Linki partnerskie – zakupy wspierają rozwój aplikacji bez dodatkowych kosztów dla Ciebie.';

  @override
  String partnerOfferCodeCopied(String code) {
    return 'Skopiowano kod $code. Otwieram sklep…';
  }

  @override
  String get partnerOfferLinkFailed => 'Nie udało się otworzyć linku partnera.';

  @override
  String get partnerOfferOpenShop => 'Zobacz w sklepie';

  @override
  String get partnerOfferProDiscountDefault => 'Rabat PRO';

  @override
  String partnerOfferCodeLabel(String code) {
    return 'Kod PRO: $code';
  }

  @override
  String get partnerOfferCopyAndOpen => 'Skopiuj kod i otwórz sklep';

  @override
  String get partnerOfferProHook => 'Z Akwarysta PRO dodatkowo kod rabatowy';

  @override
  String get partnerCouponsTitle => 'Kody rabatowe u partnerów';

  @override
  String get partnerCouponsDescriptionPro =>
      'Twoje kody rabatowe w sklepach partnerskich. Kod kopiuje się automatycznie przed otwarciem sklepu.';

  @override
  String get partnerCouponsDescriptionFree =>
      'W PRO odblokujesz kody rabatowe u partnerów. Linki do sklepów działają też w planie Free.';

  @override
  String get partnerCouponsUnlock => 'Odblokuj kody z PRO';

  @override
  String get waterAdvisorTitle => 'Doradca AI parametrów wody';

  @override
  String get waterAdvisorEntryTitle => 'Przeanalizuj parametry z AI';

  @override
  String get waterAdvisorEntrySubtitle =>
      'Ocena ostatnich pomiarów i konkretne kroki do wykonania.';

  @override
  String get waterAdvisorEntryNoData =>
      'Dodaj pomiar wody, aby skorzystać z analizy AI.';

  @override
  String waterAdvisorIntro(int count) {
    return 'Analiza obejmie ostatnie pomiary tego zbiornika: $count (maks. 6).';
  }

  @override
  String get waterAdvisorQuotaFree =>
      'Free: 1 analiza tygodniowo · PRO: bez limitu';

  @override
  String waterAdvisorQuotaNext(String date) {
    return 'Kolejna darmowa analiza: $date. W PRO bez limitu.';
  }

  @override
  String get waterAdvisorQuotaPro => 'PRO: analizy bez limitu';

  @override
  String get waterAdvisorAnalyze => 'Analizuj parametry';

  @override
  String get waterAdvisorAnalyzeAgain => 'Analizuj ponownie';

  @override
  String get waterAdvisorLoading => 'Analizuję pomiary…';

  @override
  String get waterAdvisorNoData =>
      'Brak pomiarów do analizy. Dodaj co najmniej jeden pomiar parametrów wody.';

  @override
  String get waterAdvisorFairUse =>
      'Osiągnięto dzienny limit analiz. Spróbuj ponownie jutro.';

  @override
  String get waterAdvisorFreeLimit =>
      'Wykorzystano darmową analizę w tym tygodniu. Z PRO analizujesz bez limitu.';

  @override
  String waterAdvisorFreeLimitUntil(String date) {
    return 'Wykorzystano darmową analizę. Kolejna będzie dostępna $date. Z PRO analizujesz bez limitu.';
  }

  @override
  String get waterAdvisorUnlockPro => 'Odblokuj bez limitu z PRO';

  @override
  String get waterAdvisorStatusOptimal => 'Optymalnie';

  @override
  String get waterAdvisorStatusAttention => 'Wymaga uwagi';

  @override
  String get waterAdvisorStatusCritical => 'Krytycznie';

  @override
  String get waterAdvisorFindingsTitle => 'Najważniejsze obserwacje';

  @override
  String get waterAdvisorActionsTitle => 'Zalecane kroki';

  @override
  String get waterAdvisorDisclaimer =>
      'Analiza AI ma charakter pomocniczy i może się mylić. W razie nagłych problemów (śnięcie ryb, wysokie NO₂/NH₃) wykonaj podmianę wody i skonsultuj się ze specjalistą.';

  @override
  String get adminPartnerOffersTab => 'Oferty i kody';

  @override
  String adminPartnerOffersSummary(int total, int active) {
    return 'Oferty: $total · aktywne: $active';
  }

  @override
  String get adminPartnerOffersAdd => 'Dodaj ofertę';

  @override
  String get adminPartnerOffersAllLocales => 'Wszystkie języki';

  @override
  String get adminPartnerOffersEmpty =>
      'Brak ofert partnerskich dla wybranego filtra.';

  @override
  String adminPartnerOfferPriorityShort(int priority) {
    return 'priorytet $priority';
  }

  @override
  String get adminPartnerOfferEdit => 'Edytuj';

  @override
  String get adminPartnerOfferDelete => 'Usuń';

  @override
  String get adminPartnerOfferDeleteTitle => 'Usunąć ofertę?';

  @override
  String adminPartnerOfferDeleteMessage(String title) {
    return 'Oferta „$title” zniknie z aplikacji dla wszystkich użytkowników.';
  }

  @override
  String get adminPartnerOfferDeleted => 'Usunięto ofertę.';

  @override
  String get adminPartnerOfferSaved => 'Zapisano ofertę.';

  @override
  String adminPartnerOfferSaveError(String error) {
    return 'Nie udało się zapisać oferty: $error';
  }

  @override
  String get adminPartnerOfferNewTitle => 'Nowa oferta partnerska';

  @override
  String get adminPartnerOfferEditTitle => 'Edytuj ofertę partnerską';

  @override
  String get adminPartnerOfferFieldTitle => 'Tytuł';

  @override
  String get adminPartnerOfferFieldSubtitle => 'Podtytuł (opcjonalnie)';

  @override
  String get adminPartnerOfferFieldPartner => 'Nazwa partnera';

  @override
  String get adminPartnerOfferFieldUrl => 'Link (https://)';

  @override
  String get adminPartnerOfferFieldCta => 'Tekst przycisku (opcjonalnie)';

  @override
  String get adminPartnerOfferFieldLocale => 'Język oferty';

  @override
  String get adminPartnerOfferFieldTags => 'Tagi (kiedy pokazywać ofertę)';

  @override
  String get adminPartnerOfferFieldCoupon => 'Kod rabatowy PRO (opcjonalnie)';

  @override
  String get adminPartnerOfferCouponHint =>
      'Kod zostanie zapisany wielkimi literami, bez spacji na końcach.';

  @override
  String get adminPartnerOfferFieldDiscount => 'Etykieta rabatu (np. -10%)';

  @override
  String get adminPartnerOfferFieldPriority => 'Priorytet';

  @override
  String get adminPartnerOfferPriorityHint =>
      'Wyższy priorytet = wyżej na liście (domyślnie 10).';

  @override
  String get adminPartnerOfferPriorityInvalid => 'Podaj liczbę całkowitą.';

  @override
  String get adminPartnerOfferFieldActive => 'Aktywna';

  @override
  String get adminPartnerOfferRequired => 'Pole wymagane.';

  @override
  String get adminPartnerOfferUrlInvalid =>
      'Link musi zaczynać się od https:// i nie może zawierać spacji.';

  @override
  String get adminPartnerOfferTagsRequired => 'Wybierz co najmniej jeden tag.';

  @override
  String get adminPartnerOfferPreviewPro => 'Podgląd: użytkownik PRO';

  @override
  String get adminPartnerOfferPreviewFree => 'Podgląd: użytkownik Free';

  @override
  String get signInWithApple => 'Zaloguj się przez Apple';

  @override
  String get appleSignInFailed =>
      'Logowanie przez Apple nie powiodło się. Spróbuj ponownie.';

  @override
  String get proAutoRenewDisclosureAppStore =>
      'Plany miesięczny i roczny to subskrypcje odnawiane automatycznie w podanej cenie za każdy okres, dopóki nie wyłączysz odnawiania co najmniej 24 godziny przed końcem bieżącego okresu. Płatność zostanie pobrana z konta Apple ID po potwierdzeniu zakupu. Subskrypcją zarządzasz i anulujesz ją w Ustawieniach konta App Store. Plan dożywotni to jednorazowa płatność bez odnawiania.';

  @override
  String get proAutoRenewDisclosureGooglePlay =>
      'Plany miesięczny i roczny to subskrypcje odnawiane automatycznie w podanej cenie za każdy okres, dopóki ich nie anulujesz. Płatność zostanie pobrana z konta Google Play po potwierdzeniu zakupu. Subskrypcją zarządzasz i anulujesz ją w Google Play (Płatności i subskrypcje → Subskrypcje). Plan dożywotni to jednorazowa płatność bez odnawiania.';

  @override
  String get legalPrivacyPolicy => 'Polityka prywatności';

  @override
  String get legalTermsOfUse => 'Regulamin (EULA)';

  @override
  String get legalPrivacyPolicySubtitle =>
      'Jak przetwarzamy i chronimy Twoje dane';

  @override
  String get legalTermsOfUseSubtitle =>
      'Warunki korzystania z aplikacji i subskrypcji';

  @override
  String get legalLinkOpenFailed => 'Nie udało się otworzyć linku.';

  @override
  String get deleteAccountTitle => 'Usuń konto';

  @override
  String get deleteAccountSubtitle =>
      'Trwale usuń konto i wszystkie zapisane dane';

  @override
  String get deleteAccountConfirmTitle => 'Usunąć konto?';

  @override
  String get deleteAccountConfirmBody =>
      'Twoje konto oraz wszystkie dane (zbiorniki, dziennik, nawozy, harmonogramy, skany, zdjęcia i zgłoszenia) zostaną trwale usunięte. Tej operacji nie można cofnąć.';

  @override
  String get deleteAccountSubscriptionNote =>
      'Usunięcie konta nie anuluje subskrypcji w sklepie. Jeśli masz aktywną subskrypcję PRO, anuluj ją w App Store lub Google Play.';

  @override
  String get deleteAccountConfirmAction => 'Usuń na zawsze';

  @override
  String get deleteAccountInProgress => 'Usuwanie konta…';

  @override
  String get deleteAccountSuccess => 'Konto zostało usunięte.';

  @override
  String get deleteAccountFailed =>
      'Nie udało się usunąć konta. Spróbuj ponownie później.';

  @override
  String get faqSubscriptionAnswerAppStore =>
      'Subskrypcję PRO anulujesz lub zmienisz w Ustawieniach iPhone\'a (Twoje imię → Subskrypcje) albo w App Store. Aplikacja nie wyświetla reklam ani w planie Free, ani w PRO. Po powrocie do planu Free Twoje dane zostają: zbiorniki, nawozy, skany i wpisy nadal możesz przeglądać, edytować i archiwizować — limity dotyczą tylko dodawania nowych pozycji.';

  @override
  String get journalTypeAi => 'AI';

  @override
  String aiJournalAdvisorTitle(String headline) {
    return 'AI Doradca: $headline';
  }

  @override
  String aiJournalScanTitle(String headline) {
    return 'Skaner AI: $headline';
  }

  @override
  String aiJournalSaved(String tank) {
    return 'Zapisano analizę w Dzienniku: $tank.';
  }

  @override
  String get aiJournalSaveFailed =>
      'Nie udało się zapisać analizy w Dzienniku.';

  @override
  String get plantScanAutoJournal => 'Zapisuj analizę w Dzienniku';

  @override
  String plantScanAutoJournalTank(String tank) {
    return 'Zbiornik: $tank';
  }

  @override
  String get plantScanSaveToJournal => 'Zapisz w Dzienniku';

  @override
  String get plantScanPickTank => 'Wybierz zbiornik';

  @override
  String get widgetFertTitle => 'Nawożenie';

  @override
  String get widgetFertDone => 'Wszystko podane';

  @override
  String get widgetFertNone => 'Brak dawek na dziś';

  @override
  String get widgetFertSkipped => 'Dziś pominięte — podmiana wody';

  @override
  String get widgetFertNoSchedule => 'Brak harmonogramu nawożenia';

  @override
  String get widgetFertNoTank => 'Dodaj akwarium w aplikacji';

  @override
  String widgetFertNext(String date) {
    return 'Najbliższe: $date';
  }

  @override
  String get widgetFertTomorrow => 'jutro';

  @override
  String widgetFertMore(int count) {
    return '+$count więcej';
  }

  @override
  String get widgetFertConfirm => 'Potwierdź';

  @override
  String get widgetFertOpen => 'Otwórz';

  @override
  String get widgetFertStale => 'Otwórz aplikację, aby odświeżyć dane';

  @override
  String get shareAsImageAction => 'Udostępnij jako grafikę';

  @override
  String get shareCardTankKicker => 'Mój zbiornik';

  @override
  String get shareCardDiagnosisKicker => 'Diagnoza AI';

  @override
  String get shareCardParametersTitle => 'Ostatnie parametry wody';

  @override
  String shareCardMeasuredAt(String date) {
    return 'Pomiar: $date';
  }

  @override
  String get shareCardNoParameters => 'Brak pomiarów wody';

  @override
  String get shareCardStatusLabel => 'Status';

  @override
  String get shareCardStatusOk => 'OK';

  @override
  String get shareCardStatusAttention => 'Uwaga';

  @override
  String get shareCardRecommendationsTitle => 'Kluczowe zalecenia';

  @override
  String get shareCardAiDisclaimer => 'Analiza AI ma charakter pomocniczy';
}
