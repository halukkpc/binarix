import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/extensions/difficulty_extensions.dart';
import 'package:binarix/core/services/daily_puzzle_service.dart';
import 'package:binarix/core/services/play_stats_service.dart';
import 'package:binarix/core/theme/paper.dart';
import 'package:binarix/core/widgets/paper/paper_widgets.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/statistics/domain/entities/score_record.dart';
import 'package:binarix/features/statistics/presentation/cubit/statistics_cubit.dart';
import 'package:binarix/features/statistics/presentation/cubit/statistics_state.dart';

/// İstatistik sekmesi — özet sayılar, son 7 günün çözüm süreleri ve
/// zorluk seviyesine göre tablo.
class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n   = AppLocalizations.of(context)!;
    final p      = PaperPalette.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final today  = DateUtils.dateOnly(DateTime.now());
    final start  = today.subtract(const Duration(days: 6));
    final range  = start.month == today.month
        ? '${start.day}–${DateFormat('d MMMM', locale).format(today)}'
        : '${DateFormat('d MMM', locale).format(start)} – ${DateFormat('d MMM', locale).format(today)}';

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<StatisticsCubit, StatisticsState>(
          builder: (context, state) {
            final scores = state is StatisticsLoaded ? state.scores : const <ScoreRecord>[];
            final daily  = di.sl<DailyPuzzleService>();
            final stats   = di.sl<PlayStatsService>();
            final rated   = stats.ratedGames;
            final perfect = stats.perfectGames;
            final weekly  = stats.weeklyProgress;

            return ListView(
              padding: const EdgeInsets.fromLTRB(PaperMetrics.gutter, 40, PaperMetrics.gutter, 40),
              children: [
                PaperMasthead(title: l10n.statisticsTab, meta: [range]),
                const SizedBox(height: 18),
                _WeeklyBar(count: weekly.count, goal: weekly.goal),
                const SizedBox(height: 6),
                Text(
                  l10n.weeklyGoalProgress(weekly.count, weekly.goal),
                  style: PaperText.monoStyle(p.muted, size: 11.5),
                ),
                const SizedBox(height: 18),
                _SummaryRow(items: [
                  ('${scores.length}', l10n.statsSolved),
                  ('${daily.currentStreak}', l10n.statsDayStreak),
                  (rated == 0 ? '—' : '%${(perfect * 100 / rated).round()}', l10n.statsErrorFree),
                ]),
                const SizedBox(height: 18),
                Text(
                  '${l10n.statsLongestStreak(daily.longestStreak)} ${l10n.statsKeepGoing}',
                  style: PaperText.text(p.ink, size: 14.5),
                ),
                const SizedBox(height: 30),
                Text(l10n.statsLast7Days, style: PaperText.headline(p.ink, size: 20)),
                const SizedBox(height: 18),
                _WeekChart(scores: scores, today: today, locale: locale),
                const SizedBox(height: 30),
                _LevelTable(scores: scores),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WeeklyBar extends StatelessWidget {
  final int count;
  final int goal;
  const _WeeklyBar({required this.count, required this.goal});

  @override
  Widget build(BuildContext context) {
    final p = PaperPalette.of(context);
    final ratio = goal <= 0 ? 0.0 : (count / goal).clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 7,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: p.ink.withValues(alpha: 0.12))),
            FractionallySizedBox(
              widthFactor: ratio,
              child: ColoredBox(color: p.ink),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final List<(String, String)> items;
  const _SummaryRow({required this.items});

  @override
  Widget build(BuildContext context) {
    final p = PaperPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: p.ink, width: 1)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) Container(width: 1, color: p.ink),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(i == 0 ? 0 : 12, 18, 8, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          items[i].$1,
                          style: PaperText.strong(p.ink, size: 30).copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.8,
                            height: 1.1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(items[i].$2, style: PaperText.text(p.ink, size: 12.5, height: 1.3)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  final List<ScoreRecord> scores;
  final DateTime today;
  final String locale;

  const _WeekChart({required this.scores, required this.today, required this.locale});

  @override
  Widget build(BuildContext context) {
    final p = PaperPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final days = [for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i))];
    final minutes = <int>[];
    for (final d in days) {
      var secs = 0;
      for (final s in scores) {
        if (DateUtils.isSameDay(s.createdAt, d)) secs += s.duration.inSeconds;
      }
      minutes.add(secs == 0 ? 0 : math.max(1, (secs / 60).round()));
    }
    final maxMin = minutes.fold<int>(1, math.max);
    const chartH = 120.0;
    const labelH = 22.0;

    return Column(
      children: [
        SizedBox(
          height: chartH + labelH,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < 7; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        minutes[i] == 0 ? '—' : l10n.minutesShort(minutes[i]),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: PaperText.monoStyle(p.muted, size: 10.5),
                      ),
                      const SizedBox(height: 6),
                      if (minutes[i] == 0)
                        Container(
                          height: 6,
                          decoration: BoxDecoration(
                            border: Border.all(color: p.ink, width: 1),
                            borderRadius: BorderRadius.circular(1),
                          ),
                        )
                      else
                        Container(
                          height: math.max(8, chartH * minutes[i] / maxMin),
                          decoration: BoxDecoration(
                            color: i == 6 ? p.red : p.ink,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        Container(height: 2, color: p.ink),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var i = 0; i < 7; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Text(
                  DateFormat('E', locale).format(days[i]).characters.first.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: PaperText.monoStyle(
                    p.ink,
                    size: 11,
                    weight: i == 6 ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _LevelTable extends StatelessWidget {
  final List<ScoreRecord> scores;
  const _LevelTable({required this.scores});

  static String _fmt(Duration? d) {
    if (d == null) return '—';
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final p = PaperPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final head = PaperText.strong(p.ink, size: 12.5).copyWith(fontWeight: FontWeight.w600);
    final mono = PaperText.monoStyle(p.ink, size: 13.5);

    Widget row(List<Widget> cells, {bool header = false}) => Container(
          padding: EdgeInsets.symmetric(vertical: header ? 6 : 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: p.ink, width: header ? PaperMetrics.rule : 1),
            ),
          ),
          child: Row(
            children: [
              Expanded(flex: 4, child: cells[0]),
              Expanded(flex: 3, child: Align(alignment: Alignment.centerRight, child: cells[1])),
              Expanded(flex: 3, child: Align(alignment: Alignment.centerRight, child: cells[2])),
              Expanded(flex: 3, child: Align(alignment: Alignment.centerRight, child: cells[3])),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row([
          Text(l10n.statsLevelCol, style: head),
          Text(l10n.statsSolvedCol, style: head),
          Text(l10n.statsBestCol, style: head),
          Text(l10n.statsAverageCol, style: head),
        ], header: true),
        for (final d in TakuzuDifficulty.values)
          Builder(builder: (context) {
            final list = scores.where((s) => s.difficulty == d.name).toList();
            Duration? best;
            var total = Duration.zero;
            for (final s in list) {
              total += s.duration;
              if (best == null || s.duration < best) best = s.duration;
            }
            // Ortalama, en az iki çözüm olduğunda anlamlı.
            final avg = list.length >= 2 ? Duration(seconds: total.inSeconds ~/ list.length) : null;
            return row([
              Text(d.localizedLabel(l10n), style: PaperText.headline(p.ink, size: 17)),
              Text('${list.length}', style: mono),
              Text(_fmt(best), style: mono),
              Text(_fmt(avg), style: mono),
            ]);
          }),
      ],
    );
  }
}
