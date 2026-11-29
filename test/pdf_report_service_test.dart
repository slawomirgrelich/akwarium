import 'package:flutter_test/flutter_test.dart';

import 'package:akwarium/models/aquarium_firestore_model.dart';
import 'package:akwarium/services/aquarium_journal_service.dart';
import 'package:akwarium/services/pdf_report_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'generates an A4 aquarium report with measurements and journal',
    () async {
      final aquarium = AquariumModel(
        id: 'tank-1',
        userId: 'user-1',
        name: 'Akwarium testowe',
        capacityLiters: 112,
        setupDate: DateTime(2025, 1, 1),
        type: 'Słodkowodne',
        createdAt: DateTime(2025, 1, 1),
      );
      final bytes = await PdfReportService().generateAquariumReportPdf(
        aquarium: aquarium,
        parametersHistory: [
          WaterParametersModel(
            id: 'measurement-1',
            aquariumId: aquarium.id,
            timestamp: DateTime.now(),
            ph: 7,
            kh: 5,
            gh: 8,
            no3: 15,
            po4: 1,
            fe: 0.2,
            temp: 25,
            nh3Nh4: 0.2,
            tds: 185,
            notes: 'Pomiar kontrolny',
          ),
        ],
        journalEntries: [
          JournalEntryModel(
            id: 'entry-1',
            aquariumId: aquarium.id,
            timestamp: DateTime.now(),
            entryType: JournalEntryType.waterChange,
            title: 'Podmiana wody',
            notes: 'Podmieniono wodę',
            percentageWaterChanged: 30,
          ),
        ],
      );

      expect(bytes, isNotEmpty);
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    },
  );
  test(
    'report aggregation filters the selected range and counts activities',
    () {
      final end = DateTime(2026, 11, 29, 18);
      final data = AquariumReportData.fromEntries(
        parameters: [
          WaterParametersModel(
            id: 'recent',
            aquariumId: 'tank',
            timestamp: end.subtract(const Duration(days: 1)),
            ph: 7,
            no3: 10,
            temp: 25,
            notes: '',
          ),
          WaterParametersModel(
            id: 'older',
            aquariumId: 'tank',
            timestamp: end.subtract(const Duration(days: 8)),
            ph: 6,
            no3: 20,
            temp: 24,
            notes: '',
          ),
          WaterParametersModel(
            id: 'outside',
            aquariumId: 'tank',
            timestamp: end.subtract(const Duration(days: 40)),
            ph: 8,
            no3: 50,
            temp: 26,
            notes: '',
          ),
        ],
        journalEntries: [
          JournalEntryModel(
            id: 'fertilize',
            aquariumId: 'tank',
            timestamp: end.subtract(const Duration(days: 2)),
            entryType: JournalEntryType.fertilizing,
            title: 'Nawożenie',
            notes: 'Po podmianie',
            fertilizerName: 'Mikro',
            fertilizerDose: 3,
            fertilizerUnit: 'ml',
          ),
          JournalEntryModel(
            id: 'water',
            aquariumId: 'tank',
            timestamp: end.subtract(const Duration(days: 3)),
            entryType: JournalEntryType.waterChange,
            title: 'Podmiana',
            notes: '',
          ),
          JournalEntryModel(
            id: 'outside-entry',
            aquariumId: 'tank',
            timestamp: end.subtract(const Duration(days: 20)),
            entryType: JournalEntryType.fertilizing,
            title: 'Stare nawożenie',
            notes: '',
          ),
        ],
        rangeDays: 14,
        rangeEnd: end,
      );

      expect(data.parameters.map((item) => item.id), ['recent', 'older']);
      expect(data.journalEntries.length, 2);
      expect(data.fertilizingCount, 1);
      expect(data.waterChangesCount, 1);
      final no3 = data.parameterStats.singleWhere(
        (statistic) => statistic.label == 'NO3',
      );
      expect(no3.latest, 10);
      expect(no3.average, 15);
      expect(no3.minimum, 10);
      expect(no3.maximum, 20);
    },
  );
}
