// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:akwarium/main.dart' hide WaterTest;
import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/aquarium_model.dart';
import 'package:akwarium/services/experience_mode_controller.dart';
import 'package:akwarium/services/module_visibility_controller.dart';
import 'package:akwarium/services/pro_access_service.dart';
import 'package:akwarium/screens/journal_and_reminders_screen.dart';
import 'package:akwarium/models/water_parameter_config.dart';
import 'package:akwarium/services/theme_controller.dart';
import 'package:akwarium/services/locale_controller.dart';
import 'package:akwarium/widgets/experience_mode_banner.dart';
import 'package:akwarium/widgets/dashboard_quick_actions.dart';
import 'package:akwarium/screens/login_screen.dart';
import 'package:akwarium/services/auth_service.dart';

void main() {
  test('existing email registration error is human-readable', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('locale', 'pl');
    final delegate = await AppLocalizations.delegate.load(const Locale('pl'));
    final message = localizedAuthErrorMessage(
      delegate,
      const AuthException(
        'technical',
        code: 'email-already-in-use',
        diagnosticStage: 'unknown',
        diagnosticCode: 'email-already-in-use',
      ),
    );

    expect(message, 'Konto z tym adresem e-mail już istnieje.');
    expect(message, isNot(contains('stage:')));
    expect(message, isNot(contains('code:')));
  });

  test('dashboard temperature puts the value before the unit', () {
    expect(formatDashboardTemperature(25), '25 °C');
    expect(formatDashboardTemperature(24.0), '24 °C');
    expect(formatDashboardTemperature(24.5), '24.5 °C');
    expect(formatDashboardTemperature(24.55), '24.55 °C');
  });

  testWidgets('dashboard recent parameters are wrapped in a premium frame', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: DashboardParameterStrip(
            test: WaterTest(
              id: 'measurement',
              date: DateTime(2026, 12, 1),
              ph: 7,
              no3: 12,
              temp: 25,
              chlorine: 0.1,
            ),
            enabled: {
              TrackedWaterParameter.ph,
              TrackedWaterParameter.temperature,
            },
          ),
        ),
      ),
    );

    expect(
      find.byKey(const Key('dashboardRecentParametersFrame')),
      findsOneWidget,
    );
    expect(find.text('Ostatnie parametry'), findsOneWidget);
    expect(find.textContaining('25 °C'), findsOneWidget);
    expect(find.textContaining('°C 25'), findsNothing);
    expect(find.textContaining('NO3'), findsNothing);
    expect(find.textContaining('Chlor'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard stays natural when aquarium has no water tests', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => ThemeController(preferences: preferences)..init(),
          ),
          ChangeNotifierProvider(
            create: (_) => LocaleController(preferences: preferences)..init(),
          ),
          ChangeNotifierProvider(
            create: (_) => ProAccessService(preferences: preferences)..init(),
          ),
          ChangeNotifierProvider(
            create: (_) =>
                ExperienceModeController(preferences: preferences)..init(),
          ),
          ChangeNotifierProvider(
            create: (_) =>
                ModuleVisibilityController(preferences: preferences)..init(),
          ),
          ChangeNotifierProvider(
            create: (_) => AquariumProvider(
              aquariums: [
                AquariumProfile(
                  id: 'tank-no-tests',
                  name: 'Akwarium bez testów',
                  volumeNetLiters: 100,
                  lengthCm: 80,
                  widthCm: 35,
                  heightCm: 40,
                  setupDate: DateTime(2026, 1, 1),
                  type: TankType.freshwater,
                  waterParameterConfig: const WaterParameterConfig.none(),
                ),
              ],
              activeAquariumId: 'tank-no-tests',
            ),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('pl'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MainShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dodaj pierwszy pomiar'), findsNothing);
    expect(find.text('Pomiar'), findsNothing);
    expect(find.text('Podmiana'), findsWidgets);
    expect(find.text('Preparaty'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('advanced mode explanation includes chlorine and tools', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: ExperienceModeController(preferences: preferences),
        child: const MaterialApp(
          locale: Locale('pl'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ExperienceModeOnboardingCard(),
        ),
      ),
    );
    await tester.pump();

    expect(
      find.textContaining('Dodatkowo kalkulatory i pełny zestaw narzędzi'),
      findsOneWidget,
    );
    expect(find.textContaining('KH, GH, Fe, chlor'), findsOneWidget);
  });

  test(
    'advanced mode description and guidance do not repeat each other',
    () async {
      for (final locale in const [Locale('pl'), Locale('en')]) {
        final l10n = await AppLocalizations.delegate.load(locale);
        Set<String> words(String text) => {
          for (final word in text.toLowerCase().split(
            RegExp(r'[^\p{L}]+', unicode: true),
          ))
            if (word.length >= 5) word,
        };
        expect(
          words(l10n.advancedModeDescription)
              .intersection(words(l10n.advancedModeGuidance)),
          isEmpty,
          reason: locale.languageCode,
        );
      }
    },
  );

  testWidgets('pokazuje ekran logowania bez aktywnej sesji', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AkwarystaProApp());

    expect(find.text('Witaj ponownie'), findsOneWidget);
    expect(find.text('Zaloguj się'), findsOneWidget);
    expect(find.text('Zaloguj się przez Google'), findsOneWidget);
    expect(find.text('Zapomniałeś hasła?'), findsOneWidget);
  });

  testWidgets('waliduje formularz logowania', (WidgetTester tester) async {
    await tester.pumpWidget(const AkwarystaProApp());

    await tester.tap(find.text('Zaloguj się'));
    await tester.pump();

    expect(find.text('Wpisz adres e-mail.'), findsOneWidget);
    expect(find.text('Hasło musi mieć co najmniej 6 znaków.'), findsOneWidget);
  });

  testWidgets(
    'main shell renders a solid dark dashboard without offstage pages',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => ThemeController(preferences: preferences)..init(),
            ),
            ChangeNotifierProvider(
              create: (_) => LocaleController(preferences: preferences)..init(),
            ),
            ChangeNotifierProvider(
              create: (_) => ProAccessService(preferences: preferences)..init(),
            ),
            ChangeNotifierProvider(
              create: (_) =>
                  ExperienceModeController(preferences: preferences)..init(),
            ),
            ChangeNotifierProvider(
              create: (_) =>
                  ModuleVisibilityController(preferences: preferences)..init(),
            ),
            ChangeNotifierProvider(
              create: (_) => AquariumProvider(
                aquariums: [
                  AquariumProfile(
                    id: 'tank-1',
                    name: 'Akwarium roślinne',
                    volumeNetLiters: 120,
                    setupDate: DateTime(2026, 1, 1),
                    type: TankType.planted,
                  ),
                ],
                activeAquariumId: 'tank-1',
              ),
            ),
          ],
          child: const MaterialApp(
            locale: Locale('pl'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MainShell(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Twój pulpit'), findsOneWidget);
      expect(find.text('Dodaj pierwszy pomiar'), findsOneWidget);
      expect(find.byKey(const Key('dashboardWaterChangeTile')), findsOneWidget);
      expect(find.text('Szybkie akcje'), findsOneWidget);
      expect(find.text('Pomiar'), findsOneWidget);
      expect(find.text('Wykresy'), findsOneWidget);
      expect(find.text('Podmiana'), findsOneWidget);
      expect(find.text('Preparaty'), findsOneWidget);
      expect(find.text('Nawożenie'), findsNothing);
      expect(find.text('Skaner AI'), findsOneWidget);
      expect(find.byType(DashboardQuickActionTile), findsNWidgets(6));
      expect(find.byKey(const ValueKey('quickTile-slot')), findsOneWidget);
      expect(find.byIcon(Icons.biotech_outlined), findsWidgets);
      expect(find.byIcon(Icons.sync), findsWidgets);
      expect(find.byIcon(Icons.water_drop_outlined), findsWidgets);
      expect(find.text('Uzupełnij podstawową konfigurację'), findsOneWidget);
      expect(find.text('Zacznij krok po kroku'), findsNothing);
      expect(
        find.byKey(const Key('dashboardRecentParametersFrame')),
        findsNothing,
      );
      expect(find.text('Jesteś w trybie Początkujący'), findsNothing);
      expect(find.byKey(const Key('mainBottomNavigation')), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.scrollUntilVisible(
        find.text('Preparaty'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Preparaty'));
      await tester.pumpAndSettle();
      expect(find.text('Nawożenie'), findsOneWidget);
      expect(find.text('Bakterie / preparaty biologiczne'), findsOneWidget);
      expect(find.text('Uzdatniacze / kondycjonery wody'), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, const Color(0xFF04131C));

      await tester.tap(find.text('Dziennik'));
      await tester.pumpAndSettle();
      expect(find.byType(JournalAndRemindersScreen), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Narzędzia'));
      await tester.pumpAndSettle();
      expect(find.byType(ToolsPage), findsOneWidget);
      expect(find.text('Wykresy'), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfilePage), findsOneWidget);
      expect(find.text('Sprawdź aktualizacje'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'bottom navigation keeps English labels on a narrow large-text screen',
    (tester) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => ThemeController(preferences: preferences)..init(),
            ),
            ChangeNotifierProvider(
              create: (_) => LocaleController(preferences: preferences)..init(),
            ),
            ChangeNotifierProvider(
              create: (_) => ProAccessService(preferences: preferences)..init(),
            ),
            ChangeNotifierProvider(
              create: (_) =>
                  ExperienceModeController(preferences: preferences)..init(),
            ),
            ChangeNotifierProvider(
              create: (_) =>
                  ModuleVisibilityController(preferences: preferences)..init(),
            ),
            ChangeNotifierProvider(
              create: (_) => AquariumProvider(
                aquariums: [
                  AquariumProfile(
                    id: 'tank-1',
                    name: 'Test tank',
                    volumeNetLiters: 60,
                    setupDate: DateTime(2026),
                    type: TankType.freshwater,
                  ),
                ],
                activeAquariumId: 'tank-1',
              ),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.6)),
              child: child!,
            ),
            home: const MainShell(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final label in ['Dashboard', 'Journal', 'Tools', 'Profile']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.byKey(const Key('mainBottomNavigation')), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const Key('mainBottomNavigation'))).width,
        320,
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Tools'));
      await tester.pumpAndSettle();
      expect(find.byType(ToolsPage), findsOneWidget);
    },
  );

  testWidgets('Flutter errors render a dark retryable fallback', (
    tester,
  ) async {
    final previousBuilder = ErrorWidget.builder;
    configureFlutterErrorRendering();

    await tester.pumpWidget(
      MaterialApp(home: Builder(builder: (_) => const DarkAppErrorView())),
    );

    expect(find.text('Nie udało się wyświetlić widoku'), findsOneWidget);
    expect(find.text('Spróbuj ponownie'), findsOneWidget);
    final errorMaterials = tester
        .widgetList<Material>(find.byType(Material))
        .where((material) => material.color == const Color(0xFF04131C));
    expect(errorMaterials, isNotEmpty);
    expect(tester.takeException(), isNull);
    ErrorWidget.builder = previousBuilder;
  });
}
