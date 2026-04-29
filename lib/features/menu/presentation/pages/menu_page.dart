import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/app/routes.dart';
import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/services/puzzle_id_service.dart';
import 'package:binarix/features/achievements/presentation/cubit/achievement_cubit.dart';
import 'package:binarix/features/achievements/presentation/cubit/achievement_state.dart';
import 'package:binarix/core/constants/app_constants.dart';
import 'package:binarix/core/extensions/difficulty_extensions.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';

const _kLockedSizes = <int>{};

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
  bool _dailyCompleted  = false;

  /// Bugünün günlük bulmaca SP anahtarı.
  static String _dailyKey() {
    final now = DateTime.now();
    return 'daily_completed_${now.year}-${now.month}-${now.day}';
  }

  /// Bugün için seed = 2024-01-01'den geçen gün sayısı.
  static int _dailySeed() {
    final epoch = DateTime(2024, 1, 1);
    return DateTime.now().difference(epoch).inDays;
  }

  /// Haftanın gününe göre zorluk (1=Pzt … 7=Paz).
  static TakuzuDifficulty _dailyDifficulty() {
    return switch (DateTime.now().weekday) {
      1 => TakuzuDifficulty.easy,    // Pazartesi
      2 => TakuzuDifficulty.medium,  // Salı
      3 => TakuzuDifficulty.hard,    // Çarşamba
      4 => TakuzuDifficulty.medium,  // Perşembe
      5 => TakuzuDifficulty.hard,    // Cuma
      6 => TakuzuDifficulty.expert,  // Cumartesi
      _ => TakuzuDifficulty.medium,  // Pazar
    };
  }

  @override
  void initState() {
    super.initState();
    _refreshMenuState();
  }

  Future<void> _refreshMenuState() async {
    final prefs      = di.sl<SharedPreferences>();
    final hasSession = prefs.containsKey('binarix_session');
    final dailyDone  = prefs.getBool(_dailyKey()) ?? false;
    if (mounted) {
      setState(() {
        _hasSavedSession = hasSession;
        _dailyCompleted  = dailyDone;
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

  Future<void> _startDailyPuzzle() async {
    await Navigator.pushNamed(
      context,
      AppRoutes.game,
      arguments: {
        'gridSize':   8,
        'difficulty': _dailyDifficulty().name,
        'seed':       _dailySeed(),
        'gameMode':   GameMode.classic.name,
        'isDaily':    true,
      },
    );
    // Oyundan döndükten sonra state'i yenile (tamamlandıysa prefs zaten güncellendi)
    if (mounted) _refreshMenuState();
  }

  void _onGameModeChanged(GameMode mode) {
    setState(() {
      _gameMode = mode;
    });
  }

  void _onGridSizeChanged(int size) {
    if (_kLockedSizes.contains(size)) {
      return;
    }
    setState(() {
      _gridSize = size;
    });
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

  void _showEnterIdDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    String? errorText;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text(l10n.enterPuzzleId),
          content: TextField(
            controller: controller,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              hintText: 'BX-6-H-C-2CRPQ7KS',
              errorText: errorText,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            TextButton(
              child: Text(l10n.play),
              onPressed: () {
                final params = PuzzleIdService().decode(controller.text);
                if (params == null) {
                  setModalState(() => errorText = l10n.puzzleIdInvalid);
                  return;
                }
                final args = {
                  'gridSize':   params.gridSize,
                  'difficulty': params.difficulty.name,
                  'seed':       params.seed,
                  'gameMode':   params.gameMode.name,
                };
                Navigator.pop(ctx);
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (context.mounted) {
                    Navigator.pushNamed(context, AppRoutes.game, arguments: args);
                  }
                });
              },
            ),
          ],
        ),
      ),
    ).then((_) => controller.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isPlus = _gameMode == GameMode.plus;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.lg,
            vertical: Spacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _StreakBanner()
                  .animate()
                  .fadeIn(duration: 400.ms),
              _HeaderSection(isPlus: isPlus)
                  .animate()
                  .fadeIn(duration: 500.ms)
                  .slideY(begin: 0.15, end: 0, curve: Curves.easeOut),
              const SizedBox(height: Spacing.lg),
              _GameModeTab(
                selected: _gameMode,
                onChanged: _onGameModeChanged,
              ).animate().fadeIn(delay: 100.ms, duration: 400.ms),
              const SizedBox(height: Spacing.lg),
              Text(
                l10n.gridSize.toUpperCase(),
                style: AppTextStyles.labelSmall.copyWith(
                  letterSpacing: 1.0,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Spacing.sm),
              _GridSizeChips(
                selected: _gridSize,
                onChanged: _onGridSizeChanged,
              ).animate().fadeIn(delay: 150.ms, duration: 400.ms),
              const SizedBox(height: Spacing.lg),
              Text(
                l10n.difficulty.toUpperCase(),
                style: AppTextStyles.labelSmall.copyWith(
                  letterSpacing: 1.0,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Spacing.sm),
              _DifficultyChips(
                selected: _difficulty,
                gridSize: _gridSize,
                gameMode: _gameMode,
                l10n: l10n,
                onChanged: (d) => setState(() => _difficulty = d),
              ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
              const SizedBox(height: Spacing.lg),
              _PlayButton(onPressed: _startGame)
                  .animate()
                  .fadeIn(delay: 270.ms, duration: 400.ms),
              if (_hasSavedSession) ...[
                const SizedBox(height: Spacing.sm),
                _ContinueButton(onPressed: _continueGame)
                    .animate()
                    .fadeIn(delay: 300.ms, duration: 400.ms),
              ],
              const SizedBox(height: Spacing.sm),
              TextButton.icon(
                icon: const Icon(Icons.key_outlined, size: 16),
                label: Text(l10n.enterPuzzleId),
                onPressed: () => _showEnterIdDialog(context),
              ).animate().fadeIn(delay: 320.ms, duration: 400.ms),
              const SizedBox(height: Spacing.xs),
              _DailyPuzzleButton(
                completed: _dailyCompleted,
                onPressed: _startDailyPuzzle,
              ).animate().fadeIn(delay: 350.ms, duration: 400.ms),
              const SizedBox(height: Spacing.md),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  final bool isPlus;
  const _HeaderSection({required this.isPlus});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          isPlus ? 'Binarix+' : 'Binarix',
          textAlign: TextAlign.center,
          style: AppTextStyles.headlineMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: ColorTokens.primary,
          ),
        ),
        const SizedBox(height: Spacing.xs),
        Text(
          isPlus ? 'Kısıtlı Binary Puzzle' : 'Binary Puzzle',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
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
              label: 'Binarix+',
              isSelected: selected == GameMode.plus,
              onTap: () => onChanged(GameMode.plus),
              hasPlus: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool hasPlus;
  final VoidCallback onTap;

  const _TabItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.hasPlus = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textColor = isSelected ? cs.onPrimary : cs.onSurfaceVariant;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? ColorTokens.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(Spacing.radiusMd),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (hasPlus) ...[
              Icon(Icons.add_circle_outline_rounded, size: 15, color: textColor),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: AppTextStyles.labelLarge.copyWith(
                color: textColor,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridSizeChips extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;

  const _GridSizeChips({
    required this.selected,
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
                isLocked: _kLockedSizes.contains(size),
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
                isLocked: _kLockedSizes.contains(size),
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
  final int gridSize;
  final GameMode gameMode;
  final AppLocalizations l10n;
  final ValueChanged<TakuzuDifficulty> onChanged;

  const _DifficultyChips({
    required this.selected,
    required this.gridSize,
    required this.gameMode,
    required this.l10n,
    required this.onChanged,
  });

  List<TakuzuDifficulty> get _available {
    return TakuzuDifficulty.values;
  }

  @override
  Widget build(BuildContext context) {
    final difficulties = _available.toList();
    final firstRow = difficulties.take(2).toList();   // Başlangıç, Orta
    final secondRow = difficulties.skip(2).toList(); // Zor, Uzman
    
    return Column(
      children: [
        Row(
          children: firstRow.map((d) => Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _PillChip(
                label: d.localizedLabel(l10n),
                isActive: d == selected,
                isLocked: false,
                padding: const EdgeInsets.symmetric(vertical: 12),
                onTap: () => onChanged(d),
              ),
            ),
          )).toList(),
        ),
        const SizedBox(height: Spacing.sm),
        Row(
          children: secondRow.map((d) => Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _PillChip(
                label: d.localizedLabel(l10n),
                isActive: d == selected,
                isLocked: false,
                padding: const EdgeInsets.symmetric(vertical: 12),
                onTap: () => onChanged(d),
              ),
            ),
          )).toList(),
        ),
      ],
    );
  }
}

class _PillChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final bool isLocked;
  final EdgeInsets? padding;
  final VoidCallback onTap;

  const _PillChip({
    required this.label,
    required this.isActive,
    required this.isLocked,
    this.padding,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bgColor   = isActive ? ColorTokens.primary : cs.surfaceContainerHighest;
    final textColor = isActive ? ColorTokens.onPrimary : cs.onSurface;

    return Opacity(
      opacity: isLocked ? 0.55 : 1.0,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(Spacing.radiusMd),
            boxShadow: isActive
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
                Icon(Icons.lock_rounded, size: 13, color: textColor),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: AppTextStyles.labelLarge.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DailyPuzzleButton extends StatelessWidget {
  final bool         completed;
  final VoidCallback onPressed;

  const _DailyPuzzleButton({
    required this.completed,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final cs    = Theme.of(context).colorScheme;
    final label = completed ? 'Günlük Bulmaca ✓' : 'Günlük Bulmaca';
    final color = completed
        ? cs.onSurfaceVariant.withValues(alpha: 0.5)
        : ColorTokens.primary;

    return TextButton.icon(
      icon: Icon(
        completed ? Icons.check_circle_outline : Icons.calendar_today_outlined,
        size:  16,
        color: color,
      ),
      label: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
      onPressed: completed ? null : onPressed,
    );
  }
}

class _StreakBanner extends StatelessWidget {
  const _StreakBanner();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AchievementCubit, AchievementState>(
      builder: (context, _) {
        final info = context.read<AchievementCubit>().streakInfo;
        if (info.streak == 0) return const SizedBox.shrink();

        final cs       = Theme.of(context).colorScheme;
        final isActive = info.playedToday;
        final color    = isActive ? Colors.orange : cs.onSurfaceVariant.withValues(alpha: 0.5);

        return Padding(
          padding: const EdgeInsets.only(bottom: Spacing.sm),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isActive ? Icons.local_fire_department : Icons.local_fire_department_outlined,
                color: color,
                size: 18,
              ),
              const SizedBox(width: 4),
              Text(
                '${info.streak} günlük seri${isActive ? '' : ' — bugün oyna!'}',
                style: AppTextStyles.labelSmall.copyWith(
                  color:      color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ContinueButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _ContinueButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.play_circle_outline_rounded, size: 20),
      label: const Text(
        'Devam Et',
        style: TextStyle(
          fontFamily:  'Nunito',
          fontSize:    16,
          fontWeight:  FontWeight.w700,
        ),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: cs.primary,
        side: BorderSide(color: cs.primary.withValues(alpha: 0.6), width: 1.5),
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Spacing.radiusLg),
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
        boxShadow: [
          BoxShadow(
            color: ColorTokens.primary.withValues(alpha: 0.35),
            blurRadius: 20,
            spreadRadius: 2,
            offset: Offset.zero,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Spacing.radiusLg),
        child: Material(
          color: ColorTokens.primary,
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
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
    );
  }
}
