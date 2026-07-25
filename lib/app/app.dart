import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/services/audio_service.dart';
import 'package:binarix/core/services/notification_service.dart';
import 'package:binarix/core/widgets/atoms/app_button.dart';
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

  /// Onboarding (tutorial) ilk kez kapandığında — kullanıcı bildirimi henüz
  /// kabul/red etmediyse — günlük hatırlatma izni için yumuşak bir diyalog
  /// gösterir. Tutorial ekranının kendi pop animasyonuyla çakışmaması için
  /// kısa bir gecikme bırakılır.
  Future<void> _maybeShowOnboardingReminderPrompt() async {
    final notifications = di.sl<NotificationService>();
    if (!notifications.shouldShowSoftPrompt) return;

    await Future<void>.delayed(const Duration(milliseconds: 500));
    final navContext = tutorialNavigatorKey.currentState?.context;
    if (navContext == null || !navContext.mounted) return;
    final l10n = AppLocalizations.of(navContext)!;

    final wantsReminder = await showDialog<bool>(
      context: navContext,
      builder: (_) => AlertDialog(
        title:   Text(l10n.dailyReminderDialogTitle),
        content: Text(l10n.dailyReminderDialogMessage),
        actions: [
          AppButton(
            label:    l10n.dailyReminderNotNow,
            onTap:    () => Navigator.pop(navContext, false),
            isActive: false,
          ),
          const SizedBox(width: 8),
          AppButton(
            label: l10n.dailyReminderYes,
            onTap: () => Navigator.pop(navContext, true),
          ),
        ],
      ),
    );

    if (wantsReminder == true) {
      final granted = await notifications.requestPermissionAndSchedule(
        title:  l10n.dailyReminderNotificationTitle,
        body:   l10n.dailyReminderNotificationBody,
        hour:   20,
        minute: 0,
      );
      if (!granted) await notifications.recordSoftDecline();
    } else if (wantsReminder == false) {
      await notifications.recordSoftDecline();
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
              Locale('de'),
              Locale('es'),
              Locale('ja'),
              Locale('pt'),
              Locale('fr'),
              Locale('ru'),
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
                    (!prev.isVisible && curr.isVisible) ||
                    (prev.isVisible &&
                        !curr.isVisible &&
                        !prev.hasSeenTutorial &&
                        curr.hasSeenTutorial),
                listener: (context, state) {
                  if (!state.isVisible && state.hasSeenTutorial) {
                    // Onboarding az önce ilk kez tamamlandı (bitirildi veya
                    // atlandı) — bildirim izni burada bir kez sorulur.
                    unawaited(_maybeShowOnboardingReminderPrompt());
                    return;
                  }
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
