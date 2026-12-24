import 'dart:async';

import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/models/global_promo_config.dart';
import 'package:akwarium/models/user_data_model.dart';
import 'package:akwarium/services/pro_access_service.dart';
import 'package:akwarium/widgets/admin_global_promo_card.dart';
import 'package:akwarium/widgets/global_promo_banner.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(Widget child, {ProAccessService? pro}) {
  final app = MaterialApp(
    locale: const Locale('pl'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
  return pro == null
      ? app
      : ChangeNotifierProvider<ProAccessService>.value(value: pro, child: app);
}

void main() {
  final start = DateTime.utc(2026, 12, 24, 8);
  final end = DateTime.utc(2026, 12, 27, 8);
  final promo = GlobalPromoConfig(
    enabled: true,
    startDate: start,
    endDate: end,
    bannerText: 'Świąteczny prezent: masz PRO za darmo!',
  );

  group('GlobalPromoConfig', () {
    test('is active only when enabled and inside the window', () {
      expect(promo.isActiveAt(start.subtract(const Duration(minutes: 1))), isFalse);
      expect(promo.isActiveAt(start), isTrue);
      expect(promo.isActiveAt(end), isTrue);
      expect(promo.isActiveAt(end.add(const Duration(seconds: 1))), isFalse);
      expect(promo.copyWith(enabled: false).isActiveAt(start), isFalse);
    });

    test('damaged or missing documents mean no promotion', () {
      expect(GlobalPromoConfig.fromMap(null).isActiveAt(start), isFalse);
      final broken = GlobalPromoConfig.fromMap({
        'enabled': 'true',
        'startDate': 'tomorrow',
        'bannerText': 42,
      });
      expect(broken.enabled, isFalse);
      expect(broken.bannerText, isEmpty);
      final reversed = GlobalPromoConfig.fromMap({
        'enabled': true,
        'startDate': Timestamp.fromDate(end),
        'endDate': Timestamp.fromDate(start),
      });
      expect(reversed.isActiveAt(start.add(const Duration(days: 1))), isFalse);
    });

    test('round-trips through Firestore types', () {
      final restored = GlobalPromoConfig.fromMap(promo.toMap());
      expect(restored.toMap(), promo.toMap());
      expect(promo.toMap()['startDate'], isA<Timestamp>());
    });
  });

  group('ProAccessService with a global promotion', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('unlocks PRO only during the window without touching the plan', () async {
      final preferences = await SharedPreferences.getInstance();
      final controller = StreamController<GlobalPromoConfig>();
      addTearDown(controller.close);
      var now = start.subtract(const Duration(hours: 1));
      final service = ProAccessService(
        preferences: preferences,
        promoStream: () => controller.stream,
        clock: () => now,
      );
      addTearDown(service.dispose);
      var notifications = 0;
      service.addListener(() => notifications++);
      await service.init();

      controller.add(promo);
      await Future<void>.delayed(Duration.zero);
      expect(notifications, greaterThan(0));
      expect(service.isProUser, isFalse);

      now = start.add(const Duration(hours: 1));
      expect(service.isGlobalPromoActive, isTrue);
      expect(service.isProUser, isTrue);
      expect(service.hasPaidPro, isFalse);
      expect(preferences.getBool(ProAccessService.proStatusKey), isNot(true));

      now = end.add(const Duration(minutes: 1));
      expect(service.isProUser, isFalse);

      now = start.add(const Duration(hours: 1));
      controller.add(promo.copyWith(enabled: false));
      await Future<void>.delayed(Duration.zero);
      expect(service.isProUser, isFalse);
    });

    test('paid PRO stays active regardless of the promotion', () {
      final service = ProAccessService(
        user: const UserDataModel(uid: 'u', isProUser: true),
      );
      addTearDown(service.dispose);
      expect(service.hasPaidPro, isTrue);
      expect(service.isGlobalPromoActive, isFalse);
      expect(service.isProUser, isTrue);
    });
  });

  testWidgets('dashboard banner shows the admin text only while active', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final controller = StreamController<GlobalPromoConfig>();
    addTearDown(controller.close);
    var now = start.add(const Duration(hours: 1));
    final service = ProAccessService(
      preferences: preferences,
      promoStream: () => controller.stream,
      clock: () => now,
    );
    addTearDown(service.dispose);
    await tester.runAsync(service.init);

    await tester.pumpWidget(_app(const GlobalPromoBanner(), pro: service));
    expect(find.byKey(const Key('globalPromoBanner')), findsNothing);

    controller.add(promo);
    await tester.pump();
    expect(find.text(promo.bannerText), findsOneWidget);

    controller.add(promo.copyWith(bannerText: ''));
    await tester.pump();
    expect(find.textContaining('PRO odblokowane do'), findsOneWidget);

    now = end.add(const Duration(days: 1));
    controller.add(promo.copyWith(bannerText: 'x'));
    await tester.pump();
    expect(find.byKey(const Key('globalPromoBanner')), findsNothing);
  });

  group('AdminGlobalPromoCard', () {
    testWidgets('loads, edits and saves the promotion', (tester) async {
      GlobalPromoConfig? saved;
      await tester.pumpWidget(
        _app(
          AdminGlobalPromoCard(
            load: () async => promo.copyWith(enabled: false, bannerText: ''),
            save: (config) async => saved = config,
            clock: () => start.add(const Duration(hours: 1)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Globalna promocja PRO'), findsOneWidget);
      expect(find.byKey(const Key('adminPromoStatus-off')), findsOneWidget);

      await tester.tap(find.byKey(const Key('adminPromoEnabled')));
      await tester.enterText(
        find.byKey(const Key('adminPromoBanner')),
        '  Świąteczny prezent!  ',
      );
      await tester.ensureVisible(find.byKey(const Key('adminPromoSave')));
      await tester.tap(find.byKey(const Key('adminPromoSave')));
      await tester.pumpAndSettle();

      expect(saved!.enabled, isTrue);
      expect(saved!.bannerText, 'Świąteczny prezent!');
      expect(saved!.startDate!.isAtSameMomentAs(start), isTrue);
      expect(saved!.endDate!.isAtSameMomentAs(end), isTrue);
      expect(find.text('Zapisano ustawienia promocji'), findsOneWidget);
      expect(find.byKey(const Key('adminPromoStatus-active')), findsOneWidget);
    });

    testWidgets('rejects an end date before the start date', (tester) async {
      var saves = 0;
      await tester.pumpWidget(
        _app(
          AdminGlobalPromoCard(
            load: () async => GlobalPromoConfig(
              enabled: true,
              startDate: end,
              endDate: start,
            ),
            save: (_) async => saves++,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('adminPromoSave')));
      await tester.tap(find.byKey(const Key('adminPromoSave')));
      await tester.pumpAndSettle();
      expect(
        find.text('Data „Do” musi być późniejsza niż data „Od”.'),
        findsOneWidget,
      );
      expect(saves, 0);
    });
  });
}
