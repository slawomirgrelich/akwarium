import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:akwarium/services/pro_access_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() {
  test('lifetime PRO ignores stale subscription expiry fields', () {
    final expired = Timestamp.fromDate(
      DateTime.now().toUtc().subtract(const Duration(days: 30)),
    );
    final state = ProAccessService.proAccessStateFromUserData({
      'isPro': true,
      'subscriptionPlan': 'lifetime',
      'subscriptionStatus': 'active',
      'proUntil': expired,
    });

    expect(state.isPro, isTrue);
    expect(state.proExpiryDate, isNull);
    expect(state.expiredTrial, isFalse);
  });

  test('regular subscriptions still honor proUntil expiry', () {
    final state = ProAccessService.proAccessStateFromUserData({
      'isPro': true,
      'subscriptionPlan': 'yearly',
      'subscriptionStatus': 'active',
      'proUntil': Timestamp.fromDate(
        DateTime.now().toUtc().subtract(const Duration(days: 1)),
      ),
    });

    expect(state.isPro, isFalse);
  });

  test('clears PRO activation when no account is signed in', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(ProAccessService.proStatusKey, true);

    final restartedService = ProAccessService(preferences: preferences);
    await restartedService.init();

    expect(restartedService.isProUser, isFalse);
  });
}
