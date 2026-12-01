import 'package:akwarium/data/species_catalog.dart';
import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/aquarium_model.dart';
import 'package:akwarium/models/species_models.dart';
import 'package:akwarium/screens/species_atlas_screen.dart';
import 'package:akwarium/widgets/species_autocomplete_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('suggests atlas species and returns the selected entry', (
    tester,
  ) async {
    Species? selectedSpecies;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pl'),
        home: Scaffold(
          body: SpeciesAutocompleteField(
            onChanged: (_) {},
            onSelected: (species) => selectedSpecies = species,
            decoration: const InputDecoration(labelText: 'Gatunek'),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'Paracheirodon');
    await tester.pumpAndSettle();

    expect(find.text('Neon Innesa'), findsOneWidget);
    await tester.tap(find.text('Neon Innesa'));
    await tester.pumpAndSettle();

    expect(selectedSpecies?.nameLatin, 'Paracheirodon innesi');
    expect(creatureCategoryForSpecies(selectedSpecies!), CreatureCategory.fish);
  });

  testWidgets('matches common names without Polish characters or word order', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pl'),
        home: Scaffold(
          body: SpeciesAutocompleteField(
            onChanged: (_) {},
            onSelected: (_) {},
            decoration: const InputDecoration(labelText: 'Gatunek'),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'czarny kirys');
    await tester.pumpAndSettle();
    expect(find.text('Czarny kirysek wenezuelski'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'wezel');
    await tester.pumpAndSettle();
    expect(find.text('Czarny kirysek wenezuelski'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'kirysek panda');
    await tester.pumpAndSettle();
    expect(find.text('Kirysek panda'), findsOneWidget);
  });

  test('maps atlas invertebrates to their stocking categories', () {
    final shrimp = speciesCatalog.firstWhere(
      (species) => species.id == 'cherry-shrimp',
    );
    final snail = speciesCatalog.firstWhere(
      (species) => species.id == 'diadem-nerite',
    );

    expect(creatureCategoryForSpecies(shrimp), CreatureCategory.shrimp);
    expect(creatureCategoryForSpecies(snail), CreatureCategory.snail);
  });

  testWidgets('atlas shows a readable empty state and clears the filter', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SpeciesAtlasScreen(tankId: ''),
      ),
    );

    await tester.enterText(find.byType(TextField), 'nieistniejacy gatunek');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Nie znaleziono gatunków dla „nieistniejacy gatunek”. '
        'Spróbuj krótszej nazwy, nazwy łacińskiej lub usuń filtr.',
      ),
      findsOneWidget,
    );
    expect(find.text('Wyczyść filtr'), findsOneWidget);
    await tester.tap(find.text('Wyczyść filtr'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Nie znaleziono gatunków dla „nieistniejacy gatunek”. '
        'Spróbuj krótszej nazwy, nazwy łacińskiej lub usuń filtr.',
      ),
      findsNothing,
    );
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      isEmpty,
    );
    expect(tester.takeException(), isNull);
  });
}
