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
///
/// Ses varyasyonu: Aynı sesin 3–5 versiyonu rastgele çalınır.
class AudioService {
  AudioService._internal();
  static final AudioService instance = AudioService._internal();

  final Random _rng = Random();

  /// Ses etkin mi? [setEnabled] ile güncellenir.
  bool _enabled = true;

  // Her olay için ayrı player — çakışmadan çalabilmek için
  final List<AudioPlayer> _tapPlayers = List.generate(
    _kTapVariants,
    (_) => AudioPlayer(),
  );
  final AudioPlayer _rowPlayer     = AudioPlayer();
  final AudioPlayer _puzzlePlayer  = AudioPlayer();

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
  static const String _puzzleCompleteAsset = 'assets/audio/puzzle_complete.ogg';

  // ─── Public API ────────────────────────────────────────────────────────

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

  /// Tüm player'ları serbest bırakır. Uygulama kapanışında çağrılmalıdır.
  Future<void> dispose() async {
    for (final p in _tapPlayers) {
      await p.dispose();
    }
    await _rowPlayer.dispose();
    await _puzzlePlayer.dispose();
  }

  // ─── Yardımcılar ───────────────────────────────────────────────────────

  Future<void> _playSingle(AudioPlayer player, String assetPath) async {
    try {
      await player.stop();
      await player.setAsset(assetPath);
      await player.play();
    } catch (_) {
      // Ses dosyası yoksa sessizce devam et — oyun akışı bozulmasın
    }
  }
}
