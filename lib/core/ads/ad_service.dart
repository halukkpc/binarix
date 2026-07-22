import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:binarix/core/ads/purchase_service.dart';

class AdService {
  AdService._();
  static final AdService instance = AdService._();

  String get _interstitialId => kDebugMode
      ? 'ca-app-pub-3940256099942544/1033173712'
      : 'ca-app-pub-6930370096024747/7973669101';

  String get _rewardedId => kDebugMode
      ? 'ca-app-pub-3940256099942544/5224354917'
      : 'ca-app-pub-6930370096024747/1022654859';

  String get bannerAdUnitId => kDebugMode
      ? 'ca-app-pub-3940256099942544/6300978111'
      : _bannerProdId;
  static const String _bannerProdId = 'ca-app-pub-6930370096024747/6127663291';

  InterstitialAd? _interstitialAd;
  RewardedAd?     _rewardedAd;

  bool _interstitialLoading = false;
  bool _rewardedLoading     = false;

  int _interstitialRetry = 0;
  int _rewardedRetry     = 0;
  static const int _maxRetry = 5;

  // Son geçiş reklamından bu yana BAŞLATILAN oyun sayısı. Sayaç oyun
  // başlangıcında artar ([recordGameStarted]) — yarıda bırakılan oyunlar da
  // aralığa dahil olur ve kazanma ekranından erken çıkmak sayacı etkileyemez.
  // SharedPreferences'a yazılır; uygulama yeniden başlasa bile korunur.
  // Yalnızca reklam gerçekten gösterildiğinde 0'a döner.
  int _gamesSinceAd     = 0;
  int _sessionShowCount = 0;
  static const int _interstitialInterval = 3;
  static const int _sessionShowCap       = 5;
  static const String _gamesSinceAdKey   = 'ad_games_since_ad';

  SharedPreferences? _prefs;

  bool get isInterstitialReady => _interstitialAd != null;
  bool get isRewardedReady     => _rewardedAd != null;

  Future<void> initialize() async {
    // getInstance() aynı singleton'ı döndürdüğü için DI'dan bağımsız olarak
    // burada güvenle çağrılabilir; main.dart sırasının değişmesi gerekmez.
    _prefs = await SharedPreferences.getInstance();
    _gamesSinceAd = _prefs?.getInt(_gamesSinceAdKey) ?? 0;

    await MobileAds.instance.initialize();
    loadInterstitial();
    loadRewarded();
  }

  void loadInterstitial() {
    if (_interstitialLoading || _interstitialAd != null) return;
    _interstitialLoading = true;

    InterstitialAd.load(
      adUnitId: _interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialLoading = false;
          _interstitialRetry   = 0;
          _interstitialAd      = ad;
          _interstitialAd!.setImmersiveMode(true);
        },
        onAdFailedToLoad: (error) {
          _interstitialLoading = false;
          debugPrint('[AdService] Interstitial yüklenemedi: $error');
          if (_interstitialRetry < _maxRetry) {
            _interstitialRetry++;
            final delay = Duration(seconds: 30 * _interstitialRetry);
            Future.delayed(delay, loadInterstitial);
          } else {
            debugPrint('[AdService] Interstitial max retry aşıldı, deneme durduruldu.');
          }
        },
      ),
    );
  }

  /// Yeni bir oyun başladığında çağrılır (resume hariç — kaldığı yerden
  /// devam edilen oyun ikinci kez sayılmaz).
  Future<void> recordGameStarted() async {
    _gamesSinceAd++;
    await _persistGamesSinceAd();
  }

  Future<void> showInterstitial({VoidCallback? onDismissed}) async {
    if (PurchaseService.instance.adsRemoved) {
      onDismissed?.call();
      return;
    }

    // Henüz reklam zamanı değil.
    if (_gamesSinceAd < _interstitialInterval) {
      onDismissed?.call();
      return;
    }

    // Oturum tavanı doldu. Reklamı gösterme ama sayacı SIFIRLAMA; aksi halde
    // biriken oyunlar boşa gider ve bir sonraki oturuma kadar reklam çıkmaz.
    if (_sessionShowCount >= _sessionShowCap) {
      onDismissed?.call();
      return;
    }

    // Reklam henüz yüklenmedi. Sayacı SIFIRLAMA; yüklemeyi tetikle, reklam
    // hazır olduğunda bir sonraki oyunda gösterilir (böylece 3. oyunda reklam
    // yüklü değilse o gösterim atlanıp kaybolmaz).
    if (_interstitialAd == null) {
      onDismissed?.call();
      loadInterstitial();
      return;
    }

    final ad = _interstitialAd!;
    _interstitialAd = null;
    _sessionShowCount++;

    // Reklam gerçekten gösteriliyor; sayaç yalnızca burada 0'a döner.
    _gamesSinceAd = 0;
    await _persistGamesSinceAd();

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        onDismissed?.call();
        _interstitialRetry = 0;
        loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('[AdService] Interstitial gösterilemedi: $error');
        ad.dispose();
        onDismissed?.call();
        _interstitialRetry = 0;
        loadInterstitial();
      },
    );

    await ad.show();
  }

  /// `_gamesSinceAd` değerini kalıcı olarak saklar. Prefs henüz hazır değilse
  /// (initialize tamamlanmadan çağrılırsa) sessizce atlanır.
  Future<void> _persistGamesSinceAd() async {
    await _prefs?.setInt(_gamesSinceAdKey, _gamesSinceAd);
  }

  void loadRewarded() {
    if (_rewardedLoading || _rewardedAd != null) return;
    _rewardedLoading = true;

    RewardedAd.load(
      adUnitId: _rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedLoading = false;
          _rewardedRetry   = 0;
          _rewardedAd      = ad;
        },
        onAdFailedToLoad: (error) {
          _rewardedLoading = false;
          debugPrint('[AdService] Rewarded yüklenemedi: $error');
          if (_rewardedRetry < _maxRetry) {
            _rewardedRetry++;
            final delay = Duration(seconds: 30 * _rewardedRetry);
            Future.delayed(delay, loadRewarded);
          } else {
            debugPrint('[AdService] Rewarded max retry aşıldı, deneme durduruldu.');
          }
        },
      ),
    );
  }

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
        _rewardedRetry = 0;
        loadRewarded();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('[AdService] Rewarded gösterilemedi: $error');
        ad.dispose();
        onFailed?.call();
        _rewardedRetry = 0;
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
