import 'dart:math';

import 'package:just_audio/just_audio.dart';

/// Binarix ses yöneticisi.
///
/// §11 (Animasyon ve Ses Sistemi) spesifikasyonuna göre uygulanmıştır.
/// Singleton olarak çalışır; dispose() uygulama kapanışında çağrılmalıdır.
///
/// Olaylar:
/// - [playCellTap]       : Her hücre değişiminde hafif ahşap perküsyon sesi
/// - [playLineComplete]  : Satır/sütun DOĞRU tamamlamada onay sesi
/// - [playPuzzleComplete]: Bulmaca tamamlamada kısa jingle
/// - [playButtonClick]   : Genel menü/navigasyon buton tıklaması
///
/// Ses varyasyonu: hücre dokunuşunda 3 varyasyon rastgele çalınır.
///
/// Not: `audioplayers`'ın `AudioPool`/`lowLatency` (SoundPool) modu
/// denenmişti — bazı cihazlarda native SoundPool.load() "sf error -1010"
/// ile sessizce başarısız olup sesi tamamen susturuyor. Bu yüzden tüm sesler
/// `just_audio` üzerinde, [preload] ile önceden yüklenmiş halde tutuluyor;
/// bu yöntem küçük bir başlatma gecikmesi taşır ama güvenilir çalışır.
class AudioService {
  AudioService._internal();
  static final AudioService instance = AudioService._internal();

  final Random _rng = Random();

  /// Ses açık/kapalı durumunu güncelle.
  bool _enabled = true;

  /// Zen modu — geçici olarak TÜM sesleri susturur. Kullanıcının ses
  /// ayarını ([_enabled]) değiştirmez; zen modundan çıkınca ses tekrar
  /// kullanıcının tercihine döner.
  bool _zenMuted = false;

  // Her olay için ayrı player — çakışmadan çalabilmek için
  final List<AudioPlayer> _tapPlayers = List.generate(
    _kTapVariants,
    (_) => AudioPlayer(),
  );
  final AudioPlayer _rowPlayer    = AudioPlayer();
  final AudioPlayer _puzzlePlayer = AudioPlayer();
  final AudioPlayer _buttonPlayer = AudioPlayer();

  static const int _kTapVariants = 3;

  /// [preload] devam ederken çağrılan bir çalma isteği, hangi player'ın
  /// henüz hazır olmadığını bilemez. Bu referans sayesinde [_playSingle]
  /// kendi `setAsset` fallback'ini tetiklemek yerine devam eden preload'u
  /// bekleyebilir — aynı [AudioPlayer] nesnesine eşzamanlı iki `setAsset`
  /// çağrısı yapılmasını (ve sonucunda ilk çalmanın bozuk/yarım duyulmasını)
  /// önler.
  Future<void>? _preloadFuture;

  // ─── Asset yolları ─────────────────────────────────────────────────────
  // §11.4: hücre dokunuşu — 3 varyasyon.
  // iOS, .ogg decode edemediği için .mp3 kullanılır. (Bu dosyalar henüz
  // eklenmediyse _safeSetAsset sessizce atlar; ses çıkmaz ama çökme olmaz.)
  static const List<String> _tapAssets = [
    'assets/audio/cell_tap_1.mp3',
    'assets/audio/cell_tap_2.mp3',
    'assets/audio/cell_tap_3.mp3',
  ];

  // Satır/sütun DOĞRU tamamlandığında (görsel pop dalgası efektiyle birlikte)
  // çalan onay sesi.
  static const String _rowCompleteAsset = 'assets/audio/line_correct.mp3';

  // §11.4: bulmaca tamamlama — 4 nota jingle
  static const String _puzzleCompleteAsset = 'assets/audio/puzzle_complete.mp3';

  // Genel UI buton tıklaması — menü/navigasyon butonları (oyun tahtası
  // hücreleri hariç, onlar kendi _tapAssets setini kullanır).
  static const String _buttonClickAsset = 'assets/audio/button_click.mp3';

  // ─── Public API ────────────────────────────────────────────────────────

  /// Tüm ses dosyalarını önceden yükler. Uygulama açılışında bir kez
  /// çağrılmalıdır — aksi halde her çalmada [AudioPlayer.setAsset] yeniden
  /// decode işlemi yaptığından, tuşa basıştan ses çıkana kadar fark
  /// edilir bir gecikme oluşur.
  Future<void> preload() {
    final future = _doPreload();
    _preloadFuture = future;
    return future.whenComplete(() => _preloadFuture = null);
  }

  Future<void> _doPreload() async {
    for (var i = 0; i < _kTapVariants; i++) {
      await _safeSetAsset(_tapPlayers[i], _tapAssets[i]);
    }
    await _safeSetAsset(_buttonPlayer, _buttonClickAsset);
    await _safeSetAsset(_rowPlayer, _rowCompleteAsset);
    await _safeSetAsset(_puzzlePlayer, _puzzleCompleteAsset);
  }

  Future<void> _safeSetAsset(AudioPlayer player, String assetPath) async {
    try {
      await player.setAsset(assetPath);
      await _warmUp(player);
    } catch (_) {
      // Ses dosyası yoksa sessizce devam et — oyun akışı bozulmasın
    }
  }

  /// Bir [AudioPlayer]'ın yaşam boyu İLK `play()` çağrısı, native ses
  /// motorunun (codec/AudioTrack) henüz hazırlanmamış olması nedeniyle bazı
  /// cihazlarda farklı/eksik duyulabiliyor (örn. ilk satır tamamlama sesi).
  /// preload sırasında sessizce (volume=0) bir kez çalıp hemen durdurarak
  /// motoru ısıtıyoruz; kullanıcının duyacağı gerçek ilk çalma artık normal.
  Future<void> _warmUp(AudioPlayer player) async {
    try {
      await player.setVolume(0);
      player.play(); // await yok — play() ses bitene dek bekler
      await Future<void>.delayed(const Duration(milliseconds: 60));
      await player.pause();
      await player.seek(Duration.zero);
      await player.setVolume(1);
    } catch (_) {
      // Isınma başarısız olursa sessizce devam — asıl çalma yine de denenecek
    }
  }

  /// Ses açık/kapalı durumunu güncelle.
  void setEnabled(bool enabled) => _enabled = enabled;

  /// Zen modunu aç/kapat. Açıkken hiçbir ses çalınmaz.
  void setZenMuted(bool muted) => _zenMuted = muted;

  bool get _silent => !_enabled || _zenMuted;

  /// Her hücre değişiminde çağrılır.
  /// §11.4: Hafif ahşap perküsyon "tık" (3 varyasyon, rastgele seçilir).
  Future<void> playCellTap() async {
    if (_silent) return;
    final index = _rng.nextInt(_kTapVariants);
    await _playSingle(_tapPlayers[index], _tapAssets[index]);
  }

  /// Satır veya sütun DOĞRU tamamlandığında, görsel pop dalgası efektiyle
  /// birlikte çağrılır.
  Future<void> playLineComplete() async {
    if (_silent) return;
    await _playSingle(_rowPlayer, _rowCompleteAsset);
  }

  /// Bulmaca tamamlandığında çağrılır.
  /// §11.4: 4 nota kısa jingle.
  Future<void> playPuzzleComplete() async {
    if (_silent) return;
    await _playSingle(_puzzlePlayer, _puzzleCompleteAsset);
  }

  /// Genel buton tıklaması — menü/navigasyon butonlarında çağrılır.
  Future<void> playButtonClick() async {
    if (_silent) return;
    await _playSingle(_buttonPlayer, _buttonClickAsset);
  }

  /// Tüm player'ları serbest bırakır. Uygulama kapanışında çağrılmalıdır.
  Future<void> dispose() async {
    for (final p in _tapPlayers) {
      await p.dispose();
    }
    await _rowPlayer.dispose();
    await _puzzlePlayer.dispose();
    await _buttonPlayer.dispose();
  }

  // ─── Yardımcılar ───────────────────────────────────────────────────────

  Future<void> _playSingle(AudioPlayer player, String assetPath) async {
    try {
      // [preload] zaten asset'i yüklemiştir — burada yeniden setAsset
      // çağırmak her tıklamada decode gecikmesine yol açar. Sadece
      // baştan sar ve çal; player henüz hiç yüklenmemişse (preload
      // atlandıysa) seek/play sessizce başarısız olur, catch bloğu
      // bu durumda eski (yavaş ama çalışan) yola düşer.
      //
      // ÖNEMLİ: player.play() sesin tamamen bitmesini bekleyen bir
      // Future döndürür. Await edilirse sonraki çağrılar ses bitene dek
      // kuyruğa girer ve kullanıcı gecikmeli ses duyar. Bu yüzden
      // play() fire-and-forget olarak çağrılır.
      await player.seek(Duration.zero);
      player.play(); // await yok — hemen dön, ses arka planda çalsın
    } catch (_) {
      // seek() genelde player'ın henüz preload() tarafından yüklenmemiş
      // olmasından başarısız olur. preload() hâlâ sürüyorsa kendi
      // setAsset() çağrısını yapmak yerine ONU bekle — aksi halde aynı
      // player nesnesine eşzamanlı iki setAsset çağrısı gider ve ilk
      // çalınan ses bozuk/yarım duyulur.
      final ongoingPreload = _preloadFuture;
      try {
        if (ongoingPreload != null) {
          await ongoingPreload;
          await player.seek(Duration.zero);
        } else {
          await player.setAsset(assetPath);
        }
        player.play(); // fallback'te de await yok
      } catch (_) {
        // Ses dosyası yoksa sessizce devam et — oyun akışı bozulmasın
      }
    }
  }
}
