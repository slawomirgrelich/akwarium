import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:akwarium/l10n/app_localizations.dart';
import 'package:akwarium/screens/admin_dashboard_screen.dart';
import 'package:akwarium/services/admin_service.dart';

void main() {
  test('classifies monthly Google Play purchase as verified', () {
    final now = DateTime.now();
    final user = AdminUserRecord(
      id: 'user',
      email: 'user@example.com',
      displayName: 'User',
      isPro: true,
      subscriptionPlan: 'monthly',
      subscriptionStatus: 'ACTIVE',
      proExpiryDate: now.add(const Duration(days: 30)),
      orderId: 'GPA.1234',
      purchaseToken: 'token',
      purchasedAt: now,
      lastVerifiedAt: now,
      successfulReferralsCount: 0,
      adminGrantedPro: false,
      createdAt: now,
      lastActiveAt: now,
      authProviders: const [],
    );

    expect(user.normalizedSubscriptionPlan, AdminSubscriptionPlan.monthly);
    expect(user.paymentStateAt(now), AdminPaymentState.googlePlay);
    expect(user.hasPurchasePlan, isTrue);
  });

  test('expired Google Play purchase is unpaid even with an order id', () {
    final now = DateTime(2026, 2, 1);
    final user = AdminUserRecord(
      id: 'expired',
      email: 'expired@example.com',
      displayName: '',
      isPro: false,
      subscriptionPlan: 'yearly',
      subscriptionStatus: 'EXPIRED',
      proExpiryDate: now.subtract(const Duration(days: 1)),
      orderId: 'GPA.expired',
      purchaseToken: 'token',
      successfulReferralsCount: 0,
      adminGrantedPro: false,
      createdAt: now,
      lastActiveAt: now,
      authProviders: const [],
    );

    expect(user.paymentStateAt(now), AdminPaymentState.expiredOrUnpaid);
    expect(user.normalizedSubscriptionPlan, AdminSubscriptionPlan.yearly);
  });

  test(
    'legacy trial and manual grants are handled without purchase fields',
    () {
      final now = DateTime(2026, 1, 1);
      final trial = AdminUserRecord(
        id: 'trial',
        email: 'trial@example.com',
        displayName: '',
        isPro: true,
        subscriptionPlan: 'trial',
        subscriptionStatus: 'TRIAL',
        proExpiryDate: now.add(const Duration(days: 7)),
        successfulReferralsCount: 0,
        adminGrantedPro: false,
        createdAt: now,
        lastActiveAt: now,
        authProviders: const [],
      );
      final manual = AdminUserRecord(
        id: 'manual',
        email: 'manual@example.com',
        displayName: '',
        isPro: true,
        subscriptionPlan: 'manual',
        subscriptionStatus: 'pro',
        proExpiryDate: null,
        successfulReferralsCount: 0,
        adminGrantedPro: true,
        createdAt: now,
        lastActiveAt: now,
        authProviders: const [],
      );

      expect(trial.paymentStateAt(now), AdminPaymentState.trial);
      expect(manual.paymentStateAt(now), AdminPaymentState.granted);
      expect(trial.orderId, isEmpty);
      expect(manual.purchasedAt, isNull);
    },
  );

  test('expiring filter includes active records within exactly seven days', () {
    final now = DateTime(2026, 1, 1, 12);
    final inside = _subscriptionUser(
      id: 'inside',
      now: now,
      expiry: now.add(const Duration(days: 7)),
    );
    final soon = _subscriptionUser(
      id: 'soon',
      now: now,
      expiry: now.add(const Duration(hours: 2)),
    );
    final outside = _subscriptionUser(
      id: 'outside',
      now: now,
      expiry: now.add(const Duration(days: 7, seconds: 1)),
    );
    final expired = _subscriptionUser(
      id: 'expired',
      now: now,
      expiry: now.subtract(const Duration(seconds: 1)),
    );

    expect(
      filterAdminSubscriptions(
        [inside, soon, outside, expired],
        retention: AdminSubscriptionRetention.expiringSoon,
        now: now,
      ).map((user) => user.id),
      ['inside', 'soon'],
    );
  });

  test('canceled filter supports canceled and cancelled statuses', () {
    final now = DateTime(2026, 1, 1);
    final canceled = _subscriptionUser(
      id: 'canceled',
      now: now,
      expiry: now.add(const Duration(days: 10)),
      status: 'CANCELED',
    );
    final cancelled = _subscriptionUser(
      id: 'cancelled',
      now: now,
      expiry: now.add(const Duration(days: 10)),
      status: 'CANCELLED',
    );
    final active = _subscriptionUser(
      id: 'active',
      now: now,
      expiry: now.add(const Duration(days: 10)),
      status: 'ACTIVE',
    );

    expect(
      filterAdminSubscriptions(
        [canceled, cancelled, active],
        retention: AdminSubscriptionRetention.canceled,
        now: now,
      ).map((user) => user.id),
      ['canceled', 'cancelled'],
    );
    expect(canceled.paymentStateAt(now), AdminPaymentState.googlePlay);
  });

  test('plan and retention filters compose for monthly cancellations', () {
    final now = DateTime(2026, 1, 1);
    final monthly = _subscriptionUser(
      id: 'monthly',
      now: now,
      plan: 'monthly',
      expiry: now.add(const Duration(days: 2)),
      status: 'CANCELED',
    );
    final yearly = _subscriptionUser(
      id: 'yearly',
      now: now,
      plan: 'yearly',
      expiry: now.add(const Duration(days: 2)),
      status: 'CANCELED',
    );

    expect(
      filterAdminSubscriptions(
        [monthly, yearly],
        plan: AdminSubscriptionPlan.monthly,
        retention: AdminSubscriptionRetention.canceled,
        now: now,
      ).map((user) => user.id),
      ['monthly'],
    );
  });

  testWidgets('PRO without a store record is not shown as expired', (
    tester,
  ) async {
    AdminUserRecord user({bool manual = false}) => AdminUserRecord(
      id: 'u',
      email: 'u@example.com',
      displayName: 'U',
      isPro: true,
      subscriptionPlan: manual ? 'manual' : 'monthly',
      subscriptionStatus: 'pro',
      proExpiryDate: null,
      successfulReferralsCount: 0,
      adminGrantedPro: manual,
      createdAt: null,
      lastActiveAt: null,
      authProviders: const [],
    );
    await tester.binding.setSurfaceSize(const Size(320, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ListView(
            children: [
              AdminSubscriptionPaymentCard(user: user()),
              AdminSubscriptionPaymentCard(user: user(manual: true)),
            ],
          ),
        ),
      ),
    );

    final unsynced = find.text('Aktywna (brak synchronizacji ze sklepem)');
    expect(unsynced, findsOneWidget);
    expect(
      tester.renderObject<RenderParagraph>(unsynced).didExceedMaxLines,
      isFalse,
    );
    expect(find.text('Nadane ręcznie / polecenie'), findsOneWidget);
    expect(find.text('Wygasła / nieopłacona'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 412.0, 1280.0]) {
    testWidgets('subscription cards stay readable at ${width.toInt()} px', (
      tester,
    ) async {
      final now = DateTime.now();
      final user = _subscriptionUser(
        id: 'cuchkarol',
        now: now,
        expiry: now.add(const Duration(days: 3)),
        status: 'CANCELED',
        email: 'cuchkarol@gmail.com',
        displayName: '',
      );
      await tester.binding.setSurfaceSize(Size(width, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pl'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                AdminSubscriptionTile(user: user, onTap: () {}),
                AdminSubscriptionPaymentCard(
                  user: user,
                  fallbackPlan: 'monthly',
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      final email = tester.widget<Text>(find.text('cuchkarol@gmail.com'));
      expect(email.maxLines, 1);
      expect(email.overflow, TextOverflow.ellipsis);
      expect(find.text('Subskrypcja i płatność'), findsOneWidget);
      expect(find.textContaining('Anulowana · ważna do'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
}

AdminUserRecord _subscriptionUser({
  required String id,
  required DateTime now,
  required DateTime? expiry,
  String plan = 'monthly',
  String status = 'ACTIVE',
  String? email,
  String? displayName,
}) {
  return AdminUserRecord(
    id: id,
    email: email ?? '$id@example.com',
    displayName: displayName ?? id,
    isPro: true,
    subscriptionPlan: plan,
    subscriptionStatus: status,
    proExpiryDate: expiry,
    orderId: 'GPA.$id',
    purchaseToken: 'token-$id',
    successfulReferralsCount: 0,
    adminGrantedPro: false,
    createdAt: now.subtract(const Duration(days: 30)),
    lastActiveAt: now,
    authProviders: const [],
  );
}
