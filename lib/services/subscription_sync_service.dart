import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pro_store_gateway.dart';

/// Silently re-verifies a store subscription whose backend record is missing or
/// outdated: restores purchases and sends the active ones to Cloud Functions.
/// It never shows UI and never throws.
class SubscriptionSyncService {
  SubscriptionSyncService({
    required this.verifyPurchase,
    this.storeFactory = InAppPurchaseStoreGateway.new,
    this.restoreTimeout = const Duration(seconds: 30),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const minInterval = Duration(hours: 24);
  static const _lastAttemptKeyPrefix = 'subscription_silent_sync_at_';

  static int _silentRestores = 0;

  /// True while restored purchases belong to a background sync, so visible
  /// screens should not react to them.
  static bool get isRestoringSilently => _silentRestores > 0;

  /// Sends one restored purchase of [uid] to the backend.
  final Future<void> Function(String uid, PurchaseDetails purchase)
  verifyPurchase;
  final ProStoreGateway Function() storeFactory;
  final Duration restoreTimeout;
  final DateTime Function() _clock;
  bool _running = false;

  static String lastAttemptKey(String uid) => '$_lastAttemptKeyPrefix$uid';

  /// Clients cannot read `play_purchases` / `app_store_purchases`, so a missing
  /// record is detected by the fields the Cloud Functions write along with it.
  static bool needsSync(Map<String, dynamic> data, {required DateTime now}) {
    final plan =
        data['subscriptionPlan']?.toString().toLowerCase().trim() ?? '';
    if (plan != 'monthly' && plan != 'yearly') return false;

    final orderId = data['orderId']?.toString().trim() ?? '';
    final verifiedAt = data['lastVerifiedAt'] ?? data['purchaseVerifiedAt'];
    if (orderId.isEmpty || verifiedAt == null) return true;

    final rawExpiry = data['proUntil'] ?? data['proExpiryDate'];
    final expiry = switch (rawExpiry) {
      final Timestamp value => value.toDate(),
      final DateTime value => value,
      _ => null,
    };
    return expiry == null || !expiry.isAfter(now);
  }

  Future<void> syncIfNeeded({
    required String uid,
    required Map<String, dynamic> userData,
    required SharedPreferences preferences,
  }) async {
    if (_running || uid.isEmpty || !isProStorePlatformSupported()) return;
    final now = _clock();
    if (!needsSync(userData, now: now)) return;
    final lastAttempt = preferences.getInt(lastAttemptKey(uid));
    if (lastAttempt != null) {
      final elapsed = now.millisecondsSinceEpoch - lastAttempt;
      if (elapsed >= 0 && elapsed < minInterval.inMilliseconds) return;
    }

    _running = true;
    try {
      final store = storeFactory();
      if (!await store.isAvailable()) return;
      await preferences.setInt(
        lastAttemptKey(uid),
        now.millisecondsSinceEpoch,
      );
      for (final purchase in await _restore(store, uid)) {
        await _verify(store, uid, purchase);
      }
    } on Object catch (error) {
      debugPrint('Silent subscription sync failed: ${error.runtimeType}');
    } finally {
      _running = false;
    }
  }

  /// Returns the newest restored purchase of every PRO product.
  Future<Iterable<PurchaseDetails>> _restore(
    ProStoreGateway store,
    String uid,
  ) async {
    final latest = <String, PurchaseDetails>{};
    final received = Completer<void>();
    final subscription = store.purchaseStream.listen(
      (purchases) {
        for (final purchase in purchases) {
          if (purchase.status != PurchaseStatus.restored ||
              !proProductIds.contains(purchase.productID)) {
            continue;
          }
          final current = latest[purchase.productID];
          if (current == null || _time(purchase) >= _time(current)) {
            latest[purchase.productID] = purchase;
          }
        }
        if (!received.isCompleted) received.complete();
      },
      onError: (Object error) {
        debugPrint('Silent restore stream failed: ${error.runtimeType}');
        if (!received.isCompleted) received.complete();
      },
    );
    _silentRestores++;
    try {
      try {
        // StoreKit links purchases on the backend; its account token must be a
        // UUID, which Firebase uids are not.
        await store.restorePurchases(
          applicationUserName: defaultTargetPlatform == TargetPlatform.iOS
              ? null
              : uid,
        );
      } on Object catch (error) {
        // StoreKit may deliver verified purchases and still report an error.
        debugPrint('Silent restore failed: ${error.runtimeType}');
      }
      await received.future.timeout(restoreTimeout, onTimeout: () {});
    } finally {
      _silentRestores--;
      unawaited(subscription.cancel());
    }
    return latest.values;
  }

  int _time(PurchaseDetails purchase) =>
      int.tryParse(purchase.transactionDate ?? '') ?? 0;

  Future<void> _verify(
    ProStoreGateway store,
    String uid,
    PurchaseDetails purchase,
  ) async {
    try {
      await verifyPurchase(uid, purchase);
      if (purchase.pendingCompletePurchase) {
        await store.completePurchase(purchase);
      }
    } on Object catch (error) {
      // Never log purchase tokens or raw backend messages.
      debugPrint('Silent purchase verification failed: ${error.runtimeType}');
    }
  }
}
