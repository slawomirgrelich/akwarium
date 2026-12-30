import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/widgets/dashboard_water_change_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('classifies the weekly water-change lifecycle', () {
    expect(dashboardWaterChangeState(2), DashboardWaterChangeState.fresh);
    expect(dashboardWaterChangeState(5), DashboardWaterChangeState.approaching);
    expect(dashboardWaterChangeState(7), DashboardWaterChangeState.due);
    expect(dashboardWaterChangeState(14), DashboardWaterChangeState.overdue);
    expect(dashboardWaterChangeState(null), DashboardWaterChangeState.due);
  });

  Future<void> pumpTile(
    WidgetTester tester, {
    required int? daysSinceChange,
    VoidCallback? onTap,
    Locale locale = const Locale('pl'),
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: DashboardWaterChangeTile(
              daysSinceChange: daysSinceChange,
              onTap: onTap,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders distinct fresh and overdue messages without overflow', (
    tester,
  ) async {
    var tapped = false;
    await pumpTile(tester, daysSinceChange: 2, onTap: () => tapped = true);

    expect(find.byKey(const Key('dashboardWaterChangeTile')), findsOneWidget);
    expect(find.text('Woda świeża'), findsOneWidget);
    expect(find.text('Ostatnia podmiana: 2 dni temu'), findsOneWidget);
    await tester.tap(find.byKey(const Key('dashboardWaterChangeTile')));
    expect(tapped, isTrue);
    expect(tester.takeException(), isNull);

    await pumpTile(tester, daysSinceChange: 14);
    expect(find.text('Podmiana zaległa'), findsOneWidget);
    expect(find.textContaining('14 dni'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('explains missing history and approaching due date', (
    tester,
  ) async {
    await pumpTile(tester, daysSinceChange: null);
    expect(find.text('Podmiana wskazana'), findsOneWidget);
    expect(find.textContaining('Brak zapisanej podmiany'), findsOneWidget);

    await pumpTile(tester, daysSinceChange: 6);
    expect(find.text('Termin podmiany się zbliża'), findsOneWidget);
    expect(find.text('Planowana podmiana jutro.'), findsOneWidget);
  });

  testWidgets('uses singular form for a water change one day ago', (
    tester,
  ) async {
    await pumpTile(tester, daysSinceChange: 1);
    expect(find.text('Ostatnia podmiana: 1 dzień temu'), findsOneWidget);
    expect(find.textContaining('1 dni'), findsNothing);

    await pumpTile(tester, daysSinceChange: 1, locale: const Locale('en'));
    expect(find.text('Last water change: 1 day ago'), findsOneWidget);
  });

  testWidgets('describes a water change from today', (tester) async {
    await pumpTile(tester, daysSinceChange: 0);
    expect(find.text('Ostatnia podmiana: dzisiaj'), findsOneWidget);
    expect(find.text('Ostatnia podmiana: 0 dni temu'), findsNothing);
  });
}
