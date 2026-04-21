import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';
import 'package:binarix/core/widgets/binarix_scaffold.dart';
import 'package:binarix/features/statistics/domain/entities/score_record.dart';
import 'package:binarix/features/statistics/presentation/cubit/statistics_cubit.dart';
import 'package:binarix/features/statistics/presentation/cubit/statistics_state.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  @override
  void initState() {
    super.initState();
    context.read<StatisticsCubit>().loadScores();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BinarixScaffold(
      title: l10n.statistics,
      body: BlocBuilder<StatisticsCubit, StatisticsState>(
        builder: (context, state) {
          if (state is StatisticsLoading || state is StatisticsInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is StatisticsError) {
            return Center(child: Text(state.message));
          }

          final scores = state is StatisticsLoaded ? state.scores : <ScoreRecord>[];

          // ── Aggregate hesaplamalar ─────────────────────────
          final total = scores.length;

          Duration? bestTime;
          Duration totalDuration = Duration.zero;
          for (final s in scores) {
            totalDuration += s.duration;
            if (bestTime == null || s.duration < bestTime) {
              bestTime = s.duration;
            }
          }
          final avgDuration = total > 0
              ? Duration(seconds: totalDuration.inSeconds ~/ total)
              : null;

          // Seri: bugünden geriye kaç ardışık gün oynanmış
          final streak = _calcStreak(scores);

          // Son 30 günlük aktivite
          final activity = _calcActivity(scores, 30);

          // Hız grafiği: son 7 oyun (dakika cinsinden)
          final chartData = scores
              .take(7)
              .map((s) => s.duration.inSeconds / 60.0)
              .toList()
              .reversed
              .toList();

          return Container(
            color: ColorTokens.background,
            width: double.infinity,
            height: double.infinity,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Spacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HeroBannerCard(
                    label: l10n.completed,
                    value: '$total',
                  ),

                  const SizedBox(height: Spacing.sm),

                  Row(
                    children: [
                      Expanded(
                        child: _StatMiniCard(
                          icon: Icons.timer_outlined,
                          value: avgDuration != null
                              ? _formatDuration(avgDuration)
                              : '--:--',
                          label: l10n.time,
                        ),
                      ),
                      const SizedBox(width: Spacing.sm),
                      Expanded(
                        child: _StatMiniCard(
                          icon: Icons.emoji_events_outlined,
                          value: bestTime != null
                              ? _formatDuration(bestTime)
                              : '--:--',
                          label: l10n.bestScore,
                        ),
                      ),
                      const SizedBox(width: Spacing.sm),
                      Expanded(
                        child: _StatMiniCard(
                          icon: Icons.local_fire_department_outlined,
                          value: streak > 0 ? '$streak gün' : '-',
                          label: 'Günlük Seri',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: Spacing.md),

                  _SectionCard(
                    title: l10n.achievementCategorySpeed,
                    child: SizedBox(
                      height: 140,
                      child: _SolvingSpeedChart(data: chartData),
                    ),
                  ),

                  const SizedBox(height: Spacing.sm),

                  _SectionCard(
                    title: 'Günlük Seri',
                    child: Column(
                      children: [
                        _DailyActivityGrid(
                          activity: activity,
                          scores: scores,
                          endDate: DateTime.now(),
                        ),
                        const SizedBox(height: Spacing.sm),
                        _ActivityLegend(completedLabel: l10n.completed),
                      ],
                    ),
                  ),

                  const SizedBox(height: Spacing.md),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Bugünden geriye ardışık oynanan gün sayısı.
  int _calcStreak(List<ScoreRecord> scores) {
    if (scores.isEmpty) return 0;
    final days = scores
        .map((s) => DateTime(s.createdAt.year, s.createdAt.month, s.createdAt.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    int streak = 0;
    DateTime expected = todayDate;
    for (final day in days) {
      if (day == expected) {
        streak++;
        expected = expected.subtract(const Duration(days: 1));
      } else if (day.isBefore(expected)) {
        break;
      }
    }
    return streak;
  }

  /// Son [days] gün için oynandı/oynanmadı listesi (en eski → en yeni).
  List<bool> _calcActivity(List<ScoreRecord> scores, int days) {
    final playedDays = scores
        .map((s) => DateTime(s.createdAt.year, s.createdAt.month, s.createdAt.day))
        .toSet();

    final today = DateTime.now();
    return List.generate(days, (i) {
      final d = today.subtract(Duration(days: days - 1 - i));
      final day = DateTime(d.year, d.month, d.day);
      return playedDays.contains(day);
    });
  }
}

// ── Yardımcı fonksiyon ────────────────────────────────────────────────────────

String _formatDuration(Duration d) {
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$m:$s';
}

// ── Hero Banner ───────────────────────────────────────────────────────────────

class _HeroBannerCard extends StatelessWidget {
  final String label;
  final String value;
  const _HeroBannerCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.lg,
        vertical: Spacing.md,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ColorTokens.primary, ColorTokens.primaryDark],
        ),
        borderRadius: BorderRadius.circular(Spacing.radiusXl),
        boxShadow: [
          BoxShadow(
            color: ColorTokens.primary.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.labelSmall.copyWith(
                  color: ColorTokens.onPrimary.withValues(alpha: 0.8),
                  fontSize: 12,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: AppTextStyles.displaySmall.copyWith(
                  color: ColorTokens.onPrimary,
                  fontWeight: FontWeight.w800,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'bulmaca',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: ColorTokens.onPrimary.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
          const Spacer(),
          Icon(
            Icons.check_circle_rounded,
            size: 90,
            color: ColorTokens.onPrimary.withValues(alpha: 0.12),
          ),
        ],
      ),
    );
  }
}

// ── İkincil İstatistik Kartı ──────────────────────────────────────────────────

class _StatMiniCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _StatMiniCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.sm,
        vertical: Spacing.sm + 4,
      ),
      decoration: BoxDecoration(
        color: ColorTokens.surface,
        borderRadius: BorderRadius.circular(Spacing.radiusLg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: ColorTokens.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: ColorTokens.primary, size: 20),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.w800,
              color: ColorTokens.onSurface,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: ColorTokens.onSurfaceVariant,
              fontSize: 10,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ── Bölüm Kartı ───────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: ColorTokens.surface,
        borderRadius: BorderRadius.circular(Spacing.radiusLg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3,
                height: 18,
                decoration: BoxDecoration(
                  color: ColorTokens.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: Spacing.sm),
              Text(
                title,
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w800,
                  color: ColorTokens.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: Spacing.sm),
          child,
        ],
      ),
    );
  }
}

// ── Çözme Hızı Grafiği ────────────────────────────────────────────────────────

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
            Icon(
              Icons.bar_chart_rounded,
              size: 40,
              color: ColorTokens.onSurfaceVariant.withValues(alpha: 0.2),
            ),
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

    final spots = data
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value))
        .toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 1,
          getDrawingHorizontalLine: (_) => FlLine(
            color: ColorTokens.outline.withValues(alpha: 0.5),
            strokeWidth: 1,
          ),
        ),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: ColorTokens.primary,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  ColorTokens.primary.withValues(alpha: 0.25),
                  ColorTokens.primary.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Günlük Aktivite Grid ──────────────────────────────────────────────────────

class _DailyActivityGrid extends StatelessWidget {
  final List<bool> activity;
  final List<ScoreRecord> scores;
  final DateTime endDate;

  const _DailyActivityGrid({
    required this.activity,
    required this.scores,
    required this.endDate,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 6,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 6,
      crossAxisSpacing: 6,
      children: List.generate(activity.length, (index) {
        final isActive = activity[index];
        return GestureDetector(
          onTap: () => _showDaySheet(context, index),
          child: Container(
            decoration: BoxDecoration(
              color: isActive ? ColorTokens.primary : ColorTokens.outline,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        );
      }),
    );
  }

  void _showDaySheet(BuildContext context, int index) {
    final cellDate = endDate.subtract(Duration(days: 29 - index));
    final dayOnly = DateTime(cellDate.year, cellDate.month, cellDate.day);
    final dayScores = scores.where((s) {
      final d = s.createdAt;
      return DateTime(d.year, d.month, d.day) == dayOnly;
    }).toList();

    const months = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
    ];
    final dateLabel =
        '${cellDate.day} ${months[cellDate.month - 1]} ${cellDate.year}';

    Duration? bestTime;
    for (final s in dayScores) {
      if (bestTime == null || s.duration < bestTime) bestTime = s.duration;
    }
    final bestTimeLabel =
        bestTime == null ? 'Oynamadı' : _formatDuration(bestTime);

    showModalBottomSheet(
      context: context,
      backgroundColor: ColorTokens.surface,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(Spacing.radiusXl)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(Spacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: ColorTokens.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: Spacing.md),
            Text(
              dateLabel,
              style: AppTextStyles.titleMedium.copyWith(
                fontWeight: FontWeight.w800,
                color: ColorTokens.onSurface,
              ),
            ),
            const SizedBox(height: Spacing.sm),
            Row(
              children: [
                Icon(Icons.grid_view_rounded,
                    size: 16, color: ColorTokens.onSurfaceVariant),
                const SizedBox(width: Spacing.xs),
                Text(
                  '${dayScores.length} bulmaca',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: ColorTokens.onSurfaceVariant),
                ),
                const SizedBox(width: Spacing.md),
                Icon(Icons.timer_outlined,
                    size: 16, color: ColorTokens.onSurfaceVariant),
                const SizedBox(width: Spacing.xs),
                Text(
                  'En iyi: $bestTimeLabel',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: ColorTokens.onSurfaceVariant),
                ),
              ],
            ),
            if (dayScores.isNotEmpty) ...[
              const SizedBox(height: Spacing.md),
              Divider(height: 1, color: ColorTokens.outline),
              const SizedBox(height: Spacing.sm),
              ...dayScores.map(
                (s) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Text(
                        '${s.gridSize}×${s.gridSize}',
                        style: AppTextStyles.labelMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: ColorTokens.primary,
                        ),
                      ),
                      const SizedBox(width: Spacing.sm),
                      Text(
                        s.difficulty,
                        style: AppTextStyles.bodySmall
                            .copyWith(color: ColorTokens.onSurfaceVariant),
                      ),
                      const Spacer(),
                      Text(
                        _formatDuration(s.duration),
                        style: AppTextStyles.labelMedium
                            .copyWith(color: ColorTokens.onSurface),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: Spacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Aktivite Açıklaması ───────────────────────────────────────────────────────

class _ActivityLegend extends StatelessWidget {
  final String completedLabel;
  const _ActivityLegend({required this.completedLabel});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _LegendItem(color: ColorTokens.outline, label: 'Oynamadı'),
        const SizedBox(width: Spacing.md),
        _LegendItem(color: ColorTokens.primary, label: completedLabel),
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
