import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/services/audio_service.dart';
import 'package:binarix/features/achievements/presentation/cubit/achievement_cubit.dart';
import 'package:binarix/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_state.dart';
import 'package:binarix/features/tutorial/tutorial_bloc.dart';
import 'package:binarix/features/tutorial/tutorial_event.dart';
import 'package:binarix/features/tutorial/tutorial_screen.dart';
import 'package:binarix/features/tutorial/tutorial_state.dart';
import 'package:binarix/core/theme/app_theme.dart';
import 'package:binarix/core/widgets/soft_bubble_background.dart';
import 'package:binarix/app/routes.dart';

/// Tüm rotaların üstünde tutorial overlay'ini push/pop edebilmek için.
final GlobalKey<NavigatorState> tutorialNavigatorKey = GlobalKey<NavigatorState>();

class BinarixApp extends StatefulWidget {
  const BinarixApp({super.key});

  @override
  State<BinarixApp> createState() => _BinarixAppState();
}

class _BinarixAppState extends State<BinarixApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Uygulama sonlandırılırken ses player'larını serbest bırak.
    if (state == AppLifecycleState.detached) {
      AudioService.instance.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingsCubit>(
          create: (_) => di.sl<SettingsCubit>(),
        ),
        BlocProvider<AchievementCubit>(
          create: (_) => di.sl<AchievementCubit>(),
        ),
        BlocProvider<AuthCubit>(
          create: (_) => di.sl<AuthCubit>()..initialize(),
        ),
        BlocProvider<TutorialBloc>(
          create: (_) => di.sl<TutorialBloc>()..add(const TutorialStarted()),
        ),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        buildWhen: (prev, curr) =>
            prev.themeMode != curr.themeMode || prev.locale != curr.locale,
        builder: (context, settings) {
          return MaterialApp(
            title: 'Binarix',
            debugShowCheckedModeBanner: false,
            navigatorKey: tutorialNavigatorKey,
            theme: AppCoreTheme.lightTheme(),
            darkTheme: AppCoreTheme.darkTheme(),
            themeMode: settings.themeMode,
            locale: settings.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('tr'),
              Locale('en'),
            ],
            initialRoute: AppRoutes.splash,
            onGenerateRoute: AppRoutes.onGenerateRoute,
            builder: (context, child) {
              // Status bar ikonları zemine göre okunur kalsın:
              // açık temada koyu ikon, koyu temada açık ikon.
              final isDark =
                  Theme.of(context).brightness == Brightness.dark;
              return BlocListener<TutorialBloc, TutorialState>(
                listenWhen: (prev, curr) =>
                    !prev.isVisible && curr.isVisible,
                listener: (context, state) {
                  tutorialNavigatorKey.currentState?.push(
                    AppRoutes.fadeRoute<void>(
                      const RouteSettings(),
                      (_) => const TutorialScreen(),
                    ),
                  );
                },
                child: AnnotatedRegion<SystemUiOverlayStyle>(
                  value: (isDark
                          ? SystemUiOverlayStyle.light
                          : SystemUiOverlayStyle.dark)
                      .copyWith(statusBarColor: Colors.transparent),
                  child: SoftBubbleBackground(child: child!),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
