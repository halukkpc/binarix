import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'package:binarix/core/errors/binarix_exception.dart';
import 'package:binarix/features/statistics/domain/entities/score_record.dart';
import 'package:binarix/features/game/data/models/board_model.dart';

abstract interface class GameLocalDataSource {
  /// Son oyun oturumunu SharedPreferences'a kaydeder.
  Future<void> saveSession({
    required BoardModel board,
    required BoardModel solution,
    required String     difficulty,
    required int        gridSize,
    required int        elapsedSeconds,
    required int        hintsUsed,
    required int        moveCount,
  });

  /// Son kaydedilen oturumu yükler; yoksa `null` döndürür.
  Future<Map<String, dynamic>?> loadSession();

  /// Skoru veritabanına ekler.
  Future<void> insertScore(ScoreRecord record);

  /// Filtrelenmiş skor listesini döndürür.
  Future<List<ScoreRecord>> queryScores({
    required int    gridSize,
    required String difficulty,
  });

  /// Tüm skorları döndürür (filtre yok).
  Future<List<ScoreRecord>> queryAllScores();

  /// Bir boyuttaki kampanya ilerlemesini (bölüm numarasını) döndürür.
  Future<int> getLevelProgress(int gridSize);

  /// Bir boyuttaki kampanya ilerlemesini bir artırır.
  Future<void> incrementLevelProgress(int gridSize);
}

class GameLocalDataSourceImpl implements GameLocalDataSource {
  static const _sessionKey = 'binarix_session';

  final SharedPreferences _prefs;
  final Database          _db;

  const GameLocalDataSourceImpl({
    required SharedPreferences prefs,
    required Database          db,
  })  : _prefs = prefs,
        _db    = db;

  // ── Session ────────────────────────────────────────────
  @override
  Future<void> saveSession({
    required BoardModel board,
    required BoardModel solution,
    required String     difficulty,
    required int        gridSize,
    required int        elapsedSeconds,
    required int        hintsUsed,
    required int        moveCount,
  }) async {
    final json = jsonEncode({
      'board':          board.toJson(),
      'solution':       solution.toJson(),
      'difficulty':     difficulty,
      'gridSize':       gridSize,
      'elapsedSeconds': elapsedSeconds,
      'hintsUsed':      hintsUsed,
      'moveCount':      moveCount,
    });
    await _prefs.setString(_sessionKey, json);
  }

  @override
  Future<Map<String, dynamic>?> loadSession() async {
    final raw = _prefs.getString(_sessionKey);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  // ── Scores ─────────────────────────────────────────────
  @override
  Future<void> insertScore(ScoreRecord record) async {
    try {
      await _db.insert('scores', {
        'grid_size':  record.gridSize,
        'difficulty': record.difficulty,
        'duration':   record.duration.inSeconds,
        'score':      record.score,
        'stars':      record.stars,
        'created_at': record.createdAt.millisecondsSinceEpoch,
      });
    } catch (e) {
      throw StorageException('Skor kaydedilemedi: $e');
    }
  }

  @override
  Future<List<ScoreRecord>> queryScores({
    required int    gridSize,
    required String difficulty,
  }) async {
    try {
      final rows = await _db.query(
        'scores',
        where:     'grid_size = ? AND difficulty = ?',
        whereArgs: [gridSize, difficulty],
        orderBy:   'score DESC',
        limit:     50,
      );
      return rows.map((row) {
        return ScoreRecord(
          gridSize:   row['grid_size']  as int,
          difficulty: row['difficulty'] as String,
          duration:   Duration(seconds: row['duration'] as int),
          score:      row['score']      as int,
          stars:      (row['stars']     as int?) ?? 0,
          createdAt:  DateTime.fromMillisecondsSinceEpoch(
            row['created_at'] as int,
          ),
        );
      }).toList();
    } catch (e) {
      throw StorageException('Skorlar okunamadı: $e');
    }
  }

  @override
  Future<List<ScoreRecord>> queryAllScores() async {
    try {
      final rows = await _db.query(
        'scores',
        orderBy: 'created_at DESC',
      );
      return rows.map((row) {
        return ScoreRecord(
          gridSize:   row['grid_size']  as int,
          difficulty: row['difficulty'] as String,
          duration:   Duration(seconds: row['duration'] as int),
          score:      row['score']      as int,
          stars:      (row['stars']     as int?) ?? 0,
          createdAt:  DateTime.fromMillisecondsSinceEpoch(
            row['created_at'] as int,
          ),
        );
      }).toList();
    } catch (e) {
      throw StorageException('Skorlar okunamadı: $e');
    }
  }

  @override
  Future<int> getLevelProgress(int gridSize) async {
    return _prefs.getInt('level_progress_${gridSize}x$gridSize') ?? 0;
  }

  @override
  Future<void> incrementLevelProgress(int gridSize) async {
    final current = await getLevelProgress(gridSize);
    await _prefs.setInt('level_progress_${gridSize}x$gridSize', current + 1);
  }
}
