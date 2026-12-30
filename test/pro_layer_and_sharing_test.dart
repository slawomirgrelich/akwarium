import 'dart:async';

import 'package:akwarium/aquarium_calculators_screen.dart';
import 'package:akwarium/aquarium_calculators_service.dart';
import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/l10n/app_localizations_pl.dart';
import 'package:akwarium/models/paywall_telemetry_models.dart';
import 'package:akwarium/models/plant_scan.dart';
import 'package:akwarium/models/user_data_model.dart';
import 'package:akwarium/screens/plant_scanner_screen.dart';
import 'package:akwarium/screens/pro_benefits_screen.dart';
import 'package:akwarium/services/paywall_telemetry.dart';
import 'package:akwarium/services/plan_limits.dart';
import 'package:akwarium/services/pro_access_service.dart';
import 'package:akwarium/services/pro_store_gateway.dart';
import 'package:akwarium/widgets/plan_comparison_table.dart';
import 'package:akwarium/widgets/pro_paywall_dialog.dart';
import 'package:akwarium/widgets/share_summary_card.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeStore implements ProStoreGateway {
  final purchases = StreamController<List<PurchaseDetails>>.broadcast();
  int restoreCalls = 0;
  Future<void> Function()? onRestore;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => purchases.stream;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) async =>
      ProductDetailsResponse(
        productDetails: [
          for (final id in ids)
            ProductDetails(
              id: id,
              title: id,
              description: id,
              price: '1,00 zł',
              rawPrice: 1,
              currencyCode: 'PLN',
            ),
        ],
        notFoundIDs: const [],
      );

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async =>
      true;

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    restoreCalls++;
    await onRestore?.call();
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {}
}

final l10n = AppLocalizationsPl();

ProAccessService proUser() =>
    ProAccessService(user: const UserDataModel(uid: 'pro', isProUser: true));

Widget host(Widget home, {ProAccessService? access}) =>
    ChangeNotifierProvider<ProAccessService>(
      create: (_) => access ?? ProAccessService(),
      child: MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );

Widget paywallHost(
  ProStoreGateway store, {
  ProAccessService? access,
  Duration restoreTimeout = const Duration(seconds: 12),
}) => host(
  Builder(
    builder: (context) => Scaffold(
      body: TextButton(
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) =>
              ProPaywallDialog(store: store, restoreTimeout: restoreTimeout),
        ),
        child: const Text('open'),
      ),
    ),
  ),
  access: access,
);

Future<void> useLargeView(WidgetTester tester) async {
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> tapRestore(WidgetTester tester) async {
  final restore = find.byKey(const Key('proRestoreButton'));
  await tester.ensureVisible(restore);
  await tester.tap(restore);
  await tester.pump();
}

const sampleData = ShareSummaryData(
  title: 'Wynik',
  subtitle: 'Opis',
  icon: Icons.eco_outlined,
  rows: [
    ShareSummaryRow('Dawka', '2 ml', emphasized: true),
    ShareSummaryRow('Pusty', '  '),
  ],
  notesTitle: 'Działania',
  notes: ['Podmień wodę', ' '],
  footer: '1 sty 2026',
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('plan limits', () {
    test('Free catalog limit is 2 and every gate reads PlanLimits', () {
      expect(PlanLimits.freeFertilizerActiveItems, 2);
      expect(ProAccessService.freeFertilizerLimit, 2);
      expect(ProAccessService.freeAquariumLimit, PlanLimits.freeAquariums);
      expect(PlantScanQuota.freeScansPerPeriod, 1);
      expect(PlantScanQuota.freePeriodDays, 7);
      expect(freeFullEntries, 2);
    });

    test('comparison rows show the same Free limits as the gates', () {
      final rows = {
        for (final row in planComparisonRows(l10n)) row.feature: row,
      };
      expect(rows[l10n.planRowCatalog]!.free, 'Do 2 aktywnych pozycji');
      expect(rows[l10n.planRowScanner]!.free, contains('1 skan na 7 dni'));
      expect(rows[l10n.planRowScanner]!.free, contains('2 pełne karty'));
      expect(
        rows[l10n.planRowReminders]!.free,
        contains('do ${PlanLimits.freeActiveReminders} przypomnień'),
      );
      expect(rows[l10n.planRowSolutionCalculator]!.free, isNull);
      expect(rows[l10n.planRowSharing]!.free, isNotNull);
      expect(l10n.fertilizerCatalogDescription(2), contains('2'));
    });
  });

  group('paywall', () {
    testWidgets('restore with no purchases explains nothing was found', (
      tester,
    ) async {
      await useLargeView(tester);
      final store = FakeStore();
      store.onRestore = () async => store.purchases.add(const []);
      await tester.pumpWidget(paywallHost(store));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(PlanComparisonTable), findsOneWidget);
      await tapRestore(tester);
      await tester.pumpAndSettle();
      expect(store.restoreCalls, 1);
      expect(find.text(l10n.proRestoreNothingFound), findsOneWidget);
    });

    testWidgets('restore without store response times out gracefully', (
      tester,
    ) async {
      await useLargeView(tester);
      final store = FakeStore();
      await tester.pumpWidget(
        paywallHost(store, restoreTimeout: const Duration(seconds: 2)),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tapRestore(tester);
      expect(find.text(l10n.proRestoreInProgress), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text(l10n.proRestoreNothingFound), findsOneWidget);
    });

    testWidgets('restore network failure shows a generic message', (
      tester,
    ) async {
      await useLargeView(tester);
      final store = FakeStore()
        ..onRestore = () async => throw StateError('socket: secret-host');
      await tester.pumpWidget(paywallHost(store));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tapRestore(tester);
      await tester.pumpAndSettle();
      expect(find.text(l10n.proRestoreFailed), findsOneWidget);
      expect(find.textContaining('secret-host'), findsNothing);
    });

    testWidgets('failed activation never leaks backend errors', (tester) async {
      await useLargeView(tester);
      final store = FakeStore();
      store.onRestore = () async => store.purchases.add([
        PurchaseDetails(
          productID: 'akwarysta_pro_yearly',
          verificationData: PurchaseVerificationData(
            localVerificationData: 'local',
            serverVerificationData: 'token-123',
            source: 'google_play',
          ),
          transactionDate: '0',
          status: PurchaseStatus.restored,
        ),
      ]);
      await tester.pumpWidget(paywallHost(store));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tapRestore(tester);
      await tester.pumpAndSettle();
      expect(find.text(l10n.proActivationFailedGeneric), findsOneWidget);
      expect(find.textContaining('Zaloguj'), findsNothing);
      expect(find.textContaining('token-123'), findsNothing);
      expect(find.byType(ProPaywallDialog), findsOneWidget);
    });

    testWidgets('PRO users see the active state without purchase buttons', (
      tester,
    ) async {
      await useLargeView(tester);
      await tester.pumpWidget(paywallHost(FakeStore(), access: proUser()));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('proPaywallActive')), findsOneWidget);
      expect(find.text(l10n.proActiveTitle), findsOneWidget);
      expect(find.byKey(const Key('proRestoreButton')), findsNothing);
      await tester.tap(find.text(l10n.closeAction));
      await tester.pumpAndSettle();
      expect(find.byType(ProPaywallDialog), findsNothing);
    });
  });

  group('paywall telemetry', () {
    late List<(PaywallSource, PaywallEvent)> events;
    late PaywallTelemetry previous;

    setUp(() {
      events = [];
      previous = PaywallTelemetry.instance;
      PaywallTelemetry.instance = PaywallTelemetry(
        writer: (source, event, _) async => events.add((source, event)),
      );
    });
    tearDown(() => PaywallTelemetry.instance = previous);

    testWidgets('paywall records its source on open and purchase click', (
      tester,
    ) async {
      await useLargeView(tester);
      final store = FakeStore();
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => ProPaywallDialog.show(
                context,
                source: PaywallSource.aiScanner,
                store: store,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(events, [(PaywallSource.aiScanner, PaywallEvent.view)]);

      final buy = find.byKey(const Key('proPurchaseButton'));
      await tester.ensureVisible(buy);
      await tester.tap(buy);
      await tester.pump();
      expect(events.last, (PaywallSource.aiScanner, PaywallEvent.click));
    });

    testWidgets('benefits screen counts one view and forwards its source', (
      tester,
    ) async {
      await useLargeView(tester);
      await tester.pumpWidget(
        host(
          ProBenefitsScreen(
            source: PaywallSource.fertilizerCatalog,
            store: FakeStore(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final choose = find.byKey(const Key('proBenefitsChoosePlan'));
      await tester.ensureVisible(choose);
      await tester.tap(choose);
      await tester.pumpAndSettle();
      expect(find.byType(ProPaywallDialog), findsOneWidget);
      expect(events, [(PaywallSource.fertilizerCatalog, PaywallEvent.view)]);
    });

    testWidgets('telemetry failure never blocks the paywall', (tester) async {
      await useLargeView(tester);
      PaywallTelemetry.instance = PaywallTelemetry(
        writer: (_, _, _) async => throw StateError('offline'),
      );
      await tester.pumpWidget(paywallHost(FakeStore()));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(PlanComparisonTable), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('benefits screen', () {
    testWidgets('Free shows comparison, plan choice and restore', (
      tester,
    ) async {
      await useLargeView(tester);
      final store = FakeStore()..onRestore = () async {};
      await tester.pumpWidget(host(ProBenefitsScreen(store: store)));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('proBenefitsStatusFree')), findsOneWidget);
      expect(find.byType(PlanComparisonTable), findsOneWidget);
      expect(find.text(l10n.proDataNeverBlocked), findsOneWidget);
      expect(find.byKey(const Key('proBenefitsChoosePlan')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('proBenefitsRestore')));
      await tester.tap(find.byKey(const Key('proBenefitsRestore')));
      await tester.pumpAndSettle();
      expect(find.byType(ProPaywallDialog), findsOneWidget);
      expect(store.restoreCalls, 1);
    });

    testWidgets('restore is disabled with a hint when no store is supported', (
      tester,
    ) async {
      await useLargeView(tester);
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      try {
        await tester.pumpWidget(host(const ProBenefitsScreen()));
        await tester.pumpAndSettle();
        final restore = tester.widget<ButtonStyleButton>(
          find.byKey(const Key('proBenefitsRestore')),
        );
        expect(restore.onPressed, isNull);
        expect(
          find.byKey(const Key('proBenefitsRestoreUnavailable')),
          findsOneWidget,
        );
        expect(find.text(l10n.proRestoreUnavailableHint), findsOneWidget);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('scanner row splits details into readable lines', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(
          const Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: PlanComparisonTable(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final first = find.text('Bez limitu skanów');
      final second = find.text('Pełna historia');
      final third = find.text('Porównanie w czasie');
      for (final line in [first, second, third]) {
        expect(line, findsOneWidget);
      }
      expect(
        tester.getTopLeft(second).dy,
        greaterThan(tester.getBottomLeft(first).dy),
      );
      expect(
        tester.getTopLeft(third).dy,
        greaterThan(tester.getBottomLeft(second).dy),
      );
      expect(find.text('1 skan na 7 dni'), findsOneWidget);
      expect(find.text('Skaner AI'), findsOneWidget);
      expect(find.text('Skaner AI roślin'), findsNothing);
      for (final line in [
        'Wszystkie zbiorniki',
        'Cykliczne alerty',
        'i podmiany',
      ]) {
        expect(find.text(line), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('PRO shows active status and hides plan choice', (
      tester,
    ) async {
      await useLargeView(tester);
      await tester.pumpWidget(
        host(ProBenefitsScreen(store: FakeStore()), access: proUser()),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('proBenefitsStatusPro')), findsOneWidget);
      expect(find.byKey(const Key('proBenefitsChoosePlan')), findsNothing);
      expect(find.byKey(const Key('proBenefitsRestore')), findsOneWidget);
    });
  });

  group('share cards', () {
    test('plain text skips empty rows and notes', () {
      expect(
        sampleData.toPlainText(),
        'Wynik\nOpis\n\nDawka: 2 ml\n\nDziałania\n• Podmień wodę'
        '\n\n— Akwarysta · 1 sty 2026',
      );
      expect(
        sampleData.fileName(DateTime(2026, 3, 4)),
        'akwarysta-wynik-20260304.png',
      );
    });

    testWidgets('card renders without borders or shadows', (tester) async {
      await useLargeView(tester);
      await tester.pumpWidget(
        host(
          const SingleChildScrollView(
            child: ShareSummaryCard(data: sampleData),
          ),
        ),
      );
      final card = find.byType(ShareSummaryCard);
      final decorations = [
        ...tester
            .widgetList<DecoratedBox>(
              find.descendant(of: card, matching: find.byType(DecoratedBox)),
            )
            .map((box) => box.decoration),
        ...tester
            .widgetList<Container>(
              find.descendant(of: card, matching: find.byType(Container)),
            )
            .map((box) => box.decoration),
      ].whereType<BoxDecoration>();
      expect(decorations, isNotEmpty);
      for (final decoration in decorations) {
        expect(decoration.border, isNull);
        expect(decoration.boxShadow, isNull);
      }
      expect(find.text('Pusty'), findsNothing);
      expect(find.text('Akwarysta'), findsOneWidget);
    });

    testWidgets('preview shares via handler and reports text fallback', (
      tester,
    ) async {
      await useLargeView(tester);
      ShareSummaryData? shared;
      await tester.pumpWidget(
        host(
          ShareSummaryPreviewScreen(
            data: sampleData,
            handler: ({required boundaryKey, required data, required subject}) {
              shared = data;
              expect(boundaryKey.currentContext, isNotNull);
              return Future.value(ShareSummaryOutcome.textOnly);
            },
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('shareSummaryShareButton')));
      await tester.pumpAndSettle();
      expect(shared, same(sampleData));
      expect(find.text(l10n.shareSummaryTextOnly), findsOneWidget);
    });

    testWidgets('preview shows a generic error when sharing fails', (
      tester,
    ) async {
      await useLargeView(tester);
      await tester.pumpWidget(
        host(
          ShareSummaryPreviewScreen(
            data: sampleData,
            handler: ({
              required boundaryKey,
              required data,
              required subject,
            }) => Future.error(StateError('/tmp/private/path')),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('shareSummaryShare')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.shareSummaryFailed), findsOneWidget);
      expect(find.textContaining('/tmp/private'), findsNothing);
    });

    test('scan share data separates species and diagnosis', () {
      const result = PlantScanResult(
        goal: PlantScanGoal.both,
        identification: PlantIdentification(
          primary: PlantSpeciesMatch(
            commonName: 'Rotala',
            latinName: 'Rotala rotundifolia',
            confidence: 91,
          ),
          alternatives: [PlantSpeciesMatch(commonName: 'Ludwigia')],
        ),
        diagnosis: PlantDiagnosis(
          condition: PlantCondition.attention,
          summary: 'Bladnięcie liści',
          issues: [PlantIssue(kind: PlantIssueKind.deficiency, name: 'Żelazo')],
          actions: ['Dawkuj mikro'],
        ),
      );
      final data = buildPlantScanShareData(
        l10n,
        result,
        scannedAt: DateTime(2026, 1, 1, 12),
        localeName: 'pl',
      );
      final text = data.toPlainText();
      expect(data.title, l10n.plantScanShareTitle);
      expect(data.subtitle, 'Bladnięcie liści');
      expect(
        text,
        contains(
          '${l10n.plantScanSpeciesSection}: Rotala (Rotala rotundifolia) · 91%',
        ),
      );
      expect(text, contains('${l10n.plantScanAlternatives}: Ludwigia'));
      expect(
        text,
        contains(
          '${l10n.plantScanDiagnosisSection}: '
          '${plantConditionLabel(l10n, PlantCondition.attention)}',
        ),
      );
      expect(text, contains(': Żelazo'));
      expect(text, contains('• Dawkuj mikro'));
    });

    test('identify-only scan omits diagnosis from the shared card', () {
      const result = PlantScanResult(
        goal: PlantScanGoal.identify,
        identification: PlantIdentification(
          primary: PlantSpeciesMatch(latinName: 'Anubias nana'),
        ),
        diagnosis: PlantDiagnosis(summary: 'ignored'),
      );
      final data = buildPlantScanShareData(
        l10n,
        result,
        scannedAt: DateTime(2026, 1, 1),
      );
      expect(data.rows.single.value, 'Anubias nana');
      expect(data.notes, isEmpty);
      expect(data.toPlainText(), isNot(contains('ignored')));
    });

    test('calculator share data contains the computed dosing', () {
      final recipe = saltRecipes.first;
      final dose = calculateFertilizerDose(
        aquariumLiters: 100,
        solutionMl: 500,
        saltGrams: 50,
        targetPpm: 10,
        saltFactor: recipe.factor,
      );
      final data = buildFertilizerCalculatorShareData(
        l10n,
        recipe: recipe,
        aquariumLiters: 100,
        solutionMl: 500,
        saltGrams: 50,
        targetPpm: 10,
        result: dose,
      );
      final text = data.toPlainText();
      expect(text, contains('${l10n.netCapacity}: 100 l'));
      expect(text, contains('${l10n.solutionCapacity}: 500 ml'));
      expect(text, contains('NO3 po 1 ml: 0.613 mg/l'));
      expect(text, contains('${l10n.weeklyDose}: 16.31 ml'));
      expect(data.rows.where((row) => row.emphasized), hasLength(1));
    });
  });
}
