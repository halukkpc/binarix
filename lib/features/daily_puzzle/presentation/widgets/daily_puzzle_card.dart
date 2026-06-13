import 'package:flutter/material.dart';

import 'package:binarix/generated/l10n/app_localizations.dart';
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';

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

  // Gradyan: apricot → orijinal kart tonu (gold)
  static const Color _gradientStart = Color(0xFFF5D4A8);
  static const Color _gradientEnd   = Color(0xFFE8A855);
  static const Color _textDark      = Color(0xFF3A2A14);
  // #6E5230, _gradientEnd üzerinde ~3.5:1 kontrast veriyordu (12px metin için
  // AA 4.5:1'in altında). Aynı sıcak tonda, biraz daha koyu bir varyant.
  static const Color _textMuted     = Color(0xFF5A4020);
  static const Color _flameColor    = Color(0xFFC9853A);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final String subtitle = todayCompleted
        ? l10n.dailyPuzzleComeBackTomorrow
        : streakCount > 0
            ? l10n.dailyPuzzleKeepStreak
            : l10n.dailyPuzzleStartStreak;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onTap: () {
            HapticService.instance.selectionClick();
            onPlay();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin:  Alignment.topLeft,
                end:    Alignment.bottomRight,
                colors: [_gradientStart, _gradientEnd],
              ),
              borderRadius: BorderRadius.circular(Spacing.radiusLg),
              boxShadow: [
                BoxShadow(
                  color: _gradientEnd.withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.local_fire_department_rounded, size: 18, color: _flameColor),
                      Text(
                        '$streakCount',
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize:   12,
                          fontWeight: FontWeight.w800,
                          color:      _textDark,
                          height:     1.1,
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
                          color:      _textDark,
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
                          color:      _textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: Spacing.sm),
                if (todayCompleted)
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: ColorTokens.successColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check_rounded, color: _textDark, size: 22),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: ColorTokens.primary,
                      borderRadius: BorderRadius.circular(Spacing.radiusMd),
                    ),
                    child: Text(
                      l10n.play,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize:   14,
                        fontWeight: FontWeight.w700,
                        color:      ColorTokens.onPrimary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Spacing.sm),
        Center(
          child: TextButton.icon(
            onPressed: () {
              HapticService.instance.selectionClick();
              onOpenWithId();
            },
            icon: const Icon(Icons.key_rounded, size: 18, color: ColorTokens.primaryDark),
            label: Text(
              l10n.dailyPuzzleOpenWithId,
              style: AppTextStyles.labelLarge.copyWith(
                color:      ColorTokens.primaryDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
