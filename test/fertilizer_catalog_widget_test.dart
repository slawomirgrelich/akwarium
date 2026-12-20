import 'package:akwarium/aquarium_calculators_screen.dart';
import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/fertilizer_item.dart';
import 'package:akwarium/models/user_data_model.dart';
import 'package:akwarium/screens/fertilizer_catalog_screen.dart';
import 'package:akwarium/services/fertilizer_catalog_service.dart';
import 'package:akwarium/services/pro_access_service.dart';
import 'package:akwarium/widgets/fertilizer_item_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fertilizer_catalog_test.dart' show MemoryStore, item;

Widget app(Widget child, {ProAccessService? pro}) =>
    ChangeNotifierProvider<ProAccessService>(
      create: (_) => pro ?? ProAccessService(),
      child: MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('form validates name and unit and trims saved fields', (
    tester,
  ) async {
    FertilizerItem? saved;
    await tester.pumpWidget(
      app(
        FertilizerItemForm(
          item: item(''),
          onSave: (value) async => saved = value,
        ),
      ),
    );
    await tester.enterText(find.byKey(const Key('fertilizer-name')), '   ');
    await tester.enterText(find.byKey(const Key('fertilizer-unit')), '');
    await tester.ensureVisible(find.text('Zapisz'));
    await tester.tap(find.text('Zapisz'));
    await tester.pumpAndSettle();
    expect(find.text('Wypełnij to pole.'), findsNWidgets(2));
    expect(saved, isNull);
    await tester.enterText(find.byKey(const Key('fertilizer-name')), ' Micro ');
    await tester.enterText(find.byKey(const Key('fertilizer-unit')), ' ml ');
    await tester.ensureVisible(find.text('Zapisz'));
    await tester.tap(find.text('Zapisz'));
    await tester.pumpAndSettle();
    expect(saved!.name, 'Micro');
    expect(saved!.unit, 'ml');
    expect(tester.takeException(), isNull);
  });

  testWidgets('form rejects excessive name length and preserves failed input', (
    tester,
  ) async {
    var saves = 0;
    await tester.pumpWidget(
      app(
        FertilizerItemForm(
          item: item(''),
          onSave: (_) async {
            saves++;
            throw StateError('disk unavailable');
          },
        ),
      ),
    );
    await tester.enterText(find.byKey(const Key('fertilizer-name')), 'x' * 121);
    await tester.ensureVisible(find.text('Zapisz'));
    await tester.tap(find.text('Zapisz'));
    await tester.pumpAndSettle();
    expect(find.text('Maksymalnie 120 znaków.'), findsOneWidget);
    expect(saves, 0);
    await tester.enterText(find.byKey(const Key('fertilizer-name')), 'Macro');
    await tester.ensureVisible(find.text('Zapisz'));
    await tester.tap(find.text('Zapisz'));
    await tester.pumpAndSettle();
    expect(saves, 1);
    expect(find.textContaining('disk unavailable'), findsOneWidget);
    expect(find.text('Macro'), findsOneWidget);
  });

  testWidgets(
    'catalog searches, filters, edits over limit and archives without PRO',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // Seeded as PRO, then downgraded: legacy over-limit catalog (3 > 2).
      var pro = true;
      final service = FertilizerCatalogService(
        userId: null,
        isPro: () => pro,
        store: MemoryStore(),
      );
      addTearDown(service.dispose);
      await service.initialize();
      await service.save(
        item('Macro').copyWith(category: FertilizerCategory.macro),
      );
      await service.save(
        item('Micro').copyWith(category: FertilizerCategory.micro),
      );
      await service.save(item('Carbon'));
      pro = false;
      await tester.pumpWidget(app(FertilizerCatalogScreen(service: service)));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('fertilizerCatalogOverLimit')),
        findsOneWidget,
      );
      expect(find.textContaining('Masz 3 aktywnych pozycji'), findsOneWidget);
      await tester.tap(find.text('Dodaj'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Osiągnięto limit'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'mac');
      await tester.pumpAndSettle();
      expect(find.text('Micro'), findsNothing);
      await tester.ensureVisible(find.text('Macro'));
      await tester.tap(find.text('Macro'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('fertilizer-name')),
        'Macro edited',
      );
      await tester.ensureVisible(find.text('Zapisz'));
      await tester.tap(find.text('Zapisz'));
      await tester.pumpAndSettle();
      expect(service.items.any((item) => item.name == 'Macro edited'), isTrue);
      await tester.ensureVisible(find.byType(PopupMenuButton<String>).first);
      await tester.tap(find.byType(PopupMenuButton<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Archiwizuj'));
      await tester.pumpAndSettle();
      expect(service.activeCount, 2);
      await tester.enterText(find.byType(TextField).first, '');
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byType(DropdownButtonFormField<FertilizerCategory>),
      );
      await tester.tap(
        find.byType(DropdownButtonFormField<FertilizerCategory>),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mikro').last);
      await tester.pumpAndSettle();
      expect(find.text('Micro'), findsOneWidget);
      expect(find.text('Carbon'), findsNothing);
    },
  );

  testWidgets('free calculators expose catalog but not solution calculations', (
    tester,
  ) async {
    await tester.pumpWidget(app(const AquariumCalculatorsScreen()));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Moje nawozy'), findsOneWidget);
    expect(find.text('Zapisz roztwór w Moich nawozach'), findsNothing);
    await tester.tap(find.byTooltip('Moje nawozy'));
    await tester.pumpAndSettle();
    expect(find.text('Moje nawozy'), findsOneWidget);
    expect(find.text('Dodaj'), findsOneWidget);
  });

  testWidgets('PRO solution picker returns the current calculator inputs', (
    tester,
  ) async {
    FertilizerSolution? picked;
    final pro = ProAccessService(
      user: const UserDataModel(uid: 'pro', isProUser: true),
    );
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                picked = await Navigator.of(context).push<FertilizerSolution>(
                  MaterialPageRoute(
                    builder: (_) =>
                        const AquariumCalculatorsScreen(solutionPicker: true),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
        pro: pro,
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(1), '250');
    await tester.enterText(fields.at(2), '25');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Użyj tego roztworu'));
    await tester.tap(find.text('Użyj tego roztworu'));
    await tester.pumpAndSettle();
    expect(picked!.solutionMl, 250);
    expect(picked!.saltGrams, 25);
    expect(picked!.saltName, 'KNO3');
    expect(picked!.ppmPerMlAt100L, closeTo(0.613, 1e-10));
    expect(tester.takeException(), isNull);
  });
}
