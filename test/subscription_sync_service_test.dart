import 'dart:async';

import 'package:akwarium/services/pro_store_gateway.dart';
import 'package:akwarium/services/subscription_sync_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Store implements ProStoreGateway {
  _Store(this.restored);

  final List<PurchaseDetails> restored;
  final _purchases = StreamController<List<PurchaseDetails>>.broadcast();
  int restoreCalls = 0;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => _purchases.stream;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    restoreCalls++;
    _purchases.add(restored);
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {}

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) =>
      throw UnimplementedError();

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) =>
      throw UnimplementedError();
}

PurchaseDetails _purchase(String token, String date) => PurchaseDetails(
  productID: proMonthlyProductId,
  verificationData: PurchaseVerificationData(
    localVerificationData: '',
    serverVerificationData: token,
    source: 'test',
  ),
  transactionDate: date,
  status: PurchaseStatus.restored,
);

void main() {
  final now = DateTime(2026, 6, 1);
  final verified = <String, dynamic>{
    'subscriptionPlan': 'monthly',
    'orderId': 'GPA.1',
    'lastVerifiedAt': now,
    'proUntil': now.add(const Duration(days: 1)),
  };

  test('needs sync only for unverified or expired store plans', () {
    bool needs(Map<String, dynamic> data) =>
        SubscriptionSyncService.needsSync(data, now: now);

    expect(needs(verified), isFalse);
    expect(needs({...verified, 'orderId': ''}), isTrue);
    expect(needs({...verified, 'lastVerifiedAt': null}), isTrue);
    expect(needs({...verified, 'proUntil': now}), isTrue);
    expect(needs({'subscriptionPlan': 'yearly'}), isTrue);
    expect(needs({'subscriptionPlan': 'manual'}), isFalse);
    expect(needs({'subscriptionPlan': 'lifetime'}), isFalse);
  });

  test('restores at most once per 24h and swallows backend errors', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    var time = now;
    final sent = <String>[];
    final store = _Store([_purchase('new', '2'), _purchase('old', '1')]);
    final service = SubscriptionSyncService(
      storeFactory: () => store,
      clock: () => time,
      verifyPurchase: (uid, purchase) async {
        sent.add(purchase.verificationData.serverVerificationData);
        throw StateError('backend down');
      },
    );
    Future<void> sync() => service.syncIfNeeded(
      uid: 'u1',
      userData: {'subscriptionPlan': 'monthly'},
      preferences: preferences,
    );

    await sync();
    time = now.add(const Duration(hours: 23));
    await sync();
    expect(store.restoreCalls, 1);
    expect(sent, ['new']);
    expect(SubscriptionSyncService.isRestoringSilently, isFalse);

    time = now.add(const Duration(hours: 24));
    await sync();
    expect(store.restoreCalls, 2);
  });
}
