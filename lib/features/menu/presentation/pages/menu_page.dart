import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/app/routes.dart';
import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/services/daily_puzzle_service.dart';
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/services/puzzle_id_service.dart';
import 'package:binarix/features/achievements/presentation/cubit/achievement_cubit.dart';
import 'package:binarix/features/achievements/presentation/cubit/achievement_state.dart';
import 'package:binarix/core/constants/app_constants.dart';
import 'package:binarix/core/extensions/difficulty_extensions.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/widgets/atoms/app_button.dart';
import 'package:binarix/core/widgets/atoms/pressable_scale.dart';
import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/daily_puzzle/presentation/widgets/daily_puzzle_card.dart';
import 'package:binarix/features/game/domain/entities/game_session.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  int _gridSize = AppConstants.defaultGridSize;
  TakuzuDifficulty _difficulty = TakuzuDifficulty.medium;
  GameMode _gameMode = GameMode.classic;
  bool _hasSavedSession = false;
  GameSession? _savedSession;
  // Synchronous ilk değer — ilk frame'de yanlış render + hızlı-tap race'i önler
  bool _isDailyCompleted  = di.sl<DailyPuzzleService>().isCompletedToday;
  int  _dailyStreak       = di.sl<DailyPuzzleService>().currentStreak;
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
    final prefs      = di.sl<SharedPreferences>();
    final hasSession = prefs.containsKey('binarix_session');
    final daily      = di.sl<DailyPuzzleService>();
    final saved      = hasSession
        ? await di.sl<GameRepository>().loadSavedSession()
        : null;
    if (mounted) {
      final cubit = context.read<AchievementCubit>();
      setState(() {
        _hasSavedSession  = hasSession && saved != null;
        _savedSession     = saved;
        _isDailyCompleted = daily.isCompletedToday;
        _dailyStreak      = daily.currentStreak;
        // Seçili zorluk kilitliyse Easy'e geri dön (yeni kullanıcı durumu).
        // Binarix+ modunda kilit uygulanmaz.
        if (_gameMode == GameMode.classic &&
            !cubit.isDifficultyUnlocked(_difficulty)) {
          _difficulty = TakuzuDifficulty.easy;
        }
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Oyun sayfasından dönerken durumu yenile
    _refreshMenuState();
  }

  void _continueGame() {
    Navigator.pushNamed(
      context,
      AppRoutes.game,
      arguments: {'resume': true},
    ).then((_) => _refreshMenuState());
  }

  Future<void> _confirmNewGame() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title:   Text(l10n.newGame),
        content: Text(l10n.discardSavedGameMessage),
        actions: [
          AppButton(
            label:    l10n.cancel,
            onTap:    () => Navigator.pop(context, false),
            isActive: false,
          ),
          const SizedBox(width: 8),
          AppButton(
            label: l10n.newGame,
            onTap: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await di.sl<GameRepository>().clearSavedSession();
      if (!mounted) return;
      setState(() {
        _hasSavedSession = false;
        _savedSession    = null;
      });
      _startGame();
    }
  }

  void _onGameModeChanged(GameMode mode) {
    final cubit = context.read<AchievementCubit>();
    setState(() {
      _gameMode = mode;
      // Klasik moda dönüşte kilitli bir zorluk seçili kalmasın
      if (mode == GameMode.classic && !cubit.isDifficultyUnlocked(_difficulty)) {
        _difficulty = TakuzuDifficulty.easy;
      }
    });
  }

  void _onGridSizeChanged(int size) {
    final cubit = context.read<AchievementCubit>();
    if (!cubit.isGridSizeUnlocked(size)) {
      final l10n = AppLocalizations.of(context)!;
      final remaining = cubit.puzzlesUntilGridSizeUnlock(size);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(l10n.gridSizeLockedHint(remaining, size)),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ));
      return;
    }
    setState(() {
      _gridSize = size;
    });
  }

  void _onDifficultyChanged(TakuzuDifficulty d) {
    final cubit = context.read<AchievementCubit>();
    // Zorluk kilidi yalnızca klasik mod ilerlemesine bağlıdır;
    // Binarix+ modunda tüm zorluklar serbesttir.
    if (_gameMode == GameMode.classic && !cubit.isDifficultyUnlocked(d)) {
      final l10n = AppLocalizations.of(context)!;
      // d.index > 0 garantili: easy her zaman açık olduğundan buraya gelemez.
      // Ama savunma amaçlı guard ekliyoruz.
      if (d.index == 0) return;
      final prev = TakuzuDifficulty.values[d.index - 1];
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(l10n.difficultyLockedHint(prev.localizedLabel(l10n))),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ));
      return;
    }
    setState(() => _difficulty = d);
  }

  void _startGame() {
    Navigator.pushNamed(
      context,
      AppRoutes.game,
      arguments: {
        'gridSize':   _gridSize,
        'difficulty': _difficulty.name,
        'gameMode':   _gameMode.name,
      },
    ).then((_) => _refreshMenuState());
  }

  /// Günlük bulmaca: tamamlanmadıysa başlat, tamamlandıysa takvimi aç.
  void _onDailyTap() {
    if (_isDailyCompleted) {
      _openDailyCalendar();
    } else {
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
          AppButton(
            label: l10n.goToPuzzle,
            onTap: () => Navigator.pop(dialogCtx, true),
          ),
          const SizedBox(width: 8),
          AppButton(
            label:    l10n.cancel,
            onTap:    () => Navigator.pop(dialogCtx, false),
            isActive: false,
          ),
        ],
      ),
    );

    if (submitted == true && mounted) _submitPuzzleId();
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
    }).then((_) => _refreshMenuState());
  }

  String _savedSessionSubtitle(AppLocalizations l10n, GameSession session) {
    final size    = session.gridSize;
    final minutes = session.elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = session.elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$size×$size · ${session.difficulty.localizedLabel(l10n)} · $minutes:$seconds';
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
                style: AppTextStyles.titleMedium.copyWith(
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
                l10n.gridSize.toUpperCase(),
                style: AppTextStyles.labelSmall.copyWith(
                  fontSize:      12,
                  fontWeight:    FontWeight.w700,
                  letterSpacing: 1.0,
                  color:         Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Spacing.sm),
              BlocBuilder<AchievementCubit, AchievementState>(
                builder: (context, _) {
                  final cubit = context.read<AchievementCubit>();
                  final lockedSizes = AppConstants.availableGridSizes
                      .where((size) => !cubit.isGridSizeUnlocked(size))
                      .toSet();
                  return _GridSizeChips(
                    selected:    _gridSize,
                    lockedSizes: lockedSizes,
                    onChanged:   _onGridSizeChanged,
                  );
                },
              ).animate().fadeIn(delay: 150.ms, duration: 400.ms),
              const SizedBox(height: Spacing.lg),
              Text(
                l10n.difficulty.toUpperCase(),
                style: AppTextStyles.labelSmall.copyWith(
                  fontSize:      12,
                  fontWeight:    FontWeight.w700,
                  letterSpacing: 1.0,
                  color:         Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Spacing.sm),
              BlocBuilder<AchievementCubit, AchievementState>(
                builder: (context, _) {
                  final cubit = context.read<AchievementCubit>();
                  final locked = _gameMode == GameMode.plus
                      ? const <TakuzuDifficulty>{}
                      : TakuzuDifficulty.values
                          .where((d) => !cubit.isDifficultyUnlocked(d))
                          .toSet();
                  return _DifficultyChips(
                    selected: _difficulty,
                    lockedDifficulties: locked,
                    gridSize: _gridSize,
                    gameMode: _gameMode,
                    l10n: l10n,
                    onChanged: _onDifficultyChanged,
                  );
                },
              ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
              const SizedBox(height: Spacing.lg),
              if (_hasSavedSession && _savedSession != null) ...[
                _ResumeButton(
                  onPressed: _continueGame,
                  subtitle:  _savedSessionSubtitle(l10n, _savedSession!),
                ).animate().fadeIn(delay: 270.ms, duration: 400.ms),
                const SizedBox(height: Spacing.sm),
                _NewGameButton(onPressed: _confirmNewGame)
                    .animate()
                    .fadeIn(delay: 300.ms, duration: 400.ms),
              ] else
                FractionallySizedBox(
                  widthFactor: 0.75,
                  child: _PlayButton(onPressed: _startGame)
                      .animate()
                      .fadeIn(delay: 270.ms, duration: 400.ms),
                ),
              const SizedBox(height: 20),
              // Alt çizgi — Oyna ile Günlük Bulmaca grubu arasının ortasında
              Container(
                height: 1.2,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              const SizedBox(height: Spacing.sm),
              DailyPuzzleCard(
                streakCount:    _dailyStreak,
                todayCompleted: _isDailyCompleted,
                onPlay:         _onDailyTap,
                onOpenWithId:   _showPuzzleIdDialog,
              ).animate().fadeIn(delay: 320.ms, duration: 400.ms),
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

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(Spacing.radiusLg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _TabItem(
              label: 'Binarix',
              isSelected: selected == GameMode.classic,
              onTap: () => onChanged(GameMode.classic),
            ),
          ),
          Expanded(
            child: _TabItem(
              label: '✨ Binarix+',
              isSelected: selected == GameMode.plus,
              onTap: () => onChanged(GameMode.plus),
              onInfoTap: () => _showBinarixPlusInfo(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// Binarix+ modunun ek '=' / '×' bitişik hücre kurallarını açıklayan diyalog.
void _showBinarixPlusInfo(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(l10n.binarixPlusInfoTitle),
      content: Text(l10n.binarixPlusInfoBody),
      actions: [
        AppButton(
          label: l10n.gotIt,
          onTap: () => Navigator.pop(context),
        ),
      ],
    ),
  );
}

class _TabItem extends StatefulWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onInfoTap;

  const _TabItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.onInfoTap,
  });

  @override
  State<_TabItem> createState() => _TabItemState();
}

class _TabItemState extends State<_TabItem> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _scale = Tween<double>(begin: 1.0, end: 0.96).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _scaleDown() => _controller.animateTo(
        1.0,
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOut,
      );

  void _scaleUp() => _controller.animateTo(
        0.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
      );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // ColorTokens.primary (Cozy Blue) arka plan her iki temada da sabit kalır,
    // bu yüzden üzerindeki metin de cs.onPrimary (dark modda beyaz) değil
    // ColorTokens.onPrimary (koyu metin) olmalı — aksi halde dark modda
    // kontrast ~2.2:1'e düşer.
    final textColor = widget.isSelected ? ColorTokens.onPrimary : cs.onSurfaceVariant;

    return GestureDetector(
      onTapDown:   (_) => _scaleDown(),
      onTapUp:     (_) => _scaleUp(),
      onTapCancel: _scaleUp,
      onTap: () {
        HapticService.instance.selectionClick();
        widget.onTap();
      },
      behavior: HitTestBehavior.opaque,
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: widget.isSelected ? ColorTokens.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(Spacing.radiusMd),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.label,
                style: AppTextStyles.labelLarge.copyWith(
                  color: textColor,
                  fontWeight: widget.isSelected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
              if (widget.onInfoTap != null)
                GestureDetector(
                  onTap: () {
                    HapticService.instance.selectionClick();
                    widget.onInfoTap!();
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: textColor.withValues(alpha: 0.8),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GridSizeChips extends StatelessWidget {
  final int selected;
  final Set<int> lockedSizes;
  final ValueChanged<int> onChanged;

  const _GridSizeChips({
    required this.selected,
    required this.lockedSizes,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    const sizes = AppConstants.availableGridSizes;
    return Column(
      children: [
        Row(
          children: sizes.take(3).map((size) => Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _PillChip(
                label: '$size×$size',
                isActive: size == selected,
                isLocked: lockedSizes.contains(size),
                accentLocked: false,
                onTap: () => onChanged(size),
              ),
            ),
          )).toList(),
        ),
        const SizedBox(height: Spacing.sm),
        Row(
          children: sizes.skip(3).map((size) => Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _PillChip(
                label: '$size×$size',
                isActive: size == selected,
                isLocked: lockedSizes.contains(size),
                accentLocked: false,
                onTap: () => onChanged(size),
              ),
            ),
          )).toList(),
        ),
      ],
    );
  }
}

class _DifficultyChips extends StatelessWidget {
  final TakuzuDifficulty selected;
  final Set<TakuzuDifficulty> lockedDifficulties;
  final int gridSize;
  final GameMode gameMode;
  final AppLocalizations l10n;
  final ValueChanged<TakuzuDifficulty> onChanged;

  const _DifficultyChips({
    required this.selected,
    required this.lockedDifficulties,
    required this.gridSize,
    required this.gameMode,
    required this.l10n,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    const difficulties = TakuzuDifficulty.values;
    final firstRow  = difficulties.take(2).toList();
    final secondRow = difficulties.skip(2).toList();

    Widget chip(TakuzuDifficulty d) {
      final locked = lockedDifficulties.contains(d);
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: _PillChip(
            label: d.localizedLabel(l10n),
            isActive: d == selected,
            isLocked: locked,
            accentLocked: false,
            padding: const EdgeInsets.symmetric(vertical: 12),
            onTap: () => onChanged(d),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(children: firstRow.map(chip).toList()),
        const SizedBox(height: Spacing.sm),
        Row(children: secondRow.map(chip).toList()),
      ],
    );
  }
}

class _PillChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final bool isLocked;
  final bool accentLocked;
  final EdgeInsets? padding;
  final VoidCallback onTap;

  const _PillChip({
    required this.label,
    required this.isActive,
    required this.isLocked,
    this.accentLocked = true,
    this.padding,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bool useLockAccent = isLocked && accentLocked;
    // Kilitli çipler amber/apricot tonuyla "özel, kilidi aç" hissi verir.
    final Color bgColor = useLockAccent
        ? ColorTokens.error.withValues(alpha: 0.22)
        : isActive
            ? ColorTokens.primary
            : cs.surfaceContainerHighest;
    final Color textColor = useLockAccent
        ? Colors.brown.shade600
        : isActive
            ? ColorTokens.onPrimary
            : cs.onSurface;

    return PressableScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        width: double.infinity,
        alignment: Alignment.center,
        padding: padding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(Spacing.radiusMd),
          border: useLockAccent
              ? Border.all(color: Colors.amber.shade300, width: 1.2)
              : null,
          boxShadow: useLockAccent
              ? null
              : isActive
                  ? [
                      BoxShadow(
                        color: ColorTokens.primary.withValues(alpha: 0.30),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLocked) ...[
              Icon(Icons.lock_rounded, size: 20, color: textColor),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: AppTextStyles.labelLarge.copyWith(
                color: textColor,
                fontWeight: isLocked ? FontWeight.w600 : FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResumeButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String subtitle;
  const _ResumeButton({required this.onPressed, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Spacing.radiusLg),
        // _PlayButton ile aynı CTA vurgusu
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end:   Alignment.bottomCenter,
          colors: [ColorTokens.primary, ColorTokens.primaryDark],
        ),
        boxShadow: [
          BoxShadow(
            color: ColorTokens.primaryDark.withValues(alpha: 0.45),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Spacing.radiusLg),
        child: PressableScale(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.play_arrow_rounded, color: ColorTokens.onPrimary, size: 22),
                        const SizedBox(width: Spacing.sm),
                        Text(
                          AppLocalizations.of(context)!.continueGame,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: ColorTokens.onPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: ColorTokens.onPrimary.withValues(alpha: 0.75),
                      ),
                    ),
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

class _NewGameButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _NewGameButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return PressableScale(
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: cs.onSurface,
          minimumSize: const Size.fromHeight(48),
        ),
        child: Text(
          AppLocalizations.of(context)!.newGame,
          style: AppTextStyles.labelLarge.copyWith(
            color: cs.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _PlayButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Spacing.radiusLg),
        // Seçim çiplerinden ayrışması için gradyan + koyu tonlu güçlü gölge
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end:   Alignment.bottomCenter,
          colors: [ColorTokens.primary, ColorTokens.primaryDark],
        ),
        boxShadow: [
          BoxShadow(
            color: ColorTokens.primaryDark.withValues(alpha: 0.45),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Spacing.radiusLg),
        child: PressableScale(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 13),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.play_arrow_rounded, color: ColorTokens.onPrimary, size: 22),
                    const SizedBox(width: Spacing.sm),
                    Text(
                      AppLocalizations.of(context)!.play,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: ColorTokens.onPrimary,
                      ),
                    ),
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

