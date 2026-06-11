import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/services/daily_puzzle_service.dart';
import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/main_wrapper.dart';
import 'package:binarix/features/achievements/presentation/pages/achievements_page.dart';
import 'package:binarix/features/daily_puzzle/presentation/pages/daily_puzzle_calendar_page.dart';
import 'package:binarix/features/game/presentation/pages/game_page.dart';
import 'package:binarix/features/settings/presentation/pages/settings_page.dart';
import 'package:binarix/features/statistics/presentation/cubit/statistics_cubit.dart';
import 'package:binarix/features/statistics/presentation/pages/statistics_page.dart';
import 'package:binarix/features/splash/presentation/pages/splash_page.dart';
import 'package:binarix/features/tutorial/tutorial_classic_page.dart';
import 'package:binarix/features/tutorial/tutorial_page.dart';
import 'package:binarix/features/tutorial/tutorial_plus_page.dart';

/// Uygulama rota tanımları.
///
/// Named route sistemi — Navigator 1.0.
/// Daha karmaşık deep-link ihtiyacı doğarsa go_router'a geçilebilir.
abstract final class AppRoutes {
  static const String splash          = '/';
  static const String menu            = '/menu';
  static const String game            = '/game';
  static const String settings        = '/settings';
  static const String statistics      = '/statistics';
  static const String achievements    = '/achievements';
  static const String dailyPuzzleCalendar = '/daily-puzzle-calendar';
  static const String tutorial        = '/tutorial';
  static const String tutorialClassic = '/tutorial-classic';
  static const String tutorialPlus    = '/tutorial-plus';

  static Map<String, WidgetBuilder> get routes => {
        splash: (_) => const SplashPage(),
        menu:   (_) => const MainWrapper(),
        game: (ctx) {
          final args = ModalRoute.of(ctx)!.settings.arguments
              as Map<String, dynamic>;

          // Kayıtlı oturumu devam ettirme modu
          // isDaily bayrağını aktif oturum kaydından geri yükle —
          // böylece günlük bulmaca resume sonrası tamamlandı olarak işaretlenir.
          if (args['resume'] == true) {
            final isDaily = di.sl<DailyPuzzleService>().hasActiveDailySession;
            return GamePage(resume: true, isDaily: isDaily);
          }

          final gameModeStr = args['gameMode'] as String? ?? 'classic';
          return GamePage(
            gridSize:   args['gridSize']   as int,
            difficulty: args['difficulty'] as String,
            seed:       args['seed']       as int?,
            gameMode:   GameMode.values.byName(gameModeStr),
            isDaily:    args['isDaily']    as bool? ?? false,
          );
        },
        settings:     (_) => const SettingsPage(),
        statistics:   (_) => BlocProvider(
              create: (context) => di.sl<StatisticsCubit>()..loadScores(),
              child:  const StatisticsPage(),
            ),
        achievements: (_) => const AchievementsPage(),
        dailyPuzzleCalendar: (_) => const DailyPuzzleCalendarPage(),
        tutorial:    (_) => const TutorialPage(),
        tutorialClassic: (ctx) {
          final args = ModalRoute.of(ctx)?.settings.arguments
              as Map<String, dynamic>? ?? {};
          return TutorialClassicPage(
            fromFirstLaunch: args['fromFirstLaunch'] as bool? ?? false,
          );
        },
        tutorialPlus: (_) => const TutorialPlusPage(),
      };
}
