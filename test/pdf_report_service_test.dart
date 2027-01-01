import 'package:akwarium/widgets/report_range_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/aquarium_firestore_model.dart';
import 'package:akwarium/models/journal_preparation.dart';
import 'package:akwarium/services/aquarium_journal_service.dart';
import 'package:akwarium/services/pdf_report_service.dart';
import 'package:akwarium/utils/recurrence_interval.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  void expectPassport(List<int> bytes, int pages) {
    final pdf = String.fromCharCodes(bytes);
    expect(RegExp(r'/Type\s*/Page\b').allMatches(pdf), hasLength(pages));
    expect(
      'https://slawomirgrelich.github.io/akwarium1/'.allMatches(pdf),
      hasLength(pages),
    );
  }

  test('passports are always two pages with one link each', () async {
    final now = DateTime(2026, 12, 31);
    final aquarium = AquariumModel(
      id: 'tank',
      userId: 'user',
      name: 'Łąka · ąćęłńóśźż ĄĆĘŁŃÓŚŹŻ',
      capacityLiters: 230,
      setupDate: now,
      type: 'freshwater',
      createdAt: now,
    );
    final service = PdfReportService();
    expectPassport(
      await service.generateAquariumReportPdf(
        aquarium: aquarium,
        parametersHistory: const [],
        journalEntries: const [],
      ),
      2,
    );
    expectPassport(
      await service.generateAquariumReportPdf(
        aquarium: aquarium,
        generatedAt: now,
        parametersHistory: List.generate(
          3,
          (i) => WaterParametersModel(
            id: '$i',
            aquariumId: aquarium.id,
            timestamp: now.subtract(Duration(days: i)),
            ph: 7,
            kh: 5,
            gh: 8,
            no3: 60,
            no2: 0.02,
            po4: 1,
            fe: 0.2,
            k: 10,
            mg: 5,
            co2: 20,
            nh3Nh4: 0.1,
            tds: 180,
            chlorine: 0,
            temp: 25,
            notes: '',
          ),
        ),
        journalEntries: List.generate(
          40,
          (i) => JournalEntryModel(
            id: '$i',
            aquariumId: aquarium.id,
            timestamp: now.subtract(Duration(hours: i)),
            entryType: JournalEntryType.waterTreatment,
            title: 'Uzdatnianie',
            notes: 'Dłuższy opis\n' * 100,
          ),
        ),
        livestockEntries: List.generate(
          30,
          (i) => {'namePl': 'Gatunek $i', 'categoryLabel': 'fish', 'count': 2},
        ),
        maintenanceTasks: List.generate(
          20,
          (i) => MaintenanceTaskModel(
            id: 'task-$i',
            aquariumId: aquarium.id,
            taskType: 'filterCleaning',
            title: 'Zadanie $i',
            repeatFrequencyDays: 30,
            lastPerformedDate: now,
            nextDueDate: now.add(Duration(days: i)),
          ),
        ),
      ),
      2,
    );
  });

  test('sums repeated species and translates stored categories', () {
    const entries = [
      {'namePl': 'Neon Innesa', 'categoryLabel': 'fish', 'count': 1},
      {'namePl': 'neon  innesa', 'categoryLabel': 'fish', 'count': 1},
      {'namePl': 'Neon Innesa', 'categoryLabel': 'fish', 'count': 1},
      {'namePl': 'Krewetka Amano', 'categoryLabel': 'shrimp', 'count': 4},
      {'namePl': 'Anubias', 'category': 'flora', 'count': 2},
    ];
    final rows = aggregateLivestock(entries, PdfReportLabels.forLanguage('pl'));
    expect(
      rows.map((row) => (row.name, row.category, row.count)),
      unorderedEquals([
        ('Neon Innesa', 'Ryba', 3),
        ('Krewetka Amano', 'Krewetka', 4),
        ('Anubias', 'Roślina', 2),
      ]),
    );
    final german = PdfReportLabels.forLanguage('de');
    expect(german.categoryLabel('snail'), 'Schnecke');
    expect(german.categoryLabel('invertebrate'), 'Wirbelloses Tier');
  });

  test('journal descriptions do not repeat the title or event type', () {
    String describe(String title, String notes, {String language = 'pl'}) =>
        reportJournalDescription(
          JournalEntryModel(
            id: 'entry',
            aquariumId: 'tank',
            timestamp: DateTime(2026, 12, 31),
            entryType: JournalEntryType.waterChange,
            title: title,
            notes: notes,
          ),
          PdfReportLabels.forLanguage(language),
        );

    expect(
      describe('Podmiana wody', 'Podmiana wody Zadanie wykonane'),
      'Zadanie wykonane',
    );
    expect(
      describe('Podmiana wody', 'Zadanie wykonane', language: 'en'),
      'Task completed',
    );
    expect(describe('Cotygodniowa', 'Cotygodniowa'), 'Cotygodniowa');
    expect(describe('Podmiana wody', ''), '—');
    expect(
      describe('Filtr', 'Filtr zewnętrzny wyczyszczony'),
      'Filtr · Filtr zewnętrzny wyczyszczony',
    );
  });

  test('rounds to one decimal without hiding small readings', () {
    final polish = PdfReportLabels.forLanguage('pl');
    final english = PdfReportLabels.forLanguage('en');
    expect(
      [
        7.325,
        8.667,
        23.933,
        230.0,
        0.02,
        0.0,
      ].map((value) => formatReportNumber(value, polish)),
      ['7,3', '8,7', '23,9', '230', '<0,1', '0'],
    );
    expect(formatReportNumber(287.5, english), '287.5');
  });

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
          JournalEntryModel(
            id: 'entry-biological',
            aquariumId: aquarium.id,
            timestamp: DateTime.now(),
            entryType: JournalEntryType.biological,
            title: 'Uzupełnienie bakterii',
            notes: 'Po uruchomieniu filtracji',
            biologicalProductName: 'Starter bakteryjny',
            biologicalDose: 10,
            biologicalUnit: 'ml',
            preparations: const [
              JournalPreparation(
                name: 'Starter bakteryjny',
                dose: 10,
                unit: 'ml',
              ),
              JournalPreparation(
                name: 'Neutralizator chloru',
                dose: 5,
                unit: 'ml',
              ),
            ],
          ),
        ],
        livestockEntries: const [
          {'namePl': 'Neon Innesa', 'categoryLabel': 'Ryby', 'count': 8},
        ],
        maintenanceTasks: [
          MaintenanceTaskModel(
            id: 'filter-6m',
            aquariumId: aquarium.id,
            taskType: 'filterCleaning',
            title: 'Wymiana wkładu filtracyjnego',
            repeatFrequencyDays: 180,
            intervalCount: 6,
            intervalUnit: RecurrenceUnit.months,
            lastPerformedDate: DateTime.now(),
            nextDueDate: DateTime.now().add(const Duration(days: 180)),
          ),
        ],
      );

      expect(bytes, isNotEmpty);
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      expectPassport(bytes, 2);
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
      expect(no3.samples.map((sample) => sample.$2), [20, 10]);
      expect(no3.average, 15);
      expect(no3.minimum, 10);
      expect(no3.maximum, 20);
    },
  );

  test('localizes technical aquarium type keys for Polish and English', () {
    final polish = PdfReportLabels.forLanguage('pl');
    final english = PdfReportLabels.forLanguage('en');
    final german = PdfReportLabels.forLanguage('de');

    expect(polish.localizedAquariumType('freshwater'), 'Słodkowodne');
    expect(polish.localizedAquariumType('marine'), 'Morskie');
    expect(polish.localizedAquariumType('planted'), 'Roślinne / holenderskie');
    expect(polish.localizedAquariumType('biotope'), 'Biotopowe');
    expect(polish.localizedAquariumType('shrimp'), 'Krewetkarium');
    expect(polish.localizedAquariumType('brackish'), 'Słonawowodne');
    expect(polish.localizedAquariumType('unrecognized_type'), 'Inne');
    expect(english.localizedAquariumType('freshwater'), 'Freshwater');
    expect(english.localizedAquariumType('marine'), 'Marine');
    expect(english.localizedAquariumType('planted'), 'Planted / Dutch');
    expect(english.localizedAquariumType('brackish'), 'Brackish');
    expect(english.localizedAquariumType('unrecognized_type'), 'Other');
    expect(german.passport, 'Aquarium-Pass');
    expect(german.localizedAquariumType('freshwater'), 'Süßwasser');
    expect(
      german.localizedAquariumType('planted'),
      'Pflanzenaquarium / Holland-Stil',
    );
  });

  test('counts long filter cycles in the 12-month maintenance plan', () {
    MaintenanceTaskModel task(int months, String id) => MaintenanceTaskModel(
      id: id,
      aquariumId: 'tank-1',
      taskType: 'filterCleaning',
      title: 'Wkład $months miesięcy',
      repeatFrequencyDays: months * 30,
      intervalCount: months,
      intervalUnit: RecurrenceUnit.months,
      lastPerformedDate: DateTime(2025, 10, 1),
      nextDueDate: DateTime(2026, 1, 1),
    );

    expect(
      countMaintenanceOccurrences(task: task(1, 'one'), from: DateTime(2026)),
      12,
    );
    expect(
      countMaintenanceOccurrences(task: task(2, 'two'), from: DateTime(2026)),
      6,
    );
    expect(
      countMaintenanceOccurrences(task: task(6, 'six'), from: DateTime(2026)),
      2,
    );
    expect(
      countMaintenanceOccurrences(task: task(12, 'year'), from: DateTime(2026)),
      1,
    );
  });

  testWidgets('report range selector keeps full labels on compact widths', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(300, 500));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 260,
              child: ReportRangeSelector(selectedDays: 30, onSelected: (_) {}),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Ostatnie 7 dni'), findsOneWidget);
    expect(find.text('Ostatnie 14 dni'), findsOneWidget);
    expect(find.text('Ostatnie 30 dni'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
