import 'package:flutter/material.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/core/services/player_level_service.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/widgets/atoms/level_icon.dart';

/// Seviye atlandığında ekranın ÜSTÜNDE gösterilen banner — büyük emoji +
/// seviye adı. [AchievementToast] ile aynı [MaterialBanner] yaklaşımı.
abstract final class LevelUpToast {
  static void show(BuildContext context, LevelInfo level) {
    final l10n      = AppLocalizations.of(context)!;
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final messenger = ScaffoldMessenger.of(context);

    final onSurface = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final accent    = isDark ? ColorTokens.accentDk    : ColorTokens.accent;
    final surface   = isDark ? ColorTokens.surfaceDk   : ColorTokens.surface;

    messenger.clearMaterialBanners();
    messenger.showMaterialBanner(
      MaterialBanner(
        backgroundColor: surface,
        elevation: 6,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
        leadingPadding: const EdgeInsets.only(right: Spacing.sm),
        // Diğer toast'lardan ("Başarım Kazanıldı") ayırt edilsin diye
        // sembol burada çok daha büyük — "iri simge" isteğinin karşılığı.
        leading: LevelIcon(level: level, size: 40),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.levelUpTitle,
              style: AppTextStyles.eyebrow.copyWith(color: accent, fontSize: 11),
            ),
            const SizedBox(height: 2),
            Text(
              '${l10n.profileLevel} ${level.level} — ${level.name}',
              style: AppTextStyles.titleSmall.copyWith(
                fontWeight: FontWeight.w800,
                color:      onSurface,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.close_rounded, size: 18, color: onSurface.withValues(alpha: 0.5)),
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
