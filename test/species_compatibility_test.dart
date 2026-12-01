import 'package:akwarium/data/species_catalog.dart';
import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/services/compatibility_checker.dart';
import 'package:akwarium/widgets/species_compatibility_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final neon = speciesCatalog.firstWhere((item) => item.id == 'neon-tetra');
  final shrimp = speciesCatalog.firstWhere(
    (item) => item.id == 'cherry-shrimp',
  );
  final oscar = speciesCatalog.firstWhere((item) => item.id == 'oscar');

  test('returns a good match for a complete compatible setup', () {
    final result = evaluateSpeciesCompatibility(
      species: neon,
      plannedCount: 6,
      volumeLiters: 100,
      ph: 7,
      temperature: 24,
      gh: 6,
      currentStockAvailable: true,
    );

    expect(result.level, SpeciesCompatibilityLevel.good);
    expect(result.issues, isEmpty);
  });

  test('warns when a schooling species is added in too small a group', () {
    final result = evaluateSpeciesCompatibility(
      species: neon,
      plannedCount: 1,
      volumeLiters: 100,
      ph: 7,
      temperature: 24,
      gh: 6,
      currentStockAvailable: true,
    );

    expect(result.level, SpeciesCompatibilityLevel.caution);
    expect(
      result.issues.map((issue) => issue.type),
      contains(SpeciesCompatibilityIssueType.groupSize),
    );
  });

  test('counts existing specimens when checking the recommended group', () {
    final result = evaluateSpeciesCompatibility(
      species: neon,
      plannedCount: 1,
      volumeLiters: 100,
      ph: 7,
      temperature: 24,
      gh: 6,
      currentStock: [
        StockedSpecies(
          name: neon.namePl,
          nameLatin: neon.nameLatin,
          count: 5,
          category: 'fish',
          species: neon,
        ),
      ],
    );

    expect(result.level, SpeciesCompatibilityLevel.good);
  });

  test('marks a tank below the species minimum volume as a conflict', () {
    final result = evaluateSpeciesCompatibility(
      species: neon,
      plannedCount: 6,
      volumeLiters: 40,
      ph: 7,
      temperature: 24,
      gh: 6,
      currentStockAvailable: true,
    );

    expect(result.level, SpeciesCompatibilityLevel.conflict);
    expect(
      result.issues.map((issue) => issue.type),
      contains(SpeciesCompatibilityIssueType.insufficientVolume),
    );
  });

  test('detects aquarium type and existing-stock range conflicts', () {
    final marine = evaluateSpeciesCompatibility(
      species: neon,
      plannedCount: 6,
      volumeLiters: 100,
      aquariumType: 'marine',
      ph: 7,
      temperature: 24,
      gh: 6,
      currentStockAvailable: true,
    );
    expect(marine.level, SpeciesCompatibilityLevel.conflict);
    expect(
      marine.issues.map((issue) => issue.type),
      contains(SpeciesCompatibilityIssueType.marineTankMismatch),
    );

    final discus = speciesCatalog.firstWhere((item) => item.id == 'discus');
    final stock = evaluateSpeciesCompatibility(
      species: neon,
      plannedCount: 6,
      volumeLiters: 300,
      ph: 7,
      temperature: 24,
      gh: 6,
      currentStock: [
        StockedSpecies(
          name: discus.namePl,
          nameLatin: discus.nameLatin,
          count: 5,
          category: 'fish',
          species: discus,
        ),
      ],
    );
    expect(stock.level, SpeciesCompatibilityLevel.conflict);
    expect(
      stock.issues.map((issue) => issue.type),
      contains(SpeciesCompatibilityIssueType.incompatibleTemperatureRanges),
    );
  });

  test('marks parameter mismatch and missing data with explicit reasons', () {
    final mismatch = evaluateSpeciesCompatibility(
      species: neon,
      plannedCount: 6,
      volumeLiters: 100,
      ph: 8.2,
      temperature: 30,
      gh: 16,
      currentStockAvailable: true,
    );
    expect(mismatch.level, SpeciesCompatibilityLevel.conflict);
    expect(
      mismatch.issues.map((issue) => issue.type),
      containsAll([
        SpeciesCompatibilityIssueType.phOutsideRange,
        SpeciesCompatibilityIssueType.temperatureOutsideRange,
        SpeciesCompatibilityIssueType.ghOutsideRange,
      ]),
    );

    final incomplete = evaluateSpeciesCompatibility(
      species: neon,
      plannedCount: 6,
      volumeLiters: 100,
      currentStockAvailable: false,
    );
    expect(incomplete.level, SpeciesCompatibilityLevel.caution);
    expect(
      incomplete.issues.map((issue) => issue.type),
      containsAll([
        SpeciesCompatibilityIssueType.missingParameters,
        SpeciesCompatibilityIssueType.currentStockUnavailable,
      ]),
    );
  });

  test('flags custom stock that cannot be checked against the catalog', () {
    final result = evaluateSpeciesCompatibility(
      species: neon,
      plannedCount: 6,
      volumeLiters: 100,
      ph: 7,
      temperature: 24,
      gh: 6,
      currentStock: const [
        StockedSpecies(
          name: 'Własny gatunek',
          nameLatin: 'Customus fishus',
          count: 1,
          category: 'fish',
        ),
      ],
    );

    expect(result.level, SpeciesCompatibilityLevel.caution);
    expect(
      result.issues.map((issue) => issue.type),
      contains(SpeciesCompatibilityIssueType.unverifiedStock),
    );
  });

  test('detects predator risk for delicate invertebrates', () {
    final result = evaluateSpeciesCompatibility(
      species: oscar,
      plannedCount: 1,
      volumeLiters: 500,
      ph: 7,
      temperature: 26,
      gh: 10,
      currentStock: [
        StockedSpecies(
          name: shrimp.namePl,
          nameLatin: shrimp.nameLatin,
          count: 5,
          category: 'invertebrate',
          species: shrimp,
        ),
      ],
    );

    expect(result.level, SpeciesCompatibilityLevel.conflict);
    expect(
      result.issues.map((issue) => issue.type),
      contains(SpeciesCompatibilityIssueType.predatorRisk),
    );
  });

  testWidgets('renders the reason behind a compatibility warning', (
    tester,
  ) async {
    const assessment = SpeciesCompatibilityAssessment(
      level: SpeciesCompatibilityLevel.caution,
      issues: [
        SpeciesCompatibilityIssue(
          type: SpeciesCompatibilityIssueType.groupSize,
          level: SpeciesCompatibilityLevel.caution,
          actual: 1,
          minimum: 6,
        ),
      ],
    );

    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SpeciesCompatibilityCard(
            assessment: assessment,
            aquariumName: 'Akwarium testowe',
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('speciesCompatibilityCard')), findsOneWidget);
    expect(find.text('Uwaga — do sprawdzenia'), findsOneWidget);
    expect(
      find.text(
        'Wybrano 1 szt., ale ten gatunek najlepiej trzymać w grupie co najmniej 6 sztuk.',
      ),
      findsOneWidget,
    );
  });
}
