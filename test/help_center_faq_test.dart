import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/ticket_models.dart';
import 'package:akwarium/screens/help_center_screen.dart';
import 'package:akwarium/services/plan_limits.dart';
import 'package:akwarium/services/ticket_service.dart';

class _FakeTicketService extends ChangeNotifier implements TicketService {
  @override
  List<TicketModel> get tickets => const [];

  @override
  TicketServiceErrorCode? get errorCode => null;

  @override
  Future<void> refresh() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _faqIds = [
  'modes',
  'aiScanner',
  'nitrate',
  'reminders',
  'fertilizerCatalog',
  'aquariums',
  'subscription',
  'transfer',
];

Future<AppLocalizations> _pump(WidgetTester tester, String locale) async {
  tester.view.physicalSize = const Size(400, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ChangeNotifierProvider<TicketService>.value(
      value: _FakeTicketService(),
      child: MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HelpCenterScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return AppLocalizations.of(tester.element(find.byType(HelpCenterScreen)))!;
}

Future<String> _expand(WidgetTester tester, String id) async {
  final tile = find.byKey(ValueKey('faq-$id'));
  await tester.ensureVisible(tile);
  await tester.tap(tile);
  await tester.pumpAndSettle();
  final texts = tester
      .widgetList<Text>(find.descendant(of: tile, matching: find.byType(Text)))
      .map((t) => t.data ?? '')
      .toList();
  return texts.last;
}

void main() {
  testWidgets('FAQ lists all current topics', (tester) async {
    await _pump(tester, 'pl');
    for (final id in _faqIds) {
      expect(find.byKey(ValueKey('faq-$id')), findsOneWidget, reason: id);
    }
    expect(tester.takeException(), isNull);
  });

  for (final locale in ['pl', 'en']) {
    testWidgets('[$locale] answers match current plans and limits', (
      tester,
    ) async {
      final l10n = await _pump(tester, locale);

      final ai = await _expand(tester, 'aiScanner');
      expect(
        ai,
        l10n.faqAiAnswer(
          PlanLimits.freeScansPerPeriod,
          PlanLimits.freeScanPeriodDays,
          PlanLimits.freeScanHistoryFullEntries,
        ),
      );

      final catalog = await _expand(tester, 'fertilizerCatalog');
      expect(catalog, contains('${PlanLimits.freeFertilizerActiveItems}'));

      final tanks = await _expand(tester, 'aquariums');
      expect(tanks, contains('${PlanLimits.freeAquariums}'));

      final subscription = await _expand(tester, 'subscription');
      expect(subscription, contains('Google Play'));

      final reminders = await _expand(tester, 'reminders');
      expect(reminders, isNotEmpty);

      for (final answer in [ai, catalog, tanks, subscription, reminders]) {
        expect(answer, isNot(contains('App Store')));
        expect(answer, isNot(contains(r'$')));
        expect(answer, isNot(contains('{')));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('[pl] key facts are stated explicitly', (tester) async {
    await _pump(tester, 'pl');
    final ai = await _expand(tester, 'aiScanner');
    expect(ai, contains('identyfikację gatunku'));
    expect(ai, contains('diagnostykę problemów'));
    expect(ai, contains('1 skan na 7 dni'));
    expect(ai, contains('nie są blokowane'));

    final subscription = await _expand(tester, 'subscription');
    expect(subscription, contains('nie wyświetla reklam'));
    expect(subscription, contains('edytować i archiwizować'));

    final catalog = await _expand(tester, 'fertilizerCatalog');
    expect(catalog, contains('2 aktywne pozycje'));
    expect(catalog, contains('archiwizować'));

    final tanks = await _expand(tester, 'aquariums');
    expect(tanks, contains('1 zbiornik'));

    final reminders = await _expand(tester, 'reminders');
    expect(reminders, contains('lokalnie'));
    expect(reminders, contains('Przypomnienie po dłuższej przerwie'));
  });

  testWidgets('[en] key facts are stated explicitly', (tester) async {
    await _pump(tester, 'en');
    final ai = await _expand(tester, 'aiScanner');
    expect(ai, contains('species identification'));
    expect(ai, contains('1 scan per 7 days'));

    final subscription = await _expand(tester, 'subscription');
    expect(subscription, contains('no ads'));

    final reminders = await _expand(tester, 'reminders');
    expect(reminders, contains('locally'));
    expect(reminders, contains('Reminder after a longer break'));
  });

  testWidgets('[pl] subscription answer points iOS users to the App Store', (
    tester,
  ) async {
    await _pump(tester, 'pl');
    final subscription = await _expand(tester, 'subscription');
    expect(subscription, contains('App Store'));
    expect(subscription, isNot(contains('Google Play')));
    expect(subscription, contains('nie wyświetla reklam'));
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
