import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PurchaseService {
  PurchaseService._();
  static final PurchaseService instance = PurchaseService._();

  static const String productId          = 'remove_ads';

  static const String _prefKey           = 'ads_removed';

  StreamSubscription<List<PurchaseDetails>>? _subscription;

  // Ayni anda birden fazla satin alma akisinin baslamasini onleyen guard.
  // Cift-dokunus/yaris durumunda ikinci launchBillingFlow cagrisi Google'in
  // ProxyBillingActivity'sinde null buy-intent ile cokebiliyor; bu bayrak
  // ikinci akisi engeller. Timer ise stream'den hic sonuc gelmezse kullaniciyi
  // oturum boyunca kilitli birakmamak icin guvenlik supabidir.
  bool   _purchaseInProgress = false;
  Timer? _purchaseGuardTimer;

  bool _adsRemoved = false;

  /// Reklamları Kaldır satın alındıysa `true`. Bu tek satın alma tüm
  /// reklamları (geçiş + ipucu reklamları) kaldırır ve ipuçlarını
  /// sınırsız/ücretsiz yapar.
  bool get adsRemoved => _adsRemoved;

  VoidCallback? _onAdsRemoved;

  Future<void> initialize(SharedPreferences prefs) async {
    _adsRemoved = prefs.getBool(_prefKey) ?? false;

    final purchaseUpdated = InAppPurchase.instance.purchaseStream;
    _subscription = purchaseUpdated.listen(
      (purchases) => _handlePurchases(purchases, prefs),
      onError: (Object e) {
        debugPrint('[PurchaseService] Stream hatası: $e');
        _endPurchaseFlow();
      },
    );
  }

  void onAdsRemoved(VoidCallback callback) {
    _onAdsRemoved = callback;
  }

  // ── Remove Ads ────────────────────────────────────────────

  Future<bool> buyRemoveAds() async {
    // Yaris/cift-dokunusu yakalamak icin guard ilk await'ten ONCE konur.
    if (!_beginPurchaseFlow()) return false;
    try {
      final available = await InAppPurchase.instance.isAvailable();
      if (!available) {
        _endPurchaseFlow();
        return false;
      }

      final response = await InAppPurchase.instance.queryProductDetails({productId});
      if (response.productDetails.isEmpty) {
        debugPrint('[PurchaseService] Ürün bulunamadı: $productId');
        _endPurchaseFlow();
        return false;
      }

      final param = PurchaseParam(productDetails: response.productDetails.first);
      // ProxyBillingActivity gibi native satin alma cokmelerinde hangi
      // urunun denendigini gorebilmek icin Crashlytics'e isaretliyoruz.
      await FirebaseCrashlytics.instance.setCustomKey('pending_purchase', productId);
      final launched =
          await InAppPurchase.instance.buyNonConsumable(purchaseParam: param);
      // Akis baslamadiysa guard'i hemen ac; basladiysa sonucu purchaseStream
      // (_handlePurchases) ya da guvenlik timeout'u temizler.
      if (!launched) _endPurchaseFlow();
      return launched;
    } catch (e) {
      debugPrint('[PurchaseService] buyRemoveAds hatası: $e');
      _endPurchaseFlow();
      return false;
    }
  }

  Future<bool> restorePurchases() async {
    await InAppPurchase.instance.restorePurchases();
    return _adsRemoved;
  }

  // ── Internal ──────────────────────────────────────────────

  /// Satin alma akisini baslatir. Zaten bir akis suruyorsa `false` doner.
  /// Senkron oldugu icin iki hizli dokunusun ikisi de ilk await'ten once
  /// buraya ugrar; ikincisi `false` alip erken doner.
  bool _beginPurchaseFlow() {
    if (_purchaseInProgress) return false;
    _purchaseInProgress = true;
    _purchaseGuardTimer?.cancel();
    _purchaseGuardTimer =
        Timer(const Duration(seconds: 30), _endPurchaseFlow);
    return true;
  }

  /// Guard'i serbest birakir. Tum erken-cikis/hata yollarinda, stream
  /// sonucunda ve timeout'ta cagrilir; tekrar cagrilmasi zararsizdir.
  void _endPurchaseFlow() {
    _purchaseInProgress = false;
    _purchaseGuardTimer?.cancel();
    _purchaseGuardTimer = null;
  }

  Future<void> _handlePurchases(
    List<PurchaseDetails> purchases,
    SharedPreferences prefs,
  ) async {
    for (final purchase in purchases) {
      if (purchase.productID == productId) {
        if (purchase.status == PurchaseStatus.purchased ||
            purchase.status == PurchaseStatus.restored) {
          await prefs.setBool(_prefKey, true);
          _adsRemoved = true;
          unawaited(FirebaseAnalytics.instance.logEvent(
            name: 'remove_ads_purchased',
            parameters: {
              'restored': purchase.status == PurchaseStatus.restored ? 1 : 0,
            },
          ));
          _onAdsRemoved?.call();
        }
      }

      if (purchase.pendingCompletePurchase) {
        await InAppPurchase.instance.completePurchase(purchase);
      }

      if (purchase.status != PurchaseStatus.pending) {
        _endPurchaseFlow();
        await FirebaseCrashlytics.instance.setCustomKey('pending_purchase', '');
      }
    }
  }

  void dispose() {
    _subscription?.cancel();
    _purchaseGuardTimer?.cancel();
  }
}
