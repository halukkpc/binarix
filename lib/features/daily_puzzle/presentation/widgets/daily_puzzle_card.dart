import 'package:flutter/material.dart';

import 'package:binarix/generated/l10n/app_localizations.dart';
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/widgets/atoms/pressable_scale.dart';

class _IdCard extends StatefulWidget {
  final Color surfaceColor;
  final Color labelColor;
  final String label;
  final VoidCallback onTap;
  final EdgeInsets cardPadding;
  final BorderRadius cardRadius;

  const _IdCard({
    required this.surfaceColor,
    required this.labelColor,
    required this.label,
    required this.onTap,
    required this.cardPadding,
    required this.cardRadius,
  });

  @override
  State<_IdCard> createState() => _IdCardState();
}

class _IdCardState extends State<_IdCard> {
  static const double _edgeDepth = 4;
  bool _pressed = false;

  void _setPressed(bool v) => setState(() => _pressed = v);

  @override
  Widget build(BuildContext context) {
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final edgeColor = isDark ? ColorTokens.outlineDk : ColorTokens.outline;

    return GestureDetector(
      onTapDown:  (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) {
        _setPressed(false);
        HapticService.instance.selectionClick();
        widget.onTap();
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 44 + Spacing.sm * 2 + _edgeDepth),
        decoration: BoxDecoration(
          color:        edgeColor,
          borderRadius: widget.cardRadius,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          curve: Curves.easeOut,
          margin: EdgeInsets.only(bottom: _pressed ? 0 : _edgeDepth),
          padding: widget.cardPadding,
          constraints: const BoxConstraints(minHeight: 44 + Spacing.sm * 2),
          decoration: BoxDecoration(
            color:        widget.surfaceColor,
            borderRadius: widget.cardRadius,
          ),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.key_rounded, color: const Color(0xFFFFB800), size: 22),
                const SizedBox(width: Spacing.sm),
                Text(
                  widget.label,
                  style: AppTextStyles.buttonLabel.copyWith(color: widget.labelColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ana ekrandaki Günlük Bulmaca durum kartı.
class DailyPuzzleCard extends StatelessWidget {
  final int          streakCount;
  final bool         todayCompleted;
  final bool         inProgress;
  final bool         idCardResume;
  final VoidCallback onPlay;
  final VoidCallback onOpenWithId;
  final VoidCallback? onResumeId;

  const DailyPuzzleCard({
    super.key,
    required this.streakCount,
    required this.todayCompleted,
    this.inProgress   = false,
    this.idCardResume = false,
    required this.onPlay,
    required this.onOpenWithId,
    this.onResumeId,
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
    final String subtitle = todayCompleted
        ? l10n.dailyPuzzleComeBackTomorrow
        : streakCount > 0
            ? l10n.dailyPuzzleKeepStreak
            : l10n.dailyPuzzleStartStreak;

    final surfaceColor = isDark ? ColorTokens.primaryLightDk : ColorTokens.primaryLight;
    final labelColor   = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final accentColor  = isDark ? ColorTokens.accentDk : ColorTokens.accent;

    // Ortak dış kabuk değerleri — her iki kartın şekli bu sabitlerle eşitlenir.
    // Yükseklik: günlük kart içeriğe göre esner (sabit height yok); ID kartı
    // aynı padding ile otomatik eşitlenir.
    const cardPadding = EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm);
    const cardRadius  = Spacing.brXl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Günlük Bulmaca kartı — içeriğe göre boyutlanır ──────────────────
        Container(
          padding: cardPadding,
          decoration: BoxDecoration(
            color:        cardColor,
            borderRadius: cardRadius,
            boxShadow:    Spacing.cardShadow,
          ),
          child: Row(
            children: [
              // Ateş + streak rozeti
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color:     badgeColor,
                  shape:     BoxShape.circle,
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
              // Başlık + alt yazı — kalan alanı kullanır
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.dailyPuzzle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
              // Eylem — tamamlandıysa tik, değilse kompakt "Oyna" butonu
              if (todayCompleted)
                PressableScale(
                  onTap: onPlay,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color:     isDark ? ColorTokens.successColorDk : ColorTokens.successColor,
                      shape:     BoxShape.circle,
                      boxShadow: Spacing.chipShadow,
                    ),
                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 24),
                  ),
                )
              else
                // ChunkyButton yerine kompakt pill — ChunkyButton'ın geniş
                // yatay padding'i (Spacing.lg × 2) metni daraltıp kırıyordu.
                PressableScale(
                  onTap: onPlay,
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color:        accentColor,
                      borderRadius: Spacing.brPill,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          inProgress ? l10n.continueGame : l10n.play,
                          style: AppTextStyles.buttonLabel.copyWith(
                            color:      Colors.white,
                            fontSize:   14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: Spacing.sm),
        // ── ID kartı — aynı padding → günlük kartla eşit görsel ağırlık ────
        _IdCard(
          surfaceColor: surfaceColor,
          labelColor:   labelColor,
          label:        idCardResume ? l10n.continueGame : l10n.dailyPuzzleOpenWithId,
          onTap:        idCardResume ? (onResumeId ?? onOpenWithId) : onOpenWithId,
          cardPadding:  cardPadding,
          cardRadius:   cardRadius,
        ),
      ],
    );
  }
}
