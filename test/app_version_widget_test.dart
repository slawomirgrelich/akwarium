import 'package:akwarium/app_version_widget.dart';
import 'package:akwarium/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  final info = PackageInfo(
    appName: 'Akwarysta PRO',
    packageName: 'com.slawek.grelich.akwarium',
    version: '1.0.5',
    buildNumber: '41',
  );

  Future<void> pump(WidgetTester tester, {Locale locale = const Locale('pl')}) {
    return tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AppVersionWidget(packageInfo: Future.value(info)),
        ),
      ),
    );
  }

  testWidgets('user-facing label shows name and version without build', (
    tester,
  ) async {
    await pump(tester);
    await tester.pumpAndSettle();

    expect(find.text('Akwarysta PRO v1.0.5'), findsOneWidget);
    expect(find.textContaining('build'), findsNothing);
    expect(find.textContaining('41'), findsNothing);
  });

  testWidgets('build number is available in technical details sheet', (
    tester,
  ) async {
    await pump(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('appVersionLabel')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('appVersionDetailsSheet')), findsOneWidget);
    expect(find.text('Informacje techniczne'), findsOneWidget);
    expect(find.text('Numer kompilacji'), findsOneWidget);
    expect(find.text('41'), findsOneWidget);
    expect(find.text('1.0.5'), findsOneWidget);
  });

  testWidgets('technical details are localized (EN)', (tester) async {
    await pump(tester, locale: const Locale('en'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('appVersionLabel')));
    await tester.pumpAndSettle();

    expect(find.text('Technical details'), findsOneWidget);
    expect(find.text('Build number'), findsOneWidget);
  });

  test('public label falls back to the app name without version', () {
    expect(AppVersionWidget.publicLabel(null), 'Akwarysta PRO');
  });
}
