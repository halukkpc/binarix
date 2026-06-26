import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/core/constants/enums.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/widgets/binarix_scaffold.dart';
import 'package:binarix/features/achievements/domain/entities/achievement.dart';
import 'package:binarix/features/achievements/presentation/achievement_presentation.dart';
import 'package:binarix/features/achievements/presentation/cubit/achievement_cubit.dart';
import 'package:binarix/features/achievements/presentation/cubit/achievement_state.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_cubit.dart';

class AchievementsPage extends StatelessWidget {
  const AchievementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BinarixScaffold(
      title: l10n.achievements,
      body: const AchievementsBody(),
    );
  }
}

/// Başarım içeriği — kendi `Scaffold`u olmayan, başka bir sayfanın
/// (örn. [StatsAchievementsPage]) içine doğrudan gömülebilen sürüm.
class AchievementsBody extends StatelessWidget {
  const AchievementsBody({super.key});

  static const _categories = AchievementCategory.values;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _categories.length,
      child: BlocBuilder<AchievementCubit, AchievementState>(
        builder: (context, state) {
          final l10n = AppLocalizations.of(context)!;

          return Column(
            children: [
              TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: _categories
                    .map((cat) => Tab(text: _categoryLabel(cat, l10n)))
                    .toList(),
              ),
              Expanded(
                child: TabBarView(
                  children: _categories.map((cat) {
                    final items = state.achievements
                        .where((a) => a.category == cat)
                        .toList();
                    return _AchievementList(items: items);
                  }).toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _categoryLabel(AchievementCategory cat, AppLocalizations l10n) {
    return switch (cat) {
      AchievementCategory.basic       => l10n.achievementCategoryBasic,
      AchievementCategory.perfection  => l10n.achievementCategoryPerfection,
      AchievementCategory.speed       => l10n.achievementCategorySpeed,
      AchievementCategory.quantity    => l10n.achievementCategoryQuantity,
      AchievementCategory.binaryPlus  => l10n.achievementCategoryBinaryPlus,
      AchievementCategory.secret      => l10n.achievementCategorySecret,
    };
  }
}

// ── Liste ─────────────────────────────────────────────────────

class _AchievementList extends StatelessWidget {
  final List<Achievement> items;
  const _AchievementList({required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: Spacing.sm, horizontal: Spacing.md),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: Spacing.sm),
      itemBuilder: (ctx, i) => _AchievementTile(achievement: items[i]),
    );
  }
}

// ── Karo ──────────────────────────────────────────────────────

class _AchievementTile extends StatelessWidget {
  final Achievement achievement;
  const _AchievementTile({required this.achievement});

  @override
  Widget build(BuildContext context) {
    final isDark         = Theme.of(context).brightness == Brightness.dark;
    final l10n           = AppLocalizations.of(context)!;
    final locked         = !achievement.isUnlocked;
    final colorBlindMode = context.select((SettingsCubit c) => c.state.colorBlindMode);

    final title = achievementTitle(l10n, achievement);
    final desc  = achievementDesc(l10n, achievement);

    final onSurface  = isDark ? ColorTokens.onSurfaceDk  : ColorTokens.onSurface;
    final primary    = isDark ? ColorTokens.primaryDk     : ColorTokens.primary;
    final outline    = isDark ? ColorTokens.outlineDk     : ColorTokens.outline;
    final cardColor  = locked
        ? (isDark ? ColorTokens.surfaceSunkenDk : ColorTokens.surfaceSunken)
        : (isDark ? ColorTokens.accentLightDk   : ColorTokens.accentLight);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: Spacing.brLg,
        border: Border.all(
          color: locked
              ? outline.withValues(alpha: colorBlindMode ? 0.6 : 0.3)
              : primary.withValues(alpha: colorBlindMode ? 0.7 : 0.35),
          width: locked ? (colorBlindMode ? 1.0 : 0.5) : (colorBlindMode ? 2.0 : 1.0),
        ),
        boxShadow: locked ? null : Spacing.cardShadow,
      ),
      child: Row(
        children: [
          _LeadingIcon(
            isUnlocked:     !locked,
            achievementId:  achievement.id,
            colorBlindMode: colorBlindMode,
            isDark:         isDark,
          ),
          const SizedBox(width: Spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  locked && achievement.category == AchievementCategory.secret ? '? ? ?' : title,
                  style: AppTextStyles.labelLarge.copyWith(
                    fontWeight: FontWeight.w700,
                    color: locked
                        ? onSurface.withValues(alpha: colorBlindMode ? 0.55 : 0.4)
                        : onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  locked && achievement.category == AchievementCategory.secret ? '???' : desc,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: locked
                        ? onSurface.withValues(alpha: colorBlindMode ? 0.45 : 0.3)
                        : onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: Spacing.sm),
          locked
              ? Icon(Icons.lock_rounded,
                  size:  colorBlindMode ? 22 : 18,
                  color: onSurface.withValues(alpha: colorBlindMode ? 0.55 : 0.25))
              : Icon(Icons.check_circle_rounded,
                  size:  colorBlindMode ? 26 : 22,
                  color: primary),
        ],
      ),
    );
  }

}

class _LeadingIcon extends StatelessWidget {
  final bool isUnlocked;
  final int  achievementId;
  final bool colorBlindMode;
  final bool isDark;

  const _LeadingIcon({
    required this.isUnlocked,
    required this.achievementId,
    required this.colorBlindMode,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final onSurface = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final badgeBg   = isDark ? ColorTokens.surfaceDk   : ColorTokens.surface;

    final icon = achievementIcon(achievementId);

    // Açılmış her başarım, id'sine göre sabit ama birbirinden ayrışan
    // pastel bir renk alır — kilitli olanlar mevcut nötr/dim stilde kalır.
    final unlockedColor = achievementColor(achievementId, isDark: isDark);

    final size = colorBlindMode ? 48.0 : 40.0;

    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: isUnlocked
            ? unlockedColor
            : badgeBg.withValues(alpha: colorBlindMode ? 0.8 : 0.6),
        shape: BoxShape.circle,
        border: colorBlindMode ? Border.all(
          color: isUnlocked
              ? unlockedColor.withValues(alpha: 0.8)
              : onSurface.withValues(alpha: 0.2),
          width: 1.5,
        ) : null,
      ),
      child: Icon(
        icon,
        size:  colorBlindMode ? 24 : 20,
        color: isUnlocked
            ? (isDark ? Colors.white.withValues(alpha: 0.92) : onSurface.withValues(alpha: 0.85))
            : onSurface.withValues(alpha: colorBlindMode ? 0.4 : 0.25),
      ),
    );
  }
}
