import 'package:flutter/material.dart';

import 'package:binarix/generated/l10n/app_localizations.dart';
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/widgets/atoms/chunky_button.dart';
import 'package:binarix/core/widgets/atoms/pressable_scale.dart';

/// Ana ekrandaki Günlük Bulmaca durum kartı.
class DailyPuzzleCard extends StatelessWidget {
  final int          streakCount;
  final bool         todayCompleted;
  final VoidCallback onPlay;
  final VoidCallback onOpenWithId;

  const DailyPuzzleCard({
    super.key,
    required this.streakCount,
    required this.todayCompleted,
    required this.onPlay,
    required this.onOpenWithId,
  });

  @override
  Widget build(BuildContext context) {
    final l10n   = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardColor    = isDark ? ColorTokens.accentLightDk : ColorTokens.accentLight;
    final titleColor   = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final mutedColor   = isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;
    final badgeColor   = isDark ? ColorTokens.surfaceDk : ColorTokens.surface;
    final flameColor   = isDark ? ColorTokens.accentDk : ColorTokens.accent;
    final primaryColor = isDark ? ColorTokens.primaryDk : ColorTokens.primary;

    final String subtitle = todayCompleted
        ? l10n.dailyPuzzleComeBackTomorrow
        : streakCount > 0
            ? l10n.dailyPuzzleKeepStreak
            : l10n.dailyPuzzleStartStreak;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: Spacing.brXl,
            boxShadow: Spacing.cardShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: badgeColor,
                  shape: BoxShape.circle,
                  boxShadow: Spacing.chipShadow,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.local_fire_department_rounded, size: 18, color: flameColor),
                    Text(
                      '$streakCount',
                      style: AppTextStyles.labelSmall.copyWith(
                        fontWeight: FontWeight.w800,
                        color:      titleColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.dailyPuzzle,
                      style: AppTextStyles.labelLarge.copyWith(
                        fontSize:   15,
                        fontWeight: FontWeight.w700,
                        color:      titleColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines:  1,
                      overflow:  TextOverflow.ellipsis,
                      style: AppTextStyles.labelSmall.copyWith(
                        fontSize:   12,
                        fontWeight: FontWeight.w600,
                        color:      mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Spacing.sm),
              if (todayCompleted)
                PressableScale(
                  onTap: onPlay,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isDark ? ColorTokens.successColorDk : ColorTokens.successColor,
                      shape: BoxShape.circle,
                      boxShadow: Spacing.chipShadow,
                    ),
                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 24),
                  ),
                )
              else
                ChunkyButton(
                  label:     l10n.play,
                  icon:      Icons.play_arrow_rounded,
                  variant:   ChunkyButtonVariant.accent,
                  fullWidth: false,
                  height:    44,
                  onTap:     onPlay,
                ),
            ],
          ),
        ),
        const SizedBox(height: Spacing.sm),
        Center(
          child: TextButton.icon(
            onPressed: () {
              HapticService.instance.selectionClick();
              onOpenWithId();
            },
            icon: Icon(Icons.key_rounded, size: 18, color: primaryColor),
            label: Text(
              l10n.dailyPuzzleOpenWithId,
              style: AppTextStyles.labelLarge.copyWith(
                color:      primaryColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
