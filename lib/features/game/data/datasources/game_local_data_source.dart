import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'package:binarix/core/errors/binarix_exception.dart';
import 'package:binarix/features/game/domain/entities/session_slot.dart';
import 'package:binarix/features/statistics/domain/entities/score_record.dart';
import 'package:binarix/features/game/data/models/board_model.dart';

abstract interface class GameLocalDataSource {
  Future<void> saveSession({
    required BoardModel  board,
    required BoardModel  solution,
    required String      difficulty,
    required int         gridSize,
    required int         elapsedSeconds,
    required int         hintsUsed,
    required int         moveCount,
    required String      gameMode,
    required SessionSlot slot,
    String?              puzzleId,
    bool                 isDaily  = false,
    bool                 isFromId = false,
  });

  Future<Map<String, dynamic>?> loadSession(SessionSlot slot);

  Future<void> clearSession(SessionSlot slot);

  Future<void> insertScore(ScoreRecord record);

  Future<List<ScoreRecord>> queryScores({
    required int    gridSize,
    required String difficulty,
  });

  Future<List<ScoreRecord>> queryAllScores();
}

class GameLocalDataSourceImpl implements GameLocalDataSource {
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
    required BoardModel  board,
    required BoardModel  solution,
    required String      difficulty,
    required int         gridSize,
    required int         elapsedSeconds,
    required int         hintsUsed,
    required int         moveCount,
    required String      gameMode,
    required SessionSlot slot,
    String?              puzzleId,
    bool                 isDaily  = false,
    bool                 isFromId = false,
  }) async {
    final json = jsonEncode({
      'board':          board.toJson(),
      'solution':       solution.toJson(),
      'difficulty':     difficulty,
      'gridSize':       gridSize,
      'elapsedSeconds': elapsedSeconds,
      'hintsUsed':      hintsUsed,
      'moveCount':      moveCount,
      'gameMode':       gameMode,
      if (puzzleId != null) 'puzzleId': puzzleId,
      if (isDaily)  'isDaily':  true,
      if (isFromId) 'isFromId': true,
    });
    await _prefs.setString(slot.prefKey, json);
  }

  @override
  Future<Map<String, dynamic>?> loadSession(SessionSlot slot) async {
    final raw = _prefs.getString(slot.prefKey);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  @override
  Future<void> clearSession(SessionSlot slot) => _prefs.remove(slot.prefKey);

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
      return rows.map((row) => ScoreRecord(
        gridSize:   row['grid_size']  as int,
        difficulty: row['difficulty'] as String,
        duration:   Duration(seconds: row['duration'] as int),
        score:      row['score']      as int,
        stars:      (row['stars']     as int?) ?? 0,
        createdAt:  DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
      )).toList();
    } catch (e) {
      throw StorageException('Skorlar okunamadı: $e');
    }
  }

  @override
  Future<List<ScoreRecord>> queryAllScores() async {
    try {
      final rows = await _db.query('scores', orderBy: 'created_at DESC');
      return rows.map((row) => ScoreRecord(
        gridSize:   row['grid_size']  as int,
        difficulty: row['difficulty'] as String,
        duration:   Duration(seconds: row['duration'] as int),
        score:      row['score']      as int,
        stars:      (row['stars']     as int?) ?? 0,
        createdAt:  DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
      )).toList();
    } catch (e) {
      throw StorageException('Skorlar okunamadı: $e');
    }
  }
}
