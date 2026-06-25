import 'dart:math';

import 'package:flutter/material.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/features/achievements/domain/entities/achievement.dart';
import 'package:binarix/features/achievements/presentation/achievement_presentation.dart';

/// Başarım kazanıldığında ekranın ÜSTÜNDE gösterilen banner.
///
/// [MaterialBanner] kullanır — Scaffold'un üst kısmına, AppBar'ın altına
/// dokar (standart [SnackBar]'ın aksine alttan değil üstten çıkar).
abstract final class AchievementToast {
  static final Random _rng = Random();

  /// Her banner'a rastgele ama pastel (düşük doygunluk, yüksek parlaklık)
  /// bir ton atar — cırtlak/canlı renklerden kaçınmak için doygunluk ve
  /// parlaklık aralığı sıkı tutulur. Koyu temada metin okunabilirliği için
  /// aynı ton daha düşük parlaklıkla, hâlâ pastel/mat bir görünümle üretilir.
  static Color _randomPastel({required bool isDark}) {
    final hue = _rng.nextDouble() * 360.0;
    return HSLColor.fromAHSL(
      1.0,
      hue,
      0.45,
      isDark ? 0.28 : 0.88,
    ).toColor();
  }

  static void show(BuildContext context, Achievement achievement) {
    final l10n      = AppLocalizations.of(context)!;
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final messenger = ScaffoldMessenger.of(context);

    final onSurface = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final primary   = isDark ? ColorTokens.primaryDk   : ColorTokens.primary;
    final bannerBg  = _randomPastel(isDark: isDark);

    messenger.clearMaterialBanners();
    messenger.showMaterialBanner(
      MaterialBanner(
        backgroundColor: bannerBg,
        elevation: 6,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
        leadingPadding: const EdgeInsets.only(right: Spacing.sm),
        leading: _ToastIcon(achievementId: achievement.id, isDark: isDark),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '🏆 ${l10n.achievementUnlocked}',
              style: AppTextStyles.eyebrow.copyWith(color: primary, fontSize: 11),
            ),
            const SizedBox(height: 2),
            Text(
              achievementTitle(l10n, achievement),
              style: AppTextStyles.titleSmall.copyWith(
                fontWeight: FontWeight.w800,
                color:      onSurface,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon:  Icon(Icons.close_rounded, size: 18, color: onSurface.withValues(alpha: 0.5)),
            onPressed: messenger.hideCurrentMaterialBanner,
          ),
        ],
      ),
    );

    Future.delayed(const Duration(seconds: 3), () {
      messenger.hideCurrentMaterialBanner();
    });
  }
}

class _ToastIcon extends StatelessWidget {
  final int  achievementId;
  final bool isDark;

  const _ToastIcon({required this.achievementId, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final primary = isDark ? ColorTokens.primaryDk : ColorTokens.primary;

    return Container(
      width: 40, height: 40,
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(achievementIcon(achievementId), size: 20, color: primary),
    );
  }
}
