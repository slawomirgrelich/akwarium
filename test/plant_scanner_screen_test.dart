import 'dart:typed_data';

import 'package:akwarium/ai_scanner_service.dart';
import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/plant_scan.dart';
import 'package:akwarium/models/user_data_model.dart';
import 'package:akwarium/screens/plant_scanner_screen.dart';
import 'package:akwarium/screens/tank_fertilizer_schedule_screen.dart';
import 'package:akwarium/services/ai_journal_service.dart';
import 'package:akwarium/services/aquarium_journal_service.dart';
import 'package:akwarium/services/plant_scan_service.dart';
import 'package:akwarium/services/pro_access_service.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeQuotaSource implements PlantScanQuotaSource {
  FakeQuotaSource([this.quota]);

  final PlantScanQuota? quota;

  @override
  Future<PlantScanQuota?> load({required bool isPro}) async =>
      isPro ? const PlantScanQuota.pro() : quota;
}

final _image = Uint8List.fromList(
  img.encodePng(img.Image(width: 8, height: 8)),
);

Map<String, dynamic> _response(String goal) => {
  'goal': goal,
  'result': {
    if (goal != 'diagnose')
      'identification': {
        'commonName': 'Rotala',
        'latinName': 'Rotala rotundifolia',
        'confidence': 91,
        'alternatives': [
          {'latinName': 'Rotala indica', 'confidence': 6},
        ],
      },
    if (goal != 'identify')
      'diagnosis': {
        'condition': 'minor',
        'summary': 'Lekki niedobór żelaza.',
        'issues': [
          {'type': 'deficiency', 'name': 'Niedobór żelaza', 'confidence': 70},
        ],
        'actions': ['Dodaj mikroelementy'],
      },
  },
  'quota': {'plan': 'free', 'limit': 1, 'remaining': 0, 'periodDays': 7},
};

Widget _app(Widget child, {bool pro = false}) =>
    ChangeNotifierProvider<ProAccessService>(
      create: (_) => pro
          ? ProAccessService(user: UserDataModel(uid: 'pro', isProUser: true))
          : ProAccessService(),
      child: MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );

PlantScannerScreen _screen({
  PlantScanBackendCall? backend,
  PlantScanQuota? quota,
  InMemoryPlantScanHistoryRepository? history,
  AiJournalRepository? journal,
}) => PlantScannerScreen(
  service: PlantScanService(
    useMock: false,
    backendCall: backend ?? (payload) async => _response('both'),
  ),
  historyRepository: history ?? InMemoryPlantScanHistoryRepository(),
  quotaSource: FakeQuotaSource(quota),
  tanks: const [ScheduleTankRef('tank-a', 'Roślinniak')],
  thumbnailBuilder: (_) async => '',
  initialImageBytes: _image,
  journal: journal,
  clock: () => DateTime(2025, 3, 10, 12),
);

class _MemoryJournal implements AiJournalRepository {
  final entries = <String, JournalEntryModel>{};

  @override
  Future<void> save(JournalEntryModel entry) async => entries[entry.id] = entry;

  @override
  Future<void> delete(JournalEntryModel entry) async =>
      entries.remove(entry.id);
}

List<PlantScanRecord> _records(int count) => [
  for (var i = 1; i <= count; i++)
    PlantScanRecord(
      id: 'r$i',
      goal: PlantScanGoal.both,
      createdAt: DateTime(2025, 3, i),
      result: PlantScanResult.fromJson(
        _response('both')['result'] as Map<String, dynamic>,
        goal: PlantScanGoal.both,
      ),
    ),
];

Future<void> _scrollTo(WidgetTester tester, Finder finder) => tester
    .scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pump(WidgetTester tester, Widget widget) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(widget);
    await tester.pumpAndSettle();
  }

  testWidgets('goal switch sends the selected goal and shows only species', (
    tester,
  ) async {
    final payloads = <Map<String, Object?>>[];
    await pump(
      tester,
      _app(
        _screen(
          backend: (payload) async {
            payloads.add(payload);
            return _response(payload['goal']! as String);
          },
        ),
      ),
    );
    final l10n = await AppLocalizations.delegate.load(const Locale('pl'));

    await tester.tap(find.text(l10n.plantScanGoalIdentify));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('plantScanAnalyze')));
    await tester.pumpAndSettle();

    expect(payloads.single['goal'], 'identify');
    expect(payloads.single['mode'], 'plant');
    expect(find.byKey(const Key('plantScanSpeciesSection')), findsOneWidget);
    expect(find.byKey(const Key('plantScanDiagnosisSection')), findsNothing);
    expect(find.text('Rotala rotundifolia'), findsWidgets);
    expect(find.byKey(const Key('plantScanQuickActions')), findsOneWidget);
  });

  testWidgets('"both" renders species and diagnosis as separate sections', (
    tester,
  ) async {
    final history = InMemoryPlantScanHistoryRepository();
    await pump(tester, _app(_screen(history: history), pro: true));

    await tester.tap(find.byKey(const Key('plantScanAnalyze')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('plantScanSpeciesSection')), findsOneWidget);
    expect(find.byKey(const Key('plantScanDiagnosisSection')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('plantScanSpeciesSection')),
        matching: find.textContaining('Niedobór żelaza'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('plantScanDiagnosisSection')),
        matching: find.textContaining('Niedobór żelaza'),
      ),
      findsOneWidget,
    );
    expect(history.records, hasLength(1));
  });

  testWidgets('saves each scan to the tank journal unless switched off', (
    tester,
  ) async {
    final journal = _MemoryJournal();
    final history = InMemoryPlantScanHistoryRepository();
    await pump(
      tester,
      _app(_screen(history: history, journal: journal), pro: true),
    );

    await tester.tap(find.byKey(const Key('plantScanAnalyze')));
    await tester.pumpAndSettle();

    final entry = journal.entries.values.single;
    expect(entry.aquariumId, 'tank-a');
    expect(entry.entryType, JournalEntryType.ai);
    expect(entry.title, 'Skaner AI: Rotala');
    expect(entry.notes, contains('• Niedobór żelaza'));
    expect(history.records.single.tankId, 'tank-a');

    await tester.tap(find.byKey(const Key('plantScanJournalSwitch')));
    await tester.tap(find.byKey(const Key('plantScanAnalyze')));
    await tester.pumpAndSettle();
    expect(journal.entries, hasLength(1));
    expect(history.records, hasLength(2));
  });

  testWidgets('saves a history entry to the journal once', (tester) async {
    final journal = _MemoryJournal();
    final history = InMemoryPlantScanHistoryRepository(_records(1));
    await pump(tester, _app(_screen(history: history, journal: journal)));

    for (var i = 0; i < 2; i++) {
      await _scrollTo(tester, find.byKey(const Key('plantScanHistoryFull_r1')));
      await tester.tap(find.byKey(const Key('plantScanHistoryFull_r1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('plantScanRecordToJournal')));
      await tester.pumpAndSettle();
    }

    final entry = journal.entries.values.single;
    expect(entry.id, 'ai_scan_r1');
    expect(entry.timestamp, DateTime(2025, 3, 1));
    expect(history.records.single.tankName, 'Roślinniak');
  });

  testWidgets('fish diagnosis uses the unchanged issue types and labels', (
    tester,
  ) async {
    await pump(
      tester,
      _app(
        _screen(
          backend: (payload) async => {
            'goal': 'diagnose',
            'result': {
              'diagnosis': {
                'condition': 'attention',
                'summary': 'Białe kropki na płetwach.',
                'issues': [
                  {'type': 'pest', 'name': 'Ospa rybia', 'confidence': 60},
                  {'type': 'other', 'name': 'Postrzępione płetwy'},
                ],
                'actions': ['Sprawdź parametry wody'],
              },
            },
            'quota': {'plan': 'pro'},
          },
        ),
        pro: true,
      ),
    );
    final l10n = await AppLocalizations.delegate.load(const Locale('pl'));
    expect(find.textContaining('ryby lub rośliny'), findsOneWidget);

    await tester.tap(find.text(l10n.plantScanGoalDiagnose));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('plantScanAnalyze')));
    await tester.pumpAndSettle();

    final diagnosis = find.byKey(const Key('plantScanDiagnosisSection'));
    expect(diagnosis, findsOneWidget);
    expect(find.byKey(const Key('plantScanSpeciesSection')), findsNothing);
    for (final text in ['Szkodniki / pasożyty', 'Inne obserwacje', 'Ospa']) {
      expect(
        find.descendant(of: diagnosis, matching: find.textContaining(text)),
        findsWidgets,
      );
    }
  });

  testWidgets('quick actions match the recognized subject', (tester) async {
    await pump(
      tester,
      _app(
        _screen(
          backend: (payload) async => {
            'goal': 'identify',
            'result': {
              'subjectType': 'fish',
              'identification': {'commonName': 'Neonek'},
            },
          },
        ),
        pro: true,
      ),
    );

    await tester.tap(find.byKey(const Key('plantScanAnalyze')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('plantScanWaterParameters')), findsOneWidget);
    expect(find.byKey(const Key('plantScanStocking')), findsOneWidget);
    expect(find.byKey(const Key('plantScanCalculator')), findsNothing);
    expect(find.byKey(const Key('plantScanSchedule')), findsNothing);
  });

  testWidgets('plants keep fertilizer quick actions', (tester) async {
    await pump(tester, _app(_screen(), pro: true));

    await tester.tap(find.byKey(const Key('plantScanAnalyze')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('plantScanCalculator')), findsOneWidget);
    expect(find.byKey(const Key('plantScanSchedule')), findsOneWidget);
    expect(find.byKey(const Key('plantScanWaterParameters')), findsNothing);
    expect(find.byKey(const Key('plantScanStocking')), findsNothing);
  });

  testWidgets('backend errors show a localized message without leaking data', (
    tester,
  ) async {
    await pump(
      tester,
      _app(
        _screen(
          backend: (_) => throw FirebaseFunctionsException(
            code: 'unavailable',
            message: 'socket to 10.0.0.5 failed for user@example.com',
            details: const {'providerError': 'raw model body'},
          ),
        ),
        pro: true,
      ),
    );
    final l10n = await AppLocalizations.delegate.load(const Locale('pl'));

    await tester.tap(find.byKey(const Key('plantScanAnalyze')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('plantScanError')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('plantScanErrorMessage'))).data,
      localizedAiScannerFailure(l10n, AiDiagnosisFailure.network),
    );
    expect(find.textContaining('user@example.com'), findsNothing);
    expect(find.textContaining('raw model body'), findsNothing);
    expect(find.byKey(const Key('plantScanResult')), findsNothing);
  });

  testWidgets('Free limit reached disables analysis and explains PRO', (
    tester,
  ) async {
    await pump(
      tester,
      _app(
        _screen(
          quota: PlantScanQuota.fromLastScan(
            DateTime(2025, 3, 8),
            DateTime(2025, 3, 10, 12),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('plantScanQuotaExhausted')), findsOneWidget);
    expect(find.textContaining(formatPlantScanDate(DateTime(2025, 3, 15), 'pl')), findsWidgets);
    final button = tester.widget<FilledButton>(
      find.byKey(const Key('plantScanAnalyze')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('Free counter shows remaining scan and the server limit error', (
    tester,
  ) async {
    await pump(
      tester,
      _app(
        _screen(
          quota: PlantScanQuota.fromLastScan(null, DateTime(2025, 3, 10)),
          backend: (_) => throw FirebaseFunctionsException(
            code: 'permission-denied',
            message: 'limit',
            details: {
              'reason': 'free-quota',
              'renewsAt': DateTime(2025, 3, 12).millisecondsSinceEpoch,
            },
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('plantScanQuota')), findsOneWidget);

    await tester.tap(find.byKey(const Key('plantScanAnalyze')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('plantScanError')), findsOneWidget);
    expect(find.textContaining(formatPlantScanDate(DateTime(2025, 3, 12), 'pl')), findsWidgets);
    expect(find.byKey(const Key('plantScanQuotaExhausted')), findsOneWidget);
  });

  testWidgets('Free history shows 2 full entries and opens older ones', (
    tester,
  ) async {
    final history = InMemoryPlantScanHistoryRepository(_records(4));
    await pump(tester, _app(_screen(history: history)));

    await _scrollTo(
      tester,
      find.byKey(const Key('plantScanHistoryCompact_r1')),
    );
    expect(find.byKey(const Key('plantScanHistoryFull_r4')), findsOneWidget);
    expect(find.byKey(const Key('plantScanHistoryFull_r3')), findsOneWidget);
    expect(find.byKey(const Key('plantScanHistoryCompact_r2')), findsOneWidget);
    expect(find.byKey(const Key('plantScanHistoryFull_r1')), findsNothing);

    await tester.tap(find.byKey(const Key('plantScanHistoryCompact_r1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('plantScanEditNote')), findsOneWidget);
    expect(find.byKey(const Key('plantScanSpeciesSection')), findsOneWidget);
  });

  testWidgets('PRO history shows all entries, edits notes and compares', (
    tester,
  ) async {
    final history = InMemoryPlantScanHistoryRepository(_records(3));
    await pump(tester, _app(_screen(history: history), pro: true));

    await _scrollTo(tester, find.byKey(const Key('plantScanHistoryFull_r1')));
    expect(find.byKey(const Key('plantScanHistoryFull_r3')), findsOneWidget);
    expect(find.byKey(const Key('plantScanHistoryFull_r2')), findsOneWidget);
    expect(find.byKey(const Key('plantScanQuota')), findsOneWidget);

    await tester.tap(find.byKey(const Key('plantScanHistoryFull_r1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('plantScanEditNote')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('plantScanNoteField')),
      'Po nawożeniu',
    );
    final l10n = await AppLocalizations.delegate.load(const Locale('pl'));
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();
    expect(
      history.records.firstWhere((record) => record.id == 'r1').note,
      'Po nawożeniu',
    );

    await _scrollTo(tester, find.byKey(const Key('plantScanCompare')));
    await tester.tap(find.byKey(const Key('plantScanCompare')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('plantScanComparison')), findsOneWidget);
  });
}
