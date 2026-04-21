import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Reklam yönetimi — Interstitial (geçiş) ve Rewarded (ödüllü) reklamları yönetir.
///
/// Kullanım:
///   await AdService.instance.initialize();
///   AdService.instance.showInterstitial(onDismissed: () { ... });
///   AdService.instance.showRewarded(onRewarded: () { ... }, onFailed: () { ... });
class AdService {
  AdService._();
  static final AdService instance = AdService._();

  // ── Reklam ID'leri ─────────────────────────────────────────────────────────

  static const String _interstitialId = 'ca-app-pub-6930370096024747/7973669101';
  static const String _rewardedId     = 'ca-app-pub-6930370096024747/1022654859';

  // Test ID'leri (geliştirme sırasında kullanmak için yukarıdaki ID'leri bunlarla değiştir):
  // static const String _interstitialId = 'ca-app-pub-3940256099942544/1033173712';
  // static const String _rewardedId     = 'ca-app-pub-3940256099942544/5224354917';

  // ── İç durum ───────────────────────────────────────────────────────────────

  InterstitialAd? _interstitialAd;
  RewardedAd?     _rewardedAd;

  bool get isInterstitialReady => _interstitialAd != null;
  bool get isRewardedReady     => _rewardedAd != null;

  // ── Başlatma ───────────────────────────────────────────────────────────────

  Future<void> initialize() async {
    await MobileAds.instance.initialize();
    loadInterstitial();
    loadRewarded();
  }

  // ── Interstitial ───────────────────────────────────────────────────────────

  void loadInterstitial() {
    InterstitialAd.load(
      adUnitId: _interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _interstitialAd!.setImmersiveMode(true);
        },
        onAdFailedToLoad: (error) {
          debugPrint('[AdService] Interstitial yüklenemedi: $error');
          _interstitialAd = null;
        },
      ),
    );
  }

  /// Hazırsa interstitial reklamı gösterir; değilse [onDismissed] direkt çağrılır.
  Future<void> showInterstitial({VoidCallback? onDismissed}) async {
    if (_interstitialAd == null) {
      onDismissed?.call();
      loadInterstitial();
      return;
    }

    final ad = _interstitialAd!;
    _interstitialAd = null;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        onDismissed?.call();
        loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('[AdService] Interstitial gösterilemedi: $error');
        ad.dispose();
        onDismissed?.call();
        loadInterstitial();
      },
    );

    await ad.show();
  }

  // ── Rewarded ───────────────────────────────────────────────────────────────

  void loadRewarded() {
    RewardedAd.load(
      adUnitId: _rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
        },
        onAdFailedToLoad: (error) {
          debugPrint('[AdService] Rewarded yüklenemedi: $error');
          _rewardedAd = null;
        },
      ),
    );
  }

  /// Hazırsa rewarded reklamı gösterir.
  /// Kullanıcı ödülü tamamlarsa [onRewarded], diğer durumlarda [onFailed] çağrılır.
  Future<void> showRewarded({
    required VoidCallback onRewarded,
    VoidCallback? onFailed,
  }) async {
    if (_rewardedAd == null) {
      debugPrint('[AdService] Rewarded hazır değil');
      onFailed?.call();
      loadRewarded();
      return;
    }

    final ad = _rewardedAd!;
    _rewardedAd = null;
    bool rewarded = false;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!rewarded) onFailed?.call();
        loadRewarded();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('[AdService] Rewarded gösterilemedi: $error');
        ad.dispose();
        onFailed?.call();
        loadRewarded();
      },
    );

    await ad.show(onUserEarnedReward: (ad, reward) {
      rewarded = true;
      onRewarded();
    });
  }

  // ── Temizlik ───────────────────────────────────────────────────────────────

  void dispose() {
    _interstitialAd?.dispose();
    _rewardedAd?.dispose();
  }
}
