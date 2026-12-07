import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/app/routes.dart';
import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/extensions/difficulty_extensions.dart';
import 'package:binarix/core/services/daily_puzzle_service.dart';
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/theme/paper.dart';
import 'package:binarix/core/widgets/paper/paper_widgets.dart';
import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';
import 'package:binarix/features/game/domain/entities/session_slot.dart';

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Arşiv — günlük bulmacaların aylık takvimi.
///
/// [embedded] true ise alt menünün bir sekmesi olarak çizilir (geri tuşu
/// yok); false ise ayrı bir rota olarak açılır.
class DailyPuzzleCalendarPage extends StatefulWidget {
  final bool embedded;

  /// Değiştiğinde (sekmeye her dönüşte) takvim tazelenir.
  final int refreshToken;

  const DailyPuzzleCalendarPage({super.key, this.embedded = false, this.refreshToken = 0});

  @override
  State<DailyPuzzleCalendarPage> createState() => _DailyPuzzleCalendarPageState();
}

class _DailyPuzzleCalendarPageState extends State<DailyPuzzleCalendarPage> {
  static const _dailyGridSize = 6;
  static const _dailyDifficulty = TakuzuDifficulty.medium;

  late DateTime _displayedMonth;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final today = _dateOnly(DateTime.now());
    _displayedMonth = DateTime(today.year, today.month, 1);
    _selected = today;
    // Geçmiş tam-dolu ayların madalyalarını geriye dönük ver, sonra tazele.
    di.sl<DailyPuzzleService>().reconcileMedals().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didUpdateWidget(DailyPuzzleCalendarPage old) {
    super.didUpdateWidget(old);
    if (old.refreshToken != widget.refreshToken) setState(() {});
  }

  bool get _canGoNext {
    final now = DateTime.now();
    return _displayedMonth.year < now.year ||
        (_displayedMonth.year == now.year && _displayedMonth.month < now.month);
  }

  void _changeMonth(int delta) {
    setState(() {
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month + delta, 1);
      final today = _dateOnly(DateTime.now());
      // Seçimi yeni aya taşı: bugünün ayıysa bugün, değilse ayın son günü.
      _selected = (_displayedMonth.year == today.year && _displayedMonth.month == today.month)
          ? today
          : DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0);
    });
  }

  Future<void> _play(DateTime date) async {
    final today = _dateOnly(DateTime.now());
    if (date.isAfter(today)) return;

    final daily = di.sl<DailyPuzzleService>();

    // Bugünün bulmacası yarıda kaldıysa sıfırdan başlatmak yerine devam et.
    final hasTodaySession = await di.sl<GameRepository>().loadSavedSession(slot: SessionSlot.daily) != null;
    if (!mounted) return;
    if (date == today && hasTodaySession && daily.isTodaySessionSaved) {
      await daily.saveActiveDailySession(daily.todaySeed);
      if (!mounted) return;
      await Navigator.pushNamed(context, AppRoutes.game, arguments: {
        'resume':     true,
        'resumeSlot': SessionSlot.daily.name,
        'isDaily':    true,
      });
      if (mounted) setState(() {});
      return;
    }

    final seed = daily.seedForDate(date);
    await daily.saveActiveDailySession(seed);

    if (!mounted) return;
    await Navigator.pushNamed(context, AppRoutes.game, arguments: {
      'gridSize':   _dailyGridSize,
      'difficulty': _dailyDifficulty.name,
      'gameMode':   GameMode.classic.name,
      'seed':       seed,
      'isDaily':    true,
    });

    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n   = AppLocalizations.of(context)!;
    final p      = PaperPalette.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final daily  = di.sl<DailyPuzzleService>();
    final today  = _dateOnly(DateTime.now());

    // Başlıktaki sayaç: bu ay geçmiş günlerden kaçı çözüldü.
    final daysInMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;
    var counted = 0, solved = 0;
    for (var d = 1; d <= daysInMonth; d++) {
      final date = DateTime(_displayedMonth.year, _displayedMonth.month, d);
      final done = daily.isCompletedOn(date);
      if (done) solved++;
      if (date.isBefore(today) || done) counted++;
    }

    final monthTitle = toBeginningOfSentenceCase(
      DateFormat('MMMM y', locale).format(_displayedMonth),
      locale,
    );
    final medal = daily.isMedalEarned(_displayedMonth.year, _displayedMonth.month);

    final body = ListView(
      padding: const EdgeInsets.fromLTRB(PaperMetrics.gutter, 0, PaperMetrics.gutter, 28),
      children: [
        SizedBox(height: widget.embedded ? 40 : 8),
        PaperMasthead(
          title: l10n.navArchive,
          meta: [l10n.archiveSolvedCount(solved, counted)],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            PaperSquareButton(
              icon: Icons.chevron_left,
              onTap: () => _changeMonth(-1),
            ),
            Expanded(
              child: Center(
                child: Text(
                  medal ? '$monthTitle ★' : monthTitle,
                  style: PaperText.headline(p.ink, size: 22),
                ),
              ),
            ),
            PaperSquareButton(
              icon: Icons.chevron_right,
              onTap: _canGoNext ? () => _changeMonth(1) : null,
            ),
          ],
        ),
        const SizedBox(height: 18),
        _CalendarGrid(
          month: _displayedMonth,
          selected: _selected,
          today: today,
          daily: daily,
          locale: locale,
          onSelect: (d) {
            HapticService.instance.selectionClick();
            setState(() => _selected = d);
          },
        ),
        const SizedBox(height: 16),
        const _Legend(),
        const SizedBox(height: 22),
        PaperRule(color: p.ink),
        const SizedBox(height: 16),
        _DayDetail(
          date: _selected,
          today: today,
          solved: daily.isCompletedOn(_selected),
          locale: locale,
          onPlay: () => _play(_selected),
        ),
        if (daily.earnedMedals.isNotEmpty) ...[
          const SizedBox(height: 28),
          PaperSectionLabel(l10n.dailyPuzzleMedalsSection),
          const SizedBox(height: 10),
          Text(
            (daily.earnedMedals.toList()..sort())
                .map((m) {
                  final parts = m.split('-');
                  return '★ ${DateFormat('MMMM y', locale).format(DateTime(int.parse(parts[0]), int.parse(parts[1])))}';
                })
                .join('\n'),
            style: PaperText.monoStyle(p.ink, size: 13),
          ),
        ],
      ],
    );

    return Scaffold(
      appBar: widget.embedded
          ? null
          : AppBar(
              automaticallyImplyLeading: false,
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: p.ink),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
      body: SafeArea(bottom: false, top: widget.embedded, child: body),
    );
  }
}

class _CalendarGrid extends StatelessWidget {
  final DateTime month;
  final DateTime selected;
  final DateTime today;
  final DailyPuzzleService daily;
  final String locale;
  final ValueChanged<DateTime> onSelect;

  const _CalendarGrid({
    required this.month,
    required this.selected,
    required this.today,
    required this.daily,
    required this.locale,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final p = PaperPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    // Pazartesi ile başlayan hafta başlıkları (2024-01-01 bir Pazartesi).
    final weekdays = [
      for (var i = 0; i < 7; i++)
        toBeginningOfSentenceCase(DateFormat('E', locale).format(DateTime(2024, 1, 1 + i)), locale),
    ];
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = month.weekday - 1; // Pazartesi = 0
    final cells = leading + daysInMonth;
    final rows = (cells / 7).ceil();
    const gap = 6.0;

    return Column(
      children: [
        Row(
          children: [
            for (final w in weekdays)
              Expanded(
                child: Center(
                  child: Text(w, style: PaperText.monoStyle(p.ink, size: 11)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        for (var r = 0; r < rows; r++)
          Padding(
            padding: EdgeInsets.only(bottom: r == rows - 1 ? 0 : gap),
            child: Row(
              children: [
                for (var c = 0; c < 7; c++) ...[
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Builder(builder: (context) {
                        final day = r * 7 + c - leading + 1;
                        if (day < 1 || day > daysInMonth) return const SizedBox.shrink();
                        final date = DateTime(month.year, month.month, day);
                        return _DayCell(
                          day: day,
                          solved: daily.isCompletedOn(date),
                          isToday: date == today,
                          isFuture: date.isAfter(today),
                          isSelected: date == selected,
                          todayLabel: l10n.todayShort,
                          onTap: () => onSelect(date),
                        );
                      }),
                    ),
                  ),
                  if (c < 6) const SizedBox(width: gap),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  final int day;
  final bool solved;
  final bool isToday;
  final bool isFuture;
  final bool isSelected;
  final String todayLabel;
  final VoidCallback onTap;

  const _DayCell({
    required this.day,
    required this.solved,
    required this.isToday,
    required this.isFuture,
    required this.isSelected,
    required this.todayLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = PaperPalette.of(context);
    final missed = !solved && !isToday && !isFuture;

    final Color fg = solved ? p.onInk : (isFuture ? p.muted : p.ink);
    final Widget label = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('$day', style: PaperText.monoStyle(fg, size: 14, weight: FontWeight.w700).copyWith(height: 1.1)),
        if (solved)
          Text('✓', style: PaperText.monoStyle(fg, size: 11).copyWith(height: 1.1))
        else if (isToday)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(todayLabel, style: PaperText.monoStyle(p.ink, size: 9, weight: FontWeight.w500)),
          ),
      ],
    );

    Widget inner;
    if (solved) {
      inner = DecoratedBox(
        decoration: BoxDecoration(color: p.ink, borderRadius: PaperMetrics.br),
        child: Center(child: label),
      );
    } else if (missed) {
      inner = CustomPaint(
        painter: _DashedRectPainter(color: p.ink, radius: 3),
        child: Center(child: label),
      );
    } else {
      inner = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: PaperMetrics.br,
          border: Border.all(
            color: isToday ? p.red : p.faint,
            width: isToday ? PaperMetrics.border : 1.2,
          ),
        ),
        child: Center(child: label),
      );
    }

    if (isSelected && !isToday) {
      inner = Container(
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(PaperMetrics.radius + 1),
          border: Border.all(color: p.ink, width: PaperMetrics.border),
        ),
        child: inner,
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: inner,
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final p = PaperPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    Widget item(Widget swatch, String text) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 12, height: 12, child: swatch),
            const SizedBox(width: 6),
            Text(text, style: PaperText.text(p.ink, size: 12.5, height: 1.2)),
          ],
        );
    return Wrap(
      spacing: 14,
      runSpacing: 8,
      children: [
        item(DecoratedBox(decoration: BoxDecoration(color: p.ink, borderRadius: BorderRadius.circular(2))),
            l10n.legendSolved),
        item(CustomPaint(painter: _DashedRectPainter(color: p.ink, radius: 2, dash: 2.5, stroke: 1)),
            l10n.legendMissed),
        item(DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: p.red, width: 1.6),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            l10n.legendToday),
      ],
    );
  }
}

class _DayDetail extends StatelessWidget {
  final DateTime date;
  final DateTime today;
  final bool solved;
  final String locale;
  final VoidCallback onPlay;

  const _DayDetail({
    required this.date,
    required this.today,
    required this.solved,
    required this.locale,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    final p = PaperPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isFuture = date.isAfter(today);
    final isToday = date == today;
    final title = DateFormat('d MMMM EEEE', locale).format(date);

    final String body;
    final String cta;
    if (isFuture) {
      body = l10n.archiveFutureBody;
      cta = l10n.solveNow;
    } else if (solved) {
      body = l10n.archiveSolvedBody;
      cta = l10n.playAgain;
    } else if (isToday) {
      body = l10n.archiveTodayBody;
      cta = l10n.solveNow;
    } else {
      body = l10n.archiveMissedBody;
      cta = l10n.solveNow;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: Text(title, style: PaperText.headline(p.ink, size: 20))),
            Text(TakuzuDifficulty.medium.localizedLabel(l10n),
                style: PaperText.monoStyle(p.ink, size: 12)),
          ],
        ),
        const SizedBox(height: 8),
        Text(body, style: PaperText.text(p.ink, size: 14)),
        const SizedBox(height: 16),
        PaperButton(
          label: cta,
          height: 54,
          onTap: isFuture ? null : onPlay,
        ),
      ],
    );
  }
}

/// Kesikli çizgili yuvarlatılmış dikdörtgen ("kaçırıldı" günleri).
class _DashedRectPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double dash;
  final double stroke;

  const _DashedRectPainter({
    required this.color,
    this.radius = 3,
    this.dash = 3.5,
    this.stroke = 1.4,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final rect = RRect.fromRectAndRadius(
      Offset(stroke / 2, stroke / 2) & Size(size.width - stroke, size.height - stroke),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rect);
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
        d += dash * 2;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRectPainter old) =>
      old.color != color || old.radius != radius || old.dash != dash || old.stroke != stroke;
}
