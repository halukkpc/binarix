import 'package:flutter/material.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/widgets/binarix_scaffold.dart';
import 'package:binarix/features/achievements/presentation/pages/achievements_page.dart';
import 'package:binarix/features/statistics/presentation/pages/statistics_page.dart';

enum _StatsTab { statistics, achievements }

/// İstatistikler ve Başarımlar — tek ekranda, ana menüdeki Binarix/Binarix+
/// geçişiyle aynı görsel dile sahip bir kapsül anahtarla seçilir.
class StatsAchievementsPage extends StatefulWidget {
  const StatsAchievementsPage({super.key});

  @override
  State<StatsAchievementsPage> createState() => _StatsAchievementsPageState();
}

class _StatsAchievementsPageState extends State<StatsAchievementsPage> {
  _StatsTab _tab = _StatsTab.statistics;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BinarixScaffold(
      title: _tab == _StatsTab.statistics ? l10n.statisticsTab : l10n.achievements,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, 0),
            child: _StatsAchievementsTab(
              selected:  _tab,
              onChanged: (tab) => setState(() => _tab = tab),
            ),
          ),
          Expanded(
            child: _tab == _StatsTab.statistics
                ? const StatisticsBody()
                : const AchievementsBody(),
          ),
        ],
      ),
    );
  }
}

/// [menu_page.dart]'taki `_GameModeTab` ile aynı kayan-kapsül görsel dili —
/// İstatistikler / Başarımlar arasında geçiş yapar.
class _StatsAchievementsTab extends StatelessWidget {
  final _StatsTab selected;
  final ValueChanged<_StatsTab> onChanged;

  const _StatsAchievementsTab({
    required this.selected,
    required this.onChanged,
  });

  static const double _height  = 56;
  static const double _padding = 6;

  @override
  Widget build(BuildContext context) {
    final l10n       = AppLocalizations.of(context)!;
    final isDark     = Theme.of(context).brightness == Brightness.dark;
    final statsSel   = selected == _StatsTab.statistics;

    final trackColor     = isDark ? ColorTokens.surfaceSunkenDk : ColorTokens.surfaceSunken;
    final indicatorColor = isDark ? ColorTokens.primaryDk : ColorTokens.primary;
    final selTextColor   = isDark ? ColorTokens.onPrimaryDk  : ColorTokens.onPrimary;
    final unselTextColor = isDark ? ColorTokens.onSurfaceDk  : ColorTokens.onSurface;

    return GestureDetector(
      onTapUp: (details) {
        final box = context.findRenderObject() as RenderBox?;
        if (box == null) return;
        final local = box.globalToLocal(details.globalPosition);
        final newTab = local.dx < box.size.width / 2
            ? _StatsTab.statistics
            : _StatsTab.achievements;
        if (newTab != selected) {
          HapticService.instance.selectionClick();
          onChanged(newTab);
        }
      },
      child: Container(
        height: _height,
        decoration: BoxDecoration(
          color: trackColor,
          borderRadius: Spacing.brPill,
        ),
        child: Stack(
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              alignment: statsSel ? Alignment.centerLeft : Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: 0.5,
                child: Padding(
                  padding: const EdgeInsets.all(_padding),
                  child: Container(
                    decoration: BoxDecoration(
                      color: indicatorColor,
                      borderRadius: Spacing.brPill,
                    ),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      style: AppTextStyles.buttonLabel.copyWith(
                        color:      statsSel ? selTextColor : unselTextColor,
                        fontWeight: statsSel ? FontWeight.w800 : FontWeight.w600,
                      ),
                      child: Text(l10n.statisticsTab),
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      style: AppTextStyles.buttonLabel.copyWith(
                        color:      statsSel ? unselTextColor : selTextColor,
                        fontWeight: statsSel ? FontWeight.w600 : FontWeight.w800,
                      ),
                      child: Text(l10n.achievements),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
