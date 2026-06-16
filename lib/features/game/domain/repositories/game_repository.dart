import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/game/domain/entities/board.dart';
import 'package:binarix/features/game/domain/entities/game_session.dart';
import 'package:binarix/features/game/domain/entities/hint_data.dart';
import 'package:binarix/features/game/domain/entities/session_slot.dart';
import 'package:binarix/features/statistics/domain/entities/score_record.dart';

/// Oyun veri erişim sözleşmesi.
///
/// Domain katmanı yalnızca bu arayüzü bilir; implementasyon
/// data katmanında yaşar. Flutter bağımlılığı yok.
abstract interface class GameRepository {
  /// Yeni bulmaca üretir; engine'i Isolate'te çalıştırır.
  Future<GameSession> generatePuzzle({
    required int              gridSize,
    required TakuzuDifficulty difficulty,
    int?                      seed,
    GameMode                  gameMode = GameMode.classic,
  });

  /// Hamlenin kurallara uygun olup olmadığını döndürür.
  Future<bool> isValidMove({
    required Board board,
    required int   row,
    required int   col,
    required int   value,
  });

  /// Tahtanın tamamlanmış ve geçerli olup olmadığını kontrol eder.
  Future<bool> isCompleted(Board board);

  /// Bir sonraki ipucunu (Bölge/Strateji mesajıyla) döndürür.
  Future<HintData?> getHint(GameSession session);

  /// Skoru hesaplayıp kaydeder; skoru döndürür.
  Future<int> calculateAndSaveScore(GameSession session);

  /// Geçmiş skoru sorgular.
  Future<List<ScoreRecord>> getScores({
    required int              gridSize,
    required TakuzuDifficulty difficulty,
  });

  /// Tüm geçmiş skorları döndürür.
  Future<List<ScoreRecord>> getAllScores();

  /// Mevcut oyun oturumunu ilgili slota kaydeder.
  Future<void> saveSession(GameSession session);

  /// Belirtilen slottan kaydedilmiş oturumu yükler; yoksa null döner.
  Future<GameSession?> loadSavedSession({SessionSlot? slot});

  /// Belirtilen slotun kaydını temizler.
  Future<void> clearSavedSession({SessionSlot? slot});
}


