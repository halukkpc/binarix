import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:binarix/core/ads/purchase_service.dart';

class AdService {
  AdService._();
  static final AdService instance = AdService._();

  static const String _interstitialId = 'ca-app-pub-6930370096024747/7973669101';
  static const String _rewardedId     = 'ca-app-pub-6930370096024747/1022654859';

  InterstitialAd? _interstitialAd;
  RewardedAd?     _rewardedAd;

  int _completionCount = 0;
  static const int _interstitialInterval = 3;

  bool get isInterstitialReady => _interstitialAd != null;
  bool get isRewardedReady     => _rewardedAd != null;

  Future<void> initialize() async {
    await MobileAds.instance.initialize();
    loadInterstitial();
    loadRewarded();
  }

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

  Future<void> showInterstitial({VoidCallback? onDismissed}) async {
    if (PurchaseService.instance.adsRemoved) {
      onDismissed?.call();
      return;
    }

    _completionCount++;
    if (_completionCount % _interstitialInterval != 0) {
      onDismissed?.call();
      return;
    }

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

  Future<void> showRewarded({
    required VoidCallback onRewarded,
    VoidCallback? onFailed,
  }) async {
    if (PurchaseService.instance.adsRemoved) {
      onRewarded();
      return;
    }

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

  void dispose() {
    _interstitialAd?.dispose();
    _rewardedAd?.dispose();
  }
}
