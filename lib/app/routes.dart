import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/features/game/domain/entities/session_slot.dart';
import 'package:binarix/engine/main_wrapper.dart';
import 'package:binarix/features/achievements/presentation/pages/achievements_page.dart';
import 'package:binarix/features/daily_puzzle/presentation/pages/daily_puzzle_calendar_page.dart';
import 'package:binarix/features/game/presentation/pages/game_page.dart';
import 'package:binarix/features/settings/presentation/pages/settings_page.dart';
import 'package:binarix/features/statistics/presentation/cubit/statistics_cubit.dart';
import 'package:binarix/features/statistics/presentation/pages/statistics_page.dart';
import 'package:binarix/features/splash/presentation/pages/splash_page.dart';

/// Uygulamanın tüm ekran geçişlerinde kullanılan ortak süre.
const Duration appTransitionDuration = Duration(milliseconds: 800);

/// Uygulama rota tanımları.
///
/// Named route sistemi — Navigator 1.0.
/// Tüm rotalar [onGenerateRoute] üzerinden, ortak [appTransitionDuration]
/// süresine sahip fade geçişiyle açılır — varsayılan [MaterialPageRoute]'un
/// sabit 300ms süresi hiçbir ekranda kullanılmaz.
/// Daha karmaşık deep-link ihtiyacı doğarsa go_router'a geçilebilir.
abstract final class AppRoutes {
  static const String splash          = '/';
  static const String menu            = '/menu';
  static const String game            = '/game';
  static const String settings        = '/settings';
  static const String statistics      = '/statistics';
  static const String achievements    = '/achievements';
  static const String dailyPuzzleCalendar = '/daily-puzzle-calendar';

  static Route<T> fadeRoute<T>(
    RouteSettings routeSettings,
    WidgetBuilder builder, {
    Duration duration = appTransitionDuration,
  }) {
    return PageRouteBuilder<T>(
      settings: routeSettings,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      pageBuilder: (context, _, __) => builder(context),
      transitionsBuilder: (_, animation, __, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeIn),
        child:   child,
      ),
    );
  }

  /// Geçiş animasyonu yok — yeni ekran anında belirir. Bulmaca ekranı için
  /// kullanılır (oyuna girişte gecikme hissi istenmiyor).
  static Route<T> instantRoute<T>(
    RouteSettings routeSettings,
    WidgetBuilder builder,
  ) {
    return PageRouteBuilder<T>(
      settings: routeSettings,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (context, _, __) => builder(context),
      transitionsBuilder: (_, __, ___, child) => child,
    );
  }

  static Route<dynamic>? onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case splash:
        return fadeRoute<void>(routeSettings, (_) => const SplashPage());

      case menu:
        return fadeRoute<void>(routeSettings, (_) => const MainWrapper());

      case settings:
        return fadeRoute<void>(routeSettings, (_) => const SettingsPage());

      case statistics:
        return fadeRoute<void>(
          routeSettings,
          (context) => BlocProvider(
            create: (context) => di.sl<StatisticsCubit>()..loadScores(),
            child:  const StatisticsPage(),
          ),
        );

      case achievements:
        return fadeRoute<void>(routeSettings, (_) => const AchievementsPage());

      case dailyPuzzleCalendar:
        return fadeRoute<void>(routeSettings, (_) => const DailyPuzzleCalendarPage());

      case game:
        final args = routeSettings.arguments as Map<String, dynamic>;
        return instantRoute<void>(routeSettings, (context) {
          // Kayıtlı oturumu devam ettirme modu
          // isDaily bayrağını aktif oturum kaydından geri yükle —
          // böylece günlük bulmaca resume sonrası tamamlandı olarak işaretlenir.
          if (args['resume'] == true) {
            final slotName = args['resumeSlot'] as String? ?? SessionSlot.difficulty.name;
            final slot     = SessionSlot.values.byName(slotName);
            return GamePage(
              resume:   true,
              isDaily:  slot == SessionSlot.daily,
              isFromId: slot == SessionSlot.id,
            );
          }

          final gameModeStr = args['gameMode'] as String? ?? 'classic';
          return GamePage(
            gridSize:   args['gridSize']   as int,
            difficulty: args['difficulty'] as String,
            seed:       args['seed']       as int?,
            gameMode:   GameMode.values.byName(gameModeStr),
            isDaily:    args['isDaily']    as bool? ?? false,
            isFromId:   args['isFromId']   as bool? ?? false,
          );
        });

      default:
        return null;
    }
  }
}
