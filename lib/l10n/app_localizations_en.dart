// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Aquarist PRO';

  @override
  String get loginWelcome => 'Welcome back';

  @override
  String get createAccount => 'Create account';

  @override
  String get loginSubtitle => 'Sign in to return to your aquarium.';

  @override
  String get registerSubtitle =>
      'Start taking care of your aquarium with confidence.';

  @override
  String get email => 'Email address';

  @override
  String get emailRequired => 'Enter your email address.';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get login => 'Sign in';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get orContinueWith => 'or continue with';

  @override
  String get signedInAccount => 'Signed-in account';

  @override
  String get googleSignInConfigurationError =>
      'Google Sign-In is not configured for this app. Configure the Google OAuth clients in Firebase and provide the web client ID at build time.';

  @override
  String get googleSignInUnsupported =>
      'Google Sign-In is not available on this platform.';

  @override
  String get googleSignInFailed =>
      'Google Sign-In failed. Check your connection and try again.';

  @override
  String get googleConfigurationHint =>
      'Google login requires an enabled Google provider in Firebase Authentication, the Android signing SHA fingerprints, and a web OAuth client ID. For iOS, configure the iOS OAuth client and URL scheme.';

  @override
  String get googleDiagnosticTitle => 'Google Sign-In diagnostics';

  @override
  String get googleDiagnosticCopy => 'Copy diagnostics';

  @override
  String get googleDiagnosticCopied => 'Diagnostics copied.';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get alreadyHaveAccount => 'I already have an account';

  @override
  String get createNewAccount => 'Create a new account';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get journal => 'Journal';

  @override
  String get tools => 'Tools';

  @override
  String get profile => 'Profile';

  @override
  String get notifications => 'Notifications';

  @override
  String get settings => 'Settings';

  @override
  String get theme => 'App theme';

  @override
  String get language => 'App language';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get polish => 'Polski (PL)';

  @override
  String get english => 'English (EN)';

  @override
  String get german => 'Deutsch (DE)';

  @override
  String get activeAquarium => 'Active aquarium';

  @override
  String get addNewAquarium => 'Add new aquarium';

  @override
  String get freePlan => 'Free plan: 1 aquarium';

  @override
  String get proPlan => 'PRO plan: unlimited aquariums';

  @override
  String get aquariumManagement => 'Aquariums and stock';

  @override
  String get fauna => 'Fauna';

  @override
  String get flora => 'Flora';

  @override
  String get searchSpecies => 'Search species or variety';

  @override
  String get invalidEmail => 'The email address is invalid.';

  @override
  String get invalidCredentials => 'Invalid email or password.';

  @override
  String get userDisabled => 'This account has been disabled.';

  @override
  String get emailAlreadyInUse => 'An account with this email already exists.';

  @override
  String get networkError =>
      'No internet connection. Check your network and try again.';

  @override
  String get authError => 'There was a problem with authentication. Try again.';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters.';

  @override
  String get passwordsMustMatch => 'Passwords must match.';

  @override
  String get yourDashboard => 'Your Dashboard';

  @override
  String get dashboardSubtitle => 'Everything important for your aquarium.';

  @override
  String get appUpdateTitle => 'A new version is available';

  @override
  String get appUpdateDescription =>
      'Update Aquarist PRO to get the latest fixes and improvements.';

  @override
  String get appUpdateRequiredTitle => 'Update required';

  @override
  String get appUpdateRequiredDescription =>
      'This app version must be updated to continue safely.';

  @override
  String appUpdateVersion(String version) {
    return 'Version $version';
  }

  @override
  String appUpdateBuild(int build) {
    return 'build $build';
  }

  @override
  String get laterAction => 'Later';

  @override
  String get updateNowAction => 'Update';

  @override
  String get appUpdateDownloading =>
      'The update is downloading. You can keep using the app.';

  @override
  String get appUpdateStoreOpened =>
      'Google Play opened. Continue the update in the store.';

  @override
  String get appUpdateStoreOpenedAppStore =>
      'The App Store opened. Continue the update in the store.';

  @override
  String get appUpdateStartFailed =>
      'Could not start the update. Check Google Play and try again.';

  @override
  String get appUpdateStartFailedAppStore =>
      'Could not start the update. Check the App Store and try again.';

  @override
  String get appUpdateCheckAction => 'Check for updates';

  @override
  String get appUpdateCheckSubtitle =>
      'Verify that you are using the latest version';

  @override
  String get appUpdateLatest => 'You have the latest version of the app';

  @override
  String get appUpdateCheckFailed => 'Could not check for updates. Try again.';

  @override
  String get appUpdateUnsupported =>
      'Update checking is available on Android and iOS.';

  @override
  String get appUpdateCheckInProgress =>
      'An update check is already in progress.';

  @override
  String get helloUser => 'Hello, Slawek! 👋';

  @override
  String get noNewNotifications => 'No new notifications';

  @override
  String get aquariumStatus => 'Aquarium status';

  @override
  String get lastTest => 'Latest test';

  @override
  String get noData => 'No data';

  @override
  String get addFirstTest => 'Add your first test';

  @override
  String parametersCount(int count) {
    return '$count measured parameters';
  }

  @override
  String get waterChange => 'Water change';

  @override
  String get waterChangeLiters => 'Liters';

  @override
  String get waterChangePercent => 'Percentage';

  @override
  String waterChangeEquivalent(String liters) {
    return '≈ $liters L';
  }

  @override
  String get waterChangeSimulatorTitle => 'Water change simulator';

  @override
  String get waterChangeSimulatorDescription =>
      'Preview the exchange volume and estimated NO3 reduction before changing water.';

  @override
  String get waterChangeAmount => 'Exchange amount';

  @override
  String get waterChangeLitersToReplace => 'Water to replace';

  @override
  String get waterChangeNo3Preview => 'Estimated NO3 effect';

  @override
  String get waterChangeCurrentNo3 => 'NO3 before';

  @override
  String get waterChangeCurrentNo3Hint => 'Latest reading';

  @override
  String get waterChangeReplacementNo3 => 'NO3 in replacement water';

  @override
  String get waterChangeReplacementHint => 'Defaults to 0';

  @override
  String get waterChangeBefore => 'Before';

  @override
  String get waterChangeAfter => 'After change';

  @override
  String get waterChangeSimulatorMissingVolume =>
      'Liters cannot be calculated — complete the aquarium net volume.';

  @override
  String get waterChangeSimulatorMissingNo3 =>
      'Enter valid NO3 values to preview the estimated dilution.';

  @override
  String get waterChangeSimulatorZeroChange =>
      'Set a change above 0% to preview the concentration change.';

  @override
  String get waterChangeSimulatorRoutineAdvice =>
      'A routine change. Add the new water gradually after matching its conditions.';

  @override
  String get waterChangeSimulatorCautionAdvice =>
      'A large change — match water temperature and chemistry, then observe the livestock.';

  @override
  String get waterChangeSimulatorLargeAdvice =>
      'A very large change increases the risk of sudden parameter shifts. Consider smaller stages.';

  @override
  String get waterChangeSimulatorNotes => 'Water change note';

  @override
  String get waterChangeSaveAction => 'Save water change';

  @override
  String get waterChangeSaved =>
      'The water change was saved to the aquarium history.';

  @override
  String get waterChangeSavedLocal =>
      'Water change added. The history will sync to your account when a connection is available.';

  @override
  String waterChangeSaveFailed(String error) {
    return 'Could not save the water change: $error';
  }

  @override
  String waterChangeSimulatorSavedNote(int percent) {
    return '$percent% water change from simulator';
  }

  @override
  String get saving => 'Saving…';

  @override
  String get vacationModeTitle => 'Away / Vacation';

  @override
  String get vacationModeDescription =>
      'Prepare the aquarium and a simple caretaker guide before leaving.';

  @override
  String get vacationOpenMode => 'Prepare vacation';

  @override
  String get vacationDurationTitle => 'Time away';

  @override
  String get vacationDurationShort => '2–3 days';

  @override
  String get vacationDurationWeek => '1 week';

  @override
  String get vacationDurationLong => '2 weeks';

  @override
  String get vacationChecklistTitle => 'Before-leaving checklist';

  @override
  String vacationChecklistProgress(int done, int total) {
    return 'Completed: $done of $total';
  }

  @override
  String get vacationLongStayHint => 'Recommended for a longer absence.';

  @override
  String get vacationCheckWater =>
      'Make a gentle water change and check the parameters.';

  @override
  String get vacationCheckFilter =>
      'Check filter flow and media without washing all biological filtration.';

  @override
  String get vacationCheckHeater =>
      'Confirm the heater is working and the temperature is stable.';

  @override
  String get vacationCheckAeration =>
      'Check aeration, pump operation, and unobstructed water flow.';

  @override
  String get vacationCheckWaterLevel =>
      'Top up the water and mark the correct level for the caretaker.';

  @override
  String get vacationCheckFeed =>
      'Prepare measured portions of food and label each day.';

  @override
  String get vacationCheckEquipment =>
      'Label the timer, cables, and basic equipment with simple names.';

  @override
  String get vacationCheckLongVisit =>
      'Arrange for someone to inspect the aquarium halfway through the longer trip.';

  @override
  String get vacationCheckEmergencyContact =>
      'Leave a contact number and clear instructions for when to call.';

  @override
  String get vacationCaretakerTitle => 'Caretaker instructions';

  @override
  String get vacationCopyInstruction => 'Copy instructions';

  @override
  String get vacationShareInstruction => 'Share';

  @override
  String get vacationInstructionCopied => 'The instructions were copied.';

  @override
  String get vacationInstructionCopyFailed =>
      'Could not copy the instructions. Select and copy the text manually.';

  @override
  String vacationInstructionTitle(String name, int days) {
    return 'Care instructions — $name ($days days)';
  }

  @override
  String vacationInstructionProfile(
    String volume,
    String type,
    String temperature,
  ) {
    return 'Aquarium: $volume L, type: $type, target temperature: $temperature.';
  }

  @override
  String get vacationInstructionUnknownProfile =>
      'Volume or temperature is incomplete. Check it in the app before leaving.';

  @override
  String vacationInstructionStock(String names) {
    return 'Livestock: $names.';
  }

  @override
  String vacationInstructionBeforeLeaving(String tasks) {
    return 'Done before leaving: $tasks.';
  }

  @override
  String get vacationDoneWater => 'small water change and water test';

  @override
  String get vacationDoneFilter => 'filter check';

  @override
  String get vacationDoneHeater => 'heater and temperature check';

  @override
  String get vacationDoneAeration => 'aeration and flow check';

  @override
  String get vacationDoneWaterLevel => 'water level topped up';

  @override
  String get vacationDoneFeed => 'food portions prepared';

  @override
  String get vacationDoneEquipment => 'equipment labelled';

  @override
  String get vacationDoneLongVisit => 'mid-trip check arranged';

  @override
  String get vacationDoneEmergencyContact =>
      'contact number and emergency instructions left';

  @override
  String get vacationCaretakerDetailsTitle => 'Caretaker details';

  @override
  String get vacationPhoneLabel => 'Emergency phone number';

  @override
  String get vacationNotesLabel => 'Extra notes / feeding';

  @override
  String vacationInstructionNotes(String notes) {
    return 'Extra notes: $notes';
  }

  @override
  String get vacationInstructionDaily =>
      'Each day check that fish are breathing normally, the filter is running, and the heater indicator looks normal. Do not change settings.';

  @override
  String get vacationInstructionFeeding => 'Feeding:';

  @override
  String get vacationInstructionFeedShort =>
      'Short trip: use only one prepared portion per day. Skipping food for 1–2 days is usually safer than overfeeding.';

  @override
  String get vacationInstructionFeedWeek =>
      'One week: give only the portion marked for that day. If the fish refuse food, do not add more.';

  @override
  String get vacationInstructionFeedLong =>
      'Longer trip: feed only small measured portions. Visit or ask someone to inspect the aquarium halfway through the trip.';

  @override
  String get vacationInstructionEmergency =>
      'If the filter stops, the water is clearly cloudy, or many fish gather at the surface: do not replace all the water. Call immediately.';

  @override
  String vacationInstructionContact(String phone) {
    return 'Owner\'s emergency number: $phone';
  }

  @override
  String get invalidWaterChangeAmount =>
      'Enter a positive amount. Percentage must be no more than 100%, and liters must not exceed the tank\'s net volume.';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get freshWater => 'Water is fresh';

  @override
  String get timeForWaterChange => 'Time for a water change';

  @override
  String get recentParameters => 'Recent parameters';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get dashboardQuickMeasure => 'Measure';

  @override
  String get dashboardQuickWaterChange => 'Water change';

  @override
  String get dashboardQuickAi => 'AI scanner';

  @override
  String get dashboardFullSchedule => 'Full schedule';

  @override
  String get dashboardAllGood => 'Priorities under control';

  @override
  String get dashboardAllGoodDescription =>
      'Basic care is up to date. Continue your regular aquarium routine.';

  @override
  String get dashboardPriorityNoTest => 'Add the first measurement';

  @override
  String get dashboardPriorityNoTestDescription =>
      'Current parameters are needed to assess the aquarium condition.';

  @override
  String get dashboardReviewAction => 'Review parameters';

  @override
  String get dashboardSetupGuideTitle => 'Complete basic setup';

  @override
  String get dashboardSetupGuideSubtitle =>
      'Expand to complete a few aquarium setup steps.';

  @override
  String get openAquariumDetailsAction => 'Open aquarium details';

  @override
  String get enterWaterTest => 'Enter water test results';

  @override
  String get saveTankParameters => 'Save current tank parameters';

  @override
  String get addWaterChange => 'Add a water change';

  @override
  String get saveVolumeAndNote => 'Save volume and note';

  @override
  String get historyOfTank => 'TANK HISTORY';

  @override
  String get journalSubtitle => 'The complete history of aquarium care.';

  @override
  String get recentEntries => 'Recent entries';

  @override
  String get showOlderEntries => 'Show older entries';

  @override
  String get archivedTank => 'Archived';

  @override
  String get endDateLabel => 'End date';

  @override
  String get archivedHistoryNotice =>
      'This aquarium is archived. You are viewing its history; new measurements and water changes are disabled.';

  @override
  String archivedEndDate(String date) {
    return 'Archived · $date';
  }

  @override
  String get journalEmpty => 'The journal is still empty';

  @override
  String get addFirstWaterEntry => 'Add your first water test or water change.';

  @override
  String get toolsCenter => 'TOOLS CENTER';

  @override
  String get toolsSubtitle => 'Practical tools for every aquarist.';

  @override
  String get account => 'YOUR ACCOUNT';

  @override
  String get profileTitle => 'Profile and PRO';

  @override
  String get profileSubtitle => 'Manage your aquarium and account settings.';

  @override
  String get aquariumName => 'Name';

  @override
  String get tankDetails => '112 liters · Planted';

  @override
  String get notificationsSubtitle => 'Reminders for tests and water changes';

  @override
  String get syncData => 'Data synchronization';

  @override
  String get syncSubtitle => 'Prepared for Firebase or Supabase';

  @override
  String get syncComingSoon =>
      'Synchronization will be connected in a later stage';

  @override
  String get logOut => 'Log out';

  @override
  String get logOutSubtitle => 'End the current session on this device';

  @override
  String get cancel => 'Cancel';

  @override
  String get add => 'Add';

  @override
  String get netVolume => 'Net volume';

  @override
  String get grossVolume => 'Gross volume';

  @override
  String get setupDateLabel => 'Setup date';

  @override
  String get tankType => 'Tank type';

  @override
  String get freshwater => 'Freshwater';

  @override
  String get saltwater => 'Saltwater';

  @override
  String get brackish => 'Brackish';

  @override
  String netVolumeShort(num volume) {
    return '$volume L net';
  }

  @override
  String litersCount(num volume) {
    return '$volume liters';
  }

  @override
  String inhabitantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inhabitants',
      one: '1 inhabitant',
      zero: '0 inhabitants',
    );
    return '$_temp0';
  }

  @override
  String get save => 'Save';

  @override
  String get volume => 'Volume';

  @override
  String get note => 'Note';

  @override
  String get newActivity => 'New activity';

  @override
  String get title => 'Title';

  @override
  String get activityType => 'Activity type';

  @override
  String get waterReplaced => 'Water replaced';

  @override
  String get liters => 'liters';

  @override
  String get diagnosisSaved => 'Diagnosis saved to the journal';

  @override
  String get saveToJournal => 'Save to Journal';

  @override
  String get tanksAndStock => 'Aquariums and stock';

  @override
  String get tanksAndStockDescription =>
      'Switch tanks and manage fauna and flora.';

  @override
  String get openManagement => 'Open management';

  @override
  String get waterTests => 'Water tests';

  @override
  String get waterTestsDescription =>
      'Record pH, NO3, PO4, Fe, KH, GH and temperature.';

  @override
  String get openTests => 'Open tests';

  @override
  String get knowledgeBase => 'Knowledge base and Atlas';

  @override
  String get knowledgeBaseDescription =>
      'Learn about fish, plants and algae control.';

  @override
  String get openAtlas => 'Open Atlas';

  @override
  String get fertilizerCalculator => 'Fertilizer calculator';

  @override
  String get fertilizerDescription =>
      'Calculate daily and weekly doses for your tank.';

  @override
  String get openCalculator => 'Open calculator';

  @override
  String get calculatorsTitle => 'Aquarium calculators';

  @override
  String get volumeTab => 'Volume';

  @override
  String get co2Tab => 'CO2';

  @override
  String get fertilizersTab => 'Fertilizers';

  @override
  String get biologicalProductsTab => 'Bacteria / biological products';

  @override
  String get biologicalProductsDescription =>
      'Log a starter bacteria culture, biological supplement, or filtration aid.';

  @override
  String get biologicalEntryDefaultTitle => 'Bacteria supplementation';

  @override
  String get biologicalEntryAdded =>
      'The biological product was saved to the journal.';

  @override
  String get biologicalProductLabel => 'Biological product name';

  @override
  String get biologicalDoseLabel => 'Dose';

  @override
  String get biologicalUnitLabel => 'Unit';

  @override
  String get biologicalProductRequired => 'Enter the biological product name.';

  @override
  String get waterTreatmentTab => 'Conditioners / water treatments';

  @override
  String get waterTreatmentDescription =>
      'Log a conditioner, water stabilizer, or chlorine neutralizer.';

  @override
  String get waterTreatmentDefaultTitle => 'Water treatment';

  @override
  String get waterTreatmentAdded =>
      'The water treatment was saved to the journal.';

  @override
  String get waterTreatmentProductLabel => 'Water treatment name';

  @override
  String get waterTreatmentProductRequired => 'Enter the water treatment name.';

  @override
  String get addAnotherPreparation => 'Add another product';

  @override
  String preparationNumber(int number) {
    return 'Product $number';
  }

  @override
  String get preparationProductLabel => 'Product name';

  @override
  String get usedPreparations => 'Products used';

  @override
  String get chlorineParameterLabel => 'Chlorine';

  @override
  String get chlorineNonDetectableTarget =>
      'Chlorine in aquarium replacement water should be non-detectable.';

  @override
  String dashboardWaterFreshness(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Last water change: $days days ago',
      one: 'Last water change: 1 day ago',
      zero: 'Last water change: today',
    );
    return '$_temp0';
  }

  @override
  String get dashboardWaterStatusFresh => 'Water is fresh';

  @override
  String get dashboardWaterStatusFreshDescription =>
      'A water change is not needed right now.';

  @override
  String get dashboardWaterStatusApproaching => 'Water change approaching';

  @override
  String get dashboardWaterStatusApproachingDescription =>
      'Prepare the next water change.';

  @override
  String get dashboardWaterStatusApproachingTomorrow =>
      'The next change is due tomorrow.';

  @override
  String dashboardWaterStatusApproachingDays(int days) {
    return 'The next change is due in about $days days.';
  }

  @override
  String get dashboardWaterStatusDue => 'Water change recommended';

  @override
  String dashboardWaterStatusDueDescription(int days) {
    return 'It has been $days days since the last change. Plan it soon.';
  }

  @override
  String get dashboardWaterStatusMissing =>
      'No water change has been recorded. Add the last date or perform a change.';

  @override
  String get dashboardWaterStatusOverdue => 'Water change overdue';

  @override
  String dashboardWaterStatusOverdueDescription(int days) {
    return 'It has been $days days since the last change. Check the parameters and refresh the water.';
  }

  @override
  String get dashboardWeekTasks => 'Next 7 days';

  @override
  String get quickPreparations => 'Products';

  @override
  String get volumeCalculator => 'Tank volume';

  @override
  String get volumeCalculatorSubtitle =>
      'Compare gross capacity with the actual water volume.';

  @override
  String get length => 'Length';

  @override
  String get width => 'Width';

  @override
  String get height => 'Height';

  @override
  String get glassThickness => 'Glass thickness';

  @override
  String get substrateThickness => 'Substrate thickness';

  @override
  String get decorationsAndEquipment => 'Decorations and equipment';

  @override
  String get saveNetDefault => 'Save net volume as default';

  @override
  String get co2Calculator => 'CO2 calculator';

  @override
  String get co2CalculatorSubtitle =>
      'Choose pH and KH to check dissolved CO2 concentration.';

  @override
  String get fertilizerCalculatorTitle => 'Fertilizer dosing';

  @override
  String get fertilizerCalculatorSubtitle =>
      'Check how much nutrient each milliliter of solution adds.';

  @override
  String get netCapacity => 'Net capacity';

  @override
  String get solutionCapacity => 'Solution capacity';

  @override
  String get saltAmount => 'Added salt';

  @override
  String get baseSalt => 'Base salt';

  @override
  String get weeklyTarget => 'Weekly target';

  @override
  String freshWaterLastChange(int count) {
    return 'Water is fresh. The last change was $count days ago.';
  }

  @override
  String get scheduleNextChange => 'Time to schedule the next water change.';

  @override
  String get noSavedMeasurements => 'No saved measurements';

  @override
  String get addFirstTestTrack =>
      'Add your first test to track water condition.';

  @override
  String get addFirstMeasurement => 'Add first measurement';

  @override
  String get actualWaterVolume => 'Actual water volume';

  @override
  String get netWater => 'Net water';

  @override
  String get substrate => 'Substrate';

  @override
  String grossVolumeValue(String value) {
    return 'Gross: $value l';
  }

  @override
  String get rocksWood => 'Rocks / wood';

  @override
  String get glass => 'Glass';

  @override
  String estimatedTotalWeight(String value) {
    return 'Estimated total weight: $value kg';
  }

  @override
  String get co2Low => 'Low CO2 - weak plant growth';

  @override
  String get co2Optimal => 'Optimal level - safe for fish';

  @override
  String get co2High => 'High CO2 - risk of oxygen depletion';

  @override
  String get co2Deficit => 'deficit';

  @override
  String get co2Optimum => 'optimal';

  @override
  String get co2Risk => 'risk';

  @override
  String get proActive => 'Aquarist PRO (Active)';

  @override
  String get proName => 'Aquarist PRO';

  @override
  String get allPremiumUnlocked => 'All premium features are unlocked';

  @override
  String get unlockPremium => 'Unlock AI, charts and unlimited aquariums.';

  @override
  String get proPlanUnlimitedAquariums => 'PRO plan: unlimited aquariums';

  @override
  String get knowledgeBaseTitle => 'Knowledge base and Atlas';

  @override
  String get knowledgeBaseDesc => 'Learn about fish, plants and algae control.';

  @override
  String get fertilizerCalcTitle => 'Fertilizer calculator';

  @override
  String get fertilizerCalcDesc =>
      'Calculate daily and weekly doses for your tank.';

  @override
  String get aquaristProActive => 'Aquarist PRO (Active)';

  @override
  String get allFeaturesUnlocked => 'All premium features are unlocked';

  @override
  String get navTools => 'Tools';

  @override
  String get navJournal => 'Journal';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navProfile => 'Profile';

  @override
  String get tabTimeline => 'Timeline';

  @override
  String get tabCalendar => 'Calendar';

  @override
  String get forToday => 'For today';

  @override
  String get selectedDay => 'Selected day';

  @override
  String get aiScannerTitle => 'AI fish and plant scanner';

  @override
  String get aiScannerDesc =>
      'Identify a species from a photo and learn its needs.';

  @override
  String get tryPro => 'Subscribe';

  @override
  String get algaeAssistantTitle => 'Algae assistant';

  @override
  String get algaeAssistantDesc =>
      'Diagnose the problem and get an action plan.';

  @override
  String get startDiagnosis => 'Start diagnosis';

  @override
  String get timeline => 'Timeline';

  @override
  String get calendar => 'Calendar';

  @override
  String get allEntries => 'All';

  @override
  String get noEntriesForFilter => 'No entries for selected filter.';

  @override
  String get searchAtlas => 'Search the Atlas';

  @override
  String get knowledgeForStableTank => 'Knowledge for a stable tank';

  @override
  String get proPaywallTitle => 'Unlock Full Potential with Aquarist PRO';

  @override
  String get proPaywallSubtitle =>
      'Peace of mind in aquarium care with features for demanding tanks.';

  @override
  String get featureUnlimitedCharts => 'Unlimited charts and parameter history';

  @override
  String get featureFertilizerCalc => 'Fertilizer calculator and salt recipes';

  @override
  String get featureReminders => 'SMS and Push notifications';

  @override
  String get featureExportPdf => 'Export reports to PDF';

  @override
  String get trial7Days => 'Try PRO free for 7 days';

  @override
  String get maybeLater => 'Maybe later';

  @override
  String get algaeQuestion => 'What do you see in the aquarium?';

  @override
  String get algaeBba => 'BBA / Black Brush';

  @override
  String get algaeGreen => 'Green algae';

  @override
  String get algaeCyanobacteria => 'Blue-green algae / Cyanobacteria';

  @override
  String get algaeDiatoms => 'Diatoms';

  @override
  String get algaeDust => 'Dust on glass';

  @override
  String get algaeThread => 'Thread algae';

  @override
  String get addAlgaePhotoOptional => 'Add algae photo (optional)';

  @override
  String get recentWaterParams => 'Recent water parameters';

  @override
  String get paramsLoadedInfo =>
      'Values loaded from the latest test. You can correct them before analysis.';

  @override
  String get tankConditions => 'Tank conditions';

  @override
  String get lightHours => 'Light';

  @override
  String get substrateType => 'Substrate';

  @override
  String get gravelSand => 'Gravel / Sand';

  @override
  String get saveMeasurement => 'Save measurement';

  @override
  String get journalTitle => 'Aquarist Journal';

  @override
  String get filterWaterChange => 'Water change';

  @override
  String get filterFilter => 'Filter';

  @override
  String get filterTrimming => 'Trimming';

  @override
  String get filterMeds => 'Medication';

  @override
  String get filterCleaning => 'Cleaning';

  @override
  String get upcomingTasks => 'Upcoming tasks';

  @override
  String get noTasksForDay => 'No tasks for this day.';

  @override
  String get tanksAndStockTitle => 'Aquariums & Stock';

  @override
  String get aquariumManagementActions => 'More aquarium tools';

  @override
  String get activeAquariumBadge => 'ACTIVE';

  @override
  String get editAquariumAction => 'Edit aquarium';

  @override
  String get volumePerAnimal => 'Liters / animal';

  @override
  String get addTank => 'Add aquarium';

  @override
  String get addNewTank => 'Add new aquarium';

  @override
  String get speciesCount => 'Species';

  @override
  String get itemCount => 'Pcs';

  @override
  String get searchSpeciesOrVar => 'Search species or variety';

  @override
  String get noEntriesInCategory => 'No entries in this category.';

  @override
  String get idealForYourTank => 'Ideal for your tank';

  @override
  String get co2Dosing => 'CO2 Dosing';

  @override
  String get includeCo2InDiagnosis => 'Include CO2 system in diagnosis';

  @override
  String get diagnoseProblem => 'Diagnose problem';

  @override
  String get waterTestTitle => 'Water Test';

  @override
  String get waterParameters => 'Water parameters';

  @override
  String get waterTestInfo =>
      'Leave unmeasured tests blank. Enter at least one value; the measurement is saved with the current date and time.';

  @override
  String get waterParameterConfigTitle => 'Water measurement parameters';

  @override
  String get waterParameterConfigDescription =>
      'Choose what you use. Disabled parameters will not appear in forms, on the Dashboard, or in condition assessments.';

  @override
  String get waterParameterConfigDefault => 'Full set (default)';

  @override
  String waterParameterConfigCount(int count) {
    return 'Active parameters: $count';
  }

  @override
  String get waterPresetBasic => 'Basic';

  @override
  String get waterPresetFull => 'Full';

  @override
  String get waterPresetNone => 'No tests';

  @override
  String get waterTestsDisabledHint =>
      'Water tests are disabled for this aquarium. The Dashboard remains focused on changes, tasks, and products.';

  @override
  String get waterAtLeastOneParameter => 'Enter at least one water parameter.';

  @override
  String get waterTestDeleteTitle => 'Delete water test?';

  @override
  String get waterTestDeletePrompt =>
      'This water test and its history entry will be permanently deleted.';

  @override
  String get waterTestDeletedMessage => 'Water test deleted.';

  @override
  String get waterTestDeleteFailed =>
      'Could not delete the water test. Please try again.';

  @override
  String get dailyDose => 'Daily dose';

  @override
  String get weeklyDose => 'Weekly dose';

  @override
  String get addFishOrPlantPhoto => 'Add fish or plant photo';

  @override
  String get tapToSelectCameraOrGallery => 'Tap to select Camera or Gallery';

  @override
  String get runRecognition => 'Run recognition';

  @override
  String get smartDiagnosis => 'Smart Diagnosis';

  @override
  String get smartDiagnosisSubtitle =>
      'Enter current parameters to generate an action plan.';

  @override
  String get currentPh => 'Current pH';

  @override
  String get previousPh => 'pH from previous measurement';

  @override
  String get lightingTime => 'Lighting duration';

  @override
  String get runProDiagnosis => 'Run PRO Diagnosis';

  @override
  String get temperature => 'Temperature';

  @override
  String get changeAquariumTooltip => 'Change aquarium';

  @override
  String get notificationSettings => 'Notification Settings';

  @override
  String get promoNotificationsToggleTitle => 'News and promotions';

  @override
  String get promoNotificationsToggleSubtitle =>
      'I agree to receive push notifications about news, offers and promotions. You can withdraw consent at any time with this switch.';

  @override
  String get notificationDiagnosticsTitle => 'Notification diagnostics';

  @override
  String get refreshNotificationDiagnostics => 'Refresh diagnostics';

  @override
  String get notificationPermissionStatus => 'System notifications';

  @override
  String get exactAlarmPermissionStatus => 'Exact alarms';

  @override
  String get deviceTimezone => 'Device timezone';

  @override
  String get pendingNotificationsCount => 'Scheduled notifications';

  @override
  String get enableNotifications => 'Allow notifications';

  @override
  String get openSystemNotificationSettings => 'System settings';

  @override
  String get enableExactAlarms => 'Enable exact alarms';

  @override
  String get sendTestNotification => 'Send test';

  @override
  String get notificationPermissionDenied =>
      'Notification permission is disabled. Enable it in system settings.';

  @override
  String get notificationPermissionGranted =>
      'Notification permission was granted.';

  @override
  String get exactAlarmPermissionDenied =>
      'Exact alarms are still disabled. Notifications may be delayed.';

  @override
  String get notificationTestScheduled =>
      'The test notification was scheduled for a few seconds from now.';

  @override
  String notificationRemindersRestored(int count) {
    return 'Restored $count notifications.';
  }

  @override
  String get notificationRemindersRestoreFailed =>
      'Not all scheduled notifications could be restored.';

  @override
  String get notificationSettingsOpenFailed =>
      'Could not open system settings.';

  @override
  String get diagnosticActive => 'Enabled';

  @override
  String get diagnosticInactive => 'Disabled';

  @override
  String get taskReminders => 'Task reminders';

  @override
  String get taskRemindersSubtitle =>
      'Water changes, filter maintenance, and care';

  @override
  String get waterTestReminders => 'Water test reminders';

  @override
  String get waterTestRemindersSubtitle => 'Reminders for regular testing';

  @override
  String get weeklySummary => 'Weekly summary';

  @override
  String get weeklySummarySubtitle => 'Key changes and highlights in your tank';

  @override
  String get proNotificationsNote =>
      'PRO notifications are active for this device.';

  @override
  String get atlasSearchPlaceholder => 'e.g., neon, anubias, green algae';

  @override
  String get proNotificationsRequired =>
      'Recurring schedules and care reminders marked PRO require an active PRO plan. News and promotion notifications are also available on the Free plan.';

  @override
  String get setProfileName => 'Set profile name';

  @override
  String get geminiApiKeyLabel => 'Gemini API Key';

  @override
  String get aiScannerConfig => 'AI Photo Scanner configuration';

  @override
  String get cloudBackupSyncTitle => 'Cloud backup & sync';

  @override
  String get cloudBackupSyncSubtitle => 'Automatic cloud save and backup';

  @override
  String get photoJournalTitle => 'Photo Journal';

  @override
  String get addFirstPhotoOfAquarium => 'Add the first photo of your aquarium.';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get aquariumLivestockTitle => 'Aquarium Livestock';

  @override
  String compatibilityPercent(int score) {
    return '$score% Compatibility';
  }

  @override
  String get livestockWithinRange => 'Livestock is within verified parameters.';

  @override
  String get noSpeciesAddedOpenAtlas =>
      'No species added. Open atlas to add livestock.';

  @override
  String get addSpecies => 'Add species';

  @override
  String get addSpeciesToStock => 'Add species to livestock';

  @override
  String get newReminder => 'New Reminder';

  @override
  String get taskName => 'Task name';

  @override
  String get reminderTaskPreset => 'Task type';

  @override
  String get reminderCustomNameRequired => 'Enter a name for the custom task.';

  @override
  String get reminderInvalidInterval =>
      'Enter a whole-number repeat interval greater than zero.';

  @override
  String get dueDate => 'Due date';

  @override
  String get repeatCyclically => 'Repeat cyclically';

  @override
  String get autoScheduleNextDate => 'Automatically schedule next date';

  @override
  String get proBenefitUnlimitedAquariums => 'Unlimited aquariums';

  @override
  String get proBenefitAiScannerDiagnostics => 'AI scanner and diagnostics';

  @override
  String get proBenefitFullPhotoHistory => 'Full photo history';

  @override
  String get proBenefitNoAds => 'No ads';

  @override
  String get unlockProHeadline => 'Unlock Aquarist PRO';

  @override
  String get experienceMode => 'App experience';

  @override
  String get experienceModeSubtitle =>
      'Switch the view any time. Aquarium data and settings stay unchanged.';

  @override
  String get beginnerMode => 'Beginner';

  @override
  String get advancedMode => 'Advanced';

  @override
  String get beginnerModeDescription =>
      'Essential guidance, a simple water overview, and fewer fields. Full options are one switch away.';

  @override
  String get advancedModeDescription =>
      'All parameters (KH, GH, Fe, chlorine), trend charts and detailed diagnostics.';

  @override
  String get beginnerModeGuidance =>
      'Shows step-by-step basics, a shorter parameter list, and guidance during initial setup.';

  @override
  String get advancedModeGuidance => 'Plus calculators and the full toolset.';

  @override
  String get experienceModeIncludes => 'This mode includes';

  @override
  String get modeOnboardingTitle => 'How would you like to use the app?';

  @override
  String get modeOnboardingDescription =>
      'Choose the view that fits you. This does not limit your data or PRO features — you can change modes with one click.';

  @override
  String get modeChangeAnytimeHint =>
      'Change it later in Profile → App experience.';

  @override
  String get modeOnboardingContinue => 'Continue';

  @override
  String get beginnerModeActiveTitle => 'Beginner mode is active';

  @override
  String get beginnerModeActiveDescription =>
      'We show a simplified form and the most important information. Full parameters, charts, and analysis are available by switching modes.';

  @override
  String get switchToAdvancedMode => 'Switch to Advanced';

  @override
  String get experienceModeChanged => 'App experience mode changed.';

  @override
  String get experienceModeSaveFailed =>
      'Could not save the app experience mode.';

  @override
  String get templatesTitle => 'Templates & Routines';

  @override
  String get templatesSubtitle =>
      'Ready-made plans for starting and maintaining a stable aquarium.';

  @override
  String get templatesOpen => 'View schedule';

  @override
  String templatesStepsCount(int count) {
    return '$count steps';
  }

  @override
  String get routineScheduleTitle => 'Step-by-step schedule';

  @override
  String routineProgress(int done, int total) {
    return '$done of $total completed';
  }

  @override
  String get routineDayToday => 'Today';

  @override
  String routineDayNumber(int day) {
    return 'Day $day';
  }

  @override
  String get routineCompleted => 'Completed';

  @override
  String taskCompletionRecurring(String date) {
    return 'Completed · next due: $date';
  }

  @override
  String get taskCompletedOneTime => 'Task completed.';

  @override
  String taskCompletedNext(String date) {
    return 'Task completed. Next due: $date.';
  }

  @override
  String get routineAddAll => 'Add the full plan to Journal and reminders';

  @override
  String get routineAddStepReminder => 'Add reminder';

  @override
  String get routineAddStepJournal => 'Save to Journal';

  @override
  String get routineAddedAll => 'The plan was added to Journal and reminders.';

  @override
  String get routineAddedReminder => 'Reminder added.';

  @override
  String get routineAddedJournal => 'The entry was saved to Journal.';

  @override
  String get routineAddError => 'Could not add the plan. Try again.';

  @override
  String get routineProgressSaveError => 'Could not save routine progress.';

  @override
  String get routineNoAquarium =>
      'Select or add an aquarium before assigning a plan.';

  @override
  String get routineNitrogenTitle => 'New aquarium — nitrogen cycle';

  @override
  String get routineNitrogenDescription =>
      'A controlled plan for starting biological filtration and tracking ammonia, nitrite, and nitrate before adding sensitive livestock.';

  @override
  String get routineNitrogenDuration => '3–4 weeks';

  @override
  String get routineNitrogenStep1Title => 'Prepare tank and substrate';

  @override
  String get routineNitrogenStep1Description =>
      'Set up the tank, rinse substrate without detergents, and install the filter and heater. Use a safe temperature for the planned livestock.';

  @override
  String get routineNitrogenStep2Title => 'Start filtration and circulation';

  @override
  String get routineNitrogenStep2Description =>
      'Fill with conditioned water, start the filter, and check flow. Record the temperature and capacity.';

  @override
  String get routineNitrogenStep3Title =>
      'Introduce a controlled nitrogen source';

  @override
  String get routineNitrogenStep3Description =>
      'Follow the chosen ammonia-source or starter-product instructions. Never add fish solely to accelerate cycling.';

  @override
  String get routineNitrogenStep4Title => 'Monitor cycle peaks';

  @override
  String get routineNitrogenStep4Description =>
      'Record ammonia, nitrite, and nitrate regularly. Avoid changing all parameters abruptly at once.';

  @override
  String get routineNitrogenStep5Title => 'Confirm biological stability';

  @override
  String get routineNitrogenStep5Description =>
      'Add livestock only after stable, safe results and sustained filtration. Introduce species in small groups.';

  @override
  String get routineWeeklyTitle => 'Weekly routine — stable tank';

  @override
  String get routineWeeklyDescription =>
      'A light plan for checks, water changes, and care that helps reveal changes before they become a problem.';

  @override
  String get routineWeeklyDuration => '7 days · repeatable';

  @override
  String get routineWeeklyStep1Title => 'Inspect the aquarium';

  @override
  String get routineWeeklyStep1Description =>
      'Check livestock behavior, plants, temperature, water level, odors, and equipment operation.';

  @override
  String get routineWeeklyStep2Title => 'Record a water test';

  @override
  String get routineWeeklyStep2Description =>
      'Measure the parameters most important to this tank and compare them with the previous week.';

  @override
  String get routineWeeklyStep3Title => 'Perform the planned water change';

  @override
  String get routineWeeklyStep3Description =>
      'Use a moderate water change suited to the livestock and test results. Condition replacement water.';

  @override
  String get routineWeeklyStep4Title => 'Check filter and plants';

  @override
  String get routineWeeklyStep4Description =>
      'Assess flow, carefully remove visible debris, and trim leaves that need care. Never clean all media at once.';

  @override
  String get routineWeeklyStep5Title => 'Review the week';

  @override
  String get routineWeeklyStep5Description =>
      'Add a short journal entry describing what changed, how plants and animals reacted, and next week\'s plan.';

  @override
  String get routineRestartTitle => 'Tank restart — biological recovery';

  @override
  String get routineRestartDescription =>
      'A safer plan after an outage, long break, or deep cleaning when biological filtration may have weakened.';

  @override
  String get routineRestartDuration => '7–14 days';

  @override
  String get routineRestartStep1Title => 'Assess the tank after the event';

  @override
  String get routineRestartStep1Description =>
      'Measure temperature, ammonia, and nitrite. Reduce feeding if results indicate a problem, and add no new livestock.';

  @override
  String get routineRestartStep2Title => 'Protect biological media';

  @override
  String get routineRestartStep2Description =>
      'Keep viable biological media in oxygenated aquarium water. Do not rinse it with chlorinated water or let it dry.';

  @override
  String get routineRestartStep3Title => 'Restore conditioning and flow';

  @override
  String get routineRestartStep3Description =>
      'Start a working filter, condition replacement water, and perform controlled changes based on measurements.';

  @override
  String get routineRestartStep4Title => 'Test daily for a short period';

  @override
  String get routineRestartStep4Description =>
      'Monitor ammonia and nitrite more often during the first days and record results to spot the trend.';

  @override
  String get routineRestartStep5Title => 'Return to the stable routine';

  @override
  String get routineRestartStep5Description =>
      'Once results stabilize, gradually restore normal feeding and the weekly schedule while watching livestock.';

  @override
  String additionalWaterAlerts(int count) {
    return '+ $count other parameters out of range';
  }

  @override
  String get waterParameterDetails => 'Parameter details';

  @override
  String get measuredValue => 'Measured value';

  @override
  String get recommendedRange => 'Recommended range';

  @override
  String get assessmentStatus => 'Assessment';

  @override
  String get parameterAdvice => 'How to correct it';

  @override
  String get parameterTooLow => 'Too low';

  @override
  String get parameterTooHigh => 'High';

  @override
  String get parameterCritical => 'Critical';

  @override
  String get noUniversalRange => 'No universal target range';

  @override
  String get communityTitle => 'Gallery & Tips';

  @override
  String get communityDescription =>
      'Share tanks, ask questions, and help other aquarists.';

  @override
  String get communityOpen => 'Open gallery';

  @override
  String get communityAll => 'All';

  @override
  String get communityAquariums => 'Aquariums';

  @override
  String get communityTips => 'Tips';

  @override
  String get communityAquarium => 'Aquarium showcase';

  @override
  String get communityQuestion => 'Question';

  @override
  String get communityPublish => 'Publish';

  @override
  String get communityPublished => 'Post published.';

  @override
  String get communityLoadError => 'Could not load community content.';

  @override
  String get communityEmpty =>
      'No posts yet. Share the first tank or ask a question.';

  @override
  String get communityShareAquarium => 'Share in gallery';

  @override
  String get communityAddPhoto => 'Add photo';

  @override
  String get communityChangePhoto => 'Change photo';

  @override
  String get communityAiHint => 'Initial tip';

  @override
  String communityAnswersCount(int count) {
    return 'Answers: $count';
  }

  @override
  String get communityWriteAnswer => 'Write an answer';

  @override
  String get communityReportContent => 'Report content';

  @override
  String get communityHideUser => 'Hide user';

  @override
  String get communityReportReason => 'Reason for report';

  @override
  String get communityReportSpam => 'Spam or advertising';

  @override
  String get communityReportHarmful => 'Harmful or abusive content';

  @override
  String get communityReportOther => 'Other reason';

  @override
  String get communityReportSent => 'Report submitted.';

  @override
  String get viewAllWaterAlerts => 'All out-of-range parameters';

  @override
  String get faqModesTitle =>
      'What is the difference between Beginner and Advanced?';

  @override
  String get faqModesAnswer =>
      'Beginner reduces fields and shows key guidance. Advanced adds all parameters, charts, trends, and analysis. Change it any time in Profile → App experience without losing data.';

  @override
  String get beginnerGuideTitle => 'Get started step by step';

  @override
  String get beginnerGuideIntro =>
      'You don\'t need to know every parameter. Start with these four basics.';

  @override
  String get beginnerStepDimensions => 'Tank size and volume';

  @override
  String get beginnerStepDimensionsDescription =>
      'Measure the tank\'s length, width, and height. Note how much water you actually add.';

  @override
  String get beginnerStepWater => 'Tap water';

  @override
  String get beginnerStepWaterDescription =>
      'Test and condition tap water according to the product instructions before adding animals.';

  @override
  String get beginnerStepLighting => 'Lighting';

  @override
  String get beginnerStepLightingDescription =>
      'Start with a moderate lighting period and adjust gradually while watching plants and algae.';

  @override
  String get beginnerStepPlants => 'Easy plants';

  @override
  String get beginnerStepPlantsDescription =>
      'Choose undemanding plants such as Anubias, Cryptocoryne, or hornwort.';

  @override
  String maintenanceTaskDeleteConfirm(String title) {
    return 'Are you sure you want to delete the task “$title”?';
  }

  @override
  String get beginnerNextStep => 'Next step';

  @override
  String get beginnerPreviousStep => 'Previous step';

  @override
  String get beginnerFinishGuide => 'Finish guide';

  @override
  String get beginnerGuideSaveFailed =>
      'Couldn\'t save guide completion. Please try again.';

  @override
  String get beginnerDimensionsAction => 'Open tank';

  @override
  String get beginnerLightingAction => 'See lighting tips';

  @override
  String get editAquariumTitle => 'Edit aquarium';

  @override
  String get hoursPerDayShort => 'h/day';

  @override
  String get beginnerWaterStatusNoData =>
      'Add your first test to check the water.';

  @override
  String get beginnerWaterStatusGood =>
      'The latest test does not indicate an urgent issue.';

  @override
  String get beginnerWaterStatusNeedsAttention =>
      'Review the latest test and make any recommended changes gradually.';

  @override
  String get beginnerTestSaved => 'Test saved.';

  @override
  String get beginnerWaterMeasurementsHint =>
      'Enter only readings you have measured. You can leave the other fields blank.';

  @override
  String get beginnerDimensionHint =>
      'Enter the tank\'s internal dimensions in centimetres. We\'ll estimate its capacity for you.';

  @override
  String get tankLength => 'Length';

  @override
  String get tankWidth => 'Width';

  @override
  String get tankHeight => 'Height';

  @override
  String beginnerCalculatedCapacity(String liters) {
    return 'Approximate gross capacity: $liters L';
  }

  @override
  String get invalidTankDimensions => 'Dimensions must be positive numbers.';

  @override
  String get invalidNetVolume =>
      'Enter a valid positive amount of water in the tank.';

  @override
  String get beginnerNetVolumeHint =>
      'Enter an estimate of the water in the tank. You don\'t need to calculate gross capacity.';

  @override
  String get monthlyPlan => 'Monthly';

  @override
  String get monthlyPlanDescription =>
      'Billed monthly. Cancel from your app store.';

  @override
  String get yearlyPlan => 'Yearly';

  @override
  String get yearlyPlanDescription =>
      'One yearly payment with a lower monthly cost.';

  @override
  String get lifetimePlan => 'Lifetime';

  @override
  String get lifetimePlanDescription =>
      'One-time purchase with no subscription renewal.';

  @override
  String get lifetimeBadge => 'One-time';

  @override
  String get buyLifetime => 'Buy lifetime';

  @override
  String get mostPopularBadge => 'Most popular';

  @override
  String get activatingEllipsis => 'Processing…';

  @override
  String get proActivatedMessage => 'Your Aquarist PRO subscription is active.';

  @override
  String proActivationFailed(String error) {
    return 'Failed to activate PRO: $error';
  }

  @override
  String get speciesAtlasTitle => 'Species Atlas';

  @override
  String get searchSpeciesLabel => 'Search species';

  @override
  String get filterAll => 'All';

  @override
  String get filterFish => 'Fish';

  @override
  String get filterPlants => 'Plants';

  @override
  String get filterInvertebrates => 'Invertebrates';

  @override
  String get noSpeciesFound => 'No species found.';

  @override
  String noSpeciesFoundFor(String query) {
    return 'No species matched “$query”. Try a shorter common name, scientific name, or clear the filter.';
  }

  @override
  String noLivestockSearchResults(String query) {
    return 'No livestock matches “$query”.';
  }

  @override
  String get clearSpeciesFilter => 'Clear filter';

  @override
  String get speciesGroupCatfish => 'Corydoras and catfish';

  @override
  String get speciesGroupSchooling => 'Schooling fish';

  @override
  String get speciesGroupCichlids => 'Cichlids';

  @override
  String get speciesGroupLabyrinth => 'Labyrinth and livebearers';

  @override
  String get careNotesLabel => 'Care notes';

  @override
  String minTankVolumeLabel(int value) {
    return 'Minimum tank: $value L';
  }

  @override
  String temperatureRangeLabel(num min, num max) {
    return 'Temperature: $min–$max°C';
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
    return 'Difficulty: $value';
  }

  @override
  String swimmingZoneLabel(String value) {
    return 'Swimming zone: $value';
  }

  @override
  String get plantsTabTitle => 'Plants';

  @override
  String get animalsTabTitle => 'Fish and invertebrates';

  @override
  String plantTargetHeightLabel(num min, num max) {
    return 'Target height: $min–$max cm';
  }

  @override
  String plantPositionDetailsLabel(String value) {
    return 'Aquarium position: $value';
  }

  @override
  String plantKhRangeLabel(num min, num max) {
    return 'KH range: $min–$max dKH';
  }

  @override
  String plantCo2Label(String value) {
    return 'CO2 requirement: $value';
  }

  @override
  String plantLightingPowerLabel(String value) {
    return 'Minimum lighting power: $value W/L';
  }

  @override
  String plantVarietiesLabel(String value) {
    return 'Varieties: $value';
  }

  @override
  String get plantLightingPowerNote =>
      'Approximate LED-equivalent power; actual light intensity depends on the fixture and tank depth.';

  @override
  String get co2Required => 'Required';

  @override
  String get plantCareDataUnavailable =>
      'Plant care data is not available yet.';

  @override
  String compatibleWithAquarium(String name) {
    return 'Compatible with aquarium \"$name\"';
  }

  @override
  String warningsForAquarium(String name) {
    return 'Warnings for aquarium \"$name\"';
  }

  @override
  String get addToMyAquarium => 'Add to my aquarium';

  @override
  String get loginToAddSpecies => 'Sign in to add a species to your aquarium.';

  @override
  String get chooseAquarium => 'Choose aquarium';

  @override
  String get noAquariumYet =>
      'You don\'t have an aquarium yet. Create one to add livestock to it';

  @override
  String get createAquariumAction => 'Create aquarium';

  @override
  String get createNewAquariumAction => 'Create new aquarium';

  @override
  String get openManagementToCreateAquarium =>
      'Open aquarium management to create an aquarium.';

  @override
  String addedSpeciesToAquarium(String species, String aquarium) {
    return 'Added $species to aquarium $aquarium';
  }

  @override
  String get viewLivestock => 'View livestock';

  @override
  String get difficultyVeryEasy => 'very easy';

  @override
  String get difficultyEasy => 'easy';

  @override
  String get difficultyMedium => 'medium';

  @override
  String get difficultyHard => 'hard';

  @override
  String get zoneBottom => 'bottom';

  @override
  String get zoneMiddle => 'middle';

  @override
  String get zoneTop => 'top';

  @override
  String get zoneAll => 'whole tank';

  @override
  String addSpeciesDialogTitle(String name) {
    return 'Add $name';
  }

  @override
  String get additionDateLabel => 'Date added';

  @override
  String get notesOptionalLabel => 'Notes (optional)';

  @override
  String get nameDisplayedOnDashboard => 'Name displayed on dashboard';

  @override
  String get apiKeyLabel => 'API Key';

  @override
  String get apiKeyHint => 'Leave empty to use the default key';

  @override
  String get geminiApiKeyManualHint =>
      'Enter a Gemini API key to enable the AI scanner.';

  @override
  String get testApiKey => 'Test API Key';

  @override
  String get useDefaultKey => 'Use default key';

  @override
  String get cloudSyncDescription =>
      'Your data is securely synced to the cloud';

  @override
  String get editProfileName => 'Profile Name';

  @override
  String get profileNameLabel => 'Name';

  @override
  String profileNameSaved(String name) {
    return 'Profile name saved: $name';
  }

  @override
  String profileNameSaveFailed(String error) {
    return 'Could not save profile name: $error';
  }

  @override
  String get signInToChangeProfileName =>
      'Sign in to change your profile name.';

  @override
  String get referralSubtitle => 'Refer friends and get a free month of PRO';

  @override
  String get helpCenterSubtitle => 'FAQ, new tickets and contact history';

  @override
  String get activeAquariumSection => 'Active aquarium';

  @override
  String get noActiveAquarium => 'No active aquarium';

  @override
  String get addAquariumToStart => 'Add an aquarium to get started';

  @override
  String get freshwaterType => 'Freshwater';

  @override
  String get saltwaterType => 'Saltwater';

  @override
  String get plantedTankType => 'Planted / Dutch';

  @override
  String get biotopeTankType => 'Biotope';

  @override
  String get shrimpTankType => 'Shrimp tank';

  @override
  String get dashboardNoAquarium =>
      'You don\'t have an aquarium yet. Add one to see its dashboard.';

  @override
  String get noScheduledTasks => 'No scheduled tasks.';

  @override
  String get unnamedReminder => 'Reminder';

  @override
  String get manageTaskReminders => 'Manage task reminders';

  @override
  String get remindersScreenTitle => 'Task reminders';

  @override
  String get activateProForReminders => 'Activate PRO to manage reminders';

  @override
  String get addReminder => 'Add reminder';

  @override
  String get remindersLoadError => 'Could not load reminders.';

  @override
  String get overdueTasks => 'Overdue';

  @override
  String get todayAndUpcomingTasks => 'Today and upcoming';

  @override
  String get completedTasks => 'Completed';

  @override
  String get snoozeOneDay => 'Snooze for 1 day';

  @override
  String get markReminderIncomplete => 'Mark as incomplete';

  @override
  String get markReminderComplete => 'Mark as complete';

  @override
  String get editReminder => 'Edit task';

  @override
  String get editReminderDialogTitle => 'Edit task';

  @override
  String get showMoreTasks => 'Show more tasks';

  @override
  String get showFewerTasks => 'Show fewer tasks';

  @override
  String get ammoniaParameterLabel => 'Ammonia (NH3/NH4)';

  @override
  String get waterChangesSyncFailed =>
      'Water-change history could not sync. Your entry is saved locally and will retry when the connection returns.';

  @override
  String get addReminderDialogTitle => 'Add reminder';

  @override
  String get taskTypeLabel => 'Task type';

  @override
  String get repeatLabel => 'Repeat';

  @override
  String get oneTime => 'Once';

  @override
  String get dailyRecurrence => 'Daily';

  @override
  String get everyXDays => 'Every X days';

  @override
  String get weeklyRecurrence => 'Weekly';

  @override
  String get monthlyRecurrence => 'Monthly';

  @override
  String get aquariumTaskSaveFailed =>
      'Could not save the task. Please try again.';

  @override
  String get aquariumTaskUpdateFailed =>
      'Could not update the task. Please try again.';

  @override
  String get repeatEveryDays => 'Repeat every (days)';

  @override
  String get daysProFeature => 'days · PRO feature';

  @override
  String get daysUnit => 'days';

  @override
  String get enterPositiveDays => 'Enter a whole number greater than zero.';

  @override
  String everyDays(int days) {
    return 'Every $days days';
  }

  @override
  String get reminderTaskWaterChange => 'Water change';

  @override
  String get reminderTaskFilterClean => 'Clean filter';

  @override
  String get reminderTaskWaterTest => 'Water test';

  @override
  String get reminderTaskFertilizer => 'Fertilizing';

  @override
  String get quickFertilizing => 'Fertilizing';

  @override
  String get quickFertilizingSubtitle => 'Add a dose to the active aquarium';

  @override
  String get repeatLastFertilizing => 'Repeat last fertilizing';

  @override
  String get repeatLastFertilizingSubtitle =>
      'Open a form with the previous product and dose';

  @override
  String get fertilizerProductLabel => 'Fertilizer / product';

  @override
  String get fertilizerDoseLabel => 'Dose';

  @override
  String get fertilizerUnitLabel => 'Unit';

  @override
  String get fertilizerProductRequired =>
      'Enter the fertilizer or product name.';

  @override
  String get noPreviousFertilizingEntry =>
      'This aquarium has no previous fertilizing entry.';

  @override
  String get fertilizingEntryAdded => 'Fertilizing entry added.';

  @override
  String get reminderTaskCustom => 'Custom task';

  @override
  String get scheduledAquariumTaskNotification => 'Scheduled aquarium task';

  @override
  String get localNotificationScheduleFailed =>
      'Could not schedule the notification.';

  @override
  String get chartHistoryTitle => 'Water parameter history';

  @override
  String get chartTrendsTitle => 'Water parameter trends';

  @override
  String get chartTrendsShort => 'Charts';

  @override
  String get chartTrendsDescription =>
      'Review the history and trends of all saved measurements.';

  @override
  String get chartAddMeasurement => 'Add measurement';

  @override
  String get chartLoadError => 'Could not load measurements. Please try again.';

  @override
  String chartSaveError(String error) {
    return 'Could not save the measurement: $error';
  }

  @override
  String chartNoParameterData(String parameter) {
    return 'No saved measurements for $parameter.';
  }

  @override
  String chartNoParameterDataInRange(String parameter) {
    return 'No $parameter measurements in the selected range.';
  }

  @override
  String get chartChooseParameter => 'Choose a parameter';

  @override
  String chartChangeOverTime(String parameter) {
    return 'Change over time · $parameter';
  }

  @override
  String chartOptimalRange(String min, String max, String unit) {
    return 'Optimal range $min–$max $unit';
  }

  @override
  String get chartAddAnotherMeasurement => 'Add another measurement';

  @override
  String chartLastMeasurement(String parameter) {
    return 'Latest measurement · $parameter';
  }

  @override
  String get chartNoPreviousMeasurement => 'No previous measurement';

  @override
  String get chartStableTrend => 'Stable compared with previous';

  @override
  String get chartRisingTrend => 'Increasing compared with previous';

  @override
  String get chartFallingTrend => 'Decreasing compared with previous';

  @override
  String get chartBelowRange => 'Below range';

  @override
  String get chartAboveRange => 'Above range';

  @override
  String get chartWithinRange => 'In range';

  @override
  String chartStatus(String status) {
    return 'Status: $status';
  }

  @override
  String get chartEmptyTitle => 'No water measurements';

  @override
  String get chartEmptyDescription =>
      'Add your first measurement to see parameter trends.';

  @override
  String get chartAddFirstMeasurement => 'Add first measurement';

  @override
  String get chartRange7Days => '7 days';

  @override
  String get chartRange30Days => '30 days';

  @override
  String get chartRange90Days => '90 days';

  @override
  String get chartRangeAll => 'All time';

  @override
  String get chartNewMeasurement => 'New water measurement';

  @override
  String get measurementDateTime => 'Measurement date and time';

  @override
  String get measurementDateTimeTooOld =>
      'The measurement date cannot be more than 5 years old.';

  @override
  String get measurementDateTimeInFuture =>
      'The measurement date cannot be more than 5 minutes ahead of the current date and time.';

  @override
  String get chartOptionalNote => 'Note (optional)';

  @override
  String get chartEnterValue => 'Enter a value.';

  @override
  String get chartInvalidNumber => 'Enter a valid number.';

  @override
  String get chartSaving => 'Saving...';

  @override
  String get chartTwoMeasurementsRequired =>
      'Add at least two measurements to see the chart.';

  @override
  String get chartCompareWith => 'Compare with…';

  @override
  String get chartCompareNone => 'No comparison';

  @override
  String get chartCompareNoData =>
      'No measurements for the compared parameter in this period.';

  @override
  String get chartShareAction => 'Share chart';

  @override
  String get chartShareNoData =>
      'Add at least one measurement for the selected parameter first.';

  @override
  String get chartShareFailed => 'Could not prepare or share the chart.';

  @override
  String get chartSharePreparing => 'Preparing image…';

  @override
  String get chartShareSubject => 'Water parameter chart';

  @override
  String get chartShareMinimum => 'Minimum';

  @override
  String get chartShareMaximum => 'Maximum';

  @override
  String get chartShareLatest => 'Latest';

  @override
  String get repeatEveryLabel => 'Repeat every';

  @override
  String lastPerformedOn(String date) {
    return 'Last performed: $date';
  }

  @override
  String get optionalLabel => 'optional';

  @override
  String speciesMinimumVolumeFrom(int liters) {
    return 'from $liters L';
  }

  @override
  String deleteLivestockConfirmation(String speciesName) {
    return 'Remove $speciesName from this aquarium?';
  }

  @override
  String get proFeatureTrialHeadline => 'PRO feature - start your free trial';

  @override
  String get geminiConnectionSucceeded => 'Gemini connection is working.';

  @override
  String get plantQuantityUnit => 'Plant quantity unit';

  @override
  String get quantityPieces => 'pcs.';

  @override
  String get quantityPortions => 'portions';

  @override
  String get quantityBaskets => 'baskets';

  @override
  String get equipmentTitle => 'Equipment and care';

  @override
  String get equipmentLighting => 'Lighting';

  @override
  String get equipmentLightingPower => 'Lighting power';

  @override
  String get equipmentPhotoperiod => 'Daily lighting time';

  @override
  String get equipmentCo2System => 'CO2 system';

  @override
  String get equipmentCo2Bubbles => 'CO2 bubbles per second';

  @override
  String get equipmentFeeding => 'Feeding information';

  @override
  String get equipmentNotConfigured =>
      'No equipment or care details have been added.';

  @override
  String get equipmentSaved => 'Equipment and care details saved.';

  @override
  String get equipmentInvalidNumber => 'Enter a valid number.';

  @override
  String compatibilityVolumeWarning(int actual, int minimum) {
    return 'Aquarium volume is too small: $actual L; minimum required is $minimum L.';
  }

  @override
  String compatibilityPhWarning(num value, num min, num max) {
    return 'Aquarium pH ($value) is outside the recommended range $min-$max.';
  }

  @override
  String compatibilityTemperatureWarning(num value, num min, num max) {
    return 'Aquarium temperature ($value°C) is outside the recommended range $min-$max°C.';
  }

  @override
  String get compatibilityGoodMatch => 'Good match';

  @override
  String get compatibilityReviewMatch => 'Caution — review recommended';

  @override
  String get compatibilityConflict => 'Not recommended — conflict detected';

  @override
  String compatibilityForAquarium(String name) {
    return 'Assessment for: $name';
  }

  @override
  String get compatibilityFilterTitle => 'Match to aquarium';

  @override
  String compatibilityFilterDescription(String name) {
    return 'Hide species with conflicts for “$name”. Species requiring review remain visible.';
  }

  @override
  String get compatibilityFilterNoAquarium =>
      'Add or select an aquarium to enable the compatibility filter.';

  @override
  String get compatibilityFilterEnabled => 'No detected conflicts';

  @override
  String get compatibilityFilterDisabled => 'All species';

  @override
  String get compatibilityNoAquarium =>
      'Add an aquarium to check this species against volume, parameters, and current stock.';

  @override
  String get compatibilityMissingVolume =>
      'The aquarium net volume is missing. Complete it before purchase.';

  @override
  String get compatibilityMissingParameters =>
      'pH, temperature, or GH readings are missing. This is a preliminary assessment.';

  @override
  String compatibilityGhWarning(num value, num min, num max) {
    return 'Aquarium GH ($value) is outside the recommended range $min-$max.';
  }

  @override
  String compatibilityGroupWarning(int actual, int minimum) {
    return 'You selected $actual specimens, but this species is best kept in a group of at least $minimum.';
  }

  @override
  String get compatibilityMarineTankWarning =>
      'The catalog primarily contains freshwater species. Marine aquariums require an individual compatibility confirmation.';

  @override
  String get compatibilityShrimpTankFishWarning =>
      'You are adding a fish to a shrimp tank. Check its size, temperament, and risk to juvenile shrimp.';

  @override
  String compatibilityPredatorRisk(String other) {
    return 'This species may prey on delicate stock, including $other. Separate the stock or choose a safer companion.';
  }

  @override
  String compatibilityTemperatureStockWarning(String other) {
    return 'Its temperature range does not overlap with $other, which is already in the aquarium.';
  }

  @override
  String compatibilityPhStockWarning(String other) {
    return 'Its pH range does not overlap with $other, which is already in the aquarium.';
  }

  @override
  String compatibilityTerritorialRisk(String other) {
    return '$other may require similar territory. Add hiding places and observe behavior after introduction.';
  }

  @override
  String compatibilityUnverifiedStock(String other) {
    return '$other was not recognized in the catalog. Compare its requirements manually before adding.';
  }

  @override
  String get compatibilityStockUnavailable =>
      'The full current stock has not yet been checked. Verify the needs and behavior of other species manually.';

  @override
  String get compatibilityAcknowledgeWarnings =>
      'I understand the warnings and want to continue.';

  @override
  String get compatibilityAddWithWarning => 'Add despite warning';

  @override
  String get speciesRequirementsTitle => 'Key requirements';

  @override
  String get speciesPurchaseTipsTitle => 'Before buying';

  @override
  String get speciesMinimumGroupLabel => 'Recommended group';

  @override
  String speciesMinimumGroupValue(int count) {
    return 'at least $count';
  }

  @override
  String speciesPurchaseTipGroup(int count) {
    return 'Buy a group of at least $count specimens — isolated individuals can become stressed.';
  }

  @override
  String get speciesPurchaseTipQuarantine =>
      'Plan quarantine and observation before introducing a new species to the existing stock.';

  @override
  String get speciesPurchaseTipMeasurements =>
      'Confirm the current temperature, pH, GH, and aquarium stability before buying.';

  @override
  String get speciesPurchaseTipPlants =>
      'Check the plant\'s position, lighting, mature height, and planting method.';

  @override
  String get speciesStockReady =>
      'Volume, parameters, and recognized stock were checked.';

  @override
  String get compatibilityFilterEmpty =>
      'No species without detected conflicts match this search.';

  @override
  String get waterAssessmentCritical => 'Critical';

  @override
  String get waterAssessmentWarning => 'Warning';

  @override
  String get waterAssessmentOutsideOptimum => 'Outside optimum';

  @override
  String get waterAssessmentNormal => 'Within range';

  @override
  String get waterTestsSyncFailed =>
      'Water-test history could not sync. Check your connection and sign-in.';

  @override
  String get waterAssessmentCriticalNo3 =>
      'Critical NO3 level. A 30% water change is recommended.';

  @override
  String get waterAssessmentPhOutsideSafeRange =>
      'pH is outside the safe range of 6.0-8.0.';

  @override
  String get waterAssessmentHighNo3 =>
      'High NO3. A 30% water change is recommended.';

  @override
  String get waterAssessmentLowPo4 =>
      'Low PO4 increases the risk of green algae.';

  @override
  String get waterAssessmentHighPo4 =>
      'High PO4 increases the risk of red algae.';

  @override
  String waterAssessmentOutsideMeasurementRange(String parameter) {
    return '$parameter is outside the measurement range.';
  }

  @override
  String waterAssessmentOutsideOptimalRange(
    String parameter,
    num min,
    num max,
    String unit,
  ) {
    return '$parameter is outside the optimal range of $min-$max$unit.';
  }

  @override
  String get waterAssessmentWithinOptimalRange =>
      'The parameter is within the optimal range.';

  @override
  String get waterAssessmentRedfieldRatio =>
      'NO3:PO4 ratio is outside the suggested range of 10:1-16:1.';

  @override
  String get diagnosticCyanobacteriaRiskTitle => 'Cyanobacteria risk';

  @override
  String get diagnosticCyanobacteriaRiskMessage =>
      'Very low NO3 with the current PO4 level may encourage cyanobacteria.';

  @override
  String get diagnosticGreenAlgaeRiskTitle => 'Green algae risk';

  @override
  String get diagnosticGreenAlgaeRiskMessage =>
      'Low PO4 combined with higher NO3 may encourage green algae.';

  @override
  String get diagnosticDangerousCo2Title => 'Dangerously high CO2';

  @override
  String get diagnosticDangerousCo2Message =>
      'CO2 above 30 ppm may deprive fish of oxygen.';

  @override
  String get diagnosticLowCo2Title => 'Low or unstable CO2';

  @override
  String get diagnosticLowCo2Message =>
      'Low CO2 may weaken plants and encourage red algae.';

  @override
  String get diagnosticRedAlgaeRiskTitle => 'Red algae risk';

  @override
  String get diagnosticRedAlgaeRiskMessage =>
      'pH/CO2 fluctuations weaken plants and encourage red algae.';

  @override
  String get diagnosticExcessiveLightingTitle => 'Excessive lighting duration';

  @override
  String get diagnosticExcessiveLightingMessage =>
      'More than 9 hours of light may increase algae pressure.';

  @override
  String get diagnosticStableParametersTitle => 'Parameters appear stable';

  @override
  String get diagnosticStableParametersMessage =>
      'No common signs of imbalance were found.';

  @override
  String get diagnosticActionStabilizeNo3 =>
      'Restore a measurable, stable NO3 level without sudden fertilization.';

  @override
  String get diagnosticActionSupplementPo4 =>
      'Check and increase PO4 gradually while monitoring NO3.';

  @override
  String get diagnosticActionReduceCo2AndIncreaseSurfaceMovement =>
      'Reduce CO2 immediately and increase surface agitation.';

  @override
  String get diagnosticActionStabilizeCo2 =>
      'Stabilize CO2 dosing and monitor plant response over the next few days.';

  @override
  String get diagnosticActionStabilizeCo2AndCirculation =>
      'Keep CO2 stable and improve circulation throughout the tank.';

  @override
  String get diagnosticActionReduceLighting =>
      'While stabilizing the tank, reduce lighting to 6-8 hours.';

  @override
  String get diagnosticActionContinueRegularTesting =>
      'Continue regular measurements and keep a consistent water-change schedule.';

  @override
  String get diagnosticActionMaintainRedfieldRatio =>
      'Keep NO3:PO4 stable at around 10-20:1.';

  @override
  String get diagnosticRedfieldRatioNoData => 'NO3:PO4 ratio: no data';

  @override
  String diagnosticRedfieldRatio(String ratio) {
    return 'NO3:PO4 ratio: $ratio:1';
  }

  @override
  String get diagnosticActionPlanTitle => 'Action plan';

  @override
  String get lastSyncLabel => 'Last sync:';

  @override
  String get lastSyncNone => 'no saved data';

  @override
  String get done => 'Done';

  @override
  String get editAction => 'Edit';

  @override
  String get deleteAction => 'Delete';

  @override
  String get referralTitle => 'Referral Program';

  @override
  String get referralHeroTitle => 'Recommend Aquarium PRO and get free access!';

  @override
  String get referralHeroDescription =>
      'Get 1 month of PRO for every 3 invited friends. Your friends get 50% off their first year.';

  @override
  String get referralCodeSection => 'Your code';

  @override
  String get copyCode => 'Copy';

  @override
  String get shareLink => 'Share';

  @override
  String get codeCopied => 'Code copied to clipboard!';

  @override
  String referralProgress(int count) {
    return '$count / 3 successful referrals';
  }

  @override
  String get invitedUsers => 'Invited users';

  @override
  String get noReferrals => 'You have no referrals yet.';

  @override
  String get referralAccepted => 'Registration accepted';

  @override
  String get activePro => 'Active PRO';

  @override
  String get referralCompleted => 'Referral completed';

  @override
  String get awaitingProActivation => 'Waiting for PRO activation';

  @override
  String get referralGoalReached =>
      'Goal reached! Your free month of PRO is ready.';

  @override
  String get referralProgressHint =>
      'Every active referral brings you closer to a free month of PRO.';

  @override
  String get referralLoadErrorTitle => 'Could not load the program';

  @override
  String get connectionRetry => 'Check your connection and try again.';

  @override
  String get retry => 'Try again';

  @override
  String get refreshReferrals => 'Refresh referrals';

  @override
  String referralShareText(String code) {
    return 'Join me in Aquarium PRO and get 50% off your first year! Use my code: $code';
  }

  @override
  String get referralCodeTooShort => 'The code is too short.';

  @override
  String get referralInvalidCode => 'No referral code was found.';

  @override
  String get referralSelfReferral => 'You cannot use your own referral code.';

  @override
  String get referralDeviceUsed =>
      'This code has already been used on this device.';

  @override
  String get referralAlreadyReferred =>
      'This account already has a referral code assigned.';

  @override
  String get referralEmailUnverified =>
      'Verify your email address to complete the referral.';

  @override
  String get referralOperationUnavailable =>
      'This operation is currently unavailable.';

  @override
  String get referralUnauthenticated => 'Your session expired. Sign in again.';

  @override
  String get referralUnavailable =>
      'The referral program is temporarily unavailable. Try again.';

  @override
  String get referralInternal => 'The code could not be prepared. Try again.';

  @override
  String get referralGenericError => 'The referral operation failed.';

  @override
  String get helpCenterTitle => 'Help Center';

  @override
  String get helpHeroTitle => 'We\'re here to help';

  @override
  String get helpHeroDescription =>
      'Describe your issue, and the Aquarium PRO team will get back to you.';

  @override
  String get createTicket => 'Create new ticket';

  @override
  String myTicketsCount(int count) {
    return 'My tickets ($count)';
  }

  @override
  String get quickAnswers => 'Quick answers';

  @override
  String get faqAiTitle =>
      'What can the AI scanner do and what are its limits?';

  @override
  String faqAiAnswer(int scans, int days, int entries) {
    return 'Before sending a photo you choose the scan goal: species identification, problem diagnosis (e.g. deficiencies, algae, leaf loss) or both. The Free plan includes $scans scan per $days days, and the history shows full cards for the $entries most recent scans. Older scans are never locked or deleted — open them from the history list. PRO removes the scan limit and adds full history with comparison over time.';
  }

  @override
  String get faqNo3Title => 'What should I do when nitrate (NO3) is too high?';

  @override
  String get faqNo3Answer =>
      'Perform a partial water change, reduce overfeeding, and check biological filtration. Repeat measurements after the water change instead of lowering NO3 abruptly.';

  @override
  String get faqRemindersTitle => 'How do reminders and notifications work?';

  @override
  String get faqRemindersAnswer =>
      'Reminders for water changes, dosing and journal tasks are scheduled locally on your device — only the system notification permission is needed. Water change and dosing schedules are set per tank. Notification settings also have a separate “Reminder after a longer break” switch that you can turn off at any time.';

  @override
  String get faqTransferTitle => 'How do I move my data to a new device?';

  @override
  String get faqTransferAnswer =>
      'Sign in on the new device with the same account. Data saved in the cloud will sync shortly.';

  @override
  String get faqSubscriptionTitle => 'How do I manage my PRO subscription?';

  @override
  String get faqSubscriptionAnswer =>
      'Cancel or change your PRO subscription in Google Play (Payments & subscriptions → Subscriptions). The app shows no ads in either the Free or the PRO plan. If you go back to Free, your data stays: you can still view, edit and archive tanks, fertilizers, scans and entries — limits only apply to adding new items.';

  @override
  String get faqMultipleAquariumsTitle => 'How many aquariums can I manage?';

  @override
  String faqMultipleAquariumsAnswer(int limit) {
    return 'The Free plan includes $limit tank; PRO has no limit. Switch the active aquarium in aquarium management. If you have more tanks than the Free plan allows (e.g. after PRO ends), all of them stay available to view, edit and archive.';
  }

  @override
  String get newTicketTitle => 'New ticket';

  @override
  String get ticketCategory => 'Category';

  @override
  String get adminDashboardTitle => 'Admin Dashboard';

  @override
  String get adminDashboardSubtitle =>
      'Manage users, support tickets and subscriptions';

  @override
  String get adminStatsTab => 'Statistics';

  @override
  String get adminTicketsTab => 'Tickets';

  @override
  String get adminUsersTab => 'Users';

  @override
  String get adminPartnersTab => 'Partners';

  @override
  String get adminSubscriptionsTab => 'Subscriptions';

  @override
  String get adminSortUsers => 'Sort users';

  @override
  String get adminSortLastActive => 'Recently active';

  @override
  String get adminSortNewest => 'Recently registered';

  @override
  String get adminSortAlphabetical => 'Alphabetically (A–Z)';

  @override
  String get adminAccessDenied => 'Administrator access required.';

  @override
  String get adminLoading => 'Loading admin data...';

  @override
  String adminLoadError(String error) {
    return 'Could not load admin data: $error';
  }

  @override
  String get adminRetry => 'Try again';

  @override
  String get adminTotalUsers => 'Registered users';

  @override
  String get adminActivePro => 'Active PRO';

  @override
  String get adminMonthlyPlans => 'Monthly plans';

  @override
  String get adminYearlyPlans => 'Yearly plans';

  @override
  String get adminLifetimePlans => 'Lifetime plans';

  @override
  String get adminProConversion => 'PRO conversion';

  @override
  String get adminManualGrants => 'Manual grants';

  @override
  String get adminTotalTickets => 'All tickets';

  @override
  String get adminOpenTickets => 'Open tickets';

  @override
  String get adminSuccessfulReferrals => 'Successful referrals';

  @override
  String get adminFilterAll => 'All';

  @override
  String get adminFilterOpen => 'Open';

  @override
  String get adminFilterInProgress => 'In progress';

  @override
  String get adminFilterResolved => 'Resolved';

  @override
  String get adminFilterClosed => 'Closed';

  @override
  String get adminTicketNoReply => 'No reply';

  @override
  String get adminTicketReplied => 'Replied';

  @override
  String get adminTicketReplyRead => 'Reply read';

  @override
  String get adminDeleteTicket => 'Delete ticket';

  @override
  String get adminDeleteTicketTitle => 'Delete ticket?';

  @override
  String adminDeleteTicketBody(String subject) {
    return 'The ticket \"$subject\" will be permanently deleted, including from the user\'s list. This cannot be undone.';
  }

  @override
  String get adminDeleteTicketConfirm => 'Delete';

  @override
  String get adminTicketDeleted => 'Ticket deleted.';

  @override
  String adminTicketDeleteError(String error) {
    return 'Could not delete the ticket: $error';
  }

  @override
  String get adminNoTickets => 'No tickets to show.';

  @override
  String get adminStatusOpen => 'Open';

  @override
  String get adminStatusInProgress => 'In progress';

  @override
  String get adminStatusResolved => 'Resolved';

  @override
  String get adminStatusClosed => 'Closed';

  @override
  String get adminTicketDetails => 'Ticket details';

  @override
  String get adminTicketDescription => 'Message';

  @override
  String get adminTicketEmail => 'Reporter email';

  @override
  String get adminTicketCategory => 'Category';

  @override
  String adminTicketCreated(String date) {
    return 'Created: $date';
  }

  @override
  String get adminTicketAttachment => 'Attachment';

  @override
  String get adminSupportReply => 'Support reply';

  @override
  String get adminSaveTicket => 'Save ticket';

  @override
  String get adminTicketSaved => 'Ticket updated.';

  @override
  String get adminSearchUsers => 'Search by name or email';

  @override
  String get adminNoUsers => 'No users found.';

  @override
  String get adminFreePlan => 'Free';

  @override
  String get adminProPlan => 'PRO';

  @override
  String adminReferralsCount(int count) {
    return '$count successful referrals';
  }

  @override
  String get adminUserDetails => 'User details';

  @override
  String get adminUserEmail => 'Email';

  @override
  String get adminSubscriptionPlan => 'Subscription plan';

  @override
  String adminExpiryDate(String date) {
    return 'Expires: $date';
  }

  @override
  String get adminNoExpiry => 'No expiry';

  @override
  String adminSubscriptionsAll(int count) {
    return 'All ($count)';
  }

  @override
  String adminSubscriptionsMonthly(int active, int count) {
    return 'Monthly · $active/$count';
  }

  @override
  String adminSubscriptionsYearly(int active, int count) {
    return 'Yearly · $active/$count';
  }

  @override
  String adminSubscriptionsExpiring(int count) {
    return 'Expires in 7 days ($count)';
  }

  @override
  String adminSubscriptionsCanceled(int count) {
    return 'Canceled ($count)';
  }

  @override
  String get adminExpiringSoon => 'Expiring soon';

  @override
  String adminCanceledActiveUntil(String date) {
    return 'Canceled · active until $date';
  }

  @override
  String adminTimeRemainingDays(int days, int hours) {
    return 'Remaining: $days days, $hours h';
  }

  @override
  String adminTimeRemainingHours(int hours, int minutes) {
    return 'Remaining: $hours h, $minutes min';
  }

  @override
  String get adminNoSubscriptions => 'There are no purchased plans to display.';

  @override
  String get adminExpires => 'Valid until';

  @override
  String get adminOrderId => 'Order ID';

  @override
  String get adminCopyOrderId => 'Copy order ID';

  @override
  String get adminOrderIdCopied => 'Order ID copied.';

  @override
  String get adminSubscriptionPaymentTitle => 'Subscription and payment';

  @override
  String get adminPurchasedAt => 'Purchased on';

  @override
  String get adminValidUntil => 'Subscription validity';

  @override
  String get adminLastVerified => 'Last verification';

  @override
  String get adminNoGooglePlayPurchase => 'No Google Play purchase';

  @override
  String get adminPaymentGooglePlay => 'Payment verified';

  @override
  String get adminPaymentTrial => 'Trial period';

  @override
  String get adminPaymentGranted => 'Granted / referral';

  @override
  String get adminPaymentExpired => 'Expired / unpaid';

  @override
  String get adminPaymentUnsynced => 'Active (not synced with the store)';

  @override
  String get adminPlanMonthly => 'Monthly';

  @override
  String get adminPlanYearly => 'Yearly';

  @override
  String get adminGrantPro => 'Grant PRO';

  @override
  String get adminRevokePro => 'Revoke PRO';

  @override
  String get adminGrantProTitle => 'Grant PRO access';

  @override
  String get adminGrantDuration => 'Choose access duration';

  @override
  String get adminDuration7Days => '7 days';

  @override
  String get adminDuration1Day => '1 day (24 hours)';

  @override
  String get adminDuration14Days => '14 days';

  @override
  String get adminDuration1Month => '1 month';

  @override
  String get adminDuration1Year => '1 year';

  @override
  String get adminDurationIndefinite => 'Indefinitely';

  @override
  String get adminGrantSuccess => 'PRO access granted.';

  @override
  String get adminRevokeSuccess => 'PRO access revoked.';

  @override
  String get adminInvitedUsers => 'People invited';

  @override
  String get adminNoInvitedUsers => 'No invited users yet.';

  @override
  String get adminReferralPending => 'Pending';

  @override
  String get adminReferralCompleted => 'Completed';

  @override
  String get adminNameUnavailable => 'Name unavailable';

  @override
  String get adminConfirmRevokeTitle => 'Revoke PRO access?';

  @override
  String get adminConfirmRevokeBody =>
      'This user will lose PRO access immediately.';

  @override
  String get adminConfirm => 'Confirm';

  @override
  String get adminCancel => 'Cancel';

  @override
  String get adminAddPartner => 'Add partner';

  @override
  String get adminEditPartner => 'Edit partner';

  @override
  String get adminNoPartners =>
      'There are no partners yet. Add the first entry.';

  @override
  String get adminPartnerVisibility => 'Visible to users';

  @override
  String get adminPartnerVisibilityHint =>
      'Hidden partners remain available in the admin panel.';

  @override
  String get adminPartnerVisibilitySaved => 'Partner visibility saved.';

  @override
  String get adminPartnerName => 'Name';

  @override
  String get adminPartnerCategory => 'Category';

  @override
  String get adminPartnerSubtitle => 'Short subtitle (optional)';

  @override
  String get adminPartnerDescription => 'Description';

  @override
  String get adminPartnerUrl => 'URL';

  @override
  String get adminPartnerPromoCode => 'Promo code (optional)';

  @override
  String get adminPartnerPromoText => 'Promotion text (optional)';

  @override
  String get adminPartnerTip => 'Partner tip (optional)';

  @override
  String get adminPartnerOrderLabel => 'Order';

  @override
  String adminPartnerOrder(int order) {
    return 'Order: $order';
  }

  @override
  String get adminPartnerRequired => 'This field is required.';

  @override
  String get adminPartnerInvalidUrl =>
      'Enter a valid URL starting with http:// or https://.';

  @override
  String get adminPartnerOrderInvalid => 'Enter a valid integer.';

  @override
  String get adminRegisteredAt => 'Registration date';

  @override
  String get adminLastActiveAt => 'Last active';

  @override
  String get adminNoData => 'No data';

  @override
  String get adminSendPasswordReset => 'Send password reset link';

  @override
  String get adminPasswordResetSent => 'Password reset link sent.';

  @override
  String get adminPasswordResetGoogleOnly =>
      'This account uses Google sign-in and has no password to reset.';

  @override
  String get adminDeleteAccount => 'Delete account';

  @override
  String get adminDeleteAccountTitle => 'Irreversible account deletion';

  @override
  String get adminDeleteAccountBody =>
      'This deletes the sign-in account, user data, files, and related documents. This cannot be undone.';

  @override
  String get adminDeleteAccountSecondTitle => 'Delete this user?';

  @override
  String adminDeleteAccountSecondBody(String email) {
    return 'Confirm deletion of account $email again.';
  }

  @override
  String get adminDeleteAccountSuccess => 'The user account was deleted.';

  @override
  String get adminEmailUnavailable =>
      'No email address is available for this account.';

  @override
  String get adminAccountProvidersLoadError =>
      'Could not determine the user\'s sign-in method.';

  @override
  String get journalEntryDetails => 'Entry details';

  @override
  String get journalEntryDate => 'Entry date';

  @override
  String get journalEntryParameters => 'Related parameters';

  @override
  String get journalEditEntry => 'Edit entry';

  @override
  String get journalEntryUpdated => 'Entry updated.';

  @override
  String get journalDeleteEntryTitle => 'Delete entry?';

  @override
  String journalDeleteEntryBody(String title) {
    return 'Entry “$title” will be permanently deleted.';
  }

  @override
  String get journalEntryDeleted => 'Entry deleted.';

  @override
  String get journalEntryDeleteError => 'Could not delete the entry.';

  @override
  String get journalEntryUpdateError => 'Could not update the entry.';

  @override
  String get ticketBugCategory => '🐛 Report an app bug';

  @override
  String get ticketFeatureCategory => '💡 New feature / idea';

  @override
  String get ticketSubscriptionCategory =>
      '💳 Payment / PRO subscription issue';

  @override
  String get ticketBusinessCategory => '🤝 Partnership / business contact';

  @override
  String get ticketOtherCategory => '❓ Other question';

  @override
  String get ticketSubject => 'Subject';

  @override
  String get ticketSubjectHint => 'Briefly describe the issue';

  @override
  String get ticketDescription => 'Detailed description';

  @override
  String get ticketDescriptionHint =>
      'What happened? How can it be reproduced?';

  @override
  String get ticketDescriptionMin =>
      'The description must contain at least 15 characters.';

  @override
  String get ticketSubjectRequired => 'Enter a ticket subject.';

  @override
  String get ticketAuthRequired => 'Sign in to send a ticket.';

  @override
  String get ticketPermissionError =>
      'You do not have access to tickets. Sign in again.';

  @override
  String get ticketOfflineError =>
      'No internet connection. Check your network and try again.';

  @override
  String get ticketIndexError =>
      'Tickets could not be loaded. A Firestore index is required.';

  @override
  String get ticketGenericError => 'The operation failed. Please try again.';

  @override
  String get attachImage => 'Attach photo / screenshot';

  @override
  String changeAttachment(String name) {
    return 'Change attachment: $name';
  }

  @override
  String get removeAttachment => 'Remove attachment';

  @override
  String get sendingTicket => 'Sending...';

  @override
  String get sendTicket => 'Send ticket';

  @override
  String get ticketSent => 'Ticket sent successfully.';

  @override
  String ticketPhotoReadError(String error) {
    return 'Could not read the photo: $error';
  }

  @override
  String get myTicketsTitle => 'My tickets';

  @override
  String get noTickets => 'No tickets yet';

  @override
  String get ticketDetails => 'Ticket details';

  @override
  String get ticketSupportReply => 'Support reply';

  @override
  String ticketCreatedAt(String date) {
    return 'Created: $date';
  }

  @override
  String get ticketDescriptionSection => 'Ticket description';

  @override
  String get ticketTechnicalInfo => 'Technical information';

  @override
  String get ticketAttachmentError => 'Could not display the attachment.';

  @override
  String get ticketStatusOpen => 'Open';

  @override
  String get ticketStatusInProgress => 'In progress';

  @override
  String get ticketStatusResolved => 'Resolved';

  @override
  String get ticketStatusClosed => 'Closed';

  @override
  String get categoryShrimp => 'Shrimp';

  @override
  String get categorySnails => 'Snails';

  @override
  String get categoryCrabs => 'Crabs';

  @override
  String get categoryCorals => 'Corals';

  @override
  String get feedingNotes => 'Feeding';

  @override
  String get behaviorNotes => 'Behavior';

  @override
  String get careNotes => 'Care requirements';

  @override
  String get compatibilityNotChecked => 'Incomplete assessment';

  @override
  String livestockUnverifiedSpecies(int count) {
    return '$count entries are not in the catalog. Check their requirements manually.';
  }

  @override
  String get categoryOther => 'Other';

  @override
  String get categoryFauna => 'Fauna';

  @override
  String get categoryFlora => 'Flora';

  @override
  String get speciesCategoryLabel => 'Species';

  @override
  String get category => 'Category';

  @override
  String livestockCount(int count) {
    return 'Count: $count';
  }

  @override
  String get plantPositionForeground => 'Foreground';

  @override
  String get plantPositionMidground => 'Midground';

  @override
  String get plantPositionBackground => 'Background';

  @override
  String get plantPositionEpiphyte => 'Epiphyte';

  @override
  String get plantPositionFloating => 'Floating';

  @override
  String get plantPositionFieldLabel => 'Plant position';

  @override
  String get journalCategoryObservation => 'Observation';

  @override
  String get journalCategoryFishHealth => 'Fish health';

  @override
  String get journalCategoryPlantGrowth => 'Plant growth';

  @override
  String get journalCategoryAlgae => 'Algae';

  @override
  String get journalCategoryEquipment => 'Equipment / upgrades';

  @override
  String get aquariumsSectionTitle => 'My aquariums';

  @override
  String get cloudSyncSubtitle => 'Data synced to the cloud';

  @override
  String get addAquariumTooltip => 'Add aquarium';

  @override
  String get aquariumAddedMessage => 'Aquarium added.';

  @override
  String get aquariumUpdatedMessage => 'Aquarium saved.';

  @override
  String get deleteAquariumTitle => 'Delete aquarium?';

  @override
  String deleteAquariumPrompt(String name) {
    return 'Aquarium “$name” and all of its measurements will be deleted.';
  }

  @override
  String get aquariumDeletedMessage => 'Aquarium deleted.';

  @override
  String get aquariumLoadError => 'Could not load aquariums. Try again.';

  @override
  String aquariumPickerLoadError(String error) {
    return 'Could not load aquariums: $error';
  }

  @override
  String aquariumEstablishedOn(String date) {
    return 'Established $date';
  }

  @override
  String get addAquariumTitle => 'Add aquarium';

  @override
  String get aquariumNameLabel => 'Aquarium name';

  @override
  String get aquariumNameRequired => 'Enter an aquarium name.';

  @override
  String get aquariumCapacityLabel => 'Capacity';

  @override
  String get aquariumCapacityInvalid => 'Enter a capacity greater than zero.';

  @override
  String get aquariumTypeLabel => 'Aquarium type';

  @override
  String get aquariumSetupDateLabel => 'Setup date';

  @override
  String get aquariumOptionsTooltip => 'Aquarium options';

  @override
  String get noAquariumsAdded => 'No aquariums added';

  @override
  String get addFirstAquariumAction => 'Add your first aquarium';

  @override
  String get aquariumDetailsTitle => 'Aquarium details';

  @override
  String get aquariumDetailsLoadError => 'Could not load aquarium details.';

  @override
  String get noWaterMeasurements => 'No water measurements.';

  @override
  String get reportPdfAction => 'PDF report';

  @override
  String get reportPdfMaintenanceAction => 'PDF report and maintenance plan';

  @override
  String get reportProHeadline =>
      'Export water parameters, fertilizing and aquarium-care history to PDF with Aquarist PRO.';

  @override
  String get reportRangeTitle => 'Aquarium history report';

  @override
  String get reportRangeDescription =>
      'Choose the period of measurements and activities included in the PDF report.';

  @override
  String reportRangeDays(int days) {
    return 'Last $days days';
  }

  @override
  String get reportGenerateAction => 'Generate and share';

  @override
  String reportGenerationError(String error) {
    return 'Could not generate the report: $error';
  }

  @override
  String get estimatedWeightLabel => 'Estimated weight';

  @override
  String get browseSpeciesAtlas => 'Browse species atlas';

  @override
  String get addCustomSpecies => 'Add a custom species';

  @override
  String get speciesNameLabel => 'Species name';

  @override
  String get speciesNameRequired => 'Enter a species name.';

  @override
  String get latinNameOptionalLabel => 'Latin name (optional)';

  @override
  String get speciesCountLabel => 'Quantity';

  @override
  String get positiveCountRequired => 'Enter a number greater than zero.';

  @override
  String get addFirstSpecies => 'Add the first species';

  @override
  String get livestockLoadError => 'Could not load aquarium livestock.';

  @override
  String livestockSyncError(String error) {
    return 'Could not sync livestock: $error';
  }

  @override
  String get signInToViewLivestock => 'Sign in to view livestock.';

  @override
  String get unknownSpecies => 'Unknown species';

  @override
  String addedOnDate(String date) {
    return 'Added: $date';
  }

  @override
  String get decreaseQuantityTooltip => 'Decrease quantity';

  @override
  String get increaseQuantityTooltip => 'Increase quantity';

  @override
  String get stockHealthTitle => 'Livestock health and compatibility';

  @override
  String get livestockWarnings => 'Warnings';

  @override
  String get livestockCompatible => 'Compatible';

  @override
  String minimumVolumeForStock(int required, String capacity) {
    return 'Minimum volume for livestock: $required L / $capacity L';
  }

  @override
  String stockCapacityExceeded(int liters) {
    return 'Livestock requirements exceed the aquarium capacity by $liters L.';
  }

  @override
  String noSharedRangeFor(String conflicts) {
    return 'No shared range for: $conflicts';
  }

  @override
  String get calendarTasksTitle => 'Task calendar';

  @override
  String get addTask => 'Add task';

  @override
  String get newTask => 'New task';

  @override
  String get taskTitleLabel => 'Title';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get reminderTimeLabel => 'Reminder time';

  @override
  String get noteLabel => 'Note';

  @override
  String get tagsCommaSeparated => 'Tags, separated by commas';

  @override
  String get attachLatestWaterMeasurement =>
      'Attach the latest water measurement';

  @override
  String photosReadyToSave(int count) {
    return '$count photos ready to save';
  }

  @override
  String get entryAddedMessage => 'Entry added.';

  @override
  String get reminderAddedMessage => 'Reminder added.';

  @override
  String get addEntryTooltip => 'Add entry';

  @override
  String get addReminderTooltip => 'Add reminder';

  @override
  String get calendarLoadError =>
      'Could not load the calendar. Try again later.';

  @override
  String get journalLoadError => 'Could not load the journal.';

  @override
  String get noJournalEntries => 'No entries yet. Add your first observation.';

  @override
  String get compareBeforeAfterTitle => 'Before / after comparison';

  @override
  String get photoCompareMinimumCount =>
      'Add at least two photos to the journal.';

  @override
  String get photoThen => 'Before';

  @override
  String get photoNow => 'After';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get back => 'Back';

  @override
  String get referralCodeOptional => 'Have a referral code? (optional)';

  @override
  String get firebaseGenericError => 'Could not connect to Firebase.';

  @override
  String get resetPasswordTitle => 'Reset password';

  @override
  String get emailAddressLabel => 'Email address';

  @override
  String get sendResetLinkAction => 'Send link';

  @override
  String get passwordResetSuccess => 'Password reset link sent.';

  @override
  String get signInToViewPhotos => 'Sign in to view photos.';

  @override
  String get photoLoadError => 'Could not load photos.';

  @override
  String get compareFirstLatestPhotos => 'Compare the first and latest photos';

  @override
  String get unlimitedPhotoJournal => 'Unlimited photo journal';

  @override
  String get photoSavedMessage => 'Photo saved.';

  @override
  String get photoCaptionTitle => 'Photo description';

  @override
  String get optionalPhotoDescription => 'Optional description';

  @override
  String get mainPhoto => 'Main photo';

  @override
  String get setAsAquariumCover => 'Set as aquarium cover';

  @override
  String get twoPhotosRequired => 'You need at least two photos.';

  @override
  String get compareProgressTitle => 'Compare progress';

  @override
  String get maintenanceScheduleTitle => 'Care schedule';

  @override
  String get maintenanceLoadError => 'Could not load the care schedule.';

  @override
  String get maintenanceEmpty => 'No care tasks have been added yet.';

  @override
  String maintenanceTaskAddedError(String error) {
    return 'Could not add task: $error';
  }

  @override
  String maintenanceTaskUpdateError(String error) {
    return 'Could not update task: $error';
  }

  @override
  String maintenanceTaskCompleted(String title) {
    return 'Completed: $title';
  }

  @override
  String get editTaskTooltip => 'Edit task';

  @override
  String get performTask => 'Complete';

  @override
  String get taskOverdue => 'Overdue';

  @override
  String taskDueInDays(int days) {
    return 'In $days days';
  }

  @override
  String get maintenanceTaskTypeLabel => 'Task type';

  @override
  String get maintenanceLastPerformed => 'Last performed';

  @override
  String get maintenanceTaskFeeding => 'Feeding';

  @override
  String get maintenanceTaskWaterChange => 'Water change';

  @override
  String get maintenanceTaskFilterCleaning => 'Clean filter';

  @override
  String get maintenanceTaskPlantTrimming => 'Trim plants';

  @override
  String get maintenanceTaskFertilizing => 'Fertilize';

  @override
  String get maintenanceTaskQuickCheck => 'Quick check';

  @override
  String get maintenanceTaskCustom => 'Other task';

  @override
  String get editMaintenanceTask => 'Edit task';

  @override
  String get addMaintenanceTask => 'Add care task';

  @override
  String get fertilizerDoseInstructions =>
      'Enter the aquarium volume and choose a fertilizer type.';

  @override
  String get fertilizerVolumeExample => 'e.g. 100';

  @override
  String get litersUnit => 'liters';

  @override
  String get fertilizerTypeLabel => 'Fertilizer type';

  @override
  String get fertilizerMicro => 'Micro fertilizer';

  @override
  String get fertilizerMacroNpk => 'Macro fertilizer (NPK)';

  @override
  String get fertilizerPotassium => 'Potassium (K)';

  @override
  String get calculateDoseAction => 'Calculate dose';

  @override
  String get enterAquariumVolume => 'Enter the aquarium volume.';

  @override
  String get enterPositiveNumber => 'Enter a number greater than zero.';

  @override
  String get calculatorInvalidValues =>
      'Check the entered values. Tank dimensions and volume must be valid.';

  @override
  String netCapacitySaved(String liters) {
    return 'Saved net capacity: $liters L';
  }

  @override
  String get ammoniaNonDetectableTarget => 'Target: undetectable (0 mg/L)';

  @override
  String get nitriteNonDetectableTarget => 'Target: undetectable (0 mg/L)';

  @override
  String get waterAssessmentNitriteDetected =>
      'NO2 was detected. Nitrite is harmful to fish; verify the reading and respond promptly.';

  @override
  String get waterAssessmentAmmoniaDetected =>
      'NH3/NH4 was detected. Even low levels may be harmful; risk depends on pH and temperature.';

  @override
  String get waterAssessmentReferenceOnly => 'Reference only';

  @override
  String get tdsNoUniversalTarget =>
      'TDS has no universal target; compare it with your livestock and source water.';

  @override
  String get knowledgeBaseAddAquariumPrompt =>
      'Add an aquarium to check species compatibility.';

  @override
  String get diagnoseWithProTooltip => 'PRO diagnostics';

  @override
  String get knowledgeCategoryAlgae => 'Algae';

  @override
  String temperamentLabel(String value) {
    return 'Temperament: $value';
  }

  @override
  String get plantRequirementsTitle => 'Plant requirements';

  @override
  String get lightLabel => 'Light';

  @override
  String get co2Label => 'CO2';

  @override
  String get growthRateLabel => 'Growth rate';

  @override
  String get positionLabel => 'Position';

  @override
  String get algaeSymptomsTitle => 'Symptoms and control';

  @override
  String get causesLabel => 'Causes';

  @override
  String get symptomsLabel => 'Symptoms';

  @override
  String get controlPlanLabel => 'Plan';

  @override
  String get difficultyAdvanced => 'advanced';

  @override
  String get temperamentShoalingPeaceful => 'peaceful, shoaling';

  @override
  String get temperamentShoalingPeacefulFeminine => 'peaceful, shoaling';

  @override
  String get daysUnitShort => 'days';

  @override
  String get weeksUnit => 'weeks';

  @override
  String get monthsUnit => 'months';

  @override
  String recurrenceDayUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String recurrenceWeekUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'weeks',
      one: 'week',
    );
    return '$_temp0';
  }

  @override
  String recurrenceMonthUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'months',
      one: 'month',
    );
    return '$_temp0';
  }

  @override
  String get intervalUnitLabel => 'Unit';

  @override
  String get savedNetCapacityLabel => 'Saved net capacity';

  @override
  String get useSavedNetCapacity => 'Use saved capacity';

  @override
  String get loadSavedNetCapacity => 'Load into calculator';

  @override
  String get applyCalculatorVolume => 'Apply to aquarium';

  @override
  String get upcomingSummaryTitle => 'Plan for the next period';

  @override
  String get oneMonthHorizon => '1 month';

  @override
  String get twoMonthsHorizon => '2 months';

  @override
  String occurrencesCount(int count) {
    return 'Occurrences in period: $count';
  }

  @override
  String get noUpcomingTasksInHorizon =>
      'No occurrences in the selected period.';

  @override
  String get editTankDetails => 'Complete aquarium details';

  @override
  String get temperamentActivePeaceful => 'peaceful, active';

  @override
  String get temperamentTerritorialPeaceful => 'peaceful, territorial';

  @override
  String get temperamentTerritorialMale => 'territorial male';

  @override
  String get lightLow => 'Low';

  @override
  String get lightLowMedium => 'Low to medium';

  @override
  String get lightMedium => 'Medium';

  @override
  String get lightMediumHigh => 'Medium to high';

  @override
  String get co2NotRequired => 'Not required';

  @override
  String get co2Optional => 'Optional';

  @override
  String get co2Recommended => 'Recommended';

  @override
  String get growthSlow => 'Slow';

  @override
  String get growthMedium => 'Medium';

  @override
  String get growthFast => 'Fast';

  @override
  String get plantPositionMiddleRoot => 'Midground / root';

  @override
  String get plantPositionMiddleBackground => 'Midground / background';

  @override
  String get plantPositionMiddle => 'Midground';

  @override
  String get plantPositionBack => 'Background';

  @override
  String get plantPositionFront => 'Foreground';

  @override
  String get plantPositionCarpet => 'Carpet';

  @override
  String get algaeNameBlackBeard => 'Black beard algae';

  @override
  String get algaeNameGreen => 'Green algae';

  @override
  String get algaeNameCyanobacteria => 'Cyanobacteria';

  @override
  String get algaeNameDiatoms => 'Diatoms';

  @override
  String get algaeCauseCo2Fluctuations => 'CO2 fluctuations';

  @override
  String get algaeCausePoorCirculation => 'Poor circulation';

  @override
  String get algaeCauseUnstableFertilization => 'Unstable fertilization';

  @override
  String get algaeCauseExcessLight => 'Excess light';

  @override
  String get algaeCausePo4Deficiency => 'PO4 deficiency';

  @override
  String get algaeCauseUnstableCo2 => 'Unstable CO2';

  @override
  String get algaeCauseNo3Deficiency => 'No NO3';

  @override
  String get algaeCauseStagnantWater => 'Stagnant water';

  @override
  String get algaeCauseOrganicMatter => 'Excess organic matter';

  @override
  String get algaeCauseNewTank => 'New aquarium';

  @override
  String get algaeCauseSilicates => 'Silicates in the water';

  @override
  String get algaeCauseImmatureFilter => 'Immature filter';

  @override
  String get algaeSymptomBlackTufts =>
      'Black or red tufts on leaves and decorations';

  @override
  String get algaeSymptomGreenFilm => 'Green film on glass or spots on leaves';

  @override
  String get algaeSymptomCyanobacteriaMat =>
      'Slimy blue-green layer with a characteristic smell';

  @override
  String get algaeSymptomBrownDust =>
      'Brown dust on glass, substrate and decorations';

  @override
  String get algaeActionStabilizeCo2 =>
      'Stabilize CO2 dosing and improve circulation.';

  @override
  String get algaeActionRemoveAffected =>
      'Remove affected leaves and decorations.';

  @override
  String get algaeActionReduceLight =>
      'Limit lighting to 6–8 hours and observe the tank for a week.';

  @override
  String get algaeActionCleanGlass =>
      'Reduce lighting and clean the glass regularly.';

  @override
  String get algaeActionSupplementPo4 => 'Check PO4 and increase it gradually.';

  @override
  String get algaeActionAddFastPlants =>
      'Increase the mass of fast-growing plants.';

  @override
  String get algaeActionRemoveMat =>
      'Remove the mat mechanically and perform a larger water change.';

  @override
  String get algaeActionRestoreNo3 =>
      'Restore a measurable NO3 level and improve water flow.';

  @override
  String get algaeActionReduceFeeding =>
      'Reduce lighting and feeding until the tank stabilizes.';

  @override
  String get algaeActionCleanDiatoms =>
      'Remove the film during water changes and keep maintenance regular.';

  @override
  String get algaeActionMatureFilter =>
      'Allow the biofilter to mature; do not clean all media at once.';

  @override
  String get algaeActionCheckSilicates =>
      'Check tap-water silicates if the problem persists.';

  @override
  String get substrateActiveSoil => 'Active soil';

  @override
  String get substrateMineral => 'Mineral substrate';

  @override
  String get substrateOther => 'Other';

  @override
  String get changeAlgaePhoto => 'Change algae photo';

  @override
  String get analyzingConditions => 'Analyzing conditions...';

  @override
  String get analyzingAlgaeAndParameters =>
      'Analyzing algae and aquarium parameters...';

  @override
  String algaeDiagnosisTitle(String name) {
    return 'Algae diagnosis: $name';
  }

  @override
  String get actionPlanTitle => 'Action plan';

  @override
  String get scannerAnalyzingPhoto => 'Analyzing photo...';

  @override
  String get scannerAnalyzingSpecies => 'Analyzing fish or plant photo...';

  @override
  String scannerPhotoOpenError(String error) {
    return 'Could not open photo: $error';
  }

  @override
  String get scannerAnalysisTimeout =>
      'Analysis took too long. Check your connection and try again.';

  @override
  String get scannerLockedTitle => 'Unlock the intelligent AI scanner';

  @override
  String get scannerLockedDescription =>
      'PRO analyzes fish health, plant problems and algae from aquarium photos, then suggests practical next steps.';

  @override
  String get scannerUnlockPro => 'Unlock PRO scanner';

  @override
  String get scannerIntro =>
      'Photograph a fish, plant or algae to get a cautious AI assessment and recommended actions.';

  @override
  String get scannerTakePhoto => 'Take a photo';

  @override
  String get scannerChoosePhoto => 'Choose from gallery';

  @override
  String get scannerNoPhotoSelected =>
      'Choose or take an aquarium photo to begin.';

  @override
  String get scannerSelectingPhoto => 'Loading selected photo...';

  @override
  String get scannerAnalyzeAction => 'Analyze photo';

  @override
  String get scannerNewAnalysis => 'Start a new analysis';

  @override
  String get scannerLoadingTitle => 'Analyzing image and aquarium symptoms...';

  @override
  String get scannerLoadingDescription =>
      'The AI is reviewing visible signs. This may take a few moments.';

  @override
  String get scannerErrorTitle => 'Analysis could not be completed';

  @override
  String get scannerTryAgain => 'Try again';

  @override
  String get scannerCameraPermissionDenied =>
      'Camera access is denied. Allow camera access in device settings or choose a photo from the gallery.';

  @override
  String get scannerCameraUnavailable =>
      'The camera is unavailable on this device. Choose a photo from the gallery.';

  @override
  String get scannerPhotoPickerFailure =>
      'The photo could not be selected. Check permissions and try again.';

  @override
  String get scannerInvalidImage =>
      'The selected image is empty or could not be read.';

  @override
  String get scannerUnsupportedImage =>
      'Choose an image in JPEG, PNG, WebP or GIF format.';

  @override
  String get scannerAuthenticationRequired =>
      'Your session has expired. Sign in again and try once more.';

  @override
  String get scannerProRequired =>
      'The AI scanner requires an active PRO plan.';

  @override
  String get scannerBackendConfiguration =>
      'The AI service is not configured correctly at the moment. Please try again later.';

  @override
  String get scannerDebugDetails => 'Diagnostic details';

  @override
  String get scannerApiKeyMissing =>
      'The AI scanner is temporarily unavailable. Please try again later.';

  @override
  String get scannerApiKeyInvalid =>
      'The AI service is temporarily unavailable. Please try again later.';

  @override
  String get scannerNetworkFailure =>
      'Could not connect to the AI service. Check your internet connection and try again.';

  @override
  String get scannerServiceBusy =>
      'The AI service is temporarily busy. Please try again shortly.';

  @override
  String get scannerServiceUnavailable =>
      'The AI service responded but is temporarily unavailable. Please try again shortly.';

  @override
  String get scannerInvalidResponse =>
      'The AI service returned an unreadable result. Try a clearer photo.';

  @override
  String get scannerRequestFailure =>
      'The AI request failed. Please try again.';

  @override
  String get scannerUnexpectedFailure =>
      'An unexpected error occurred while analyzing the photo.';

  @override
  String get scannerImageTooLarge =>
      'The photo is too large to send. Retake it or choose a smaller one.';

  @override
  String get scannerGalleryPermissionDenied =>
      'Photo access is denied. Allow it in device settings or take a photo with the camera.';

  @override
  String get scannerServerError =>
      'The AI scanner server reported an internal error while processing the photo. Try again shortly. If it keeps happening, send the error code to support.';

  @override
  String get scannerOpenSettings => 'Open settings';

  @override
  String scannerErrorCode(String code) {
    return 'Error code: $code';
  }

  @override
  String scannerConfidence(int percent) {
    return 'Confidence: $percent%';
  }

  @override
  String get scannerCategoryFishDisease => 'Possible fish health issue';

  @override
  String get scannerCategoryPlantIssue => 'Plant problem';

  @override
  String get scannerCategoryAlgae => 'Algae';

  @override
  String get scannerCategoryOther => 'General observation';

  @override
  String get scannerCareNotice =>
      'AI guidance is an initial assessment, not a veterinary diagnosis. Confirm symptoms and water parameters before treatment.';

  @override
  String get aiCaseSaveToAquarium => 'Save AI case to aquarium';

  @override
  String get aiCaseLoginRequired => 'Sign in to save a diagnostic case.';

  @override
  String get aiCaseNoAquarium =>
      'Add an aquarium first. The AI case must be assigned to a specific tank.';

  @override
  String get aiCaseScheduleControl => 'Schedule a follow-up';

  @override
  String get aiCaseScheduleControlHint =>
      'The reminder will also appear in the aquarium schedule.';

  @override
  String get aiCaseReminderAfter => 'Follow-up date';

  @override
  String aiCaseReminderDays(int days) {
    return 'in $days days';
  }

  @override
  String aiCaseReminderTitle(String problem) {
    return 'AI analysis follow-up: $problem';
  }

  @override
  String aiCaseReminderBody(String name) {
    return 'Compare the current state with the earlier scan of aquarium “$name”.';
  }

  @override
  String get aiCaseSaved => 'The AI case and photo were saved to the aquarium.';

  @override
  String get aiCaseSavedPhotoPending =>
      'The AI case was saved. The photo has not uploaded yet — check your connection.';

  @override
  String get aiCaseSavedReminderPending =>
      'The case was saved, but the reminder could not be added. Create it later in the schedule.';

  @override
  String aiCaseSaveFailed(String error) {
    return 'Could not save the AI case: $error';
  }

  @override
  String get aiCaseHistoryTitle => 'AI follow-up history';

  @override
  String get aiCaseHistoryEmpty =>
      'No AI cases have been saved for this aquarium.';

  @override
  String get aiCaseHistoryLoadError =>
      'Could not load AI history. Check your connection and try again.';

  @override
  String get aiCaseStatusLabel => 'Case status';

  @override
  String get aiCaseStatusObserving => 'Under observation';

  @override
  String get aiCaseStatusImproving => 'Improving';

  @override
  String get aiCaseStatusResolved => 'Resolved';

  @override
  String aiCaseNextCheck(String date) {
    return 'Planned follow-up: $date';
  }

  @override
  String get aiCaseAddFollowUp => 'Add follow-up';

  @override
  String get aiCaseFollowUpNote => 'Follow-up note';

  @override
  String get aiCaseFollowUps => 'Follow-up checks';

  @override
  String get aiCaseFollowUpSaved => 'The follow-up was saved.';

  @override
  String get aiCaseFollowUpPhotoPending =>
      'The note was saved, but the photo could not upload. Check your connection.';

  @override
  String get aiCaseBefore => 'Initial scan';

  @override
  String get aiCaseAfter => 'Latest follow-up';

  @override
  String get aiCaseSavedPhoto => 'Saved photo';

  @override
  String get purchaseNotConfigured => 'Plan unavailable';

  @override
  String get loadingSubscriptionPrices => 'Loading prices…';

  @override
  String get subscriptionStoreUnavailable =>
      'The store is unavailable. Please try again later.';

  @override
  String get subscriptionPurchasePending =>
      'Waiting for purchase confirmation…';

  @override
  String get subscriptionPurchaseCancelled => 'Purchase cancelled.';

  @override
  String get subscriptionPurchaseFailed => 'Purchase failed. Please try again.';

  @override
  String get mockAiUnavailable =>
      'Demo result. The AI endpoint is unavailable.';

  @override
  String recognizedSpecies(String name) {
    return 'Recognized: $name';
  }

  @override
  String get livestockCompatibilityTitle => 'Livestock compatibility';

  @override
  String get closeAction => 'Close';

  @override
  String compatibilityIncompatibleTemperatureRanges(
    String first,
    String second,
  ) {
    return '$first and $second have no overlapping temperature range.';
  }

  @override
  String get journalSearchHint => 'Search entries, tags and observations';

  @override
  String get newJournalEntry => 'New journal entry';

  @override
  String get galleryAction => 'Gallery';

  @override
  String get cameraAction => 'Camera';

  @override
  String get photoAdded => 'Photo added';

  @override
  String get selectAquariumFirst => 'Select an aquarium first.';

  @override
  String get healthy => 'Healthy';

  @override
  String get reminderOptionsTooltip => 'Reminder options';

  @override
  String get reminderTaskFilter => 'Clean filter';

  @override
  String get partnersTitle => 'Partners and Creators';

  @override
  String get partnersDescription =>
      'Recommended aquarium creators, shops and practical tips.';

  @override
  String get partnersOpen => 'View partners';

  @override
  String get partnersAll => 'All';

  @override
  String get partnersCreators => 'Creators';

  @override
  String get partnersShops => 'Shops';

  @override
  String get partnersEmpty =>
      'Our first creators and partner shops will be available soon.';

  @override
  String get partnersLoadError =>
      'Partners could not be loaded. Check your connection and try again.';

  @override
  String get partnerCreator => 'Creator';

  @override
  String get partnerShop => 'Shop';

  @override
  String get partnerBreeder => 'Breeder';

  @override
  String get partnersPromo => 'Partner offer';

  @override
  String get copyPromoCode => 'Copy code';

  @override
  String get promoCodeCopied => 'The promo code was copied.';

  @override
  String get partnersTip => 'Partner tip';

  @override
  String get partnersOpenWebsite => 'Visit website';

  @override
  String get partnersInvalidLink => 'The partner link could not be opened.';

  @override
  String get moduleVisibilityTitle => 'Customize view';

  @override
  String get moduleVisibilitySubtitle =>
      'Choose modules visible on Dashboard, Journal and Tools.';

  @override
  String get moduleVisibilityDescription =>
      'Turn off modules you do not use. Their data stays saved, and you can restore every module at any time.';

  @override
  String get moduleVisibilityShowAll => 'Show all';

  @override
  String get fertilizerCatalogTitle => 'My fertilizers';

  @override
  String get fertilizerCatalogOpen => 'Open fertilizer catalog';

  @override
  String get fertilizerCatalogSearch => 'Search fertilizers';

  @override
  String get fertilizerCatalogAll => 'All categories';

  @override
  String get fertilizerCatalogEmpty =>
      'No matching fertilizers. Add a product or create one from the calculator.';

  @override
  String get fertilizerCatalogNew => 'New fertilizer';

  @override
  String get fertilizerCatalogName => 'Product name';

  @override
  String get fertilizerCatalogUnit => 'Unit';

  @override
  String get fertilizerCatalogMode => 'Mode';

  @override
  String get fertilizerCatalogBottle => 'Ready-made bottle';

  @override
  String get fertilizerCatalogSolution => 'Calculator solution';

  @override
  String get fertilizerCatalogFromCalculator =>
      'Create from solution calculator';

  @override
  String get fertilizerCatalogSaveCalculation =>
      'Save solution to My fertilizers';

  @override
  String get fertilizerCatalogUseCalculation => 'Use this solution';

  @override
  String get fertilizerCatalogMacro => 'Macro';

  @override
  String get fertilizerCatalogMicro => 'Micro';

  @override
  String get fertilizerCatalogCarbon => 'Carbon';

  @override
  String get fertilizerCatalogConditioner => 'Conditioner';

  @override
  String get fertilizerCatalogOther => 'Other';

  @override
  String get fertilizerCatalogArchive => 'Archive';

  @override
  String get fertilizerCatalogRestore => 'Restore';

  @override
  String get fertilizerCatalogShowArchived => 'Show archived';

  @override
  String get fertilizerCatalogDuplicate => 'Duplicate';

  @override
  String fertilizerCatalogCopyName(String name) {
    return '$name (copy)';
  }

  @override
  String fertilizerCatalogDeletePrompt(String name) {
    return 'Delete \"$name\"? Journal entries will remain unchanged.';
  }

  @override
  String get fertilizerCatalogRequired => 'This field is required.';

  @override
  String fertilizerCatalogTooLong(int count) {
    return 'Maximum $count characters.';
  }

  @override
  String fertilizerCatalogFreeInfo(int count, int limit) {
    return 'Free plan: $count/$limit active items. Archived items do not count. PRO: unlimited catalog and solution calculator. Editing and archiving remain available.';
  }

  @override
  String get fertilizerCatalogLimit =>
      'Active fertilizer limit reached. Archive an item or choose PRO. You can still edit existing entries.';

  @override
  String get fertilizerCatalogProDetails => 'Explore PRO';

  @override
  String get fertilizerCatalogLocal =>
      'Local catalog on this device. Guest data is not automatically transferred to an account.';

  @override
  String get fertilizerCatalogPending =>
      'Saved locally. Changes are waiting to sync.';

  @override
  String get fertilizerCatalogSynced => 'Account catalog — no pending changes.';

  @override
  String fertilizerCatalogError(String error) {
    return 'Catalog error: $error. Changes waiting to sync remain on this device.';
  }

  @override
  String fertilizerCatalogConcentration(String value) {
    return 'Element/ion concentration: $value mg/ml of solution';
  }

  @override
  String fertilizerCatalogNormalized(String value) {
    return '1 ml in 100 l raises concentration by $value mg/l';
  }

  @override
  String get fertilizerCatalogNoSolution =>
      'No linked calculation. Attach parameters using Create from solution calculator.';

  @override
  String get fertScheduleTitle => 'Fertilizer schedule';

  @override
  String get fertScheduleOpen => 'Open schedule';

  @override
  String get fertScheduleTodayTitle => 'To dose today';

  @override
  String get fertScheduleTodayAllDone => 'All doses for today are done.';

  @override
  String fertScheduleTodayDueCount(int count) {
    return 'Due today: $count';
  }

  @override
  String get fertScheduleSkippedWaterChange => 'Skipped — water change day';

  @override
  String get fertScheduleRecord => 'Log dosing';

  @override
  String get fertScheduleRecorded => 'Dosing saved to the journal.';

  @override
  String get fertScheduleQueued =>
      'Saved offline — it will sync once you are online.';

  @override
  String get fertScheduleJournalTitle => 'Scheduled fertilizing';

  @override
  String get fertScheduleWeeklyTitle => 'Weekly summary';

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
    return 'Total: $value';
  }

  @override
  String get fertScheduleWeeklyNote =>
      'Plan for the next 7 days. Water change skips are not projected.';

  @override
  String get fertScheduleEntriesTitle => 'Schedule items';

  @override
  String get fertScheduleEmpty =>
      'This tank has no fertilizer schedule yet. Add the first item or copy a schedule from another tank.';

  @override
  String get fertScheduleAdd => 'Add item';

  @override
  String get fertScheduleEdit => 'Edit item';

  @override
  String get fertScheduleCopy => 'Copy schedule from another tank';

  @override
  String get fertScheduleCopyPick => 'Choose the source tank';

  @override
  String get fertScheduleCopyNoTanks =>
      'There are no other tanks to copy from.';

  @override
  String fertScheduleCopied(int count) {
    return 'Items copied: $count';
  }

  @override
  String get fertScheduleCadence => 'Frequency';

  @override
  String get fertScheduleDaily => 'Daily';

  @override
  String get fertScheduleEveryNDaysOption => 'Every N days';

  @override
  String fertScheduleEveryNDays(int count) {
    return 'Every $count days';
  }

  @override
  String get fertScheduleWeekdays => 'Selected weekdays';

  @override
  String get fertScheduleInterval => 'Interval in days';

  @override
  String get fertScheduleDose => 'Dose';

  @override
  String get fertScheduleFertilizer => 'Fertilizer from catalog';

  @override
  String get fertScheduleFertilizerManual => 'Other — type a name';

  @override
  String get fertScheduleSkipOnWaterChange => 'Skip on water change days';

  @override
  String get fertScheduleInvalidDose => 'Enter a dose above 0 (max 10000).';

  @override
  String get fertScheduleInvalidInterval => 'Enter 1 to 365 days.';

  @override
  String get fertScheduleWeekdaysRequired => 'Select at least one day.';

  @override
  String get fertScheduleQuickDose => 'Quick dose edit';

  @override
  String get fertSchedulePaused => 'Paused';

  @override
  String fertScheduleLastApplied(String date) {
    return 'Last: $date';
  }

  @override
  String fertScheduleDeletePrompt(String name) {
    return 'Remove “$name” from the schedule? Journal entries stay.';
  }

  @override
  String get fertScheduleAllTanksTitle => 'Fertilizing today';

  @override
  String get fertScheduleAllTanksDescription =>
      'Today\'s doses across all tanks, logged to the journal.';

  @override
  String get fertScheduleNoTanks => 'Add an aquarium to plan fertilizing.';

  @override
  String get fertScheduleNothingToday => 'Nothing to dose today.';

  @override
  String get fertScheduleCopyProInfo =>
      'PRO: copy a ready schedule to another tank in one tap.';

  @override
  String get careScheduleTitle => 'Water change schedule';

  @override
  String get careNoSchedule => 'No water change schedule';

  @override
  String get careNoScheduleHint =>
      'For tanks run without water changes: no water change reminders and no skipped doses.';

  @override
  String get careIntervalLabel => 'Every how many days (1–30)';

  @override
  String careIntervalDays(int days) {
    return 'Every $days days';
  }

  @override
  String get careIntervalDaily => 'Every day';

  @override
  String get careIntervalError => 'Enter a number of days from 1 to 30';

  @override
  String get careStartDay => 'Water change day';

  @override
  String get careReminderTime => 'Reminder time';

  @override
  String get careFixedCycle => 'Fixed cycle from the chosen day';

  @override
  String get careFixedCycleHint =>
      'PRO: dates stay put when a change happens earlier or later.';

  @override
  String get careWaterReminders => 'Water change reminder';

  @override
  String get careFertilizerReminders => 'Grouped fertilizing reminder';

  @override
  String get careFertilizerTime => 'Fertilizing reminder time';

  @override
  String get careFreeNote =>
      'Free plan: reminders for the active tank. PRO: reminders for every tank and a fixed water change cycle.';

  @override
  String get careSaved => 'Schedule saved.';

  @override
  String get careSavedOffline =>
      'Schedule saved on this device. It will sync once you are back online.';

  @override
  String careNextChange(String date) {
    return 'Next water change: $date';
  }

  @override
  String careOverdueSince(String date) {
    return 'Water change overdue since $date';
  }

  @override
  String get careDefaultSchedule =>
      'No schedule set – the dashboard assumes a change every 7 days.';

  @override
  String get careEditSchedule => 'Edit schedule';

  @override
  String careAfterSaveNext(String date) {
    return 'Next water change: $date';
  }

  @override
  String get careAfterSaveNoSchedule =>
      'This tank has no water change schedule – no next date is planned.';

  @override
  String careSkippedFertilizers(String names) {
    return 'Skipped today (water change day): $names';
  }

  @override
  String get careFertilizerNotificationTitle => 'Fertilizing today';

  @override
  String careWaterNotificationTitle(String tank) {
    return 'Water change: $tank';
  }

  @override
  String get careWaterNotificationBody =>
      'Time for a water change. Tap to log it.';

  @override
  String get careRemindersAction => 'Reminders and water changes';

  @override
  String get plantScanGoalLabel => 'Scan goal';

  @override
  String get plantScanGoalIdentify => 'Species';

  @override
  String get plantScanGoalDiagnose => 'Diagnosis';

  @override
  String get plantScanGoalBoth => 'Both';

  @override
  String get plantScanGoalIdentifyHint =>
      'AI identifies the fish, invertebrate or plant species and lists possible alternatives.';

  @override
  String get plantScanGoalDiagnoseHint =>
      'AI checks condition: signs of disease and parasites in fish, deficiencies, algae and leaf loss in plants.';

  @override
  String get plantScanGoalBothHint =>
      'Species and condition shown in separate result sections.';

  @override
  String get plantScanIntro =>
      'Take a clear photo of a fish or plant in good light and pick the scan goal before analysis.';

  @override
  String get plantScanSpeciesSection => 'Identified species';

  @override
  String get plantScanDiagnosisSection => 'Diagnosis and condition';

  @override
  String get plantScanQuickActionsSection => 'Quick actions';

  @override
  String get plantScanAlternatives => 'Other possible species';

  @override
  String get plantScanNoSpecies =>
      'The species could not be identified reliably. Try a closer photo.';

  @override
  String get plantScanNoDiagnosis =>
      'The answer contains no condition assessment.';

  @override
  String get plantScanConditionHealthy => 'Looks healthy';

  @override
  String get plantScanConditionMinor => 'Minor issues';

  @override
  String get plantScanConditionAttention => 'Needs attention';

  @override
  String get plantScanConditionUnknown => 'Condition unclear';

  @override
  String get plantScanIssueDeficiency => 'Deficiencies';

  @override
  String get plantScanIssueAlgae => 'Algae';

  @override
  String get plantScanIssueLeafLoss => 'Leaf loss';

  @override
  String get plantScanIssuePest => 'Pests / parasites';

  @override
  String get plantScanIssueOther => 'Other observations';

  @override
  String get plantScanNoIssues => 'No clear problems detected.';

  @override
  String get plantScanRecommendedActions => 'Recommended actions';

  @override
  String get plantScanPinToTank => 'Pin to tank';

  @override
  String get plantScanOpenCalculator => 'Fertilizer calculator';

  @override
  String get plantScanOpenSchedule => 'Fertilizing schedule';

  @override
  String get plantScanOpenWaterParameters => 'Water parameters';

  @override
  String get plantScanOpenStocking => 'Stocking';

  @override
  String plantScanPinned(String tank) {
    return 'Scan pinned to “$tank”.';
  }

  @override
  String get plantScanPinMonitor =>
      'Monitor the problem (AI case and reminder)';

  @override
  String get plantScanNote => 'Note';

  @override
  String get plantScanDemoBadge => 'Demo result';

  @override
  String plantScanQuotaFree(int remaining, int limit) {
    return 'Free plan: $remaining of $limit scans left this week';
  }

  @override
  String plantScanQuotaRenews(String date) {
    return 'Next free scan: $date';
  }

  @override
  String get plantScanQuotaPro => 'PRO: unlimited scans';

  @override
  String get plantScanQuotaExhaustedTitle =>
      'This week\'s free scan has been used';

  @override
  String get plantScanProBenefits =>
      'PRO: unlimited scans, full history with thumbnails and comparison over time.';

  @override
  String get plantScanSeePro => 'See PRO benefits';

  @override
  String plantScanFreeLimitReached(String date) {
    return 'This week\'s free scan has already been used. Next one: $date.';
  }

  @override
  String get plantScanFreeLimitReachedNoDate =>
      'This week\'s free scan has already been used.';

  @override
  String get plantScanHistoryTitle => 'Scan history';

  @override
  String get plantScanHistoryEmpty =>
      'No saved scans yet. Results are saved automatically when you are signed in.';

  @override
  String get plantScanHistoryLoadError => 'Could not load scan history.';

  @override
  String plantScanHistoryOlder(int count) {
    return 'Older scans ($count)';
  }

  @override
  String get plantScanHistoryAllTanks => 'All tanks';

  @override
  String get plantScanNoTank => 'No tank';

  @override
  String get plantScanCompare => 'Compare over time';

  @override
  String get plantScanCompareTitle => 'Scan comparison';

  @override
  String get plantScanCompareNeedsTwo =>
      'At least two scans are needed for a comparison.';

  @override
  String get plantScanEarlier => 'Earlier';

  @override
  String get plantScanLater => 'Later';

  @override
  String get plantScanEditNote => 'Edit note';

  @override
  String get plantScanNoteSaved => 'Note saved.';

  @override
  String get plantScanResultUnavailable =>
      'This scan result is unavailable (old or incomplete entry).';

  @override
  String get plantScanSaveFailed =>
      'Could not save. Check your connection and try again.';

  @override
  String get plantScanLoginForHistory => 'Sign in to keep a scan history.';

  @override
  String get plantScanClose => 'Close';

  @override
  String fertilizerCatalogDescription(int limit) {
    return 'Your products and recipes. Up to $limit active items for free; archiving and editing remain available.';
  }

  @override
  String fertilizerCatalogOverLimit(int count, int limit) {
    return 'You have $count active items from before the limit changed. All of them stay viewable, editable and archivable. You can add a new item once fewer than $limit are active.';
  }

  @override
  String get fertilizerCatalogErrorGeneric =>
      'The catalog operation failed. Changes waiting to sync remain on this device.';

  @override
  String plantScanHistoryFreeHint(int count) {
    return 'The Free plan shows full cards for the $count latest scans. Open older ones from the list below.';
  }

  @override
  String get proActivationFailedGeneric =>
      'We couldn\'t confirm the purchase. If you were charged, use “Restore purchases” or try again later.';

  @override
  String get proRestorePurchases => 'Restore purchases';

  @override
  String get proRestoreInProgress => 'Checking purchases…';

  @override
  String get proRestoreNothingFound =>
      'No active PRO purchases were found for this store account.';

  @override
  String get proRestoreFailed =>
      'Couldn\'t restore purchases. Check your connection and try again.';

  @override
  String get proActiveTitle => 'Aquarist PRO is active';

  @override
  String get proActiveDescription =>
      'You have access to all PRO features. Thank you for your support!';

  @override
  String get proFreeStatusTitle => 'You are on the Free plan';

  @override
  String get proFreeStatusDescription =>
      'Core features are free with no time limit. PRO removes limits and adds advanced tools.';

  @override
  String get proDataNeverBlocked =>
      'Your data always stays available: you can view, edit and archive existing entries on any plan, even above the Free limit.';

  @override
  String get proNoAdsNote =>
      'The app shows no ads — neither on Free nor on PRO.';

  @override
  String get proBenefitsTitle => 'PRO benefits';

  @override
  String get proBenefitsSubtitle => 'Plan comparison, purchase and restore';

  @override
  String get proChoosePlan => 'Choose a PRO plan';

  @override
  String get planCompareTitle => 'Plan comparison';

  @override
  String get planCompareFeature => 'Feature';

  @override
  String get planUnlimited => 'Unlimited';

  @override
  String get planIncluded => 'Included';

  @override
  String get planNotIncluded => 'Not included';

  @override
  String get planRowAquariums => 'Aquariums';

  @override
  String planRowAquariumsFree(int limit) {
    return 'Up to $limit';
  }

  @override
  String get planRowCatalog => 'Fertilizer catalog';

  @override
  String planRowCatalogFree(int limit) {
    return 'Up to $limit active items';
  }

  @override
  String get planRowCatalogPro => 'Unlimited + import from calculator';

  @override
  String get planRowSolutionCalculator => 'Fertilizer and solution calculator';

  @override
  String get planRowSchedules => 'Fertilizing schedules';

  @override
  String get planRowSchedulesFree => 'For every tank';

  @override
  String get planRowSchedulesPro => '+ copy between tanks';

  @override
  String get planRowReminders => 'Reminders';

  @override
  String planRowRemindersFree(int limit) {
    return 'Active tank, up to $limit journal reminders';
  }

  @override
  String get planRowRemindersPro =>
      'All tanks\nRecurring alerts\nWater-change cycles';

  @override
  String get planRowScanner => 'AI scanner';

  @override
  String planRowScannerFree(int scans, int days, int entries) {
    return '$scans scan per $days days\n$entries full history cards';
  }

  @override
  String get planRowScannerPro =>
      'Unlimited scans\nFull history\nComparison over time';

  @override
  String get planRowPhotos => 'Photo journal';

  @override
  String planRowPhotosFree(int limit) {
    return 'Up to $limit photos per tank';
  }

  @override
  String get planRowAtlas => 'Species atlas and tank diagnostics';

  @override
  String get planRowReports => 'PDF reports';

  @override
  String get planRowSharing => 'Sharing result cards';

  @override
  String get shareSummaryAction => 'Share result';

  @override
  String get shareSummaryPreviewTitle => 'Card preview';

  @override
  String get shareSummaryFailed =>
      'Couldn\'t share the card. Please try again.';

  @override
  String get shareSummaryTextOnly =>
      'Couldn\'t prepare the image — shared as text instead.';

  @override
  String get plantScanShareTitle => 'AI scan result';

  @override
  String calculatorShareConcentrationPerMl(String element) {
    return '$element per 1 ml';
  }

  @override
  String get adminTicketStatusField => 'Ticket status';

  @override
  String get adminReplyNotSent => 'Not sent';

  @override
  String get adminReplyNotSentHint => 'The user has not received a reply yet.';

  @override
  String get adminReplyUnsaved => 'Unsaved changes';

  @override
  String get adminReplyUnsavedHint =>
      'Save the ticket so the user can see your changes.';

  @override
  String adminReplySentAt(String date) {
    return 'Sent: $date';
  }

  @override
  String adminReplySentApprox(String date) {
    return 'Sent (based on last update): $date';
  }

  @override
  String adminReplyRead(String date) {
    return 'Read: $date';
  }

  @override
  String get adminReplyUnread => 'Not read yet';

  @override
  String get adminTicketSavedState => 'Saved';

  @override
  String get adminTicketDevice => 'Device and app';

  @override
  String get adminAppVersion => 'App version';

  @override
  String get adminPlatform => 'Platform';

  @override
  String get adminDeviceModel => 'Device';

  @override
  String get adminUsageSummary => 'Usage';

  @override
  String adminTanksCount(int count) {
    return 'Tanks: $count';
  }

  @override
  String get adminTicketUserUnavailable => 'User account data unavailable.';

  @override
  String get adminActivitySegment => 'Activity';

  @override
  String get adminSegmentRegular => 'Regular';

  @override
  String get adminSegmentOccasional => 'Occasional';

  @override
  String get adminSegmentOneTime => 'One-time';

  @override
  String get adminSegmentNew => 'New';

  @override
  String get adminSegmentUnknown => 'No data';

  @override
  String get adminSummaryAll => 'All';

  @override
  String get adminSummaryRegular => 'Regular';

  @override
  String get adminSummaryOccasional => 'Occasional';

  @override
  String get adminSummaryOneTime => 'One-time';

  @override
  String get adminSummaryNew => 'New';

  @override
  String adminActiveDays(int count) {
    return 'Active days: $count';
  }

  @override
  String adminActiveDaysEstimated(int count) {
    return 'Active days: ~$count (estimate for an older account)';
  }

  @override
  String get adminSortActivity => 'Activity';

  @override
  String get adminNoUsersInSegment => 'No users in this segment.';

  @override
  String adminSegmentLegend(int newDays, int regularDays, int recentDays) {
    return 'New: account younger than $newDays days. Regular: at least $regularDays active days and activity within the last $recentDays days. One-time: 1 active day. Occasional: everyone else.';
  }

  @override
  String get adminPaywallStatsTitle => 'PRO paywall: opens and clicks';

  @override
  String adminPaywallRangeDays(int days) {
    return '$days days';
  }

  @override
  String get adminPaywallLoadError =>
      'Could not load paywall statistics. Check your connection and try again.';

  @override
  String get adminPaywallEmpty => 'No paywall opens in the selected period.';

  @override
  String get adminPaywallFootnote =>
      'Days are counted in UTC. Click = PRO purchase started. CTR = clicks / opens.';

  @override
  String get adminPaywallSource => 'Source';

  @override
  String get adminPaywallViews => 'Opens';

  @override
  String get adminPaywallClicks => 'Clicks';

  @override
  String get adminPaywallCtr => 'CTR';

  @override
  String get adminPaywallTotal => 'Total';

  @override
  String get adminPaywallSourceAiScanner => 'AI scanner';

  @override
  String get adminPaywallSourceFertilizerCatalog => 'Fertilizer catalog';

  @override
  String get adminPaywallSourceFertilizerSchedule => 'Fertilizer schedule';

  @override
  String get adminPaywallSourceWaterChangeSchedule => 'Water change schedule';

  @override
  String get adminPaywallSourceProfileBanner => 'Profile / PRO banner';

  @override
  String get adminPaywallSourceOther => 'Other';

  @override
  String get reviewRateAppTitle => 'Rate the app';

  @override
  String get reviewRateAppSubtitle =>
      'Share your honest feedback in the store — every review helps us improve';

  @override
  String get reviewPromptsToggleTitle => 'Review requests';

  @override
  String get reviewPromptsToggleSubtitle =>
      'Rarely, after a successful action (at most once every 90 days). Turn off to never be asked again.';

  @override
  String get reviewStoreOpenFailed =>
      'Could not open the store. Please try again later.';

  @override
  String get reactivationReminderToggleTitle => 'Reminder after a longer break';

  @override
  String get reactivationReminderToggleSubtitle =>
      'One gentle tank-care reminder after about 18 days away from the app — at most once every 30 days, and it goes quiet after 2 unopened ones.';

  @override
  String reactivationNotificationTitle(String tank) {
    return '$tank: time for a tank check-up';
  }

  @override
  String reactivationNotificationBodyWaterChange(int days) {
    return 'It has been $days days since the last water change. Check the water parameters and plan a water change.';
  }

  @override
  String get reactivationNotificationBodyGeneric =>
      'Take a look at your tank: check the water parameters, plant condition and the next water change.';

  @override
  String get quickSlotFertilizingToday => 'Dosing today';

  @override
  String get quickSlotCalculators => 'Calculators';

  @override
  String get quickSlotFertilizerCatalog => 'My fertilizers';

  @override
  String get quickSlotPhotoJournal => 'Photo journal';

  @override
  String get quickSlotReminders => 'Reminders';

  @override
  String get quickSlotVacationMode => 'Vacation mode';

  @override
  String get quickSlotAquarium => 'My tank';

  @override
  String get quickSlotCustomize => 'Customize the 6th tile';

  @override
  String get quickSlotSheetTitle => '6th Quick actions tile';

  @override
  String get quickSlotSheetSubtitle =>
      'Choose which screen the last tile opens.';

  @override
  String get quickSlotFreeHint =>
      'In the Free plan the last tile is a safe default shortcut. With PRO you can swap it for another screen.';

  @override
  String get quickSlotDefaultBadge => 'Default';

  @override
  String get quickSlotProHeadline => 'Personalize Quick actions with PRO';

  @override
  String quickSlotSaved(String label) {
    return 'Shortcut saved: $label';
  }

  @override
  String get faqFertilizerCatalogTitle =>
      'How many fertilizers can I save in the catalog?';

  @override
  String faqFertilizerCatalogAnswer(int limit) {
    return 'In the Free plan the “My fertilizers” catalog holds $limit active items; archived items don\'t count towards the limit. PRO has no limit. You can always edit and archive existing fertilizers — even if you have more than the Free limit.';
  }

  @override
  String get proRestoreUnavailableHint =>
      'Restoring purchases works in the app installed from Google Play or the App Store.';

  @override
  String get appVersionDetailsTitle => 'Technical details';

  @override
  String get appVersionDetailsHint => 'Show version details';

  @override
  String get appVersionLabel => 'Version';

  @override
  String get appBuildNumberLabel => 'Build number';

  @override
  String get appPackageNameLabel => 'Package ID';

  @override
  String get adminReplyReadUnknown => 'No read receipt (older ticket)';

  @override
  String get communityOpenImage => 'Open photo in full screen';

  @override
  String get adminPromoTitle => 'Global PRO promotion';

  @override
  String get adminPromoDescription =>
      'Unlocks PRO features for all users (current and new) in the selected window. It does not change accounts or Google Play subscriptions.';

  @override
  String get adminPromoEnabled => 'Enable promotion';

  @override
  String get adminPromoStart => 'From';

  @override
  String get adminPromoEnd => 'Until';

  @override
  String get adminPromoBannerLabel => 'Banner text (optional)';

  @override
  String get adminPromoBannerHint => 'e.g. Holiday gift: PRO is on us!';

  @override
  String get adminPromoSaved => 'Promotion settings saved';

  @override
  String adminPromoSaveError(String error) {
    return 'Could not save the promotion: $error';
  }

  @override
  String get adminPromoInvalidRange =>
      'The “Until” date must be later than the “From” date.';

  @override
  String get adminPromoStatusActive => 'Active now';

  @override
  String get adminPromoStatusScheduled => 'Scheduled';

  @override
  String get adminPromoStatusEnded => 'Ended';

  @override
  String get adminPromoStatusOff => 'Off';

  @override
  String promoBannerDefault(String date) {
    return 'Promotion: all PRO features unlocked until $date';
  }

  @override
  String get promoActiveTitle => 'PRO promotion active';

  @override
  String promoActiveDescription(String date) {
    return 'PRO features are unlocked until $date. Your data and any subscription stay unchanged.';
  }

  @override
  String get fertScheduleStartDate => 'Start date';

  @override
  String fertScheduleStartsOn(String date) {
    return 'Starts $date';
  }

  @override
  String fertCalendarPlannedDose(String dose) {
    return 'Planned dose: $dose';
  }

  @override
  String get partnerTagRootTabs => 'Root tabs';

  @override
  String get partnerTagMicroFertilizer => 'Micro fertilizers';

  @override
  String get partnerTagMacroFertilizer => 'Macro fertilizers';

  @override
  String get partnerTagWaterTests => 'Water tests';

  @override
  String get partnerTagAlgaeControl => 'Algae control';

  @override
  String get partnerTagCo2Accessories => 'CO₂ accessories';

  @override
  String get partnerTagBacteriaStarter => 'Bacteria starters';

  @override
  String get partnerTagWaterConditioner => 'Water conditioners';

  @override
  String get partnerOffersSectionTitle => 'Recommended products';

  @override
  String get partnerOffersDisclosure =>
      'Partner links – purchases support app development at no extra cost to you.';

  @override
  String partnerOfferCodeCopied(String code) {
    return 'Code $code copied. Opening the shop…';
  }

  @override
  String get partnerOfferLinkFailed => 'Could not open the partner link.';

  @override
  String get partnerOfferOpenShop => 'View in shop';

  @override
  String get partnerOfferProDiscountDefault => 'PRO discount';

  @override
  String partnerOfferCodeLabel(String code) {
    return 'PRO code: $code';
  }

  @override
  String get partnerOfferCopyAndOpen => 'Copy code and open shop';

  @override
  String get partnerOfferProHook =>
      'With Akwarysta PRO you also get a discount code';

  @override
  String get partnerCouponsTitle => 'Partner discount codes';

  @override
  String get partnerCouponsDescriptionPro =>
      'Your discount codes in partner shops. The code is copied automatically before the shop opens.';

  @override
  String get partnerCouponsDescriptionFree =>
      'PRO unlocks discount codes at partner shops. Shop links also work in the Free plan.';

  @override
  String get partnerCouponsUnlock => 'Unlock codes with PRO';

  @override
  String get waterAdvisorTitle => 'AI water advisor';

  @override
  String get waterAdvisorEntryTitle => 'Analyze parameters with AI';

  @override
  String get waterAdvisorEntrySubtitle =>
      'Review of your latest measurements with concrete next steps.';

  @override
  String get waterAdvisorEntryNoData =>
      'Add a water measurement to use the AI analysis.';

  @override
  String waterAdvisorIntro(int count) {
    return 'The analysis uses the latest measurements of this tank: $count (max 6).';
  }

  @override
  String get waterAdvisorQuotaFree =>
      'Free: 1 analysis per week · PRO: unlimited';

  @override
  String waterAdvisorQuotaNext(String date) {
    return 'Next free analysis: $date. Unlimited with PRO.';
  }

  @override
  String get waterAdvisorQuotaPro => 'PRO: unlimited analyses';

  @override
  String get waterAdvisorAnalyze => 'Analyze parameters';

  @override
  String get waterAdvisorAnalyzeAgain => 'Analyze again';

  @override
  String get waterAdvisorLoading => 'Analyzing measurements…';

  @override
  String get waterAdvisorNoData =>
      'No measurements to analyze. Add at least one water measurement.';

  @override
  String get waterAdvisorFairUse =>
      'Daily analysis limit reached. Please try again tomorrow.';

  @override
  String get waterAdvisorFreeLimit =>
      'You have used this week\'s free analysis. PRO gives you unlimited analyses.';

  @override
  String waterAdvisorFreeLimitUntil(String date) {
    return 'You have used your free analysis. The next one is available $date. PRO gives you unlimited analyses.';
  }

  @override
  String get waterAdvisorUnlockPro => 'Unlock unlimited with PRO';

  @override
  String get waterAdvisorStatusOptimal => 'Optimal';

  @override
  String get waterAdvisorStatusAttention => 'Needs attention';

  @override
  String get waterAdvisorStatusCritical => 'Critical';

  @override
  String get waterAdvisorFindingsTitle => 'Key findings';

  @override
  String get waterAdvisorActionsTitle => 'Recommended steps';

  @override
  String get waterAdvisorDisclaimer =>
      'The AI analysis is for guidance only and may be wrong. In emergencies (dying fish, high NO₂/NH₃) do a water change and consult an expert.';

  @override
  String get adminPartnerOffersTab => 'Offers & codes';

  @override
  String adminPartnerOffersSummary(int total, int active) {
    return 'Offers: $total · active: $active';
  }

  @override
  String get adminPartnerOffersAdd => 'Add offer';

  @override
  String get adminPartnerOffersAllLocales => 'All languages';

  @override
  String get adminPartnerOffersEmpty => 'No partner offers for this filter.';

  @override
  String adminPartnerOfferPriorityShort(int priority) {
    return 'priority $priority';
  }

  @override
  String get adminPartnerOfferEdit => 'Edit';

  @override
  String get adminPartnerOfferDelete => 'Delete';

  @override
  String get adminPartnerOfferDeleteTitle => 'Delete offer?';

  @override
  String adminPartnerOfferDeleteMessage(String title) {
    return 'The offer \"$title\" will disappear from the app for all users.';
  }

  @override
  String get adminPartnerOfferDeleted => 'Offer deleted.';

  @override
  String get adminPartnerOfferSaved => 'Offer saved.';

  @override
  String adminPartnerOfferSaveError(String error) {
    return 'Could not save the offer: $error';
  }

  @override
  String get adminPartnerOfferNewTitle => 'New partner offer';

  @override
  String get adminPartnerOfferEditTitle => 'Edit partner offer';

  @override
  String get adminPartnerOfferFieldTitle => 'Title';

  @override
  String get adminPartnerOfferFieldSubtitle => 'Subtitle (optional)';

  @override
  String get adminPartnerOfferFieldPartner => 'Partner name';

  @override
  String get adminPartnerOfferFieldUrl => 'Link (https://)';

  @override
  String get adminPartnerOfferFieldCta => 'Button label (optional)';

  @override
  String get adminPartnerOfferFieldLocale => 'Offer language';

  @override
  String get adminPartnerOfferFieldTags => 'Tags (when to show the offer)';

  @override
  String get adminPartnerOfferFieldCoupon => 'PRO discount code (optional)';

  @override
  String get adminPartnerOfferCouponHint =>
      'The code is saved in uppercase without surrounding spaces.';

  @override
  String get adminPartnerOfferFieldDiscount => 'Discount label (e.g. -10%)';

  @override
  String get adminPartnerOfferFieldPriority => 'Priority';

  @override
  String get adminPartnerOfferPriorityHint =>
      'Higher priority = shown first (default 10).';

  @override
  String get adminPartnerOfferPriorityInvalid => 'Enter a whole number.';

  @override
  String get adminPartnerOfferFieldActive => 'Active';

  @override
  String get adminPartnerOfferRequired => 'Required field.';

  @override
  String get adminPartnerOfferUrlInvalid =>
      'The link must start with https:// and contain no spaces.';

  @override
  String get adminPartnerOfferTagsRequired => 'Pick at least one tag.';

  @override
  String get adminPartnerOfferPreviewPro => 'Preview: PRO user';

  @override
  String get adminPartnerOfferPreviewFree => 'Preview: Free user';

  @override
  String get signInWithApple => 'Sign in with Apple';

  @override
  String get appleSignInFailed =>
      'Sign in with Apple failed. Please try again.';

  @override
  String get proAutoRenewDisclosureAppStore =>
      'The monthly and yearly plans are auto-renewing subscriptions charged at the price shown for each period until you turn off auto-renew at least 24 hours before the end of the current period. Payment is charged to your Apple ID account at confirmation of purchase. Manage or cancel your subscription in your App Store account settings. The lifetime plan is a one-time payment that does not renew.';

  @override
  String get proAutoRenewDisclosureGooglePlay =>
      'The monthly and yearly plans are auto-renewing subscriptions charged at the price shown for each period until you cancel. Payment is charged to your Google Play account at confirmation of purchase. Manage or cancel your subscription in Google Play (Payments & subscriptions → Subscriptions). The lifetime plan is a one-time payment that does not renew.';

  @override
  String get legalPrivacyPolicy => 'Privacy Policy';

  @override
  String get legalTermsOfUse => 'Terms of Use (EULA)';

  @override
  String get legalPrivacyPolicySubtitle =>
      'How we process and protect your data';

  @override
  String get legalTermsOfUseSubtitle =>
      'Terms for using the app and subscriptions';

  @override
  String get legalLinkOpenFailed => 'Couldn\'t open the link.';

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String get deleteAccountSubtitle =>
      'Permanently delete your account and all saved data';

  @override
  String get deleteAccountConfirmTitle => 'Delete your account?';

  @override
  String get deleteAccountConfirmBody =>
      'Your account and all data (tanks, journal, fertilizers, schedules, scans, photos and support tickets) will be permanently deleted. This cannot be undone.';

  @override
  String get deleteAccountSubscriptionNote =>
      'Deleting your account does not cancel a store subscription. If you have an active PRO subscription, cancel it in the App Store or Google Play.';

  @override
  String get deleteAccountConfirmAction => 'Delete permanently';

  @override
  String get deleteAccountInProgress => 'Deleting account…';

  @override
  String get deleteAccountSuccess => 'Your account has been deleted.';

  @override
  String get deleteAccountFailed =>
      'Couldn\'t delete your account. Please try again later.';

  @override
  String get faqSubscriptionAnswerAppStore =>
      'Cancel or change your PRO subscription in iPhone Settings (your name → Subscriptions) or in the App Store. The app shows no ads in either the Free or the PRO plan. If you go back to Free, your data stays: you can still view, edit and archive tanks, fertilizers, scans and entries — limits only apply to adding new items.';

  @override
  String get journalTypeAi => 'AI';

  @override
  String aiJournalAdvisorTitle(String headline) {
    return 'AI Advisor: $headline';
  }

  @override
  String aiJournalScanTitle(String headline) {
    return 'AI Scanner: $headline';
  }

  @override
  String aiJournalSaved(String tank) {
    return 'Analysis saved to the journal: $tank.';
  }

  @override
  String get aiJournalSaveFailed =>
      'Couldn\'t save the analysis to the journal.';

  @override
  String get plantScanAutoJournal => 'Save the analysis to the journal';

  @override
  String plantScanAutoJournalTank(String tank) {
    return 'Tank: $tank';
  }

  @override
  String get plantScanSaveToJournal => 'Save to journal';

  @override
  String get plantScanPickTank => 'Choose a tank';

  @override
  String get widgetFertTitle => 'Fertilizing';

  @override
  String get widgetFertDone => 'All doses given';

  @override
  String get widgetFertNone => 'No doses today';

  @override
  String get widgetFertSkipped => 'Skipped today — water change';

  @override
  String get widgetFertNoSchedule => 'No fertilizer schedule yet';

  @override
  String get widgetFertNoTank => 'Add an aquarium in the app';

  @override
  String widgetFertNext(String date) {
    return 'Next: $date';
  }

  @override
  String get widgetFertTomorrow => 'tomorrow';

  @override
  String widgetFertMore(int count) {
    return '+$count more';
  }

  @override
  String get widgetFertConfirm => 'Confirm';

  @override
  String get widgetFertOpen => 'Open';

  @override
  String get widgetFertStale => 'Open the app to refresh';

  @override
  String get shareAsImageAction => 'Share as image';

  @override
  String get shareCardTankKicker => 'My tank';

  @override
  String get shareCardDiagnosisKicker => 'AI diagnosis';

  @override
  String get shareCardParametersTitle => 'Latest water parameters';

  @override
  String shareCardMeasuredAt(String date) {
    return 'Measured: $date';
  }

  @override
  String get shareCardNoParameters => 'No water measurements yet';

  @override
  String get shareCardStatusLabel => 'Status';

  @override
  String get shareCardStatusOk => 'OK';

  @override
  String get shareCardStatusAttention => 'Attention';

  @override
  String get shareCardRecommendationsTitle => 'Key recommendations';

  @override
  String get shareCardAiDisclaimer => 'AI analysis is for guidance only';
}
