import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PurchaseService {
  PurchaseService._();
  static final PurchaseService instance = PurchaseService._();

  static const String productId      = 'remove_ads';
  static const String _prefKey       = 'ads_removed';

  StreamSubscription<List<PurchaseDetails>>? _subscription;

  bool _adsRemoved = false;
  bool get adsRemoved => _adsRemoved;

  VoidCallback? _onAdsRemoved;

  Future<void> initialize(SharedPreferences prefs) async {
    _adsRemoved = prefs.getBool(_prefKey) ?? false;

    final purchaseUpdated = InAppPurchase.instance.purchaseStream;
    _subscription = purchaseUpdated.listen(
      (purchases) => _handlePurchases(purchases, prefs),
      onError: (Object e) => debugPrint('[PurchaseService] Stream hatası: $e'),
    );
  }

  void onAdsRemoved(VoidCallback callback) {
    _onAdsRemoved = callback;
  }

  Future<bool> buyRemoveAds() async {
    final available = await InAppPurchase.instance.isAvailable();
    if (!available) return false;

    final response = await InAppPurchase.instance.queryProductDetails({productId});
    if (response.productDetails.isEmpty) {
      debugPrint('[PurchaseService] Ürün bulunamadı: $productId');
      return false;
    }

    final param = PurchaseParam(
      productDetails: response.productDetails.first,
    );
    return InAppPurchase.instance.buyNonConsumable(purchaseParam: param);
  }

  Future<bool> restorePurchases() async {
    await InAppPurchase.instance.restorePurchases();
    return _adsRemoved;
  }

  Future<void> _handlePurchases(
    List<PurchaseDetails> purchases,
    SharedPreferences prefs,
  ) async {
    for (final purchase in purchases) {
      if (purchase.productID != productId) continue;

      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        await prefs.setBool(_prefKey, true);
        _adsRemoved = true;
        _onAdsRemoved?.call();
      }

      if (purchase.pendingCompletePurchase) {
        await InAppPurchase.instance.completePurchase(purchase);
      }
    }
  }

  void dispose() {
    _subscription?.cancel();
  }
}
