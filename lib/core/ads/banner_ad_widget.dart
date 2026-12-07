import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:binarix/core/ads/ad_service.dart';
import 'package:binarix/core/ads/purchase_service.dart';

/// Ekran genişliğine uyarlanan (anchored adaptive) banner reklam.
///
/// Reklamın yeri, boyutu bilinir bilinmez (reklam gelmeden önce) ayrılır —
/// reklam sonradan yüklendiğinde ekran yukarı kaymaz. "Reklamları Kaldır"
/// satın alındıysa veya release banner kimliği henüz girilmediyse
/// ([AdService.bannerAdUnitId] boşsa) hiç reklam isteği atmaz.
class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _ad;

  /// Ayrılan alanın boyutu — reklam yüklenmeden önce de geçerlidir.
  AdSize? _size;
  bool _loaded      = false;
  bool _loadStarted = false;

  // "No fill" (kod 3) tek seferlikse oyun boyunca bannersız kalmamak için
  // artan gecikmeyle yeniden dene. AdService'teki interstitial/rewarded
  // retry düzeniyle aynı yaklaşım.
  int _retry = 0;
  static const int _maxRetry = 3;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // MediaQuery genişliği gerektiğinden yükleme initState'te değil burada.
    _loadAd();
  }

  Future<void> _loadAd() async {
    if (_loadStarted || PurchaseService.instance.adsRemoved) return;
    final adUnitId = AdService.instance.bannerAdUnitId;
    if (adUnitId.isEmpty) return;
    _loadStarted = true;

    final width = MediaQuery.of(context).size.width.truncate();
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (!mounted || size == null) return;
    if (_size != size) setState(() => _size = size);

    final ad = BannerAd(
      adUnitId: adUnitId,
      size:     size,
      request:  const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _ad     = ad as BannerAd;
            _loaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('[BannerAdWidget] Banner yüklenemedi: $error');
          ad.dispose();
          if (!mounted || _retry >= _maxRetry) return;
          _retry++;
          Future.delayed(Duration(seconds: 30 * _retry), () {
            if (!mounted || _loaded) return;
            _loadStarted = false;
            _loadAd();
          });
        },
      ),
    );
    await ad.load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // adsRemoved oturum ortasında true olabilir (satın alma tamamlandığında);
    // bir sonraki rebuild'de banner kendiliğinden gizlenir.
    final size = _size;
    if (size == null || PurchaseService.instance.adsRemoved) {
      return const SizedBox.shrink();
    }
    // Reklam gelene (ya da yeniden denenene) kadar alan boş tutulur.
    return SafeArea(
      top: false,
      child: SizedBox(
        width:  size.width.toDouble(),
        height: size.height.toDouble(),
        child:  _loaded && _ad != null ? AdWidget(ad: _ad!) : null,
      ),
    );
  }
}
