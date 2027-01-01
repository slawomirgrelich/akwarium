import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/main.dart';
import 'package:akwarium/models/aquarium_model.dart';
import 'package:akwarium/models/water_parameter_config.dart';
import 'package:akwarium/screens/journal_and_reminders_screen.dart';
import 'package:akwarium/services/experience_mode_controller.dart';
import 'package:akwarium/services/locale_controller.dart';
import 'package:akwarium/services/module_visibility_controller.dart';
import 'package:akwarium/services/pro_access_service.dart';
import 'package:akwarium/services/theme_controller.dart';
import 'package:akwarium/widgets/pro_paywall_dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'German is generated and can be persisted as the app language',
    () async {
      expect(AppLocalizations.supportedLocales, contains(const Locale('de')));
      final l10n = await AppLocalizations.delegate.load(const Locale('de'));
      expect(l10n.german, 'Deutsch (DE)');

      SharedPreferences.setMockInitialValues({
        LocaleController.localeKey: 'de',
      });
      final preferences = await SharedPreferences.getInstance();
      final controller = LocaleController(preferences: preferences);
      addTearDown(controller.dispose);
      await controller.init();

      expect(controller.locale, const Locale('de'));
      await controller.setLocale(const Locale('en'));
      expect(preferences.getString(LocaleController.localeKey), 'en');
    },
  );

  testWidgets('profile picker exposes Polish, English and German', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final locale = LocaleController(preferences: preferences);
    final theme = ThemeController(preferences: preferences);
    final pro = ProAccessService(preferences: preferences);
    final experience = ExperienceModeController(preferences: preferences);
    final aquarium = AquariumProvider();
    addTearDown(locale.dispose);
    addTearDown(theme.dispose);
    addTearDown(pro.dispose);
    addTearDown(experience.dispose);
    addTearDown(aquarium.dispose);
    await locale.init();

    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: locale),
          ChangeNotifierProvider.value(value: theme),
          ChangeNotifierProvider.value(value: pro),
          ChangeNotifierProvider.value(value: experience),
          ChangeNotifierProvider.value(value: aquarium),
        ],
        child: Builder(
          builder: (context) => MaterialApp(
            locale: context.watch<LocaleController>().locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const ProfilePage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final languageTile = find.text('Język aplikacji');
    await tester.ensureVisible(languageTile);
    await tester.tap(languageTile);
    await tester.pumpAndSettle();

    final dialog = find.byType(AlertDialog);
    final polishOption = find.descendant(
      of: dialog,
      matching: find.text('Polski (PL)'),
    );
    final englishOption = find.descendant(
      of: dialog,
      matching: find.text('English (EN)'),
    );
    final germanOption = find.descendant(
      of: dialog,
      matching: find.text('Deutsch (DE)'),
    );
    expect(polishOption, findsOneWidget);
    expect(englishOption, findsOneWidget);
    expect(germanOption, findsOneWidget);
    await tester.tap(germanOption);
    await tester.pumpAndSettle();

    expect(locale.locale, const Locale('de'));
    expect(find.text('App-Sprache'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('German dashboard fits a compact phone width', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final pro = ProAccessService(preferences: preferences);
    final experience = ExperienceModeController(preferences: preferences);
    final modules = ModuleVisibilityController(preferences: preferences);
    final aquarium = AquariumProvider(
      aquariums: [
        AquariumProfile(
          id: 'tank-de',
          name: 'Pflanzenaquarium',
          volumeNetLiters: 120,
          lengthCm: 80,
          widthCm: 35,
          heightCm: 40,
          setupDate: DateTime(2026, 1, 1),
          type: TankType.planted,
          waterParameterConfig: const WaterParameterConfig.none(),
        ),
      ],
      activeAquariumId: 'tank-de',
    );
    addTearDown(pro.dispose);
    addTearDown(experience.dispose);
    addTearDown(modules.dispose);
    addTearDown(aquarium.dispose);

    tester.view.physicalSize = const Size(320, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: pro),
          ChangeNotifierProvider.value(value: experience),
          ChangeNotifierProvider.value(value: modules),
          ChangeNotifierProvider.value(value: aquarium),
        ],
        child: const MaterialApp(
          locale: Locale('de'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: DashboardPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Schnellaktionen'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('German journal empty state fits a compact phone width', (
    tester,
  ) async {
    final modules = ModuleVisibilityController();
    final pro = ProAccessService();
    final aquarium = AquariumProvider();
    addTearDown(modules.dispose);
    addTearDown(pro.dispose);
    addTearDown(aquarium.dispose);

    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: modules),
          ChangeNotifierProvider.value(value: pro),
          ChangeNotifierProvider.value(value: aquarium),
        ],
        child: const MaterialApp(
          locale: Locale('de'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: JournalAndRemindersScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(FilledButton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('German paywall fits a compact phone width', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    try {
      final pro = ProAccessService();
      addTearDown(pro.dispose);

      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: pro,
          child: const MaterialApp(
            locale: Locale('de'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ProPaywallDialog(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Monatlich'), findsOneWidget);
      expect(find.text('Vielleicht später'), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
