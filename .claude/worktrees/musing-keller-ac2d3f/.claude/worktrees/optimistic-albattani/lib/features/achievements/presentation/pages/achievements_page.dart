import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/core/constants/enums.dart';
import 'package:binarix/core/services/player_rank_service.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/widgets/binarix_scaffold.dart';
import 'package:binarix/features/achievements/domain/entities/achievement.dart';
import 'package:binarix/features/achievements/presentation/cubit/achievement_cubit.dart';
import 'package:binarix/features/achievements/presentation/cubit/achievement_state.dart';

class AchievementsPage extends StatelessWidget {
  const AchievementsPage({super.key});

  static const _categories = AchievementCategory.values;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _categories.length,
      child: BlocBuilder<AchievementCubit, AchievementState>(
        builder: (context, state) {
          final l10n = AppLocalizations.of(context)!;

          return BinarixScaffold(
            title: l10n.achievements,
            bottom: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: _categories
                  .map((cat) => Tab(text: _categoryLabel(cat, l10n)))
                  .toList(),
            ),
            body: Column(
              children: [
                _RankBanner(
                  unlockedCount: state.unlockedCount,
                  total: state.achievements.length,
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
            ),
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

// ── Unvan Bandı ───────────────────────────────────────────────

class _RankBanner extends StatelessWidget {
  final int unlockedCount;
  final int total;
  const _RankBanner({required this.unlockedCount, required this.total});

  @override
  Widget build(BuildContext context) {
    final rank = PlayerRankService.rankFor(unlockedCount);
    final toNext = PlayerRankService.achievementsToNextRank(unlockedCount);
    final progress = total > 0 ? unlockedCount / total : 0.0;

    return Container(
      margin: const EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, 0),
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm + 2),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [ColorTokens.primary, ColorTokens.primaryDark],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(Spacing.radiusMd),
        boxShadow: [
          BoxShadow(
            color: ColorTokens.primary.withValues(alpha: 0.30),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.military_tech_rounded, color: ColorTokens.onPrimary, size: 28),
          const SizedBox(width: Spacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rank,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: ColorTokens.onPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: ColorTokens.onPrimary.withValues(alpha: 0.25),
                    valueColor: const AlwaysStoppedAnimation<Color>(ColorTokens.onPrimary),
                    minHeight: 5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  toNext > 0
                      ? '$unlockedCount / $total başarım · Sonraki unvan: $toNext başarım'
                      : '$unlockedCount / $total başarım · Maksimum unvan!',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: ColorTokens.onPrimary.withValues(alpha: 0.80),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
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
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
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
    final cs      = Theme.of(context).colorScheme;
    final l10n    = AppLocalizations.of(context)!;
    final locked  = !achievement.isUnlocked;

    final title = _resolveKey(l10n, achievement.titleKey);
    final desc  = _resolveKey(l10n, achievement.descKey);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: locked
            ? cs.surfaceContainerHighest.withValues(alpha: 0.4)
            : cs.primaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: locked
              ? cs.outlineVariant.withValues(alpha: 0.3)
              : cs.primary.withValues(alpha: 0.35),
          width: locked ? 0.5 : 1.0,
        ),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: _LeadingIcon(isUnlocked: !locked, category: achievement.category),
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            locked && achievement.category == AchievementCategory.secret
                ? '? ? ?'
                : title,
            style: TextStyle(
              fontSize:            15,
              fontWeight:          FontWeight.w700,
              color:               locked
                  ? cs.onSurface.withValues(alpha: 0.4)
                  : cs.onSurface,
              leadingDistribution: TextLeadingDistribution.even,
              height:              1.2,
            ),
          ),
        ),
        subtitle: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            locked && achievement.category == AchievementCategory.secret
                ? '???'
                : desc,
            style: TextStyle(
              fontSize:            13,
              color:               locked
                  ? cs.onSurface.withValues(alpha: 0.3)
                  : cs.onSurface.withValues(alpha: 0.7),
              leadingDistribution: TextLeadingDistribution.even,
              height:              1.3,
            ),
          ),
        ),
        trailing: locked
            ? Icon(Icons.lock_outline, size: 18,
                color: cs.onSurface.withValues(alpha: 0.25))
            : Icon(Icons.check_circle_rounded, size: 22, color: cs.primary),
      ),
    );
  }

  String _resolveKey(AppLocalizations l10n, String key) {
    // Generated l10n sınıfından reflection olmadan key → değer eşleme.
    // ARB dosyasındaki her anahtar için getter üretilir; map tablosu kullanıyoruz.
    final map = _buildMap(l10n);
    return map[key] ?? key;
  }

  Map<String, String> _buildMap(AppLocalizations l10n) => {
    'achievement_1_title':  l10n.achievement_1_title,
    'achievement_1_desc':   l10n.achievement_1_desc,
    'achievement_2_title':  l10n.achievement_2_title,
    'achievement_2_desc':   l10n.achievement_2_desc,
    'achievement_3_title':  l10n.achievement_3_title,
    'achievement_3_desc':   l10n.achievement_3_desc,
    'achievement_4_title':  l10n.achievement_4_title,
    'achievement_4_desc':   l10n.achievement_4_desc,
    'achievement_5_title':  l10n.achievement_5_title,
    'achievement_5_desc':   l10n.achievement_5_desc,
    'achievement_6_title':  l10n.achievement_6_title,
    'achievement_6_desc':   l10n.achievement_6_desc,
    'achievement_7_title':  l10n.achievement_7_title,
    'achievement_7_desc':   l10n.achievement_7_desc,
    'achievement_8_title':  l10n.achievement_8_title,
    'achievement_8_desc':   l10n.achievement_8_desc,
    'achievement_9_title':  l10n.achievement_9_title,
    'achievement_9_desc':   l10n.achievement_9_desc,
    'achievement_10_title': l10n.achievement_10_title,
    'achievement_10_desc':  l10n.achievement_10_desc,
    'achievement_11_title': l10n.achievement_11_title,
    'achievement_11_desc':  l10n.achievement_11_desc,
    'achievement_12_title': l10n.achievement_12_title,
    'achievement_12_desc':  l10n.achievement_12_desc,
    'achievement_13_title': l10n.achievement_13_title,
    'achievement_13_desc':  l10n.achievement_13_desc,
    'achievement_14_title': l10n.achievement_14_title,
    'achievement_14_desc':  l10n.achievement_14_desc,
    'achievement_15_title': l10n.achievement_15_title,
    'achievement_15_desc':  l10n.achievement_15_desc,
    'achievement_16_title': l10n.achievement_16_title,
    'achievement_16_desc':  l10n.achievement_16_desc,
    'achievement_17_title': l10n.achievement_17_title,
    'achievement_17_desc':  l10n.achievement_17_desc,
    'achievement_18_title': l10n.achievement_18_title,
    'achievement_18_desc':  l10n.achievement_18_desc,
    'achievement_19_title': l10n.achievement_19_title,
    'achievement_19_desc':  l10n.achievement_19_desc,
    'achievement_20_title': l10n.achievement_20_title,
    'achievement_20_desc':  l10n.achievement_20_desc,
    'achievement_21_title': l10n.achievement_21_title,
    'achievement_21_desc':  l10n.achievement_21_desc,
    'achievement_22_title': l10n.achievement_22_title,
    'achievement_22_desc':  l10n.achievement_22_desc,
    'achievement_23_title': l10n.achievement_23_title,
    'achievement_23_desc':  l10n.achievement_23_desc,
    'achievement_24_title': l10n.achievement_24_title,
    'achievement_24_desc':  l10n.achievement_24_desc,
    'achievement_25_title': l10n.achievement_25_title,
    'achievement_25_desc':  l10n.achievement_25_desc,
    'achievement_26_title': l10n.achievement_26_title,
    'achievement_26_desc':  l10n.achievement_26_desc,
    'achievement_27_title': l10n.achievement_27_title,
    'achievement_27_desc':  l10n.achievement_27_desc,
    'achievement_28_title': l10n.achievement_28_title,
    'achievement_28_desc':  l10n.achievement_28_desc,
    'achievement_29_title': l10n.achievement_29_title,
    'achievement_29_desc':  l10n.achievement_29_desc,
    'achievement_30_title': l10n.achievement_30_title,
    'achievement_30_desc':  l10n.achievement_30_desc,
    'achievement_31_title': l10n.achievement_31_title,
    'achievement_31_desc':  l10n.achievement_31_desc,
    'achievement_32_title': l10n.achievement_32_title,
    'achievement_32_desc':  l10n.achievement_32_desc,
    'achievement_33_title': l10n.achievement_33_title,
    'achievement_33_desc':  l10n.achievement_33_desc,
    'achievement_34_title': l10n.achievement_34_title,
    'achievement_34_desc':  l10n.achievement_34_desc,
    'achievement_35_title': l10n.achievement_35_title,
    'achievement_35_desc':  l10n.achievement_35_desc,
    'achievement_36_title': l10n.achievement_36_title,
    'achievement_36_desc':  l10n.achievement_36_desc,
    'achievement_37_title': l10n.achievement_37_title,
    'achievement_37_desc':  l10n.achievement_37_desc,
    'achievement_38_title': l10n.achievement_38_title,
    'achievement_38_desc':  l10n.achievement_38_desc,
    'achievement_39_title': l10n.achievement_39_title,
    'achievement_39_desc':  l10n.achievement_39_desc,
    'achievement_40_title': l10n.achievement_40_title,
    'achievement_40_desc':  l10n.achievement_40_desc,
    'achievement_41_title': l10n.achievement_41_title,
    'achievement_41_desc':  l10n.achievement_41_desc,
    'achievement_42_title': l10n.achievement_42_title,
    'achievement_42_desc':  l10n.achievement_42_desc,
    'achievement_43_title': l10n.achievement_43_title,
    'achievement_43_desc':  l10n.achievement_43_desc,
    'achievement_44_title': l10n.achievement_44_title,
    'achievement_44_desc':  l10n.achievement_44_desc,
    'achievement_45_title': l10n.achievement_45_title,
    'achievement_45_desc':  l10n.achievement_45_desc,
    'achievement_46_title': l10n.achievement_46_title,
    'achievement_46_desc':  l10n.achievement_46_desc,
    'achievement_47_title': l10n.achievement_47_title,
    'achievement_47_desc':  l10n.achievement_47_desc,
    'achievement_48_title': l10n.achievement_48_title,
    'achievement_48_desc':  l10n.achievement_48_desc,
    'achievement_49_title': l10n.achievement_49_title,
    'achievement_49_desc':  l10n.achievement_49_desc,
    'achievement_50_title': l10n.achievement_50_title,
    'achievement_50_desc':  l10n.achievement_50_desc,
    'achievement_51_title': l10n.achievement_51_title,
    'achievement_51_desc':  l10n.achievement_51_desc,
    'achievement_52_title': l10n.achievement_52_title,
    'achievement_52_desc':  l10n.achievement_52_desc,
    'achievement_53_title': l10n.achievement_53_title,
    'achievement_53_desc':  l10n.achievement_53_desc,
    'achievement_54_title': l10n.achievement_54_title,
    'achievement_54_desc':  l10n.achievement_54_desc,
    'achievement_55_title': l10n.achievement_55_title,
    'achievement_55_desc':  l10n.achievement_55_desc,
    'achievement_56_title': l10n.achievement_56_title,
    'achievement_56_desc':  l10n.achievement_56_desc,
    'achievement_57_title': l10n.achievement_57_title,
    'achievement_57_desc':  l10n.achievement_57_desc,
    'achievement_58_title': l10n.achievement_58_title,
    'achievement_58_desc':  l10n.achievement_58_desc,
    'achievement_59_title': l10n.achievement_59_title,
    'achievement_59_desc':  l10n.achievement_59_desc,
    'achievement_60_title': l10n.achievement_60_title,
    'achievement_60_desc':  l10n.achievement_60_desc,
  };
}

class _LeadingIcon extends StatelessWidget {
  final bool isUnlocked;
  final AchievementCategory category;
  const _LeadingIcon({required this.isUnlocked, required this.category});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final icon = switch (category) {
      AchievementCategory.basic      => Icons.grid_on,
      AchievementCategory.perfection => Icons.star_rounded,
      AchievementCategory.speed      => Icons.bolt_rounded,
      AchievementCategory.quantity   => Icons.layers_rounded,
      AchievementCategory.binaryPlus => Icons.add_circle_outline,
      AchievementCategory.secret     => Icons.help_outline_rounded,
    };
    return Container(
      width: 40, height: 40,
      decoration: BoxDecoration(
        color: isUnlocked
            ? cs.primary.withValues(alpha: 0.15)
            : cs.onSurface.withValues(alpha: 0.06),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        size: 20,
        color: isUnlocked
            ? cs.primary
            : cs.onSurface.withValues(alpha: 0.25),
      ),
    );
  }
}
