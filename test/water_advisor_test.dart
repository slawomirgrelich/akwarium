import 'package:akwarium/ai_scanner_service.dart';
import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/aquarium_firestore_model.dart';
import 'package:akwarium/models/water_advisor.dart';
import 'package:akwarium/screens/water_advisor_screen.dart';
import 'package:akwarium/services/ai_journal_service.dart';
import 'package:akwarium/services/aquarium_journal_service.dart';
import 'package:akwarium/services/partner_offers_service.dart';
import 'package:akwarium/services/pro_access_service.dart';
import 'package:akwarium/services/water_advisor_service.dart';
import 'package:akwarium/widgets/share_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeQuotaSource implements WaterAdvisorQuotaSource {
  _FakeQuotaSource() : quota = null;

  final WaterAdvisorQuota? quota;

  @override
  Future<WaterAdvisorQuota?> load({required bool isPro}) async =>
      isPro ? const WaterAdvisorQuota.pro() : quota;
}

class _MemoryJournal implements AiJournalRepository {
  final saved = <JournalEntryModel>[];

  @override
  Future<void> save(JournalEntryModel entry) async => saved.add(entry);

  @override
  Future<void> delete(JournalEntryModel entry) async => saved.remove(entry);
}

final _aquarium = AquariumModel(
  id: 't1',
  name: 'Holender 120',
  capacityLiters: 120,
  type: 'Holenderskie (roślinne)',
  equipment: const AquariumEquipment(co2System: 'Butla'),
);

WaterParametersModel _measurement(int day, {double? no3, double? ph}) =>
    WaterParametersModel(
      id: 'm$day',
      aquariumId: 't1',
      timestamp: DateTime.utc(2025, 1, day, 12),
      no3: no3,
      ph: ph,
      notes: '',
    );

void main() {
  group('WaterAdvisorResult.tryParse', () {
    test('applies fallbacks for unknown statuses and string findings', () {
      final result = WaterAdvisorResult.tryParse({
        'status': 'weird',
        'headline': ' Za dużo azotanów ',
        'keyFindings': [
          {'parameter': 'NO3', 'status': 'boom', 'message': '40 mg/l'},
          'Lekko kwaśna woda',
          {'parameter': ''},
          7,
        ],
        'actions': ['Podmień 30% wody', '', 3],
        'recommendedTags': ['water_tests', 'nope', 'algae_control', 'x'],
      })!;
      expect(result.status, WaterAdvisorStatus.attention);
      expect(result.headline, 'Za dużo azotanów');
      expect(result.keyFindings, hasLength(2));
      expect(result.keyFindings.first.status, WaterFindingStatus.warn);
      expect(result.keyFindings.last.message, 'Lekko kwaśna woda');
      expect(result.actions, ['Podmień 30% wody']);
      expect(result.recommendedTags, ['water_tests', 'algae_control']);
    });

    test('returns null for empty or invalid payloads', () {
      expect(WaterAdvisorResult.tryParse(null), isNull);
      expect(WaterAdvisorResult.tryParse({'status': 'optimal'}), isNull);
    });
  });

  test('payload keeps the newest 6 non-empty measurements in order', () {
    final measurements = [
      for (var day = 1; day <= 8; day++) _measurement(day, no3: day * 5.0),
      _measurement(9),
    ];
    final payload = buildWaterAdvisorPayload(
      aquarium: _aquarium,
      measurements: measurements,
      languageCode: 'pl',
    );
    final sent = payload['measurements']! as List;
    expect(sent, hasLength(6));
    expect((sent.first as Map)['no3'], 15.0);
    expect((sent.last as Map)['no3'], 40.0);
    expect(payload['hasCo2'], isTrue);
    expect(payload['hasPlants'], isTrue);
    expect(payload['volumeLiters'], 120);
  });

  group('WaterAdvisorService', () {
    test('maps fair-use and invalid input errors', () {
      final fairUse = WaterAdvisorService.mapFunctionsError(
        'resource-exhausted',
        {'reason': 'fair-use'},
      );
      expect(fairUse.reason, WaterAdvisorErrorReason.fairUse);
      final invalid = WaterAdvisorService.mapFunctionsError(
        'invalid-argument',
        null,
      );
      expect(invalid.reason, WaterAdvisorErrorReason.invalidInput);
      final quota = WaterAdvisorService.mapFunctionsError('permission-denied', {
        'reason': 'free-quota',
        'renewsAt': 1735732800000,
      });
      expect(quota.failure, AiDiagnosisFailure.freeLimitReached);
      expect(quota.renewsAt, isNotNull);
    });

    test('does not call the backend without measurements', () async {
      var calls = 0;
      final service = WaterAdvisorService(
        backendCall: (_) async {
          calls++;
          return {};
        },
      );
      await expectLater(
        service.analyze(
          aquarium: _aquarium,
          measurements: [_measurement(1)],
          languageCode: 'pl',
        ),
        throwsA(isA<WaterAdvisorException>()),
      );
      expect(calls, 0);
    });
  });

  group('WaterAdvisorScreen', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    Widget app(Widget child) => ChangeNotifierProvider<ProAccessService>(
      create: (_) => ProAccessService(),
      child: MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );

    testWidgets('shows the analysis result', (tester) async {
      final journal = _MemoryJournal();
      await tester.pumpWidget(
        app(
          WaterAdvisorScreen(
            aquarium: _aquarium,
            measurements: [_measurement(1, no3: 40, ph: 6.4)],
            quotaSource: _FakeQuotaSource(),
            journal: journal,
            offersService: PartnerOffersService.fixed(const []),
            service: WaterAdvisorService(
              backendCall: (payload) async => {
                'result': {
                  'status': 'critical',
                  'headline': 'Wysokie azotany',
                  'keyFindings': [
                    {'parameter': 'NO3', 'status': 'danger', 'message': '40'},
                  ],
                  'actions': ['Podmień wodę'],
                },
                'quota': {'plan': 'free', 'limit': 1, 'remaining': 0},
              },
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('waterAdvisorAnalyze')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('waterAdvisorStatus_critical')), findsOne);
      expect(find.text('Wysokie azotany'), findsOneWidget);
      expect(find.text('Podmień wodę'), findsOneWidget);
      expect(find.byKey(const Key('recommendedProductsSection')), findsNothing);
      final analyze = tester.widget<FilledButton>(
        find.byKey(const Key('waterAdvisorAnalyze')),
      );
      expect(analyze.onPressed, isNull);
      expect(find.byKey(const Key('waterAdvisorUnlockPro')), findsOneWidget);

      final entry = journal.saved.single;
      expect(entry.aquariumId, 't1');
      expect(entry.entryType, JournalEntryType.ai);
      expect(entry.title, 'AI Doradca: Wysokie azotany');
      expect(entry.notes, contains('• NO3: 40'));
      expect(entry.notes, contains('1. Podmień wodę'));

      // Sharing stays available to Free users after the quota is used.
      final share = find.byKey(const Key('waterAdvisorShare'));
      await tester.scrollUntilVisible(share, 200);
      await tester.tap(share);
      await tester.pumpAndSettle();
      final card = tester.widget<ShareCardWidget>(find.byType(ShareCardWidget));
      final data = card.data as DiagnosisShareCardData;
      expect(data.subject, 'Wysokie azotany');
      expect(data.status, ShareCardStatus.attention);
      expect(data.tankName, _aquarium.name);
      expect(find.text('Uwaga'), findsOneWidget);
      expect(find.text('Akwarysta PRO'), findsOneWidget);
    });

    testWidgets('shows a friendly message when the free limit is used', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          WaterAdvisorScreen(
            aquarium: _aquarium,
            measurements: [_measurement(1, no3: 10)],
            quotaSource: _FakeQuotaSource(),
            service: WaterAdvisorService(
              backendCall: (_) async => throw const WaterAdvisorException(
                AiDiagnosisFailure.freeLimitReached,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('waterAdvisorAnalyze')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('waterAdvisorError')), findsOneWidget);
      expect(find.textContaining('Wykorzystano darmową analizę'), findsOne);
      expect(find.byKey(const Key('waterAdvisorUnlockPro')), findsOneWidget);
    });
  });
}
