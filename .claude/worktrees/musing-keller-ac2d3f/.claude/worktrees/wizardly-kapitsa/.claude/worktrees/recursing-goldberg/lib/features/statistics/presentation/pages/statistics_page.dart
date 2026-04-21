import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';
import 'package:binarix/core/widgets/binarix_scaffold.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BinarixScaffold(
      title: l10n.statistics,
      body: Container(
        color: ColorTokens.background,
        width: double.infinity,
        height: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(Spacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Üst Özet Kartları (2x2 Grid)
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: Spacing.sm,
                crossAxisSpacing: Spacing.sm,
                childAspectRatio: 2.2,
                children: [
                  _SummaryCard(
                    label: l10n.completed,
                    value: '124',
                    icon: Icons.check_circle_outline_rounded,
                    iconColor: ColorTokens.primary,
                    bgColor: ColorTokens.primary.withValues(alpha: 0.15),
                  ),
                  _SummaryCard(
                    label: l10n.time,
                    value: '04:12',
                    icon: Icons.timer_outlined,
                    iconColor: ColorTokens.primary,
                    bgColor: ColorTokens.primary.withValues(alpha: 0.15),
                  ),
                  _SummaryCard(
                    label: l10n.bestScore,
                    value: '01:45',
                    icon: Icons.emoji_events_outlined,
                    iconColor: ColorTokens.primary,
                    bgColor: ColorTokens.primary.withValues(alpha: 0.15),
                  ),
                  _SummaryCard(
                    label: l10n.achievements,
                    value: '7 gün',
                    icon: Icons.local_fire_department_outlined,
                    iconColor: ColorTokens.primary,
                    bgColor: ColorTokens.primary.withValues(alpha: 0.15),
                  ),
                ],
              ),

              const SizedBox(height: Spacing.sm),

              // 2. Çözme Hızı Grafiği (Solving Speed)
              Expanded(
                flex: 5,
                child: _SectionCard(
                  title: l10n.achievementCategorySpeed,
                  expandChild: true,
                  child: const _SolvingSpeedChart(data: [1.2, 2.5, 1.8, 3.0, 2.2, 4.0, 3.5]),
                ),
              ),

              const SizedBox(height: Spacing.sm),

              // 3. Günlük Aktivite Takvimi (Daily Activity)
              Expanded(
                flex: 5,
                child: _SectionCard(
                  title: l10n.achievements,
                  expandChild: true,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _DailyActivityGrid(activity: List.generate(21, (i) => [0, 2, 5, 7, 8, 12, 15, 19, 20].contains(i))),
                      const SizedBox(height: Spacing.sm),
                      const _ActivityLegend(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: ColorTokens.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                    fontSize: 10,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  value,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w800,
                    color: ColorTokens.onSurface,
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

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  final bool expandChild;

  const _SectionCard({
    required this.title,
    required this.child,
    this.expandChild = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.w800,
              color: ColorTokens.onSurface,
            ),
          ),
          const SizedBox(height: Spacing.sm),
          if (expandChild) Expanded(child: child) else child,
        ],
      ),
    );
  }
}

class _SolvingSpeedChart extends StatelessWidget {
  final List<double> data;
  const _SolvingSpeedChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (data.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bar_chart_rounded,
                size: 40,
                color: ColorTokens.onSurfaceVariant.withValues(alpha: 0.2)),
            const SizedBox(height: 8),
            Text(
              l10n.infoPanelGuideDefault,
              style: AppTextStyles.bodyMedium.copyWith(
                color: ColorTokens.onSurfaceVariant.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      );
    }

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: const [
              FlSpot(0, 3),
              FlSpot(1, 2.5),
              FlSpot(2, 4),
              FlSpot(3, 3),
              FlSpot(4, 5),
              FlSpot(5, 3.5),
              FlSpot(6, 4.2),
            ],
            isCurved: true,
            color: ColorTokens.primary,
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: ColorTokens.primary.withValues(alpha: 0.2),
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyActivityGrid extends StatelessWidget {
  final List<bool> activity;
  const _DailyActivityGrid({required this.activity});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: List.generate(21, (index) {
          final isActive = activity[index];
          return Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: isActive ? ColorTokens.primary : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(6),
            ),
          );
        }),
      ),
    );
  }
}

class _ActivityLegend extends StatelessWidget {
  const _ActivityLegend();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _LegendItem(color: Color(0xFFF1F5F9), label: 'Not played'),
        SizedBox(width: Spacing.md),
        _LegendItem(color: ColorTokens.primary, label: 'Completed'),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: ColorTokens.onSurfaceVariant,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
