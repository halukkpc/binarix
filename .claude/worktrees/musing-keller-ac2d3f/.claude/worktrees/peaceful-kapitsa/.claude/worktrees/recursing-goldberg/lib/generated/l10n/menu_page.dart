import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/app/routes.dart';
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


  void _onNavTap(int index) {
    switch (index) {
      case 0:
        Navigator.pushNamed(context, AppRoutes.statistics);
      case 1:
        Navigator.pushNamed(context, AppRoutes.achievements);
      case 3:
        break;
      case 4:
        Navigator.pushNamed(context, AppRoutes.settings);
    }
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
        'gridSize': _gridSize,
        'difficulty': _difficulty.name,
        'gameMode': _gameMode.name,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isPlus = _gameMode == GameMode.plus;

    return Scaffold(
      backgroundColor: ColorTokens.background,
      bottomNavigationBar: _HomeBottomNav(
        selectedIndex: 1,
        onTap: _onNavTap,
        l10n: l10n,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.lg,
            vertical: Spacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                  color: ColorTokens.onSurfaceVariant,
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
                  color: ColorTokens.onSurfaceVariant,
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
            color: ColorTokens.onSurfaceVariant,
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
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFE8EAED),
        borderRadius: BorderRadius.circular(Spacing.radiusMd),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 4,
            offset: Offset(0, 1),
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
    final textColor = isSelected ? Colors.white : ColorTokens.onSurfaceVariant;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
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
    return Wrap(
      spacing: 8,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: _available.map((d) {
        return SizedBox(
          width: (MediaQuery.of(context).size.width - 48) / 2,
          height: 48,
          child: _PillChip(
            label: d.localizedLabel(l10n),
            isActive: d == selected,
            isLocked: false,
            padding: const EdgeInsets.symmetric(vertical: 12),
            onTap: () => onChanged(d),
          ),
        );
      }).toList(),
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
    final bgColor = isActive ? ColorTokens.primary : ColorTokens.surface;
    final textColor = isActive ? ColorTokens.onPrimary : ColorTokens.onSurface;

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
                      color: ColorTokens.primary.withValues(alpha: 0.40),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [
                    const BoxShadow(
                      color: Color(0x0F000000),
                      blurRadius: 4,
                      offset: Offset(0, 2),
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
            offset: const Offset(0, 6),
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

class _HomeBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final AppLocalizations l10n;

  const _HomeBottomNav({
    required this.selectedIndex,
    required this.onTap,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      _NavItem(icon: Icons.leaderboard_outlined, activeIcon: Icons.leaderboard, label: l10n.statistics),
      _NavItem(icon: Icons.emoji_events_outlined, activeIcon: Icons.emoji_events_rounded, label: l10n.achievements),
      _NavItem(icon: Icons.extension_outlined, activeIcon: Icons.extension, label: l10n.appTitle, isLarge: true),
      const _NavItem(icon: Icons.menu_book_outlined, activeIcon: Icons.menu_book, label: 'Rehber'),
      _NavItem(icon: Icons.settings_outlined, activeIcon: Icons.settings_rounded, label: l10n.settings),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: ColorTokens.surface,
        border: Border(
          top: BorderSide(color: ColorTokens.outline),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: List.generate(items.length, (i) {
            final isSelected = (i == 2 && selectedIndex == 1) || (i != 2 && i == (selectedIndex > 1 ? selectedIndex + 1 : selectedIndex));
            final color = isSelected
                ? (items[i].isLarge ? ColorTokens.primary : ColorTokens.primary)
                : ColorTokens.onSurfaceVariant;

            return Expanded(
              child: GestureDetector(
                onTap: () => onTap(i),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Opacity(
                        opacity: isSelected ? 1.0 : 0.60,
                        child: Icon(
                          isSelected ? items[i].activeIcon : items[i].icon,
                          color: color,
                          size: items[i].isLarge ? 32 : 24,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        items[i].label,
                        style: AppTextStyles.labelSmall.copyWith(
                          fontSize: 10,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isLarge;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.isLarge = false,
  });
}