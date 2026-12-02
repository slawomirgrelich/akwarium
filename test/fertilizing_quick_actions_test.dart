import 'package:flutter_test/flutter_test.dart';

import 'package:akwarium/services/aquarium_journal_service.dart';
import 'package:akwarium/models/aquarium_model.dart' show JournalEntry;
import 'package:akwarium/models/journal_preparation.dart';
import 'package:akwarium/screens/journal_and_reminders_screen.dart'
    show JournalTimelineCard, calendarReminderOccurrenceVisible;
import 'package:akwarium/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

void main() {
  test('latest fertilizing entry is scoped to the selected aquarium', () {
    final oldEntry = _fertilizing(
      id: 'old',
      aquariumId: 'tank-a',
      timestamp: DateTime(2026, 1, 1),
      product: 'Macro 1',
    );
    final otherTank = _fertilizing(
      id: 'other',
      aquariumId: 'tank-b',
      timestamp: DateTime(2026, 3, 1),
      product: 'Other tank product',
    );
    final latest = _fertilizing(
      id: 'latest',
      aquariumId: 'tank-a',
      timestamp: DateTime(2026, 2, 1),
      product: 'Macro 2',
    );

    expect(
      latestFertilizingEntry([oldEntry, otherTank, latest], 'tank-a')?.id,
      'latest',
    );
  });

  test('repeat copy keeps product dose unit notes and parameters', () {
    final previous =
        _fertilizing(
          id: 'previous',
          aquariumId: 'tank-a',
          timestamp: DateTime(2026, 1, 1),
          product: 'Green P',
          dose: 4.5,
          unit: 'ml',
        ).copyWith(
          notes: 'Po podmianie 30%',
          attachedWaterParameters: const {'NO3': 10, 'PO4': 1},
        );

    final repeated = previous.copyWith(
      id: '',
      timestamp: DateTime(2026, 2, 1),
      isLocalOnly: false,
    );

    expect(repeated.id, '');
    expect(repeated.fertilizerName, 'Green P');
    expect(repeated.fertilizerDose, 4.5);
    expect(repeated.fertilizerUnit, 'ml');
    expect(repeated.notes, 'Po podmianie 30%');
    expect(repeated.attachedWaterParameters, {'NO3': 10, 'PO4': 1});
  });

  test('no fertilizing entry returns null', () {
    final waterChange = JournalEntryModel(
      id: 'water',
      aquariumId: 'tank-a',
      timestamp: DateTime(2026, 1, 1),
      entryType: JournalEntryType.waterChange,
      title: 'Podmiana',
      notes: '',
    );

    expect(latestFertilizingEntry([waterChange], 'tank-a'), isNull);
  });

  test('fertilizing fields round-trip through Firestore map values', () {
    final entry = _fertilizing(
      id: 'fertilize',
      aquariumId: 'tank-a',
      timestamp: DateTime(2026, 1, 1),
      product: 'Micro',
      dose: 2,
      unit: 'ml',
    );
    final map = entry.toMap();

    expect(map['fertilizerName'], 'Micro');
    expect(map['fertilizerDose'], 2);
    expect(map['fertilizerUnit'], 'ml');
  });

  test('biological products use a separate journal type and fields', () {
    final entry = JournalEntryModel(
      id: 'bio-1',
      aquariumId: 'tank-a',
      timestamp: DateTime(2026, 1, 2),
      entryType: JournalEntryType.biological,
      title: 'Uzupełnienie bakterii',
      notes: 'Po podmianie',
      biologicalProductName: 'Starter bakteryjny',
      biologicalDose: 10,
      biologicalUnit: 'ml',
    );
    final map = entry.toMap();

    expect(map['entryType'], 'biological');
    expect(map['biologicalProductName'], 'Starter bakteryjny');
    expect(map['biologicalDose'], 10);
    expect(map['biologicalUnit'], 'ml');
    expect(map, isNot(contains('fertilizerName')));
  });

  test('local legacy journal state preserves biological product fields', () {
    final local = JournalEntry(
      id: 'bio-local',
      aquariumId: 'tank-a',
      date: DateTime(2026, 1, 2),
      title: 'Bakterie',
      description: '',
      type: 'biological',
      biologicalProductName: 'Starter',
      biologicalDose: 5,
      biologicalUnit: 'ml',
    );

    final restored = JournalEntry.fromMap(local.toMap());
    expect(restored.type, 'biological');
    expect(restored.biologicalProductName, 'Starter');
    expect(restored.biologicalDose, 5);
  });

  test('one journal entry can store multiple preparations', () {
    final entry = JournalEntryModel(
      id: 'session-1',
      aquariumId: 'tank-a',
      timestamp: DateTime(2026, 1, 2),
      entryType: JournalEntryType.biological,
      title: 'Bakterie i uzdatniacz',
      notes: '',
      preparations: const [
        JournalPreparation(name: 'Starter bakteryjny', dose: 10, unit: 'ml'),
        JournalPreparation(name: 'Neutralizator chloru', dose: 5, unit: 'ml'),
      ],
    );
    final restored = JournalEntryModel.fromMap(entry.toMap());

    expect(restored.effectivePreparations, hasLength(2));
    expect(restored.effectivePreparations.last.name, 'Neutralizator chloru');
  });

  test('completed reminders are hidden from calendar occurrence rendering', () {
    expect(
      calendarReminderOccurrenceVisible(
        isCompleted: true,
        occurrenceExists: true,
      ),
      isFalse,
    );
    expect(
      calendarReminderOccurrenceVisible(
        isCompleted: false,
        occurrenceExists: true,
      ),
      isTrue,
    );
  });

  testWidgets('journal card exposes all preparation names and doses', (
    tester,
  ) async {
    final entry = JournalEntryModel(
      id: 'session-1',
      aquariumId: 'tank-a',
      timestamp: DateTime(2026, 1, 2),
      entryType: JournalEntryType.biological,
      title: 'Start filtracji',
      notes: '',
      preparations: const [
        JournalPreparation(name: 'Starter bakterii', dose: 10, unit: 'ml'),
        JournalPreparation(name: 'Neutralizator chloru', dose: 5, unit: 'ml'),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: JournalTimelineCard(
            entry: entry,
            onDelete: () {},
            onOpen: () {},
          ),
        ),
      ),
    );

    expect(find.textContaining('Starter bakterii · 10 ml'), findsOneWidget);
    expect(find.textContaining('Neutralizator chloru · 5 ml'), findsOneWidget);
  });
}

JournalEntryModel _fertilizing({
  required String id,
  required String aquariumId,
  required DateTime timestamp,
  required String product,
  double? dose,
  String unit = 'ml',
}) {
  return JournalEntryModel(
    id: id,
    aquariumId: aquariumId,
    timestamp: timestamp,
    entryType: JournalEntryType.fertilizing,
    title: 'Nawożenie',
    notes: '',
    fertilizerName: product,
    fertilizerDose: dose,
    fertilizerUnit: unit,
  );
}
