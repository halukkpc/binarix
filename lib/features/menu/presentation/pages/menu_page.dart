import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/app/routes.dart';
import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/services/daily_puzzle_service.dart';
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/services/notification_service.dart';
import 'package:binarix/core/services/player_level_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:binarix/core/services/puzzle_id_service.dart';
import 'package:binarix/core/extensions/difficulty_extensions.dart';

import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/widgets/atoms/chunky_button.dart';
import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/daily_puzzle/presentation/widgets/daily_puzzle_card.dart';
import 'package:binarix/features/game/domain/entities/game_session.dart';
import 'package:binarix/features/game/domain/entities/session_slot.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';
import 'package:binarix/features/tutorial/tutorial_bloc.dart';
import 'package:binarix/features/tutorial/tutorial_event.dart';
import 'package:binarix/features/tutorial/tutorial_kind.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  TakuzuDifficulty _difficulty = TakuzuDifficulty.medium;
  GameMode _gameMode = GameMode.classic;
  bool _hasSavedSession      = false;
  bool _savedSessionIsFromId = false;
  GameSession? _savedSession;
  // Synchronous ilk değer — ilk frame'de yanlış render + hızlı-tap race'i önler
  bool _isDailyCompleted   = di.sl<DailyPuzzleService>().isCompletedToday;
  bool _isDailyInProgress  = di.sl<DailyPuzzleService>().hasActiveDailySession;
  int  _dailyStreak        = di.sl<DailyPuzzleService>().currentStreak;
  // Double-tap koruması: save+navigate async sırasında ikinci taba engel
  bool _isDailyNavigating = false;
  final _puzzleIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refreshMenuState();
  }

  @override
  void dispose() {
    _puzzleIdController.dispose();
    super.dispose();
  }

  Future<void> _refreshMenuState() async {
    // Oyun sayfasından dönüşte dispose() içindeki unawaited saveSession'ın
    // SharedPreferences'a yazmasına fırsat tanı (platform channel gecikmesi).
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final repo  = di.sl<GameRepository>();
    final daily = di.sl<DailyPuzzleService>();

    // 3 slotu bağımsız yükle
    final diffSession  = await repo.loadSavedSession(slot: SessionSlot.difficulty);
    final dailySession = await repo.loadSavedSession(slot: SessionSlot.daily);
    final idSession    = await repo.loadSavedSession(slot: SessionSlot.id);

    if (mounted) {
      setState(() {
        _hasSavedSession      = diffSession != null;
        _savedSession         = diffSession;
        _isDailyInProgress    = dailySession != null;
        _savedSessionIsFromId = idSession != null;
        _isDailyCompleted     = daily.isCompletedToday;
        _dailyStreak          = daily.currentStreak;
      });
      _refreshReminderContent(daily);
    }
  }

  /// Hatırlatma bildirimi açıksa, kullanıcı uygulamayı her açtığında
  /// (menüye her dönüşte) metnini güncel duruma göre yeniler: streak
  /// kırılmışsa "bozuldu ama yeniden başla" mesajı, aktif bir streak varsa
  /// güncel gün sayısı, hiçbiri yoksa genel hatırlatma metni gösterilir.
  void _refreshReminderContent(DailyPuzzleService daily) {
    final notifications = di.sl<NotificationService>();
    if (!notifications.isReminderEnabled) return;
    final l10n = AppLocalizations.of(context)!;
    final body = daily.isStreakBroken
        ? l10n.dailyReminderNotificationBodyBroken
        : daily.currentStreak > 0
            ? l10n.dailyReminderNotificationBodyStreak(daily.currentStreak)
            : l10n.dailyReminderNotificationBody;
    unawaited(notifications.refreshReminderContent(
      title: l10n.dailyReminderNotificationTitle,
      body:  body,
    ));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Oyun sayfasından dönerken durumu yenile
    _refreshMenuState();
  }

  void _continueGame({SessionSlot slot = SessionSlot.difficulty}) {
    Navigator.pushNamed(
      context,
      AppRoutes.game,
      arguments: {
        'resume':    true,
        'resumeSlot': slot.name,
        'isDaily':   slot == SessionSlot.daily,
        'isFromId':  slot == SessionSlot.id,
      },
    ).then((_) => _refreshMenuState());
  }

  void _onGameModeChanged(GameMode mode) {
    setState(() {
      _gameMode = mode;
    });
    // Binarix+ ilk defa seçildiğinde eğiticiyi aç — TutorialBloc, `tutorial_plus_seen`
    // tercihini kontrol ettiğinden bu sonraki seçimlerde tekrar açılmaz.
    if (mode == GameMode.plus) {
      context.read<TutorialBloc>().add(const TutorialStarted(kind: TutorialKind.plus));
    }
  }

  // 14×14 motor tarafında destekleniyor ama şimdilik menüde sunulmuyor.
  static int _gridSizeFor(TakuzuDifficulty d) => switch (d) {
        TakuzuDifficulty.easy   => 6,
        TakuzuDifficulty.medium => 8,
        TakuzuDifficulty.hard   => 10,
        TakuzuDifficulty.expert => 12,
      };

  void _startGameWithGridAndDifficulty(int gridSize, TakuzuDifficulty difficulty) {
    setState(() {
      _difficulty = difficulty;
    });
    final hasDifficultySession = _hasSavedSession;
    _guardedNavigate(
      () => Navigator.pushNamed(
        context,
        AppRoutes.game,
        arguments: {
          'gridSize':   gridSize,
          'difficulty': difficulty.name,
          'gameMode':   _gameMode.name,
        },
      ).then((_) => _refreshMenuState()),
      sessionActive: hasDifficultySession,
    );
  }

  /// Belirtilen [sessionActive] koşulu doğruysa uyarı göster, onaylanırsa [action]'ı çalıştır.
  /// Her senaryo yalnızca kendi session tipini kontrol etmeli.
  Future<void> _guardedNavigate(VoidCallback action, {required bool sessionActive}) async {
    if (!sessionActive) {
      action();
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.discardSavedGameTitle),
        content: Text(l10n.discardSavedGameMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.newGame),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) action();
  }

  /// Günlük bulmaca: tamamlanmadıysa başlat, tamamlandıysa takvimi aç.
  void _onDailyTap() {
    if (_isDailyCompleted) {
      _openDailyCalendar();
    } else if (_isDailyInProgress) {
      _continueGame(slot: SessionSlot.daily);
    } else {
      // Günlük session yok — direkt başlat, diğer tiplerdeki session uyarı vermemeli
      _startDailyPuzzle();
    }
  }

  Future<void> _startDailyPuzzle() async {
    if (_isDailyCompleted || _isDailyNavigating) return;
    _isDailyNavigating = true;

    final daily = di.sl<DailyPuzzleService>();
    final seed  = daily.todaySeed;

    // Seed'i BEKLEYEREK kaydet: routes.dart'taki resume path bu değeri okur.
    // await olmadan navigation race'e girer ve hasActiveDailySession false döner.
    await daily.saveActiveDailySession(seed);

    if (!mounted) {
      _isDailyNavigating = false;
      return;
    }

    await Navigator.pushNamed(
      context,
      AppRoutes.game,
      arguments: {
        'gridSize':   6,
        'difficulty': TakuzuDifficulty.medium.name,
        'gameMode':   GameMode.classic.name,
        'seed':       seed,
        'isDaily':    true,
      },
    );

    _isDailyNavigating = false;
    _refreshMenuState();
  }

  void _openDailyCalendar() {
    Navigator.pushNamed(context, AppRoutes.dailyPuzzleCalendar)
        .then((_) => _refreshMenuState());
  }

  Future<void> _showPuzzleIdDialog() async {
    final l10n = AppLocalizations.of(context)!;
    _puzzleIdController.clear();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.enterPuzzleId),
        content: TextField(
          controller: _puzzleIdController,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(hintText: l10n.enterPuzzleIdHint),
          onSubmitted: (_) => Navigator.pop(dialogCtx, true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: Text(l10n.goToPuzzle),
          ),
        ],
      ),
    );

    if (submitted == true && mounted) {
      _guardedNavigate(_submitPuzzleId, sessionActive: _savedSessionIsFromId);
    }
  }

  void _submitPuzzleId() {
    final l10n = AppLocalizations.of(context)!;
    final params = PuzzleIdService().decode(_puzzleIdController.text);
    if (params == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(l10n.puzzleIdInvalid),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ));
      return;
    }
    Navigator.pushNamed(context, AppRoutes.game, arguments: {
      'gridSize':   params.gridSize,
      'difficulty': params.difficulty.name,
      'seed':       params.seed,
      'gameMode':   params.gameMode.name,
      'isFromId':   true,
    }).then((_) => _refreshMenuState());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: viewport.maxHeight),
              child: IntrinsicHeight(
                child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: Spacing.md),
              // Üst çizgi — oyun kurulumu bölümünün başlangıcı
              Container(
                height: 1.2,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              const SizedBox(height: Spacing.lg),
              Text(
                l10n.menuSetupTitle,
                style: AppTextStyles.cardTitle.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ).animate().fadeIn(delay: 50.ms, duration: 400.ms),
              const SizedBox(height: Spacing.md),
              _GameModeTab(
                selected: _gameMode,
                onChanged: _onGameModeChanged,
              ).animate().fadeIn(delay: 100.ms, duration: 400.ms),
              const SizedBox(height: Spacing.lg),
              Text(
                l10n.difficulty.toUpperCase(),
                style: AppTextStyles.eyebrow.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Spacing.sm),
              _DifficultyGrid(
                selected:        _difficulty,
                savedGridSize: (_hasSavedSession && _savedSession?.gameMode == _gameMode)
                    ? _savedSession?.gridSize
                    : null,
                l10n:            l10n,
                onStartGame:     _startGameWithGridAndDifficulty,
                onContinue:      _continueGame,
              ).animate().fadeIn(delay: 150.ms, duration: 400.ms),
              const SizedBox(height: Spacing.lg),
              // Alt çizgi — Oyna ile Günlük Bulmaca grubu arasının ortasında
              Container(
                height: 1.2,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              const SizedBox(height: Spacing.lg),
              Builder(
                builder: (context) {
                  final totalSolved = di.sl<SharedPreferences>().getInt('ach_total_solved') ?? 0;
                  final levelInfo   = PlayerLevelService.levelFor(totalSolved);
                  final l = AppLocalizations.of(context)!;
                  return DailyPuzzleCard(
                    streakCount:    _dailyStreak,
                    todayCompleted: _isDailyCompleted,
                    inProgress:     _isDailyInProgress,
                    idCardResume:   _savedSessionIsFromId,
                    level:          levelInfo.level,
                    levelLabel:     '${l.profileLevel} ${levelInfo.level} · ${levelInfo.name}',
                    levelProgress:  levelInfo.progressFor(totalSolved),
                    onPlay:         _onDailyTap,
                    onOpenWithId:   _showPuzzleIdDialog,
                    onResumeId:     () => _continueGame(slot: SessionSlot.id),
                  )
                      .animate()
                      .fadeIn(delay: 320.ms, duration: 400.ms)
                      // Menü açılışında bir kez oynayan parıltı süpürmesi —
                      // Günlük Bulmaca kartına dikkat çeker. Tek seferlik;
                      // sürekli tekrar dikkat çekiciyken rahatsız ediciye döner.
                      // Tam opak beyaz şart: kartın açık şeftali zemininde
                      // yarı saydam beyaz süpürme gözle seçilemiyor.
                      .shimmer(
                        delay:    800.ms,
                        duration: 1500.ms,
                        color:    Colors.white,
                        size:     2,
                      );
                },
              ),
              const SizedBox(height: Spacing.lg),
            ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GameModeTab extends StatelessWidget {
  final GameMode selected;
  final ValueChanged<GameMode> onChanged;

  const _GameModeTab({
    required this.selected,
    required this.onChanged,
  });

  static const double _height  = 56;
  static const double _padding = 6;

  @override
  Widget build(BuildContext context) {
    final isDark     = Theme.of(context).brightness == Brightness.dark;
    final classicSel = selected == GameMode.classic;

    // Track zemin rengi
    final trackColor = isDark ? ColorTokens.surfaceSunkenDk : ColorTokens.surfaceSunken;
    // Kayan mor kapsül rengi
    final indicatorColor = isDark ? ColorTokens.primaryDk : ColorTokens.primary;
    // Metin renkleri
    final selTextColor   = isDark ? ColorTokens.onPrimaryDk  : ColorTokens.onPrimary;
    final unselTextColor = isDark ? ColorTokens.onSurfaceDk  : ColorTokens.onSurface;

    return GestureDetector(
      // Track'in herhangi bir yerine tıklayınca ilgili yarıyı seç
      onTapUp: (details) {
        // Render box üzerinden x pozisyonu yarı genişlikten küçükse sol, değilse sağ
        final box = context.findRenderObject() as RenderBox?;
        if (box == null) return;
        final local = box.globalToLocal(details.globalPosition);
        final newMode = local.dx < box.size.width / 2
            ? GameMode.classic
            : GameMode.plus;
        if (newMode != selected) {
          HapticService.instance.selectionClick();
          onChanged(newMode);
        }
      },
      child: Container(
        height: _height,
        decoration: BoxDecoration(
          color: trackColor,
          borderRadius: Spacing.brPill,
        ),
        child: Stack(
          children: [
            // — Kayan mor kapsül (Stack'in altında, metinlerin arkasında) —
            AnimatedAlign(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              alignment: classicSel ? Alignment.centerLeft : Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: 0.5,
                child: Padding(
                  padding: const EdgeInsets.all(_padding),
                  child: Container(
                    decoration: BoxDecoration(
                      color: indicatorColor,
                      borderRadius: Spacing.brPill,
                    ),
                  ),
                ),
              ),
            ),
            // — Metin etiketi Row (kapsülün üstünde, z-order olarak önde) —
            Row(
              children: [
                Expanded(
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      style: AppTextStyles.buttonLabel.copyWith(
                        color:      classicSel ? selTextColor : unselTextColor,
                        fontWeight: classicSel ? FontWeight.w800 : FontWeight.w600,
                      ),
                      child: const Text('Binarix'),
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      style: AppTextStyles.buttonLabel.copyWith(
                        color:      classicSel ? unselTextColor : selTextColor,
                        fontWeight: classicSel ? FontWeight.w600 : FontWeight.w800,
                      ),
                      child: const Text('Binarix+'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


/// Izgara boyutu seçimi — 2×2 düzende 6×6 / 8×8 / 10×10 / 12×12 butonları.
///
/// Her butona basıldığında zorluk seçimi için bir dropdown menü açılır.
/// [savedGridSize] verildiğinde o boyutun butonu "Devam Et" olarak
/// gösterilir ve [onContinue]'yu tetikler.
class _DifficultyGrid extends StatelessWidget {
  final TakuzuDifficulty selected;
  final int? savedGridSize;
  final AppLocalizations l10n;
  final void Function(int gridSize, TakuzuDifficulty difficulty) onStartGame;
  final VoidCallback onContinue;

  const _DifficultyGrid({
    required this.selected,
    required this.savedGridSize,
    required this.l10n,
    required this.onStartGame,
    required this.onContinue,
  });

  void _showDifficultyMenu(BuildContext context, int gridSize) {
    final renderBox = context.findRenderObject() as RenderBox;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    final lastIndex = TakuzuDifficulty.values.length - 1;

    showGeneralDialog<TakuzuDifficulty>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withValues(alpha: 0.35),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (ctx, anim1, anim2) {
        return Stack(
          children: [
            // Fullscreen GestureDetector to catch taps outside the menu
            Positioned.fill(
              child: GestureDetector(
                onTap: () => Navigator.of(ctx).pop(),
                behavior: HitTestBehavior.opaque,
                child: const SizedBox.shrink(),
              ),
            ),
            Positioned(
              left: offset.dx,
              top: offset.dy + size.height + 8,
              child: Material(
                color: Colors.transparent,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(lastIndex + 1, (i) {
                    final diff = TakuzuDifficulty.values[i];
                    final itemBg = switch (diff) {
                      TakuzuDifficulty.easy   => ColorTokens.difficultyEasy,
                      TakuzuDifficulty.medium => ColorTokens.difficultyMedium,
                      TakuzuDifficulty.hard   => ColorTokens.difficultyHard,
                      TakuzuDifficulty.expert => ColorTokens.difficultyExpert,
                    };
                    const itemText = Colors.black;

                    return Padding(
                      padding: EdgeInsets.only(bottom: i == lastIndex ? 0 : 6),
                      child: Material(
                        color: itemBg,
                        borderRadius: BorderRadius.circular(10),
                        clipBehavior: Clip.antiAlias,
                        elevation: 4,
                        shadowColor: Colors.black.withValues(alpha: 0.18),
                        child: InkWell(
                          onTap: () => Navigator.of(ctx).pop(diff),
                          child: Container(
                            width: size.width,
                            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                            alignment: Alignment.center,
                            child: Text(
                              diff.localizedLabel(l10n),
                              textAlign: TextAlign.center,
                              style: AppTextStyles.labelLarge.copyWith(fontSize: 18, color: itemText),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ],
        );
      },
      transitionBuilder: (ctx, anim, secAnim, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOut);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, -0.02), end: Offset.zero).animate(curved),
            child: child,
          ),
        );
      },
    ).then((selectedDifficulty) {
      if (selectedDifficulty != null) onStartGame(gridSize, selectedDifficulty);
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget card(TakuzuDifficulty d) {
      final gridSize = _MenuPageState._gridSizeFor(d);
      final isResume = gridSize == savedGridSize;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(4),
                child: Builder(
                builder: (btnContext) {
                  final isDarkBtn = Theme.of(btnContext).brightness == Brightness.dark;
                  return ChunkyButton(
                    label:   isResume ? l10n.continueGame : '$gridSize×$gridSize',
                    icon:    isResume ? Icons.play_arrow_rounded : Icons.grid_view_rounded,
                    variant: isResume ? ChunkyButtonVariant.primary : ChunkyButtonVariant.soft,
                    height:  72,
                    trailing: isResume
                        ? null
                        : Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: isDarkBtn ? ColorTokens.onSurfaceDk : ColorTokens.onSurface,
                          ),
                    onTap:   isResume
                        ? onContinue
                        : () => _showDifficultyMenu(btnContext, gridSize),
                  );
                },
              ),
        ),
      );
    }

    return Column(
      children: [
        Row(children: [card(TakuzuDifficulty.easy), card(TakuzuDifficulty.medium)]),
        const SizedBox(height: Spacing.sm),
        Row(children: [card(TakuzuDifficulty.hard), card(TakuzuDifficulty.expert)]),
      ],
    );
  }
}
