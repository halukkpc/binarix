import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:binarix/core/extensions/difficulty_extensions.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/achievements/presentation/cubit/achievement_cubit.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';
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
    return Scaffold(
      appBar: AppBar(title: Text(l10n.statistics)),
      body: SafeArea(
        child: BlocBuilder<StatisticsCubit, StatisticsState>(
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

          // Son 21 günlük aktivite
          final activity = _calcActivity(scores, 21);

          // Hız grafiği: son 7 oyun (dakika cinsinden)
          final chartData = scores
              .take(7)
              .map((s) => s.duration.inSeconds / 60.0)
              .toList()
              .reversed
              .toList();

          return Padding(
            padding: const EdgeInsets.fromLTRB(
              Spacing.md,
              Spacing.sm,
              Spacing.md,
              Spacing.sm,
            ),
            child: SingleChildScrollView(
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
                          value: streak > 0 ? l10n.streakDays(streak) : '-',
                          label: l10n.dailyStreak,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: Spacing.sm),

                  _SectionCard(
                    title: l10n.achievementCategorySpeed,
                    child: SizedBox(
                      height: 120,
                      child: _SolvingSpeedChart(data: chartData),
                    ),
                  ),

                  const SizedBox(height: Spacing.sm),

                  _SectionCard(
                    title: l10n.consistency,
                    child: Column(
                      children: [
                        _DailyActivityGrid(activity: activity),
                        const SizedBox(height: Spacing.sm),
                        _ActivityLegend(completedLabel: l10n.completed),
                      ],
                    ),
                  ),

                  const SizedBox(height: Spacing.sm),

                  // ── Haftalık Hedef (Özellik 6) ───────────────────────
                  Builder(builder: (ctx) {
                    final weekly = ctx.read<AchievementCubit>().weeklyProgress;
                    return _WeeklyGoalCard(
                      count: weekly.count,
                      goal:  weekly.goal,
                    );
                  }),

                  const SizedBox(height: Spacing.sm),

                  // ── Boyut & Zorluk Dağılımı (Özellik 2+3) ──────────
                  _SectionCard(
                    title: l10n.breakdownSection,
                    child: _BreakdownTable(scores: scores),
                  ),
                  ],
                ),
              ),
            );
        },
      ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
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
                AppLocalizations.of(context)!.puzzlesUnit,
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
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.sm,
        vertical: Spacing.sm + 4,
      ),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(Spacing.radiusLg),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: 0.04),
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
              color: cs.onSurface,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: cs.onSurfaceVariant,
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
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(Spacing.radiusLg),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: 0.04),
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
                  color: cs.onSurface,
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
            color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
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
  const _DailyActivityGrid({required this.activity});

  @override
  Widget build(BuildContext context) {
    final colorBlindMode = context.select((SettingsCubit c) => c.state.colorBlindMode);
    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 6,
      crossAxisSpacing: 6,
      children: List.generate(activity.length, (index) {
        final isActive = activity[index];
        final cs = Theme.of(context).colorScheme;
        final activeColor = colorBlindMode
            ? const Color(0xFF0072B2)
            : ColorTokens.primary;
        return Container(
          decoration: BoxDecoration(
            color: isActive ? activeColor : cs.outlineVariant,
            borderRadius: BorderRadius.circular(6),
          ),
          child: colorBlindMode && isActive
              ? const Icon(Icons.check_rounded, size: 10, color: Colors.white)
              : null,
        );
      }),
    );
  }
}

// ── Aktivite Açıklaması ───────────────────────────────────────────────────────

class _ActivityLegend extends StatelessWidget {
  final String completedLabel;
  const _ActivityLegend({required this.completedLabel});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _LegendItem(color: cs.outlineVariant, label: AppLocalizations.of(context)!.notPlayed),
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
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

// ── Haftalık Hedef Kartı (Özellik 6) ─────────────────────────────────────────

class _WeeklyGoalCard extends StatelessWidget {
  final int count;
  final int goal;
  const _WeeklyGoalCard({required this.count, required this.goal});

  @override
  Widget build(BuildContext context) {
    final l10n     = AppLocalizations.of(context)!;
    final cs       = Theme.of(context).colorScheme;
    final progress = (count / goal).clamp(0.0, 1.0);
    final isDone   = count >= goal;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(Spacing.radiusLg),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: 0.04),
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
                  color: isDone ? Colors.green : ColorTokens.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: Spacing.sm),
              Text(
                l10n.weeklyGoal,
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w800,
                  color: cs.onSurface,
                ),
              ),
              const Spacer(),
              Text(
                isDone
                    ? l10n.weeklyGoalDone
                    : l10n.weeklyGoalProgress(count, goal),
                style: AppTextStyles.labelSmall.copyWith(
                  color: isDone ? Colors.green : ColorTokens.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: Spacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: cs.outlineVariant.withValues(alpha: 0.5),
              valueColor: AlwaysStoppedAnimation<Color>(
                isDone ? Colors.green : ColorTokens.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Boyut & Zorluk Dağılım Tablosu (Özellik 2+3) ─────────────────────────────

class _BreakdownTable extends StatelessWidget {
  final List<ScoreRecord> scores;
  const _BreakdownTable({required this.scores});

  static const _sizes = [4, 6, 8, 10, 12, 14];

  String _fmt(int? secs) {
    if (secs == null) return '--:--';
    final m = (secs ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final l10n  = AppLocalizations.of(context)!;
    final cs    = Theme.of(context).colorScheme;
    const diffs = TakuzuDifficulty.values;

    // Kombolar: size → difficulty → (count, bestSecs)
    final Map<int, Map<TakuzuDifficulty, ({int count, int? bestSecs})>> matrix = {
      for (final size in _sizes)
        size: {
          for (final d in diffs)
            d: () {
              final matching = scores
                  .where((s) => s.gridSize == size && s.difficulty == d.name)
                  .toList();
              int? best;
              for (final s in matching) {
                final sec = s.duration.inSeconds;
                if (best == null || sec < best) best = sec;
              }
              return (count: matching.length, bestSecs: best);
            }(),
        }
    };

    // Hiç oynanmamış boyutu gizle
    final playedSizes = _sizes
        .where((size) => diffs.any((d) => matrix[size]![d]!.count > 0))
        .toList();

    if (playedSizes.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
        child: Text(
          l10n.infoPanelGuideDefault,
          style: AppTextStyles.bodyMedium.copyWith(
            color: cs.onSurfaceVariant.withValues(alpha: 0.5),
          ),
        ),
      );
    }

    return Column(
      children: [
        // Başlık satırı
        Row(
          children: [
            const SizedBox(width: 44),
            ...diffs.map(
              (d) => Expanded(
                child: Text(
                  d.localizedAbbr(l10n),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.labelSmall.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Divider(height: 1),
        // Boyut satırları
        ...playedSizes.map((size) {
          return Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 44,
                  child: Text(
                    '$size×$size',
                    style: AppTextStyles.labelSmall.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                ),
                ...diffs.map((d) {
                  final cell    = matrix[size]![d]!;
                  final isEmpty = cell.count == 0;
                  return Expanded(
                    child: Column(
                      children: [
                        Text(
                          isEmpty ? '-' : '${cell.count}',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.labelLarge.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: isEmpty
                                ? cs.onSurface.withValues(alpha: 0.2)
                                : ColorTokens.primary,
                          ),
                        ),
                        if (!isEmpty)
                          Text(
                            _fmt(cell.bestSecs),
                            textAlign: TextAlign.center,
                            style: AppTextStyles.labelSmall.copyWith(
                              fontSize: 9,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          );
        }),
      ],
    );
  }
}
