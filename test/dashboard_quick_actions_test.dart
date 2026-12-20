import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/widgets/dashboard_quick_actions.dart';

const _allShortcuts = {
  ...DashboardQuickSlotAction.alwaysAvailable,
  DashboardQuickSlotAction.fertilizingToday,
  DashboardQuickSlotAction.calculators,
  DashboardQuickSlotAction.fertilizerCatalog,
};

Finder get _tiles => find.byType(DashboardQuickActionTile);

void main() {
  group('buildDashboardQuickLayout', () {
    test('always yields 6 tiles with the customizable slot last', () {
      for (final water in [true, false]) {
        for (final ai in [true, false]) {
          for (final available in [
            _allShortcuts,
            DashboardQuickSlotAction.alwaysAvailable,
            <DashboardQuickSlotAction>{},
          ]) {
            for (final slot in DashboardQuickSlotAction.values) {
              final layout = buildDashboardQuickLayout(
                showWaterTests: water,
                showAiScanner: ai,
                slot: slot,
                available: available,
              );
              expect(layout, hasLength(dashboardQuickTileCount));
              expect(layout.last.shortcut, slot);
              expect(layout.last.customizable, isTrue);
              expect(layout.where((e) => e.customizable), hasLength(1));
              final shortcuts = layout
                  .map((e) => e.shortcut)
                  .whereType<DashboardQuickSlotAction>()
                  .toList();
              expect(shortcuts.toSet(), hasLength(shortcuts.length));
            }
          }
        }
      }
    });

    test('keeps original order of fixed tiles when all modules are on', () {
      final layout = buildDashboardQuickLayout(
        showWaterTests: true,
        showAiScanner: true,
        slot: DashboardQuickSlotAction.freeDefault,
        available: _allShortcuts,
      );
      expect(layout.take(5).map((e) => e.fixed), [
        DashboardQuickTile.measure,
        DashboardQuickTile.trends,
        DashboardQuickTile.waterChange,
        DashboardQuickTile.preparations,
        DashboardQuickTile.aiScanner,
      ]);
    });
  });

  group('resolveDashboardQuickSlot', () {
    test('Free always uses the default even with a saved PRO choice', () {
      expect(
        resolveDashboardQuickSlot(
          saved: DashboardQuickSlotAction.calculators,
          isPro: false,
          available: _allShortcuts,
        ),
        DashboardQuickSlotAction.freeDefault,
      );
    });

    test('PRO uses the saved choice and falls back when unavailable', () {
      expect(
        resolveDashboardQuickSlot(
          saved: DashboardQuickSlotAction.vacationMode,
          isPro: true,
          available: _allShortcuts,
        ),
        DashboardQuickSlotAction.vacationMode,
      );
      expect(
        resolveDashboardQuickSlot(
          saved: DashboardQuickSlotAction.calculators,
          isPro: true,
          available: DashboardQuickSlotAction.alwaysAvailable,
        ),
        isIn(DashboardQuickSlotAction.alwaysAvailable),
      );
    });
  });

  group('DashboardQuickSlotStore', () {
    test('ignores legacy or corrupted values', () async {
      for (final raw in <Object>['', 'unknown_screen', 42, true]) {
        SharedPreferences.setMockInitialValues({
          DashboardQuickSlotStore.prefsKey: raw,
        });
        expect(await const DashboardQuickSlotStore().load(), isNull);
      }
      SharedPreferences.setMockInitialValues({});
      expect(await const DashboardQuickSlotStore().load(), isNull);
    });

    test('round-trips a stable storage key', () async {
      SharedPreferences.setMockInitialValues({});
      const store = DashboardQuickSlotStore();
      await store.save(DashboardQuickSlotAction.photoJournal);
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString(DashboardQuickSlotStore.prefsKey),
        'photo_journal',
      );
      expect(await store.load(), DashboardQuickSlotAction.photoJournal);
    });
  });

  group('DashboardQuickActions widget', () {
    late List<DashboardQuickSlotAction> opened;
    late int proRequests;

    setUp(() {
      opened = [];
      proRequests = 0;
    });

    Widget harness({
      bool isPro = false,
      bool showWaterTests = true,
      bool showAiScanner = true,
      Set<DashboardQuickSlotAction> available = _allShortcuts,
    }) => MaterialApp(
      locale: const Locale('pl'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: DashboardQuickActions(
            showWaterTests: showWaterTests,
            showAiScanner: showAiScanner,
            isPro: isPro,
            availableShortcuts: available,
            onTest: () {},
            onTrends: () {},
            onWaterChange: () {},
            onFertilizing: () {},
            onAiScanner: () {},
            onShortcut: opened.add,
            onRequestPro: () async => proRequests++,
          ),
        ),
      ),
    );

    testWidgets('renders 6 tiles with the default 6th shortcut', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();

      expect(_tiles, findsNWidgets(6));
      expect(find.text('Nawożenie dziś'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('quickTile-slot')));
      expect(opened, [DashboardQuickSlotAction.fertilizingToday]);
    });

    testWidgets('still renders 6 tiles when optional modules are hidden', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        harness(
          showWaterTests: false,
          showAiScanner: false,
          available: DashboardQuickSlotAction.alwaysAvailable,
        ),
      );
      await tester.pumpAndSettle();

      expect(_tiles, findsNWidgets(6));
      expect(find.text('Pomiar'), findsNothing);
      expect(find.text('Skaner AI'), findsNothing);
    });

    testWidgets('does not overflow on a small screen with large text', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();

      expect(_tiles, findsNWidgets(6));
      expect(tester.takeException(), isNull);
      final firstRowY = tester.getTopLeft(_tiles.at(0)).dy;
      expect(tester.getTopLeft(_tiles.at(1)).dy, firstRowY);
      expect(
        tester.getTopLeft(_tiles.at(4)).dy,
        tester.getTopLeft(_tiles.at(5)).dy,
      );
    });

    testWidgets('PRO user changes the 6th action and it is persisted', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(harness(isPro: true));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('quickSlotCustomizeButton')));
      await tester.pumpAndSettle();
      expect(find.text('Szósty kafelek Szybkich akcji'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('quickSlotOption-calculators')),
      );
      await tester.pumpAndSettle();

      expect(_tiles, findsNWidgets(6));
      final slot = find.byKey(const ValueKey('quickTile-slot'));
      expect(
        find.descendant(of: slot, matching: find.text('Kalkulatory')),
        findsOneWidget,
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(DashboardQuickSlotStore.prefsKey), 'calculators');
      expect(proRequests, 0);

      await tester.tap(slot);
      expect(opened, [DashboardQuickSlotAction.calculators]);
    });

    testWidgets('Free user sees PRO preview and keeps the default slot', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();

      await tester.longPress(find.byKey(const ValueKey('quickTile-slot')));
      await tester.pumpAndSettle();
      expect(find.text('PRO'), findsWidgets);
      await tester.tap(
        find.byKey(const ValueKey('quickSlotOption-calculators')),
      );
      await tester.pumpAndSettle();

      expect(proRequests, 1);
      final slot = find.byKey(const ValueKey('quickTile-slot'));
      expect(
        find.descendant(of: slot, matching: find.text('Nawożenie dziś')),
        findsOneWidget,
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(DashboardQuickSlotStore.prefsKey), isNull);
    });

    testWidgets('saved PRO choice is ignored for Free but not deleted', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        DashboardQuickSlotStore.prefsKey: 'vacation_mode',
      });
      await tester.pumpWidget(harness());
      await tester.pumpAndSettle();

      final slot = find.byKey(const ValueKey('quickTile-slot'));
      expect(
        find.descendant(of: slot, matching: find.text('Nawożenie dziś')),
        findsOneWidget,
      );
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString(DashboardQuickSlotStore.prefsKey),
        'vacation_mode',
      );

      await tester.pumpWidget(harness(isPro: true));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: slot, matching: find.text('Tryb urlopowy')),
        findsOneWidget,
      );
    });
  });
}
