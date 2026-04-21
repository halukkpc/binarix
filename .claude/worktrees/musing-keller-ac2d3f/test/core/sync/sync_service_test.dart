/// SyncService birim testleri.
///
/// Firebase → FakeFirebaseFirestore (fake_cloud_firestore)
/// SQLite   → sqflite_common_ffi in-memory veritabanı
/// Prefs    → SharedPreferences.setMockInitialValues
///
/// Koşturma: `flutter test test/core/sync/sync_service_test.dart --reporter=expanded`
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:binarix/core/sync/sync_service.dart';

// ── Yardımcılar ────────────────────────────────────────────────────────────

/// Temel achievement belgesi — yalnızca değiştirilmek istenen alanlar override edilir.
Map<String, dynamic> _baseAchievements({
  int totalSolved         = 0,
  int currentStreak       = 0,
  int perfectStreak       = 0,
  int hintlessStreak      = 0,
  int todayCount          = 0,
  int hourCount           = 0,
  int plusSolved          = 0,
  int resetCount          = 0,
  List<int> unlocked      = const [],
  String lastDate         = '',
  int bestTime8           = 0,
}) =>
    {
      'totalSolved':    totalSolved,
      'currentStreak':  currentStreak,
      'perfectStreak':  perfectStreak,
      'hintlessStreak': hintlessStreak,
      'todayCount':     todayCount,
      'hourCount':      hourCount,
      'plusSolved':     plusSolved,
      'resetCount':     resetCount,
      'unlocked':       unlocked,
      'lastDate':       lastDate,
      'diff_easy':   0, 'diff_medium': 0, 'diff_hard': 0, 'diff_expert': 0,
      'bestTime_4':  0, 'bestTime_6':  0, 'bestTime_8':  bestTime8,
      'bestTime_10': 0, 'bestTime_12': 0, 'bestTime_14': 0,
      'sizeCount_4':  0, 'sizeCount_6':  0, 'sizeCount_8':  0,
      'sizeCount_10': 0, 'sizeCount_12': 0, 'sizeCount_14': 0,
      'recordBroken_4':  0, 'recordBroken_6':  0, 'recordBroken_8':  0,
      'recordBroken_10': 0, 'recordBroken_12': 0, 'recordBroken_14': 0,
      'plusDiff_easy': false, 'plusDiff_medium': false,
      'plusDiff_hard': false, 'plusDiff_expert': false,
    };

const _scoresTable = '''
  CREATE TABLE scores (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    grid_size  INTEGER,
    difficulty TEXT,
    duration   INTEGER,
    score      INTEGER,
    stars      INTEGER,
    created_at INTEGER UNIQUE
  )
''';

// ── Test suite ─────────────────────────────────────────────────────────────

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late FakeFirebaseFirestore fakeFirestore;
  late SharedPreferences prefs;
  late Database db;

  setUp(() async {
    fakeFirestore = FakeFirebaseFirestore();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    db    = await openDatabase(
      inMemoryDatabasePath,
      version: 1,
      onCreate: (db, _) => db.execute(_scoresTable),
    );
  });

  tearDown(() => db.close());

  SyncService _service() =>
      SyncService(firestore: fakeFirestore, prefs: prefs, db: db);

  Future<void> _putAchievements(
    String uid,
    Map<String, dynamic> data,
  ) =>
      fakeFirestore
          .collection('users')
          .doc(uid)
          .collection('data')
          .doc('achievements')
          .set(data);

  Future<void> _putSettings(String uid, Map<String, dynamic> data) =>
      fakeFirestore
          .collection('users')
          .doc(uid)
          .collection('data')
          .doc('settings')
          .set(data);

  // ── Achievement merge ─────────────────────────────────────────────────

  group('downloadAndMerge — achievement merge', () {
    test('cloud sayacı daha büyükse local güncellenmeli (max)', () async {
      await prefs.setInt('ach_total_solved', 5);
      await _putAchievements('u1', _baseAchievements(totalSolved: 10));

      await _service().downloadAndMerge('u1');

      expect(prefs.getInt('ach_total_solved'), equals(10));
    });

    test('local sayacı daha büyükse değiştirilmemeli (max)', () async {
      await prefs.setInt('ach_total_solved', 20);
      await _putAchievements('u2', _baseAchievements(totalSolved: 3));

      await _service().downloadAndMerge('u2');

      expect(prefs.getInt('ach_total_solved'), equals(20));
    });

    test('eşit sayaçlarda değer korunmalı', () async {
      await prefs.setInt('ach_streak', 7);
      await _putAchievements('u3', _baseAchievements(currentStreak: 7));

      await _service().downloadAndMerge('u3');

      expect(prefs.getInt('ach_streak'), equals(7));
    });

    test('cloud unlocked local ile birleştirilmeli (union)', () async {
      await prefs.setBool('unlocked_achievement_1', true);
      await prefs.setBool('unlocked_achievement_2', true);
      await _putAchievements('u4',
          _baseAchievements(unlocked: [2, 3, 4])); // cloud: 2, 3, 4

      await _service().downloadAndMerge('u4');

      expect(prefs.getBool('unlocked_achievement_1'), isTrue);  // local
      expect(prefs.getBool('unlocked_achievement_2'), isTrue);  // her ikisinde
      expect(prefs.getBool('unlocked_achievement_3'), isTrue);  // cloud
      expect(prefs.getBool('unlocked_achievement_4'), isTrue);  // cloud
    });

    test('best time: cloud daha küçükse local güncellenmeli (min)', () async {
      await prefs.setInt('ach_best_time_8', 300);
      await _putAchievements('u5', _baseAchievements(bestTime8: 150));

      await _service().downloadAndMerge('u5');

      expect(prefs.getInt('ach_best_time_8'), equals(150));
    });

    test('best time: cloud daha büyükse local korunmalı (min)', () async {
      await prefs.setInt('ach_best_time_8', 90);
      await _putAchievements('u6', _baseAchievements(bestTime8: 400));

      await _service().downloadAndMerge('u6');

      expect(prefs.getInt('ach_best_time_8'), equals(90));
    });

    test('cloud achievement belgesi yoksa prefs değişmemeli', () async {
      await prefs.setInt('ach_total_solved', 42);
      // achievements doc yazılmıyor

      await _service().downloadAndMerge('u7');

      expect(prefs.getInt('ach_total_solved'), equals(42));
    });
  });

  // ── Settings merge ────────────────────────────────────────────────────

  group('downloadAndMerge — settings merge', () {
    test('cloud settings localın üzerine yazmalı', () async {
      await prefs.setBool('settings_sound', true);
      await prefs.setInt('settings_theme', 0);
      await prefs.setString('settings_locale', 'tr');

      await _putSettings('s1', {
        'soundEnabled':  false,
        'hapticEnabled': true,
        'themeMode':     1,
        'locale':        'en',
        'colorBlindMode': true,
        'symbolTheme':   2,
      });

      await _service().downloadAndMerge('s1');

      expect(prefs.getBool('settings_sound'),     isFalse);
      expect(prefs.getInt('settings_theme'),      equals(1));
      expect(prefs.getString('settings_locale'),  equals('en'));
      expect(prefs.getBool('settings_color_blind'), isTrue);
      expect(prefs.getInt('settings_symbol_theme'), equals(2));
    });

    test('cloud settings belgesi yoksa prefs değişmemeli', () async {
      await prefs.setBool('settings_sound', true);
      // settings doc yazılmıyor

      await _service().downloadAndMerge('s2');

      expect(prefs.getBool('settings_sound'), isTrue);
    });
  });

  // ── Score sync ────────────────────────────────────────────────────────

  group('downloadAndMerge — score sync', () {
    test('cloud skoru local DB ye eklenmeli', () async {
      await fakeFirestore
          .collection('users').doc('sc1')
          .collection('scores').doc('score_1000')
          .set({
            'gridSize':  8,
            'difficulty': 'medium',
            'duration':  120,
            'score':     500,
            'stars':     3,
            'createdAt': 1000,
          });

      await _service().downloadAndMerge('sc1');

      final rows = await db.query(
        'scores',
        where: 'created_at = ?',
        whereArgs: [1000],
      );
      expect(rows.length, equals(1));
      expect(rows.first['grid_size'], equals(8));
      expect(rows.first['difficulty'], equals('medium'));
    });

    test('local de var olan skor (aynı created_at) tekrar eklenmemeli (dedup)', () async {
      await db.insert('scores', {
        'grid_size':  6,
        'difficulty': 'easy',
        'duration':   60,
        'score':      300,
        'stars':      2,
        'created_at': 2000,
      });

      await fakeFirestore
          .collection('users').doc('sc2')
          .collection('scores').doc('score_2000')
          .set({
            'gridSize':  6,
            'difficulty': 'easy',
            'duration':   60,
            'score':      300,
            'stars':      2,
            'createdAt':  2000,
          });

      await _service().downloadAndMerge('sc2');

      final rows = await db.query(
        'scores',
        where: 'created_at = ?',
        whereArgs: [2000],
      );
      expect(rows.length, equals(1));
    });

    test('birden fazla cloud skoru varsa hepsi eklenmeli', () async {
      for (int i = 1; i <= 3; i++) {
        await fakeFirestore
            .collection('users').doc('sc3')
            .collection('scores').doc('score_${i * 100}')
            .set({
              'gridSize':  4,
              'difficulty': 'hard',
              'duration':   30 * i,
              'score':      100 * i,
              'stars':      i % 3 + 1,
              'createdAt':  i * 100,
            });
      }

      await _service().downloadAndMerge('sc3');

      final rows = await db.query('scores');
      expect(rows.length, equals(3));
    });
  });

  // ── uploadAll ─────────────────────────────────────────────────────────

  group('uploadAll', () {
    test('local skoru Firestore a yazmalı', () async {
      await db.insert('scores', {
        'grid_size':  4,
        'difficulty': 'expert',
        'duration':   45,
        'score':      1000,
        'stars':      3,
        'created_at': 3000,
      });

      await _service().uploadAll('up1');

      final snap = await fakeFirestore
          .collection('users').doc('up1')
          .collection('scores').get();
      expect(snap.docs.length, equals(1));
      expect(snap.docs.first.data()['gridSize'], equals(4));
      expect(snap.docs.first.data()['difficulty'], equals('expert'));
    });

    test('birden fazla skor toplu yazılmalı', () async {
      for (int i = 0; i < 5; i++) {
        await db.insert('scores', {
          'grid_size':  6,
          'difficulty': 'easy',
          'duration':   60,
          'score':      200 + i,
          'stars':      1,
          'created_at': 4000 + i,
        });
      }

      await _service().uploadAll('up2');

      final snap = await fakeFirestore
          .collection('users').doc('up2')
          .collection('scores').get();
      expect(snap.docs.length, equals(5));
    });

    test('skor yoksa Firestore a yazma yapılmamalı', () async {
      await _service().uploadAll('up3');

      final snap = await fakeFirestore
          .collection('users').doc('up3')
          .collection('scores').get();
      expect(snap.docs, isEmpty);
    });
  });

  // ── sync (download + upload) ──────────────────────────────────────────

  group('sync — bütünleşik akış', () {
    test('sync: cloud veriyi indir, local veriyi yükle', () async {
      await prefs.setInt('ach_total_solved', 5);

      // Cloud: 10 totalSolved, 1 skor
      await _putAchievements('sy1', _baseAchievements(totalSolved: 10));
      await fakeFirestore
          .collection('users').doc('sy1')
          .collection('scores').doc('score_9000')
          .set({
            'gridSize':  8,
            'difficulty': 'hard',
            'duration':   90,
            'score':      700,
            'stars':      3,
            'createdAt':  9000,
          });

      // Local: 1 farklı skor
      await db.insert('scores', {
        'grid_size':  4,
        'difficulty': 'easy',
        'duration':   30,
        'score':      100,
        'stars':      1,
        'created_at': 8000,
      });

      await _service().sync('sy1');

      // Achievement merge: cloud > local → 10
      expect(prefs.getInt('ach_total_solved'), equals(10));

      // Cloud skoru yerel DB ye eklendi mi?
      final localRows = await db.query('scores');
      expect(localRows.length, equals(2)); // 8000 (local) + 9000 (cloud)

      // Local skor Firestore a yüklendi mi?
      final cloudSnap = await fakeFirestore
          .collection('users').doc('sy1')
          .collection('scores').get();
      final cloudIds = cloudSnap.docs.map((d) => d.data()['createdAt']).toSet();
      expect(cloudIds, containsAll([8000, 9000]));
    });
  });
}
