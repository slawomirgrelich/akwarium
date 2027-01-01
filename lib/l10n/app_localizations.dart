import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_pl.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('de'),
    Locale('en'),
    Locale('pl'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In pl, this message translates to:
  /// **'Akwarysta PRO'**
  String get appTitle;

  /// No description provided for @loginWelcome.
  ///
  /// In pl, this message translates to:
  /// **'Witaj ponownie'**
  String get loginWelcome;

  /// No description provided for @createAccount.
  ///
  /// In pl, this message translates to:
  /// **'Utwórz konto'**
  String get createAccount;

  /// No description provided for @loginSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj się, aby wrócić do swojego akwarium.'**
  String get loginSubtitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Zacznij spokojnie dbać o swoje akwarium.'**
  String get registerSubtitle;

  /// No description provided for @email.
  ///
  /// In pl, this message translates to:
  /// **'Adres e-mail'**
  String get email;

  /// No description provided for @emailRequired.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz adres e-mail.'**
  String get emailRequired;

  /// No description provided for @password.
  ///
  /// In pl, this message translates to:
  /// **'Hasło'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In pl, this message translates to:
  /// **'Powtórz hasło'**
  String get confirmPassword;

  /// No description provided for @login.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj się'**
  String get login;

  /// No description provided for @signInWithGoogle.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj się przez Google'**
  String get signInWithGoogle;

  /// No description provided for @orContinueWith.
  ///
  /// In pl, this message translates to:
  /// **'lub kontynuuj przez'**
  String get orContinueWith;

  /// No description provided for @signedInAccount.
  ///
  /// In pl, this message translates to:
  /// **'Zalogowane konto'**
  String get signedInAccount;

  /// No description provided for @googleSignInConfigurationError.
  ///
  /// In pl, this message translates to:
  /// **'Logowanie Google nie jest skonfigurowane. Skonfiguruj klientów OAuth w Firebase i podaj identyfikator klienta web podczas budowania aplikacji.'**
  String get googleSignInConfigurationError;

  /// No description provided for @googleSignInUnsupported.
  ///
  /// In pl, this message translates to:
  /// **'Logowanie Google nie jest dostępne na tej platformie.'**
  String get googleSignInUnsupported;

  /// No description provided for @googleSignInFailed.
  ///
  /// In pl, this message translates to:
  /// **'Logowanie przez Google nie powiodło się. Sprawdź połączenie i spróbuj ponownie.'**
  String get googleSignInFailed;

  /// No description provided for @googleConfigurationHint.
  ///
  /// In pl, this message translates to:
  /// **'Logowanie Google wymaga włączenia dostawcy Google w Firebase Authentication, odcisków SHA podpisu Androida i identyfikatora klienta OAuth web. Dla iOS skonfiguruj klienta OAuth i schemat URL.'**
  String get googleConfigurationHint;

  /// No description provided for @googleDiagnosticTitle.
  ///
  /// In pl, this message translates to:
  /// **'Diagnostyka logowania Google'**
  String get googleDiagnosticTitle;

  /// No description provided for @googleDiagnosticCopy.
  ///
  /// In pl, this message translates to:
  /// **'Kopiuj diagnostykę'**
  String get googleDiagnosticCopy;

  /// No description provided for @googleDiagnosticCopied.
  ///
  /// In pl, this message translates to:
  /// **'Diagnostyka została skopiowana.'**
  String get googleDiagnosticCopied;

  /// No description provided for @forgotPassword.
  ///
  /// In pl, this message translates to:
  /// **'Zapomniałeś hasła?'**
  String get forgotPassword;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In pl, this message translates to:
  /// **'Mam już konto'**
  String get alreadyHaveAccount;

  /// No description provided for @createNewAccount.
  ///
  /// In pl, this message translates to:
  /// **'Utwórz nowe konto'**
  String get createNewAccount;

  /// No description provided for @dashboard.
  ///
  /// In pl, this message translates to:
  /// **'Pulpit'**
  String get dashboard;

  /// No description provided for @journal.
  ///
  /// In pl, this message translates to:
  /// **'Dziennik'**
  String get journal;

  /// No description provided for @tools.
  ///
  /// In pl, this message translates to:
  /// **'Narzędzia'**
  String get tools;

  /// No description provided for @profile.
  ///
  /// In pl, this message translates to:
  /// **'Profil'**
  String get profile;

  /// No description provided for @notifications.
  ///
  /// In pl, this message translates to:
  /// **'Powiadomienia'**
  String get notifications;

  /// No description provided for @settings.
  ///
  /// In pl, this message translates to:
  /// **'Ustawienia'**
  String get settings;

  /// No description provided for @theme.
  ///
  /// In pl, this message translates to:
  /// **'Motyw aplikacji'**
  String get theme;

  /// No description provided for @language.
  ///
  /// In pl, this message translates to:
  /// **'Język aplikacji'**
  String get language;

  /// No description provided for @system.
  ///
  /// In pl, this message translates to:
  /// **'Systemowy'**
  String get system;

  /// No description provided for @light.
  ///
  /// In pl, this message translates to:
  /// **'Jasny'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In pl, this message translates to:
  /// **'Ciemny'**
  String get dark;

  /// No description provided for @polish.
  ///
  /// In pl, this message translates to:
  /// **'Polski (PL)'**
  String get polish;

  /// No description provided for @english.
  ///
  /// In pl, this message translates to:
  /// **'English (EN)'**
  String get english;

  /// No description provided for @german.
  ///
  /// In pl, this message translates to:
  /// **'Deutsch (DE)'**
  String get german;

  /// No description provided for @activeAquarium.
  ///
  /// In pl, this message translates to:
  /// **'Aktywne akwarium'**
  String get activeAquarium;

  /// No description provided for @addNewAquarium.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj nowe akwarium'**
  String get addNewAquarium;

  /// No description provided for @freePlan.
  ///
  /// In pl, this message translates to:
  /// **'Plan Free: 1 akwarium'**
  String get freePlan;

  /// No description provided for @proPlan.
  ///
  /// In pl, this message translates to:
  /// **'Plan PRO: nielimitowana liczba akwariów'**
  String get proPlan;

  /// No description provided for @aquariumManagement.
  ///
  /// In pl, this message translates to:
  /// **'Akwaria i obsada'**
  String get aquariumManagement;

  /// No description provided for @fauna.
  ///
  /// In pl, this message translates to:
  /// **'Fauna'**
  String get fauna;

  /// No description provided for @flora.
  ///
  /// In pl, this message translates to:
  /// **'Flora'**
  String get flora;

  /// No description provided for @searchSpecies.
  ///
  /// In pl, this message translates to:
  /// **'Szukaj gatunku lub odmiany'**
  String get searchSpecies;

  /// No description provided for @invalidEmail.
  ///
  /// In pl, this message translates to:
  /// **'Podany adres e-mail jest nieprawidłowy.'**
  String get invalidEmail;

  /// No description provided for @invalidCredentials.
  ///
  /// In pl, this message translates to:
  /// **'Nieprawidłowy e-mail lub hasło.'**
  String get invalidCredentials;

  /// No description provided for @userDisabled.
  ///
  /// In pl, this message translates to:
  /// **'To konto zostało wyłączone.'**
  String get userDisabled;

  /// No description provided for @emailAlreadyInUse.
  ///
  /// In pl, this message translates to:
  /// **'Konto z tym adresem e-mail już istnieje.'**
  String get emailAlreadyInUse;

  /// No description provided for @networkError.
  ///
  /// In pl, this message translates to:
  /// **'Brak połączenia z internetem. Sprawdź sieć i spróbuj ponownie.'**
  String get networkError;

  /// No description provided for @authError.
  ///
  /// In pl, this message translates to:
  /// **'Wystąpił problem z autoryzacją. Spróbuj ponownie.'**
  String get authError;

  /// No description provided for @passwordTooShort.
  ///
  /// In pl, this message translates to:
  /// **'Hasło musi mieć co najmniej 6 znaków.'**
  String get passwordTooShort;

  /// No description provided for @passwordsMustMatch.
  ///
  /// In pl, this message translates to:
  /// **'Hasła muszą być identyczne.'**
  String get passwordsMustMatch;

  /// No description provided for @yourDashboard.
  ///
  /// In pl, this message translates to:
  /// **'Twój pulpit'**
  String get yourDashboard;

  /// No description provided for @dashboardSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Wszystko, co ważne dla Twojego akwarium.'**
  String get dashboardSubtitle;

  /// No description provided for @appUpdateTitle.
  ///
  /// In pl, this message translates to:
  /// **'Dostępna nowa wersja'**
  String get appUpdateTitle;

  /// No description provided for @appUpdateDescription.
  ///
  /// In pl, this message translates to:
  /// **'Zaktualizuj Akwarysta PRO, aby korzystać z najnowszych poprawek i usprawnień.'**
  String get appUpdateDescription;

  /// No description provided for @appUpdateRequiredTitle.
  ///
  /// In pl, this message translates to:
  /// **'Wymagana aktualizacja'**
  String get appUpdateRequiredTitle;

  /// No description provided for @appUpdateRequiredDescription.
  ///
  /// In pl, this message translates to:
  /// **'Ta wersja aplikacji wymaga aktualizacji, aby kontynuować bezpieczne korzystanie.'**
  String get appUpdateRequiredDescription;

  /// No description provided for @appUpdateVersion.
  ///
  /// In pl, this message translates to:
  /// **'Wersja {version}'**
  String appUpdateVersion(String version);

  /// No description provided for @appUpdateBuild.
  ///
  /// In pl, this message translates to:
  /// **'build {build}'**
  String appUpdateBuild(int build);

  /// No description provided for @laterAction.
  ///
  /// In pl, this message translates to:
  /// **'Później'**
  String get laterAction;

  /// No description provided for @updateNowAction.
  ///
  /// In pl, this message translates to:
  /// **'Aktualizuj'**
  String get updateNowAction;

  /// No description provided for @appUpdateDownloading.
  ///
  /// In pl, this message translates to:
  /// **'Aktualizacja jest pobierana. Możesz dalej korzystać z aplikacji.'**
  String get appUpdateDownloading;

  /// No description provided for @appUpdateStoreOpened.
  ///
  /// In pl, this message translates to:
  /// **'Otwarto Google Play. Kontynuuj aktualizację w sklepie.'**
  String get appUpdateStoreOpened;

  /// No description provided for @appUpdateStoreOpenedAppStore.
  ///
  /// In pl, this message translates to:
  /// **'Otwarto App Store. Kontynuuj aktualizację w sklepie.'**
  String get appUpdateStoreOpenedAppStore;

  /// No description provided for @appUpdateStartFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się uruchomić aktualizacji. Sprawdź Google Play i spróbuj ponownie.'**
  String get appUpdateStartFailed;

  /// No description provided for @appUpdateStartFailedAppStore.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się uruchomić aktualizacji. Sprawdź App Store i spróbuj ponownie.'**
  String get appUpdateStartFailedAppStore;

  /// No description provided for @appUpdateCheckAction.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdź aktualizacje'**
  String get appUpdateCheckAction;

  /// No description provided for @appUpdateCheckSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Weryfikuj dostępność najnowszej wersji'**
  String get appUpdateCheckSubtitle;

  /// No description provided for @appUpdateLatest.
  ///
  /// In pl, this message translates to:
  /// **'Masz najnowszą wersję aplikacji'**
  String get appUpdateLatest;

  /// No description provided for @appUpdateCheckFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się sprawdzić aktualizacji. Spróbuj ponownie.'**
  String get appUpdateCheckFailed;

  /// No description provided for @appUpdateUnsupported.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdzanie aktualizacji jest dostępne na Androidzie i iOS.'**
  String get appUpdateUnsupported;

  /// No description provided for @appUpdateCheckInProgress.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdzanie aktualizacji jest już w toku.'**
  String get appUpdateCheckInProgress;

  /// No description provided for @helloUser.
  ///
  /// In pl, this message translates to:
  /// **'Cześć, Sławek! 👋'**
  String get helloUser;

  /// No description provided for @noNewNotifications.
  ///
  /// In pl, this message translates to:
  /// **'Brak nowych powiadomień'**
  String get noNewNotifications;

  /// No description provided for @aquariumStatus.
  ///
  /// In pl, this message translates to:
  /// **'Status akwarium'**
  String get aquariumStatus;

  /// No description provided for @lastTest.
  ///
  /// In pl, this message translates to:
  /// **'Ostatni test'**
  String get lastTest;

  /// No description provided for @noData.
  ///
  /// In pl, this message translates to:
  /// **'Brak danych'**
  String get noData;

  /// No description provided for @addFirstTest.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj pierwszy test'**
  String get addFirstTest;

  /// No description provided for @parametersCount.
  ///
  /// In pl, this message translates to:
  /// **'Liczba zmierzonych parametrów: {count}'**
  String parametersCount(int count);

  /// No description provided for @waterChange.
  ///
  /// In pl, this message translates to:
  /// **'Podmiana'**
  String get waterChange;

  /// No description provided for @waterChangeLiters.
  ///
  /// In pl, this message translates to:
  /// **'Litry'**
  String get waterChangeLiters;

  /// No description provided for @waterChangePercent.
  ///
  /// In pl, this message translates to:
  /// **'Procentowo'**
  String get waterChangePercent;

  /// No description provided for @waterChangeEquivalent.
  ///
  /// In pl, this message translates to:
  /// **'≈ {liters} l'**
  String waterChangeEquivalent(String liters);

  /// No description provided for @waterChangeSimulatorTitle.
  ///
  /// In pl, this message translates to:
  /// **'Symulator podmiany wody'**
  String get waterChangeSimulatorTitle;

  /// No description provided for @waterChangeSimulatorDescription.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdź objętość wody i szacowany spadek NO3 przed wykonaniem podmiany.'**
  String get waterChangeSimulatorDescription;

  /// No description provided for @waterChangeAmount.
  ///
  /// In pl, this message translates to:
  /// **'Zakres podmiany'**
  String get waterChangeAmount;

  /// No description provided for @waterChangeLitersToReplace.
  ///
  /// In pl, this message translates to:
  /// **'Woda do wymiany'**
  String get waterChangeLitersToReplace;

  /// No description provided for @waterChangeNo3Preview.
  ///
  /// In pl, this message translates to:
  /// **'Efekt na NO3'**
  String get waterChangeNo3Preview;

  /// No description provided for @waterChangeCurrentNo3.
  ///
  /// In pl, this message translates to:
  /// **'NO3 przed'**
  String get waterChangeCurrentNo3;

  /// No description provided for @waterChangeCurrentNo3Hint.
  ///
  /// In pl, this message translates to:
  /// **'Ostatni pomiar'**
  String get waterChangeCurrentNo3Hint;

  /// No description provided for @waterChangeReplacementNo3.
  ///
  /// In pl, this message translates to:
  /// **'NO3 w dolewanej wodzie'**
  String get waterChangeReplacementNo3;

  /// No description provided for @waterChangeReplacementHint.
  ///
  /// In pl, this message translates to:
  /// **'Domyślnie 0'**
  String get waterChangeReplacementHint;

  /// No description provided for @waterChangeBefore.
  ///
  /// In pl, this message translates to:
  /// **'Przed'**
  String get waterChangeBefore;

  /// No description provided for @waterChangeAfter.
  ///
  /// In pl, this message translates to:
  /// **'Po podmianie'**
  String get waterChangeAfter;

  /// No description provided for @waterChangeSimulatorMissingVolume.
  ///
  /// In pl, this message translates to:
  /// **'Nie można obliczyć litrów — uzupełnij pojemność netto akwarium.'**
  String get waterChangeSimulatorMissingVolume;

  /// No description provided for @waterChangeSimulatorMissingNo3.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz poprawne wartości NO3, aby zobaczyć szacowany efekt rozcieńczenia.'**
  String get waterChangeSimulatorMissingNo3;

  /// No description provided for @waterChangeSimulatorZeroChange.
  ///
  /// In pl, this message translates to:
  /// **'Ustaw podmianę większą niż 0%, aby zobaczyć zmianę stężenia.'**
  String get waterChangeSimulatorZeroChange;

  /// No description provided for @waterChangeSimulatorRoutineAdvice.
  ///
  /// In pl, this message translates to:
  /// **'Standardowa podmiana. Wprowadzaj wodę powoli i uzdatnij ją przed dolaniem.'**
  String get waterChangeSimulatorRoutineAdvice;

  /// No description provided for @waterChangeSimulatorCautionAdvice.
  ///
  /// In pl, this message translates to:
  /// **'Duża podmiana — dopasuj temperaturę i parametry dolanej wody, a obsadę obserwuj po zmianie.'**
  String get waterChangeSimulatorCautionAdvice;

  /// No description provided for @waterChangeSimulatorLargeAdvice.
  ///
  /// In pl, this message translates to:
  /// **'Bardzo duża podmiana. Zwiększa ryzyko gwałtownej zmiany warunków — rozważ mniejsze etapy.'**
  String get waterChangeSimulatorLargeAdvice;

  /// No description provided for @waterChangeSimulatorNotes.
  ///
  /// In pl, this message translates to:
  /// **'Notatka do podmiany'**
  String get waterChangeSimulatorNotes;

  /// No description provided for @waterChangeSaveAction.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz podmianę'**
  String get waterChangeSaveAction;

  /// No description provided for @waterChangeSaved.
  ///
  /// In pl, this message translates to:
  /// **'Podmiana została zapisana w historii akwarium.'**
  String get waterChangeSaved;

  /// No description provided for @waterChangeSavedLocal.
  ///
  /// In pl, this message translates to:
  /// **'Podmiana dodana. Historia jest synchronizowana z kontem po przywróceniu połączenia.'**
  String get waterChangeSavedLocal;

  /// No description provided for @waterChangeSaveFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zapisać podmiany: {error}'**
  String waterChangeSaveFailed(String error);

  /// No description provided for @waterChangeSimulatorSavedNote.
  ///
  /// In pl, this message translates to:
  /// **'Podmiana {percent}% z symulatora'**
  String waterChangeSimulatorSavedNote(int percent);

  /// No description provided for @saving.
  ///
  /// In pl, this message translates to:
  /// **'Zapisywanie…'**
  String get saving;

  /// No description provided for @vacationModeTitle.
  ///
  /// In pl, this message translates to:
  /// **'Wyjazd / Urlop'**
  String get vacationModeTitle;

  /// No description provided for @vacationModeDescription.
  ///
  /// In pl, this message translates to:
  /// **'Przygotuj akwarium i prostą instrukcję dla opiekuna przed wyjazdem.'**
  String get vacationModeDescription;

  /// No description provided for @vacationOpenMode.
  ///
  /// In pl, this message translates to:
  /// **'Przygotuj wyjazd'**
  String get vacationOpenMode;

  /// No description provided for @vacationDurationTitle.
  ///
  /// In pl, this message translates to:
  /// **'Długość nieobecności'**
  String get vacationDurationTitle;

  /// No description provided for @vacationDurationShort.
  ///
  /// In pl, this message translates to:
  /// **'2–3 dni'**
  String get vacationDurationShort;

  /// No description provided for @vacationDurationWeek.
  ///
  /// In pl, this message translates to:
  /// **'Tydzień'**
  String get vacationDurationWeek;

  /// No description provided for @vacationDurationLong.
  ///
  /// In pl, this message translates to:
  /// **'2 tygodnie'**
  String get vacationDurationLong;

  /// No description provided for @vacationChecklistTitle.
  ///
  /// In pl, this message translates to:
  /// **'Lista przed wyjazdem'**
  String get vacationChecklistTitle;

  /// No description provided for @vacationChecklistProgress.
  ///
  /// In pl, this message translates to:
  /// **'Ukończono: {done} z {total}'**
  String vacationChecklistProgress(int done, int total);

  /// No description provided for @vacationLongStayHint.
  ///
  /// In pl, this message translates to:
  /// **'Zalecane przy dłuższej nieobecności.'**
  String get vacationLongStayHint;

  /// No description provided for @vacationCheckWater.
  ///
  /// In pl, this message translates to:
  /// **'Wykonaj lekką podmianę i sprawdź parametry wody.'**
  String get vacationCheckWater;

  /// No description provided for @vacationCheckFilter.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdź przepływ filtra i czystość wkładów bez mycia całej filtracji.'**
  String get vacationCheckFilter;

  /// No description provided for @vacationCheckHeater.
  ///
  /// In pl, this message translates to:
  /// **'Potwierdź działanie grzałki i stabilną temperaturę.'**
  String get vacationCheckHeater;

  /// No description provided for @vacationCheckAeration.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdź napowietrzanie, pompę i swobodny przepływ wody.'**
  String get vacationCheckAeration;

  /// No description provided for @vacationCheckWaterLevel.
  ///
  /// In pl, this message translates to:
  /// **'Uzupełnij poziom wody i zaznacz prawidłowy poziom dla opiekuna.'**
  String get vacationCheckWaterLevel;

  /// No description provided for @vacationCheckFeed.
  ///
  /// In pl, this message translates to:
  /// **'Przygotuj dokładnie odmierzone porcje karmy i oznacz każdy dzień.'**
  String get vacationCheckFeed;

  /// No description provided for @vacationCheckEquipment.
  ///
  /// In pl, this message translates to:
  /// **'Oznacz timer, przewody i podstawowe wyposażenie prostymi etykietami.'**
  String get vacationCheckEquipment;

  /// No description provided for @vacationCheckLongVisit.
  ///
  /// In pl, this message translates to:
  /// **'Ustal osobę, która sprawdzi akwarium w połowie dłuższego wyjazdu.'**
  String get vacationCheckLongVisit;

  /// No description provided for @vacationCheckEmergencyContact.
  ///
  /// In pl, this message translates to:
  /// **'Zostaw numer kontaktowy i instrukcję, kiedy trzeba zadzwonić.'**
  String get vacationCheckEmergencyContact;

  /// No description provided for @vacationCaretakerTitle.
  ///
  /// In pl, this message translates to:
  /// **'Instrukcja dla opiekuna'**
  String get vacationCaretakerTitle;

  /// No description provided for @vacationCopyInstruction.
  ///
  /// In pl, this message translates to:
  /// **'Kopiuj instrukcję'**
  String get vacationCopyInstruction;

  /// No description provided for @vacationShareInstruction.
  ///
  /// In pl, this message translates to:
  /// **'Udostępnij'**
  String get vacationShareInstruction;

  /// No description provided for @vacationInstructionCopied.
  ///
  /// In pl, this message translates to:
  /// **'Instrukcja została skopiowana.'**
  String get vacationInstructionCopied;

  /// No description provided for @vacationInstructionCopyFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się skopiować instrukcji. Zaznacz tekst i skopiuj go ręcznie.'**
  String get vacationInstructionCopyFailed;

  /// No description provided for @vacationInstructionTitle.
  ///
  /// In pl, this message translates to:
  /// **'Instrukcja opieki — {name} ({days} dni)'**
  String vacationInstructionTitle(String name, int days);

  /// No description provided for @vacationInstructionProfile.
  ///
  /// In pl, this message translates to:
  /// **'Zbiornik: {volume} l, typ: {type}, docelowa temperatura: {temperature}.'**
  String vacationInstructionProfile(
    String volume,
    String type,
    String temperature,
  );

  /// No description provided for @vacationInstructionUnknownProfile.
  ///
  /// In pl, this message translates to:
  /// **'Litraż lub temperatura nie są w pełni zapisane. Sprawdź je w aplikacji przed wyjazdem.'**
  String get vacationInstructionUnknownProfile;

  /// No description provided for @vacationInstructionStock.
  ///
  /// In pl, this message translates to:
  /// **'Obsada: {names}.'**
  String vacationInstructionStock(String names);

  /// No description provided for @vacationInstructionBeforeLeaving.
  ///
  /// In pl, this message translates to:
  /// **'Przed moim wyjazdem wykonane: {tasks}.'**
  String vacationInstructionBeforeLeaving(String tasks);

  /// No description provided for @vacationDoneWater.
  ///
  /// In pl, this message translates to:
  /// **'lekka podmiana i test wody'**
  String get vacationDoneWater;

  /// No description provided for @vacationDoneFilter.
  ///
  /// In pl, this message translates to:
  /// **'kontrola filtra'**
  String get vacationDoneFilter;

  /// No description provided for @vacationDoneHeater.
  ///
  /// In pl, this message translates to:
  /// **'kontrola grzałki i temperatury'**
  String get vacationDoneHeater;

  /// No description provided for @vacationDoneAeration.
  ///
  /// In pl, this message translates to:
  /// **'kontrola napowietrzania i przepływu'**
  String get vacationDoneAeration;

  /// No description provided for @vacationDoneWaterLevel.
  ///
  /// In pl, this message translates to:
  /// **'uzupełniony poziom wody'**
  String get vacationDoneWaterLevel;

  /// No description provided for @vacationDoneFeed.
  ///
  /// In pl, this message translates to:
  /// **'przygotowane porcje karmy'**
  String get vacationDoneFeed;

  /// No description provided for @vacationDoneEquipment.
  ///
  /// In pl, this message translates to:
  /// **'oznaczone wyposażenie'**
  String get vacationDoneEquipment;

  /// No description provided for @vacationDoneLongVisit.
  ///
  /// In pl, this message translates to:
  /// **'umówiona kontrola w połowie wyjazdu'**
  String get vacationDoneLongVisit;

  /// No description provided for @vacationDoneEmergencyContact.
  ///
  /// In pl, this message translates to:
  /// **'zostawiony numer kontaktowy i instrukcja alarmowa'**
  String get vacationDoneEmergencyContact;

  /// No description provided for @vacationCaretakerDetailsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Informacje dla opiekuna'**
  String get vacationCaretakerDetailsTitle;

  /// No description provided for @vacationPhoneLabel.
  ///
  /// In pl, this message translates to:
  /// **'Numer telefonu alarmowego'**
  String get vacationPhoneLabel;

  /// No description provided for @vacationNotesLabel.
  ///
  /// In pl, this message translates to:
  /// **'Dodatkowe uwagi / karmienie'**
  String get vacationNotesLabel;

  /// No description provided for @vacationInstructionNotes.
  ///
  /// In pl, this message translates to:
  /// **'Dodatkowe uwagi: {notes}'**
  String vacationInstructionNotes(String notes);

  /// No description provided for @vacationInstructionDaily.
  ///
  /// In pl, this message translates to:
  /// **'Każdego dnia sprawdź, czy ryby oddychają normalnie, filtr pracuje i grzałka świeci tak jak zwykle. Nie zmieniaj ustawień.'**
  String get vacationInstructionDaily;

  /// No description provided for @vacationInstructionFeeding.
  ///
  /// In pl, this message translates to:
  /// **'Karmienie:'**
  String get vacationInstructionFeeding;

  /// No description provided for @vacationInstructionFeedShort.
  ///
  /// In pl, this message translates to:
  /// **'Krótki wyjazd: użyj wyłącznie jednej przygotowanej porcji dziennie. Brak karmy przez 1–2 dni jest zwykle bezpieczniejszy niż przekarmienie.'**
  String get vacationInstructionFeedShort;

  /// No description provided for @vacationInstructionFeedWeek.
  ///
  /// In pl, this message translates to:
  /// **'Tydzień: podaj tylko porcję oznaczoną dla danego dnia. Jeśli ryby odmawiają jedzenia, nie dodawaj więcej.'**
  String get vacationInstructionFeedWeek;

  /// No description provided for @vacationInstructionFeedLong.
  ///
  /// In pl, this message translates to:
  /// **'Dłuższy wyjazd: karm tak samo, małymi porcjami. Przyjedź lub poproś kogoś o kontrolę akwarium w połowie wyjazdu.'**
  String get vacationInstructionFeedLong;

  /// No description provided for @vacationInstructionEmergency.
  ///
  /// In pl, this message translates to:
  /// **'Jeśli filtr przestał pracować, woda jest wyraźnie mętna albo wiele ryb przebywa przy powierzchni: nie przelewaj całej wody. Zadzwoń od razu.'**
  String get vacationInstructionEmergency;

  /// No description provided for @vacationInstructionContact.
  ///
  /// In pl, this message translates to:
  /// **'Numer alarmowy właściciela: {phone}'**
  String vacationInstructionContact(String phone);

  /// No description provided for @invalidWaterChangeAmount.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz dodatnią wartość. Procent nie może przekraczać 100%, a litry nie mogą przekraczać pojemności netto akwarium.'**
  String get invalidWaterChangeAmount;

  /// No description provided for @daysCount.
  ///
  /// In pl, this message translates to:
  /// **'{count, plural, =1{1 dzień} other{{count} dni}}'**
  String daysCount(int count);

  /// No description provided for @freshWater.
  ///
  /// In pl, this message translates to:
  /// **'Woda świeża'**
  String get freshWater;

  /// No description provided for @timeForWaterChange.
  ///
  /// In pl, this message translates to:
  /// **'Czas na podmianę'**
  String get timeForWaterChange;

  /// No description provided for @recentParameters.
  ///
  /// In pl, this message translates to:
  /// **'Ostatnie parametry'**
  String get recentParameters;

  /// No description provided for @quickActions.
  ///
  /// In pl, this message translates to:
  /// **'Szybkie akcje'**
  String get quickActions;

  /// No description provided for @dashboardQuickMeasure.
  ///
  /// In pl, this message translates to:
  /// **'Pomiar'**
  String get dashboardQuickMeasure;

  /// No description provided for @dashboardQuickWaterChange.
  ///
  /// In pl, this message translates to:
  /// **'Podmiana'**
  String get dashboardQuickWaterChange;

  /// No description provided for @dashboardQuickAi.
  ///
  /// In pl, this message translates to:
  /// **'Skaner AI'**
  String get dashboardQuickAi;

  /// No description provided for @dashboardFullSchedule.
  ///
  /// In pl, this message translates to:
  /// **'Pełny harmonogram'**
  String get dashboardFullSchedule;

  /// No description provided for @dashboardAllGood.
  ///
  /// In pl, this message translates to:
  /// **'Priorytety pod kontrolą'**
  String get dashboardAllGood;

  /// No description provided for @dashboardAllGoodDescription.
  ///
  /// In pl, this message translates to:
  /// **'Podstawowe czynności są aktualne. Możesz kontynuować regularną obsługę zbiornika.'**
  String get dashboardAllGoodDescription;

  /// No description provided for @dashboardPriorityNoTest.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj pierwszy pomiar'**
  String get dashboardPriorityNoTest;

  /// No description provided for @dashboardPriorityNoTestDescription.
  ///
  /// In pl, this message translates to:
  /// **'Brakuje aktualnych parametrów do oceny kondycji zbiornika.'**
  String get dashboardPriorityNoTestDescription;

  /// No description provided for @dashboardReviewAction.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdź parametry'**
  String get dashboardReviewAction;

  /// No description provided for @dashboardSetupGuideTitle.
  ///
  /// In pl, this message translates to:
  /// **'Uzupełnij podstawową konfigurację'**
  String get dashboardSetupGuideTitle;

  /// No description provided for @dashboardSetupGuideSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Rozwiń, aby przejść przez krótkie kroki konfiguracji akwarium.'**
  String get dashboardSetupGuideSubtitle;

  /// No description provided for @openAquariumDetailsAction.
  ///
  /// In pl, this message translates to:
  /// **'Otwórz dane zbiornika'**
  String get openAquariumDetailsAction;

  /// No description provided for @enterWaterTest.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz wyniki testu wody'**
  String get enterWaterTest;

  /// No description provided for @saveTankParameters.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz aktualne parametry zbiornika'**
  String get saveTankParameters;

  /// No description provided for @addWaterChange.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj podmianę wody'**
  String get addWaterChange;

  /// No description provided for @saveVolumeAndNote.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz litraż i notatkę'**
  String get saveVolumeAndNote;

  /// No description provided for @historyOfTank.
  ///
  /// In pl, this message translates to:
  /// **'HISTORIA ZBIORNIKA'**
  String get historyOfTank;

  /// No description provided for @journalSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Pełna historia opieki nad akwarium.'**
  String get journalSubtitle;

  /// No description provided for @recentEntries.
  ///
  /// In pl, this message translates to:
  /// **'Ostatnie wpisy'**
  String get recentEntries;

  /// No description provided for @showOlderEntries.
  ///
  /// In pl, this message translates to:
  /// **'Pokaż starsze wpisy'**
  String get showOlderEntries;

  /// No description provided for @archivedTank.
  ///
  /// In pl, this message translates to:
  /// **'Archiwalne'**
  String get archivedTank;

  /// No description provided for @endDateLabel.
  ///
  /// In pl, this message translates to:
  /// **'Data likwidacji'**
  String get endDateLabel;

  /// No description provided for @archivedHistoryNotice.
  ///
  /// In pl, this message translates to:
  /// **'To akwarium jest archiwalne. Przeglądasz jego historię; dodawanie pomiarów i podmian jest wyłączone.'**
  String get archivedHistoryNotice;

  /// No description provided for @archivedEndDate.
  ///
  /// In pl, this message translates to:
  /// **'Archiwalne · {date}'**
  String archivedEndDate(String date);

  /// No description provided for @journalEmpty.
  ///
  /// In pl, this message translates to:
  /// **'Dziennik jest jeszcze pusty'**
  String get journalEmpty;

  /// No description provided for @addFirstWaterEntry.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj pierwszy test wody lub podmianę.'**
  String get addFirstWaterEntry;

  /// No description provided for @toolsCenter.
  ///
  /// In pl, this message translates to:
  /// **'CENTRUM NARZĘDZI'**
  String get toolsCenter;

  /// No description provided for @toolsSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Praktyczne funkcje dla każdego akwarysty.'**
  String get toolsSubtitle;

  /// No description provided for @account.
  ///
  /// In pl, this message translates to:
  /// **'TWOJE KONTO'**
  String get account;

  /// No description provided for @profileTitle.
  ///
  /// In pl, this message translates to:
  /// **'Profil i PRO'**
  String get profileTitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Zarządzaj akwarium oraz ustawieniami konta.'**
  String get profileSubtitle;

  /// No description provided for @aquariumName.
  ///
  /// In pl, this message translates to:
  /// **'Nazwa'**
  String get aquariumName;

  /// No description provided for @tankDetails.
  ///
  /// In pl, this message translates to:
  /// **'112 litrów · Roślinne'**
  String get tankDetails;

  /// No description provided for @notificationsSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Przypomnienia o testach i podmianach'**
  String get notificationsSubtitle;

  /// No description provided for @syncData.
  ///
  /// In pl, this message translates to:
  /// **'Synchronizacja danych'**
  String get syncData;

  /// No description provided for @syncSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Przygotowane pod Firebase lub Supabase'**
  String get syncSubtitle;

  /// No description provided for @syncComingSoon.
  ///
  /// In pl, this message translates to:
  /// **'Synchronizacja zostanie podłączona w kolejnym etapie'**
  String get syncComingSoon;

  /// No description provided for @logOut.
  ///
  /// In pl, this message translates to:
  /// **'Wyloguj się'**
  String get logOut;

  /// No description provided for @logOutSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Zakończ bieżącą sesję na tym urządzeniu'**
  String get logOutSubtitle;

  /// No description provided for @cancel.
  ///
  /// In pl, this message translates to:
  /// **'Anuluj'**
  String get cancel;

  /// No description provided for @add.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj'**
  String get add;

  /// No description provided for @netVolume.
  ///
  /// In pl, this message translates to:
  /// **'Pojemność netto'**
  String get netVolume;

  /// No description provided for @grossVolume.
  ///
  /// In pl, this message translates to:
  /// **'Pojemność brutto'**
  String get grossVolume;

  /// No description provided for @setupDateLabel.
  ///
  /// In pl, this message translates to:
  /// **'Data założenia'**
  String get setupDateLabel;

  /// No description provided for @tankType.
  ///
  /// In pl, this message translates to:
  /// **'Typ zbiornika'**
  String get tankType;

  /// No description provided for @freshwater.
  ///
  /// In pl, this message translates to:
  /// **'Słodkowodne'**
  String get freshwater;

  /// No description provided for @saltwater.
  ///
  /// In pl, this message translates to:
  /// **'Morskie'**
  String get saltwater;

  /// No description provided for @brackish.
  ///
  /// In pl, this message translates to:
  /// **'Brackawe'**
  String get brackish;

  /// No description provided for @netVolumeShort.
  ///
  /// In pl, this message translates to:
  /// **'{volume} l netto'**
  String netVolumeShort(num volume);

  /// No description provided for @litersCount.
  ///
  /// In pl, this message translates to:
  /// **'{volume} litrów'**
  String litersCount(num volume);

  /// No description provided for @inhabitantsCount.
  ///
  /// In pl, this message translates to:
  /// **'{count, plural, =0{0 mieszkańców} =1{1 mieszkańiec} few{{count} mieszkańców} many{{count} mieszkańców} other{{count} mieszkańców}}'**
  String inhabitantsCount(int count);

  /// No description provided for @save.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz'**
  String get save;

  /// No description provided for @volume.
  ///
  /// In pl, this message translates to:
  /// **'Objętość'**
  String get volume;

  /// No description provided for @note.
  ///
  /// In pl, this message translates to:
  /// **'Notatka'**
  String get note;

  /// No description provided for @newActivity.
  ///
  /// In pl, this message translates to:
  /// **'Nowa czynność'**
  String get newActivity;

  /// No description provided for @title.
  ///
  /// In pl, this message translates to:
  /// **'Tytuł'**
  String get title;

  /// No description provided for @activityType.
  ///
  /// In pl, this message translates to:
  /// **'Typ czynności'**
  String get activityType;

  /// No description provided for @waterReplaced.
  ///
  /// In pl, this message translates to:
  /// **'Podmieniona woda'**
  String get waterReplaced;

  /// No description provided for @liters.
  ///
  /// In pl, this message translates to:
  /// **'litrów'**
  String get liters;

  /// No description provided for @diagnosisSaved.
  ///
  /// In pl, this message translates to:
  /// **'Diagnoza została zapisana w dzienniku'**
  String get diagnosisSaved;

  /// No description provided for @saveToJournal.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz do Dziennika'**
  String get saveToJournal;

  /// No description provided for @tanksAndStock.
  ///
  /// In pl, this message translates to:
  /// **'Akwaria i obsada'**
  String get tanksAndStock;

  /// No description provided for @tanksAndStockDescription.
  ///
  /// In pl, this message translates to:
  /// **'Przełącz zbiornik i zarządzaj fauną oraz florą.'**
  String get tanksAndStockDescription;

  /// No description provided for @openManagement.
  ///
  /// In pl, this message translates to:
  /// **'Otwórz zarządzanie'**
  String get openManagement;

  /// No description provided for @waterTests.
  ///
  /// In pl, this message translates to:
  /// **'Testy wody'**
  String get waterTests;

  /// No description provided for @waterTestsDescription.
  ///
  /// In pl, this message translates to:
  /// **'Zapisuj pH, NO3, PO4, Fe, KH, GH i temperaturę.'**
  String get waterTestsDescription;

  /// No description provided for @openTests.
  ///
  /// In pl, this message translates to:
  /// **'Otwórz testy'**
  String get openTests;

  /// No description provided for @knowledgeBase.
  ///
  /// In pl, this message translates to:
  /// **'Baza wiedzy i Atlas'**
  String get knowledgeBase;

  /// No description provided for @knowledgeBaseDescription.
  ///
  /// In pl, this message translates to:
  /// **'Poznaj ryby, rośliny i sposoby walki z glonami.'**
  String get knowledgeBaseDescription;

  /// No description provided for @openAtlas.
  ///
  /// In pl, this message translates to:
  /// **'Otwórz Atlas'**
  String get openAtlas;

  /// No description provided for @fertilizerCalculator.
  ///
  /// In pl, this message translates to:
  /// **'Kalkulator nawożenia'**
  String get fertilizerCalculator;

  /// No description provided for @fertilizerDescription.
  ///
  /// In pl, this message translates to:
  /// **'Oblicz dawki dzienne i tygodniowe dla zbiornika.'**
  String get fertilizerDescription;

  /// No description provided for @openCalculator.
  ///
  /// In pl, this message translates to:
  /// **'Otwórz kalkulator'**
  String get openCalculator;

  /// No description provided for @calculatorsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Kalkulatory akwarystyczne'**
  String get calculatorsTitle;

  /// No description provided for @volumeTab.
  ///
  /// In pl, this message translates to:
  /// **'Objętość'**
  String get volumeTab;

  /// No description provided for @co2Tab.
  ///
  /// In pl, this message translates to:
  /// **'CO2'**
  String get co2Tab;

  /// No description provided for @fertilizersTab.
  ///
  /// In pl, this message translates to:
  /// **'Nawozy'**
  String get fertilizersTab;

  /// No description provided for @biologicalProductsTab.
  ///
  /// In pl, this message translates to:
  /// **'Bakterie / preparaty biologiczne'**
  String get biologicalProductsTab;

  /// No description provided for @biologicalProductsDescription.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj start bakterii, suplement biologiczny lub preparat do filtracji.'**
  String get biologicalProductsDescription;

  /// No description provided for @biologicalEntryDefaultTitle.
  ///
  /// In pl, this message translates to:
  /// **'Uzupełnienie bakterii'**
  String get biologicalEntryDefaultTitle;

  /// No description provided for @biologicalEntryAdded.
  ///
  /// In pl, this message translates to:
  /// **'Zapisano preparat biologiczny w dzienniku.'**
  String get biologicalEntryAdded;

  /// No description provided for @biologicalProductLabel.
  ///
  /// In pl, this message translates to:
  /// **'Nazwa preparatu biologicznego'**
  String get biologicalProductLabel;

  /// No description provided for @biologicalDoseLabel.
  ///
  /// In pl, this message translates to:
  /// **'Dawka'**
  String get biologicalDoseLabel;

  /// No description provided for @biologicalUnitLabel.
  ///
  /// In pl, this message translates to:
  /// **'Jednostka'**
  String get biologicalUnitLabel;

  /// No description provided for @biologicalProductRequired.
  ///
  /// In pl, this message translates to:
  /// **'Podaj nazwę preparatu biologicznego.'**
  String get biologicalProductRequired;

  /// No description provided for @waterTreatmentTab.
  ///
  /// In pl, this message translates to:
  /// **'Uzdatniacze / kondycjonery wody'**
  String get waterTreatmentTab;

  /// No description provided for @waterTreatmentDescription.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz uzdatniacz, stabilizator wody lub neutralizator chloru.'**
  String get waterTreatmentDescription;

  /// No description provided for @waterTreatmentDefaultTitle.
  ///
  /// In pl, this message translates to:
  /// **'Uzdatnienie wody'**
  String get waterTreatmentDefaultTitle;

  /// No description provided for @waterTreatmentAdded.
  ///
  /// In pl, this message translates to:
  /// **'Zapisano uzdatniacz w dzienniku.'**
  String get waterTreatmentAdded;

  /// No description provided for @waterTreatmentProductLabel.
  ///
  /// In pl, this message translates to:
  /// **'Nazwa uzdatniacza'**
  String get waterTreatmentProductLabel;

  /// No description provided for @waterTreatmentProductRequired.
  ///
  /// In pl, this message translates to:
  /// **'Podaj nazwę uzdatniacza.'**
  String get waterTreatmentProductRequired;

  /// No description provided for @addAnotherPreparation.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj kolejny preparat'**
  String get addAnotherPreparation;

  /// No description provided for @preparationNumber.
  ///
  /// In pl, this message translates to:
  /// **'Preparat {number}'**
  String preparationNumber(int number);

  /// No description provided for @preparationProductLabel.
  ///
  /// In pl, this message translates to:
  /// **'Nazwa preparatu'**
  String get preparationProductLabel;

  /// No description provided for @usedPreparations.
  ///
  /// In pl, this message translates to:
  /// **'Użyte preparaty'**
  String get usedPreparations;

  /// No description provided for @chlorineParameterLabel.
  ///
  /// In pl, this message translates to:
  /// **'Chlor'**
  String get chlorineParameterLabel;

  /// No description provided for @chlorineNonDetectableTarget.
  ///
  /// In pl, this message translates to:
  /// **'Chlor w wodzie dolanej do akwarium powinien być niewykrywalny.'**
  String get chlorineNonDetectableTarget;

  /// No description provided for @dashboardWaterFreshness.
  ///
  /// In pl, this message translates to:
  /// **'{days, plural, =0{Ostatnia podmiana: dzisiaj} =1{Ostatnia podmiana: 1 dzień temu} other{Ostatnia podmiana: {days} dni temu}}'**
  String dashboardWaterFreshness(int days);

  /// No description provided for @dashboardWaterStatusFresh.
  ///
  /// In pl, this message translates to:
  /// **'Woda świeża'**
  String get dashboardWaterStatusFresh;

  /// No description provided for @dashboardWaterStatusFreshDescription.
  ///
  /// In pl, this message translates to:
  /// **'Podmiana nie jest teraz potrzebna.'**
  String get dashboardWaterStatusFreshDescription;

  /// No description provided for @dashboardWaterStatusApproaching.
  ///
  /// In pl, this message translates to:
  /// **'Termin podmiany się zbliża'**
  String get dashboardWaterStatusApproaching;

  /// No description provided for @dashboardWaterStatusApproachingDescription.
  ///
  /// In pl, this message translates to:
  /// **'Przygotuj kolejną podmianę wody.'**
  String get dashboardWaterStatusApproachingDescription;

  /// No description provided for @dashboardWaterStatusApproachingTomorrow.
  ///
  /// In pl, this message translates to:
  /// **'Planowana podmiana jutro.'**
  String get dashboardWaterStatusApproachingTomorrow;

  /// No description provided for @dashboardWaterStatusApproachingDays.
  ///
  /// In pl, this message translates to:
  /// **'Planowana podmiana za około {days} dni.'**
  String dashboardWaterStatusApproachingDays(int days);

  /// No description provided for @dashboardWaterStatusDue.
  ///
  /// In pl, this message translates to:
  /// **'Podmiana wskazana'**
  String get dashboardWaterStatusDue;

  /// No description provided for @dashboardWaterStatusDueDescription.
  ///
  /// In pl, this message translates to:
  /// **'Od ostatniej podmiany minęło {days} dni. Zaplanuj ją w najbliższym czasie.'**
  String dashboardWaterStatusDueDescription(int days);

  /// No description provided for @dashboardWaterStatusMissing.
  ///
  /// In pl, this message translates to:
  /// **'Brak zapisanej podmiany. Dodaj ostatnią datę lub wykonaj podmianę.'**
  String get dashboardWaterStatusMissing;

  /// No description provided for @dashboardWaterStatusOverdue.
  ///
  /// In pl, this message translates to:
  /// **'Podmiana zaległa'**
  String get dashboardWaterStatusOverdue;

  /// No description provided for @dashboardWaterStatusOverdueDescription.
  ///
  /// In pl, this message translates to:
  /// **'Minęło {days} dni od ostatniej podmiany. Warto sprawdzić parametry i odświeżyć wodę.'**
  String dashboardWaterStatusOverdueDescription(int days);

  /// No description provided for @dashboardWeekTasks.
  ///
  /// In pl, this message translates to:
  /// **'Najbliższe 7 dni'**
  String get dashboardWeekTasks;

  /// No description provided for @quickPreparations.
  ///
  /// In pl, this message translates to:
  /// **'Preparaty'**
  String get quickPreparations;

  /// No description provided for @volumeCalculator.
  ///
  /// In pl, this message translates to:
  /// **'Objętość zbiornika'**
  String get volumeCalculator;

  /// No description provided for @volumeCalculatorSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Porównaj pojemność brutto z realną ilością wody.'**
  String get volumeCalculatorSubtitle;

  /// No description provided for @length.
  ///
  /// In pl, this message translates to:
  /// **'Długość'**
  String get length;

  /// No description provided for @width.
  ///
  /// In pl, this message translates to:
  /// **'Szerokość'**
  String get width;

  /// No description provided for @height.
  ///
  /// In pl, this message translates to:
  /// **'Wysokość'**
  String get height;

  /// No description provided for @glassThickness.
  ///
  /// In pl, this message translates to:
  /// **'Grubość szkła'**
  String get glassThickness;

  /// No description provided for @substrateThickness.
  ///
  /// In pl, this message translates to:
  /// **'Grubość podłoża'**
  String get substrateThickness;

  /// No description provided for @decorationsAndEquipment.
  ///
  /// In pl, this message translates to:
  /// **'Dekoracje i sprzęt'**
  String get decorationsAndEquipment;

  /// No description provided for @saveNetDefault.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz netto jako domyślne'**
  String get saveNetDefault;

  /// No description provided for @co2Calculator.
  ///
  /// In pl, this message translates to:
  /// **'Kalkulator CO2'**
  String get co2Calculator;

  /// No description provided for @co2CalculatorSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz pH i KH, aby sprawdzić stężenie rozpuszczonego CO2.'**
  String get co2CalculatorSubtitle;

  /// No description provided for @fertilizerCalculatorTitle.
  ///
  /// In pl, this message translates to:
  /// **'Dawkowanie nawozów'**
  String get fertilizerCalculatorTitle;

  /// No description provided for @fertilizerCalculatorSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdź, ile pierwiastka wnosi każdy mililitr roztworu.'**
  String get fertilizerCalculatorSubtitle;

  /// No description provided for @netCapacity.
  ///
  /// In pl, this message translates to:
  /// **'Pojemność netto'**
  String get netCapacity;

  /// No description provided for @solutionCapacity.
  ///
  /// In pl, this message translates to:
  /// **'Pojemność roztworu'**
  String get solutionCapacity;

  /// No description provided for @saltAmount.
  ///
  /// In pl, this message translates to:
  /// **'Wsypana sól'**
  String get saltAmount;

  /// No description provided for @baseSalt.
  ///
  /// In pl, this message translates to:
  /// **'Sól bazowa'**
  String get baseSalt;

  /// No description provided for @weeklyTarget.
  ///
  /// In pl, this message translates to:
  /// **'Cel tygodniowy'**
  String get weeklyTarget;

  /// No description provided for @freshWaterLastChange.
  ///
  /// In pl, this message translates to:
  /// **'Woda jest świeża. Ostatnia podmiana była {count} dni temu.'**
  String freshWaterLastChange(int count);

  /// No description provided for @scheduleNextChange.
  ///
  /// In pl, this message translates to:
  /// **'Czas zaplanować kolejną podmianę wody.'**
  String get scheduleNextChange;

  /// No description provided for @noSavedMeasurements.
  ///
  /// In pl, this message translates to:
  /// **'Brak zapisanych pomiarów'**
  String get noSavedMeasurements;

  /// No description provided for @addFirstTestTrack.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj pierwszy test, aby śledzić kondycję wody.'**
  String get addFirstTestTrack;

  /// No description provided for @addFirstMeasurement.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj pierwszy pomiar'**
  String get addFirstMeasurement;

  /// No description provided for @actualWaterVolume.
  ///
  /// In pl, this message translates to:
  /// **'Rzeczywista objętość wody'**
  String get actualWaterVolume;

  /// No description provided for @netWater.
  ///
  /// In pl, this message translates to:
  /// **'Woda netto'**
  String get netWater;

  /// No description provided for @substrate.
  ///
  /// In pl, this message translates to:
  /// **'Podłoże'**
  String get substrate;

  /// No description provided for @grossVolumeValue.
  ///
  /// In pl, this message translates to:
  /// **'Brutto: {value} l'**
  String grossVolumeValue(String value);

  /// No description provided for @rocksWood.
  ///
  /// In pl, this message translates to:
  /// **'Skały / drewno'**
  String get rocksWood;

  /// No description provided for @glass.
  ///
  /// In pl, this message translates to:
  /// **'Szkło'**
  String get glass;

  /// No description provided for @estimatedTotalWeight.
  ///
  /// In pl, this message translates to:
  /// **'Szacowany ciężar całkowity: {value} kg'**
  String estimatedTotalWeight(String value);

  /// No description provided for @co2Low.
  ///
  /// In pl, this message translates to:
  /// **'Niedobór CO2 - słaby wzrost roślin'**
  String get co2Low;

  /// No description provided for @co2Optimal.
  ///
  /// In pl, this message translates to:
  /// **'Poziom optymalny - bezpieczny dla ryb'**
  String get co2Optimal;

  /// No description provided for @co2High.
  ///
  /// In pl, this message translates to:
  /// **'Nadmiar CO2 - ryzyko przyduchy dla ryb'**
  String get co2High;

  /// No description provided for @co2Deficit.
  ///
  /// In pl, this message translates to:
  /// **'niedobór'**
  String get co2Deficit;

  /// No description provided for @co2Optimum.
  ///
  /// In pl, this message translates to:
  /// **'optimum'**
  String get co2Optimum;

  /// No description provided for @co2Risk.
  ///
  /// In pl, this message translates to:
  /// **'ryzyko'**
  String get co2Risk;

  /// No description provided for @proActive.
  ///
  /// In pl, this message translates to:
  /// **'Akwarysta PRO (aktywny)'**
  String get proActive;

  /// No description provided for @proName.
  ///
  /// In pl, this message translates to:
  /// **'Akwarysta PRO'**
  String get proName;

  /// No description provided for @allPremiumUnlocked.
  ///
  /// In pl, this message translates to:
  /// **'Wszystkie funkcje premium są odblokowane'**
  String get allPremiumUnlocked;

  /// No description provided for @unlockPremium.
  ///
  /// In pl, this message translates to:
  /// **'Odblokuj AI, wykresy i nielimitowane akwaria.'**
  String get unlockPremium;

  /// No description provided for @proPlanUnlimitedAquariums.
  ///
  /// In pl, this message translates to:
  /// **'Plan PRO: nielimitowana liczba akwariów'**
  String get proPlanUnlimitedAquariums;

  /// No description provided for @knowledgeBaseTitle.
  ///
  /// In pl, this message translates to:
  /// **'Baza wiedzy i Atlas'**
  String get knowledgeBaseTitle;

  /// No description provided for @knowledgeBaseDesc.
  ///
  /// In pl, this message translates to:
  /// **'Poznaj ryby, rośliny i metody zwalczania glonów.'**
  String get knowledgeBaseDesc;

  /// No description provided for @fertilizerCalcTitle.
  ///
  /// In pl, this message translates to:
  /// **'Kalkulator nawozów'**
  String get fertilizerCalcTitle;

  /// No description provided for @fertilizerCalcDesc.
  ///
  /// In pl, this message translates to:
  /// **'Oblicz dzienne i tygodniowe dawki dla swojego akwarium.'**
  String get fertilizerCalcDesc;

  /// No description provided for @aquaristProActive.
  ///
  /// In pl, this message translates to:
  /// **'Akwarysta PRO (aktywny)'**
  String get aquaristProActive;

  /// No description provided for @allFeaturesUnlocked.
  ///
  /// In pl, this message translates to:
  /// **'Wszystkie funkcje premium są odblokowane'**
  String get allFeaturesUnlocked;

  /// No description provided for @navTools.
  ///
  /// In pl, this message translates to:
  /// **'Narzędzia'**
  String get navTools;

  /// No description provided for @navJournal.
  ///
  /// In pl, this message translates to:
  /// **'Dziennik'**
  String get navJournal;

  /// No description provided for @navDashboard.
  ///
  /// In pl, this message translates to:
  /// **'Pulpit'**
  String get navDashboard;

  /// No description provided for @navProfile.
  ///
  /// In pl, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @tabTimeline.
  ///
  /// In pl, this message translates to:
  /// **'Oś czasu'**
  String get tabTimeline;

  /// No description provided for @tabCalendar.
  ///
  /// In pl, this message translates to:
  /// **'Kalendarz'**
  String get tabCalendar;

  /// No description provided for @forToday.
  ///
  /// In pl, this message translates to:
  /// **'Na dziś'**
  String get forToday;

  /// No description provided for @selectedDay.
  ///
  /// In pl, this message translates to:
  /// **'Wybrany dzień'**
  String get selectedDay;

  /// No description provided for @aiScannerTitle.
  ///
  /// In pl, this message translates to:
  /// **'Skaner AI ryb i roślin'**
  String get aiScannerTitle;

  /// No description provided for @aiScannerDesc.
  ///
  /// In pl, this message translates to:
  /// **'Rozpoznaj gatunek ze zdjęcia i poznaj jego wymagania.'**
  String get aiScannerDesc;

  /// No description provided for @tryPro.
  ///
  /// In pl, this message translates to:
  /// **'Subskrybuj'**
  String get tryPro;

  /// No description provided for @algaeAssistantTitle.
  ///
  /// In pl, this message translates to:
  /// **'Asystent glonów'**
  String get algaeAssistantTitle;

  /// No description provided for @algaeAssistantDesc.
  ///
  /// In pl, this message translates to:
  /// **'Zdiagnozuj problem i otrzymaj plan działania.'**
  String get algaeAssistantDesc;

  /// No description provided for @startDiagnosis.
  ///
  /// In pl, this message translates to:
  /// **'Rozpocznij diagnozę'**
  String get startDiagnosis;

  /// No description provided for @timeline.
  ///
  /// In pl, this message translates to:
  /// **'Oś czasu'**
  String get timeline;

  /// No description provided for @calendar.
  ///
  /// In pl, this message translates to:
  /// **'Kalendarz'**
  String get calendar;

  /// No description provided for @allEntries.
  ///
  /// In pl, this message translates to:
  /// **'Wszystkie'**
  String get allEntries;

  /// No description provided for @noEntriesForFilter.
  ///
  /// In pl, this message translates to:
  /// **'Brak wpisów dla wybranego filtra.'**
  String get noEntriesForFilter;

  /// No description provided for @searchAtlas.
  ///
  /// In pl, this message translates to:
  /// **'Szukaj w Atlasie'**
  String get searchAtlas;

  /// No description provided for @knowledgeForStableTank.
  ///
  /// In pl, this message translates to:
  /// **'Wiedza dla stabilnego zbiornika'**
  String get knowledgeForStableTank;

  /// No description provided for @proPaywallTitle.
  ///
  /// In pl, this message translates to:
  /// **'Odblokuj Pełny Potencjał Akwarysta PRO'**
  String get proPaywallTitle;

  /// No description provided for @proPaywallSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Spokojniejsza opieka nad akwarium dzięki funkcjom dla wymagających zbiorników.'**
  String get proPaywallSubtitle;

  /// No description provided for @featureUnlimitedCharts.
  ///
  /// In pl, this message translates to:
  /// **'Nielimitowane wykresy i historia parametrów'**
  String get featureUnlimitedCharts;

  /// No description provided for @featureFertilizerCalc.
  ///
  /// In pl, this message translates to:
  /// **'Kalkulator nawożenia i receptury soli'**
  String get featureFertilizerCalc;

  /// No description provided for @featureReminders.
  ///
  /// In pl, this message translates to:
  /// **'Przypomnienia SMS i Push'**
  String get featureReminders;

  /// No description provided for @featureExportPdf.
  ///
  /// In pl, this message translates to:
  /// **'Eksport raportów do PDF'**
  String get featureExportPdf;

  /// No description provided for @trial7Days.
  ///
  /// In pl, this message translates to:
  /// **'Wypróbuj PRO przez 7 dni za darmo'**
  String get trial7Days;

  /// No description provided for @maybeLater.
  ///
  /// In pl, this message translates to:
  /// **'Później'**
  String get maybeLater;

  /// No description provided for @algaeQuestion.
  ///
  /// In pl, this message translates to:
  /// **'Co widzisz w akwarium?'**
  String get algaeQuestion;

  /// No description provided for @algaeBba.
  ///
  /// In pl, this message translates to:
  /// **'Krasnorosty / BBA'**
  String get algaeBba;

  /// No description provided for @algaeGreen.
  ///
  /// In pl, this message translates to:
  /// **'Zielenice'**
  String get algaeGreen;

  /// No description provided for @algaeCyanobacteria.
  ///
  /// In pl, this message translates to:
  /// **'Sinice / cyjanobakterie'**
  String get algaeCyanobacteria;

  /// No description provided for @algaeDiatoms.
  ///
  /// In pl, this message translates to:
  /// **'Okrzemki'**
  String get algaeDiatoms;

  /// No description provided for @algaeDust.
  ///
  /// In pl, this message translates to:
  /// **'Pył na szybie'**
  String get algaeDust;

  /// No description provided for @algaeThread.
  ///
  /// In pl, this message translates to:
  /// **'Nitkowate'**
  String get algaeThread;

  /// No description provided for @addAlgaePhotoOptional.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj zdjęcie glonu (opcjonalnie)'**
  String get addAlgaePhotoOptional;

  /// No description provided for @recentWaterParams.
  ///
  /// In pl, this message translates to:
  /// **'Ostatnie parametry wody'**
  String get recentWaterParams;

  /// No description provided for @paramsLoadedInfo.
  ///
  /// In pl, this message translates to:
  /// **'Wartości zostały wczytane z najnowszego testu. Możesz je poprawić przed analizą.'**
  String get paramsLoadedInfo;

  /// No description provided for @tankConditions.
  ///
  /// In pl, this message translates to:
  /// **'Warunki w akwarium'**
  String get tankConditions;

  /// No description provided for @lightHours.
  ///
  /// In pl, this message translates to:
  /// **'Światło'**
  String get lightHours;

  /// No description provided for @substrateType.
  ///
  /// In pl, this message translates to:
  /// **'Podłoże'**
  String get substrateType;

  /// No description provided for @gravelSand.
  ///
  /// In pl, this message translates to:
  /// **'Żwirek / piasek'**
  String get gravelSand;

  /// No description provided for @saveMeasurement.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz pomiar'**
  String get saveMeasurement;

  /// No description provided for @journalTitle.
  ///
  /// In pl, this message translates to:
  /// **'Dziennik akwarysty'**
  String get journalTitle;

  /// No description provided for @filterWaterChange.
  ///
  /// In pl, this message translates to:
  /// **'Podmiana wody'**
  String get filterWaterChange;

  /// No description provided for @filterFilter.
  ///
  /// In pl, this message translates to:
  /// **'Filtr'**
  String get filterFilter;

  /// No description provided for @filterTrimming.
  ///
  /// In pl, this message translates to:
  /// **'Przycinanie'**
  String get filterTrimming;

  /// No description provided for @filterMeds.
  ///
  /// In pl, this message translates to:
  /// **'Leki'**
  String get filterMeds;

  /// No description provided for @filterCleaning.
  ///
  /// In pl, this message translates to:
  /// **'Czyszczenie'**
  String get filterCleaning;

  /// No description provided for @upcomingTasks.
  ///
  /// In pl, this message translates to:
  /// **'Nadchodzące zadania'**
  String get upcomingTasks;

  /// No description provided for @noTasksForDay.
  ///
  /// In pl, this message translates to:
  /// **'Brak zadań na ten dzień.'**
  String get noTasksForDay;

  /// No description provided for @tanksAndStockTitle.
  ///
  /// In pl, this message translates to:
  /// **'Akwaria i obsada'**
  String get tanksAndStockTitle;

  /// No description provided for @aquariumManagementActions.
  ///
  /// In pl, this message translates to:
  /// **'Więcej narzędzi akwarium'**
  String get aquariumManagementActions;

  /// No description provided for @activeAquariumBadge.
  ///
  /// In pl, this message translates to:
  /// **'AKTYWNE'**
  String get activeAquariumBadge;

  /// No description provided for @editAquariumAction.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj zbiornik'**
  String get editAquariumAction;

  /// No description provided for @volumePerAnimal.
  ///
  /// In pl, this message translates to:
  /// **'L / zwierzę'**
  String get volumePerAnimal;

  /// No description provided for @addTank.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj akwarium'**
  String get addTank;

  /// No description provided for @addNewTank.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj nowe akwarium'**
  String get addNewTank;

  /// No description provided for @speciesCount.
  ///
  /// In pl, this message translates to:
  /// **'Gatunki'**
  String get speciesCount;

  /// No description provided for @itemCount.
  ///
  /// In pl, this message translates to:
  /// **'Sztuki'**
  String get itemCount;

  /// No description provided for @searchSpeciesOrVar.
  ///
  /// In pl, this message translates to:
  /// **'Szukaj gatunku lub odmiany'**
  String get searchSpeciesOrVar;

  /// No description provided for @noEntriesInCategory.
  ///
  /// In pl, this message translates to:
  /// **'Brak wpisów w tej kategorii.'**
  String get noEntriesInCategory;

  /// No description provided for @idealForYourTank.
  ///
  /// In pl, this message translates to:
  /// **'Idealne do Twojego akwarium'**
  String get idealForYourTank;

  /// No description provided for @co2Dosing.
  ///
  /// In pl, this message translates to:
  /// **'Podawanie CO2'**
  String get co2Dosing;

  /// No description provided for @includeCo2InDiagnosis.
  ///
  /// In pl, this message translates to:
  /// **'Uwzględnij instalację CO2 w diagnozie'**
  String get includeCo2InDiagnosis;

  /// No description provided for @diagnoseProblem.
  ///
  /// In pl, this message translates to:
  /// **'Zdiagnozuj problem'**
  String get diagnoseProblem;

  /// No description provided for @waterTestTitle.
  ///
  /// In pl, this message translates to:
  /// **'Test wody'**
  String get waterTestTitle;

  /// No description provided for @waterParameters.
  ///
  /// In pl, this message translates to:
  /// **'Parametry wody'**
  String get waterParameters;

  /// No description provided for @waterTestInfo.
  ///
  /// In pl, this message translates to:
  /// **'Pomiń niewykonane testy, pozostawiając pola puste. Wpisz co najmniej jeden parametr; pomiar zapisze się z aktualną datą i godziną.'**
  String get waterTestInfo;

  /// No description provided for @waterParameterConfigTitle.
  ///
  /// In pl, this message translates to:
  /// **'Parametry pomiarów wody'**
  String get waterParameterConfigTitle;

  /// No description provided for @waterParameterConfigDescription.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz, czego używasz. Wyłączone parametry nie będą pojawiać się w formularzu, na Pulpicie ani w ocenie kondycji.'**
  String get waterParameterConfigDescription;

  /// No description provided for @waterParameterConfigDefault.
  ///
  /// In pl, this message translates to:
  /// **'Pełny zestaw (ustawienie domyślne)'**
  String get waterParameterConfigDefault;

  /// No description provided for @waterParameterConfigCount.
  ///
  /// In pl, this message translates to:
  /// **'Aktywnych parametrów: {count}'**
  String waterParameterConfigCount(int count);

  /// No description provided for @waterPresetBasic.
  ///
  /// In pl, this message translates to:
  /// **'Podstawowy'**
  String get waterPresetBasic;

  /// No description provided for @waterPresetFull.
  ///
  /// In pl, this message translates to:
  /// **'Pełny'**
  String get waterPresetFull;

  /// No description provided for @waterPresetNone.
  ///
  /// In pl, this message translates to:
  /// **'Bez testów'**
  String get waterPresetNone;

  /// No description provided for @waterTestsDisabledHint.
  ///
  /// In pl, this message translates to:
  /// **'Testy wody są wyłączone dla tego zbiornika. Pulpit pozostaje skupiony na podmianach, zadaniach i preparatach.'**
  String get waterTestsDisabledHint;

  /// No description provided for @waterAtLeastOneParameter.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz co najmniej jeden parametr wody.'**
  String get waterAtLeastOneParameter;

  /// No description provided for @waterTestDeleteTitle.
  ///
  /// In pl, this message translates to:
  /// **'Usunąć test wody?'**
  String get waterTestDeleteTitle;

  /// No description provided for @waterTestDeletePrompt.
  ///
  /// In pl, this message translates to:
  /// **'Ten test wody i jego wpis w historii zostaną trwale usunięte.'**
  String get waterTestDeletePrompt;

  /// No description provided for @waterTestDeletedMessage.
  ///
  /// In pl, this message translates to:
  /// **'Test wody został usunięty.'**
  String get waterTestDeletedMessage;

  /// No description provided for @waterTestDeleteFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się usunąć testu wody. Spróbuj ponownie.'**
  String get waterTestDeleteFailed;

  /// No description provided for @dailyDose.
  ///
  /// In pl, this message translates to:
  /// **'Dawka dzienna'**
  String get dailyDose;

  /// No description provided for @weeklyDose.
  ///
  /// In pl, this message translates to:
  /// **'Dawka tygodniowa'**
  String get weeklyDose;

  /// No description provided for @addFishOrPlantPhoto.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj zdjęcie ryby lub rośliny'**
  String get addFishOrPlantPhoto;

  /// No description provided for @tapToSelectCameraOrGallery.
  ///
  /// In pl, this message translates to:
  /// **'Dotknij, aby wybrać Aparat lub Galerię'**
  String get tapToSelectCameraOrGallery;

  /// No description provided for @runRecognition.
  ///
  /// In pl, this message translates to:
  /// **'Uruchom rozpoznawanie'**
  String get runRecognition;

  /// No description provided for @smartDiagnosis.
  ///
  /// In pl, this message translates to:
  /// **'Inteligentna diagnoza'**
  String get smartDiagnosis;

  /// No description provided for @smartDiagnosisSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Wprowadź aktualne dane, aby otrzymać plan działania.'**
  String get smartDiagnosisSubtitle;

  /// No description provided for @currentPh.
  ///
  /// In pl, this message translates to:
  /// **'Aktualne pH'**
  String get currentPh;

  /// No description provided for @previousPh.
  ///
  /// In pl, this message translates to:
  /// **'pH z poprzedniego pomiaru'**
  String get previousPh;

  /// No description provided for @lightingTime.
  ///
  /// In pl, this message translates to:
  /// **'Czas świecenia'**
  String get lightingTime;

  /// No description provided for @runProDiagnosis.
  ///
  /// In pl, this message translates to:
  /// **'Uruchom diagnozę PRO'**
  String get runProDiagnosis;

  /// No description provided for @temperature.
  ///
  /// In pl, this message translates to:
  /// **'Temperatura'**
  String get temperature;

  /// No description provided for @changeAquariumTooltip.
  ///
  /// In pl, this message translates to:
  /// **'Zmień akwarium'**
  String get changeAquariumTooltip;

  /// No description provided for @notificationSettings.
  ///
  /// In pl, this message translates to:
  /// **'Ustawienia powiadomień'**
  String get notificationSettings;

  /// No description provided for @promoNotificationsToggleTitle.
  ///
  /// In pl, this message translates to:
  /// **'Nowości i promocje'**
  String get promoNotificationsToggleTitle;

  /// No description provided for @promoNotificationsToggleSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Zgadzam się na powiadomienia push o nowościach, ofertach i promocjach. Zgodę możesz w każdej chwili wycofać tym przełącznikiem.'**
  String get promoNotificationsToggleSubtitle;

  /// No description provided for @notificationDiagnosticsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Diagnostyka powiadomień'**
  String get notificationDiagnosticsTitle;

  /// No description provided for @refreshNotificationDiagnostics.
  ///
  /// In pl, this message translates to:
  /// **'Odśwież diagnostykę'**
  String get refreshNotificationDiagnostics;

  /// No description provided for @notificationPermissionStatus.
  ///
  /// In pl, this message translates to:
  /// **'Powiadomienia systemowe'**
  String get notificationPermissionStatus;

  /// No description provided for @exactAlarmPermissionStatus.
  ///
  /// In pl, this message translates to:
  /// **'Dokładne alarmy'**
  String get exactAlarmPermissionStatus;

  /// No description provided for @deviceTimezone.
  ///
  /// In pl, this message translates to:
  /// **'Strefa czasowa urządzenia'**
  String get deviceTimezone;

  /// No description provided for @pendingNotificationsCount.
  ///
  /// In pl, this message translates to:
  /// **'Zaplanowane powiadomienia'**
  String get pendingNotificationsCount;

  /// No description provided for @enableNotifications.
  ///
  /// In pl, this message translates to:
  /// **'Zezwól na powiadomienia'**
  String get enableNotifications;

  /// No description provided for @openSystemNotificationSettings.
  ///
  /// In pl, this message translates to:
  /// **'Ustawienia systemowe'**
  String get openSystemNotificationSettings;

  /// No description provided for @enableExactAlarms.
  ///
  /// In pl, this message translates to:
  /// **'Włącz dokładne alarmy'**
  String get enableExactAlarms;

  /// No description provided for @sendTestNotification.
  ///
  /// In pl, this message translates to:
  /// **'Wyślij test'**
  String get sendTestNotification;

  /// No description provided for @notificationPermissionDenied.
  ///
  /// In pl, this message translates to:
  /// **'Brak zgody na powiadomienia. Włącz ją w ustawieniach systemu.'**
  String get notificationPermissionDenied;

  /// No description provided for @notificationPermissionGranted.
  ///
  /// In pl, this message translates to:
  /// **'Zezwolenie na powiadomienia zostało przyznane.'**
  String get notificationPermissionGranted;

  /// No description provided for @exactAlarmPermissionDenied.
  ///
  /// In pl, this message translates to:
  /// **'Dokładne alarmy są nadal wyłączone. Powiadomienia mogą pojawić się z opóźnieniem.'**
  String get exactAlarmPermissionDenied;

  /// No description provided for @notificationTestScheduled.
  ///
  /// In pl, this message translates to:
  /// **'Powiadomienie testowe zostało zaplanowane na kilka sekund.'**
  String get notificationTestScheduled;

  /// No description provided for @notificationRemindersRestored.
  ///
  /// In pl, this message translates to:
  /// **'Odtworzono {count} powiadomień.'**
  String notificationRemindersRestored(int count);

  /// No description provided for @notificationRemindersRestoreFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się odtworzyć wszystkich zaplanowanych powiadomień.'**
  String get notificationRemindersRestoreFailed;

  /// No description provided for @notificationSettingsOpenFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się otworzyć ustawień systemowych.'**
  String get notificationSettingsOpenFailed;

  /// No description provided for @diagnosticActive.
  ///
  /// In pl, this message translates to:
  /// **'Aktywne'**
  String get diagnosticActive;

  /// No description provided for @diagnosticInactive.
  ///
  /// In pl, this message translates to:
  /// **'Nieaktywne'**
  String get diagnosticInactive;

  /// No description provided for @taskReminders.
  ///
  /// In pl, this message translates to:
  /// **'Przypomnienia o zadaniach'**
  String get taskReminders;

  /// No description provided for @taskRemindersSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Podmiany, filtr i pielęgnacja'**
  String get taskRemindersSubtitle;

  /// No description provided for @waterTestReminders.
  ///
  /// In pl, this message translates to:
  /// **'Pomiary wody'**
  String get waterTestReminders;

  /// No description provided for @waterTestRemindersSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Przypomnienie o regularnym teście'**
  String get waterTestRemindersSubtitle;

  /// No description provided for @weeklySummary.
  ///
  /// In pl, this message translates to:
  /// **'Tygodniowe podsumowanie'**
  String get weeklySummary;

  /// No description provided for @weeklySummarySubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Najważniejsze zmiany w akwarium'**
  String get weeklySummarySubtitle;

  /// No description provided for @proNotificationsNote.
  ///
  /// In pl, this message translates to:
  /// **'Powiadomienia PRO są aktywne dla tego urządzenia.'**
  String get proNotificationsNote;

  /// No description provided for @atlasSearchPlaceholder.
  ///
  /// In pl, this message translates to:
  /// **'np. neon, anubias, zielenice'**
  String get atlasSearchPlaceholder;

  /// No description provided for @proNotificationsRequired.
  ///
  /// In pl, this message translates to:
  /// **'Cykliczne harmonogramy i przypomnienia o opiece oznaczone PRO wymagają aktywnego planu PRO. Powiadomienia o nowościach i promocjach są dostępne także w planie Free.'**
  String get proNotificationsRequired;

  /// No description provided for @setProfileName.
  ///
  /// In pl, this message translates to:
  /// **'Ustaw imię profilu'**
  String get setProfileName;

  /// No description provided for @geminiApiKeyLabel.
  ///
  /// In pl, this message translates to:
  /// **'Klucz API Gemini'**
  String get geminiApiKeyLabel;

  /// No description provided for @aiScannerConfig.
  ///
  /// In pl, this message translates to:
  /// **'Konfiguracja skanera zdjęć AI'**
  String get aiScannerConfig;

  /// No description provided for @cloudBackupSyncTitle.
  ///
  /// In pl, this message translates to:
  /// **'Kopia w chmurze i synchronizacja'**
  String get cloudBackupSyncTitle;

  /// No description provided for @cloudBackupSyncSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Automatyczny zapis i tworzenie kopii zapasowej w chmurze'**
  String get cloudBackupSyncSubtitle;

  /// No description provided for @photoJournalTitle.
  ///
  /// In pl, this message translates to:
  /// **'Dziennik zdjęć'**
  String get photoJournalTitle;

  /// No description provided for @addFirstPhotoOfAquarium.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj pierwsze zdjęcie akwarium.'**
  String get addFirstPhotoOfAquarium;

  /// No description provided for @addPhoto.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj zdjęcie'**
  String get addPhoto;

  /// No description provided for @aquariumLivestockTitle.
  ///
  /// In pl, this message translates to:
  /// **'Obsada akwarium'**
  String get aquariumLivestockTitle;

  /// No description provided for @compatibilityPercent.
  ///
  /// In pl, this message translates to:
  /// **'{score}% kompatybilności'**
  String compatibilityPercent(int score);

  /// No description provided for @livestockWithinRange.
  ///
  /// In pl, this message translates to:
  /// **'Obsada mieści się w sprawdzonych zakresach.'**
  String get livestockWithinRange;

  /// No description provided for @noSpeciesAddedOpenAtlas.
  ///
  /// In pl, this message translates to:
  /// **'Brak dodanych gatunków. Otwórz atlas, aby dodać obsadę.'**
  String get noSpeciesAddedOpenAtlas;

  /// No description provided for @addSpecies.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj gatunek'**
  String get addSpecies;

  /// No description provided for @addSpeciesToStock.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj gatunek do obsady'**
  String get addSpeciesToStock;

  /// No description provided for @newReminder.
  ///
  /// In pl, this message translates to:
  /// **'Nowe przypomnienie'**
  String get newReminder;

  /// No description provided for @taskName.
  ///
  /// In pl, this message translates to:
  /// **'Nazwa zadania'**
  String get taskName;

  /// No description provided for @reminderTaskPreset.
  ///
  /// In pl, this message translates to:
  /// **'Rodzaj zadania'**
  String get reminderTaskPreset;

  /// No description provided for @reminderCustomNameRequired.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz nazwę własnego zadania.'**
  String get reminderCustomNameRequired;

  /// No description provided for @reminderInvalidInterval.
  ///
  /// In pl, this message translates to:
  /// **'Podaj całkowity interwał powtarzania większy od zera.'**
  String get reminderInvalidInterval;

  /// No description provided for @dueDate.
  ///
  /// In pl, this message translates to:
  /// **'Termin'**
  String get dueDate;

  /// No description provided for @repeatCyclically.
  ///
  /// In pl, this message translates to:
  /// **'Powtarzaj cyklicznie'**
  String get repeatCyclically;

  /// No description provided for @autoScheduleNextDate.
  ///
  /// In pl, this message translates to:
  /// **'Automatycznie planuj kolejny termin'**
  String get autoScheduleNextDate;

  /// No description provided for @proBenefitUnlimitedAquariums.
  ///
  /// In pl, this message translates to:
  /// **'Nielimitowane akwaria'**
  String get proBenefitUnlimitedAquariums;

  /// No description provided for @proBenefitAiScannerDiagnostics.
  ///
  /// In pl, this message translates to:
  /// **'Skaner AI i diagnostyka'**
  String get proBenefitAiScannerDiagnostics;

  /// No description provided for @proBenefitFullPhotoHistory.
  ///
  /// In pl, this message translates to:
  /// **'Pełna historia zdjęć'**
  String get proBenefitFullPhotoHistory;

  /// No description provided for @proBenefitNoAds.
  ///
  /// In pl, this message translates to:
  /// **'Brak reklam'**
  String get proBenefitNoAds;

  /// No description provided for @unlockProHeadline.
  ///
  /// In pl, this message translates to:
  /// **'Odblokuj Akwarysta PRO'**
  String get unlockProHeadline;

  /// No description provided for @experienceMode.
  ///
  /// In pl, this message translates to:
  /// **'Tryb korzystania z aplikacji'**
  String get experienceMode;

  /// No description provided for @experienceModeSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Przełączaj widok w dowolnym momencie. Dane i ustawienia akwarium pozostają bez zmian.'**
  String get experienceModeSubtitle;

  /// No description provided for @beginnerMode.
  ///
  /// In pl, this message translates to:
  /// **'Początkujący'**
  String get beginnerMode;

  /// No description provided for @advancedMode.
  ///
  /// In pl, this message translates to:
  /// **'Zaawansowany'**
  String get advancedMode;

  /// No description provided for @beginnerModeDescription.
  ///
  /// In pl, this message translates to:
  /// **'Najważniejsze wskazówki, prosty podgląd wody i mniej pól. Pełne opcje można włączyć jednym przełączeniem.'**
  String get beginnerModeDescription;

  /// No description provided for @advancedModeDescription.
  ///
  /// In pl, this message translates to:
  /// **'Wszystkie parametry (KH, GH, Fe, chlor), wykresy trendów i szczegółowa diagnostyka.'**
  String get advancedModeDescription;

  /// No description provided for @beginnerModeGuidance.
  ///
  /// In pl, this message translates to:
  /// **'Pokazujemy podstawy krok po kroku, krótszą listę parametrów i podpowiedzi przy pierwszej konfiguracji.'**
  String get beginnerModeGuidance;

  /// No description provided for @advancedModeGuidance.
  ///
  /// In pl, this message translates to:
  /// **'Dodatkowo kalkulatory i pełny zestaw narzędzi.'**
  String get advancedModeGuidance;

  /// No description provided for @experienceModeIncludes.
  ///
  /// In pl, this message translates to:
  /// **'Ten tryb obejmuje'**
  String get experienceModeIncludes;

  /// No description provided for @modeOnboardingTitle.
  ///
  /// In pl, this message translates to:
  /// **'Jak chcesz korzystać z aplikacji?'**
  String get modeOnboardingTitle;

  /// No description provided for @modeOnboardingDescription.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz widok, który najlepiej pasuje do Ciebie. To nie ogranicza danych ani funkcji PRO — tryb możesz zmienić jednym kliknięciem.'**
  String get modeOnboardingDescription;

  /// No description provided for @modeChangeAnytimeHint.
  ///
  /// In pl, this message translates to:
  /// **'Zmienisz tryb później w Profilu → Tryb korzystania z aplikacji.'**
  String get modeChangeAnytimeHint;

  /// No description provided for @modeOnboardingContinue.
  ///
  /// In pl, this message translates to:
  /// **'Przejdź dalej'**
  String get modeOnboardingContinue;

  /// No description provided for @beginnerModeActiveTitle.
  ///
  /// In pl, this message translates to:
  /// **'Jesteś w trybie Początkujący'**
  String get beginnerModeActiveTitle;

  /// No description provided for @beginnerModeActiveDescription.
  ///
  /// In pl, this message translates to:
  /// **'Pokazujemy uproszczony formularz i najważniejsze informacje. Pełne parametry, wykresy i analizy są dostępne po przełączeniu trybu.'**
  String get beginnerModeActiveDescription;

  /// No description provided for @switchToAdvancedMode.
  ///
  /// In pl, this message translates to:
  /// **'Przełącz na Zaawansowany'**
  String get switchToAdvancedMode;

  /// No description provided for @experienceModeChanged.
  ///
  /// In pl, this message translates to:
  /// **'Tryb korzystania został zmieniony.'**
  String get experienceModeChanged;

  /// No description provided for @experienceModeSaveFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zapisać trybu korzystania.'**
  String get experienceModeSaveFailed;

  /// No description provided for @templatesTitle.
  ///
  /// In pl, this message translates to:
  /// **'Szablony i Rutyny'**
  String get templatesTitle;

  /// No description provided for @templatesSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Gotowe plany, które ułatwiają rozpoczęcie pracy i utrzymanie stabilnego akwarium.'**
  String get templatesSubtitle;

  /// No description provided for @templatesOpen.
  ///
  /// In pl, this message translates to:
  /// **'Zobacz harmonogram'**
  String get templatesOpen;

  /// No description provided for @templatesStepsCount.
  ///
  /// In pl, this message translates to:
  /// **'{count} kroków'**
  String templatesStepsCount(int count);

  /// No description provided for @routineScheduleTitle.
  ///
  /// In pl, this message translates to:
  /// **'Harmonogram krok po kroku'**
  String get routineScheduleTitle;

  /// No description provided for @routineProgress.
  ///
  /// In pl, this message translates to:
  /// **'Ukończono {done} z {total}'**
  String routineProgress(int done, int total);

  /// No description provided for @routineDayToday.
  ///
  /// In pl, this message translates to:
  /// **'Dzisiaj'**
  String get routineDayToday;

  /// No description provided for @routineDayNumber.
  ///
  /// In pl, this message translates to:
  /// **'Dzień {day}'**
  String routineDayNumber(int day);

  /// No description provided for @routineCompleted.
  ///
  /// In pl, this message translates to:
  /// **'Wykonane'**
  String get routineCompleted;

  /// No description provided for @taskCompletionRecurring.
  ///
  /// In pl, this message translates to:
  /// **'Wykonano · następny termin: {date}'**
  String taskCompletionRecurring(String date);

  /// No description provided for @taskCompletedOneTime.
  ///
  /// In pl, this message translates to:
  /// **'Zadanie wykonane.'**
  String get taskCompletedOneTime;

  /// No description provided for @taskCompletedNext.
  ///
  /// In pl, this message translates to:
  /// **'Zadanie wykonano. Kolejny termin: {date}.'**
  String taskCompletedNext(String date);

  /// No description provided for @routineAddAll.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj cały plan do Dziennika i przypomnień'**
  String get routineAddAll;

  /// No description provided for @routineAddStepReminder.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj przypomnienie'**
  String get routineAddStepReminder;

  /// No description provided for @routineAddStepJournal.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz w Dzienniku'**
  String get routineAddStepJournal;

  /// No description provided for @routineAddedAll.
  ///
  /// In pl, this message translates to:
  /// **'Plan dodano do Dziennika i przypomnień.'**
  String get routineAddedAll;

  /// No description provided for @routineAddedReminder.
  ///
  /// In pl, this message translates to:
  /// **'Przypomnienie zostało dodane.'**
  String get routineAddedReminder;

  /// No description provided for @routineAddedJournal.
  ///
  /// In pl, this message translates to:
  /// **'Wpis został zapisany w Dzienniku.'**
  String get routineAddedJournal;

  /// No description provided for @routineAddError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się dodać planu. Spróbuj ponownie.'**
  String get routineAddError;

  /// No description provided for @routineProgressSaveError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zapisać postępu rutyny.'**
  String get routineProgressSaveError;

  /// No description provided for @routineNoAquarium.
  ///
  /// In pl, this message translates to:
  /// **'Najpierw wybierz lub dodaj akwarium, do którego przypiszesz plan.'**
  String get routineNoAquarium;

  /// No description provided for @routineNitrogenTitle.
  ///
  /// In pl, this message translates to:
  /// **'Start nowego akwarium — cykl azotowy'**
  String get routineNitrogenTitle;

  /// No description provided for @routineNitrogenDescription.
  ///
  /// In pl, this message translates to:
  /// **'Kontrolowany plan uruchomienia filtracji biologicznej i obserwacji amoniaku, azotynów oraz azotanów przed dodaniem wrażliwej obsady.'**
  String get routineNitrogenDescription;

  /// No description provided for @routineNitrogenDuration.
  ///
  /// In pl, this message translates to:
  /// **'3–4 tygodnie'**
  String get routineNitrogenDuration;

  /// No description provided for @routineNitrogenStep1Title.
  ///
  /// In pl, this message translates to:
  /// **'Przygotuj zbiornik i podłoże'**
  String get routineNitrogenStep1Title;

  /// No description provided for @routineNitrogenStep1Description.
  ///
  /// In pl, this message translates to:
  /// **'Ustaw akwarium, płucz podłoże bez detergentów, zamontuj filtr i grzałkę. Zadbaj o bezpieczną temperaturę właściwą dla planowanej obsady.'**
  String get routineNitrogenStep1Description;

  /// No description provided for @routineNitrogenStep2Title.
  ///
  /// In pl, this message translates to:
  /// **'Uruchom filtr i cyrkulację'**
  String get routineNitrogenStep2Title;

  /// No description provided for @routineNitrogenStep2Description.
  ///
  /// In pl, this message translates to:
  /// **'Napełnij zbiornik uzdatnioną wodą, uruchom filtr i sprawdź przepływ. Uzupełnij zapis o temperaturę i pojemność.'**
  String get routineNitrogenStep2Description;

  /// No description provided for @routineNitrogenStep3Title.
  ///
  /// In pl, this message translates to:
  /// **'Wprowadź kontrolowane źródło azotu'**
  String get routineNitrogenStep3Title;

  /// No description provided for @routineNitrogenStep3Description.
  ///
  /// In pl, this message translates to:
  /// **'Postępuj zgodnie z instrukcją wybranego źródła amoniaku lub programu startowego. Nie dodawaj ryb tylko po to, aby przyspieszyć cykl.'**
  String get routineNitrogenStep3Description;

  /// No description provided for @routineNitrogenStep4Title.
  ///
  /// In pl, this message translates to:
  /// **'Monitoruj szczyty cyklu'**
  String get routineNitrogenStep4Title;

  /// No description provided for @routineNitrogenStep4Description.
  ///
  /// In pl, this message translates to:
  /// **'Regularnie zapisuj amoniak, azotyny i azotany. Nie wykonuj gwałtownych zmian wszystkich parametrów jednocześnie.'**
  String get routineNitrogenStep4Description;

  /// No description provided for @routineNitrogenStep5Title.
  ///
  /// In pl, this message translates to:
  /// **'Potwierdź stabilność biologii'**
  String get routineNitrogenStep5Title;

  /// No description provided for @routineNitrogenStep5Description.
  ///
  /// In pl, this message translates to:
  /// **'Dodawaj obsadę dopiero po stabilnych, bezpiecznych wynikach i utrzymującym się przepływie. Wprowadzaj gatunki małymi partiami.'**
  String get routineNitrogenStep5Description;

  /// No description provided for @routineWeeklyTitle.
  ///
  /// In pl, this message translates to:
  /// **'Rutyna tygodniowa — stabilny zbiornik'**
  String get routineWeeklyTitle;

  /// No description provided for @routineWeeklyDescription.
  ///
  /// In pl, this message translates to:
  /// **'Lekki plan kontroli, podmiany i pielęgnacji, który pomaga wykrywać zmiany zanim staną się problemem.'**
  String get routineWeeklyDescription;

  /// No description provided for @routineWeeklyDuration.
  ///
  /// In pl, this message translates to:
  /// **'7 dni · plan powtarzalny'**
  String get routineWeeklyDuration;

  /// No description provided for @routineWeeklyStep1Title.
  ///
  /// In pl, this message translates to:
  /// **'Obejrzyj akwarium'**
  String get routineWeeklyStep1Title;

  /// No description provided for @routineWeeklyStep1Description.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdź zachowanie zwierząt, rośliny, temperaturę, poziom wody, zapach i pracę urządzeń.'**
  String get routineWeeklyStep1Description;

  /// No description provided for @routineWeeklyStep2Title.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz pomiar wody'**
  String get routineWeeklyStep2Title;

  /// No description provided for @routineWeeklyStep2Description.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdź co najmniej parametry najważniejsze dla zbiornika. Porównaj wynik z poprzednim tygodniem.'**
  String get routineWeeklyStep2Description;

  /// No description provided for @routineWeeklyStep3Title.
  ///
  /// In pl, this message translates to:
  /// **'Wykonaj planowaną podmianę'**
  String get routineWeeklyStep3Title;

  /// No description provided for @routineWeeklyStep3Description.
  ///
  /// In pl, this message translates to:
  /// **'Wykonaj umiarkowaną podmianę dopasowaną do obsady i wyników pomiarów. Uzdatnij dolewaną wodę.'**
  String get routineWeeklyStep3Description;

  /// No description provided for @routineWeeklyStep4Title.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdź filtr i rośliny'**
  String get routineWeeklyStep4Title;

  /// No description provided for @routineWeeklyStep4Description.
  ///
  /// In pl, this message translates to:
  /// **'Oceń przepływ, ostrożnie usuń widoczne zabrudzenia oraz przytnij liście wymagające pielęgnacji. Nie czyść wszystkich mediów naraz.'**
  String get routineWeeklyStep4Description;

  /// No description provided for @routineWeeklyStep5Title.
  ///
  /// In pl, this message translates to:
  /// **'Podsumuj tydzień'**
  String get routineWeeklyStep5Title;

  /// No description provided for @routineWeeklyStep5Description.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj krótki wpis do dziennika: co zmieniono, jak reagowały rośliny i zwierzęta oraz co zaplanować na następny tydzień.'**
  String get routineWeeklyStep5Description;

  /// No description provided for @routineRestartTitle.
  ///
  /// In pl, this message translates to:
  /// **'Restart zbiornika — odbudowa biologii'**
  String get routineRestartTitle;

  /// No description provided for @routineRestartDescription.
  ///
  /// In pl, this message translates to:
  /// **'Bezpieczniejszy plan po awarii, długiej przerwie lub dużym czyszczeniu, gdy filtracja biologiczna mogła zostać osłabiona.'**
  String get routineRestartDescription;

  /// No description provided for @routineRestartDuration.
  ///
  /// In pl, this message translates to:
  /// **'7–14 dni'**
  String get routineRestartDuration;

  /// No description provided for @routineRestartStep1Title.
  ///
  /// In pl, this message translates to:
  /// **'Oceń stan po awarii'**
  String get routineRestartStep1Title;

  /// No description provided for @routineRestartStep1Description.
  ///
  /// In pl, this message translates to:
  /// **'Zmierz temperaturę, amoniak i azotyny. Ogranicz karmienie, jeśli wyniki wskazują problem, i nie dodawaj nowej obsady.'**
  String get routineRestartStep1Description;

  /// No description provided for @routineRestartStep2Title.
  ///
  /// In pl, this message translates to:
  /// **'Zabezpiecz media biologiczne'**
  String get routineRestartStep2Title;

  /// No description provided for @routineRestartStep2Description.
  ///
  /// In pl, this message translates to:
  /// **'Zachowaj dostępne aktywne media w natlenionej wodzie z akwarium. Nie spłukuj ich wodą chlorowaną i nie susz.'**
  String get routineRestartStep2Description;

  /// No description provided for @routineRestartStep3Title.
  ///
  /// In pl, this message translates to:
  /// **'Przywróć uzdatnianie i przepływ'**
  String get routineRestartStep3Title;

  /// No description provided for @routineRestartStep3Description.
  ///
  /// In pl, this message translates to:
  /// **'Uruchom sprawny filtr, uzdatniaj dolaną wodę i wykonuj kontrolowane podmiany zgodnie z pomiarami.'**
  String get routineRestartStep3Description;

  /// No description provided for @routineRestartStep4Title.
  ///
  /// In pl, this message translates to:
  /// **'Mierz codziennie przejściowo'**
  String get routineRestartStep4Title;

  /// No description provided for @routineRestartStep4Description.
  ///
  /// In pl, this message translates to:
  /// **'Przez pierwsze dni obserwuj amoniak i azotyny częściej niż zwykle. Zapisuj wyniki, aby zauważyć trend.'**
  String get routineRestartStep4Description;

  /// No description provided for @routineRestartStep5Title.
  ///
  /// In pl, this message translates to:
  /// **'Wróć do stabilnej rutyny'**
  String get routineRestartStep5Title;

  /// No description provided for @routineRestartStep5Description.
  ///
  /// In pl, this message translates to:
  /// **'Po ustabilizowaniu wyników przywracaj normalne karmienie i tygodniowy harmonogram stopniowo, obserwując reakcję obsady.'**
  String get routineRestartStep5Description;

  /// No description provided for @additionalWaterAlerts.
  ///
  /// In pl, this message translates to:
  /// **'+ {count} inne parametry poza normą'**
  String additionalWaterAlerts(int count);

  /// No description provided for @waterParameterDetails.
  ///
  /// In pl, this message translates to:
  /// **'Szczegóły parametru'**
  String get waterParameterDetails;

  /// No description provided for @measuredValue.
  ///
  /// In pl, this message translates to:
  /// **'Zmierzona wartość'**
  String get measuredValue;

  /// No description provided for @recommendedRange.
  ///
  /// In pl, this message translates to:
  /// **'Zalecany zakres'**
  String get recommendedRange;

  /// No description provided for @assessmentStatus.
  ///
  /// In pl, this message translates to:
  /// **'Ocena'**
  String get assessmentStatus;

  /// No description provided for @parameterAdvice.
  ///
  /// In pl, this message translates to:
  /// **'Jak skorygować'**
  String get parameterAdvice;

  /// No description provided for @parameterTooLow.
  ///
  /// In pl, this message translates to:
  /// **'Za niski'**
  String get parameterTooLow;

  /// No description provided for @parameterTooHigh.
  ///
  /// In pl, this message translates to:
  /// **'Podwyższony'**
  String get parameterTooHigh;

  /// No description provided for @parameterCritical.
  ///
  /// In pl, this message translates to:
  /// **'Krytycznie przekroczony'**
  String get parameterCritical;

  /// No description provided for @noUniversalRange.
  ///
  /// In pl, this message translates to:
  /// **'Brak uniwersalnego zakresu'**
  String get noUniversalRange;

  /// No description provided for @communityTitle.
  ///
  /// In pl, this message translates to:
  /// **'Galeria i porady'**
  String get communityTitle;

  /// No description provided for @communityDescription.
  ///
  /// In pl, this message translates to:
  /// **'Pokazuj akwaria, zadawaj pytania i pomagaj innym akwarystom.'**
  String get communityDescription;

  /// No description provided for @communityOpen.
  ///
  /// In pl, this message translates to:
  /// **'Otwórz galerię'**
  String get communityOpen;

  /// No description provided for @communityAll.
  ///
  /// In pl, this message translates to:
  /// **'Wszystkie'**
  String get communityAll;

  /// No description provided for @communityAquariums.
  ///
  /// In pl, this message translates to:
  /// **'Akwaria'**
  String get communityAquariums;

  /// No description provided for @communityTips.
  ///
  /// In pl, this message translates to:
  /// **'Porady'**
  String get communityTips;

  /// No description provided for @communityAquarium.
  ///
  /// In pl, this message translates to:
  /// **'Pokaz akwarium'**
  String get communityAquarium;

  /// No description provided for @communityQuestion.
  ///
  /// In pl, this message translates to:
  /// **'Pytanie'**
  String get communityQuestion;

  /// No description provided for @communityPublish.
  ///
  /// In pl, this message translates to:
  /// **'Opublikuj'**
  String get communityPublish;

  /// No description provided for @communityPublished.
  ///
  /// In pl, this message translates to:
  /// **'Post został opublikowany.'**
  String get communityPublished;

  /// No description provided for @communityLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać treści społeczności.'**
  String get communityLoadError;

  /// No description provided for @communityEmpty.
  ///
  /// In pl, this message translates to:
  /// **'Brak postów. Pokaż pierwszy zbiornik lub dodaj pytanie.'**
  String get communityEmpty;

  /// No description provided for @communityShareAquarium.
  ///
  /// In pl, this message translates to:
  /// **'Udostępnij w galerii'**
  String get communityShareAquarium;

  /// No description provided for @communityAddPhoto.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj zdjęcie'**
  String get communityAddPhoto;

  /// No description provided for @communityChangePhoto.
  ///
  /// In pl, this message translates to:
  /// **'Zmień zdjęcie'**
  String get communityChangePhoto;

  /// No description provided for @communityAiHint.
  ///
  /// In pl, this message translates to:
  /// **'Wstępna podpowiedź'**
  String get communityAiHint;

  /// No description provided for @communityAnswersCount.
  ///
  /// In pl, this message translates to:
  /// **'Odpowiedzi: {count}'**
  String communityAnswersCount(int count);

  /// No description provided for @communityWriteAnswer.
  ///
  /// In pl, this message translates to:
  /// **'Napisz odpowiedź'**
  String get communityWriteAnswer;

  /// No description provided for @communityReportContent.
  ///
  /// In pl, this message translates to:
  /// **'Zgłoś treść'**
  String get communityReportContent;

  /// No description provided for @communityHideUser.
  ///
  /// In pl, this message translates to:
  /// **'Ukryj użytkownika'**
  String get communityHideUser;

  /// No description provided for @communityReportReason.
  ///
  /// In pl, this message translates to:
  /// **'Powód zgłoszenia'**
  String get communityReportReason;

  /// No description provided for @communityReportSpam.
  ///
  /// In pl, this message translates to:
  /// **'Spam lub reklama'**
  String get communityReportSpam;

  /// No description provided for @communityReportHarmful.
  ///
  /// In pl, this message translates to:
  /// **'Niebezpieczna lub obraźliwa treść'**
  String get communityReportHarmful;

  /// No description provided for @communityReportOther.
  ///
  /// In pl, this message translates to:
  /// **'Inny powód'**
  String get communityReportOther;

  /// No description provided for @communityReportSent.
  ///
  /// In pl, this message translates to:
  /// **'Zgłoszenie zostało wysłane.'**
  String get communityReportSent;

  /// No description provided for @viewAllWaterAlerts.
  ///
  /// In pl, this message translates to:
  /// **'Wszystkie parametry poza normą'**
  String get viewAllWaterAlerts;

  /// No description provided for @faqModesTitle.
  ///
  /// In pl, this message translates to:
  /// **'Jaka jest różnica między trybem Początkujący i Zaawansowany?'**
  String get faqModesTitle;

  /// No description provided for @faqModesAnswer.
  ///
  /// In pl, this message translates to:
  /// **'Początkujący ogranicza liczbę pól i pokazuje najważniejsze wskazówki. Zaawansowany dodaje pełny zestaw parametrów, wykresy, trendy i analizy. Zmiana jest możliwa w każdej chwili w Profilu → Tryb korzystania z aplikacji i nie usuwa żadnych danych.'**
  String get faqModesAnswer;

  /// No description provided for @beginnerGuideTitle.
  ///
  /// In pl, this message translates to:
  /// **'Zacznij krok po kroku'**
  String get beginnerGuideTitle;

  /// No description provided for @beginnerGuideIntro.
  ///
  /// In pl, this message translates to:
  /// **'Nie musisz znać wszystkich parametrów. Zacznij od tych czterech podstaw.'**
  String get beginnerGuideIntro;

  /// No description provided for @beginnerStepDimensions.
  ///
  /// In pl, this message translates to:
  /// **'Wymiary i pojemność'**
  String get beginnerStepDimensions;

  /// No description provided for @beginnerStepDimensionsDescription.
  ///
  /// In pl, this message translates to:
  /// **'Zmierz długość, szerokość i wysokość akwarium. Zanotuj, ile wody rzeczywiście wlewasz.'**
  String get beginnerStepDimensionsDescription;

  /// No description provided for @beginnerStepWater.
  ///
  /// In pl, this message translates to:
  /// **'Woda kranowa'**
  String get beginnerStepWater;

  /// No description provided for @beginnerStepWaterDescription.
  ///
  /// In pl, this message translates to:
  /// **'Przed wpuszczeniem zwierząt zbadaj wodę i uzdatnij ją zgodnie z instrukcją preparatu.'**
  String get beginnerStepWaterDescription;

  /// No description provided for @beginnerStepLighting.
  ///
  /// In pl, this message translates to:
  /// **'Oświetlenie'**
  String get beginnerStepLighting;

  /// No description provided for @beginnerStepLightingDescription.
  ///
  /// In pl, this message translates to:
  /// **'Zacznij od umiarkowanego czasu świecenia i zmieniaj go stopniowo, obserwując rośliny i glony.'**
  String get beginnerStepLightingDescription;

  /// No description provided for @beginnerStepPlants.
  ///
  /// In pl, this message translates to:
  /// **'Łatwe rośliny'**
  String get beginnerStepPlants;

  /// No description provided for @beginnerStepPlantsDescription.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz niewymagające rośliny, na przykład anubiasy, kryptokoryny lub rogatek.'**
  String get beginnerStepPlantsDescription;

  /// No description provided for @maintenanceTaskDeleteConfirm.
  ///
  /// In pl, this message translates to:
  /// **'Czy na pewno chcesz usunąć zadanie „{title}”?'**
  String maintenanceTaskDeleteConfirm(String title);

  /// No description provided for @beginnerNextStep.
  ///
  /// In pl, this message translates to:
  /// **'Następny krok'**
  String get beginnerNextStep;

  /// No description provided for @beginnerPreviousStep.
  ///
  /// In pl, this message translates to:
  /// **'Poprzedni krok'**
  String get beginnerPreviousStep;

  /// No description provided for @beginnerFinishGuide.
  ///
  /// In pl, this message translates to:
  /// **'Zakończ samouczek'**
  String get beginnerFinishGuide;

  /// No description provided for @beginnerGuideSaveFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zapisać ukończenia samouczka. Spróbuj ponownie.'**
  String get beginnerGuideSaveFailed;

  /// No description provided for @beginnerDimensionsAction.
  ///
  /// In pl, this message translates to:
  /// **'Otwórz akwarium'**
  String get beginnerDimensionsAction;

  /// No description provided for @beginnerLightingAction.
  ///
  /// In pl, this message translates to:
  /// **'Zobacz wskazówki'**
  String get beginnerLightingAction;

  /// No description provided for @editAquariumTitle.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj akwarium'**
  String get editAquariumTitle;

  /// No description provided for @hoursPerDayShort.
  ///
  /// In pl, this message translates to:
  /// **'godz./dzień'**
  String get hoursPerDayShort;

  /// No description provided for @beginnerWaterStatusNoData.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj pierwszy pomiar, aby sprawdzić kondycję wody.'**
  String get beginnerWaterStatusNoData;

  /// No description provided for @beginnerWaterStatusGood.
  ///
  /// In pl, this message translates to:
  /// **'Ostatni pomiar nie wskazuje pilnego problemu.'**
  String get beginnerWaterStatusGood;

  /// No description provided for @beginnerWaterStatusNeedsAttention.
  ///
  /// In pl, this message translates to:
  /// **'Warto sprawdzić ostatni pomiar i wprowadzić zalecane zmiany stopniowo.'**
  String get beginnerWaterStatusNeedsAttention;

  /// No description provided for @beginnerTestSaved.
  ///
  /// In pl, this message translates to:
  /// **'Pomiar zapisany.'**
  String get beginnerTestSaved;

  /// No description provided for @beginnerWaterMeasurementsHint.
  ///
  /// In pl, this message translates to:
  /// **'Wpisuj tylko wyniki, które udało Ci się zmierzyć. Pozostałe pola możesz pominąć.'**
  String get beginnerWaterMeasurementsHint;

  /// No description provided for @beginnerDimensionHint.
  ///
  /// In pl, this message translates to:
  /// **'Podaj wewnętrzne wymiary akwarium w centymetrach. Przybliżoną pojemność obliczymy za Ciebie.'**
  String get beginnerDimensionHint;

  /// No description provided for @tankLength.
  ///
  /// In pl, this message translates to:
  /// **'Długość'**
  String get tankLength;

  /// No description provided for @tankWidth.
  ///
  /// In pl, this message translates to:
  /// **'Szerokość'**
  String get tankWidth;

  /// No description provided for @tankHeight.
  ///
  /// In pl, this message translates to:
  /// **'Wysokość'**
  String get tankHeight;

  /// No description provided for @beginnerCalculatedCapacity.
  ///
  /// In pl, this message translates to:
  /// **'Przybliżona pojemność brutto: {liters} l'**
  String beginnerCalculatedCapacity(String liters);

  /// No description provided for @invalidTankDimensions.
  ///
  /// In pl, this message translates to:
  /// **'Wymiary muszą być dodatnimi liczbami.'**
  String get invalidTankDimensions;

  /// No description provided for @invalidNetVolume.
  ///
  /// In pl, this message translates to:
  /// **'Podaj prawidłową, dodatnią ilość wody w zbiorniku.'**
  String get invalidNetVolume;

  /// No description provided for @beginnerNetVolumeHint.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz przybliżoną ilość wody w zbiorniku. Nie musisz obliczać pojemności brutto.'**
  String get beginnerNetVolumeHint;

  /// No description provided for @monthlyPlan.
  ///
  /// In pl, this message translates to:
  /// **'Miesięczny'**
  String get monthlyPlan;

  /// No description provided for @monthlyPlanDescription.
  ///
  /// In pl, this message translates to:
  /// **'Opłata co miesiąc. Możesz anulować w sklepie.'**
  String get monthlyPlanDescription;

  /// No description provided for @yearlyPlan.
  ///
  /// In pl, this message translates to:
  /// **'Roczny'**
  String get yearlyPlan;

  /// No description provided for @yearlyPlanDescription.
  ///
  /// In pl, this message translates to:
  /// **'Jedna opłata roczna z niższym kosztem miesiąca.'**
  String get yearlyPlanDescription;

  /// No description provided for @lifetimePlan.
  ///
  /// In pl, this message translates to:
  /// **'Na zawsze'**
  String get lifetimePlan;

  /// No description provided for @lifetimePlanDescription.
  ///
  /// In pl, this message translates to:
  /// **'Jednorazowy zakup bez odnawiania subskrypcji.'**
  String get lifetimePlanDescription;

  /// No description provided for @lifetimeBadge.
  ///
  /// In pl, this message translates to:
  /// **'Jednorazowo'**
  String get lifetimeBadge;

  /// No description provided for @buyLifetime.
  ///
  /// In pl, this message translates to:
  /// **'Kup na zawsze'**
  String get buyLifetime;

  /// No description provided for @mostPopularBadge.
  ///
  /// In pl, this message translates to:
  /// **'Najpopularniejszy'**
  String get mostPopularBadge;

  /// No description provided for @activatingEllipsis.
  ///
  /// In pl, this message translates to:
  /// **'Przetwarzanie…'**
  String get activatingEllipsis;

  /// No description provided for @proActivatedMessage.
  ///
  /// In pl, this message translates to:
  /// **'Subskrypcja Akwarysta PRO została aktywowana.'**
  String get proActivatedMessage;

  /// No description provided for @proActivationFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się aktywować PRO: {error}'**
  String proActivationFailed(String error);

  /// No description provided for @speciesAtlasTitle.
  ///
  /// In pl, this message translates to:
  /// **'Atlas gatunków'**
  String get speciesAtlasTitle;

  /// No description provided for @searchSpeciesLabel.
  ///
  /// In pl, this message translates to:
  /// **'Szukaj gatunku'**
  String get searchSpeciesLabel;

  /// No description provided for @filterAll.
  ///
  /// In pl, this message translates to:
  /// **'Wszystkie'**
  String get filterAll;

  /// No description provided for @filterFish.
  ///
  /// In pl, this message translates to:
  /// **'Ryby'**
  String get filterFish;

  /// No description provided for @filterPlants.
  ///
  /// In pl, this message translates to:
  /// **'Rośliny'**
  String get filterPlants;

  /// No description provided for @filterInvertebrates.
  ///
  /// In pl, this message translates to:
  /// **'Bezkręgowce'**
  String get filterInvertebrates;

  /// No description provided for @noSpeciesFound.
  ///
  /// In pl, this message translates to:
  /// **'Nie znaleziono gatunków.'**
  String get noSpeciesFound;

  /// No description provided for @noSpeciesFoundFor.
  ///
  /// In pl, this message translates to:
  /// **'Nie znaleziono gatunków dla „{query}”. Spróbuj krótszej nazwy, nazwy łacińskiej lub usuń filtr.'**
  String noSpeciesFoundFor(String query);

  /// No description provided for @noLivestockSearchResults.
  ///
  /// In pl, this message translates to:
  /// **'Brak mieszkańców pasujących do „{query}”.'**
  String noLivestockSearchResults(String query);

  /// No description provided for @clearSpeciesFilter.
  ///
  /// In pl, this message translates to:
  /// **'Wyczyść filtr'**
  String get clearSpeciesFilter;

  /// No description provided for @speciesGroupCatfish.
  ///
  /// In pl, this message translates to:
  /// **'Kiryski i sumiki'**
  String get speciesGroupCatfish;

  /// No description provided for @speciesGroupSchooling.
  ///
  /// In pl, this message translates to:
  /// **'Ławicowe'**
  String get speciesGroupSchooling;

  /// No description provided for @speciesGroupCichlids.
  ///
  /// In pl, this message translates to:
  /// **'Pielęgniczki'**
  String get speciesGroupCichlids;

  /// No description provided for @speciesGroupLabyrinth.
  ///
  /// In pl, this message translates to:
  /// **'Labiryntowe i żyworodne'**
  String get speciesGroupLabyrinth;

  /// No description provided for @careNotesLabel.
  ///
  /// In pl, this message translates to:
  /// **'Wskazówki pielęgnacyjne'**
  String get careNotesLabel;

  /// No description provided for @minTankVolumeLabel.
  ///
  /// In pl, this message translates to:
  /// **'Minimum akwarium: {value} l'**
  String minTankVolumeLabel(int value);

  /// No description provided for @temperatureRangeLabel.
  ///
  /// In pl, this message translates to:
  /// **'Temperatura: {min}–{max}°C'**
  String temperatureRangeLabel(num min, num max);

  /// No description provided for @phRangeLabel.
  ///
  /// In pl, this message translates to:
  /// **'pH: {min}–{max}'**
  String phRangeLabel(num min, num max);

  /// No description provided for @ghRangeLabel.
  ///
  /// In pl, this message translates to:
  /// **'GH: {min}–{max}'**
  String ghRangeLabel(num min, num max);

  /// No description provided for @difficultyLabel.
  ///
  /// In pl, this message translates to:
  /// **'Trudność: {value}'**
  String difficultyLabel(String value);

  /// No description provided for @swimmingZoneLabel.
  ///
  /// In pl, this message translates to:
  /// **'Strefa pływania: {value}'**
  String swimmingZoneLabel(String value);

  /// No description provided for @plantsTabTitle.
  ///
  /// In pl, this message translates to:
  /// **'Rośliny'**
  String get plantsTabTitle;

  /// No description provided for @animalsTabTitle.
  ///
  /// In pl, this message translates to:
  /// **'Ryby i bezkręgowce'**
  String get animalsTabTitle;

  /// No description provided for @plantTargetHeightLabel.
  ///
  /// In pl, this message translates to:
  /// **'Docelowa wysokość: {min}–{max} cm'**
  String plantTargetHeightLabel(num min, num max);

  /// No description provided for @plantPositionDetailsLabel.
  ///
  /// In pl, this message translates to:
  /// **'Pozycja w akwarium: {value}'**
  String plantPositionDetailsLabel(String value);

  /// No description provided for @plantKhRangeLabel.
  ///
  /// In pl, this message translates to:
  /// **'Zakres KH: {min}–{max} dKH'**
  String plantKhRangeLabel(num min, num max);

  /// No description provided for @plantCo2Label.
  ///
  /// In pl, this message translates to:
  /// **'Wymagania CO2: {value}'**
  String plantCo2Label(String value);

  /// No description provided for @plantLightingPowerLabel.
  ///
  /// In pl, this message translates to:
  /// **'Minimalna moc oświetlenia: {value} W/L'**
  String plantLightingPowerLabel(String value);

  /// No description provided for @plantVarietiesLabel.
  ///
  /// In pl, this message translates to:
  /// **'Odmiany: {value}'**
  String plantVarietiesLabel(String value);

  /// No description provided for @plantLightingPowerNote.
  ///
  /// In pl, this message translates to:
  /// **'Orientacyjna moc dla oświetlenia LED; rzeczywista intensywność zależy od lampy i głębokości zbiornika.'**
  String get plantLightingPowerNote;

  /// No description provided for @co2Required.
  ///
  /// In pl, this message translates to:
  /// **'Wymagane'**
  String get co2Required;

  /// No description provided for @plantCareDataUnavailable.
  ///
  /// In pl, this message translates to:
  /// **'Brak danych pielęgnacyjnych dla tej rośliny.'**
  String get plantCareDataUnavailable;

  /// No description provided for @compatibleWithAquarium.
  ///
  /// In pl, this message translates to:
  /// **'Dopasowany do akwarium \"{name}\"'**
  String compatibleWithAquarium(String name);

  /// No description provided for @warningsForAquarium.
  ///
  /// In pl, this message translates to:
  /// **'Ostrzeżenia dla akwarium \"{name}\"'**
  String warningsForAquarium(String name);

  /// No description provided for @addToMyAquarium.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj do mojego akwarium'**
  String get addToMyAquarium;

  /// No description provided for @loginToAddSpecies.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj się, aby dodać gatunek do akwarium.'**
  String get loginToAddSpecies;

  /// No description provided for @chooseAquarium.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz akwarium'**
  String get chooseAquarium;

  /// No description provided for @noAquariumYet.
  ///
  /// In pl, this message translates to:
  /// **'Nie masz jeszcze żadnego akwarium. Utwórz akwarium, aby dodać do niego gatunek'**
  String get noAquariumYet;

  /// No description provided for @createAquariumAction.
  ///
  /// In pl, this message translates to:
  /// **'Utwórz akwarium'**
  String get createAquariumAction;

  /// No description provided for @createNewAquariumAction.
  ///
  /// In pl, this message translates to:
  /// **'Utwórz nowe akwarium'**
  String get createNewAquariumAction;

  /// No description provided for @openManagementToCreateAquarium.
  ///
  /// In pl, this message translates to:
  /// **'Otwórz zarządzanie akwariami, aby utworzyć akwarium.'**
  String get openManagementToCreateAquarium;

  /// No description provided for @addedSpeciesToAquarium.
  ///
  /// In pl, this message translates to:
  /// **'Dodano {species} do akwarium {aquarium}'**
  String addedSpeciesToAquarium(String species, String aquarium);

  /// No description provided for @viewLivestock.
  ///
  /// In pl, this message translates to:
  /// **'Zobacz obsadę'**
  String get viewLivestock;

  /// No description provided for @difficultyVeryEasy.
  ///
  /// In pl, this message translates to:
  /// **'bardzo łatwa'**
  String get difficultyVeryEasy;

  /// No description provided for @difficultyEasy.
  ///
  /// In pl, this message translates to:
  /// **'łatwa'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In pl, this message translates to:
  /// **'średnia'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In pl, this message translates to:
  /// **'trudna'**
  String get difficultyHard;

  /// No description provided for @zoneBottom.
  ///
  /// In pl, this message translates to:
  /// **'dno'**
  String get zoneBottom;

  /// No description provided for @zoneMiddle.
  ///
  /// In pl, this message translates to:
  /// **'środek'**
  String get zoneMiddle;

  /// No description provided for @zoneTop.
  ///
  /// In pl, this message translates to:
  /// **'powierzchnia'**
  String get zoneTop;

  /// No description provided for @zoneAll.
  ///
  /// In pl, this message translates to:
  /// **'cały zbiornik'**
  String get zoneAll;

  /// No description provided for @addSpeciesDialogTitle.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj {name}'**
  String addSpeciesDialogTitle(String name);

  /// No description provided for @additionDateLabel.
  ///
  /// In pl, this message translates to:
  /// **'Data dodania'**
  String get additionDateLabel;

  /// No description provided for @notesOptionalLabel.
  ///
  /// In pl, this message translates to:
  /// **'Notatki (opcjonalnie)'**
  String get notesOptionalLabel;

  /// No description provided for @nameDisplayedOnDashboard.
  ///
  /// In pl, this message translates to:
  /// **'Imię wyświetlane na pulpicie'**
  String get nameDisplayedOnDashboard;

  /// No description provided for @apiKeyLabel.
  ///
  /// In pl, this message translates to:
  /// **'Klucz API'**
  String get apiKeyLabel;

  /// No description provided for @apiKeyHint.
  ///
  /// In pl, this message translates to:
  /// **'Pozostaw puste, aby użyć klucza domyślnego'**
  String get apiKeyHint;

  /// No description provided for @geminiApiKeyManualHint.
  ///
  /// In pl, this message translates to:
  /// **'Wprowadź klucz API Gemini, aby włączyć skaner AI.'**
  String get geminiApiKeyManualHint;

  /// No description provided for @testApiKey.
  ///
  /// In pl, this message translates to:
  /// **'Testuj klucz API'**
  String get testApiKey;

  /// No description provided for @useDefaultKey.
  ///
  /// In pl, this message translates to:
  /// **'Użyj domyślnego klucza'**
  String get useDefaultKey;

  /// No description provided for @cloudSyncDescription.
  ///
  /// In pl, this message translates to:
  /// **'Twoje dane są bezpiecznie synchronizowane w chmurze'**
  String get cloudSyncDescription;

  /// No description provided for @editProfileName.
  ///
  /// In pl, this message translates to:
  /// **'Imię profilu'**
  String get editProfileName;

  /// No description provided for @profileNameLabel.
  ///
  /// In pl, this message translates to:
  /// **'Imię'**
  String get profileNameLabel;

  /// No description provided for @profileNameSaved.
  ///
  /// In pl, this message translates to:
  /// **'Zapisano imię profilu: {name}'**
  String profileNameSaved(String name);

  /// No description provided for @profileNameSaveFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zapisać imienia: {error}'**
  String profileNameSaveFailed(String error);

  /// No description provided for @signInToChangeProfileName.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj się, aby zmienić imię profilu.'**
  String get signInToChangeProfileName;

  /// No description provided for @referralSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Poleć znajomych i odbierz darmowy miesiąc PRO'**
  String get referralSubtitle;

  /// No description provided for @helpCenterSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'FAQ, nowe zgłoszenia i historia kontaktu'**
  String get helpCenterSubtitle;

  /// No description provided for @activeAquariumSection.
  ///
  /// In pl, this message translates to:
  /// **'Aktywne akwarium'**
  String get activeAquariumSection;

  /// No description provided for @noActiveAquarium.
  ///
  /// In pl, this message translates to:
  /// **'Brak aktywnego akwarium'**
  String get noActiveAquarium;

  /// No description provided for @addAquariumToStart.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj akwarium, aby rozpocząć'**
  String get addAquariumToStart;

  /// No description provided for @freshwaterType.
  ///
  /// In pl, this message translates to:
  /// **'Słodkowodne'**
  String get freshwaterType;

  /// No description provided for @saltwaterType.
  ///
  /// In pl, this message translates to:
  /// **'Morskie'**
  String get saltwaterType;

  /// No description provided for @plantedTankType.
  ///
  /// In pl, this message translates to:
  /// **'Roślinne / holenderskie'**
  String get plantedTankType;

  /// No description provided for @biotopeTankType.
  ///
  /// In pl, this message translates to:
  /// **'Biotopowe'**
  String get biotopeTankType;

  /// No description provided for @shrimpTankType.
  ///
  /// In pl, this message translates to:
  /// **'Krewetkarium'**
  String get shrimpTankType;

  /// No description provided for @dashboardNoAquarium.
  ///
  /// In pl, this message translates to:
  /// **'Nie masz jeszcze akwarium. Dodaj akwarium, aby zobaczyć jego pulpit.'**
  String get dashboardNoAquarium;

  /// No description provided for @noScheduledTasks.
  ///
  /// In pl, this message translates to:
  /// **'Brak zaplanowanych zadań.'**
  String get noScheduledTasks;

  /// No description provided for @unnamedReminder.
  ///
  /// In pl, this message translates to:
  /// **'Przypomnienie'**
  String get unnamedReminder;

  /// No description provided for @manageTaskReminders.
  ///
  /// In pl, this message translates to:
  /// **'Zarządzaj przypomnieniami zadań'**
  String get manageTaskReminders;

  /// No description provided for @remindersScreenTitle.
  ///
  /// In pl, this message translates to:
  /// **'Przypomnienia zadań'**
  String get remindersScreenTitle;

  /// No description provided for @activateProForReminders.
  ///
  /// In pl, this message translates to:
  /// **'Aktywuj PRO, aby zarządzać przypomnieniami'**
  String get activateProForReminders;

  /// No description provided for @addReminder.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj przypomnienie'**
  String get addReminder;

  /// No description provided for @remindersLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać przypomnień.'**
  String get remindersLoadError;

  /// No description provided for @overdueTasks.
  ///
  /// In pl, this message translates to:
  /// **'Zaległe'**
  String get overdueTasks;

  /// No description provided for @todayAndUpcomingTasks.
  ///
  /// In pl, this message translates to:
  /// **'Dzisiaj i nadchodzące'**
  String get todayAndUpcomingTasks;

  /// No description provided for @completedTasks.
  ///
  /// In pl, this message translates to:
  /// **'Wykonane'**
  String get completedTasks;

  /// No description provided for @snoozeOneDay.
  ///
  /// In pl, this message translates to:
  /// **'Odłóż o 1 dzień'**
  String get snoozeOneDay;

  /// No description provided for @markReminderIncomplete.
  ///
  /// In pl, this message translates to:
  /// **'Oznacz jako niewykonane'**
  String get markReminderIncomplete;

  /// No description provided for @markReminderComplete.
  ///
  /// In pl, this message translates to:
  /// **'Oznacz jako wykonane'**
  String get markReminderComplete;

  /// No description provided for @editReminder.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj zadanie'**
  String get editReminder;

  /// No description provided for @editReminderDialogTitle.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj zadanie'**
  String get editReminderDialogTitle;

  /// No description provided for @showMoreTasks.
  ///
  /// In pl, this message translates to:
  /// **'Pokaż więcej zadań'**
  String get showMoreTasks;

  /// No description provided for @showFewerTasks.
  ///
  /// In pl, this message translates to:
  /// **'Pokaż mniej zadań'**
  String get showFewerTasks;

  /// No description provided for @ammoniaParameterLabel.
  ///
  /// In pl, this message translates to:
  /// **'Amoniak (NH3/NH4)'**
  String get ammoniaParameterLabel;

  /// No description provided for @waterChangesSyncFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zsynchronizować historii podmian. Wpis zapisano lokalnie i ponowi się po przywróceniu połączenia.'**
  String get waterChangesSyncFailed;

  /// No description provided for @addReminderDialogTitle.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj przypomnienie'**
  String get addReminderDialogTitle;

  /// No description provided for @taskTypeLabel.
  ///
  /// In pl, this message translates to:
  /// **'Typ zadania'**
  String get taskTypeLabel;

  /// No description provided for @repeatLabel.
  ///
  /// In pl, this message translates to:
  /// **'Powtarzaj'**
  String get repeatLabel;

  /// No description provided for @oneTime.
  ///
  /// In pl, this message translates to:
  /// **'Jednorazowo'**
  String get oneTime;

  /// No description provided for @dailyRecurrence.
  ///
  /// In pl, this message translates to:
  /// **'Codziennie'**
  String get dailyRecurrence;

  /// No description provided for @everyXDays.
  ///
  /// In pl, this message translates to:
  /// **'Co X dni'**
  String get everyXDays;

  /// No description provided for @weeklyRecurrence.
  ///
  /// In pl, this message translates to:
  /// **'Co tydzień'**
  String get weeklyRecurrence;

  /// No description provided for @monthlyRecurrence.
  ///
  /// In pl, this message translates to:
  /// **'Co miesiąc'**
  String get monthlyRecurrence;

  /// No description provided for @aquariumTaskSaveFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zapisać zadania. Spróbuj ponownie.'**
  String get aquariumTaskSaveFailed;

  /// No description provided for @aquariumTaskUpdateFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zaktualizować zadania. Spróbuj ponownie.'**
  String get aquariumTaskUpdateFailed;

  /// No description provided for @repeatEveryDays.
  ///
  /// In pl, this message translates to:
  /// **'Powtarzaj co ile dni'**
  String get repeatEveryDays;

  /// No description provided for @daysProFeature.
  ///
  /// In pl, this message translates to:
  /// **'dni · funkcja PRO'**
  String get daysProFeature;

  /// No description provided for @daysUnit.
  ///
  /// In pl, this message translates to:
  /// **'dni'**
  String get daysUnit;

  /// No description provided for @enterPositiveDays.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz liczbę całkowitą większą od zera.'**
  String get enterPositiveDays;

  /// No description provided for @everyDays.
  ///
  /// In pl, this message translates to:
  /// **'Co {days} dni'**
  String everyDays(int days);

  /// No description provided for @reminderTaskWaterChange.
  ///
  /// In pl, this message translates to:
  /// **'Podmiana wody'**
  String get reminderTaskWaterChange;

  /// No description provided for @reminderTaskFilterClean.
  ///
  /// In pl, this message translates to:
  /// **'Czyszczenie filtra'**
  String get reminderTaskFilterClean;

  /// No description provided for @reminderTaskWaterTest.
  ///
  /// In pl, this message translates to:
  /// **'Test parametrów'**
  String get reminderTaskWaterTest;

  /// No description provided for @reminderTaskFertilizer.
  ///
  /// In pl, this message translates to:
  /// **'Nawożenie'**
  String get reminderTaskFertilizer;

  /// No description provided for @quickFertilizing.
  ///
  /// In pl, this message translates to:
  /// **'Nawożenie'**
  String get quickFertilizing;

  /// No description provided for @quickFertilizingSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj dawkowanie do aktywnego akwarium'**
  String get quickFertilizingSubtitle;

  /// No description provided for @repeatLastFertilizing.
  ///
  /// In pl, this message translates to:
  /// **'Powtórz ostatnie nawożenie'**
  String get repeatLastFertilizing;

  /// No description provided for @repeatLastFertilizingSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Otwórz formularz z ostatnim preparatem i dawką'**
  String get repeatLastFertilizingSubtitle;

  /// No description provided for @fertilizerProductLabel.
  ///
  /// In pl, this message translates to:
  /// **'Nawóz / preparat'**
  String get fertilizerProductLabel;

  /// No description provided for @fertilizerDoseLabel.
  ///
  /// In pl, this message translates to:
  /// **'Dawka'**
  String get fertilizerDoseLabel;

  /// No description provided for @fertilizerUnitLabel.
  ///
  /// In pl, this message translates to:
  /// **'Jednostka'**
  String get fertilizerUnitLabel;

  /// No description provided for @fertilizerProductRequired.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz nazwę nawozu lub preparatu.'**
  String get fertilizerProductRequired;

  /// No description provided for @noPreviousFertilizingEntry.
  ///
  /// In pl, this message translates to:
  /// **'Dla tego akwarium nie ma jeszcze wpisu nawożenia.'**
  String get noPreviousFertilizingEntry;

  /// No description provided for @fertilizingEntryAdded.
  ///
  /// In pl, this message translates to:
  /// **'Dodano wpis nawożenia.'**
  String get fertilizingEntryAdded;

  /// No description provided for @reminderTaskCustom.
  ///
  /// In pl, this message translates to:
  /// **'Własne zadanie'**
  String get reminderTaskCustom;

  /// No description provided for @scheduledAquariumTaskNotification.
  ///
  /// In pl, this message translates to:
  /// **'Zaplanowane zadanie akwarystyczne'**
  String get scheduledAquariumTaskNotification;

  /// No description provided for @localNotificationScheduleFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zaplanować powiadomienia.'**
  String get localNotificationScheduleFailed;

  /// No description provided for @chartHistoryTitle.
  ///
  /// In pl, this message translates to:
  /// **'Historia parametrów wody'**
  String get chartHistoryTitle;

  /// No description provided for @chartTrendsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Trendy parametrów wody'**
  String get chartTrendsTitle;

  /// No description provided for @chartTrendsShort.
  ///
  /// In pl, this message translates to:
  /// **'Wykresy'**
  String get chartTrendsShort;

  /// No description provided for @chartTrendsDescription.
  ///
  /// In pl, this message translates to:
  /// **'Zobacz historię i trendy wszystkich zapisanych pomiarów.'**
  String get chartTrendsDescription;

  /// No description provided for @chartAddMeasurement.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj pomiar'**
  String get chartAddMeasurement;

  /// No description provided for @chartLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać pomiarów. Spróbuj ponownie.'**
  String get chartLoadError;

  /// No description provided for @chartSaveError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zapisać pomiaru: {error}'**
  String chartSaveError(String error);

  /// No description provided for @chartNoParameterData.
  ///
  /// In pl, this message translates to:
  /// **'Brak zapisanych pomiarów parametru {parameter}.'**
  String chartNoParameterData(String parameter);

  /// No description provided for @chartNoParameterDataInRange.
  ///
  /// In pl, this message translates to:
  /// **'Brak pomiarów parametru {parameter} w wybranym zakresie.'**
  String chartNoParameterDataInRange(String parameter);

  /// No description provided for @chartChooseParameter.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz parametr'**
  String get chartChooseParameter;

  /// No description provided for @chartChangeOverTime.
  ///
  /// In pl, this message translates to:
  /// **'Zmiana w czasie · {parameter}'**
  String chartChangeOverTime(String parameter);

  /// No description provided for @chartOptimalRange.
  ///
  /// In pl, this message translates to:
  /// **'Optimum {min}–{max} {unit}'**
  String chartOptimalRange(String min, String max, String unit);

  /// No description provided for @chartAddAnotherMeasurement.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj kolejny pomiar'**
  String get chartAddAnotherMeasurement;

  /// No description provided for @chartLastMeasurement.
  ///
  /// In pl, this message translates to:
  /// **'Ostatni pomiar · {parameter}'**
  String chartLastMeasurement(String parameter);

  /// No description provided for @chartNoPreviousMeasurement.
  ///
  /// In pl, this message translates to:
  /// **'Brak wcześniejszego pomiaru'**
  String get chartNoPreviousMeasurement;

  /// No description provided for @chartStableTrend.
  ///
  /// In pl, this message translates to:
  /// **'Stabilnie względem poprzedniego'**
  String get chartStableTrend;

  /// No description provided for @chartRisingTrend.
  ///
  /// In pl, this message translates to:
  /// **'Wzrost względem poprzedniego'**
  String get chartRisingTrend;

  /// No description provided for @chartFallingTrend.
  ///
  /// In pl, this message translates to:
  /// **'Spadek względem poprzedniego'**
  String get chartFallingTrend;

  /// No description provided for @chartBelowRange.
  ///
  /// In pl, this message translates to:
  /// **'Poniżej zakresu'**
  String get chartBelowRange;

  /// No description provided for @chartAboveRange.
  ///
  /// In pl, this message translates to:
  /// **'Powyżej zakresu'**
  String get chartAboveRange;

  /// No description provided for @chartWithinRange.
  ///
  /// In pl, this message translates to:
  /// **'W zakresie'**
  String get chartWithinRange;

  /// No description provided for @chartStatus.
  ///
  /// In pl, this message translates to:
  /// **'Status: {status}'**
  String chartStatus(String status);

  /// No description provided for @chartEmptyTitle.
  ///
  /// In pl, this message translates to:
  /// **'Brak pomiarów wody'**
  String get chartEmptyTitle;

  /// No description provided for @chartEmptyDescription.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj pierwszy pomiar, aby zobaczyć trendy parametrów.'**
  String get chartEmptyDescription;

  /// No description provided for @chartAddFirstMeasurement.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj pierwszy pomiar'**
  String get chartAddFirstMeasurement;

  /// No description provided for @chartRange7Days.
  ///
  /// In pl, this message translates to:
  /// **'7 dni'**
  String get chartRange7Days;

  /// No description provided for @chartRange30Days.
  ///
  /// In pl, this message translates to:
  /// **'30 dni'**
  String get chartRange30Days;

  /// No description provided for @chartRange90Days.
  ///
  /// In pl, this message translates to:
  /// **'90 dni'**
  String get chartRange90Days;

  /// No description provided for @chartRangeAll.
  ///
  /// In pl, this message translates to:
  /// **'Wszystko'**
  String get chartRangeAll;

  /// No description provided for @chartNewMeasurement.
  ///
  /// In pl, this message translates to:
  /// **'Nowy pomiar wody'**
  String get chartNewMeasurement;

  /// No description provided for @measurementDateTime.
  ///
  /// In pl, this message translates to:
  /// **'Data i godzina pomiaru'**
  String get measurementDateTime;

  /// No description provided for @measurementDateTimeTooOld.
  ///
  /// In pl, this message translates to:
  /// **'Data pomiaru nie może być starsza niż 5 lat.'**
  String get measurementDateTimeTooOld;

  /// No description provided for @measurementDateTimeInFuture.
  ///
  /// In pl, this message translates to:
  /// **'Data pomiaru nie może być późniejsza o więcej niż 5 minut od aktualnej daty i godziny.'**
  String get measurementDateTimeInFuture;

  /// No description provided for @chartOptionalNote.
  ///
  /// In pl, this message translates to:
  /// **'Notatka (opcjonalnie)'**
  String get chartOptionalNote;

  /// No description provided for @chartEnterValue.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz wartość.'**
  String get chartEnterValue;

  /// No description provided for @chartInvalidNumber.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz poprawną liczbę.'**
  String get chartInvalidNumber;

  /// No description provided for @chartSaving.
  ///
  /// In pl, this message translates to:
  /// **'Zapisywanie...'**
  String get chartSaving;

  /// No description provided for @chartTwoMeasurementsRequired.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj co najmniej dwa pomiary, aby zobaczyć wykres.'**
  String get chartTwoMeasurementsRequired;

  /// No description provided for @chartCompareWith.
  ///
  /// In pl, this message translates to:
  /// **'Porównaj z…'**
  String get chartCompareWith;

  /// No description provided for @chartCompareNone.
  ///
  /// In pl, this message translates to:
  /// **'Brak porównania'**
  String get chartCompareNone;

  /// No description provided for @chartCompareNoData.
  ///
  /// In pl, this message translates to:
  /// **'Brak pomiarów dla wybranego parametru w tym okresie.'**
  String get chartCompareNoData;

  /// No description provided for @chartShareAction.
  ///
  /// In pl, this message translates to:
  /// **'Udostępnij wykres'**
  String get chartShareAction;

  /// No description provided for @chartShareNoData.
  ///
  /// In pl, this message translates to:
  /// **'Najpierw dodaj co najmniej jeden pomiar dla wybranego parametru.'**
  String get chartShareNoData;

  /// No description provided for @chartShareFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się przygotować lub udostępnić wykresu.'**
  String get chartShareFailed;

  /// No description provided for @chartSharePreparing.
  ///
  /// In pl, this message translates to:
  /// **'Przygotowywanie grafiki…'**
  String get chartSharePreparing;

  /// No description provided for @chartShareSubject.
  ///
  /// In pl, this message translates to:
  /// **'Wykres parametrów wody'**
  String get chartShareSubject;

  /// No description provided for @chartShareMinimum.
  ///
  /// In pl, this message translates to:
  /// **'Minimum'**
  String get chartShareMinimum;

  /// No description provided for @chartShareMaximum.
  ///
  /// In pl, this message translates to:
  /// **'Maksimum'**
  String get chartShareMaximum;

  /// No description provided for @chartShareLatest.
  ///
  /// In pl, this message translates to:
  /// **'Ostatni'**
  String get chartShareLatest;

  /// Label for an interval-based task recurrence
  ///
  /// In pl, this message translates to:
  /// **'Powtarzaj co'**
  String get repeatEveryLabel;

  /// No description provided for @lastPerformedOn.
  ///
  /// In pl, this message translates to:
  /// **'Ostatnio: {date}'**
  String lastPerformedOn(String date);

  /// No description provided for @optionalLabel.
  ///
  /// In pl, this message translates to:
  /// **'opcjonalnie'**
  String get optionalLabel;

  /// No description provided for @speciesMinimumVolumeFrom.
  ///
  /// In pl, this message translates to:
  /// **'od {liters} l'**
  String speciesMinimumVolumeFrom(int liters);

  /// No description provided for @deleteLivestockConfirmation.
  ///
  /// In pl, this message translates to:
  /// **'Czy na pewno usunąć {speciesName} z obsady akwarium?'**
  String deleteLivestockConfirmation(String speciesName);

  /// No description provided for @proFeatureTrialHeadline.
  ///
  /// In pl, this message translates to:
  /// **'Funkcja PRO - aktywuj darmowy okres próbny'**
  String get proFeatureTrialHeadline;

  /// No description provided for @geminiConnectionSucceeded.
  ///
  /// In pl, this message translates to:
  /// **'Połączenie z Gemini działa.'**
  String get geminiConnectionSucceeded;

  /// No description provided for @plantQuantityUnit.
  ///
  /// In pl, this message translates to:
  /// **'Jednostka ilości roślin'**
  String get plantQuantityUnit;

  /// No description provided for @quantityPieces.
  ///
  /// In pl, this message translates to:
  /// **'szt.'**
  String get quantityPieces;

  /// No description provided for @quantityPortions.
  ///
  /// In pl, this message translates to:
  /// **'porcje'**
  String get quantityPortions;

  /// No description provided for @quantityBaskets.
  ///
  /// In pl, this message translates to:
  /// **'koszyki'**
  String get quantityBaskets;

  /// No description provided for @equipmentTitle.
  ///
  /// In pl, this message translates to:
  /// **'Sprzęt i pielęgnacja'**
  String get equipmentTitle;

  /// No description provided for @equipmentLighting.
  ///
  /// In pl, this message translates to:
  /// **'Oświetlenie'**
  String get equipmentLighting;

  /// No description provided for @equipmentLightingPower.
  ///
  /// In pl, this message translates to:
  /// **'Moc oświetlenia'**
  String get equipmentLightingPower;

  /// No description provided for @equipmentPhotoperiod.
  ///
  /// In pl, this message translates to:
  /// **'Czas świecenia dziennie'**
  String get equipmentPhotoperiod;

  /// No description provided for @equipmentCo2System.
  ///
  /// In pl, this message translates to:
  /// **'System CO2'**
  String get equipmentCo2System;

  /// No description provided for @equipmentCo2Bubbles.
  ///
  /// In pl, this message translates to:
  /// **'Bąbelki CO2 na sekundę'**
  String get equipmentCo2Bubbles;

  /// No description provided for @equipmentFeeding.
  ///
  /// In pl, this message translates to:
  /// **'Informacje o karmieniu'**
  String get equipmentFeeding;

  /// No description provided for @equipmentNotConfigured.
  ///
  /// In pl, this message translates to:
  /// **'Nie dodano jeszcze informacji o sprzęcie ani pielęgnacji.'**
  String get equipmentNotConfigured;

  /// No description provided for @equipmentSaved.
  ///
  /// In pl, this message translates to:
  /// **'Zapisano informacje o sprzęcie i pielęgnacji.'**
  String get equipmentSaved;

  /// No description provided for @equipmentInvalidNumber.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz poprawną liczbę.'**
  String get equipmentInvalidNumber;

  /// No description provided for @compatibilityVolumeWarning.
  ///
  /// In pl, this message translates to:
  /// **'Pojemność akwarium jest za mała: {actual} l; wymagane minimum to {minimum} l.'**
  String compatibilityVolumeWarning(int actual, int minimum);

  /// No description provided for @compatibilityPhWarning.
  ///
  /// In pl, this message translates to:
  /// **'pH akwarium ({value}) jest poza zalecanym zakresem {min}-{max}.'**
  String compatibilityPhWarning(num value, num min, num max);

  /// No description provided for @compatibilityTemperatureWarning.
  ///
  /// In pl, this message translates to:
  /// **'Temperatura akwarium ({value}°C) jest poza zalecanym zakresem {min}-{max}°C.'**
  String compatibilityTemperatureWarning(num value, num min, num max);

  /// No description provided for @compatibilityGoodMatch.
  ///
  /// In pl, this message translates to:
  /// **'Dobre dopasowanie'**
  String get compatibilityGoodMatch;

  /// No description provided for @compatibilityReviewMatch.
  ///
  /// In pl, this message translates to:
  /// **'Uwaga — do sprawdzenia'**
  String get compatibilityReviewMatch;

  /// No description provided for @compatibilityConflict.
  ///
  /// In pl, this message translates to:
  /// **'Niezalecane — wykryto konflikt'**
  String get compatibilityConflict;

  /// No description provided for @compatibilityForAquarium.
  ///
  /// In pl, this message translates to:
  /// **'Ocena dla: {name}'**
  String compatibilityForAquarium(String name);

  /// No description provided for @compatibilityFilterTitle.
  ///
  /// In pl, this message translates to:
  /// **'Dopasowanie do zbiornika'**
  String get compatibilityFilterTitle;

  /// No description provided for @compatibilityFilterDescription.
  ///
  /// In pl, this message translates to:
  /// **'Ukryj gatunki z konfliktem dla „{name}”. Gatunki wymagające sprawdzenia pozostaną widoczne.'**
  String compatibilityFilterDescription(String name);

  /// No description provided for @compatibilityFilterNoAquarium.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj lub wybierz akwarium, aby włączyć filtr dopasowania.'**
  String get compatibilityFilterNoAquarium;

  /// No description provided for @compatibilityFilterEnabled.
  ///
  /// In pl, this message translates to:
  /// **'Bez wykrytych konfliktów'**
  String get compatibilityFilterEnabled;

  /// No description provided for @compatibilityFilterDisabled.
  ///
  /// In pl, this message translates to:
  /// **'Wszystkie gatunki'**
  String get compatibilityFilterDisabled;

  /// No description provided for @compatibilityNoAquarium.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj akwarium, aby sprawdzić zgodność gatunku z litrażem, parametrami i obecną obsadą.'**
  String get compatibilityNoAquarium;

  /// No description provided for @compatibilityMissingVolume.
  ///
  /// In pl, this message translates to:
  /// **'Nie podano litrażu netto akwarium. Przed zakupem uzupełnij tę wartość.'**
  String get compatibilityMissingVolume;

  /// No description provided for @compatibilityMissingParameters.
  ///
  /// In pl, this message translates to:
  /// **'Brakuje pomiarów pH, temperatury lub GH. Ocena jest wstępna.'**
  String get compatibilityMissingParameters;

  /// No description provided for @compatibilityGhWarning.
  ///
  /// In pl, this message translates to:
  /// **'GH akwarium ({value}) jest poza zalecanym zakresem {min}-{max}.'**
  String compatibilityGhWarning(num value, num min, num max);

  /// No description provided for @compatibilityGroupWarning.
  ///
  /// In pl, this message translates to:
  /// **'Wybrano {actual} szt., ale ten gatunek najlepiej trzymać w grupie co najmniej {minimum} sztuk.'**
  String compatibilityGroupWarning(int actual, int minimum);

  /// No description provided for @compatibilityMarineTankWarning.
  ///
  /// In pl, this message translates to:
  /// **'Katalog zawiera głównie gatunki słodkowodne. Dla akwarium morskiego potrzebne jest potwierdzenie indywidualnej zgodności.'**
  String get compatibilityMarineTankWarning;

  /// No description provided for @compatibilityShrimpTankFishWarning.
  ///
  /// In pl, this message translates to:
  /// **'Do zbiornika dla krewetek dodajesz rybę. Sprawdź jej rozmiar, temperament i bezpieczeństwo młodych krewetek.'**
  String get compatibilityShrimpTankFishWarning;

  /// No description provided for @compatibilityPredatorRisk.
  ///
  /// In pl, this message translates to:
  /// **'Gatunek może polować na delikatną obsadę, m.in. na {other}. Rozdziel obsadę lub wybierz bezpieczniejszego towarzysza.'**
  String compatibilityPredatorRisk(String other);

  /// No description provided for @compatibilityTemperatureStockWarning.
  ///
  /// In pl, this message translates to:
  /// **'Zakres temperatury nie pokrywa się z gatunkiem {other} obecnym w akwarium.'**
  String compatibilityTemperatureStockWarning(String other);

  /// No description provided for @compatibilityPhStockWarning.
  ///
  /// In pl, this message translates to:
  /// **'Zakres pH nie pokrywa się z gatunkiem {other} obecnym w akwarium.'**
  String compatibilityPhStockWarning(String other);

  /// No description provided for @compatibilityTerritorialRisk.
  ///
  /// In pl, this message translates to:
  /// **'Gatunek {other} może mieć podobne potrzeby terytorialne. Zaplanuj kryjówki i obserwuj zachowanie po wprowadzeniu.'**
  String compatibilityTerritorialRisk(String other);

  /// No description provided for @compatibilityUnverifiedStock.
  ///
  /// In pl, this message translates to:
  /// **'Gatunek {other} nie został rozpoznany w katalogu. Porównaj jego wymagania ręcznie przed dodaniem.'**
  String compatibilityUnverifiedStock(String other);

  /// No description provided for @compatibilityStockUnavailable.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się jeszcze sprawdzić całej aktualnej obsady. Zweryfikuj zachowanie i potrzeby pozostałych gatunków ręcznie.'**
  String get compatibilityStockUnavailable;

  /// No description provided for @compatibilityAcknowledgeWarnings.
  ///
  /// In pl, this message translates to:
  /// **'Rozumiem ostrzeżenia i chcę kontynuować.'**
  String get compatibilityAcknowledgeWarnings;

  /// No description provided for @compatibilityAddWithWarning.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj mimo ostrzeżenia'**
  String get compatibilityAddWithWarning;

  /// No description provided for @speciesRequirementsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Najważniejsze wymagania'**
  String get speciesRequirementsTitle;

  /// No description provided for @speciesPurchaseTipsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Przed zakupem'**
  String get speciesPurchaseTipsTitle;

  /// No description provided for @speciesMinimumGroupLabel.
  ///
  /// In pl, this message translates to:
  /// **'Zalecana grupa'**
  String get speciesMinimumGroupLabel;

  /// No description provided for @speciesMinimumGroupValue.
  ///
  /// In pl, this message translates to:
  /// **'od {count} szt.'**
  String speciesMinimumGroupValue(int count);

  /// No description provided for @speciesPurchaseTipGroup.
  ///
  /// In pl, this message translates to:
  /// **'Kup gatunek od razu w grupie co najmniej {count} szt. — pojedyncze osobniki mogą być zestresowane.'**
  String speciesPurchaseTipGroup(int count);

  /// No description provided for @speciesPurchaseTipQuarantine.
  ///
  /// In pl, this message translates to:
  /// **'Zaplanuj kwarantannę i obserwację przed połączeniem nowego gatunku z istniejącą obsadą.'**
  String get speciesPurchaseTipQuarantine;

  /// No description provided for @speciesPurchaseTipMeasurements.
  ///
  /// In pl, this message translates to:
  /// **'Przed zakupem potwierdź aktualną temperaturę, pH i GH oraz stabilność zbiornika.'**
  String get speciesPurchaseTipMeasurements;

  /// No description provided for @speciesPurchaseTipPlants.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdź miejsce, światło, wysokość docelową i sposób sadzenia rośliny.'**
  String get speciesPurchaseTipPlants;

  /// No description provided for @speciesStockReady.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdzono litraż, parametry i rozpoznaną obsadę.'**
  String get speciesStockReady;

  /// No description provided for @compatibilityFilterEmpty.
  ///
  /// In pl, this message translates to:
  /// **'Brak gatunków bez wykrytych konfliktów dla tego wyszukiwania.'**
  String get compatibilityFilterEmpty;

  /// No description provided for @waterAssessmentCritical.
  ///
  /// In pl, this message translates to:
  /// **'Krytyczny'**
  String get waterAssessmentCritical;

  /// No description provided for @waterAssessmentWarning.
  ///
  /// In pl, this message translates to:
  /// **'Uwaga'**
  String get waterAssessmentWarning;

  /// No description provided for @waterAssessmentOutsideOptimum.
  ///
  /// In pl, this message translates to:
  /// **'Poza optimum'**
  String get waterAssessmentOutsideOptimum;

  /// No description provided for @waterAssessmentNormal.
  ///
  /// In pl, this message translates to:
  /// **'W normie'**
  String get waterAssessmentNormal;

  /// No description provided for @waterTestsSyncFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zsynchronizować historii pomiarów wody. Sprawdź połączenie i logowanie.'**
  String get waterTestsSyncFailed;

  /// No description provided for @waterAssessmentCriticalNo3.
  ///
  /// In pl, this message translates to:
  /// **'Krytyczny poziom NO3. Zalecana podmiana 30% wody.'**
  String get waterAssessmentCriticalNo3;

  /// No description provided for @waterAssessmentPhOutsideSafeRange.
  ///
  /// In pl, this message translates to:
  /// **'pH poza bezpiecznym zakresem 6,0-8,0.'**
  String get waterAssessmentPhOutsideSafeRange;

  /// No description provided for @waterAssessmentHighNo3.
  ///
  /// In pl, this message translates to:
  /// **'Wysoki poziom NO3. Zalecana podmiana 30% wody.'**
  String get waterAssessmentHighNo3;

  /// No description provided for @waterAssessmentLowPo4.
  ///
  /// In pl, this message translates to:
  /// **'Niski PO4 zwiększa ryzyko zielenic.'**
  String get waterAssessmentLowPo4;

  /// No description provided for @waterAssessmentHighPo4.
  ///
  /// In pl, this message translates to:
  /// **'Wysoki PO4 zwiększa ryzyko krasnorostów.'**
  String get waterAssessmentHighPo4;

  /// No description provided for @waterAssessmentOutsideMeasurementRange.
  ///
  /// In pl, this message translates to:
  /// **'{parameter} poza zakresem pomiarowym.'**
  String waterAssessmentOutsideMeasurementRange(String parameter);

  /// No description provided for @waterAssessmentOutsideOptimalRange.
  ///
  /// In pl, this message translates to:
  /// **'{parameter} poza optimum {min}-{max}{unit}.'**
  String waterAssessmentOutsideOptimalRange(
    String parameter,
    num min,
    num max,
    String unit,
  );

  /// No description provided for @waterAssessmentWithinOptimalRange.
  ///
  /// In pl, this message translates to:
  /// **'Parametr znajduje się w optymalnym zakresie.'**
  String get waterAssessmentWithinOptimalRange;

  /// No description provided for @waterAssessmentRedfieldRatio.
  ///
  /// In pl, this message translates to:
  /// **'Stosunek NO3:PO4 poza sugerowanym zakresem 10:1-16:1.'**
  String get waterAssessmentRedfieldRatio;

  /// No description provided for @diagnosticCyanobacteriaRiskTitle.
  ///
  /// In pl, this message translates to:
  /// **'Ryzyko sinic'**
  String get diagnosticCyanobacteriaRiskTitle;

  /// No description provided for @diagnosticCyanobacteriaRiskMessage.
  ///
  /// In pl, this message translates to:
  /// **'Bardzo niski NO3 przy obecnym PO4 może sprzyjać sinicom.'**
  String get diagnosticCyanobacteriaRiskMessage;

  /// No description provided for @diagnosticGreenAlgaeRiskTitle.
  ///
  /// In pl, this message translates to:
  /// **'Ryzyko zielenic'**
  String get diagnosticGreenAlgaeRiskTitle;

  /// No description provided for @diagnosticGreenAlgaeRiskMessage.
  ///
  /// In pl, this message translates to:
  /// **'Niski PO4 przy wyższym NO3 może sprzyjać zielenicom.'**
  String get diagnosticGreenAlgaeRiskMessage;

  /// No description provided for @diagnosticDangerousCo2Title.
  ///
  /// In pl, this message translates to:
  /// **'Niebezpieczny poziom CO2'**
  String get diagnosticDangerousCo2Title;

  /// No description provided for @diagnosticDangerousCo2Message.
  ///
  /// In pl, this message translates to:
  /// **'CO2 powyżej 30 ppm może powodować przyduchę ryb.'**
  String get diagnosticDangerousCo2Message;

  /// No description provided for @diagnosticLowCo2Title.
  ///
  /// In pl, this message translates to:
  /// **'Niestabilne lub niskie CO2'**
  String get diagnosticLowCo2Title;

  /// No description provided for @diagnosticLowCo2Message.
  ///
  /// In pl, this message translates to:
  /// **'Niski poziom CO2 może osłabiać rośliny i sprzyjać krasnorostom.'**
  String get diagnosticLowCo2Message;

  /// No description provided for @diagnosticRedAlgaeRiskTitle.
  ///
  /// In pl, this message translates to:
  /// **'Ryzyko krasnorostów'**
  String get diagnosticRedAlgaeRiskTitle;

  /// No description provided for @diagnosticRedAlgaeRiskMessage.
  ///
  /// In pl, this message translates to:
  /// **'Wahania pH/CO2 osłabiają rośliny i sprzyjają krasnorostom.'**
  String get diagnosticRedAlgaeRiskMessage;

  /// No description provided for @diagnosticExcessiveLightingTitle.
  ///
  /// In pl, this message translates to:
  /// **'Długi czas świecenia'**
  String get diagnosticExcessiveLightingTitle;

  /// No description provided for @diagnosticExcessiveLightingMessage.
  ///
  /// In pl, this message translates to:
  /// **'Ponad 9 godzin światła może wzmacniać presję glonów.'**
  String get diagnosticExcessiveLightingMessage;

  /// No description provided for @diagnosticStableParametersTitle.
  ///
  /// In pl, this message translates to:
  /// **'Parametry wyglądają stabilnie'**
  String get diagnosticStableParametersTitle;

  /// No description provided for @diagnosticStableParametersMessage.
  ///
  /// In pl, this message translates to:
  /// **'Nie znaleziono typowych sygnałów nierównowagi.'**
  String get diagnosticStableParametersMessage;

  /// No description provided for @diagnosticActionStabilizeNo3.
  ///
  /// In pl, this message translates to:
  /// **'Przywróć mierzalny, stabilny poziom NO3 bez gwałtownego nawożenia.'**
  String get diagnosticActionStabilizeNo3;

  /// No description provided for @diagnosticActionSupplementPo4.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdź i uzupełniaj PO4 stopniowo, kontrolując NO3.'**
  String get diagnosticActionSupplementPo4;

  /// No description provided for @diagnosticActionReduceCo2AndIncreaseSurfaceMovement.
  ///
  /// In pl, this message translates to:
  /// **'Natychmiast ogranicz CO2 i zwiększ ruch tafli wody.'**
  String get diagnosticActionReduceCo2AndIncreaseSurfaceMovement;

  /// No description provided for @diagnosticActionStabilizeCo2.
  ///
  /// In pl, this message translates to:
  /// **'Ustabilizuj podawanie CO2 i obserwuj reakcję roślin przez kilka dni.'**
  String get diagnosticActionStabilizeCo2;

  /// No description provided for @diagnosticActionStabilizeCo2AndCirculation.
  ///
  /// In pl, this message translates to:
  /// **'Utrzymuj stałe CO2 oraz popraw cyrkulację w całym zbiorniku.'**
  String get diagnosticActionStabilizeCo2AndCirculation;

  /// No description provided for @diagnosticActionReduceLighting.
  ///
  /// In pl, this message translates to:
  /// **'Na czas stabilizacji skróć świecenie do 6-8 godzin.'**
  String get diagnosticActionReduceLighting;

  /// No description provided for @diagnosticActionContinueRegularTesting.
  ///
  /// In pl, this message translates to:
  /// **'Kontynuuj regularne pomiary i utrzymuj stały harmonogram podmian.'**
  String get diagnosticActionContinueRegularTesting;

  /// No description provided for @diagnosticActionMaintainRedfieldRatio.
  ///
  /// In pl, this message translates to:
  /// **'Utrzymuj NO3:PO4 w stabilnym zakresie około 10-20:1.'**
  String get diagnosticActionMaintainRedfieldRatio;

  /// No description provided for @diagnosticRedfieldRatioNoData.
  ///
  /// In pl, this message translates to:
  /// **'Stosunek NO3:PO4: brak danych'**
  String get diagnosticRedfieldRatioNoData;

  /// No description provided for @diagnosticRedfieldRatio.
  ///
  /// In pl, this message translates to:
  /// **'Stosunek NO3:PO4: {ratio}:1'**
  String diagnosticRedfieldRatio(String ratio);

  /// No description provided for @diagnosticActionPlanTitle.
  ///
  /// In pl, this message translates to:
  /// **'Plan działania'**
  String get diagnosticActionPlanTitle;

  /// No description provided for @lastSyncLabel.
  ///
  /// In pl, this message translates to:
  /// **'Ostatnia synchronizacja:'**
  String get lastSyncLabel;

  /// No description provided for @lastSyncNone.
  ///
  /// In pl, this message translates to:
  /// **'brak zapisanych danych'**
  String get lastSyncNone;

  /// No description provided for @done.
  ///
  /// In pl, this message translates to:
  /// **'Gotowe'**
  String get done;

  /// No description provided for @editAction.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj'**
  String get editAction;

  /// No description provided for @deleteAction.
  ///
  /// In pl, this message translates to:
  /// **'Usuń'**
  String get deleteAction;

  /// No description provided for @referralTitle.
  ///
  /// In pl, this message translates to:
  /// **'Program poleceń'**
  String get referralTitle;

  /// No description provided for @referralHeroTitle.
  ///
  /// In pl, this message translates to:
  /// **'Polecaj Akwarysta PRO i zyskaj darmowy dostęp!'**
  String get referralHeroTitle;

  /// No description provided for @referralHeroDescription.
  ///
  /// In pl, this message translates to:
  /// **'Zyskaj 1 miesiąc PRO za każde 3 zaproszone osoby. Twoi znajomi otrzymają 50% zniżki na pierwszy rok.'**
  String get referralHeroDescription;

  /// No description provided for @referralCodeSection.
  ///
  /// In pl, this message translates to:
  /// **'Twój kod'**
  String get referralCodeSection;

  /// No description provided for @copyCode.
  ///
  /// In pl, this message translates to:
  /// **'Kopiuj'**
  String get copyCode;

  /// No description provided for @shareLink.
  ///
  /// In pl, this message translates to:
  /// **'Udostępnij'**
  String get shareLink;

  /// No description provided for @codeCopied.
  ///
  /// In pl, this message translates to:
  /// **'Kod został skopiowany do schowka!'**
  String get codeCopied;

  /// No description provided for @referralProgress.
  ///
  /// In pl, this message translates to:
  /// **'{count} / 3 zaliczonych poleceń'**
  String referralProgress(int count);

  /// No description provided for @invitedUsers.
  ///
  /// In pl, this message translates to:
  /// **'Zaproszone osoby'**
  String get invitedUsers;

  /// No description provided for @noReferrals.
  ///
  /// In pl, this message translates to:
  /// **'Nie masz jeszcze żadnych poleceń.'**
  String get noReferrals;

  /// No description provided for @referralAccepted.
  ///
  /// In pl, this message translates to:
  /// **'Rejestracja zaakceptowana'**
  String get referralAccepted;

  /// No description provided for @activePro.
  ///
  /// In pl, this message translates to:
  /// **'Aktywne PRO'**
  String get activePro;

  /// No description provided for @referralCompleted.
  ///
  /// In pl, this message translates to:
  /// **'Polecenie zaliczone'**
  String get referralCompleted;

  /// No description provided for @awaitingProActivation.
  ///
  /// In pl, this message translates to:
  /// **'Oczekuje na aktywację PRO'**
  String get awaitingProActivation;

  /// No description provided for @referralGoalReached.
  ///
  /// In pl, this message translates to:
  /// **'Cel osiągnięty! Twój darmowy miesiąc PRO jest gotowy.'**
  String get referralGoalReached;

  /// No description provided for @referralProgressHint.
  ///
  /// In pl, this message translates to:
  /// **'Każde aktywne polecenie przybliża Cię do darmowego miesiąca PRO.'**
  String get referralProgressHint;

  /// No description provided for @referralLoadErrorTitle.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się załadować programu'**
  String get referralLoadErrorTitle;

  /// No description provided for @connectionRetry.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdź połączenie i spróbuj ponownie.'**
  String get connectionRetry;

  /// No description provided for @retry.
  ///
  /// In pl, this message translates to:
  /// **'Spróbuj ponownie'**
  String get retry;

  /// No description provided for @refreshReferrals.
  ///
  /// In pl, this message translates to:
  /// **'Odśwież polecenia'**
  String get refreshReferrals;

  /// No description provided for @referralShareText.
  ///
  /// In pl, this message translates to:
  /// **'Dołącz do mnie w Akwarysta PRO i zgarnij 50% zniżki na pierwszy rok! Użyj mojego kodu: {code}'**
  String referralShareText(String code);

  /// No description provided for @referralCodeTooShort.
  ///
  /// In pl, this message translates to:
  /// **'Kod jest za krótki.'**
  String get referralCodeTooShort;

  /// No description provided for @referralInvalidCode.
  ///
  /// In pl, this message translates to:
  /// **'Nie znaleziono takiego kodu polecającego.'**
  String get referralInvalidCode;

  /// No description provided for @referralSelfReferral.
  ///
  /// In pl, this message translates to:
  /// **'Nie możesz użyć własnego kodu polecającego.'**
  String get referralSelfReferral;

  /// No description provided for @referralDeviceUsed.
  ///
  /// In pl, this message translates to:
  /// **'Ten kod został już wykorzystany na tym urządzeniu.'**
  String get referralDeviceUsed;

  /// No description provided for @referralAlreadyReferred.
  ///
  /// In pl, this message translates to:
  /// **'To konto ma już przypisany kod polecający.'**
  String get referralAlreadyReferred;

  /// No description provided for @referralEmailUnverified.
  ///
  /// In pl, this message translates to:
  /// **'Potwierdź adres e-mail, aby zaliczyć polecenie.'**
  String get referralEmailUnverified;

  /// No description provided for @referralOperationUnavailable.
  ///
  /// In pl, this message translates to:
  /// **'Nie można teraz wykonać tej operacji.'**
  String get referralOperationUnavailable;

  /// No description provided for @referralUnauthenticated.
  ///
  /// In pl, this message translates to:
  /// **'Sesja wygasła. Zaloguj się ponownie.'**
  String get referralUnauthenticated;

  /// No description provided for @referralUnavailable.
  ///
  /// In pl, this message translates to:
  /// **'Program poleceń jest chwilowo niedostępny. Spróbuj ponownie.'**
  String get referralUnavailable;

  /// No description provided for @referralInternal.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się przygotować kodu. Spróbuj ponownie.'**
  String get referralInternal;

  /// No description provided for @referralGenericError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wykonać operacji programu poleceń.'**
  String get referralGenericError;

  /// No description provided for @helpCenterTitle.
  ///
  /// In pl, this message translates to:
  /// **'Centrum pomocy'**
  String get helpCenterTitle;

  /// No description provided for @helpHeroTitle.
  ///
  /// In pl, this message translates to:
  /// **'Jesteśmy tu, żeby pomóc'**
  String get helpHeroTitle;

  /// No description provided for @helpHeroDescription.
  ///
  /// In pl, this message translates to:
  /// **'Opisz problem, a zespół Akwarysta PRO wróci do Ciebie z odpowiedzią.'**
  String get helpHeroDescription;

  /// No description provided for @createTicket.
  ///
  /// In pl, this message translates to:
  /// **'Utwórz nowe zgłoszenie'**
  String get createTicket;

  /// No description provided for @myTicketsCount.
  ///
  /// In pl, this message translates to:
  /// **'Moje zgłoszenia ({count})'**
  String myTicketsCount(int count);

  /// No description provided for @quickAnswers.
  ///
  /// In pl, this message translates to:
  /// **'Szybkie odpowiedzi'**
  String get quickAnswers;

  /// No description provided for @faqAiTitle.
  ///
  /// In pl, this message translates to:
  /// **'Co potrafi skaner AI i jakie ma limity?'**
  String get faqAiTitle;

  /// No description provided for @faqAiAnswer.
  ///
  /// In pl, this message translates to:
  /// **'Przed wysłaniem zdjęcia wybierasz cel skanu: identyfikację gatunku, diagnostykę problemów (np. niedobory, glony, gubienie liści) albo oba naraz. W planie Free przysługuje {scans} skan na {days} dni, a historia pokazuje pełne karty {entries} najnowszych skanów. Starsze skany nie są blokowane ani usuwane — otworzysz je z listy w historii. PRO znosi limit skanów i dodaje pełną historię z porównaniem w czasie.'**
  String faqAiAnswer(int scans, int days, int entries);

  /// No description provided for @faqNo3Title.
  ///
  /// In pl, this message translates to:
  /// **'Co zrobić, gdy azotany (NO3) są za wysokie?'**
  String get faqNo3Title;

  /// No description provided for @faqNo3Answer.
  ///
  /// In pl, this message translates to:
  /// **'Wykonaj częściową podmianę wody, ogranicz przekarmianie i sprawdź filtrację biologiczną. Powtarzaj pomiary po podmianie, zamiast obniżać NO3 gwałtownie.'**
  String get faqNo3Answer;

  /// No description provided for @faqRemindersTitle.
  ///
  /// In pl, this message translates to:
  /// **'Jak działają przypomnienia i powiadomienia?'**
  String get faqRemindersTitle;

  /// No description provided for @faqRemindersAnswer.
  ///
  /// In pl, this message translates to:
  /// **'Przypomnienia o podmianie wody, nawożeniu i zadaniach z dziennika są planowane lokalnie na urządzeniu — wystarczy zgoda systemu na powiadomienia. Harmonogram podmian i nawożenia ustawisz osobno dla każdego zbiornika. W Ustawieniach powiadomień znajdziesz też osobny przełącznik „Przypomnienie po dłuższej przerwie” — możesz go w każdej chwili wyłączyć.'**
  String get faqRemindersAnswer;

  /// No description provided for @faqTransferTitle.
  ///
  /// In pl, this message translates to:
  /// **'Jak przenieść dane na nowe urządzenie?'**
  String get faqTransferTitle;

  /// No description provided for @faqTransferAnswer.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj się na nowym urządzeniu tym samym kontem. Dane zapisane w chmurze zostaną zsynchronizowane po chwili.'**
  String get faqTransferAnswer;

  /// No description provided for @faqSubscriptionTitle.
  ///
  /// In pl, this message translates to:
  /// **'Jak zarządzać subskrypcją PRO?'**
  String get faqSubscriptionTitle;

  /// No description provided for @faqSubscriptionAnswer.
  ///
  /// In pl, this message translates to:
  /// **'Subskrypcję PRO anulujesz lub zmienisz w Google Play (Płatności i subskrypcje → Subskrypcje). Aplikacja nie wyświetla reklam ani w planie Free, ani w PRO. Po powrocie do planu Free Twoje dane zostają: zbiorniki, nawozy, skany i wpisy nadal możesz przeglądać, edytować i archiwizować — limity dotyczą tylko dodawania nowych pozycji.'**
  String get faqSubscriptionAnswer;

  /// No description provided for @faqMultipleAquariumsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Ile akwariów mogę prowadzić?'**
  String get faqMultipleAquariumsTitle;

  /// No description provided for @faqMultipleAquariumsAnswer.
  ///
  /// In pl, this message translates to:
  /// **'Plan Free obejmuje {limit} zbiornik, PRO nie ogranicza ich liczby. Aktywne akwarium przełączasz w zarządzaniu akwariami. Jeśli masz więcej zbiorników niż pozwala plan Free (np. po zakończeniu PRO), wszystkie pozostają dostępne do podglądu, edycji i archiwizacji.'**
  String faqMultipleAquariumsAnswer(int limit);

  /// No description provided for @newTicketTitle.
  ///
  /// In pl, this message translates to:
  /// **'Nowe zgłoszenie'**
  String get newTicketTitle;

  /// No description provided for @ticketCategory.
  ///
  /// In pl, this message translates to:
  /// **'Kategoria'**
  String get ticketCategory;

  /// No description provided for @adminDashboardTitle.
  ///
  /// In pl, this message translates to:
  /// **'Panel administratora'**
  String get adminDashboardTitle;

  /// No description provided for @adminDashboardSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Zarządzaj użytkownikami, zgłoszeniami i subskrypcjami'**
  String get adminDashboardSubtitle;

  /// No description provided for @adminStatsTab.
  ///
  /// In pl, this message translates to:
  /// **'Statystyki'**
  String get adminStatsTab;

  /// No description provided for @adminTicketsTab.
  ///
  /// In pl, this message translates to:
  /// **'Zgłoszenia'**
  String get adminTicketsTab;

  /// No description provided for @adminUsersTab.
  ///
  /// In pl, this message translates to:
  /// **'Użytkownicy'**
  String get adminUsersTab;

  /// No description provided for @adminPartnersTab.
  ///
  /// In pl, this message translates to:
  /// **'Partnerzy'**
  String get adminPartnersTab;

  /// No description provided for @adminSubscriptionsTab.
  ///
  /// In pl, this message translates to:
  /// **'Subskrypcje'**
  String get adminSubscriptionsTab;

  /// No description provided for @adminSortUsers.
  ///
  /// In pl, this message translates to:
  /// **'Sortuj użytkowników'**
  String get adminSortUsers;

  /// No description provided for @adminSortLastActive.
  ///
  /// In pl, this message translates to:
  /// **'Ostatnio aktywni'**
  String get adminSortLastActive;

  /// No description provided for @adminSortNewest.
  ///
  /// In pl, this message translates to:
  /// **'Ostatnio zarejestrowani'**
  String get adminSortNewest;

  /// No description provided for @adminSortAlphabetical.
  ///
  /// In pl, this message translates to:
  /// **'Alfabetycznie (A–Z)'**
  String get adminSortAlphabetical;

  /// No description provided for @adminAccessDenied.
  ///
  /// In pl, this message translates to:
  /// **'Wymagany dostęp administratora.'**
  String get adminAccessDenied;

  /// No description provided for @adminLoading.
  ///
  /// In pl, this message translates to:
  /// **'Wczytywanie danych administratora...'**
  String get adminLoading;

  /// No description provided for @adminLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać danych administratora: {error}'**
  String adminLoadError(String error);

  /// No description provided for @adminRetry.
  ///
  /// In pl, this message translates to:
  /// **'Spróbuj ponownie'**
  String get adminRetry;

  /// No description provided for @adminTotalUsers.
  ///
  /// In pl, this message translates to:
  /// **'Zarejestrowani użytkownicy'**
  String get adminTotalUsers;

  /// No description provided for @adminActivePro.
  ///
  /// In pl, this message translates to:
  /// **'Aktywne PRO'**
  String get adminActivePro;

  /// No description provided for @adminMonthlyPlans.
  ///
  /// In pl, this message translates to:
  /// **'Plany miesięczne'**
  String get adminMonthlyPlans;

  /// No description provided for @adminYearlyPlans.
  ///
  /// In pl, this message translates to:
  /// **'Plany roczne'**
  String get adminYearlyPlans;

  /// No description provided for @adminLifetimePlans.
  ///
  /// In pl, this message translates to:
  /// **'Plany na stałe'**
  String get adminLifetimePlans;

  /// No description provided for @adminProConversion.
  ///
  /// In pl, this message translates to:
  /// **'Konwersja PRO'**
  String get adminProConversion;

  /// No description provided for @adminManualGrants.
  ///
  /// In pl, this message translates to:
  /// **'Ręczne nadania'**
  String get adminManualGrants;

  /// No description provided for @adminTotalTickets.
  ///
  /// In pl, this message translates to:
  /// **'Wszystkie zgłoszenia'**
  String get adminTotalTickets;

  /// No description provided for @adminOpenTickets.
  ///
  /// In pl, this message translates to:
  /// **'Otwarte zgłoszenia'**
  String get adminOpenTickets;

  /// No description provided for @adminSuccessfulReferrals.
  ///
  /// In pl, this message translates to:
  /// **'Pomyślne polecenia'**
  String get adminSuccessfulReferrals;

  /// No description provided for @adminFilterAll.
  ///
  /// In pl, this message translates to:
  /// **'Wszystkie'**
  String get adminFilterAll;

  /// No description provided for @adminFilterOpen.
  ///
  /// In pl, this message translates to:
  /// **'Otwarte'**
  String get adminFilterOpen;

  /// No description provided for @adminFilterInProgress.
  ///
  /// In pl, this message translates to:
  /// **'W trakcie'**
  String get adminFilterInProgress;

  /// No description provided for @adminFilterResolved.
  ///
  /// In pl, this message translates to:
  /// **'Rozwiązane'**
  String get adminFilterResolved;

  /// No description provided for @adminFilterClosed.
  ///
  /// In pl, this message translates to:
  /// **'Zamknięte'**
  String get adminFilterClosed;

  /// No description provided for @adminTicketNoReply.
  ///
  /// In pl, this message translates to:
  /// **'Bez odpowiedzi'**
  String get adminTicketNoReply;

  /// No description provided for @adminTicketReplied.
  ///
  /// In pl, this message translates to:
  /// **'Odpowiedziano'**
  String get adminTicketReplied;

  /// No description provided for @adminTicketReplyRead.
  ///
  /// In pl, this message translates to:
  /// **'Odpowiedź odczytana'**
  String get adminTicketReplyRead;

  /// No description provided for @adminDeleteTicket.
  ///
  /// In pl, this message translates to:
  /// **'Usuń zgłoszenie'**
  String get adminDeleteTicket;

  /// No description provided for @adminDeleteTicketTitle.
  ///
  /// In pl, this message translates to:
  /// **'Usunąć zgłoszenie?'**
  String get adminDeleteTicketTitle;

  /// No description provided for @adminDeleteTicketBody.
  ///
  /// In pl, this message translates to:
  /// **'Zgłoszenie „{subject}” zostanie trwale usunięte, także z listy użytkownika. Tej operacji nie można cofnąć.'**
  String adminDeleteTicketBody(String subject);

  /// No description provided for @adminDeleteTicketConfirm.
  ///
  /// In pl, this message translates to:
  /// **'Usuń'**
  String get adminDeleteTicketConfirm;

  /// No description provided for @adminTicketDeleted.
  ///
  /// In pl, this message translates to:
  /// **'Zgłoszenie zostało usunięte.'**
  String get adminTicketDeleted;

  /// No description provided for @adminTicketDeleteError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się usunąć zgłoszenia: {error}'**
  String adminTicketDeleteError(String error);

  /// No description provided for @adminNoTickets.
  ///
  /// In pl, this message translates to:
  /// **'Brak zgłoszeń do wyświetlenia.'**
  String get adminNoTickets;

  /// No description provided for @adminStatusOpen.
  ///
  /// In pl, this message translates to:
  /// **'Otwarte'**
  String get adminStatusOpen;

  /// No description provided for @adminStatusInProgress.
  ///
  /// In pl, this message translates to:
  /// **'W trakcie'**
  String get adminStatusInProgress;

  /// No description provided for @adminStatusResolved.
  ///
  /// In pl, this message translates to:
  /// **'Rozwiązane'**
  String get adminStatusResolved;

  /// No description provided for @adminStatusClosed.
  ///
  /// In pl, this message translates to:
  /// **'Zamknięte'**
  String get adminStatusClosed;

  /// No description provided for @adminTicketDetails.
  ///
  /// In pl, this message translates to:
  /// **'Szczegóły zgłoszenia'**
  String get adminTicketDetails;

  /// No description provided for @adminTicketDescription.
  ///
  /// In pl, this message translates to:
  /// **'Treść zgłoszenia'**
  String get adminTicketDescription;

  /// No description provided for @adminTicketEmail.
  ///
  /// In pl, this message translates to:
  /// **'E-mail zgłaszającego'**
  String get adminTicketEmail;

  /// No description provided for @adminTicketCategory.
  ///
  /// In pl, this message translates to:
  /// **'Kategoria'**
  String get adminTicketCategory;

  /// No description provided for @adminTicketCreated.
  ///
  /// In pl, this message translates to:
  /// **'Utworzono: {date}'**
  String adminTicketCreated(String date);

  /// No description provided for @adminTicketAttachment.
  ///
  /// In pl, this message translates to:
  /// **'Załącznik'**
  String get adminTicketAttachment;

  /// No description provided for @adminSupportReply.
  ///
  /// In pl, this message translates to:
  /// **'Odpowiedź wsparcia'**
  String get adminSupportReply;

  /// No description provided for @adminSaveTicket.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz zgłoszenie'**
  String get adminSaveTicket;

  /// No description provided for @adminTicketSaved.
  ///
  /// In pl, this message translates to:
  /// **'Zgłoszenie zostało zaktualizowane.'**
  String get adminTicketSaved;

  /// No description provided for @adminSearchUsers.
  ///
  /// In pl, this message translates to:
  /// **'Szukaj po imieniu lub e-mailu'**
  String get adminSearchUsers;

  /// No description provided for @adminNoUsers.
  ///
  /// In pl, this message translates to:
  /// **'Nie znaleziono użytkowników.'**
  String get adminNoUsers;

  /// No description provided for @adminFreePlan.
  ///
  /// In pl, this message translates to:
  /// **'Darmowe'**
  String get adminFreePlan;

  /// No description provided for @adminProPlan.
  ///
  /// In pl, this message translates to:
  /// **'PRO'**
  String get adminProPlan;

  /// No description provided for @adminReferralsCount.
  ///
  /// In pl, this message translates to:
  /// **'{count} pomyślnych poleceń'**
  String adminReferralsCount(int count);

  /// No description provided for @adminUserDetails.
  ///
  /// In pl, this message translates to:
  /// **'Szczegóły użytkownika'**
  String get adminUserDetails;

  /// No description provided for @adminUserEmail.
  ///
  /// In pl, this message translates to:
  /// **'E-mail'**
  String get adminUserEmail;

  /// No description provided for @adminSubscriptionPlan.
  ///
  /// In pl, this message translates to:
  /// **'Plan subskrypcji'**
  String get adminSubscriptionPlan;

  /// No description provided for @adminExpiryDate.
  ///
  /// In pl, this message translates to:
  /// **'Wygasa: {date}'**
  String adminExpiryDate(String date);

  /// No description provided for @adminNoExpiry.
  ///
  /// In pl, this message translates to:
  /// **'Bezterminowo'**
  String get adminNoExpiry;

  /// No description provided for @adminSubscriptionsAll.
  ///
  /// In pl, this message translates to:
  /// **'Wszystkie ({count})'**
  String adminSubscriptionsAll(int count);

  /// No description provided for @adminSubscriptionsMonthly.
  ///
  /// In pl, this message translates to:
  /// **'Miesięczne · {active}/{count}'**
  String adminSubscriptionsMonthly(int active, int count);

  /// No description provided for @adminSubscriptionsYearly.
  ///
  /// In pl, this message translates to:
  /// **'Roczne · {active}/{count}'**
  String adminSubscriptionsYearly(int active, int count);

  /// No description provided for @adminSubscriptionsExpiring.
  ///
  /// In pl, this message translates to:
  /// **'Wygasa w 7 dni ({count})'**
  String adminSubscriptionsExpiring(int count);

  /// No description provided for @adminSubscriptionsCanceled.
  ///
  /// In pl, this message translates to:
  /// **'Anulowane ({count})'**
  String adminSubscriptionsCanceled(int count);

  /// No description provided for @adminExpiringSoon.
  ///
  /// In pl, this message translates to:
  /// **'Wygasa wkrótce'**
  String get adminExpiringSoon;

  /// No description provided for @adminCanceledActiveUntil.
  ///
  /// In pl, this message translates to:
  /// **'Anulowana · ważna do {date}'**
  String adminCanceledActiveUntil(String date);

  /// No description provided for @adminTimeRemainingDays.
  ///
  /// In pl, this message translates to:
  /// **'Pozostało: {days} dni, {hours} godz.'**
  String adminTimeRemainingDays(int days, int hours);

  /// No description provided for @adminTimeRemainingHours.
  ///
  /// In pl, this message translates to:
  /// **'Pozostało: {hours} godz., {minutes} min'**
  String adminTimeRemainingHours(int hours, int minutes);

  /// No description provided for @adminNoSubscriptions.
  ///
  /// In pl, this message translates to:
  /// **'Brak zakupionych planów do wyświetlenia.'**
  String get adminNoSubscriptions;

  /// No description provided for @adminExpires.
  ///
  /// In pl, this message translates to:
  /// **'Ważne do'**
  String get adminExpires;

  /// No description provided for @adminOrderId.
  ///
  /// In pl, this message translates to:
  /// **'ID zamówienia'**
  String get adminOrderId;

  /// No description provided for @adminCopyOrderId.
  ///
  /// In pl, this message translates to:
  /// **'Kopiuj ID zamówienia'**
  String get adminCopyOrderId;

  /// No description provided for @adminOrderIdCopied.
  ///
  /// In pl, this message translates to:
  /// **'ID zamówienia skopiowano.'**
  String get adminOrderIdCopied;

  /// No description provided for @adminSubscriptionPaymentTitle.
  ///
  /// In pl, this message translates to:
  /// **'Subskrypcja i płatność'**
  String get adminSubscriptionPaymentTitle;

  /// No description provided for @adminPurchasedAt.
  ///
  /// In pl, this message translates to:
  /// **'Kiedy kupił subskrypcję'**
  String get adminPurchasedAt;

  /// No description provided for @adminValidUntil.
  ///
  /// In pl, this message translates to:
  /// **'Ważność subskrypcji'**
  String get adminValidUntil;

  /// No description provided for @adminLastVerified.
  ///
  /// In pl, this message translates to:
  /// **'Ostatnia weryfikacja'**
  String get adminLastVerified;

  /// No description provided for @adminNoGooglePlayPurchase.
  ///
  /// In pl, this message translates to:
  /// **'Brak zakupu w Google Play'**
  String get adminNoGooglePlayPurchase;

  /// No description provided for @adminPaymentGooglePlay.
  ///
  /// In pl, this message translates to:
  /// **'Płatność zweryfikowana'**
  String get adminPaymentGooglePlay;

  /// No description provided for @adminPaymentTrial.
  ///
  /// In pl, this message translates to:
  /// **'Okres próbny'**
  String get adminPaymentTrial;

  /// No description provided for @adminPaymentGranted.
  ///
  /// In pl, this message translates to:
  /// **'Nadane ręcznie / polecenie'**
  String get adminPaymentGranted;

  /// No description provided for @adminPaymentExpired.
  ///
  /// In pl, this message translates to:
  /// **'Wygasła / nieopłacona'**
  String get adminPaymentExpired;

  /// No description provided for @adminPaymentUnsynced.
  ///
  /// In pl, this message translates to:
  /// **'Aktywna (brak synchronizacji ze sklepem)'**
  String get adminPaymentUnsynced;

  /// No description provided for @adminPlanMonthly.
  ///
  /// In pl, this message translates to:
  /// **'Miesięczny'**
  String get adminPlanMonthly;

  /// No description provided for @adminPlanYearly.
  ///
  /// In pl, this message translates to:
  /// **'Roczny'**
  String get adminPlanYearly;

  /// No description provided for @adminGrantPro.
  ///
  /// In pl, this message translates to:
  /// **'Nadaj PRO'**
  String get adminGrantPro;

  /// No description provided for @adminRevokePro.
  ///
  /// In pl, this message translates to:
  /// **'Odbierz PRO'**
  String get adminRevokePro;

  /// No description provided for @adminGrantProTitle.
  ///
  /// In pl, this message translates to:
  /// **'Przyznaj dostęp PRO'**
  String get adminGrantProTitle;

  /// No description provided for @adminGrantDuration.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz czas dostępu'**
  String get adminGrantDuration;

  /// No description provided for @adminDuration7Days.
  ///
  /// In pl, this message translates to:
  /// **'7 dni'**
  String get adminDuration7Days;

  /// No description provided for @adminDuration1Day.
  ///
  /// In pl, this message translates to:
  /// **'1 dzień (24 godziny)'**
  String get adminDuration1Day;

  /// No description provided for @adminDuration14Days.
  ///
  /// In pl, this message translates to:
  /// **'14 dni'**
  String get adminDuration14Days;

  /// No description provided for @adminDuration1Month.
  ///
  /// In pl, this message translates to:
  /// **'1 miesiąc'**
  String get adminDuration1Month;

  /// No description provided for @adminDuration1Year.
  ///
  /// In pl, this message translates to:
  /// **'1 rok'**
  String get adminDuration1Year;

  /// No description provided for @adminDurationIndefinite.
  ///
  /// In pl, this message translates to:
  /// **'Bezterminowo'**
  String get adminDurationIndefinite;

  /// No description provided for @adminGrantSuccess.
  ///
  /// In pl, this message translates to:
  /// **'Dostęp PRO został przyznany.'**
  String get adminGrantSuccess;

  /// No description provided for @adminRevokeSuccess.
  ///
  /// In pl, this message translates to:
  /// **'Dostęp PRO został odebrany.'**
  String get adminRevokeSuccess;

  /// No description provided for @adminInvitedUsers.
  ///
  /// In pl, this message translates to:
  /// **'Zaproszone osoby'**
  String get adminInvitedUsers;

  /// No description provided for @adminNoInvitedUsers.
  ///
  /// In pl, this message translates to:
  /// **'Brak zaproszonych osób.'**
  String get adminNoInvitedUsers;

  /// No description provided for @adminReferralPending.
  ///
  /// In pl, this message translates to:
  /// **'Oczekujące'**
  String get adminReferralPending;

  /// No description provided for @adminReferralCompleted.
  ///
  /// In pl, this message translates to:
  /// **'Zakończone'**
  String get adminReferralCompleted;

  /// No description provided for @adminNameUnavailable.
  ///
  /// In pl, this message translates to:
  /// **'Brak nazwy'**
  String get adminNameUnavailable;

  /// No description provided for @adminConfirmRevokeTitle.
  ///
  /// In pl, this message translates to:
  /// **'Odebrać dostęp PRO?'**
  String get adminConfirmRevokeTitle;

  /// No description provided for @adminConfirmRevokeBody.
  ///
  /// In pl, this message translates to:
  /// **'Użytkownik natychmiast utraci dostęp PRO.'**
  String get adminConfirmRevokeBody;

  /// No description provided for @adminConfirm.
  ///
  /// In pl, this message translates to:
  /// **'Potwierdź'**
  String get adminConfirm;

  /// No description provided for @adminCancel.
  ///
  /// In pl, this message translates to:
  /// **'Anuluj'**
  String get adminCancel;

  /// No description provided for @adminAddPartner.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj partnera'**
  String get adminAddPartner;

  /// No description provided for @adminEditPartner.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj partnera'**
  String get adminEditPartner;

  /// No description provided for @adminNoPartners.
  ///
  /// In pl, this message translates to:
  /// **'Nie ma jeszcze partnerów. Dodaj pierwszy wpis.'**
  String get adminNoPartners;

  /// No description provided for @adminPartnerVisibility.
  ///
  /// In pl, this message translates to:
  /// **'Widoczny dla użytkowników'**
  String get adminPartnerVisibility;

  /// No description provided for @adminPartnerVisibilityHint.
  ///
  /// In pl, this message translates to:
  /// **'Ukryci partnerzy pozostają dostępni w panelu administratora.'**
  String get adminPartnerVisibilityHint;

  /// No description provided for @adminPartnerVisibilitySaved.
  ///
  /// In pl, this message translates to:
  /// **'Zapisano widoczność partnera.'**
  String get adminPartnerVisibilitySaved;

  /// No description provided for @adminPartnerName.
  ///
  /// In pl, this message translates to:
  /// **'Nazwa'**
  String get adminPartnerName;

  /// No description provided for @adminPartnerCategory.
  ///
  /// In pl, this message translates to:
  /// **'Kategoria'**
  String get adminPartnerCategory;

  /// No description provided for @adminPartnerSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Krótki podtytuł (opcjonalnie)'**
  String get adminPartnerSubtitle;

  /// No description provided for @adminPartnerDescription.
  ///
  /// In pl, this message translates to:
  /// **'Opis'**
  String get adminPartnerDescription;

  /// No description provided for @adminPartnerUrl.
  ///
  /// In pl, this message translates to:
  /// **'Adres URL'**
  String get adminPartnerUrl;

  /// No description provided for @adminPartnerPromoCode.
  ///
  /// In pl, this message translates to:
  /// **'Kod rabatowy (opcjonalnie)'**
  String get adminPartnerPromoCode;

  /// No description provided for @adminPartnerPromoText.
  ///
  /// In pl, this message translates to:
  /// **'Tekst promocji (opcjonalnie)'**
  String get adminPartnerPromoText;

  /// No description provided for @adminPartnerTip.
  ///
  /// In pl, this message translates to:
  /// **'Porada partnera (opcjonalnie)'**
  String get adminPartnerTip;

  /// No description provided for @adminPartnerOrderLabel.
  ///
  /// In pl, this message translates to:
  /// **'Kolejność'**
  String get adminPartnerOrderLabel;

  /// No description provided for @adminPartnerOrder.
  ///
  /// In pl, this message translates to:
  /// **'Kolejność: {order}'**
  String adminPartnerOrder(int order);

  /// No description provided for @adminPartnerRequired.
  ///
  /// In pl, this message translates to:
  /// **'To pole jest wymagane.'**
  String get adminPartnerRequired;

  /// No description provided for @adminPartnerInvalidUrl.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz poprawny adres zaczynający się od http:// lub https://.'**
  String get adminPartnerInvalidUrl;

  /// No description provided for @adminPartnerOrderInvalid.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz prawidłową liczbę całkowitą.'**
  String get adminPartnerOrderInvalid;

  /// No description provided for @adminRegisteredAt.
  ///
  /// In pl, this message translates to:
  /// **'Data rejestracji'**
  String get adminRegisteredAt;

  /// No description provided for @adminLastActiveAt.
  ///
  /// In pl, this message translates to:
  /// **'Ostatnia aktywność'**
  String get adminLastActiveAt;

  /// No description provided for @adminNoData.
  ///
  /// In pl, this message translates to:
  /// **'Brak danych'**
  String get adminNoData;

  /// No description provided for @adminSendPasswordReset.
  ///
  /// In pl, this message translates to:
  /// **'Wyślij link do resetu hasła'**
  String get adminSendPasswordReset;

  /// No description provided for @adminPasswordResetSent.
  ///
  /// In pl, this message translates to:
  /// **'Link do resetu hasła został wysłany.'**
  String get adminPasswordResetSent;

  /// No description provided for @adminPasswordResetGoogleOnly.
  ///
  /// In pl, this message translates to:
  /// **'To konto korzysta z logowania Google i nie ma hasła do zresetowania.'**
  String get adminPasswordResetGoogleOnly;

  /// No description provided for @adminDeleteAccount.
  ///
  /// In pl, this message translates to:
  /// **'Usuń konto'**
  String get adminDeleteAccount;

  /// No description provided for @adminDeleteAccountTitle.
  ///
  /// In pl, this message translates to:
  /// **'Nieodwracalne usunięcie konta'**
  String get adminDeleteAccountTitle;

  /// No description provided for @adminDeleteAccountBody.
  ///
  /// In pl, this message translates to:
  /// **'Usunięcie obejmie konto logowania, dane użytkownika, pliki i powiązane dokumenty. Tej operacji nie można cofnąć.'**
  String get adminDeleteAccountBody;

  /// No description provided for @adminDeleteAccountSecondTitle.
  ///
  /// In pl, this message translates to:
  /// **'Czy na pewno usunąć użytkownika?'**
  String get adminDeleteAccountSecondTitle;

  /// No description provided for @adminDeleteAccountSecondBody.
  ///
  /// In pl, this message translates to:
  /// **'Potwierdź ponownie usunięcie konta {email}.'**
  String adminDeleteAccountSecondBody(String email);

  /// No description provided for @adminDeleteAccountSuccess.
  ///
  /// In pl, this message translates to:
  /// **'Konto użytkownika zostało usunięte.'**
  String get adminDeleteAccountSuccess;

  /// No description provided for @adminEmailUnavailable.
  ///
  /// In pl, this message translates to:
  /// **'Brak adresu e-mail dla tego konta.'**
  String get adminEmailUnavailable;

  /// No description provided for @adminAccountProvidersLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się sprawdzić metody logowania użytkownika.'**
  String get adminAccountProvidersLoadError;

  /// No description provided for @journalEntryDetails.
  ///
  /// In pl, this message translates to:
  /// **'Szczegóły wpisu'**
  String get journalEntryDetails;

  /// No description provided for @journalEntryDate.
  ///
  /// In pl, this message translates to:
  /// **'Data wpisu'**
  String get journalEntryDate;

  /// No description provided for @journalEntryParameters.
  ///
  /// In pl, this message translates to:
  /// **'Powiązane parametry'**
  String get journalEntryParameters;

  /// No description provided for @journalEditEntry.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj wpis'**
  String get journalEditEntry;

  /// No description provided for @journalEntryUpdated.
  ///
  /// In pl, this message translates to:
  /// **'Wpis został zaktualizowany.'**
  String get journalEntryUpdated;

  /// No description provided for @journalDeleteEntryTitle.
  ///
  /// In pl, this message translates to:
  /// **'Usunąć wpis?'**
  String get journalDeleteEntryTitle;

  /// No description provided for @journalDeleteEntryBody.
  ///
  /// In pl, this message translates to:
  /// **'Wpis „{title}” zostanie trwale usunięty.'**
  String journalDeleteEntryBody(String title);

  /// No description provided for @journalEntryDeleted.
  ///
  /// In pl, this message translates to:
  /// **'Wpis został usunięty.'**
  String get journalEntryDeleted;

  /// No description provided for @journalEntryDeleteError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się usunąć wpisu.'**
  String get journalEntryDeleteError;

  /// No description provided for @journalEntryUpdateError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zaktualizować wpisu.'**
  String get journalEntryUpdateError;

  /// No description provided for @ticketBugCategory.
  ///
  /// In pl, this message translates to:
  /// **'🐛 Zgłoś błąd w aplikacji'**
  String get ticketBugCategory;

  /// No description provided for @ticketFeatureCategory.
  ///
  /// In pl, this message translates to:
  /// **'💡 Propozycja funkcji / pomysł'**
  String get ticketFeatureCategory;

  /// No description provided for @ticketSubscriptionCategory.
  ///
  /// In pl, this message translates to:
  /// **'💳 Problem z płatnością / subskrypcją PRO'**
  String get ticketSubscriptionCategory;

  /// No description provided for @ticketBusinessCategory.
  ///
  /// In pl, this message translates to:
  /// **'🤝 Współpraca / kontakt biznesowy'**
  String get ticketBusinessCategory;

  /// No description provided for @ticketOtherCategory.
  ///
  /// In pl, this message translates to:
  /// **'❓ Inne zapytanie'**
  String get ticketOtherCategory;

  /// No description provided for @ticketSubject.
  ///
  /// In pl, this message translates to:
  /// **'Tytuł'**
  String get ticketSubject;

  /// No description provided for @ticketSubjectHint.
  ///
  /// In pl, this message translates to:
  /// **'Krótko opisz problem'**
  String get ticketSubjectHint;

  /// No description provided for @ticketDescription.
  ///
  /// In pl, this message translates to:
  /// **'Szczegółowy opis'**
  String get ticketDescription;

  /// No description provided for @ticketDescriptionHint.
  ///
  /// In pl, this message translates to:
  /// **'Co się wydarzyło? Jak można odtworzyć problem?'**
  String get ticketDescriptionHint;

  /// No description provided for @ticketDescriptionMin.
  ///
  /// In pl, this message translates to:
  /// **'Opis musi mieć co najmniej 15 znaków.'**
  String get ticketDescriptionMin;

  /// No description provided for @ticketSubjectRequired.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz tytuł zgłoszenia.'**
  String get ticketSubjectRequired;

  /// No description provided for @ticketAuthRequired.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj się, aby wysłać zgłoszenie.'**
  String get ticketAuthRequired;

  /// No description provided for @ticketPermissionError.
  ///
  /// In pl, this message translates to:
  /// **'Brak uprawnień do zgłoszeń. Zaloguj się ponownie.'**
  String get ticketPermissionError;

  /// No description provided for @ticketOfflineError.
  ///
  /// In pl, this message translates to:
  /// **'Brak połączenia z internetem. Sprawdź sieć i spróbuj ponownie.'**
  String get ticketOfflineError;

  /// No description provided for @ticketIndexError.
  ///
  /// In pl, this message translates to:
  /// **'Nie można pobrać zgłoszeń. Baza danych wymaga indeksu Firestore.'**
  String get ticketIndexError;

  /// No description provided for @ticketGenericError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wykonać operacji. Spróbuj ponownie.'**
  String get ticketGenericError;

  /// No description provided for @attachImage.
  ///
  /// In pl, this message translates to:
  /// **'Załącz zdjęcie / zrzut ekranu'**
  String get attachImage;

  /// No description provided for @changeAttachment.
  ///
  /// In pl, this message translates to:
  /// **'Zmień załącznik: {name}'**
  String changeAttachment(String name);

  /// No description provided for @removeAttachment.
  ///
  /// In pl, this message translates to:
  /// **'Usuń załącznik'**
  String get removeAttachment;

  /// No description provided for @sendingTicket.
  ///
  /// In pl, this message translates to:
  /// **'Wysyłanie...'**
  String get sendingTicket;

  /// No description provided for @sendTicket.
  ///
  /// In pl, this message translates to:
  /// **'Wyślij zgłoszenie'**
  String get sendTicket;

  /// No description provided for @ticketSent.
  ///
  /// In pl, this message translates to:
  /// **'Zgłoszenie zostało wysłane.'**
  String get ticketSent;

  /// No description provided for @ticketPhotoReadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się odczytać zdjęcia: {error}'**
  String ticketPhotoReadError(String error);

  /// No description provided for @myTicketsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Moje zgłoszenia'**
  String get myTicketsTitle;

  /// No description provided for @noTickets.
  ///
  /// In pl, this message translates to:
  /// **'Nie masz jeszcze żadnych zgłoszeń.'**
  String get noTickets;

  /// No description provided for @ticketDetails.
  ///
  /// In pl, this message translates to:
  /// **'Szczegóły zgłoszenia'**
  String get ticketDetails;

  /// No description provided for @ticketSupportReply.
  ///
  /// In pl, this message translates to:
  /// **'Odpowiedź od wsparcia'**
  String get ticketSupportReply;

  /// No description provided for @ticketCreatedAt.
  ///
  /// In pl, this message translates to:
  /// **'Utworzono: {date}'**
  String ticketCreatedAt(String date);

  /// No description provided for @ticketDescriptionSection.
  ///
  /// In pl, this message translates to:
  /// **'Opis zgłoszenia'**
  String get ticketDescriptionSection;

  /// No description provided for @ticketTechnicalInfo.
  ///
  /// In pl, this message translates to:
  /// **'Informacje techniczne'**
  String get ticketTechnicalInfo;

  /// No description provided for @ticketAttachmentError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wyświetlić załącznika.'**
  String get ticketAttachmentError;

  /// No description provided for @ticketStatusOpen.
  ///
  /// In pl, this message translates to:
  /// **'Otwarte'**
  String get ticketStatusOpen;

  /// No description provided for @ticketStatusInProgress.
  ///
  /// In pl, this message translates to:
  /// **'W trakcie'**
  String get ticketStatusInProgress;

  /// No description provided for @ticketStatusResolved.
  ///
  /// In pl, this message translates to:
  /// **'Rozwiązane'**
  String get ticketStatusResolved;

  /// No description provided for @ticketStatusClosed.
  ///
  /// In pl, this message translates to:
  /// **'Zamknięte'**
  String get ticketStatusClosed;

  /// No description provided for @categoryShrimp.
  ///
  /// In pl, this message translates to:
  /// **'Krewetki'**
  String get categoryShrimp;

  /// No description provided for @categorySnails.
  ///
  /// In pl, this message translates to:
  /// **'Ślimaki'**
  String get categorySnails;

  /// No description provided for @categoryCrabs.
  ///
  /// In pl, this message translates to:
  /// **'Kraby'**
  String get categoryCrabs;

  /// No description provided for @categoryCorals.
  ///
  /// In pl, this message translates to:
  /// **'Korale'**
  String get categoryCorals;

  /// No description provided for @feedingNotes.
  ///
  /// In pl, this message translates to:
  /// **'Karmienie'**
  String get feedingNotes;

  /// No description provided for @behaviorNotes.
  ///
  /// In pl, this message translates to:
  /// **'Zachowanie'**
  String get behaviorNotes;

  /// No description provided for @careNotes.
  ///
  /// In pl, this message translates to:
  /// **'Wymagania pielęgnacyjne'**
  String get careNotes;

  /// No description provided for @compatibilityNotChecked.
  ///
  /// In pl, this message translates to:
  /// **'Niepełna ocena'**
  String get compatibilityNotChecked;

  /// No description provided for @livestockUnverifiedSpecies.
  ///
  /// In pl, this message translates to:
  /// **'Nie oceniono {count} pozycji spoza katalogu. Sprawdź ich wymagania ręcznie.'**
  String livestockUnverifiedSpecies(int count);

  /// No description provided for @categoryOther.
  ///
  /// In pl, this message translates to:
  /// **'Inne'**
  String get categoryOther;

  /// No description provided for @categoryFauna.
  ///
  /// In pl, this message translates to:
  /// **'Fauna'**
  String get categoryFauna;

  /// No description provided for @categoryFlora.
  ///
  /// In pl, this message translates to:
  /// **'Flora'**
  String get categoryFlora;

  /// No description provided for @speciesCategoryLabel.
  ///
  /// In pl, this message translates to:
  /// **'Gatunki'**
  String get speciesCategoryLabel;

  /// No description provided for @category.
  ///
  /// In pl, this message translates to:
  /// **'Kategoria'**
  String get category;

  /// No description provided for @livestockCount.
  ///
  /// In pl, this message translates to:
  /// **'Liczba: {count}'**
  String livestockCount(int count);

  /// No description provided for @plantPositionForeground.
  ///
  /// In pl, this message translates to:
  /// **'I plan'**
  String get plantPositionForeground;

  /// No description provided for @plantPositionMidground.
  ///
  /// In pl, this message translates to:
  /// **'II plan'**
  String get plantPositionMidground;

  /// No description provided for @plantPositionBackground.
  ///
  /// In pl, this message translates to:
  /// **'III plan'**
  String get plantPositionBackground;

  /// No description provided for @plantPositionEpiphyte.
  ///
  /// In pl, this message translates to:
  /// **'Epifit'**
  String get plantPositionEpiphyte;

  /// No description provided for @plantPositionFloating.
  ///
  /// In pl, this message translates to:
  /// **'Pływająca'**
  String get plantPositionFloating;

  /// No description provided for @plantPositionFieldLabel.
  ///
  /// In pl, this message translates to:
  /// **'Pozycja rośliny'**
  String get plantPositionFieldLabel;

  /// No description provided for @journalCategoryObservation.
  ///
  /// In pl, this message translates to:
  /// **'Obserwacja'**
  String get journalCategoryObservation;

  /// No description provided for @journalCategoryFishHealth.
  ///
  /// In pl, this message translates to:
  /// **'Zdrowie ryb'**
  String get journalCategoryFishHealth;

  /// No description provided for @journalCategoryPlantGrowth.
  ///
  /// In pl, this message translates to:
  /// **'Wzrost roślin'**
  String get journalCategoryPlantGrowth;

  /// No description provided for @journalCategoryAlgae.
  ///
  /// In pl, this message translates to:
  /// **'Glony'**
  String get journalCategoryAlgae;

  /// No description provided for @journalCategoryEquipment.
  ///
  /// In pl, this message translates to:
  /// **'Sprzęt / inwestycje'**
  String get journalCategoryEquipment;

  /// No description provided for @aquariumsSectionTitle.
  ///
  /// In pl, this message translates to:
  /// **'Moje akwaria'**
  String get aquariumsSectionTitle;

  /// No description provided for @cloudSyncSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Dane synchronizowane w chmurze'**
  String get cloudSyncSubtitle;

  /// No description provided for @addAquariumTooltip.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj akwarium'**
  String get addAquariumTooltip;

  /// No description provided for @aquariumAddedMessage.
  ///
  /// In pl, this message translates to:
  /// **'Akwarium zostało dodane.'**
  String get aquariumAddedMessage;

  /// No description provided for @aquariumUpdatedMessage.
  ///
  /// In pl, this message translates to:
  /// **'Akwarium zostało zapisane.'**
  String get aquariumUpdatedMessage;

  /// No description provided for @deleteAquariumTitle.
  ///
  /// In pl, this message translates to:
  /// **'Usunąć akwarium?'**
  String get deleteAquariumTitle;

  /// No description provided for @deleteAquariumPrompt.
  ///
  /// In pl, this message translates to:
  /// **'Akwarium „{name}” i wszystkie jego pomiary zostaną usunięte.'**
  String deleteAquariumPrompt(String name);

  /// No description provided for @aquariumDeletedMessage.
  ///
  /// In pl, this message translates to:
  /// **'Akwarium zostało usunięte.'**
  String get aquariumDeletedMessage;

  /// No description provided for @aquariumLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać akwariów. Spróbuj ponownie.'**
  String get aquariumLoadError;

  /// No description provided for @aquariumPickerLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać akwariów: {error}'**
  String aquariumPickerLoadError(String error);

  /// No description provided for @aquariumEstablishedOn.
  ///
  /// In pl, this message translates to:
  /// **'Założone {date}'**
  String aquariumEstablishedOn(String date);

  /// No description provided for @addAquariumTitle.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj akwarium'**
  String get addAquariumTitle;

  /// No description provided for @aquariumNameLabel.
  ///
  /// In pl, this message translates to:
  /// **'Nazwa akwarium'**
  String get aquariumNameLabel;

  /// No description provided for @aquariumNameRequired.
  ///
  /// In pl, this message translates to:
  /// **'Podaj nazwę akwarium.'**
  String get aquariumNameRequired;

  /// No description provided for @aquariumCapacityLabel.
  ///
  /// In pl, this message translates to:
  /// **'Pojemność'**
  String get aquariumCapacityLabel;

  /// No description provided for @aquariumCapacityInvalid.
  ///
  /// In pl, this message translates to:
  /// **'Podaj pojemność większą od zera.'**
  String get aquariumCapacityInvalid;

  /// No description provided for @aquariumTypeLabel.
  ///
  /// In pl, this message translates to:
  /// **'Typ akwarium'**
  String get aquariumTypeLabel;

  /// No description provided for @aquariumSetupDateLabel.
  ///
  /// In pl, this message translates to:
  /// **'Data założenia'**
  String get aquariumSetupDateLabel;

  /// No description provided for @aquariumOptionsTooltip.
  ///
  /// In pl, this message translates to:
  /// **'Opcje akwarium'**
  String get aquariumOptionsTooltip;

  /// No description provided for @noAquariumsAdded.
  ///
  /// In pl, this message translates to:
  /// **'Brak dodanych akwariów'**
  String get noAquariumsAdded;

  /// No description provided for @addFirstAquariumAction.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj pierwsze akwarium'**
  String get addFirstAquariumAction;

  /// No description provided for @aquariumDetailsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Szczegóły akwarium'**
  String get aquariumDetailsTitle;

  /// No description provided for @aquariumDetailsLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać szczegółów akwarium.'**
  String get aquariumDetailsLoadError;

  /// No description provided for @noWaterMeasurements.
  ///
  /// In pl, this message translates to:
  /// **'Brak pomiarów parametrów wody.'**
  String get noWaterMeasurements;

  /// No description provided for @reportPdfAction.
  ///
  /// In pl, this message translates to:
  /// **'Raport PDF'**
  String get reportPdfAction;

  /// No description provided for @reportPdfMaintenanceAction.
  ///
  /// In pl, this message translates to:
  /// **'Raport PDF i plan konserwacji'**
  String get reportPdfMaintenanceAction;

  /// No description provided for @reportProHeadline.
  ///
  /// In pl, this message translates to:
  /// **'Eksportuj historię parametrów, nawożenia i prac przy zbiorniku do PDF w Akwarysta PRO.'**
  String get reportProHeadline;

  /// No description provided for @reportRangeTitle.
  ///
  /// In pl, this message translates to:
  /// **'Raport historii zbiornika'**
  String get reportRangeTitle;

  /// No description provided for @reportRangeDescription.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz okres pomiarów i czynności uwzględnionych w raporcie PDF.'**
  String get reportRangeDescription;

  /// No description provided for @reportRangeDays.
  ///
  /// In pl, this message translates to:
  /// **'Ostatnie {days} dni'**
  String reportRangeDays(int days);

  /// No description provided for @reportGenerateAction.
  ///
  /// In pl, this message translates to:
  /// **'Generuj i udostępnij'**
  String get reportGenerateAction;

  /// No description provided for @reportGenerationError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wygenerować raportu: {error}'**
  String reportGenerationError(String error);

  /// No description provided for @estimatedWeightLabel.
  ///
  /// In pl, this message translates to:
  /// **'Szacowana waga'**
  String get estimatedWeightLabel;

  /// No description provided for @browseSpeciesAtlas.
  ///
  /// In pl, this message translates to:
  /// **'Przeglądaj atlas gatunków'**
  String get browseSpeciesAtlas;

  /// No description provided for @addCustomSpecies.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj własny gatunek'**
  String get addCustomSpecies;

  /// No description provided for @speciesNameLabel.
  ///
  /// In pl, this message translates to:
  /// **'Nazwa gatunkowa'**
  String get speciesNameLabel;

  /// No description provided for @speciesNameRequired.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz nazwę gatunku.'**
  String get speciesNameRequired;

  /// No description provided for @latinNameOptionalLabel.
  ///
  /// In pl, this message translates to:
  /// **'Nazwa łacińska (opcjonalnie)'**
  String get latinNameOptionalLabel;

  /// No description provided for @speciesCountLabel.
  ///
  /// In pl, this message translates to:
  /// **'Liczba sztuk'**
  String get speciesCountLabel;

  /// No description provided for @positiveCountRequired.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz liczbę większą od zera.'**
  String get positiveCountRequired;

  /// No description provided for @addFirstSpecies.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj pierwszy gatunek'**
  String get addFirstSpecies;

  /// No description provided for @livestockLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać obsady akwarium.'**
  String get livestockLoadError;

  /// No description provided for @livestockSyncError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zsynchronizować obsady: {error}'**
  String livestockSyncError(String error);

  /// No description provided for @signInToViewLivestock.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj się, aby zobaczyć obsadę.'**
  String get signInToViewLivestock;

  /// No description provided for @unknownSpecies.
  ///
  /// In pl, this message translates to:
  /// **'Nieznany gatunek'**
  String get unknownSpecies;

  /// No description provided for @addedOnDate.
  ///
  /// In pl, this message translates to:
  /// **'Dodano: {date}'**
  String addedOnDate(String date);

  /// No description provided for @decreaseQuantityTooltip.
  ///
  /// In pl, this message translates to:
  /// **'Zmniejsz ilość'**
  String get decreaseQuantityTooltip;

  /// No description provided for @increaseQuantityTooltip.
  ///
  /// In pl, this message translates to:
  /// **'Zwiększ ilość'**
  String get increaseQuantityTooltip;

  /// No description provided for @stockHealthTitle.
  ///
  /// In pl, this message translates to:
  /// **'Zdrowie i zgodność obsady'**
  String get stockHealthTitle;

  /// No description provided for @livestockWarnings.
  ///
  /// In pl, this message translates to:
  /// **'Ostrzeżenia'**
  String get livestockWarnings;

  /// No description provided for @livestockCompatible.
  ///
  /// In pl, this message translates to:
  /// **'Zgodna'**
  String get livestockCompatible;

  /// No description provided for @minimumVolumeForStock.
  ///
  /// In pl, this message translates to:
  /// **'Minimalna objętość dla obsady: {required} l / {capacity} l'**
  String minimumVolumeForStock(int required, String capacity);

  /// No description provided for @stockCapacityExceeded.
  ///
  /// In pl, this message translates to:
  /// **'Wymagania obsady przekraczają pojemność akwarium o {liters} l.'**
  String stockCapacityExceeded(int liters);

  /// No description provided for @noSharedRangeFor.
  ///
  /// In pl, this message translates to:
  /// **'Brak wspólnego zakresu dla: {conflicts}'**
  String noSharedRangeFor(String conflicts);

  /// No description provided for @calendarTasksTitle.
  ///
  /// In pl, this message translates to:
  /// **'Kalendarz zadań'**
  String get calendarTasksTitle;

  /// No description provided for @addTask.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj zadanie'**
  String get addTask;

  /// No description provided for @newTask.
  ///
  /// In pl, this message translates to:
  /// **'Nowe zadanie'**
  String get newTask;

  /// No description provided for @taskTitleLabel.
  ///
  /// In pl, this message translates to:
  /// **'Tytuł'**
  String get taskTitleLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In pl, this message translates to:
  /// **'Opis'**
  String get descriptionLabel;

  /// No description provided for @reminderTimeLabel.
  ///
  /// In pl, this message translates to:
  /// **'Godzina przypomnienia'**
  String get reminderTimeLabel;

  /// No description provided for @noteLabel.
  ///
  /// In pl, this message translates to:
  /// **'Notatka'**
  String get noteLabel;

  /// No description provided for @tagsCommaSeparated.
  ///
  /// In pl, this message translates to:
  /// **'Tagi, oddziel przecinkami'**
  String get tagsCommaSeparated;

  /// No description provided for @attachLatestWaterMeasurement.
  ///
  /// In pl, this message translates to:
  /// **'Podepnij ostatni pomiar wody'**
  String get attachLatestWaterMeasurement;

  /// No description provided for @photosReadyToSave.
  ///
  /// In pl, this message translates to:
  /// **'{count} zdjęć gotowych do zapisu'**
  String photosReadyToSave(int count);

  /// No description provided for @entryAddedMessage.
  ///
  /// In pl, this message translates to:
  /// **'Wpis został dodany.'**
  String get entryAddedMessage;

  /// No description provided for @reminderAddedMessage.
  ///
  /// In pl, this message translates to:
  /// **'Przypomnienie zostało dodane.'**
  String get reminderAddedMessage;

  /// No description provided for @addEntryTooltip.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj wpis'**
  String get addEntryTooltip;

  /// No description provided for @addReminderTooltip.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj przypomnienie'**
  String get addReminderTooltip;

  /// No description provided for @calendarLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać kalendarza. Spróbuj ponownie później.'**
  String get calendarLoadError;

  /// No description provided for @journalLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać dziennika.'**
  String get journalLoadError;

  /// No description provided for @noJournalEntries.
  ///
  /// In pl, this message translates to:
  /// **'Brak wpisów. Dodaj pierwszą obserwację.'**
  String get noJournalEntries;

  /// No description provided for @compareBeforeAfterTitle.
  ///
  /// In pl, this message translates to:
  /// **'Porównywarka przed / po'**
  String get compareBeforeAfterTitle;

  /// No description provided for @photoCompareMinimumCount.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj co najmniej dwa zdjęcia do dziennika.'**
  String get photoCompareMinimumCount;

  /// No description provided for @photoThen.
  ///
  /// In pl, this message translates to:
  /// **'Wtedy'**
  String get photoThen;

  /// No description provided for @photoNow.
  ///
  /// In pl, this message translates to:
  /// **'Teraz'**
  String get photoNow;

  /// No description provided for @showPassword.
  ///
  /// In pl, this message translates to:
  /// **'Pokaż hasło'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In pl, this message translates to:
  /// **'Ukryj hasło'**
  String get hidePassword;

  /// No description provided for @back.
  ///
  /// In pl, this message translates to:
  /// **'Wróć'**
  String get back;

  /// No description provided for @referralCodeOptional.
  ///
  /// In pl, this message translates to:
  /// **'Masz kod polecający? (opcjonalnie)'**
  String get referralCodeOptional;

  /// No description provided for @firebaseGenericError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się połączyć z Firebase.'**
  String get firebaseGenericError;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In pl, this message translates to:
  /// **'Resetowanie hasła'**
  String get resetPasswordTitle;

  /// No description provided for @emailAddressLabel.
  ///
  /// In pl, this message translates to:
  /// **'Adres e-mail'**
  String get emailAddressLabel;

  /// No description provided for @sendResetLinkAction.
  ///
  /// In pl, this message translates to:
  /// **'Wyślij link'**
  String get sendResetLinkAction;

  /// No description provided for @passwordResetSuccess.
  ///
  /// In pl, this message translates to:
  /// **'Link do resetu hasła został wysłany.'**
  String get passwordResetSuccess;

  /// No description provided for @signInToViewPhotos.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj się, aby zobaczyć zdjęcia.'**
  String get signInToViewPhotos;

  /// No description provided for @photoLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać zdjęć.'**
  String get photoLoadError;

  /// No description provided for @compareFirstLatestPhotos.
  ///
  /// In pl, this message translates to:
  /// **'Porównaj pierwsze i najnowsze zdjęcie'**
  String get compareFirstLatestPhotos;

  /// No description provided for @unlimitedPhotoJournal.
  ///
  /// In pl, this message translates to:
  /// **'Nielimitowany dziennik zdjęć'**
  String get unlimitedPhotoJournal;

  /// No description provided for @photoSavedMessage.
  ///
  /// In pl, this message translates to:
  /// **'Zdjęcie zostało zapisane.'**
  String get photoSavedMessage;

  /// No description provided for @photoCaptionTitle.
  ///
  /// In pl, this message translates to:
  /// **'Opis zdjęcia'**
  String get photoCaptionTitle;

  /// No description provided for @optionalPhotoDescription.
  ///
  /// In pl, this message translates to:
  /// **'Opcjonalny opis'**
  String get optionalPhotoDescription;

  /// No description provided for @mainPhoto.
  ///
  /// In pl, this message translates to:
  /// **'Zdjęcie główne'**
  String get mainPhoto;

  /// No description provided for @setAsAquariumCover.
  ///
  /// In pl, this message translates to:
  /// **'Ustaw jako okładkę akwarium'**
  String get setAsAquariumCover;

  /// No description provided for @twoPhotosRequired.
  ///
  /// In pl, this message translates to:
  /// **'Potrzebujesz co najmniej dwóch zdjęć.'**
  String get twoPhotosRequired;

  /// No description provided for @compareProgressTitle.
  ///
  /// In pl, this message translates to:
  /// **'Porównaj postęp'**
  String get compareProgressTitle;

  /// No description provided for @maintenanceScheduleTitle.
  ///
  /// In pl, this message translates to:
  /// **'Harmonogram pielęgnacji'**
  String get maintenanceScheduleTitle;

  /// No description provided for @maintenanceLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać harmonogramu.'**
  String get maintenanceLoadError;

  /// No description provided for @maintenanceEmpty.
  ///
  /// In pl, this message translates to:
  /// **'Nie dodano jeszcze zadań pielęgnacyjnych.'**
  String get maintenanceEmpty;

  /// No description provided for @maintenanceTaskAddedError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się dodać zadania: {error}'**
  String maintenanceTaskAddedError(String error);

  /// No description provided for @maintenanceTaskUpdateError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zaktualizować zadania: {error}'**
  String maintenanceTaskUpdateError(String error);

  /// No description provided for @maintenanceTaskCompleted.
  ///
  /// In pl, this message translates to:
  /// **'Wykonano: {title}'**
  String maintenanceTaskCompleted(String title);

  /// No description provided for @editTaskTooltip.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj zadanie'**
  String get editTaskTooltip;

  /// No description provided for @performTask.
  ///
  /// In pl, this message translates to:
  /// **'Wykonaj'**
  String get performTask;

  /// No description provided for @taskOverdue.
  ///
  /// In pl, this message translates to:
  /// **'Po terminie!'**
  String get taskOverdue;

  /// No description provided for @taskDueInDays.
  ///
  /// In pl, this message translates to:
  /// **'Za {days} dni'**
  String taskDueInDays(int days);

  /// No description provided for @maintenanceTaskTypeLabel.
  ///
  /// In pl, this message translates to:
  /// **'Rodzaj zadania'**
  String get maintenanceTaskTypeLabel;

  /// No description provided for @maintenanceLastPerformed.
  ///
  /// In pl, this message translates to:
  /// **'Ostatnio wykonano'**
  String get maintenanceLastPerformed;

  /// No description provided for @maintenanceTaskFeeding.
  ///
  /// In pl, this message translates to:
  /// **'Karmienie'**
  String get maintenanceTaskFeeding;

  /// No description provided for @maintenanceTaskWaterChange.
  ///
  /// In pl, this message translates to:
  /// **'Podmiana wody'**
  String get maintenanceTaskWaterChange;

  /// No description provided for @maintenanceTaskFilterCleaning.
  ///
  /// In pl, this message translates to:
  /// **'Czyszczenie filtra'**
  String get maintenanceTaskFilterCleaning;

  /// No description provided for @maintenanceTaskPlantTrimming.
  ///
  /// In pl, this message translates to:
  /// **'Przycinanie roślin'**
  String get maintenanceTaskPlantTrimming;

  /// No description provided for @maintenanceTaskFertilizing.
  ///
  /// In pl, this message translates to:
  /// **'Nawożenie'**
  String get maintenanceTaskFertilizing;

  /// No description provided for @maintenanceTaskQuickCheck.
  ///
  /// In pl, this message translates to:
  /// **'Szybka kontrola'**
  String get maintenanceTaskQuickCheck;

  /// No description provided for @maintenanceTaskCustom.
  ///
  /// In pl, this message translates to:
  /// **'Inne zadanie'**
  String get maintenanceTaskCustom;

  /// No description provided for @editMaintenanceTask.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj zadanie'**
  String get editMaintenanceTask;

  /// No description provided for @addMaintenanceTask.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj zadanie pielęgnacyjne'**
  String get addMaintenanceTask;

  /// No description provided for @fertilizerDoseInstructions.
  ///
  /// In pl, this message translates to:
  /// **'Podaj pojemność akwarium i wybierz rodzaj nawozu.'**
  String get fertilizerDoseInstructions;

  /// No description provided for @fertilizerVolumeExample.
  ///
  /// In pl, this message translates to:
  /// **'np. 100'**
  String get fertilizerVolumeExample;

  /// No description provided for @litersUnit.
  ///
  /// In pl, this message translates to:
  /// **'litrów'**
  String get litersUnit;

  /// No description provided for @fertilizerTypeLabel.
  ///
  /// In pl, this message translates to:
  /// **'Rodzaj nawozu'**
  String get fertilizerTypeLabel;

  /// No description provided for @fertilizerMicro.
  ///
  /// In pl, this message translates to:
  /// **'Nawóz Mikro'**
  String get fertilizerMicro;

  /// No description provided for @fertilizerMacroNpk.
  ///
  /// In pl, this message translates to:
  /// **'Nawóz Makro (NPK)'**
  String get fertilizerMacroNpk;

  /// No description provided for @fertilizerPotassium.
  ///
  /// In pl, this message translates to:
  /// **'Potas (K)'**
  String get fertilizerPotassium;

  /// No description provided for @calculateDoseAction.
  ///
  /// In pl, this message translates to:
  /// **'Oblicz dawkę'**
  String get calculateDoseAction;

  /// No description provided for @enterAquariumVolume.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz pojemność akwarium.'**
  String get enterAquariumVolume;

  /// No description provided for @enterPositiveNumber.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz liczbę większą od zera.'**
  String get enterPositiveNumber;

  /// No description provided for @calculatorInvalidValues.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdź wpisane wartości. Wymiary i objętość akwarium muszą być prawidłowe.'**
  String get calculatorInvalidValues;

  /// No description provided for @netCapacitySaved.
  ///
  /// In pl, this message translates to:
  /// **'Zapisano pojemność netto: {liters} l'**
  String netCapacitySaved(String liters);

  /// No description provided for @ammoniaNonDetectableTarget.
  ///
  /// In pl, this message translates to:
  /// **'Cel: poziom niewykrywalny (0 mg/L)'**
  String get ammoniaNonDetectableTarget;

  /// No description provided for @nitriteNonDetectableTarget.
  ///
  /// In pl, this message translates to:
  /// **'Cel: poziom niewykrywalny (0 mg/L)'**
  String get nitriteNonDetectableTarget;

  /// No description provided for @waterAssessmentNitriteDetected.
  ///
  /// In pl, this message translates to:
  /// **'Wykryto NO2. Azotyny są szkodliwe dla ryb; sprawdź pomiar i zareaguj szybko.'**
  String get waterAssessmentNitriteDetected;

  /// No description provided for @waterAssessmentAmmoniaDetected.
  ///
  /// In pl, this message translates to:
  /// **'Wykryto NH3/NH4. Nawet niskie stężenie może szkodzić; ryzyko zależy od pH i temperatury.'**
  String get waterAssessmentAmmoniaDetected;

  /// No description provided for @waterAssessmentReferenceOnly.
  ///
  /// In pl, this message translates to:
  /// **'Informacja orientacyjna'**
  String get waterAssessmentReferenceOnly;

  /// No description provided for @tdsNoUniversalTarget.
  ///
  /// In pl, this message translates to:
  /// **'TDS nie ma uniwersalnego zakresu — porównuj z potrzebami obsady i wodą źródłową.'**
  String get tdsNoUniversalTarget;

  /// No description provided for @knowledgeBaseAddAquariumPrompt.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj akwarium, aby sprawdzić zgodność gatunków.'**
  String get knowledgeBaseAddAquariumPrompt;

  /// No description provided for @diagnoseWithProTooltip.
  ///
  /// In pl, this message translates to:
  /// **'Diagnostyka PRO'**
  String get diagnoseWithProTooltip;

  /// No description provided for @knowledgeCategoryAlgae.
  ///
  /// In pl, this message translates to:
  /// **'Glony'**
  String get knowledgeCategoryAlgae;

  /// No description provided for @temperamentLabel.
  ///
  /// In pl, this message translates to:
  /// **'Usposobienie: {value}'**
  String temperamentLabel(String value);

  /// No description provided for @plantRequirementsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Wymagania rośliny'**
  String get plantRequirementsTitle;

  /// No description provided for @lightLabel.
  ///
  /// In pl, this message translates to:
  /// **'Światło'**
  String get lightLabel;

  /// No description provided for @co2Label.
  ///
  /// In pl, this message translates to:
  /// **'CO2'**
  String get co2Label;

  /// No description provided for @growthRateLabel.
  ///
  /// In pl, this message translates to:
  /// **'Tempo wzrostu'**
  String get growthRateLabel;

  /// No description provided for @positionLabel.
  ///
  /// In pl, this message translates to:
  /// **'Pozycja'**
  String get positionLabel;

  /// No description provided for @algaeSymptomsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Objawy i zwalczanie'**
  String get algaeSymptomsTitle;

  /// No description provided for @causesLabel.
  ///
  /// In pl, this message translates to:
  /// **'Przyczyny'**
  String get causesLabel;

  /// No description provided for @symptomsLabel.
  ///
  /// In pl, this message translates to:
  /// **'Objawy'**
  String get symptomsLabel;

  /// No description provided for @controlPlanLabel.
  ///
  /// In pl, this message translates to:
  /// **'Plan'**
  String get controlPlanLabel;

  /// No description provided for @difficultyAdvanced.
  ///
  /// In pl, this message translates to:
  /// **'zaawansowana'**
  String get difficultyAdvanced;

  /// No description provided for @temperamentShoalingPeaceful.
  ///
  /// In pl, this message translates to:
  /// **'łagodny, stadny'**
  String get temperamentShoalingPeaceful;

  /// No description provided for @temperamentShoalingPeacefulFeminine.
  ///
  /// In pl, this message translates to:
  /// **'łagodna, stadna'**
  String get temperamentShoalingPeacefulFeminine;

  /// No description provided for @daysUnitShort.
  ///
  /// In pl, this message translates to:
  /// **'dni'**
  String get daysUnitShort;

  /// No description provided for @weeksUnit.
  ///
  /// In pl, this message translates to:
  /// **'tygodnie'**
  String get weeksUnit;

  /// No description provided for @monthsUnit.
  ///
  /// In pl, this message translates to:
  /// **'miesiące'**
  String get monthsUnit;

  /// No description provided for @recurrenceDayUnit.
  ///
  /// In pl, this message translates to:
  /// **'{count, plural, =1{dzień} other{dni}}'**
  String recurrenceDayUnit(int count);

  /// No description provided for @recurrenceWeekUnit.
  ///
  /// In pl, this message translates to:
  /// **'{count, plural, =1{tydzień} few{tygodnie} many{tygodni} other{tygodni}}'**
  String recurrenceWeekUnit(int count);

  /// No description provided for @recurrenceMonthUnit.
  ///
  /// In pl, this message translates to:
  /// **'{count, plural, =1{miesiąc} few{miesiące} many{miesięcy} other{miesięcy}}'**
  String recurrenceMonthUnit(int count);

  /// No description provided for @intervalUnitLabel.
  ///
  /// In pl, this message translates to:
  /// **'Jednostka'**
  String get intervalUnitLabel;

  /// No description provided for @savedNetCapacityLabel.
  ///
  /// In pl, this message translates to:
  /// **'Zapisana pojemność netto'**
  String get savedNetCapacityLabel;

  /// No description provided for @useSavedNetCapacity.
  ///
  /// In pl, this message translates to:
  /// **'Użyj zapisanej pojemności'**
  String get useSavedNetCapacity;

  /// No description provided for @loadSavedNetCapacity.
  ///
  /// In pl, this message translates to:
  /// **'Wczytaj do kalkulatora'**
  String get loadSavedNetCapacity;

  /// No description provided for @applyCalculatorVolume.
  ///
  /// In pl, this message translates to:
  /// **'Zastosuj w akwarium'**
  String get applyCalculatorVolume;

  /// No description provided for @upcomingSummaryTitle.
  ///
  /// In pl, this message translates to:
  /// **'Plan na najbliższy okres'**
  String get upcomingSummaryTitle;

  /// No description provided for @oneMonthHorizon.
  ///
  /// In pl, this message translates to:
  /// **'1 miesiąc'**
  String get oneMonthHorizon;

  /// No description provided for @twoMonthsHorizon.
  ///
  /// In pl, this message translates to:
  /// **'2 miesiące'**
  String get twoMonthsHorizon;

  /// No description provided for @occurrencesCount.
  ///
  /// In pl, this message translates to:
  /// **'Terminów w okresie: {count}'**
  String occurrencesCount(int count);

  /// No description provided for @noUpcomingTasksInHorizon.
  ///
  /// In pl, this message translates to:
  /// **'Brak terminów w wybranym okresie.'**
  String get noUpcomingTasksInHorizon;

  /// No description provided for @editTankDetails.
  ///
  /// In pl, this message translates to:
  /// **'Uzupełnij dane akwarium'**
  String get editTankDetails;

  /// No description provided for @temperamentActivePeaceful.
  ///
  /// In pl, this message translates to:
  /// **'łagodny, aktywny'**
  String get temperamentActivePeaceful;

  /// No description provided for @temperamentTerritorialPeaceful.
  ///
  /// In pl, this message translates to:
  /// **'spokojna, terytorialna'**
  String get temperamentTerritorialPeaceful;

  /// No description provided for @temperamentTerritorialMale.
  ///
  /// In pl, this message translates to:
  /// **'samiec terytorialny'**
  String get temperamentTerritorialMale;

  /// No description provided for @lightLow.
  ///
  /// In pl, this message translates to:
  /// **'Niskie'**
  String get lightLow;

  /// No description provided for @lightLowMedium.
  ///
  /// In pl, this message translates to:
  /// **'Niskie do średniego'**
  String get lightLowMedium;

  /// No description provided for @lightMedium.
  ///
  /// In pl, this message translates to:
  /// **'Średnie'**
  String get lightMedium;

  /// No description provided for @lightMediumHigh.
  ///
  /// In pl, this message translates to:
  /// **'Średnie do wysokiego'**
  String get lightMediumHigh;

  /// No description provided for @co2NotRequired.
  ///
  /// In pl, this message translates to:
  /// **'Niewymagane'**
  String get co2NotRequired;

  /// No description provided for @co2Optional.
  ///
  /// In pl, this message translates to:
  /// **'Opcjonalne'**
  String get co2Optional;

  /// No description provided for @co2Recommended.
  ///
  /// In pl, this message translates to:
  /// **'Zalecane'**
  String get co2Recommended;

  /// No description provided for @growthSlow.
  ///
  /// In pl, this message translates to:
  /// **'Wolne'**
  String get growthSlow;

  /// No description provided for @growthMedium.
  ///
  /// In pl, this message translates to:
  /// **'Średnie'**
  String get growthMedium;

  /// No description provided for @growthFast.
  ///
  /// In pl, this message translates to:
  /// **'Szybkie'**
  String get growthFast;

  /// No description provided for @plantPositionMiddleRoot.
  ///
  /// In pl, this message translates to:
  /// **'Środek / korzeń'**
  String get plantPositionMiddleRoot;

  /// No description provided for @plantPositionMiddleBackground.
  ///
  /// In pl, this message translates to:
  /// **'Środek / tył'**
  String get plantPositionMiddleBackground;

  /// No description provided for @plantPositionMiddle.
  ///
  /// In pl, this message translates to:
  /// **'Środek'**
  String get plantPositionMiddle;

  /// No description provided for @plantPositionBack.
  ///
  /// In pl, this message translates to:
  /// **'Tył'**
  String get plantPositionBack;

  /// No description provided for @plantPositionFront.
  ///
  /// In pl, this message translates to:
  /// **'Przód'**
  String get plantPositionFront;

  /// No description provided for @plantPositionCarpet.
  ///
  /// In pl, this message translates to:
  /// **'Trawnik'**
  String get plantPositionCarpet;

  /// No description provided for @algaeNameBlackBeard.
  ///
  /// In pl, this message translates to:
  /// **'Krasnorosty'**
  String get algaeNameBlackBeard;

  /// No description provided for @algaeNameGreen.
  ///
  /// In pl, this message translates to:
  /// **'Zielenice'**
  String get algaeNameGreen;

  /// No description provided for @algaeNameCyanobacteria.
  ///
  /// In pl, this message translates to:
  /// **'Sinice'**
  String get algaeNameCyanobacteria;

  /// No description provided for @algaeNameDiatoms.
  ///
  /// In pl, this message translates to:
  /// **'Okrzemki'**
  String get algaeNameDiatoms;

  /// No description provided for @algaeCauseCo2Fluctuations.
  ///
  /// In pl, this message translates to:
  /// **'Wahania CO2'**
  String get algaeCauseCo2Fluctuations;

  /// No description provided for @algaeCausePoorCirculation.
  ///
  /// In pl, this message translates to:
  /// **'Słaba cyrkulacja'**
  String get algaeCausePoorCirculation;

  /// No description provided for @algaeCauseUnstableFertilization.
  ///
  /// In pl, this message translates to:
  /// **'Niestabilne nawożenie'**
  String get algaeCauseUnstableFertilization;

  /// No description provided for @algaeCauseExcessLight.
  ///
  /// In pl, this message translates to:
  /// **'Nadmiar światła'**
  String get algaeCauseExcessLight;

  /// No description provided for @algaeCausePo4Deficiency.
  ///
  /// In pl, this message translates to:
  /// **'Niedobór PO4'**
  String get algaeCausePo4Deficiency;

  /// No description provided for @algaeCauseUnstableCo2.
  ///
  /// In pl, this message translates to:
  /// **'Niestabilne CO2'**
  String get algaeCauseUnstableCo2;

  /// No description provided for @algaeCauseNo3Deficiency.
  ///
  /// In pl, this message translates to:
  /// **'Brak NO3'**
  String get algaeCauseNo3Deficiency;

  /// No description provided for @algaeCauseStagnantWater.
  ///
  /// In pl, this message translates to:
  /// **'Zastoiny wody'**
  String get algaeCauseStagnantWater;

  /// No description provided for @algaeCauseOrganicMatter.
  ///
  /// In pl, this message translates to:
  /// **'Nadmiar materii organicznej'**
  String get algaeCauseOrganicMatter;

  /// No description provided for @algaeCauseNewTank.
  ///
  /// In pl, this message translates to:
  /// **'Nowy zbiornik'**
  String get algaeCauseNewTank;

  /// No description provided for @algaeCauseSilicates.
  ///
  /// In pl, this message translates to:
  /// **'Krzemiany w wodzie'**
  String get algaeCauseSilicates;

  /// No description provided for @algaeCauseImmatureFilter.
  ///
  /// In pl, this message translates to:
  /// **'Niedojrzały filtr'**
  String get algaeCauseImmatureFilter;

  /// No description provided for @algaeSymptomBlackTufts.
  ///
  /// In pl, this message translates to:
  /// **'Czarne lub czerwone kępki na liściach i dekoracjach'**
  String get algaeSymptomBlackTufts;

  /// No description provided for @algaeSymptomGreenFilm.
  ///
  /// In pl, this message translates to:
  /// **'Zielony nalot na szybach lub punktowe plamy na liściach'**
  String get algaeSymptomGreenFilm;

  /// No description provided for @algaeSymptomCyanobacteriaMat.
  ///
  /// In pl, this message translates to:
  /// **'Śluzowata niebieskozielona warstwa o charakterystycznym zapachu'**
  String get algaeSymptomCyanobacteriaMat;

  /// No description provided for @algaeSymptomBrownDust.
  ///
  /// In pl, this message translates to:
  /// **'Brązowy pył na szybach, podłożu i dekoracjach'**
  String get algaeSymptomBrownDust;

  /// No description provided for @algaeActionStabilizeCo2.
  ///
  /// In pl, this message translates to:
  /// **'Ustabilizuj podawanie CO2 i popraw cyrkulację.'**
  String get algaeActionStabilizeCo2;

  /// No description provided for @algaeActionRemoveAffected.
  ///
  /// In pl, this message translates to:
  /// **'Usuń mechanicznie porażone liście i dekoracje.'**
  String get algaeActionRemoveAffected;

  /// No description provided for @algaeActionReduceLight.
  ///
  /// In pl, this message translates to:
  /// **'Ogranicz światło do 6–8 godzin i obserwuj zbiornik przez tydzień.'**
  String get algaeActionReduceLight;

  /// No description provided for @algaeActionCleanGlass.
  ///
  /// In pl, this message translates to:
  /// **'Skróć świecenie i regularnie czyść szyby.'**
  String get algaeActionCleanGlass;

  /// No description provided for @algaeActionSupplementPo4.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdź PO4 i uzupełniaj je stopniowo.'**
  String get algaeActionSupplementPo4;

  /// No description provided for @algaeActionAddFastPlants.
  ///
  /// In pl, this message translates to:
  /// **'Zwiększ masę szybko rosnących roślin.'**
  String get algaeActionAddFastPlants;

  /// No description provided for @algaeActionRemoveMat.
  ///
  /// In pl, this message translates to:
  /// **'Usuń matę mechanicznie i wykonaj większą podmianę wody.'**
  String get algaeActionRemoveMat;

  /// No description provided for @algaeActionRestoreNo3.
  ///
  /// In pl, this message translates to:
  /// **'Przywróć mierzalny poziom NO3 i popraw przepływ.'**
  String get algaeActionRestoreNo3;

  /// No description provided for @algaeActionReduceFeeding.
  ///
  /// In pl, this message translates to:
  /// **'Ogranicz światło oraz karmienie do czasu ustabilizowania zbiornika.'**
  String get algaeActionReduceFeeding;

  /// No description provided for @algaeActionCleanDiatoms.
  ///
  /// In pl, this message translates to:
  /// **'Usuwaj nalot przy podmianach i utrzymuj regularność prac.'**
  String get algaeActionCleanDiatoms;

  /// No description provided for @algaeActionMatureFilter.
  ///
  /// In pl, this message translates to:
  /// **'Daj biologii czas na dojrzewanie i nie myj całego wkładu naraz.'**
  String get algaeActionMatureFilter;

  /// No description provided for @algaeActionCheckSilicates.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdź krzemiany w wodzie kranowej, jeśli problem trwa długo.'**
  String get algaeActionCheckSilicates;

  /// No description provided for @substrateActiveSoil.
  ///
  /// In pl, this message translates to:
  /// **'Soil aktywny'**
  String get substrateActiveSoil;

  /// No description provided for @substrateMineral.
  ///
  /// In pl, this message translates to:
  /// **'Podłoże mineralne'**
  String get substrateMineral;

  /// No description provided for @substrateOther.
  ///
  /// In pl, this message translates to:
  /// **'Inne'**
  String get substrateOther;

  /// No description provided for @changeAlgaePhoto.
  ///
  /// In pl, this message translates to:
  /// **'Zmień zdjęcie glonu'**
  String get changeAlgaePhoto;

  /// No description provided for @analyzingConditions.
  ///
  /// In pl, this message translates to:
  /// **'Analizuję warunki...'**
  String get analyzingConditions;

  /// No description provided for @analyzingAlgaeAndParameters.
  ///
  /// In pl, this message translates to:
  /// **'Analizuję glony i parametry akwarium...'**
  String get analyzingAlgaeAndParameters;

  /// No description provided for @algaeDiagnosisTitle.
  ///
  /// In pl, this message translates to:
  /// **'Diagnoza glonów: {name}'**
  String algaeDiagnosisTitle(String name);

  /// No description provided for @actionPlanTitle.
  ///
  /// In pl, this message translates to:
  /// **'Plan działania'**
  String get actionPlanTitle;

  /// No description provided for @scannerAnalyzingPhoto.
  ///
  /// In pl, this message translates to:
  /// **'Analizuję zdjęcie...'**
  String get scannerAnalyzingPhoto;

  /// No description provided for @scannerAnalyzingSpecies.
  ///
  /// In pl, this message translates to:
  /// **'Analizuję zdjęcie ryby/rośliny...'**
  String get scannerAnalyzingSpecies;

  /// No description provided for @scannerPhotoOpenError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się otworzyć zdjęcia: {error}'**
  String scannerPhotoOpenError(String error);

  /// No description provided for @scannerAnalysisTimeout.
  ///
  /// In pl, this message translates to:
  /// **'Analiza trwała zbyt długo. Sprawdź połączenie i spróbuj ponownie.'**
  String get scannerAnalysisTimeout;

  /// No description provided for @scannerLockedTitle.
  ///
  /// In pl, this message translates to:
  /// **'Odblokuj inteligentny skaner AI'**
  String get scannerLockedTitle;

  /// No description provided for @scannerLockedDescription.
  ///
  /// In pl, this message translates to:
  /// **'PRO analizuje zdrowie ryb, problemy roślin i glony na zdjęciach akwarium oraz proponuje konkretne dalsze kroki.'**
  String get scannerLockedDescription;

  /// No description provided for @scannerUnlockPro.
  ///
  /// In pl, this message translates to:
  /// **'Odblokuj skaner PRO'**
  String get scannerUnlockPro;

  /// No description provided for @scannerIntro.
  ///
  /// In pl, this message translates to:
  /// **'Zrób zdjęcie ryby, rośliny lub glonów, aby uzyskać ostrożną ocenę AI i zalecane działania.'**
  String get scannerIntro;

  /// No description provided for @scannerTakePhoto.
  ///
  /// In pl, this message translates to:
  /// **'Zrób zdjęcie'**
  String get scannerTakePhoto;

  /// No description provided for @scannerChoosePhoto.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz z galerii'**
  String get scannerChoosePhoto;

  /// No description provided for @scannerNoPhotoSelected.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz lub zrób zdjęcie akwarium, aby rozpocząć.'**
  String get scannerNoPhotoSelected;

  /// No description provided for @scannerSelectingPhoto.
  ///
  /// In pl, this message translates to:
  /// **'Wczytuję wybrane zdjęcie...'**
  String get scannerSelectingPhoto;

  /// No description provided for @scannerAnalyzeAction.
  ///
  /// In pl, this message translates to:
  /// **'Analizuj zdjęcie'**
  String get scannerAnalyzeAction;

  /// No description provided for @scannerNewAnalysis.
  ///
  /// In pl, this message translates to:
  /// **'Rozpocznij nową analizę'**
  String get scannerNewAnalysis;

  /// No description provided for @scannerLoadingTitle.
  ///
  /// In pl, this message translates to:
  /// **'Analizuję obraz i objawy w akwarium...'**
  String get scannerLoadingTitle;

  /// No description provided for @scannerLoadingDescription.
  ///
  /// In pl, this message translates to:
  /// **'AI sprawdza widoczne oznaki. To może chwilę potrwać.'**
  String get scannerLoadingDescription;

  /// No description provided for @scannerErrorTitle.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zakończyć analizy'**
  String get scannerErrorTitle;

  /// No description provided for @scannerTryAgain.
  ///
  /// In pl, this message translates to:
  /// **'Spróbuj ponownie'**
  String get scannerTryAgain;

  /// No description provided for @scannerCameraPermissionDenied.
  ///
  /// In pl, this message translates to:
  /// **'Brak dostępu do aparatu. Zezwól na dostęp w ustawieniach urządzenia lub wybierz zdjęcie z galerii.'**
  String get scannerCameraPermissionDenied;

  /// No description provided for @scannerCameraUnavailable.
  ///
  /// In pl, this message translates to:
  /// **'Aparat jest niedostępny na tym urządzeniu. Wybierz zdjęcie z galerii.'**
  String get scannerCameraUnavailable;

  /// No description provided for @scannerPhotoPickerFailure.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wybrać zdjęcia. Sprawdź uprawnienia i spróbuj ponownie.'**
  String get scannerPhotoPickerFailure;

  /// No description provided for @scannerInvalidImage.
  ///
  /// In pl, this message translates to:
  /// **'Wybrane zdjęcie jest puste lub nie można go odczytać.'**
  String get scannerInvalidImage;

  /// No description provided for @scannerUnsupportedImage.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz zdjęcie w formacie JPEG, PNG, WebP lub GIF.'**
  String get scannerUnsupportedImage;

  /// No description provided for @scannerAuthenticationRequired.
  ///
  /// In pl, this message translates to:
  /// **'Twoja sesja wygasła. Zaloguj się ponownie i spróbuj jeszcze raz.'**
  String get scannerAuthenticationRequired;

  /// No description provided for @scannerProRequired.
  ///
  /// In pl, this message translates to:
  /// **'Skaner AI wymaga aktywnego planu PRO.'**
  String get scannerProRequired;

  /// No description provided for @scannerBackendConfiguration.
  ///
  /// In pl, this message translates to:
  /// **'Usługa AI nie jest obecnie prawidłowo skonfigurowana. Spróbuj ponownie później.'**
  String get scannerBackendConfiguration;

  /// No description provided for @scannerDebugDetails.
  ///
  /// In pl, this message translates to:
  /// **'Szczegóły diagnostyczne'**
  String get scannerDebugDetails;

  /// No description provided for @scannerApiKeyMissing.
  ///
  /// In pl, this message translates to:
  /// **'Skaner AI jest chwilowo niedostępny. Spróbuj ponownie później.'**
  String get scannerApiKeyMissing;

  /// No description provided for @scannerApiKeyInvalid.
  ///
  /// In pl, this message translates to:
  /// **'Usługa AI jest chwilowo niedostępna. Spróbuj ponownie później.'**
  String get scannerApiKeyInvalid;

  /// No description provided for @scannerNetworkFailure.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się połączyć z usługą AI. Sprawdź internet i spróbuj ponownie.'**
  String get scannerNetworkFailure;

  /// No description provided for @scannerServiceBusy.
  ///
  /// In pl, this message translates to:
  /// **'Usługa AI jest chwilowo zajęta. Spróbuj ponownie za chwilę.'**
  String get scannerServiceBusy;

  /// No description provided for @scannerServiceUnavailable.
  ///
  /// In pl, this message translates to:
  /// **'Usługa AI odpowiadała, ale jest chwilowo niedostępna. Spróbuj ponownie za chwilę.'**
  String get scannerServiceUnavailable;

  /// No description provided for @scannerInvalidResponse.
  ///
  /// In pl, this message translates to:
  /// **'Usługa AI zwróciła nieczytelny wynik. Spróbuj zrobić wyraźniejsze zdjęcie.'**
  String get scannerInvalidResponse;

  /// No description provided for @scannerRequestFailure.
  ///
  /// In pl, this message translates to:
  /// **'Żądanie do AI nie powiodło się. Spróbuj ponownie.'**
  String get scannerRequestFailure;

  /// No description provided for @scannerUnexpectedFailure.
  ///
  /// In pl, this message translates to:
  /// **'Wystąpił nieoczekiwany błąd podczas analizy zdjęcia.'**
  String get scannerUnexpectedFailure;

  /// No description provided for @scannerImageTooLarge.
  ///
  /// In pl, this message translates to:
  /// **'Zdjęcie jest zbyt duże, aby je wysłać. Zrób je ponownie lub wybierz mniejsze.'**
  String get scannerImageTooLarge;

  /// No description provided for @scannerGalleryPermissionDenied.
  ///
  /// In pl, this message translates to:
  /// **'Brak dostępu do zdjęć. Zezwól na dostęp w ustawieniach urządzenia lub zrób zdjęcie aparatem.'**
  String get scannerGalleryPermissionDenied;

  /// No description provided for @scannerServerError.
  ///
  /// In pl, this message translates to:
  /// **'Serwer skanera AI zgłosił błąd wewnętrzny podczas przetwarzania zdjęcia. Spróbuj ponownie za chwilę. Jeśli problem się powtarza, przekaż kod błędu pomocy technicznej.'**
  String get scannerServerError;

  /// No description provided for @scannerOpenSettings.
  ///
  /// In pl, this message translates to:
  /// **'Otwórz ustawienia'**
  String get scannerOpenSettings;

  /// No description provided for @scannerErrorCode.
  ///
  /// In pl, this message translates to:
  /// **'Kod błędu: {code}'**
  String scannerErrorCode(String code);

  /// No description provided for @scannerConfidence.
  ///
  /// In pl, this message translates to:
  /// **'Pewność: {percent}%'**
  String scannerConfidence(int percent);

  /// No description provided for @scannerCategoryFishDisease.
  ///
  /// In pl, this message translates to:
  /// **'Możliwy problem zdrowotny ryby'**
  String get scannerCategoryFishDisease;

  /// No description provided for @scannerCategoryPlantIssue.
  ///
  /// In pl, this message translates to:
  /// **'Problem rośliny'**
  String get scannerCategoryPlantIssue;

  /// No description provided for @scannerCategoryAlgae.
  ///
  /// In pl, this message translates to:
  /// **'Glony'**
  String get scannerCategoryAlgae;

  /// No description provided for @scannerCategoryOther.
  ///
  /// In pl, this message translates to:
  /// **'Ogólna obserwacja'**
  String get scannerCategoryOther;

  /// No description provided for @scannerCareNotice.
  ///
  /// In pl, this message translates to:
  /// **'Wskazówki AI to wstępna ocena, nie diagnoza weterynaryjna. Przed leczeniem potwierdź objawy i parametry wody.'**
  String get scannerCareNotice;

  /// No description provided for @aiCaseSaveToAquarium.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz przypadek AI do akwarium'**
  String get aiCaseSaveToAquarium;

  /// No description provided for @aiCaseLoginRequired.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj się, aby zapisać przypadek diagnostyczny.'**
  String get aiCaseLoginRequired;

  /// No description provided for @aiCaseNoAquarium.
  ///
  /// In pl, this message translates to:
  /// **'Najpierw dodaj akwarium. Przypadek AI musi być przypisany do konkretnego zbiornika.'**
  String get aiCaseNoAquarium;

  /// No description provided for @aiCaseScheduleControl.
  ///
  /// In pl, this message translates to:
  /// **'Zaplanuj kontrolę'**
  String get aiCaseScheduleControl;

  /// No description provided for @aiCaseScheduleControlHint.
  ///
  /// In pl, this message translates to:
  /// **'Przypomnienie pojawi się także w harmonogramie akwarium.'**
  String get aiCaseScheduleControlHint;

  /// No description provided for @aiCaseReminderAfter.
  ///
  /// In pl, this message translates to:
  /// **'Termin kontroli'**
  String get aiCaseReminderAfter;

  /// No description provided for @aiCaseReminderDays.
  ///
  /// In pl, this message translates to:
  /// **'za {days} dni'**
  String aiCaseReminderDays(int days);

  /// No description provided for @aiCaseReminderTitle.
  ///
  /// In pl, this message translates to:
  /// **'Kontrola po analizie AI: {problem}'**
  String aiCaseReminderTitle(String problem);

  /// No description provided for @aiCaseReminderBody.
  ///
  /// In pl, this message translates to:
  /// **'Porównaj obecny stan z wcześniejszym skanem akwarium „{name}”.'**
  String aiCaseReminderBody(String name);

  /// No description provided for @aiCaseSaved.
  ///
  /// In pl, this message translates to:
  /// **'Przypadek AI i zdjęcie zostały zapisane w akwarium.'**
  String get aiCaseSaved;

  /// No description provided for @aiCaseSavedPhotoPending.
  ///
  /// In pl, this message translates to:
  /// **'Przypadek AI został zapisany. Zdjęcie nie wysłało się jeszcze — sprawdź połączenie.'**
  String get aiCaseSavedPhotoPending;

  /// No description provided for @aiCaseSavedReminderPending.
  ///
  /// In pl, this message translates to:
  /// **'Przypadek zapisano, ale nie udało się dodać przypomnienia. Możesz utworzyć je później w harmonogramie.'**
  String get aiCaseSavedReminderPending;

  /// No description provided for @aiCaseSaveFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zapisać przypadku AI: {error}'**
  String aiCaseSaveFailed(String error);

  /// No description provided for @aiCaseHistoryTitle.
  ///
  /// In pl, this message translates to:
  /// **'Historia kontroli AI'**
  String get aiCaseHistoryTitle;

  /// No description provided for @aiCaseHistoryEmpty.
  ///
  /// In pl, this message translates to:
  /// **'Brak zapisanych przypadków AI dla tego akwarium.'**
  String get aiCaseHistoryEmpty;

  /// No description provided for @aiCaseHistoryLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać historii AI. Sprawdź połączenie i spróbuj ponownie.'**
  String get aiCaseHistoryLoadError;

  /// No description provided for @aiCaseStatusLabel.
  ///
  /// In pl, this message translates to:
  /// **'Status przypadku'**
  String get aiCaseStatusLabel;

  /// No description provided for @aiCaseStatusObserving.
  ///
  /// In pl, this message translates to:
  /// **'W trakcie obserwacji'**
  String get aiCaseStatusObserving;

  /// No description provided for @aiCaseStatusImproving.
  ///
  /// In pl, this message translates to:
  /// **'Poprawa'**
  String get aiCaseStatusImproving;

  /// No description provided for @aiCaseStatusResolved.
  ///
  /// In pl, this message translates to:
  /// **'Rozwiązane'**
  String get aiCaseStatusResolved;

  /// No description provided for @aiCaseNextCheck.
  ///
  /// In pl, this message translates to:
  /// **'Planowana kontrola: {date}'**
  String aiCaseNextCheck(String date);

  /// No description provided for @aiCaseAddFollowUp.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj kontrolę'**
  String get aiCaseAddFollowUp;

  /// No description provided for @aiCaseFollowUpNote.
  ///
  /// In pl, this message translates to:
  /// **'Notatka kontrolna'**
  String get aiCaseFollowUpNote;

  /// No description provided for @aiCaseFollowUps.
  ///
  /// In pl, this message translates to:
  /// **'Kolejne kontrole'**
  String get aiCaseFollowUps;

  /// No description provided for @aiCaseFollowUpSaved.
  ///
  /// In pl, this message translates to:
  /// **'Kontrola została zapisana.'**
  String get aiCaseFollowUpSaved;

  /// No description provided for @aiCaseFollowUpPhotoPending.
  ///
  /// In pl, this message translates to:
  /// **'Notatkę zapisano, ale zdjęcia nie udało się wysłać. Sprawdź połączenie.'**
  String get aiCaseFollowUpPhotoPending;

  /// No description provided for @aiCaseBefore.
  ///
  /// In pl, this message translates to:
  /// **'Pierwszy skan'**
  String get aiCaseBefore;

  /// No description provided for @aiCaseAfter.
  ///
  /// In pl, this message translates to:
  /// **'Ostatnia kontrola'**
  String get aiCaseAfter;

  /// No description provided for @aiCaseSavedPhoto.
  ///
  /// In pl, this message translates to:
  /// **'Zapisane zdjęcie'**
  String get aiCaseSavedPhoto;

  /// No description provided for @purchaseNotConfigured.
  ///
  /// In pl, this message translates to:
  /// **'Plan niedostępny'**
  String get purchaseNotConfigured;

  /// No description provided for @loadingSubscriptionPrices.
  ///
  /// In pl, this message translates to:
  /// **'Pobieranie cen…'**
  String get loadingSubscriptionPrices;

  /// No description provided for @subscriptionStoreUnavailable.
  ///
  /// In pl, this message translates to:
  /// **'Sklep jest niedostępny. Spróbuj ponownie później.'**
  String get subscriptionStoreUnavailable;

  /// No description provided for @subscriptionPurchasePending.
  ///
  /// In pl, this message translates to:
  /// **'Oczekiwanie na potwierdzenie zakupu…'**
  String get subscriptionPurchasePending;

  /// No description provided for @subscriptionPurchaseCancelled.
  ///
  /// In pl, this message translates to:
  /// **'Zakup został anulowany.'**
  String get subscriptionPurchaseCancelled;

  /// No description provided for @subscriptionPurchaseFailed.
  ///
  /// In pl, this message translates to:
  /// **'Zakup nie powiódł się. Spróbuj ponownie.'**
  String get subscriptionPurchaseFailed;

  /// No description provided for @mockAiUnavailable.
  ///
  /// In pl, this message translates to:
  /// **'Wynik demonstracyjny. Endpoint AI nie jest dostępny.'**
  String get mockAiUnavailable;

  /// No description provided for @recognizedSpecies.
  ///
  /// In pl, this message translates to:
  /// **'Rozpoznano: {name}'**
  String recognizedSpecies(String name);

  /// No description provided for @livestockCompatibilityTitle.
  ///
  /// In pl, this message translates to:
  /// **'Zgodność z obsadą'**
  String get livestockCompatibilityTitle;

  /// No description provided for @closeAction.
  ///
  /// In pl, this message translates to:
  /// **'Zamknij'**
  String get closeAction;

  /// No description provided for @compatibilityIncompatibleTemperatureRanges.
  ///
  /// In pl, this message translates to:
  /// **'{first} i {second} nie mają wspólnego zakresu temperatur.'**
  String compatibilityIncompatibleTemperatureRanges(
    String first,
    String second,
  );

  /// No description provided for @journalSearchHint.
  ///
  /// In pl, this message translates to:
  /// **'Szukaj wpisów, tagów i obserwacji'**
  String get journalSearchHint;

  /// No description provided for @newJournalEntry.
  ///
  /// In pl, this message translates to:
  /// **'Nowy wpis dziennika'**
  String get newJournalEntry;

  /// No description provided for @galleryAction.
  ///
  /// In pl, this message translates to:
  /// **'Galeria'**
  String get galleryAction;

  /// No description provided for @cameraAction.
  ///
  /// In pl, this message translates to:
  /// **'Aparat'**
  String get cameraAction;

  /// No description provided for @photoAdded.
  ///
  /// In pl, this message translates to:
  /// **'Zdjęcie dodane'**
  String get photoAdded;

  /// No description provided for @selectAquariumFirst.
  ///
  /// In pl, this message translates to:
  /// **'Najpierw wybierz akwarium.'**
  String get selectAquariumFirst;

  /// No description provided for @healthy.
  ///
  /// In pl, this message translates to:
  /// **'Zdrowe'**
  String get healthy;

  /// No description provided for @reminderOptionsTooltip.
  ///
  /// In pl, this message translates to:
  /// **'Opcje przypomnienia'**
  String get reminderOptionsTooltip;

  /// No description provided for @reminderTaskFilter.
  ///
  /// In pl, this message translates to:
  /// **'Czyszczenie filtra'**
  String get reminderTaskFilter;

  /// No description provided for @partnersTitle.
  ///
  /// In pl, this message translates to:
  /// **'Partnerzy i Twórcy'**
  String get partnersTitle;

  /// No description provided for @partnersDescription.
  ///
  /// In pl, this message translates to:
  /// **'Polecani twórcy akwarystyczni, sklepy i praktyczne porady.'**
  String get partnersDescription;

  /// No description provided for @partnersOpen.
  ///
  /// In pl, this message translates to:
  /// **'Zobacz partnerów'**
  String get partnersOpen;

  /// No description provided for @partnersAll.
  ///
  /// In pl, this message translates to:
  /// **'Wszystkie'**
  String get partnersAll;

  /// No description provided for @partnersCreators.
  ///
  /// In pl, this message translates to:
  /// **'Twórcy'**
  String get partnersCreators;

  /// No description provided for @partnersShops.
  ///
  /// In pl, this message translates to:
  /// **'Sklepy'**
  String get partnersShops;

  /// No description provided for @partnersEmpty.
  ///
  /// In pl, this message translates to:
  /// **'Wkrótce pojawią się pierwsi twórcy i sklepy partnerskie.'**
  String get partnersEmpty;

  /// No description provided for @partnersLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać partnerów. Sprawdź połączenie i spróbuj ponownie.'**
  String get partnersLoadError;

  /// No description provided for @partnerCreator.
  ///
  /// In pl, this message translates to:
  /// **'Twórca'**
  String get partnerCreator;

  /// No description provided for @partnerShop.
  ///
  /// In pl, this message translates to:
  /// **'Sklep'**
  String get partnerShop;

  /// No description provided for @partnerBreeder.
  ///
  /// In pl, this message translates to:
  /// **'Hodowca'**
  String get partnerBreeder;

  /// No description provided for @partnersPromo.
  ///
  /// In pl, this message translates to:
  /// **'Oferta partnera'**
  String get partnersPromo;

  /// No description provided for @copyPromoCode.
  ///
  /// In pl, this message translates to:
  /// **'Kopiuj kod'**
  String get copyPromoCode;

  /// No description provided for @promoCodeCopied.
  ///
  /// In pl, this message translates to:
  /// **'Kod rabatowy został skopiowany.'**
  String get promoCodeCopied;

  /// No description provided for @partnersTip.
  ///
  /// In pl, this message translates to:
  /// **'Porada partnera'**
  String get partnersTip;

  /// No description provided for @partnersOpenWebsite.
  ///
  /// In pl, this message translates to:
  /// **'Odwiedź stronę'**
  String get partnersOpenWebsite;

  /// No description provided for @partnersInvalidLink.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się otworzyć linku partnera.'**
  String get partnersInvalidLink;

  /// No description provided for @moduleVisibilityTitle.
  ///
  /// In pl, this message translates to:
  /// **'Dostosuj widok'**
  String get moduleVisibilityTitle;

  /// No description provided for @moduleVisibilitySubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz moduły widoczne na Pulpicie, w Dzienniku i Narzędziach.'**
  String get moduleVisibilitySubtitle;

  /// No description provided for @moduleVisibilityDescription.
  ///
  /// In pl, this message translates to:
  /// **'Wyłącz moduły, których nie używasz. Ich dane pozostaną zapisane i możesz przywrócić widok w dowolnym momencie.'**
  String get moduleVisibilityDescription;

  /// No description provided for @moduleVisibilityShowAll.
  ///
  /// In pl, this message translates to:
  /// **'Przywróć wszystkie'**
  String get moduleVisibilityShowAll;

  /// No description provided for @fertilizerCatalogTitle.
  ///
  /// In pl, this message translates to:
  /// **'Moje nawozy'**
  String get fertilizerCatalogTitle;

  /// No description provided for @fertilizerCatalogOpen.
  ///
  /// In pl, this message translates to:
  /// **'Otwórz katalog nawozów'**
  String get fertilizerCatalogOpen;

  /// No description provided for @fertilizerCatalogSearch.
  ///
  /// In pl, this message translates to:
  /// **'Szukaj nawozu'**
  String get fertilizerCatalogSearch;

  /// No description provided for @fertilizerCatalogAll.
  ///
  /// In pl, this message translates to:
  /// **'Wszystkie kategorie'**
  String get fertilizerCatalogAll;

  /// No description provided for @fertilizerCatalogEmpty.
  ///
  /// In pl, this message translates to:
  /// **'Brak pasujących nawozów. Dodaj własny preparat lub utwórz go z kalkulatora.'**
  String get fertilizerCatalogEmpty;

  /// No description provided for @fertilizerCatalogNew.
  ///
  /// In pl, this message translates to:
  /// **'Nowy nawóz'**
  String get fertilizerCatalogNew;

  /// No description provided for @fertilizerCatalogName.
  ///
  /// In pl, this message translates to:
  /// **'Nazwa preparatu'**
  String get fertilizerCatalogName;

  /// No description provided for @fertilizerCatalogUnit.
  ///
  /// In pl, this message translates to:
  /// **'Jednostka'**
  String get fertilizerCatalogUnit;

  /// No description provided for @fertilizerCatalogMode.
  ///
  /// In pl, this message translates to:
  /// **'Tryb'**
  String get fertilizerCatalogMode;

  /// No description provided for @fertilizerCatalogBottle.
  ///
  /// In pl, this message translates to:
  /// **'Gotowa butelka'**
  String get fertilizerCatalogBottle;

  /// No description provided for @fertilizerCatalogSolution.
  ///
  /// In pl, this message translates to:
  /// **'Roztwór z kalkulatora'**
  String get fertilizerCatalogSolution;

  /// No description provided for @fertilizerCatalogFromCalculator.
  ///
  /// In pl, this message translates to:
  /// **'Utwórz z kalkulatora roztworów'**
  String get fertilizerCatalogFromCalculator;

  /// No description provided for @fertilizerCatalogSaveCalculation.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz roztwór w Moich nawozach'**
  String get fertilizerCatalogSaveCalculation;

  /// No description provided for @fertilizerCatalogUseCalculation.
  ///
  /// In pl, this message translates to:
  /// **'Użyj tego roztworu'**
  String get fertilizerCatalogUseCalculation;

  /// No description provided for @fertilizerCatalogMacro.
  ///
  /// In pl, this message translates to:
  /// **'Makro'**
  String get fertilizerCatalogMacro;

  /// No description provided for @fertilizerCatalogMicro.
  ///
  /// In pl, this message translates to:
  /// **'Mikro'**
  String get fertilizerCatalogMicro;

  /// No description provided for @fertilizerCatalogCarbon.
  ///
  /// In pl, this message translates to:
  /// **'Węgiel'**
  String get fertilizerCatalogCarbon;

  /// No description provided for @fertilizerCatalogConditioner.
  ///
  /// In pl, this message translates to:
  /// **'Uzdatniacz'**
  String get fertilizerCatalogConditioner;

  /// No description provided for @fertilizerCatalogOther.
  ///
  /// In pl, this message translates to:
  /// **'Inny'**
  String get fertilizerCatalogOther;

  /// No description provided for @fertilizerCatalogArchive.
  ///
  /// In pl, this message translates to:
  /// **'Archiwizuj'**
  String get fertilizerCatalogArchive;

  /// No description provided for @fertilizerCatalogRestore.
  ///
  /// In pl, this message translates to:
  /// **'Przywróć'**
  String get fertilizerCatalogRestore;

  /// No description provided for @fertilizerCatalogShowArchived.
  ///
  /// In pl, this message translates to:
  /// **'Pokaż archiwalne'**
  String get fertilizerCatalogShowArchived;

  /// No description provided for @fertilizerCatalogDuplicate.
  ///
  /// In pl, this message translates to:
  /// **'Duplikuj'**
  String get fertilizerCatalogDuplicate;

  /// No description provided for @fertilizerCatalogCopyName.
  ///
  /// In pl, this message translates to:
  /// **'{name} (kopia)'**
  String fertilizerCatalogCopyName(String name);

  /// No description provided for @fertilizerCatalogDeletePrompt.
  ///
  /// In pl, this message translates to:
  /// **'Usunąć „{name}”? Wpisy w dzienniku pozostaną bez zmian.'**
  String fertilizerCatalogDeletePrompt(String name);

  /// No description provided for @fertilizerCatalogRequired.
  ///
  /// In pl, this message translates to:
  /// **'Wypełnij to pole.'**
  String get fertilizerCatalogRequired;

  /// No description provided for @fertilizerCatalogTooLong.
  ///
  /// In pl, this message translates to:
  /// **'Maksymalnie {count} znaków.'**
  String fertilizerCatalogTooLong(int count);

  /// No description provided for @fertilizerCatalogFreeInfo.
  ///
  /// In pl, this message translates to:
  /// **'Plan darmowy: {count}/{limit} aktywnych pozycji. Archiwalne nie zajmują limitu. PRO: nielimitowany katalog i kalkulator roztworów. Edycja i archiwizacja zawsze dostępne.'**
  String fertilizerCatalogFreeInfo(int count, int limit);

  /// No description provided for @fertilizerCatalogLimit.
  ///
  /// In pl, this message translates to:
  /// **'Osiągnięto limit aktywnych nawozów. Zarchiwizuj pozycję lub wybierz PRO. Nadal możesz edytować istniejące wpisy.'**
  String get fertilizerCatalogLimit;

  /// No description provided for @fertilizerCatalogProDetails.
  ///
  /// In pl, this message translates to:
  /// **'Poznaj PRO'**
  String get fertilizerCatalogProDetails;

  /// No description provided for @fertilizerCatalogLocal.
  ///
  /// In pl, this message translates to:
  /// **'Katalog lokalny na tym urządzeniu. Dane gościa nie są automatycznie przenoszone na konto.'**
  String get fertilizerCatalogLocal;

  /// No description provided for @fertilizerCatalogPending.
  ///
  /// In pl, this message translates to:
  /// **'Zapisano lokalnie. Zmiany oczekują na synchronizację.'**
  String get fertilizerCatalogPending;

  /// No description provided for @fertilizerCatalogSynced.
  ///
  /// In pl, this message translates to:
  /// **'Katalog konta — brak oczekujących zmian.'**
  String get fertilizerCatalogSynced;

  /// No description provided for @fertilizerCatalogError.
  ///
  /// In pl, this message translates to:
  /// **'Błąd katalogu: {error}. Dane oczekujące na synchronizację pozostają na urządzeniu.'**
  String fertilizerCatalogError(String error);

  /// No description provided for @fertilizerCatalogConcentration.
  ///
  /// In pl, this message translates to:
  /// **'Stężenie pierwiastka/jonu: {value} mg/ml roztworu'**
  String fertilizerCatalogConcentration(String value);

  /// No description provided for @fertilizerCatalogNormalized.
  ///
  /// In pl, this message translates to:
  /// **'1 ml w 100 l podnosi stężenie o {value} mg/l'**
  String fertilizerCatalogNormalized(String value);

  /// No description provided for @fertilizerCatalogNoSolution.
  ///
  /// In pl, this message translates to:
  /// **'Brak powiązanych obliczeń. Parametry można dołączyć przez akcję „Utwórz z kalkulatora roztworów”.'**
  String get fertilizerCatalogNoSolution;

  /// No description provided for @fertScheduleTitle.
  ///
  /// In pl, this message translates to:
  /// **'Harmonogram nawożenia'**
  String get fertScheduleTitle;

  /// No description provided for @fertScheduleOpen.
  ///
  /// In pl, this message translates to:
  /// **'Otwórz harmonogram'**
  String get fertScheduleOpen;

  /// No description provided for @fertScheduleTodayTitle.
  ///
  /// In pl, this message translates to:
  /// **'Do podania dzisiaj'**
  String get fertScheduleTodayTitle;

  /// No description provided for @fertScheduleTodayAllDone.
  ///
  /// In pl, this message translates to:
  /// **'Na dziś wszystko podane.'**
  String get fertScheduleTodayAllDone;

  /// No description provided for @fertScheduleTodayDueCount.
  ///
  /// In pl, this message translates to:
  /// **'Do podania dziś: {count}'**
  String fertScheduleTodayDueCount(int count);

  /// No description provided for @fertScheduleSkippedWaterChange.
  ///
  /// In pl, this message translates to:
  /// **'Pominięte — dzień podmiany wody'**
  String get fertScheduleSkippedWaterChange;

  /// No description provided for @fertScheduleRecord.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz podanie'**
  String get fertScheduleRecord;

  /// No description provided for @fertScheduleRecorded.
  ///
  /// In pl, this message translates to:
  /// **'Zapisano podanie w dzienniku.'**
  String get fertScheduleRecorded;

  /// No description provided for @fertScheduleQueued.
  ///
  /// In pl, this message translates to:
  /// **'Zapisano offline — synchronizacja nastąpi po połączeniu.'**
  String get fertScheduleQueued;

  /// No description provided for @fertScheduleJournalTitle.
  ///
  /// In pl, this message translates to:
  /// **'Nawożenie wg harmonogramu'**
  String get fertScheduleJournalTitle;

  /// No description provided for @fertScheduleWeeklyTitle.
  ///
  /// In pl, this message translates to:
  /// **'Podsumowanie tygodnia'**
  String get fertScheduleWeeklyTitle;

  /// No description provided for @fertScheduleWeeklyRow.
  ///
  /// In pl, this message translates to:
  /// **'{count}× {dose} {unit} = {total} {unit}'**
  String fertScheduleWeeklyRow(
    int count,
    String dose,
    String unit,
    String total,
  );

  /// No description provided for @fertScheduleWeeklyTotal.
  ///
  /// In pl, this message translates to:
  /// **'Razem: {value}'**
  String fertScheduleWeeklyTotal(String value);

  /// No description provided for @fertScheduleWeeklyNote.
  ///
  /// In pl, this message translates to:
  /// **'Plan na 7 dni od dziś. Pominięcia w dniu podmiany nie są prognozowane.'**
  String get fertScheduleWeeklyNote;

  /// No description provided for @fertScheduleEntriesTitle.
  ///
  /// In pl, this message translates to:
  /// **'Pozycje harmonogramu'**
  String get fertScheduleEntriesTitle;

  /// No description provided for @fertScheduleEmpty.
  ///
  /// In pl, this message translates to:
  /// **'Ten zbiornik nie ma jeszcze harmonogramu nawożenia. Dodaj pierwszą pozycję lub skopiuj harmonogram z innego zbiornika.'**
  String get fertScheduleEmpty;

  /// No description provided for @fertScheduleAdd.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj pozycję'**
  String get fertScheduleAdd;

  /// No description provided for @fertScheduleEdit.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj pozycję'**
  String get fertScheduleEdit;

  /// No description provided for @fertScheduleCopy.
  ///
  /// In pl, this message translates to:
  /// **'Kopiuj harmonogram z innego zbiornika'**
  String get fertScheduleCopy;

  /// No description provided for @fertScheduleCopyPick.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz zbiornik źródłowy'**
  String get fertScheduleCopyPick;

  /// No description provided for @fertScheduleCopyNoTanks.
  ///
  /// In pl, this message translates to:
  /// **'Brak innych zbiorników do skopiowania.'**
  String get fertScheduleCopyNoTanks;

  /// No description provided for @fertScheduleCopied.
  ///
  /// In pl, this message translates to:
  /// **'Skopiowano pozycje: {count}'**
  String fertScheduleCopied(int count);

  /// No description provided for @fertScheduleCadence.
  ///
  /// In pl, this message translates to:
  /// **'Częstotliwość'**
  String get fertScheduleCadence;

  /// No description provided for @fertScheduleDaily.
  ///
  /// In pl, this message translates to:
  /// **'Codziennie'**
  String get fertScheduleDaily;

  /// No description provided for @fertScheduleEveryNDaysOption.
  ///
  /// In pl, this message translates to:
  /// **'Co N dni'**
  String get fertScheduleEveryNDaysOption;

  /// No description provided for @fertScheduleEveryNDays.
  ///
  /// In pl, this message translates to:
  /// **'Co {count} dni'**
  String fertScheduleEveryNDays(int count);

  /// No description provided for @fertScheduleWeekdays.
  ///
  /// In pl, this message translates to:
  /// **'Wybrane dni tygodnia'**
  String get fertScheduleWeekdays;

  /// No description provided for @fertScheduleInterval.
  ///
  /// In pl, this message translates to:
  /// **'Co ile dni'**
  String get fertScheduleInterval;

  /// No description provided for @fertScheduleDose.
  ///
  /// In pl, this message translates to:
  /// **'Dawka'**
  String get fertScheduleDose;

  /// No description provided for @fertScheduleFertilizer.
  ///
  /// In pl, this message translates to:
  /// **'Nawóz z katalogu'**
  String get fertScheduleFertilizer;

  /// No description provided for @fertScheduleFertilizerManual.
  ///
  /// In pl, this message translates to:
  /// **'Inny — wpisz nazwę'**
  String get fertScheduleFertilizerManual;

  /// No description provided for @fertScheduleSkipOnWaterChange.
  ///
  /// In pl, this message translates to:
  /// **'Pomijaj w dniu podmiany wody'**
  String get fertScheduleSkipOnWaterChange;

  /// No description provided for @fertScheduleInvalidDose.
  ///
  /// In pl, this message translates to:
  /// **'Podaj dawkę większą od 0 (maks. 10000).'**
  String get fertScheduleInvalidDose;

  /// No description provided for @fertScheduleInvalidInterval.
  ///
  /// In pl, this message translates to:
  /// **'Podaj liczbę dni od 1 do 365.'**
  String get fertScheduleInvalidInterval;

  /// No description provided for @fertScheduleWeekdaysRequired.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz co najmniej jeden dzień.'**
  String get fertScheduleWeekdaysRequired;

  /// No description provided for @fertScheduleQuickDose.
  ///
  /// In pl, this message translates to:
  /// **'Szybka zmiana dawki'**
  String get fertScheduleQuickDose;

  /// No description provided for @fertSchedulePaused.
  ///
  /// In pl, this message translates to:
  /// **'Wstrzymana'**
  String get fertSchedulePaused;

  /// No description provided for @fertScheduleLastApplied.
  ///
  /// In pl, this message translates to:
  /// **'Ostatnio: {date}'**
  String fertScheduleLastApplied(String date);

  /// No description provided for @fertScheduleDeletePrompt.
  ///
  /// In pl, this message translates to:
  /// **'Usunąć „{name}” z harmonogramu? Wpisy w dzienniku pozostaną.'**
  String fertScheduleDeletePrompt(String name);

  /// No description provided for @fertScheduleAllTanksTitle.
  ///
  /// In pl, this message translates to:
  /// **'Nawożenie dziś'**
  String get fertScheduleAllTanksTitle;

  /// No description provided for @fertScheduleAllTanksDescription.
  ///
  /// In pl, this message translates to:
  /// **'Dawki do podania dziś we wszystkich zbiornikach, z zapisem do dziennika.'**
  String get fertScheduleAllTanksDescription;

  /// No description provided for @fertScheduleNoTanks.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj akwarium, aby planować nawożenie.'**
  String get fertScheduleNoTanks;

  /// No description provided for @fertScheduleNothingToday.
  ///
  /// In pl, this message translates to:
  /// **'Brak dawek do podania dziś.'**
  String get fertScheduleNothingToday;

  /// No description provided for @fertScheduleCopyProInfo.
  ///
  /// In pl, this message translates to:
  /// **'PRO: skopiuj gotowy harmonogram do kolejnego zbiornika jednym dotknięciem.'**
  String get fertScheduleCopyProInfo;

  /// No description provided for @careScheduleTitle.
  ///
  /// In pl, this message translates to:
  /// **'Harmonogram podmian wody'**
  String get careScheduleTitle;

  /// No description provided for @careNoSchedule.
  ///
  /// In pl, this message translates to:
  /// **'Bez harmonogramu podmian'**
  String get careNoSchedule;

  /// No description provided for @careNoScheduleHint.
  ///
  /// In pl, this message translates to:
  /// **'Dla zbiorników prowadzonych bez podmian: brak przypomnień o podmianie i brak pomijania nawozów.'**
  String get careNoScheduleHint;

  /// No description provided for @careIntervalLabel.
  ///
  /// In pl, this message translates to:
  /// **'Co ile dni (1–30)'**
  String get careIntervalLabel;

  /// No description provided for @careIntervalDays.
  ///
  /// In pl, this message translates to:
  /// **'Co {days} dni'**
  String careIntervalDays(int days);

  /// No description provided for @careIntervalDaily.
  ///
  /// In pl, this message translates to:
  /// **'Codziennie'**
  String get careIntervalDaily;

  /// No description provided for @careIntervalError.
  ///
  /// In pl, this message translates to:
  /// **'Podaj liczbę dni od 1 do 30'**
  String get careIntervalError;

  /// No description provided for @careStartDay.
  ///
  /// In pl, this message translates to:
  /// **'Dzień podmiany'**
  String get careStartDay;

  /// No description provided for @careReminderTime.
  ///
  /// In pl, this message translates to:
  /// **'Godzina przypomnienia'**
  String get careReminderTime;

  /// No description provided for @careFixedCycle.
  ///
  /// In pl, this message translates to:
  /// **'Stały cykl od wybranego dnia'**
  String get careFixedCycle;

  /// No description provided for @careFixedCycleHint.
  ///
  /// In pl, this message translates to:
  /// **'PRO: terminy nie przesuwają się, gdy podmiana odbędzie się wcześniej lub później.'**
  String get careFixedCycleHint;

  /// No description provided for @careWaterReminders.
  ///
  /// In pl, this message translates to:
  /// **'Przypomnienie o podmianie'**
  String get careWaterReminders;

  /// No description provided for @careFertilizerReminders.
  ///
  /// In pl, this message translates to:
  /// **'Zbiorcze przypomnienie o nawożeniu'**
  String get careFertilizerReminders;

  /// No description provided for @careFertilizerTime.
  ///
  /// In pl, this message translates to:
  /// **'Godzina przypomnienia o nawożeniu'**
  String get careFertilizerTime;

  /// No description provided for @careFreeNote.
  ///
  /// In pl, this message translates to:
  /// **'Plan darmowy: przypomnienia dla aktywnego zbiornika. PRO: przypomnienia dla wszystkich zbiorników i stały cykl podmian.'**
  String get careFreeNote;

  /// No description provided for @careSaved.
  ///
  /// In pl, this message translates to:
  /// **'Harmonogram zapisany.'**
  String get careSaved;

  /// No description provided for @careSavedOffline.
  ///
  /// In pl, this message translates to:
  /// **'Harmonogram zapisany na urządzeniu. Zsynchronizuje się po przywróceniu połączenia.'**
  String get careSavedOffline;

  /// No description provided for @careNextChange.
  ///
  /// In pl, this message translates to:
  /// **'Następna podmiana: {date}'**
  String careNextChange(String date);

  /// No description provided for @careOverdueSince.
  ///
  /// In pl, this message translates to:
  /// **'Podmiana zaległa od {date}'**
  String careOverdueSince(String date);

  /// No description provided for @careDefaultSchedule.
  ///
  /// In pl, this message translates to:
  /// **'Nie ustawiono harmonogramu – pulpit przyjmuje podmianę co 7 dni.'**
  String get careDefaultSchedule;

  /// No description provided for @careEditSchedule.
  ///
  /// In pl, this message translates to:
  /// **'Ustaw harmonogram'**
  String get careEditSchedule;

  /// No description provided for @careAfterSaveNext.
  ///
  /// In pl, this message translates to:
  /// **'Kolejna podmiana: {date}'**
  String careAfterSaveNext(String date);

  /// No description provided for @careAfterSaveNoSchedule.
  ///
  /// In pl, this message translates to:
  /// **'Zbiornik bez harmonogramu podmian – nie planujemy kolejnego terminu.'**
  String get careAfterSaveNoSchedule;

  /// No description provided for @careSkippedFertilizers.
  ///
  /// In pl, this message translates to:
  /// **'Pominięte dziś (dzień podmiany): {names}'**
  String careSkippedFertilizers(String names);

  /// No description provided for @careFertilizerNotificationTitle.
  ///
  /// In pl, this message translates to:
  /// **'Nawożenie dziś'**
  String get careFertilizerNotificationTitle;

  /// No description provided for @careWaterNotificationTitle.
  ///
  /// In pl, this message translates to:
  /// **'Podmiana wody: {tank}'**
  String careWaterNotificationTitle(String tank);

  /// No description provided for @careWaterNotificationBody.
  ///
  /// In pl, this message translates to:
  /// **'Czas na podmianę wody. Dotknij, aby ją zapisać.'**
  String get careWaterNotificationBody;

  /// No description provided for @careRemindersAction.
  ///
  /// In pl, this message translates to:
  /// **'Przypomnienia i podmiany'**
  String get careRemindersAction;

  /// No description provided for @plantScanGoalLabel.
  ///
  /// In pl, this message translates to:
  /// **'Cel skanu'**
  String get plantScanGoalLabel;

  /// No description provided for @plantScanGoalIdentify.
  ///
  /// In pl, this message translates to:
  /// **'Gatunek'**
  String get plantScanGoalIdentify;

  /// No description provided for @plantScanGoalDiagnose.
  ///
  /// In pl, this message translates to:
  /// **'Diagnoza'**
  String get plantScanGoalDiagnose;

  /// No description provided for @plantScanGoalBoth.
  ///
  /// In pl, this message translates to:
  /// **'Oba'**
  String get plantScanGoalBoth;

  /// No description provided for @plantScanGoalIdentifyHint.
  ///
  /// In pl, this message translates to:
  /// **'AI rozpozna gatunek ryby, bezkręgowca lub rośliny i poda możliwe alternatywy.'**
  String get plantScanGoalIdentifyHint;

  /// No description provided for @plantScanGoalDiagnoseHint.
  ///
  /// In pl, this message translates to:
  /// **'AI oceni kondycję: objawy chorób i pasożytów u ryb, a u roślin niedobory, glony i gubienie liści.'**
  String get plantScanGoalDiagnoseHint;

  /// No description provided for @plantScanGoalBothHint.
  ///
  /// In pl, this message translates to:
  /// **'Gatunek i kondycja w osobnych sekcjach wyniku.'**
  String get plantScanGoalBothHint;

  /// No description provided for @plantScanIntro.
  ///
  /// In pl, this message translates to:
  /// **'Zrób wyraźne zdjęcie ryby lub rośliny w dobrym świetle i wybierz cel skanu przed analizą.'**
  String get plantScanIntro;

  /// No description provided for @plantScanSpeciesSection.
  ///
  /// In pl, this message translates to:
  /// **'Rozpoznany gatunek'**
  String get plantScanSpeciesSection;

  /// No description provided for @plantScanDiagnosisSection.
  ///
  /// In pl, this message translates to:
  /// **'Diagnostyka i kondycja'**
  String get plantScanDiagnosisSection;

  /// No description provided for @plantScanQuickActionsSection.
  ///
  /// In pl, this message translates to:
  /// **'Szybkie akcje'**
  String get plantScanQuickActionsSection;

  /// No description provided for @plantScanAlternatives.
  ///
  /// In pl, this message translates to:
  /// **'Inne możliwe gatunki'**
  String get plantScanAlternatives;

  /// No description provided for @plantScanNoSpecies.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się pewnie rozpoznać gatunku. Spróbuj zdjęcia z bliska.'**
  String get plantScanNoSpecies;

  /// No description provided for @plantScanNoDiagnosis.
  ///
  /// In pl, this message translates to:
  /// **'Odpowiedź nie zawiera oceny kondycji.'**
  String get plantScanNoDiagnosis;

  /// No description provided for @plantScanConditionHealthy.
  ///
  /// In pl, this message translates to:
  /// **'Wygląda zdrowo'**
  String get plantScanConditionHealthy;

  /// No description provided for @plantScanConditionMinor.
  ///
  /// In pl, this message translates to:
  /// **'Drobne problemy'**
  String get plantScanConditionMinor;

  /// No description provided for @plantScanConditionAttention.
  ///
  /// In pl, this message translates to:
  /// **'Wymaga uwagi'**
  String get plantScanConditionAttention;

  /// No description provided for @plantScanConditionUnknown.
  ///
  /// In pl, this message translates to:
  /// **'Kondycja nieokreślona'**
  String get plantScanConditionUnknown;

  /// No description provided for @plantScanIssueDeficiency.
  ///
  /// In pl, this message translates to:
  /// **'Niedobory'**
  String get plantScanIssueDeficiency;

  /// No description provided for @plantScanIssueAlgae.
  ///
  /// In pl, this message translates to:
  /// **'Glony'**
  String get plantScanIssueAlgae;

  /// No description provided for @plantScanIssueLeafLoss.
  ///
  /// In pl, this message translates to:
  /// **'Gubienie liści'**
  String get plantScanIssueLeafLoss;

  /// No description provided for @plantScanIssuePest.
  ///
  /// In pl, this message translates to:
  /// **'Szkodniki / pasożyty'**
  String get plantScanIssuePest;

  /// No description provided for @plantScanIssueOther.
  ///
  /// In pl, this message translates to:
  /// **'Inne obserwacje'**
  String get plantScanIssueOther;

  /// No description provided for @plantScanNoIssues.
  ///
  /// In pl, this message translates to:
  /// **'Nie wykryto wyraźnych problemów.'**
  String get plantScanNoIssues;

  /// No description provided for @plantScanRecommendedActions.
  ///
  /// In pl, this message translates to:
  /// **'Zalecane działania'**
  String get plantScanRecommendedActions;

  /// No description provided for @plantScanPinToTank.
  ///
  /// In pl, this message translates to:
  /// **'Przypnij do zbiornika'**
  String get plantScanPinToTank;

  /// No description provided for @plantScanOpenCalculator.
  ///
  /// In pl, this message translates to:
  /// **'Kalkulator nawozów'**
  String get plantScanOpenCalculator;

  /// No description provided for @plantScanOpenSchedule.
  ///
  /// In pl, this message translates to:
  /// **'Harmonogram nawożenia'**
  String get plantScanOpenSchedule;

  /// No description provided for @plantScanOpenWaterParameters.
  ///
  /// In pl, this message translates to:
  /// **'Parametry wody'**
  String get plantScanOpenWaterParameters;

  /// No description provided for @plantScanOpenStocking.
  ///
  /// In pl, this message translates to:
  /// **'Obsada'**
  String get plantScanOpenStocking;

  /// No description provided for @plantScanPinned.
  ///
  /// In pl, this message translates to:
  /// **'Przypięto skan do zbiornika „{tank}”.'**
  String plantScanPinned(String tank);

  /// No description provided for @plantScanPinMonitor.
  ///
  /// In pl, this message translates to:
  /// **'Monitoruj problem (przypadek AI i przypomnienie)'**
  String get plantScanPinMonitor;

  /// No description provided for @plantScanNote.
  ///
  /// In pl, this message translates to:
  /// **'Notatka'**
  String get plantScanNote;

  /// No description provided for @plantScanDemoBadge.
  ///
  /// In pl, this message translates to:
  /// **'Wynik demonstracyjny'**
  String get plantScanDemoBadge;

  /// No description provided for @plantScanQuotaFree.
  ///
  /// In pl, this message translates to:
  /// **'Plan Free: pozostało {remaining} z {limit} skanów w tym tygodniu'**
  String plantScanQuotaFree(int remaining, int limit);

  /// No description provided for @plantScanQuotaRenews.
  ///
  /// In pl, this message translates to:
  /// **'Kolejny darmowy skan: {date}'**
  String plantScanQuotaRenews(String date);

  /// No description provided for @plantScanQuotaPro.
  ///
  /// In pl, this message translates to:
  /// **'PRO: skany bez limitu'**
  String get plantScanQuotaPro;

  /// No description provided for @plantScanQuotaExhaustedTitle.
  ///
  /// In pl, this message translates to:
  /// **'Darmowy skan w tym tygodniu został wykorzystany'**
  String get plantScanQuotaExhaustedTitle;

  /// No description provided for @plantScanProBenefits.
  ///
  /// In pl, this message translates to:
  /// **'PRO: skany bez limitu, pełna historia z miniaturami i porównanie zmian w czasie.'**
  String get plantScanProBenefits;

  /// No description provided for @plantScanSeePro.
  ///
  /// In pl, this message translates to:
  /// **'Zobacz korzyści PRO'**
  String get plantScanSeePro;

  /// No description provided for @plantScanFreeLimitReached.
  ///
  /// In pl, this message translates to:
  /// **'Darmowy skan w tym tygodniu został już wykorzystany. Kolejny: {date}.'**
  String plantScanFreeLimitReached(String date);

  /// No description provided for @plantScanFreeLimitReachedNoDate.
  ///
  /// In pl, this message translates to:
  /// **'Darmowy skan w tym tygodniu został już wykorzystany.'**
  String get plantScanFreeLimitReachedNoDate;

  /// No description provided for @plantScanHistoryTitle.
  ///
  /// In pl, this message translates to:
  /// **'Historia skanów'**
  String get plantScanHistoryTitle;

  /// No description provided for @plantScanHistoryEmpty.
  ///
  /// In pl, this message translates to:
  /// **'Brak zapisanych skanów. Wyniki zapisują się automatycznie po zalogowaniu.'**
  String get plantScanHistoryEmpty;

  /// No description provided for @plantScanHistoryLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać historii skanów.'**
  String get plantScanHistoryLoadError;

  /// No description provided for @plantScanHistoryOlder.
  ///
  /// In pl, this message translates to:
  /// **'Starsze skany ({count})'**
  String plantScanHistoryOlder(int count);

  /// No description provided for @plantScanHistoryAllTanks.
  ///
  /// In pl, this message translates to:
  /// **'Wszystkie zbiorniki'**
  String get plantScanHistoryAllTanks;

  /// No description provided for @plantScanNoTank.
  ///
  /// In pl, this message translates to:
  /// **'Bez zbiornika'**
  String get plantScanNoTank;

  /// No description provided for @plantScanCompare.
  ///
  /// In pl, this message translates to:
  /// **'Porównaj w czasie'**
  String get plantScanCompare;

  /// No description provided for @plantScanCompareTitle.
  ///
  /// In pl, this message translates to:
  /// **'Porównanie skanów'**
  String get plantScanCompareTitle;

  /// No description provided for @plantScanCompareNeedsTwo.
  ///
  /// In pl, this message translates to:
  /// **'Do porównania potrzebne są co najmniej dwa skany.'**
  String get plantScanCompareNeedsTwo;

  /// No description provided for @plantScanEarlier.
  ///
  /// In pl, this message translates to:
  /// **'Wcześniej'**
  String get plantScanEarlier;

  /// No description provided for @plantScanLater.
  ///
  /// In pl, this message translates to:
  /// **'Później'**
  String get plantScanLater;

  /// No description provided for @plantScanEditNote.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj notatkę'**
  String get plantScanEditNote;

  /// No description provided for @plantScanNoteSaved.
  ///
  /// In pl, this message translates to:
  /// **'Notatka zapisana.'**
  String get plantScanNoteSaved;

  /// No description provided for @plantScanResultUnavailable.
  ///
  /// In pl, this message translates to:
  /// **'Wynik tego skanu jest niedostępny (starszy lub niekompletny zapis).'**
  String get plantScanResultUnavailable;

  /// No description provided for @plantScanSaveFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zapisać. Sprawdź połączenie i spróbuj ponownie.'**
  String get plantScanSaveFailed;

  /// No description provided for @plantScanLoginForHistory.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj się, aby zapisywać historię skanów.'**
  String get plantScanLoginForHistory;

  /// No description provided for @plantScanClose.
  ///
  /// In pl, this message translates to:
  /// **'Zamknij'**
  String get plantScanClose;

  /// No description provided for @fertilizerCatalogDescription.
  ///
  /// In pl, this message translates to:
  /// **'Własne preparaty i receptury. Za darmo do {limit} aktywnych pozycji; archiwizacja i edycja zawsze dostępne.'**
  String fertilizerCatalogDescription(int limit);

  /// No description provided for @fertilizerCatalogOverLimit.
  ///
  /// In pl, this message translates to:
  /// **'Masz {count} aktywnych pozycji z czasu wcześniejszego limitu. Wszystkie pozostają dostępne do podglądu, edycji i archiwizacji. Nową pozycję dodasz, gdy aktywnych będzie mniej niż {limit}.'**
  String fertilizerCatalogOverLimit(int count, int limit);

  /// No description provided for @fertilizerCatalogErrorGeneric.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wykonać operacji w katalogu. Dane oczekujące na synchronizację pozostają na urządzeniu.'**
  String get fertilizerCatalogErrorGeneric;

  /// No description provided for @plantScanHistoryFreeHint.
  ///
  /// In pl, this message translates to:
  /// **'Plan Free pokazuje pełne karty {count} ostatnich skanów. Starsze otworzysz z listy poniżej.'**
  String plantScanHistoryFreeHint(int count);

  /// No description provided for @proActivationFailedGeneric.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się potwierdzić zakupu. Jeśli płatność została pobrana, użyj opcji „Przywróć zakupy” lub spróbuj ponownie później.'**
  String get proActivationFailedGeneric;

  /// No description provided for @proRestorePurchases.
  ///
  /// In pl, this message translates to:
  /// **'Przywróć zakupy'**
  String get proRestorePurchases;

  /// No description provided for @proRestoreInProgress.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdzanie zakupów…'**
  String get proRestoreInProgress;

  /// No description provided for @proRestoreNothingFound.
  ///
  /// In pl, this message translates to:
  /// **'Nie znaleziono aktywnych zakupów PRO na tym koncie sklepu.'**
  String get proRestoreNothingFound;

  /// No description provided for @proRestoreFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się przywrócić zakupów. Sprawdź połączenie i spróbuj ponownie.'**
  String get proRestoreFailed;

  /// No description provided for @proActiveTitle.
  ///
  /// In pl, this message translates to:
  /// **'Akwarysta PRO jest aktywny'**
  String get proActiveTitle;

  /// No description provided for @proActiveDescription.
  ///
  /// In pl, this message translates to:
  /// **'Masz dostęp do wszystkich funkcji PRO. Dziękujemy za wsparcie!'**
  String get proActiveDescription;

  /// No description provided for @proFreeStatusTitle.
  ///
  /// In pl, this message translates to:
  /// **'Korzystasz z planu Free'**
  String get proFreeStatusTitle;

  /// No description provided for @proFreeStatusDescription.
  ///
  /// In pl, this message translates to:
  /// **'Podstawowe funkcje są darmowe bez ograniczeń czasowych. PRO znosi limity i dodaje zaawansowane narzędzia.'**
  String get proFreeStatusDescription;

  /// No description provided for @proDataNeverBlocked.
  ///
  /// In pl, this message translates to:
  /// **'Twoje dane zawsze pozostają dostępne: istniejące wpisy przejrzysz, edytujesz i zarchiwizujesz w każdym planie, także powyżej limitu Free.'**
  String get proDataNeverBlocked;

  /// No description provided for @proNoAdsNote.
  ///
  /// In pl, this message translates to:
  /// **'Aplikacja nie wyświetla reklam — ani w planie Free, ani w PRO.'**
  String get proNoAdsNote;

  /// No description provided for @proBenefitsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Korzyści PRO'**
  String get proBenefitsTitle;

  /// No description provided for @proBenefitsSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Porównanie planów, zakup i przywracanie zakupów'**
  String get proBenefitsSubtitle;

  /// No description provided for @proChoosePlan.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz plan PRO'**
  String get proChoosePlan;

  /// No description provided for @planCompareTitle.
  ///
  /// In pl, this message translates to:
  /// **'Porównanie planów'**
  String get planCompareTitle;

  /// No description provided for @planCompareFeature.
  ///
  /// In pl, this message translates to:
  /// **'Funkcja'**
  String get planCompareFeature;

  /// No description provided for @planUnlimited.
  ///
  /// In pl, this message translates to:
  /// **'Bez limitu'**
  String get planUnlimited;

  /// No description provided for @planIncluded.
  ///
  /// In pl, this message translates to:
  /// **'Dostępne'**
  String get planIncluded;

  /// No description provided for @planNotIncluded.
  ///
  /// In pl, this message translates to:
  /// **'Niedostępne'**
  String get planNotIncluded;

  /// No description provided for @planRowAquariums.
  ///
  /// In pl, this message translates to:
  /// **'Akwaria'**
  String get planRowAquariums;

  /// No description provided for @planRowAquariumsFree.
  ///
  /// In pl, this message translates to:
  /// **'Do {limit}'**
  String planRowAquariumsFree(int limit);

  /// No description provided for @planRowCatalog.
  ///
  /// In pl, this message translates to:
  /// **'Katalog nawozów'**
  String get planRowCatalog;

  /// No description provided for @planRowCatalogFree.
  ///
  /// In pl, this message translates to:
  /// **'Do {limit} aktywnych pozycji'**
  String planRowCatalogFree(int limit);

  /// No description provided for @planRowCatalogPro.
  ///
  /// In pl, this message translates to:
  /// **'Bez limitu + import z kalkulatora'**
  String get planRowCatalogPro;

  /// No description provided for @planRowSolutionCalculator.
  ///
  /// In pl, this message translates to:
  /// **'Kalkulator nawozów i roztworów'**
  String get planRowSolutionCalculator;

  /// No description provided for @planRowSchedules.
  ///
  /// In pl, this message translates to:
  /// **'Harmonogramy nawożenia'**
  String get planRowSchedules;

  /// No description provided for @planRowSchedulesFree.
  ///
  /// In pl, this message translates to:
  /// **'Dla każdego zbiornika'**
  String get planRowSchedulesFree;

  /// No description provided for @planRowSchedulesPro.
  ///
  /// In pl, this message translates to:
  /// **'+ kopiowanie między zbiornikami'**
  String get planRowSchedulesPro;

  /// No description provided for @planRowReminders.
  ///
  /// In pl, this message translates to:
  /// **'Przypomnienia'**
  String get planRowReminders;

  /// No description provided for @planRowRemindersFree.
  ///
  /// In pl, this message translates to:
  /// **'Aktywny zbiornik, do {limit} przypomnień w dzienniku'**
  String planRowRemindersFree(int limit);

  /// No description provided for @planRowRemindersPro.
  ///
  /// In pl, this message translates to:
  /// **'Wszystkie zbiorniki\nCykliczne alerty\ni podmiany'**
  String get planRowRemindersPro;

  /// No description provided for @planRowScanner.
  ///
  /// In pl, this message translates to:
  /// **'Skaner AI'**
  String get planRowScanner;

  /// No description provided for @planRowScannerFree.
  ///
  /// In pl, this message translates to:
  /// **'{scans} skan na {days} dni\n{entries} pełne karty w historii'**
  String planRowScannerFree(int scans, int days, int entries);

  /// No description provided for @planRowScannerPro.
  ///
  /// In pl, this message translates to:
  /// **'Bez limitu skanów\nPełna historia\nPorównanie w czasie'**
  String get planRowScannerPro;

  /// No description provided for @planRowPhotos.
  ///
  /// In pl, this message translates to:
  /// **'Dziennik zdjęć'**
  String get planRowPhotos;

  /// No description provided for @planRowPhotosFree.
  ///
  /// In pl, this message translates to:
  /// **'Do {limit} zdjęć na zbiornik'**
  String planRowPhotosFree(int limit);

  /// No description provided for @planRowAtlas.
  ///
  /// In pl, this message translates to:
  /// **'Atlas gatunków i diagnostyka zbiornika'**
  String get planRowAtlas;

  /// No description provided for @planRowReports.
  ///
  /// In pl, this message translates to:
  /// **'Raporty PDF'**
  String get planRowReports;

  /// No description provided for @planRowSharing.
  ///
  /// In pl, this message translates to:
  /// **'Udostępnianie kart wyników'**
  String get planRowSharing;

  /// No description provided for @shareSummaryAction.
  ///
  /// In pl, this message translates to:
  /// **'Udostępnij wynik'**
  String get shareSummaryAction;

  /// No description provided for @shareSummaryPreviewTitle.
  ///
  /// In pl, this message translates to:
  /// **'Podgląd karty'**
  String get shareSummaryPreviewTitle;

  /// No description provided for @shareSummaryFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się udostępnić karty. Spróbuj ponownie.'**
  String get shareSummaryFailed;

  /// No description provided for @shareSummaryTextOnly.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się przygotować obrazu — udostępniono wersję tekstową.'**
  String get shareSummaryTextOnly;

  /// No description provided for @plantScanShareTitle.
  ///
  /// In pl, this message translates to:
  /// **'Wynik skanu AI'**
  String get plantScanShareTitle;

  /// No description provided for @calculatorShareConcentrationPerMl.
  ///
  /// In pl, this message translates to:
  /// **'{element} po 1 ml'**
  String calculatorShareConcentrationPerMl(String element);

  /// No description provided for @adminTicketStatusField.
  ///
  /// In pl, this message translates to:
  /// **'Status zgłoszenia'**
  String get adminTicketStatusField;

  /// No description provided for @adminReplyNotSent.
  ///
  /// In pl, this message translates to:
  /// **'Nie wysłano'**
  String get adminReplyNotSent;

  /// No description provided for @adminReplyNotSentHint.
  ///
  /// In pl, this message translates to:
  /// **'Użytkownik nie otrzymał jeszcze odpowiedzi.'**
  String get adminReplyNotSentHint;

  /// No description provided for @adminReplyUnsaved.
  ///
  /// In pl, this message translates to:
  /// **'Niezapisane zmiany'**
  String get adminReplyUnsaved;

  /// No description provided for @adminReplyUnsavedHint.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz zgłoszenie, aby użytkownik zobaczył zmiany.'**
  String get adminReplyUnsavedHint;

  /// No description provided for @adminReplySentAt.
  ///
  /// In pl, this message translates to:
  /// **'Wysłano: {date}'**
  String adminReplySentAt(String date);

  /// No description provided for @adminReplySentApprox.
  ///
  /// In pl, this message translates to:
  /// **'Wysłano (wg ostatniej zmiany): {date}'**
  String adminReplySentApprox(String date);

  /// No description provided for @adminReplyRead.
  ///
  /// In pl, this message translates to:
  /// **'Odczytano: {date}'**
  String adminReplyRead(String date);

  /// No description provided for @adminReplyUnread.
  ///
  /// In pl, this message translates to:
  /// **'Jeszcze nieodczytana'**
  String get adminReplyUnread;

  /// No description provided for @adminTicketSavedState.
  ///
  /// In pl, this message translates to:
  /// **'Zapisano'**
  String get adminTicketSavedState;

  /// No description provided for @adminTicketDevice.
  ///
  /// In pl, this message translates to:
  /// **'Urządzenie i aplikacja'**
  String get adminTicketDevice;

  /// No description provided for @adminAppVersion.
  ///
  /// In pl, this message translates to:
  /// **'Wersja aplikacji'**
  String get adminAppVersion;

  /// No description provided for @adminPlatform.
  ///
  /// In pl, this message translates to:
  /// **'Platforma'**
  String get adminPlatform;

  /// No description provided for @adminDeviceModel.
  ///
  /// In pl, this message translates to:
  /// **'Urządzenie'**
  String get adminDeviceModel;

  /// No description provided for @adminUsageSummary.
  ///
  /// In pl, this message translates to:
  /// **'Użycie'**
  String get adminUsageSummary;

  /// No description provided for @adminTanksCount.
  ///
  /// In pl, this message translates to:
  /// **'Zbiorniki: {count}'**
  String adminTanksCount(int count);

  /// No description provided for @adminTicketUserUnavailable.
  ///
  /// In pl, this message translates to:
  /// **'Brak danych konta użytkownika.'**
  String get adminTicketUserUnavailable;

  /// No description provided for @adminActivitySegment.
  ///
  /// In pl, this message translates to:
  /// **'Aktywność'**
  String get adminActivitySegment;

  /// No description provided for @adminSegmentRegular.
  ///
  /// In pl, this message translates to:
  /// **'Regularny'**
  String get adminSegmentRegular;

  /// No description provided for @adminSegmentOccasional.
  ///
  /// In pl, this message translates to:
  /// **'Sporadyczny'**
  String get adminSegmentOccasional;

  /// No description provided for @adminSegmentOneTime.
  ///
  /// In pl, this message translates to:
  /// **'Jednorazowy'**
  String get adminSegmentOneTime;

  /// No description provided for @adminSegmentNew.
  ///
  /// In pl, this message translates to:
  /// **'Nowy'**
  String get adminSegmentNew;

  /// No description provided for @adminSegmentUnknown.
  ///
  /// In pl, this message translates to:
  /// **'Brak danych'**
  String get adminSegmentUnknown;

  /// No description provided for @adminSummaryAll.
  ///
  /// In pl, this message translates to:
  /// **'Wszyscy'**
  String get adminSummaryAll;

  /// No description provided for @adminSummaryRegular.
  ///
  /// In pl, this message translates to:
  /// **'Regularni'**
  String get adminSummaryRegular;

  /// No description provided for @adminSummaryOccasional.
  ///
  /// In pl, this message translates to:
  /// **'Sporadyczni'**
  String get adminSummaryOccasional;

  /// No description provided for @adminSummaryOneTime.
  ///
  /// In pl, this message translates to:
  /// **'Jednorazowi'**
  String get adminSummaryOneTime;

  /// No description provided for @adminSummaryNew.
  ///
  /// In pl, this message translates to:
  /// **'Nowi'**
  String get adminSummaryNew;

  /// No description provided for @adminActiveDays.
  ///
  /// In pl, this message translates to:
  /// **'Aktywne dni: {count}'**
  String adminActiveDays(int count);

  /// No description provided for @adminActiveDaysEstimated.
  ///
  /// In pl, this message translates to:
  /// **'Aktywne dni: ~{count} (szacunek dla starszego konta)'**
  String adminActiveDaysEstimated(int count);

  /// No description provided for @adminSortActivity.
  ///
  /// In pl, this message translates to:
  /// **'Aktywność'**
  String get adminSortActivity;

  /// No description provided for @adminNoUsersInSegment.
  ///
  /// In pl, this message translates to:
  /// **'Brak użytkowników w tym segmencie.'**
  String get adminNoUsersInSegment;

  /// No description provided for @adminSegmentLegend.
  ///
  /// In pl, this message translates to:
  /// **'Nowy: konto młodsze niż {newDays} dni. Regularny: co najmniej {regularDays} dni aktywności i aktywność w ostatnich {recentDays} dniach. Jednorazowy: 1 dzień aktywności. Sporadyczny: pozostali.'**
  String adminSegmentLegend(int newDays, int regularDays, int recentDays);

  /// No description provided for @adminPaywallStatsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Paywall PRO: otwarcia i kliknięcia'**
  String get adminPaywallStatsTitle;

  /// No description provided for @adminPaywallRangeDays.
  ///
  /// In pl, this message translates to:
  /// **'{days} dni'**
  String adminPaywallRangeDays(int days);

  /// No description provided for @adminPaywallLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać statystyk paywalla. Sprawdź połączenie i spróbuj ponownie.'**
  String get adminPaywallLoadError;

  /// No description provided for @adminPaywallEmpty.
  ///
  /// In pl, this message translates to:
  /// **'Brak otwarć paywalla w wybranym okresie.'**
  String get adminPaywallEmpty;

  /// No description provided for @adminPaywallFootnote.
  ///
  /// In pl, this message translates to:
  /// **'Dni liczone w UTC. Kliknięcie = rozpoczęcie zakupu PRO. CTR = kliknięcia / otwarcia.'**
  String get adminPaywallFootnote;

  /// No description provided for @adminPaywallSource.
  ///
  /// In pl, this message translates to:
  /// **'Źródło'**
  String get adminPaywallSource;

  /// No description provided for @adminPaywallViews.
  ///
  /// In pl, this message translates to:
  /// **'Otwarcia'**
  String get adminPaywallViews;

  /// No description provided for @adminPaywallClicks.
  ///
  /// In pl, this message translates to:
  /// **'Kliknięcia'**
  String get adminPaywallClicks;

  /// No description provided for @adminPaywallCtr.
  ///
  /// In pl, this message translates to:
  /// **'CTR'**
  String get adminPaywallCtr;

  /// No description provided for @adminPaywallTotal.
  ///
  /// In pl, this message translates to:
  /// **'Razem'**
  String get adminPaywallTotal;

  /// No description provided for @adminPaywallSourceAiScanner.
  ///
  /// In pl, this message translates to:
  /// **'Skaner AI'**
  String get adminPaywallSourceAiScanner;

  /// No description provided for @adminPaywallSourceFertilizerCatalog.
  ///
  /// In pl, this message translates to:
  /// **'Katalog nawozów'**
  String get adminPaywallSourceFertilizerCatalog;

  /// No description provided for @adminPaywallSourceFertilizerSchedule.
  ///
  /// In pl, this message translates to:
  /// **'Harmonogram nawożenia'**
  String get adminPaywallSourceFertilizerSchedule;

  /// No description provided for @adminPaywallSourceWaterChangeSchedule.
  ///
  /// In pl, this message translates to:
  /// **'Harmonogram podmian'**
  String get adminPaywallSourceWaterChangeSchedule;

  /// No description provided for @adminPaywallSourceProfileBanner.
  ///
  /// In pl, this message translates to:
  /// **'Profil / baner PRO'**
  String get adminPaywallSourceProfileBanner;

  /// No description provided for @adminPaywallSourceOther.
  ///
  /// In pl, this message translates to:
  /// **'Inne'**
  String get adminPaywallSourceOther;

  /// No description provided for @reviewRateAppTitle.
  ///
  /// In pl, this message translates to:
  /// **'Oceń aplikację'**
  String get reviewRateAppTitle;

  /// No description provided for @reviewRateAppSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Podziel się szczerą opinią w sklepie — każda pomaga nam ulepszać aplikację'**
  String get reviewRateAppSubtitle;

  /// No description provided for @reviewPromptsToggleTitle.
  ///
  /// In pl, this message translates to:
  /// **'Prośby o opinię'**
  String get reviewPromptsToggleTitle;

  /// No description provided for @reviewPromptsToggleSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Rzadko, po udanej akcji (najwyżej raz na 90 dni). Wyłącz, aby nie pytać ponownie.'**
  String get reviewPromptsToggleSubtitle;

  /// No description provided for @reviewStoreOpenFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się otworzyć sklepu. Spróbuj ponownie później.'**
  String get reviewStoreOpenFailed;

  /// No description provided for @reactivationReminderToggleTitle.
  ///
  /// In pl, this message translates to:
  /// **'Przypomnienie po dłuższej przerwie'**
  String get reactivationReminderToggleTitle;

  /// No description provided for @reactivationReminderToggleSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Jedno delikatne przypomnienie o opiece nad zbiornikiem po ok. 18 dniach bez zaglądania do aplikacji — najwyżej raz na 30 dni, a po 2 nieotwartych milkniemy.'**
  String get reactivationReminderToggleSubtitle;

  /// No description provided for @reactivationNotificationTitle.
  ///
  /// In pl, this message translates to:
  /// **'{tank}: czas na przegląd akwarium'**
  String reactivationNotificationTitle(String tank);

  /// No description provided for @reactivationNotificationBodyWaterChange.
  ///
  /// In pl, this message translates to:
  /// **'Od ostatniej podmiany minęło {days} dni. Sprawdź parametry wody i zaplanuj podmianę.'**
  String reactivationNotificationBodyWaterChange(int days);

  /// No description provided for @reactivationNotificationBodyGeneric.
  ///
  /// In pl, this message translates to:
  /// **'Zajrzyj do zbiornika: sprawdź parametry wody, stan roślin i termin podmiany.'**
  String get reactivationNotificationBodyGeneric;

  /// No description provided for @quickSlotFertilizingToday.
  ///
  /// In pl, this message translates to:
  /// **'Nawożenie dziś'**
  String get quickSlotFertilizingToday;

  /// No description provided for @quickSlotCalculators.
  ///
  /// In pl, this message translates to:
  /// **'Kalkulatory'**
  String get quickSlotCalculators;

  /// No description provided for @quickSlotFertilizerCatalog.
  ///
  /// In pl, this message translates to:
  /// **'Moje nawozy'**
  String get quickSlotFertilizerCatalog;

  /// No description provided for @quickSlotPhotoJournal.
  ///
  /// In pl, this message translates to:
  /// **'Dziennik zdjęć'**
  String get quickSlotPhotoJournal;

  /// No description provided for @quickSlotReminders.
  ///
  /// In pl, this message translates to:
  /// **'Przypomnienia'**
  String get quickSlotReminders;

  /// No description provided for @quickSlotVacationMode.
  ///
  /// In pl, this message translates to:
  /// **'Tryb urlopowy'**
  String get quickSlotVacationMode;

  /// No description provided for @quickSlotAquarium.
  ///
  /// In pl, this message translates to:
  /// **'Mój zbiornik'**
  String get quickSlotAquarium;

  /// No description provided for @quickSlotCustomize.
  ///
  /// In pl, this message translates to:
  /// **'Dostosuj 6. kafelek'**
  String get quickSlotCustomize;

  /// No description provided for @quickSlotSheetTitle.
  ///
  /// In pl, this message translates to:
  /// **'Szósty kafelek Szybkich akcji'**
  String get quickSlotSheetTitle;

  /// No description provided for @quickSlotSheetSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz ekran, który ma się otwierać z ostatniego kafelka.'**
  String get quickSlotSheetSubtitle;

  /// No description provided for @quickSlotFreeHint.
  ///
  /// In pl, this message translates to:
  /// **'W planie Free ostatni kafelek to bezpieczny skrót domyślny. W PRO możesz podmienić go na inny ekran.'**
  String get quickSlotFreeHint;

  /// No description provided for @quickSlotDefaultBadge.
  ///
  /// In pl, this message translates to:
  /// **'Domyślny'**
  String get quickSlotDefaultBadge;

  /// No description provided for @quickSlotProHeadline.
  ///
  /// In pl, this message translates to:
  /// **'Personalizuj Szybkie akcje z PRO'**
  String get quickSlotProHeadline;

  /// No description provided for @quickSlotSaved.
  ///
  /// In pl, this message translates to:
  /// **'Zapisano skrót: {label}'**
  String quickSlotSaved(String label);

  /// No description provided for @faqFertilizerCatalogTitle.
  ///
  /// In pl, this message translates to:
  /// **'Ile nawozów mogę zapisać w katalogu?'**
  String get faqFertilizerCatalogTitle;

  /// No description provided for @faqFertilizerCatalogAnswer.
  ///
  /// In pl, this message translates to:
  /// **'W planie Free katalog „Moje nawozy” mieści {limit} aktywne pozycje; zarchiwizowane nie wliczają się do limitu. W PRO liczba pozycji jest nieograniczona. Istniejące nawozy zawsze możesz edytować i archiwizować — także gdy masz ich więcej niż limit Free.'**
  String faqFertilizerCatalogAnswer(int limit);

  /// No description provided for @proRestoreUnavailableHint.
  ///
  /// In pl, this message translates to:
  /// **'Przywracanie zakupów działa w aplikacji zainstalowanej z Google Play lub App Store.'**
  String get proRestoreUnavailableHint;

  /// No description provided for @appVersionDetailsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Informacje techniczne'**
  String get appVersionDetailsTitle;

  /// No description provided for @appVersionDetailsHint.
  ///
  /// In pl, this message translates to:
  /// **'Pokaż szczegóły wersji'**
  String get appVersionDetailsHint;

  /// No description provided for @appVersionLabel.
  ///
  /// In pl, this message translates to:
  /// **'Wersja'**
  String get appVersionLabel;

  /// No description provided for @appBuildNumberLabel.
  ///
  /// In pl, this message translates to:
  /// **'Numer kompilacji'**
  String get appBuildNumberLabel;

  /// No description provided for @appPackageNameLabel.
  ///
  /// In pl, this message translates to:
  /// **'Identyfikator pakietu'**
  String get appPackageNameLabel;

  /// No description provided for @adminReplyReadUnknown.
  ///
  /// In pl, this message translates to:
  /// **'Brak potwierdzenia odczytu (starsze zgłoszenie)'**
  String get adminReplyReadUnknown;

  /// No description provided for @communityOpenImage.
  ///
  /// In pl, this message translates to:
  /// **'Otwórz zdjęcie na pełnym ekranie'**
  String get communityOpenImage;

  /// No description provided for @adminPromoTitle.
  ///
  /// In pl, this message translates to:
  /// **'Globalna promocja PRO'**
  String get adminPromoTitle;

  /// No description provided for @adminPromoDescription.
  ///
  /// In pl, this message translates to:
  /// **'Odblokowuje funkcje PRO wszystkim użytkownikom (obecnym i nowym) w wybranym czasie. Nie zmienia kont ani subskrypcji Google Play.'**
  String get adminPromoDescription;

  /// No description provided for @adminPromoEnabled.
  ///
  /// In pl, this message translates to:
  /// **'Włącz promocję'**
  String get adminPromoEnabled;

  /// No description provided for @adminPromoStart.
  ///
  /// In pl, this message translates to:
  /// **'Od'**
  String get adminPromoStart;

  /// No description provided for @adminPromoEnd.
  ///
  /// In pl, this message translates to:
  /// **'Do'**
  String get adminPromoEnd;

  /// No description provided for @adminPromoBannerLabel.
  ///
  /// In pl, this message translates to:
  /// **'Tekst banera (opcjonalnie)'**
  String get adminPromoBannerLabel;

  /// No description provided for @adminPromoBannerHint.
  ///
  /// In pl, this message translates to:
  /// **'np. Świąteczny prezent: masz PRO za darmo!'**
  String get adminPromoBannerHint;

  /// No description provided for @adminPromoSaved.
  ///
  /// In pl, this message translates to:
  /// **'Zapisano ustawienia promocji'**
  String get adminPromoSaved;

  /// No description provided for @adminPromoSaveError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zapisać promocji: {error}'**
  String adminPromoSaveError(String error);

  /// No description provided for @adminPromoInvalidRange.
  ///
  /// In pl, this message translates to:
  /// **'Data „Do” musi być późniejsza niż data „Od”.'**
  String get adminPromoInvalidRange;

  /// No description provided for @adminPromoStatusActive.
  ///
  /// In pl, this message translates to:
  /// **'Aktywna teraz'**
  String get adminPromoStatusActive;

  /// No description provided for @adminPromoStatusScheduled.
  ///
  /// In pl, this message translates to:
  /// **'Zaplanowana'**
  String get adminPromoStatusScheduled;

  /// No description provided for @adminPromoStatusEnded.
  ///
  /// In pl, this message translates to:
  /// **'Zakończona'**
  String get adminPromoStatusEnded;

  /// No description provided for @adminPromoStatusOff.
  ///
  /// In pl, this message translates to:
  /// **'Wyłączona'**
  String get adminPromoStatusOff;

  /// No description provided for @promoBannerDefault.
  ///
  /// In pl, this message translates to:
  /// **'Promocja: wszystkie funkcje PRO odblokowane do {date}'**
  String promoBannerDefault(String date);

  /// No description provided for @promoActiveTitle.
  ///
  /// In pl, this message translates to:
  /// **'Promocja PRO aktywna'**
  String get promoActiveTitle;

  /// No description provided for @promoActiveDescription.
  ///
  /// In pl, this message translates to:
  /// **'Funkcje PRO są odblokowane do {date}. Twoje dane i ewentualna subskrypcja pozostają bez zmian.'**
  String promoActiveDescription(String date);

  /// No description provided for @fertScheduleStartDate.
  ///
  /// In pl, this message translates to:
  /// **'Data rozpoczęcia'**
  String get fertScheduleStartDate;

  /// No description provided for @fertScheduleStartsOn.
  ///
  /// In pl, this message translates to:
  /// **'Start: {date}'**
  String fertScheduleStartsOn(String date);

  /// No description provided for @fertCalendarPlannedDose.
  ///
  /// In pl, this message translates to:
  /// **'Zaplanowane nawożenie: {dose}'**
  String fertCalendarPlannedDose(String dose);

  /// No description provided for @partnerTagRootTabs.
  ///
  /// In pl, this message translates to:
  /// **'Kapsułki pod korzenie'**
  String get partnerTagRootTabs;

  /// No description provided for @partnerTagMicroFertilizer.
  ///
  /// In pl, this message translates to:
  /// **'Nawozy mikro'**
  String get partnerTagMicroFertilizer;

  /// No description provided for @partnerTagMacroFertilizer.
  ///
  /// In pl, this message translates to:
  /// **'Nawozy makro'**
  String get partnerTagMacroFertilizer;

  /// No description provided for @partnerTagWaterTests.
  ///
  /// In pl, this message translates to:
  /// **'Testy wody'**
  String get partnerTagWaterTests;

  /// No description provided for @partnerTagAlgaeControl.
  ///
  /// In pl, this message translates to:
  /// **'Walka z glonami'**
  String get partnerTagAlgaeControl;

  /// No description provided for @partnerTagCo2Accessories.
  ///
  /// In pl, this message translates to:
  /// **'Akcesoria CO₂'**
  String get partnerTagCo2Accessories;

  /// No description provided for @partnerTagBacteriaStarter.
  ///
  /// In pl, this message translates to:
  /// **'Bakterie startowe'**
  String get partnerTagBacteriaStarter;

  /// No description provided for @partnerTagWaterConditioner.
  ///
  /// In pl, this message translates to:
  /// **'Uzdatniacze wody'**
  String get partnerTagWaterConditioner;

  /// No description provided for @partnerOffersSectionTitle.
  ///
  /// In pl, this message translates to:
  /// **'Polecane produkty'**
  String get partnerOffersSectionTitle;

  /// No description provided for @partnerOffersDisclosure.
  ///
  /// In pl, this message translates to:
  /// **'Linki partnerskie – zakupy wspierają rozwój aplikacji bez dodatkowych kosztów dla Ciebie.'**
  String get partnerOffersDisclosure;

  /// No description provided for @partnerOfferCodeCopied.
  ///
  /// In pl, this message translates to:
  /// **'Skopiowano kod {code}. Otwieram sklep…'**
  String partnerOfferCodeCopied(String code);

  /// No description provided for @partnerOfferLinkFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się otworzyć linku partnera.'**
  String get partnerOfferLinkFailed;

  /// No description provided for @partnerOfferOpenShop.
  ///
  /// In pl, this message translates to:
  /// **'Zobacz w sklepie'**
  String get partnerOfferOpenShop;

  /// No description provided for @partnerOfferProDiscountDefault.
  ///
  /// In pl, this message translates to:
  /// **'Rabat PRO'**
  String get partnerOfferProDiscountDefault;

  /// No description provided for @partnerOfferCodeLabel.
  ///
  /// In pl, this message translates to:
  /// **'Kod PRO: {code}'**
  String partnerOfferCodeLabel(String code);

  /// No description provided for @partnerOfferCopyAndOpen.
  ///
  /// In pl, this message translates to:
  /// **'Skopiuj kod i otwórz sklep'**
  String get partnerOfferCopyAndOpen;

  /// No description provided for @partnerOfferProHook.
  ///
  /// In pl, this message translates to:
  /// **'Z Akwarysta PRO dodatkowo kod rabatowy'**
  String get partnerOfferProHook;

  /// No description provided for @partnerCouponsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Kody rabatowe u partnerów'**
  String get partnerCouponsTitle;

  /// No description provided for @partnerCouponsDescriptionPro.
  ///
  /// In pl, this message translates to:
  /// **'Twoje kody rabatowe w sklepach partnerskich. Kod kopiuje się automatycznie przed otwarciem sklepu.'**
  String get partnerCouponsDescriptionPro;

  /// No description provided for @partnerCouponsDescriptionFree.
  ///
  /// In pl, this message translates to:
  /// **'W PRO odblokujesz kody rabatowe u partnerów. Linki do sklepów działają też w planie Free.'**
  String get partnerCouponsDescriptionFree;

  /// No description provided for @partnerCouponsUnlock.
  ///
  /// In pl, this message translates to:
  /// **'Odblokuj kody z PRO'**
  String get partnerCouponsUnlock;

  /// No description provided for @waterAdvisorTitle.
  ///
  /// In pl, this message translates to:
  /// **'Doradca AI parametrów wody'**
  String get waterAdvisorTitle;

  /// No description provided for @waterAdvisorEntryTitle.
  ///
  /// In pl, this message translates to:
  /// **'Przeanalizuj parametry z AI'**
  String get waterAdvisorEntryTitle;

  /// No description provided for @waterAdvisorEntrySubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Ocena ostatnich pomiarów i konkretne kroki do wykonania.'**
  String get waterAdvisorEntrySubtitle;

  /// No description provided for @waterAdvisorEntryNoData.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj pomiar wody, aby skorzystać z analizy AI.'**
  String get waterAdvisorEntryNoData;

  /// No description provided for @waterAdvisorIntro.
  ///
  /// In pl, this message translates to:
  /// **'Analiza obejmie ostatnie pomiary tego zbiornika: {count} (maks. 6).'**
  String waterAdvisorIntro(int count);

  /// No description provided for @waterAdvisorQuotaFree.
  ///
  /// In pl, this message translates to:
  /// **'Free: 1 analiza tygodniowo · PRO: bez limitu'**
  String get waterAdvisorQuotaFree;

  /// No description provided for @waterAdvisorQuotaNext.
  ///
  /// In pl, this message translates to:
  /// **'Kolejna darmowa analiza: {date}. W PRO bez limitu.'**
  String waterAdvisorQuotaNext(String date);

  /// No description provided for @waterAdvisorQuotaPro.
  ///
  /// In pl, this message translates to:
  /// **'PRO: analizy bez limitu'**
  String get waterAdvisorQuotaPro;

  /// No description provided for @waterAdvisorAnalyze.
  ///
  /// In pl, this message translates to:
  /// **'Analizuj parametry'**
  String get waterAdvisorAnalyze;

  /// No description provided for @waterAdvisorAnalyzeAgain.
  ///
  /// In pl, this message translates to:
  /// **'Analizuj ponownie'**
  String get waterAdvisorAnalyzeAgain;

  /// No description provided for @waterAdvisorLoading.
  ///
  /// In pl, this message translates to:
  /// **'Analizuję pomiary…'**
  String get waterAdvisorLoading;

  /// No description provided for @waterAdvisorNoData.
  ///
  /// In pl, this message translates to:
  /// **'Brak pomiarów do analizy. Dodaj co najmniej jeden pomiar parametrów wody.'**
  String get waterAdvisorNoData;

  /// No description provided for @waterAdvisorFairUse.
  ///
  /// In pl, this message translates to:
  /// **'Osiągnięto dzienny limit analiz. Spróbuj ponownie jutro.'**
  String get waterAdvisorFairUse;

  /// No description provided for @waterAdvisorFreeLimit.
  ///
  /// In pl, this message translates to:
  /// **'Wykorzystano darmową analizę w tym tygodniu. Z PRO analizujesz bez limitu.'**
  String get waterAdvisorFreeLimit;

  /// No description provided for @waterAdvisorFreeLimitUntil.
  ///
  /// In pl, this message translates to:
  /// **'Wykorzystano darmową analizę. Kolejna będzie dostępna {date}. Z PRO analizujesz bez limitu.'**
  String waterAdvisorFreeLimitUntil(String date);

  /// No description provided for @waterAdvisorUnlockPro.
  ///
  /// In pl, this message translates to:
  /// **'Odblokuj bez limitu z PRO'**
  String get waterAdvisorUnlockPro;

  /// No description provided for @waterAdvisorStatusOptimal.
  ///
  /// In pl, this message translates to:
  /// **'Optymalnie'**
  String get waterAdvisorStatusOptimal;

  /// No description provided for @waterAdvisorStatusAttention.
  ///
  /// In pl, this message translates to:
  /// **'Wymaga uwagi'**
  String get waterAdvisorStatusAttention;

  /// No description provided for @waterAdvisorStatusCritical.
  ///
  /// In pl, this message translates to:
  /// **'Krytycznie'**
  String get waterAdvisorStatusCritical;

  /// No description provided for @waterAdvisorFindingsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Najważniejsze obserwacje'**
  String get waterAdvisorFindingsTitle;

  /// No description provided for @waterAdvisorActionsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Zalecane kroki'**
  String get waterAdvisorActionsTitle;

  /// No description provided for @waterAdvisorDisclaimer.
  ///
  /// In pl, this message translates to:
  /// **'Analiza AI ma charakter pomocniczy i może się mylić. W razie nagłych problemów (śnięcie ryb, wysokie NO₂/NH₃) wykonaj podmianę wody i skonsultuj się ze specjalistą.'**
  String get waterAdvisorDisclaimer;

  /// No description provided for @adminPartnerOffersTab.
  ///
  /// In pl, this message translates to:
  /// **'Oferty i kody'**
  String get adminPartnerOffersTab;

  /// No description provided for @adminPartnerOffersSummary.
  ///
  /// In pl, this message translates to:
  /// **'Oferty: {total} · aktywne: {active}'**
  String adminPartnerOffersSummary(int total, int active);

  /// No description provided for @adminPartnerOffersAdd.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj ofertę'**
  String get adminPartnerOffersAdd;

  /// No description provided for @adminPartnerOffersAllLocales.
  ///
  /// In pl, this message translates to:
  /// **'Wszystkie języki'**
  String get adminPartnerOffersAllLocales;

  /// No description provided for @adminPartnerOffersEmpty.
  ///
  /// In pl, this message translates to:
  /// **'Brak ofert partnerskich dla wybranego filtra.'**
  String get adminPartnerOffersEmpty;

  /// No description provided for @adminPartnerOfferPriorityShort.
  ///
  /// In pl, this message translates to:
  /// **'priorytet {priority}'**
  String adminPartnerOfferPriorityShort(int priority);

  /// No description provided for @adminPartnerOfferEdit.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj'**
  String get adminPartnerOfferEdit;

  /// No description provided for @adminPartnerOfferDelete.
  ///
  /// In pl, this message translates to:
  /// **'Usuń'**
  String get adminPartnerOfferDelete;

  /// No description provided for @adminPartnerOfferDeleteTitle.
  ///
  /// In pl, this message translates to:
  /// **'Usunąć ofertę?'**
  String get adminPartnerOfferDeleteTitle;

  /// No description provided for @adminPartnerOfferDeleteMessage.
  ///
  /// In pl, this message translates to:
  /// **'Oferta „{title}” zniknie z aplikacji dla wszystkich użytkowników.'**
  String adminPartnerOfferDeleteMessage(String title);

  /// No description provided for @adminPartnerOfferDeleted.
  ///
  /// In pl, this message translates to:
  /// **'Usunięto ofertę.'**
  String get adminPartnerOfferDeleted;

  /// No description provided for @adminPartnerOfferSaved.
  ///
  /// In pl, this message translates to:
  /// **'Zapisano ofertę.'**
  String get adminPartnerOfferSaved;

  /// No description provided for @adminPartnerOfferSaveError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zapisać oferty: {error}'**
  String adminPartnerOfferSaveError(String error);

  /// No description provided for @adminPartnerOfferNewTitle.
  ///
  /// In pl, this message translates to:
  /// **'Nowa oferta partnerska'**
  String get adminPartnerOfferNewTitle;

  /// No description provided for @adminPartnerOfferEditTitle.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj ofertę partnerską'**
  String get adminPartnerOfferEditTitle;

  /// No description provided for @adminPartnerOfferFieldTitle.
  ///
  /// In pl, this message translates to:
  /// **'Tytuł'**
  String get adminPartnerOfferFieldTitle;

  /// No description provided for @adminPartnerOfferFieldSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Podtytuł (opcjonalnie)'**
  String get adminPartnerOfferFieldSubtitle;

  /// No description provided for @adminPartnerOfferFieldPartner.
  ///
  /// In pl, this message translates to:
  /// **'Nazwa partnera'**
  String get adminPartnerOfferFieldPartner;

  /// No description provided for @adminPartnerOfferFieldUrl.
  ///
  /// In pl, this message translates to:
  /// **'Link (https://)'**
  String get adminPartnerOfferFieldUrl;

  /// No description provided for @adminPartnerOfferFieldCta.
  ///
  /// In pl, this message translates to:
  /// **'Tekst przycisku (opcjonalnie)'**
  String get adminPartnerOfferFieldCta;

  /// No description provided for @adminPartnerOfferFieldLocale.
  ///
  /// In pl, this message translates to:
  /// **'Język oferty'**
  String get adminPartnerOfferFieldLocale;

  /// No description provided for @adminPartnerOfferFieldTags.
  ///
  /// In pl, this message translates to:
  /// **'Tagi (kiedy pokazywać ofertę)'**
  String get adminPartnerOfferFieldTags;

  /// No description provided for @adminPartnerOfferFieldCoupon.
  ///
  /// In pl, this message translates to:
  /// **'Kod rabatowy PRO (opcjonalnie)'**
  String get adminPartnerOfferFieldCoupon;

  /// No description provided for @adminPartnerOfferCouponHint.
  ///
  /// In pl, this message translates to:
  /// **'Kod zostanie zapisany wielkimi literami, bez spacji na końcach.'**
  String get adminPartnerOfferCouponHint;

  /// No description provided for @adminPartnerOfferFieldDiscount.
  ///
  /// In pl, this message translates to:
  /// **'Etykieta rabatu (np. -10%)'**
  String get adminPartnerOfferFieldDiscount;

  /// No description provided for @adminPartnerOfferFieldPriority.
  ///
  /// In pl, this message translates to:
  /// **'Priorytet'**
  String get adminPartnerOfferFieldPriority;

  /// No description provided for @adminPartnerOfferPriorityHint.
  ///
  /// In pl, this message translates to:
  /// **'Wyższy priorytet = wyżej na liście (domyślnie 10).'**
  String get adminPartnerOfferPriorityHint;

  /// No description provided for @adminPartnerOfferPriorityInvalid.
  ///
  /// In pl, this message translates to:
  /// **'Podaj liczbę całkowitą.'**
  String get adminPartnerOfferPriorityInvalid;

  /// No description provided for @adminPartnerOfferFieldActive.
  ///
  /// In pl, this message translates to:
  /// **'Aktywna'**
  String get adminPartnerOfferFieldActive;

  /// No description provided for @adminPartnerOfferRequired.
  ///
  /// In pl, this message translates to:
  /// **'Pole wymagane.'**
  String get adminPartnerOfferRequired;

  /// No description provided for @adminPartnerOfferUrlInvalid.
  ///
  /// In pl, this message translates to:
  /// **'Link musi zaczynać się od https:// i nie może zawierać spacji.'**
  String get adminPartnerOfferUrlInvalid;

  /// No description provided for @adminPartnerOfferTagsRequired.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz co najmniej jeden tag.'**
  String get adminPartnerOfferTagsRequired;

  /// No description provided for @adminPartnerOfferPreviewPro.
  ///
  /// In pl, this message translates to:
  /// **'Podgląd: użytkownik PRO'**
  String get adminPartnerOfferPreviewPro;

  /// No description provided for @adminPartnerOfferPreviewFree.
  ///
  /// In pl, this message translates to:
  /// **'Podgląd: użytkownik Free'**
  String get adminPartnerOfferPreviewFree;

  /// No description provided for @signInWithApple.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj się przez Apple'**
  String get signInWithApple;

  /// No description provided for @appleSignInFailed.
  ///
  /// In pl, this message translates to:
  /// **'Logowanie przez Apple nie powiodło się. Spróbuj ponownie.'**
  String get appleSignInFailed;

  /// No description provided for @proAutoRenewDisclosureAppStore.
  ///
  /// In pl, this message translates to:
  /// **'Plany miesięczny i roczny to subskrypcje odnawiane automatycznie w podanej cenie za każdy okres, dopóki nie wyłączysz odnawiania co najmniej 24 godziny przed końcem bieżącego okresu. Płatność zostanie pobrana z konta Apple ID po potwierdzeniu zakupu. Subskrypcją zarządzasz i anulujesz ją w Ustawieniach konta App Store. Plan dożywotni to jednorazowa płatność bez odnawiania.'**
  String get proAutoRenewDisclosureAppStore;

  /// No description provided for @proAutoRenewDisclosureGooglePlay.
  ///
  /// In pl, this message translates to:
  /// **'Plany miesięczny i roczny to subskrypcje odnawiane automatycznie w podanej cenie za każdy okres, dopóki ich nie anulujesz. Płatność zostanie pobrana z konta Google Play po potwierdzeniu zakupu. Subskrypcją zarządzasz i anulujesz ją w Google Play (Płatności i subskrypcje → Subskrypcje). Plan dożywotni to jednorazowa płatność bez odnawiania.'**
  String get proAutoRenewDisclosureGooglePlay;

  /// No description provided for @legalPrivacyPolicy.
  ///
  /// In pl, this message translates to:
  /// **'Polityka prywatności'**
  String get legalPrivacyPolicy;

  /// No description provided for @legalTermsOfUse.
  ///
  /// In pl, this message translates to:
  /// **'Regulamin (EULA)'**
  String get legalTermsOfUse;

  /// No description provided for @legalPrivacyPolicySubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Jak przetwarzamy i chronimy Twoje dane'**
  String get legalPrivacyPolicySubtitle;

  /// No description provided for @legalTermsOfUseSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Warunki korzystania z aplikacji i subskrypcji'**
  String get legalTermsOfUseSubtitle;

  /// No description provided for @legalLinkOpenFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się otworzyć linku.'**
  String get legalLinkOpenFailed;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In pl, this message translates to:
  /// **'Usuń konto'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Trwale usuń konto i wszystkie zapisane dane'**
  String get deleteAccountSubtitle;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In pl, this message translates to:
  /// **'Usunąć konto?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmBody.
  ///
  /// In pl, this message translates to:
  /// **'Twoje konto oraz wszystkie dane (zbiorniki, dziennik, nawozy, harmonogramy, skany, zdjęcia i zgłoszenia) zostaną trwale usunięte. Tej operacji nie można cofnąć.'**
  String get deleteAccountConfirmBody;

  /// No description provided for @deleteAccountSubscriptionNote.
  ///
  /// In pl, this message translates to:
  /// **'Usunięcie konta nie anuluje subskrypcji w sklepie. Jeśli masz aktywną subskrypcję PRO, anuluj ją w App Store lub Google Play.'**
  String get deleteAccountSubscriptionNote;

  /// No description provided for @deleteAccountConfirmAction.
  ///
  /// In pl, this message translates to:
  /// **'Usuń na zawsze'**
  String get deleteAccountConfirmAction;

  /// No description provided for @deleteAccountInProgress.
  ///
  /// In pl, this message translates to:
  /// **'Usuwanie konta…'**
  String get deleteAccountInProgress;

  /// No description provided for @deleteAccountSuccess.
  ///
  /// In pl, this message translates to:
  /// **'Konto zostało usunięte.'**
  String get deleteAccountSuccess;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się usunąć konta. Spróbuj ponownie później.'**
  String get deleteAccountFailed;

  /// No description provided for @faqSubscriptionAnswerAppStore.
  ///
  /// In pl, this message translates to:
  /// **'Subskrypcję PRO anulujesz lub zmienisz w Ustawieniach iPhone\'a (Twoje imię → Subskrypcje) albo w App Store. Aplikacja nie wyświetla reklam ani w planie Free, ani w PRO. Po powrocie do planu Free Twoje dane zostają: zbiorniki, nawozy, skany i wpisy nadal możesz przeglądać, edytować i archiwizować — limity dotyczą tylko dodawania nowych pozycji.'**
  String get faqSubscriptionAnswerAppStore;

  /// No description provided for @journalTypeAi.
  ///
  /// In pl, this message translates to:
  /// **'AI'**
  String get journalTypeAi;

  /// No description provided for @aiJournalAdvisorTitle.
  ///
  /// In pl, this message translates to:
  /// **'AI Doradca: {headline}'**
  String aiJournalAdvisorTitle(String headline);

  /// No description provided for @aiJournalScanTitle.
  ///
  /// In pl, this message translates to:
  /// **'Skaner AI: {headline}'**
  String aiJournalScanTitle(String headline);

  /// No description provided for @aiJournalSaved.
  ///
  /// In pl, this message translates to:
  /// **'Zapisano analizę w Dzienniku: {tank}.'**
  String aiJournalSaved(String tank);

  /// No description provided for @aiJournalSaveFailed.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zapisać analizy w Dzienniku.'**
  String get aiJournalSaveFailed;

  /// No description provided for @plantScanAutoJournal.
  ///
  /// In pl, this message translates to:
  /// **'Zapisuj analizę w Dzienniku'**
  String get plantScanAutoJournal;

  /// No description provided for @plantScanAutoJournalTank.
  ///
  /// In pl, this message translates to:
  /// **'Zbiornik: {tank}'**
  String plantScanAutoJournalTank(String tank);

  /// No description provided for @plantScanSaveToJournal.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz w Dzienniku'**
  String get plantScanSaveToJournal;

  /// No description provided for @plantScanPickTank.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz zbiornik'**
  String get plantScanPickTank;

  /// No description provided for @widgetFertTitle.
  ///
  /// In pl, this message translates to:
  /// **'Nawożenie'**
  String get widgetFertTitle;

  /// No description provided for @widgetFertDone.
  ///
  /// In pl, this message translates to:
  /// **'Wszystko podane'**
  String get widgetFertDone;

  /// No description provided for @widgetFertNone.
  ///
  /// In pl, this message translates to:
  /// **'Brak dawek na dziś'**
  String get widgetFertNone;

  /// No description provided for @widgetFertSkipped.
  ///
  /// In pl, this message translates to:
  /// **'Dziś pominięte — podmiana wody'**
  String get widgetFertSkipped;

  /// No description provided for @widgetFertNoSchedule.
  ///
  /// In pl, this message translates to:
  /// **'Brak harmonogramu nawożenia'**
  String get widgetFertNoSchedule;

  /// No description provided for @widgetFertNoTank.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj akwarium w aplikacji'**
  String get widgetFertNoTank;

  /// No description provided for @widgetFertNext.
  ///
  /// In pl, this message translates to:
  /// **'Najbliższe: {date}'**
  String widgetFertNext(String date);

  /// No description provided for @widgetFertTomorrow.
  ///
  /// In pl, this message translates to:
  /// **'jutro'**
  String get widgetFertTomorrow;

  /// No description provided for @widgetFertMore.
  ///
  /// In pl, this message translates to:
  /// **'+{count} więcej'**
  String widgetFertMore(int count);

  /// No description provided for @widgetFertConfirm.
  ///
  /// In pl, this message translates to:
  /// **'Potwierdź'**
  String get widgetFertConfirm;

  /// No description provided for @widgetFertOpen.
  ///
  /// In pl, this message translates to:
  /// **'Otwórz'**
  String get widgetFertOpen;

  /// No description provided for @widgetFertStale.
  ///
  /// In pl, this message translates to:
  /// **'Otwórz aplikację, aby odświeżyć dane'**
  String get widgetFertStale;

  /// No description provided for @shareAsImageAction.
  ///
  /// In pl, this message translates to:
  /// **'Udostępnij jako grafikę'**
  String get shareAsImageAction;

  /// No description provided for @shareCardTankKicker.
  ///
  /// In pl, this message translates to:
  /// **'Mój zbiornik'**
  String get shareCardTankKicker;

  /// No description provided for @shareCardDiagnosisKicker.
  ///
  /// In pl, this message translates to:
  /// **'Diagnoza AI'**
  String get shareCardDiagnosisKicker;

  /// No description provided for @shareCardParametersTitle.
  ///
  /// In pl, this message translates to:
  /// **'Ostatnie parametry wody'**
  String get shareCardParametersTitle;

  /// No description provided for @shareCardMeasuredAt.
  ///
  /// In pl, this message translates to:
  /// **'Pomiar: {date}'**
  String shareCardMeasuredAt(String date);

  /// No description provided for @shareCardNoParameters.
  ///
  /// In pl, this message translates to:
  /// **'Brak pomiarów wody'**
  String get shareCardNoParameters;

  /// No description provided for @shareCardStatusLabel.
  ///
  /// In pl, this message translates to:
  /// **'Status'**
  String get shareCardStatusLabel;

  /// No description provided for @shareCardStatusOk.
  ///
  /// In pl, this message translates to:
  /// **'OK'**
  String get shareCardStatusOk;

  /// No description provided for @shareCardStatusAttention.
  ///
  /// In pl, this message translates to:
  /// **'Uwaga'**
  String get shareCardStatusAttention;

  /// No description provided for @shareCardRecommendationsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Kluczowe zalecenia'**
  String get shareCardRecommendationsTitle;

  /// No description provided for @shareCardAiDisclaimer.
  ///
  /// In pl, this message translates to:
  /// **'Analiza AI ma charakter pomocniczy'**
  String get shareCardAiDisclaimer;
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
      <String>['de', 'en', 'pl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'pl':
      return AppLocalizationsPl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
