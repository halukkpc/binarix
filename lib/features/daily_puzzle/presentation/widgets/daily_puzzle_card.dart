import 'package:flutter/material.dart';

import 'package:binarix/generated/l10n/app_localizations.dart';
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/widgets/atoms/pressable_scale.dart';

class _IdCard extends StatelessWidget {
  final Color surfaceColor;
  final Color badgeColor;
  final Color titleColor;
  final Color subtitleColor;
  final Color pillColor;
  final String title;
  final String subtitle;
  final String playLabel;
  final VoidCallback onTap;
  final EdgeInsets cardPadding;
  final BorderRadius cardRadius;

  const _IdCard({
    required this.surfaceColor,
    required this.badgeColor,
    required this.titleColor,
    required this.subtitleColor,
    required this.pillColor,
    required this.title,
    required this.subtitle,
    required this.playLabel,
    required this.onTap,
    required this.cardPadding,
    required this.cardRadius,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: () {
        HapticService.instance.selectionClick();
        onTap();
      },
      child: Container(
        padding: cardPadding,
        decoration: BoxDecoration(
          color:        surfaceColor,
          borderRadius: cardRadius,
          boxShadow:    Spacing.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color:     badgeColor,
                shape:     BoxShape.circle,
                boxShadow: Spacing.chipShadow,
              ),
              child: const Icon(Icons.key_rounded, color: Color(0xFFFFB800), size: 20),
            ),
            const SizedBox(width: Spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelSmall.copyWith(
                      fontSize:   12,
                      fontWeight: FontWeight.w600,
                      color:      subtitleColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Spacing.sm),
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color:        pillColor,
                borderRadius: Spacing.brPill,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 4),
                  Text(
                    playLabel,
                    style: AppTextStyles.buttonLabel.copyWith(
                      color:    Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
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
  final int          level;
  final String       levelLabel;
  final double       levelProgress;
  final VoidCallback onPlay;
  final VoidCallback onOpenWithId;
  final VoidCallback? onResumeId;

  const DailyPuzzleCard({
    super.key,
    required this.streakCount,
    required this.todayCompleted,
    this.inProgress   = false,
    this.idCardResume = false,
    required this.level,
    required this.levelLabel,
    required this.levelProgress,
    required this.onPlay,
    required this.onOpenWithId,
    this.onResumeId,
  });

  /// Ardışık seviyeler arasında HER ZAMAN büyük bir ton (hue) farkı garanti
  /// eden sabit adım — "altın açı" (botanikte yaprak dizilişinde kullanılan
  /// teknik, ~137.5°). math.Random(level) ile aksine, komşu seviyelerin şans
  /// eseri benzer renge denk gelmesini engeller; her atlama göze çarpar.
  static const double _goldenAngle = 137.50776;

  /// Seviye numarasından, o seviyeye sabitlenmiş bir renk üretir. Aynı seviye
  /// her zaman aynı rengi verir (titremez); kullanıcı seviye atladıkça hep
  /// belirgin şekilde farklı bir renk görür. Doygunluk/parlaklık sabit tutulur.
  static Color levelColor(int level, {required bool isDark}) {
    final hue = (level * _goldenAngle) % 360.0;
    return HSLColor.fromAHSL(
      1.0,
      hue,
      isDark ? 0.55 : 0.68,
      isDark ? 0.62 : 0.52,
    ).toColor();
  }

  /// [levelColor]'ın açık tonu — ilerleme çubuğunun gradyanının başlangıcı.
  /// Aynı tondan (hue) gelir, sadece parlaklığı yükseltilir; böylece çubuk
  /// soldan sağa açıktan koyuya akar. Diğer ekranlardaki seviye çubukları da
  /// (örn. kazanma ekranı) aynı renk mantığını paylaşmak için bunu kullanır.
  static Color levelColorLight(int level, {required bool isDark}) {
    final hue = (level * _goldenAngle) % 360.0;
    return HSLColor.fromAHSL(
      1.0,
      hue,
      isDark ? 0.45 : 0.55,
      isDark ? 0.82 : 0.86,
    ).toColor();
  }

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
    final accentColor  = isDark ? ColorTokens.accentDk : ColorTokens.accent;
    // Seviye çubuğunun dolgu rengi seviyeye göre değişir (rastgele dağılır).
    final levelBarColor      = levelColor(level, isDark: isDark);
    final levelBarColorLight = levelColorLight(level, isDark: isDark);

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
                        const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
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
        // ── ID kartı — günlük kartla aynı yapı ──────────────────────────────
        _IdCard(
          surfaceColor:  surfaceColor,
          badgeColor:    isDark ? ColorTokens.surfaceDk : ColorTokens.surface,
          titleColor:    titleColor,
          subtitleColor: mutedColor,
          pillColor:     isDark ? ColorTokens.primaryDk : ColorTokens.primary,
          title:         idCardResume ? l10n.continueGame : l10n.dailyPuzzleOpenWithId,
          subtitle:      idCardResume ? l10n.dailyPuzzleIdResumeSubtitle : l10n.dailyPuzzleOpenWithIdSubtitle,
          playLabel:     l10n.play,
          onTap:         idCardResume ? (onResumeId ?? onOpenWithId) : onOpenWithId,
          cardPadding:   cardPadding,
          cardRadius:    cardRadius,
        ),
        const SizedBox(height: Spacing.sm),
        // ── Seviye ilerleme çizgisi — ID kartının altında ───────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: Spacing.brPill,
                child: Container(
                  height: 6,
                  width:  double.infinity,
                  color:  isDark ? ColorTokens.outlineDk : ColorTokens.outline,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final progress  = levelProgress.clamp(0.0, 1.0);
                      final fullWidth = constraints.maxWidth;
                      // Gradyan tüm çizgi genişliğine sabit; ilerleme yalnızca
                      // ne kadarının görüneceğini kırpar (OverflowBox + SizedBox).
                      // Böylece az ilerlemede saf açık renk, seviye tamamlanmaya
                      // yaklaşırken gerçek koyu renk görünür — kademeli kararma
                      // hissi doğru verilir; çubuğun kendi genişliği değişmez.
                      return ClipRect(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: SizedBox(
                            width: fullWidth * progress,
                            child: OverflowBox(
                              alignment: Alignment.centerLeft,
                              minWidth: fullWidth,
                              maxWidth: fullWidth,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [levelBarColorLight, levelBarColor],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                levelLabel,
                style: AppTextStyles.bodySmall.copyWith(color: mutedColor, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
