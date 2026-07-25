import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:binarix/core/extensions/difficulty_extensions.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/widgets/binarix_scaffold.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/achievements/presentation/cubit/achievement_cubit.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';
import 'package:binarix/features/statistics/domain/entities/score_record.dart';
import 'package:binarix/features/statistics/presentation/cubit/statistics_cubit.dart';
import 'package:binarix/features/statistics/presentation/cubit/statistics_state.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BinarixScaffold(
      title: l10n.statistics,
      body: const StatisticsBody(),
    );
  }
}

/// İstatistik içeriği — kendi `Scaffold`u olmayan, başka bir sayfanın
/// (örn. [StatsAchievementsPage]) içine doğrudan gömülebilen sürüm.
class StatisticsBody extends StatefulWidget {
  const StatisticsBody({super.key});

  @override
  State<StatisticsBody> createState() => _StatisticsBodyState();
}

class _StatisticsBodyState extends State<StatisticsBody> {
  @override
  void initState() {
    super.initState();
    context.read<StatisticsCubit>().loadScores();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<StatisticsCubit, StatisticsState>(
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
                    child: _SpeedStatsCard(scores: scores),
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
      );
  }

  String _formatDuration(Duration d) => _formatDurationMmSs(d);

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface    = isDark ? ColorTokens.surfaceDk    : ColorTokens.surface;
    final onSurface  = isDark ? ColorTokens.onSurfaceDk  : ColorTokens.onSurface;
    final onVariant  = isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;
    final primary    = isDark ? ColorTokens.primaryDk    : ColorTokens.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.sm, vertical: Spacing.sm + 4),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: Spacing.brLg,
        boxShadow: Spacing.cardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.10),
              borderRadius: Spacing.brSm,
            ),
            child: Icon(icon, color: primary, size: 20),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w800, color: onSurface, fontSize: 16),
              maxLines: 1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(color: onVariant, fontSize: 10),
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
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final surface   = isDark ? ColorTokens.surfaceDk   : ColorTokens.surface;
    final onSurface = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final primary   = isDark ? ColorTokens.primaryDk   : ColorTokens.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: Spacing.brLg,
        boxShadow: Spacing.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3, height: 18,
                decoration: BoxDecoration(color: primary, borderRadius: Spacing.brXs),
              ),
              const SizedBox(width: Spacing.sm),
              // Uzun dillerde (de/fr/pt/ru) başlık taşmasın diye Expanded +
              // gerekirse iki satıra sarma.
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w800, color: onSurface),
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

// ── Hız Kartı (zorluk + boy bazlı en iyi / ortalama süre) ─────────────────────

String _formatDurationMmSs(Duration d) {
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$m:$s';
}

class _SpeedStatsCard extends StatefulWidget {
  final List<ScoreRecord> scores;
  const _SpeedStatsCard({required this.scores});

  @override
  State<_SpeedStatsCard> createState() => _SpeedStatsCardState();
}

class _SpeedStatsCardState extends State<_SpeedStatsCard> {
  TakuzuDifficulty _selected = TakuzuDifficulty.medium;

  /// Seçili grid boyutu — null ise "o zorluk için en son oynanan boyut"
  /// otomatik seçilir. Farklı boyutların süreleri doğası gereği çok
  /// farklı olduğundan (6×6 ile 12×12 aynı kartta anlamsız bir ortalama
  /// üretir), istatistik zorluk VE boyuta göre filtreleniyor.
  int? _selectedSize;

  static const _diffColors = {
    TakuzuDifficulty.easy:   Color(0xFF4CAF50),
    TakuzuDifficulty.medium: Color(0xFF2196F3),
    TakuzuDifficulty.hard:   Color(0xFFFF9800),
    TakuzuDifficulty.expert: Color(0xFFE91E63),
  };

  /// Tüm boyut seçenekleri her zaman görünür — kullanıcı çözdükçe
  /// otomatik "açılan" bir liste yerine sabit, tam liste gösterilir.
  static const _kStandardSizes = [6, 8, 10, 12];

  @override
  Widget build(BuildContext context) {
    final l10n  = AppLocalizations.of(context)!;
    final color = _diffColors[_selected]!;

    // Tüm ızgara boyutu seçenekleri her zaman görünür — kullanıcı henüz o
    // boyutta/zorlukta bulmaca çözmemiş olsa da seçenek kilitli/gizli
    // değil, sadece altındaki süre kartları "-" gösterir.
    _selectedSize ??= _kStandardSizes.first;

    final filtered = widget.scores
        .where((s) => s.difficulty == _selected.name && s.gridSize == _selectedSize)
        .toList();

    Duration? best;
    Duration totalDuration = Duration.zero;
    for (final s in filtered) {
      totalDuration += s.duration;
      if (best == null || s.duration < best) best = s.duration;
    }
    final avg = filtered.isNotEmpty
        ? Duration(seconds: totalDuration.inSeconds ~/ filtered.length)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Izgara boyutu seçici — tüm boyutlar her zaman açık.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _kStandardSizes.map((size) {
              final isActive = size == _selectedSize;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedSize = size),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isActive ? color.withValues(alpha: 0.18) : Colors.transparent,
                      borderRadius: Spacing.brPill,
                      border: Border.all(
                        color: isActive ? color : color.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      '$size×$size',
                      style: AppTextStyles.labelSmall.copyWith(
                        fontSize:   11,
                        fontWeight: FontWeight.w700,
                        color:      isActive ? color : color.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: Spacing.xs),
        // Zorluk seçici — tüm zorluklar her zaman açık.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: TakuzuDifficulty.values.map((d) {
              final isActive = d == _selected;
              final c        = _diffColors[d]!;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _selected = d),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color:        isActive ? c : c.withValues(alpha: 0.12),
                      borderRadius: Spacing.brPill,
                    ),
                    child: Text(
                      d.localizedAbbr(l10n),
                      style: AppTextStyles.labelSmall.copyWith(
                        fontSize:   12,
                        fontWeight: FontWeight.w700,
                        color:      isActive ? Colors.white : c,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: Spacing.md),
        Row(
          children: [
            Expanded(
              child: _SpeedStatTile(
                label: l10n.bestScore,
                value: best != null ? _formatDurationMmSs(best) : '-',
                color: color,
              ),
            ),
            const SizedBox(width: Spacing.sm),
            Expanded(
              child: _SpeedStatTile(
                label: l10n.averageTime,
                value: avg != null ? _formatDurationMmSs(avg) : '-',
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SpeedStatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color  color;
  const _SpeedStatTile({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurfaceVariant = isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: Spacing.sm, horizontal: Spacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.16 : 0.1),
        borderRadius: Spacing.brLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(color: onSurfaceVariant),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outline = isDark ? ColorTokens.outlineDk : ColorTokens.outline;
    final primary = isDark ? ColorTokens.primaryDk : ColorTokens.primary;
    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 6,
      crossAxisSpacing: 6,
      children: List.generate(activity.length, (index) {
        final isActive = activity[index];
        final activeColor = colorBlindMode ? const Color(0xFF0072B2) : primary;
        return Container(
          decoration: BoxDecoration(
            color: isActive ? activeColor : outline,
            borderRadius: Spacing.brXs,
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
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final outline = isDark ? ColorTokens.outlineDk : ColorTokens.outline;
    final primary = isDark ? ColorTokens.primaryDk : ColorTokens.primary;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _LegendItem(color: outline, label: AppLocalizations.of(context)!.notPlayed),
        const SizedBox(width: Spacing.md),
        _LegendItem(color: primary, label: completedLabel),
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
            color: Theme.of(context).brightness == Brightness.dark
                ? ColorTokens.onSurfaceVariantDk
                : ColorTokens.onSurfaceVariant,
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
    final isDark   = Theme.of(context).brightness == Brightness.dark;
    final progress = (count / goal).clamp(0.0, 1.0);
    final isDone   = count >= goal;
    final surface   = isDark ? ColorTokens.surfaceDk   : ColorTokens.surface;
    final onSurface = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final outline   = isDark ? ColorTokens.outlineDk   : ColorTokens.outline;
    final primary   = isDark ? ColorTokens.primaryDk   : ColorTokens.primary;
    final doneColor = isDark ? ColorTokens.successColorDk : ColorTokens.successColor;
    final accentBar = isDone ? doneColor : primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(color: surface, borderRadius: Spacing.brLg, boxShadow: Spacing.cardShadow),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3, height: 18,
                decoration: BoxDecoration(color: accentBar, borderRadius: Spacing.brXs),
              ),
              const SizedBox(width: Spacing.sm),
              // Uzun dillerde başlık + sağdaki ilerleme metni satıra sığmayabilir;
              // başlık esnesin, gerekirse kısaltılsın.
              Expanded(
                child: Text(
                  l10n.weeklyGoal,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w800, color: onSurface),
                ),
              ),
              const SizedBox(width: Spacing.sm),
              Text(
                isDone ? l10n.weeklyGoalDone : l10n.weeklyGoalProgress(count, goal),
                style: AppTextStyles.labelSmall.copyWith(color: accentBar, fontWeight: FontWeight.w700, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: Spacing.sm),
          ClipRRect(
            borderRadius: Spacing.brXs,
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: outline.withValues(alpha: 0.5),
              valueColor: AlwaysStoppedAnimation<Color>(accentBar),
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

  static const _sizes = [6, 8, 10, 12, 14];

  String _fmt(int? secs) {
    if (secs == null) return '--:--';
    final m = (secs ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final l10n   = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface  = isDark ? ColorTokens.onSurfaceDk  : ColorTokens.onSurface;
    final onVariant  = isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;
    final primary    = isDark ? ColorTokens.primaryDk    : ColorTokens.primary;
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
          style: AppTextStyles.bodyMedium.copyWith(color: onVariant.withValues(alpha: 0.5)),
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
                    color: onVariant,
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
                      color: onSurface,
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
                                ? onSurface.withValues(alpha: 0.2)
                                : primary,
                          ),
                        ),
                        if (!isEmpty)
                          Text(
                            _fmt(cell.bestSecs),
                            textAlign: TextAlign.center,
                            style: AppTextStyles.labelSmall.copyWith(
                              fontSize: 9,
                              color: onVariant,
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
