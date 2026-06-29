import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart' as path;

import 'package:binarix/core/services/daily_puzzle_service.dart';
import 'package:binarix/core/services/hint_wallet_service.dart';
import 'package:binarix/core/services/notification_service.dart';
import 'package:binarix/core/services/social_comparison_service.dart';
import 'package:binarix/core/sync/sync_service.dart';
import 'package:binarix/engine/takuzu_generator.dart';
import 'package:binarix/engine/takuzu_solver.dart';
import 'package:binarix/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:binarix/features/auth/domain/repositories/auth_repository.dart';
import 'package:binarix/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:binarix/features/game/data/datasources/game_local_data_source.dart';
import 'package:binarix/features/game/data/repositories/game_repository_impl.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';
import 'package:binarix/features/game/domain/usecases/calculate_score.dart';
import 'package:binarix/features/game/domain/usecases/check_completion.dart';
import 'package:binarix/features/game/domain/usecases/generate_puzzle.dart';
import 'package:binarix/features/game/domain/usecases/get_hint.dart';
import 'package:binarix/features/game/domain/usecases/load_saved_session.dart';
import 'package:binarix/features/game/domain/usecases/validate_move.dart';
import 'package:binarix/features/game/presentation/bloc/game_bloc.dart';
import 'package:binarix/features/achievements/presentation/cubit/achievement_cubit.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:binarix/features/statistics/domain/usecases/get_scores.dart';
import 'package:binarix/features/statistics/domain/usecases/get_all_scores.dart';
import 'package:binarix/features/statistics/presentation/cubit/statistics_cubit.dart';
import 'package:binarix/features/tutorial/tutorial_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> init() async {
  // ── Desktop / non-mobile platformlarda sqflite FFI başlat ─
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // ── Harici bağımlılıklar ──────────────────────────────
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => prefs);

  final db = await _openDatabase();
  sl.registerLazySingleton<Database>(() => db);

  // ── Firebase ─────────────────────────────────────────
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
  sl.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn());

  // ── Auth ─────────────────────────────────────────────
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      firebaseAuth: sl<FirebaseAuth>(),
      googleSignIn: sl<GoogleSignIn>(),
    ),
  );

  // ── Sync ─────────────────────────────────────────────
  sl.registerLazySingleton<SyncService>(
    () => SyncService(
      firestore: sl<FirebaseFirestore>(),
      prefs:     sl<SharedPreferences>(),
      db:        sl<Database>(),
    ),
  );

  // ── AuthCubit ────────────────────────────────────────
  sl.registerLazySingleton<AuthCubit>(
    () => AuthCubit(
      authRepository: sl<AuthRepository>(),
      syncService:    sl<SyncService>(),
    ),
  );

  // ── Engine ────────────────────────────────────────────
  sl.registerLazySingleton<TakuzuSolver>(() => TakuzuSolver());
  sl.registerLazySingleton<TakuzuGenerator>(() => TakuzuGenerator());

  // ── Data sources ──────────────────────────────────────
  sl.registerLazySingleton<GameLocalDataSource>(
    () => GameLocalDataSourceImpl(
      prefs: sl<SharedPreferences>(),
      db:    sl<Database>(),
    ),
  );

  // ── Repositories ─────────────────────────────────────
  sl.registerLazySingleton<GameRepository>(
    () => GameRepositoryImpl(
      localDataSource: sl<GameLocalDataSource>(),
    ),
  );

  // ── Use cases ─────────────────────────────────────────
  sl.registerLazySingleton(() => GeneratePuzzle(sl<GameRepository>()));
  sl.registerLazySingleton(() => ValidateMove(sl<GameRepository>()));
  sl.registerLazySingleton(() => CheckCompletion(sl<GameRepository>()));
  sl.registerLazySingleton(() => GetHint(sl<GameRepository>()));
  sl.registerLazySingleton(() => CalculateScore(sl<GameRepository>()));
  sl.registerLazySingleton(() => LoadSavedSession(sl<GameRepository>()));
  sl.registerLazySingleton(() => GetScores(sl<GameRepository>()));
  sl.registerLazySingleton(() => GetAllScores(sl<GameRepository>()));
  // ── BLoC / Cubit (factory — her sayfada taze instance) ─
  sl.registerFactory(
    () => GameBloc(
      generatePuzzle:   sl<GeneratePuzzle>(),
      validateMove:     sl<ValidateMove>(),
      checkCompletion:  sl<CheckCompletion>(),
      getHint:          sl<GetHint>(),
      calculateScore:   sl<CalculateScore>(),
      loadSavedSession: sl<LoadSavedSession>(),
      repository:       sl<GameRepository>(),
    ),
  );

  sl.registerLazySingleton(() => DailyPuzzleService(sl<SharedPreferences>()));
  sl.registerLazySingleton(() => HintWalletService(sl<SharedPreferences>()));
  sl.registerLazySingleton(() => SocialComparisonService(sl<FirebaseFirestore>()));
  sl.registerLazySingleton(() => AchievementCubit(sl<SharedPreferences>()));
  sl.registerFactory(() => StatisticsCubit(sl<GetAllScores>()));

  // ── Bildirimler ───────────────────────────────────────
  sl.registerLazySingleton(() => NotificationService(sl<SharedPreferences>()));
  await sl<NotificationService>().init();

  sl.registerLazySingleton(
    () => SettingsCubit(sl<SharedPreferences>(), sl<NotificationService>()),
  );

  // ── Tutorial ──────────────────────────────────────────
  sl.registerLazySingleton(() => TutorialBloc(sl<SharedPreferences>()));
}

Future<Database> _openDatabase() async {
  final dbPath = await getDatabasesPath();
  return openDatabase(
    path.join(dbPath, 'binarix.db'),
    version: 3,
    onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE scores (
          id         INTEGER PRIMARY KEY AUTOINCREMENT,
          grid_size  INTEGER NOT NULL,
          difficulty TEXT    NOT NULL,
          duration   INTEGER NOT NULL,
          score      INTEGER NOT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
    },
    onUpgrade: (db, oldVersion, newVersion) async {
      if (oldVersion < 2) {
        await db.execute('ALTER TABLE scores ADD COLUMN stars INTEGER NOT NULL DEFAULT 0');
      }
      if (oldVersion < 3) {
        // 'stars' hiç kullanılmıyordu; bazı cihazlarda DEFAULT'suz NOT NULL
        // olarak oluşmuştu ve her skor kaydında crash'e yol açıyordu.
        // Tabloyu sütunsuz yeniden oluştur (SQLite ALTER COLUMN desteklemiyor).
        await db.execute('ALTER TABLE scores RENAME TO scores_old');
        await db.execute('''
          CREATE TABLE scores (
            id         INTEGER PRIMARY KEY AUTOINCREMENT,
            grid_size  INTEGER NOT NULL,
            difficulty TEXT    NOT NULL,
            duration   INTEGER NOT NULL,
            score      INTEGER NOT NULL,
            created_at INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          INSERT INTO scores (id, grid_size, difficulty, duration, score, created_at)
          SELECT id, grid_size, difficulty, duration, score, created_at FROM scores_old
        ''');
        await db.execute('DROP TABLE scores_old');
      }
    },
  );
}
