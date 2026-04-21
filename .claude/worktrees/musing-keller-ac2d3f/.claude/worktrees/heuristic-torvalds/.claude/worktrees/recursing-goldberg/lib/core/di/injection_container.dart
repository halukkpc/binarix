import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart' as path;

import 'package:binarix/engine/takuzu_generator.dart';
import 'package:binarix/engine/takuzu_solver.dart';
import 'package:binarix/features/game/data/datasources/game_local_data_source.dart';
import 'package:binarix/features/game/data/repositories/game_repository_impl.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';
import 'package:binarix/features/game/domain/usecases/calculate_score.dart';
import 'package:binarix/features/game/domain/usecases/check_completion.dart';
import 'package:binarix/features/game/domain/usecases/generate_puzzle.dart';
import 'package:binarix/features/game/domain/usecases/get_hint.dart';
import 'package:binarix/features/game/domain/usecases/validate_move.dart';
import 'package:binarix/features/game/domain/usecases/save_level_progress.dart';
import 'package:binarix/features/game/domain/usecases/get_level_progress.dart';
import 'package:binarix/features/game/presentation/bloc/game_bloc.dart';
import 'package:binarix/features/campaign/presentation/pages/bloc/campaign_cubit.dart';
import 'package:binarix/features/achievements/presentation/cubit/achievement_cubit.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:binarix/features/statistics/domain/usecases/get_scores.dart';
import 'package:binarix/features/statistics/presentation/cubit/statistics_cubit.dart';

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
  sl.registerLazySingleton(() => GetScores(sl<GameRepository>()));
  sl.registerLazySingleton(() => SaveLevelProgress(sl<GameRepository>()));
  sl.registerLazySingleton(() => GetLevelProgress(sl<GameRepository>()));

  // ── BLoC / Cubit (factory — her sayfada taze instance) ─
  sl.registerFactory(
    () => GameBloc(
      generatePuzzle:   sl<GeneratePuzzle>(),
      validateMove:     sl<ValidateMove>(),
      checkCompletion:  sl<CheckCompletion>(),
      getHint:          sl<GetHint>(),
      calculateScore:   sl<CalculateScore>(),
      saveLevelProgress: sl<SaveLevelProgress>(),
    ),
  );

  sl.registerLazySingleton(() => SettingsCubit(sl<SharedPreferences>()));
  sl.registerLazySingleton(() => AchievementCubit(sl<SharedPreferences>()));
  sl.registerFactory(() => StatisticsCubit(sl<GetScores>()));
  sl.registerFactory(() => CampaignCubit(getLevelProgress: sl<GetLevelProgress>()));
}

Future<Database> _openDatabase() async {
  final dbPath = await getDatabasesPath();
  return openDatabase(
    path.join(dbPath, 'binarix.db'),
    version: 2,
    onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE scores (
          id         INTEGER PRIMARY KEY AUTOINCREMENT,
          grid_size  INTEGER NOT NULL,
          difficulty TEXT    NOT NULL,
          duration   INTEGER NOT NULL,
          score      INTEGER NOT NULL,
          stars      INTEGER NOT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
    },
    onUpgrade: (db, oldVersion, newVersion) async {
      if (oldVersion < 2) {
        await db.execute('ALTER TABLE scores ADD COLUMN stars INTEGER NOT NULL DEFAULT 0');
      }
    },
  );
}
