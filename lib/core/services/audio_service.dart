import 'dart:math';

import 'package:just_audio/just_audio.dart';

/// Binarix ses yöneticisi.
///
/// §11 (Animasyon ve Ses Sistemi) spesifikasyonuna göre uygulanmıştır.
/// Singleton olarak çalışır; dispose() uygulama kapanışında çağrılmalıdır.
///
/// Olaylar:
/// - [playCellTap]       : Her hücre değişiminde hafif ahşap perküsyon sesi
/// - [playRowComplete]   : Satır/sütun tamamlamada artan ölçek ping serisi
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

  // Her olay için ayrı player — çakışmadan çalabilmek için
  final List<AudioPlayer> _tapPlayers = List.generate(
    _kTapVariants,
    (_) => AudioPlayer(),
  );
  final AudioPlayer _rowPlayer    = AudioPlayer();
  final AudioPlayer _puzzlePlayer = AudioPlayer();
  final AudioPlayer _buttonPlayer = AudioPlayer();

  static const int _kTapVariants = 3;

  // ─── Asset yolları ─────────────────────────────────────────────────────
  // §11.4: hücre dokunuşu — 3 varyasyon
  static const List<String> _tapAssets = [
    'assets/audio/cell_tap_1.ogg',
    'assets/audio/cell_tap_2.ogg',
    'assets/audio/cell_tap_3.ogg',
  ];

  // §11.4: satır tamamlama — do-mi-sol serisi
  static const String _rowCompleteAsset = 'assets/audio/row_complete.ogg';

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
  Future<void> preload() async {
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
    } catch (_) {
      // Ses dosyası yoksa sessizce devam et — oyun akışı bozulmasın
    }
  }

  /// Ses açık/kapalı durumunu güncelle.
  void setEnabled(bool enabled) => _enabled = enabled;

  /// Her hücre değişiminde çağrılır.
  /// §11.4: Hafif ahşap perküsyon "tık" (3 varyasyon, rastgele seçilir).
  Future<void> playCellTap() async {
    if (!_enabled) return;
    final index = _rng.nextInt(_kTapVariants);
    await _playSingle(_tapPlayers[index], _tapAssets[index]);
  }

  /// Satır veya sütun tamamlandığında çağrılır.
  /// §11.4: Artan ölçek "ping" serisi (do-mi-sol).
  Future<void> playRowComplete() async {
    if (!_enabled) return;
    await _playSingle(_rowPlayer, _rowCompleteAsset);
  }

  /// Bulmaca tamamlandığında çağrılır.
  /// §11.4: 4 nota kısa jingle.
  Future<void> playPuzzleComplete() async {
    if (!_enabled) return;
    await _playSingle(_puzzlePlayer, _puzzleCompleteAsset);
  }

  /// Genel buton tıklaması — menü/navigasyon butonlarında çağrılır.
  Future<void> playButtonClick() async {
    if (!_enabled) return;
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
      try {
        await player.setAsset(assetPath);
        player.play(); // fallback'te de await yok
      } catch (_) {
        // Ses dosyası yoksa sessizce devam et — oyun akışı bozulmasın
      }
    }
  }
}
