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

import 'package:akwarium/main.dart';
import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/aquarium_model.dart';
import 'package:akwarium/services/experience_mode_controller.dart';
import 'package:akwarium/services/module_visibility_controller.dart';
import 'package:akwarium/services/pro_access_service.dart';

void main() {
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
            ChangeNotifierProvider(create: (_) => AquariumProvider()),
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
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(tester.takeException(), isNull);

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, const Color(0xFF04131C));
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
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      const Color(0xFF04131C),
    );
    expect(tester.takeException(), isNull);
    ErrorWidget.builder = previousBuilder;
  });
}
