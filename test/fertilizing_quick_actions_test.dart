import 'package:flutter_test/flutter_test.dart';

import 'package:akwarium/services/aquarium_journal_service.dart';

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
