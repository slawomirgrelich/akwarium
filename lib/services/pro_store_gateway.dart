import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

const proMonthlyProductId = 'akwarysta_pro_monthly';
const proYearlyProductId = 'akwarysta_pro_yearly';
const proLifetimeProductId = 'akwarysta_pro_lifetime';
const proProductIds = {
  proMonthlyProductId,
  proYearlyProductId,
  proLifetimeProductId,
};

/// Purchases and restore are wired to Google Play (Android) and the
/// App Store (iOS).
bool isProStorePlatformSupported() =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// Thin abstraction over the store plugin so the paywall can be tested and
/// gracefully degrade when the store is unavailable.
abstract class ProStoreGateway {
  Stream<List<PurchaseDetails>> get purchaseStream;
  Future<bool> isAvailable();
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids);
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam});
  Future<void> restorePurchases({String? applicationUserName});
  Future<void> completePurchase(PurchaseDetails purchase);
}

class InAppPurchaseStoreGateway implements ProStoreGateway {
  InAppPurchaseStoreGateway([InAppPurchase? instance])
    : _store = instance ?? InAppPurchase.instance;

  final InAppPurchase _store;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => _store.purchaseStream;

  @override
  Future<bool> isAvailable() => _store.isAvailable();

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) =>
      _store.queryProductDetails(ids);

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) =>
      _store.buyNonConsumable(purchaseParam: purchaseParam);

  @override
  Future<void> restorePurchases({String? applicationUserName}) =>
      _store.restorePurchases(applicationUserName: applicationUserName);

  @override
  Future<void> completePurchase(PurchaseDetails purchase) =>
      _store.completePurchase(purchase);
}
