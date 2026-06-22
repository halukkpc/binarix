import 'package:flutter/material.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/core/constants/enums.dart';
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
  static void show(BuildContext context, Achievement achievement) {
    final l10n      = AppLocalizations.of(context)!;
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final messenger = ScaffoldMessenger.of(context);

    final onSurface = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final primary   = isDark ? ColorTokens.primaryDk   : ColorTokens.primary;
    final surface   = isDark ? ColorTokens.surfaceDk    : ColorTokens.surface;

    messenger.clearMaterialBanners();
    messenger.showMaterialBanner(
      MaterialBanner(
        backgroundColor: surface,
        elevation: 6,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
        leadingPadding: const EdgeInsets.only(right: Spacing.sm),
        leading: _ToastIcon(category: achievement.category, isDark: isDark),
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
  final AchievementCategory category;
  final bool isDark;

  const _ToastIcon({required this.category, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final primary = isDark ? ColorTokens.primaryDk : ColorTokens.primary;

    return Container(
      width: 40, height: 40,
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(achievementCategoryIcon(category), size: 20, color: primary),
    );
  }
}
