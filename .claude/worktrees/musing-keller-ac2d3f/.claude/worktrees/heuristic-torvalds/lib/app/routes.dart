import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/main_wrapper.dart';
import 'package:binarix/features/achievements/presentation/pages/achievements_page.dart';
import 'package:binarix/features/campaign/presentation/pages/bloc/campaign_cubit.dart';
import 'package:binarix/features/campaign/presentation/pages/level_selection_page.dart';
import 'package:binarix/features/game/presentation/pages/game_page.dart';
import 'package:binarix/features/settings/presentation/pages/settings_page.dart';
import 'package:binarix/features/splash/presentation/pages/splash_page.dart';
import 'package:binarix/features/statistics/presentation/cubit/statistics_cubit.dart';
import 'package:binarix/features/statistics/presentation/pages/statistics_page.dart';
import 'package:binarix/features/tutorial/tutorial_page.dart';

/// Uygulama rota tanımları.
///
/// Named route sistemi — Navigator 1.0.
/// Daha karmaşık deep-link ihtiyacı doğarsa go_router'a geçilebilir.
abstract final class AppRoutes {
  static const String splash       = '/';
  static const String menu         = '/menu';
  static const String levels       = '/levels';
  static const String game         = '/game';
  static const String settings     = '/settings';
  static const String statistics   = '/statistics';
  static const String achievements = '/achievements';
  static const String tutorial     = '/tutorial';

  static Map<String, WidgetBuilder> get routes => {
        splash: (_) => const SplashPage(),
        menu:   (_) => const MainWrapper(),
        levels: (_) => BlocProvider(
              create: (context) => di.sl<CampaignCubit>(),
              child:  const LevelSelectionPage(),
            ),
        game: (ctx) {
          final args = ModalRoute.of(ctx)!.settings.arguments
              as Map<String, dynamic>;
          final gameModeStr   = args['gameMode'] as String? ?? 'classic';
          final isCampaign    = args['isCampaign'] as bool?   ?? false;
          final campaignLevel = args['campaignLevel'] as int?;

          return GamePage(
            gridSize:      args['gridSize']   as int,
            difficulty:    args['difficulty'] as String,
            seed:          args['seed']       as int?,
            gameMode:      GameMode.values.byName(gameModeStr),
            isCampaign:    isCampaign,
            campaignLevel: campaignLevel,
          );
        },
        settings:     (_) => const SettingsPage(),
        statistics:   (_) => BlocProvider(
              create: (context) => di.sl<StatisticsCubit>()..loadScores(),
              child:  const StatisticsPage(),
            ),
        achievements: (_) => const AchievementsPage(),
        tutorial:     (_) => const TutorialPage(),
      };
}
