import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';
import 'package:binarix/core/services/daily_puzzle_service.dart';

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
import 'package:binarix/features/settings/presentation/cubit/settings_cubit.dart';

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
  // Synchronous ilk değer — ilk frame'de yanlış render + hızlı-tap race'i önler
  bool _isDailyCompleted  = di.sl<DailyPuzzleService>().isCompletedToday;
  // Double-tap koruması: save+navigate async sırasında ikinci taba engel
  bool _isDailyNavigating = false;

  @override
  void initState() {
    super.initState();
    _refreshMenuState();
  }

  Future<void> _refreshMenuState() async {
    final prefs      = di.sl<SharedPreferences>();
    final hasSession = prefs.containsKey('binarix_session');
    final daily      = di.sl<DailyPuzzleService>();
    if (mounted) {
      final cubit = context.read<AchievementCubit>();
      setState(() {
        _hasSavedSession  = hasSession;
        _isDailyCompleted = daily.isCompletedToday;
        // Seçili zorluk kilitliyse Easy'e geri dön (yeni kullanıcı durumu)
        if (!cubit.isDifficultyUnlocked(_difficulty)) {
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

  void _onDifficultyChanged(TakuzuDifficulty d) {
    final cubit = context.read<AchievementCubit>();
    if (!cubit.isDifficultyUnlocked(d)) {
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

  Future<void> _showEnterIdDialog(BuildContext context) async {
    final args = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => const _EnterIdDialog(),
    );
    if (!context.mounted || args == null) return;
    Navigator.pushNamed(context, AppRoutes.game, arguments: args);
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
              const SizedBox(height: Spacing.md),
              _DailyPuzzleCard(
                isCompleted: _isDailyCompleted,
                onPlay:      _startDailyPuzzle,
              ).animate().fadeIn(delay: 80.ms, duration: 400.ms),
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
              BlocBuilder<AchievementCubit, AchievementState>(
                builder: (context, _) {
                  final cubit = context.read<AchievementCubit>();
                  final locked = TakuzuDifficulty.values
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
          isPlus
              ? AppLocalizations.of(context)!.constrainedBinaryPuzzle
              : 'Binary Puzzle',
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

class _StreakBanner extends StatelessWidget {
  const _StreakBanner();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AchievementCubit, AchievementState>(
      builder: (context, _) {
        final info = context.read<AchievementCubit>().streakInfo;
        if (info.streak == 0) return const SizedBox.shrink();

        final cs             = Theme.of(context).colorScheme;
        final isActive       = info.playedToday;
        final colorBlindMode = context.read<SettingsCubit>().state.colorBlindMode;

        final color = isActive
            ? (colorBlindMode ? const Color(0xFFE69F00) : Colors.orange)
            : cs.onSurfaceVariant.withValues(alpha: 0.5);

        return Padding(
          padding: const EdgeInsets.only(bottom: Spacing.sm),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isActive ? Icons.local_fire_department : Icons.local_fire_department_outlined,
                color: color,
                size: colorBlindMode ? 22 : 18,
              ),
              const SizedBox(width: 4),
              Text(
                AppLocalizations.of(context)!.streakDays(info.streak),
                style: AppTextStyles.labelSmall.copyWith(
                  color:      color,
                  fontWeight: isActive ? FontWeight.w800 : FontWeight.w700,
                  fontSize:   colorBlindMode ? 13 : null,
                  decoration: isActive && colorBlindMode ? TextDecoration.underline : null,
                  decorationColor: color,
                ),
              ),
              if (colorBlindMode && isActive) ...[
                const SizedBox(width: 4),
                Icon(Icons.check_circle_rounded, size: 14, color: color),
              ],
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
      label: Text(
        AppLocalizations.of(context)!.continueGame,
        style: const TextStyle(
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

// ── Günlük Bulmaca Kartı ─────────────────────────────────────────────────────

class _DailyPuzzleCard extends StatelessWidget {
  final bool isCompleted;
  final VoidCallback onPlay;

  const _DailyPuzzleCard({
    required this.isCompleted,
    required this.onPlay,
  });

  String _todayLabel(String languageCode) {
    final now = DateTime.now();
    const monthsTr = [
      '', 'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz',
      'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara',
    ];
    const monthsEn = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final months = languageCode == 'tr' ? monthsTr : monthsEn;
    return '${now.day} ${months[now.month]} ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n         = AppLocalizations.of(context)!;
    final languageCode = Localizations.localeOf(context).languageCode;

    // Tamamlandıysa yeşil tonları, değilse turuncu tonları
    final Color cardColor  = isCompleted
        ? const Color(0xFF2E7D32)
        : const Color(0xFFE65100);
    final Color accentColor = isCompleted
        ? const Color(0xFF43A047)
        : const Color(0xFFFF6D00);

    return GestureDetector(
      onTap: isCompleted ? null : onPlay,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.sm + 4,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end:   Alignment.bottomRight,
            colors: [cardColor, accentColor],
          ),
          borderRadius: BorderRadius.circular(Spacing.radiusLg),
          boxShadow: [
            BoxShadow(
              color:      cardColor.withValues(alpha: 0.35),
              blurRadius: 16,
              offset:     const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            // Sol: ikon
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color:        Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isCompleted
                    ? Icons.check_circle_rounded
                    : Icons.calendar_today_rounded,
                color: Colors.white,
                size:  24,
              ),
            ),
            const SizedBox(width: Spacing.md),
            // Orta: başlık + tarih
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.dailyPuzzle,
                    style: AppTextStyles.labelLarge.copyWith(
                      color:      Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize:   14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isCompleted
                        ? l10n.dailyPuzzleCompletedToday
                        : _todayLabel(languageCode),
                    style: AppTextStyles.labelSmall.copyWith(
                      color:   Colors.white.withValues(alpha: 0.85),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            // Sağ: buton veya tamamlandı rozeti
            if (!isCompleted)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.sm + 2,
                  vertical:   6,
                ),
                decoration: BoxDecoration(
                  color:        Colors.white.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.5),
                    width: 1,
                  ),
                ),
                child: Text(
                  l10n.dailyPuzzlePlay,
                  style: AppTextStyles.labelSmall.copyWith(
                    color:      Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize:   12,
                  ),
                ),
              )
            else
              Icon(
                Icons.verified_rounded,
                color: Colors.white.withValues(alpha: 0.85),
                size:  22,
              ),
          ],
        ),
      ),
    );
  }
}

class _EnterIdDialog extends StatefulWidget {
  const _EnterIdDialog();

  @override
  State<_EnterIdDialog> createState() => _EnterIdDialogState();
}

class _EnterIdDialogState extends State<_EnterIdDialog> {
  final _controller = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.enterPuzzleId),
      content: TextField(
        controller: _controller,
        textCapitalization: TextCapitalization.characters,
        decoration: InputDecoration(
          hintText: 'BX-6-H-C-2CRPQ7KS',
          errorText: _errorText,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          child: Text(l10n.play),
          onPressed: () {
            final params = PuzzleIdService().decode(_controller.text);
            if (params == null) {
              setState(() => _errorText = l10n.puzzleIdInvalid);
              return;
            }
            Navigator.pop(context, {
              'gridSize':   params.gridSize,
              'difficulty': params.difficulty.name,
              'seed':       params.seed,
              'gameMode':   params.gameMode.name,
            });
          },
        ),
      ],
    );
  }
}
