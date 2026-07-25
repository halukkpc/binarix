import 'package:flutter/material.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/app/routes.dart';
import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/services/daily_puzzle_service.dart';
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/widgets/binarix_scaffold.dart';
import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';

const _kMonthNamesTr = [
  '', 'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];
const _kMonthNamesEn = [
  '', 'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];
const _kMonthNamesDe = [
  '', 'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni',
  'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember',
];
const _kMonthNamesEs = [
  '', 'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
  'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
];
const _kMonthNamesJa = [
  '', '1月', '2月', '3月', '4月', '5月', '6月',
  '7月', '8月', '9月', '10月', '11月', '12月',
];
const _kMonthNamesPt = [
  '', 'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
  'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro',
];
const _kMonthNamesFr = [
  '', 'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
  'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre',
];
const _kMonthNamesRu = [
  '', 'Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь',
  'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь',
];
const _kMonthAbbrevTr = [
  '', 'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz',
  'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara',
];
const _kMonthAbbrevEn = [
  '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
const _kMonthAbbrevDe = [
  '', 'Jan', 'Feb', 'Mär', 'Apr', 'Mai', 'Jun',
  'Jul', 'Aug', 'Sep', 'Okt', 'Nov', 'Dez',
];
const _kMonthAbbrevEs = [
  '', 'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
  'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic',
];
const _kMonthAbbrevJa = [
  '', '1月', '2月', '3月', '4月', '5月', '6月',
  '7月', '8月', '9月', '10月', '11月', '12月',
];
const _kMonthAbbrevPt = [
  '', 'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun',
  'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez',
];
const _kMonthAbbrevFr = [
  '', 'Janv', 'Févr', 'Mars', 'Avr', 'Mai', 'Juin',
  'Juil', 'Août', 'Sept', 'Oct', 'Nov', 'Déc',
];
const _kMonthAbbrevRu = [
  '', 'Янв', 'Фев', 'Мар', 'Апр', 'Май', 'Июн',
  'Июл', 'Авг', 'Сен', 'Окт', 'Ноя', 'Дек',
];
const _kWeekdaysTr = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
const _kWeekdaysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _kWeekdaysDe = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
const _kWeekdaysEs = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
const _kWeekdaysJa = ['月', '火', '水', '木', '金', '土', '日'];
const _kWeekdaysPt = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
const _kWeekdaysFr = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
const _kWeekdaysRu = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

String _monthName(int month, String languageCode) => switch (languageCode) {
      'tr' => _kMonthNamesTr,
      'de' => _kMonthNamesDe,
      'es' => _kMonthNamesEs,
      'ja' => _kMonthNamesJa,
      'pt' => _kMonthNamesPt,
      'fr' => _kMonthNamesFr,
      'ru' => _kMonthNamesRu,
      _ => _kMonthNamesEn,
    }[month];

String _monthAbbrev(int month, String languageCode) => switch (languageCode) {
      'tr' => _kMonthAbbrevTr,
      'de' => _kMonthAbbrevDe,
      'es' => _kMonthAbbrevEs,
      'ja' => _kMonthAbbrevJa,
      'pt' => _kMonthAbbrevPt,
      'fr' => _kMonthAbbrevFr,
      'ru' => _kMonthAbbrevRu,
      _ => _kMonthAbbrevEn,
    }[month];

List<String> _weekdayLabels(String languageCode) => switch (languageCode) {
      'tr' => _kWeekdaysTr,
      'de' => _kWeekdaysDe,
      'es' => _kWeekdaysEs,
      'ja' => _kWeekdaysJa,
      'pt' => _kWeekdaysPt,
      'fr' => _kWeekdaysFr,
      'ru' => _kWeekdaysRu,
      _ => _kWeekdaysEn,
    };

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Günlük Bulmacalar takvimi — ay bazlı ilerleme, arşiv oynama ve madalyalar.
class DailyPuzzleCalendarPage extends StatefulWidget {
  const DailyPuzzleCalendarPage({super.key});

  @override
  State<DailyPuzzleCalendarPage> createState() => _DailyPuzzleCalendarPageState();
}

class _DailyPuzzleCalendarPageState extends State<DailyPuzzleCalendarPage> {
  late DateTime _displayedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _displayedMonth = DateTime(now.year, now.month, 1);
    // Geçmiş tam-dolu ayların madalyalarını geriye dönük ver (ay bitiminden
    // sonra hiç günlük oynanmadıysa verilmemiş olabilir), sonra ekranı tazele.
    di.sl<DailyPuzzleService>().reconcileMedals().then((_) {
      if (mounted) setState(() {});
    });
  }

  bool get _canGoNext {
    final now = DateTime.now();
    return _displayedMonth.year < now.year ||
        (_displayedMonth.year == now.year && _displayedMonth.month < now.month);
  }

  void _changeMonth(int delta) {
    setState(() {
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month + delta, 1);
    });
  }

  Future<void> _onDayTap(DateTime date) async {
    final today = _dateOnly(DateTime.now());
    if (date.isAfter(today)) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(l10n.dailyPuzzleFutureLocked),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ));
      return;
    }

    final daily = di.sl<DailyPuzzleService>();
    final seed  = daily.seedForDate(date);
    await daily.saveActiveDailySession(seed);

    if (!mounted) return;
    await Navigator.pushNamed(context, AppRoutes.game, arguments: {
      'gridSize':   6,
      'difficulty': TakuzuDifficulty.medium.name,
      'gameMode':   GameMode.classic.name,
      'seed':       seed,
      'isDaily':    true,
    });

    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n         = AppLocalizations.of(context)!;
    final languageCode = Localizations.localeOf(context).languageCode;
    final daily        = di.sl<DailyPuzzleService>();
    final progress     = daily.monthProgress(_displayedMonth.year, _displayedMonth.month);

    return BinarixScaffold(
      title: l10n.dailyPuzzlesTitle,
      body: ListView(
        padding: const EdgeInsets.all(Spacing.lg),
        children: [
          _MonthHeader(
            month:        _displayedMonth,
            languageCode: languageCode,
            onPrev:       () => _changeMonth(-1),
            onNext:       _canGoNext ? () => _changeMonth(1) : null,
          ),
          const SizedBox(height: Spacing.md),
          _MonthProgress(progress: progress, l10n: l10n),
          const SizedBox(height: Spacing.lg),
          _CalendarGrid(
            month:        _displayedMonth,
            daily:        daily,
            languageCode: languageCode,
            onDayTap:     _onDayTap,
          ),
          const SizedBox(height: Spacing.xl),
          Text(
            l10n.dailyPuzzleMedalsSection.toUpperCase(),
            style: AppTextStyles.labelSmall.copyWith(
              letterSpacing: 1.0,
              color: Theme.of(context).brightness == Brightness.dark
                  ? ColorTokens.onSurfaceVariantDk
                  : ColorTokens.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Spacing.sm),
          _MedalsGrid(daily: daily, languageCode: languageCode),
        ],
      ),
    );
  }
}

// ── Ay başlığı (önceki/sonraki ay navigasyonu) ───────────────────────────────

class _MonthHeader extends StatelessWidget {
  final DateTime      month;
  final String        languageCode;
  final VoidCallback  onPrev;
  final VoidCallback? onNext;

  const _MonthHeader({
    required this.month,
    required this.languageCode,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final onSurface = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final onVariant = isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;

    return Row(
      children: [
        IconButton(
          onPressed: () { HapticService.instance.selectionClick(); onPrev(); },
          icon: Icon(Icons.chevron_left_rounded, color: onSurface),
        ),
        Expanded(
          child: Center(
            child: Text(
              '${_monthName(month.month, languageCode)} ${month.year}',
              style: AppTextStyles.titleMedium.copyWith(color: onSurface, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        IconButton(
          onPressed: onNext == null ? null : () { HapticService.instance.selectionClick(); onNext!(); },
          icon: Icon(
            Icons.chevron_right_rounded,
            color: onNext == null ? onVariant.withValues(alpha: 0.3) : onSurface,
          ),
        ),
      ],
    );
  }
}

// ── Aylık ilerleme metni + bar ────────────────────────────────────────────────

class _MonthProgress extends StatelessWidget {
  final ({int completed, int total}) progress;
  final AppLocalizations             l10n;

  const _MonthProgress({required this.progress, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final onSurface = isDark ? ColorTokens.onSurfaceDk  : ColorTokens.onSurface;
    final sunken    = isDark ? ColorTokens.surfaceSunkenDk : ColorTokens.surfaceSunken;
    final primary   = isDark ? ColorTokens.primaryDk    : ColorTokens.primary;
    final ratio     = progress.total == 0 ? 0.0 : progress.completed / progress.total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.dailyPuzzleMonthProgress(progress.completed, progress.total),
          style: AppTextStyles.bodyMedium.copyWith(color: onSurface, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: Spacing.sm),
        ClipRRect(
          borderRadius: Spacing.brXs,
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: sunken,
            valueColor: AlwaysStoppedAnimation<Color>(primary),
          ),
        ),
      ],
    );
  }
}

// ── Takvim ızgarası ────────────────────────────────────────────────────────────

class _CalendarGrid extends StatelessWidget {
  final DateTime              month;
  final DailyPuzzleService    daily;
  final String                languageCode;
  final ValueChanged<DateTime> onDayTap;

  const _CalendarGrid({
    required this.month,
    required this.daily,
    required this.languageCode,
    required this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    final firstDay     = DateTime(month.year, month.month, 1);
    final daysInMonth  = DateTime(month.year, month.month + 1, 0).day;
    final leadingEmpty = (firstDay.weekday - DateTime.monday) % 7;
    final totalCells   = leadingEmpty + daysInMonth;
    final cellCount    = totalCells + ((7 - totalCells % 7) % 7);

    final today = _dateOnly(DateTime.now());

    return Column(
      children: [
        Row(
          children: _weekdayLabels(languageCode)
              .map((w) => Expanded(
                    child: Center(
                      child: Builder(builder: (ctx) {
                        final dk = Theme.of(ctx).brightness == Brightness.dark;
                        return Text(
                          w,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: dk ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        );
                      }),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: Spacing.sm),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cellCount,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount:  7,
            mainAxisSpacing: Spacing.xs,
            crossAxisSpacing: Spacing.xs,
          ),
          itemBuilder: (context, index) {
            final dayNum = index - leadingEmpty + 1;
            if (dayNum < 1 || dayNum > daysInMonth) {
              return const SizedBox.shrink();
            }
            final date = DateTime(month.year, month.month, dayNum);
            return _DayCell(
              day:         dayNum,
              isFuture:    date.isAfter(today),
              isToday:     date == today,
              isCompleted: daily.isCompletedOn(date),
              onTap:       () => onDayTap(date),
            );
          },
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  final int    day;
  final bool   isFuture;
  final bool   isToday;
  final bool   isCompleted;
  final VoidCallback onTap;

  const _DayCell({
    required this.day,
    required this.isFuture,
    required this.isToday,
    required this.isCompleted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final onSurface = isDark ? ColorTokens.onSurfaceDk  : ColorTokens.onSurface;
    final onVariant = isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;
    final sunken    = isDark ? ColorTokens.surfaceSunkenDk : ColorTokens.surfaceSunken;
    final primary   = isDark ? ColorTokens.primaryDk    : ColorTokens.primary;
    final success   = isDark ? ColorTokens.successColorDk : ColorTokens.successColor;

    final Color bg;
    final Color fg;
    if (isCompleted) {
      bg = success.withValues(alpha: 0.45);
      fg = onSurface;
    } else if (isFuture) {
      bg = sunken.withValues(alpha: 0.4);
      fg = onVariant.withValues(alpha: 0.4);
    } else {
      bg = sunken;
      fg = onSurface;
    }

    return GestureDetector(
      onTap: isFuture ? null : () { HapticService.instance.selectionClick(); onTap(); },
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: Spacing.brSm,
          border: isToday ? Border.all(color: primary, width: 2) : null,
        ),
        alignment: Alignment.center,
        child: isCompleted
            ? Icon(Icons.check_rounded, size: 18, color: onSurface)
            : Text('$day', style: AppTextStyles.labelMedium.copyWith(color: fg, fontWeight: isToday ? FontWeight.w800 : FontWeight.w600)),
      ),
    );
  }
}

// ── Madalyalar ─────────────────────────────────────────────────────────────────

class _MedalsGrid extends StatelessWidget {
  final DailyPuzzleService daily;
  final String             languageCode;

  const _MedalsGrid({required this.daily, required this.languageCode});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final months = List.generate(12, (i) => DateTime(now.year, now.month - i, 1));

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: months.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount:   4,
        mainAxisSpacing:  Spacing.md,
        crossAxisSpacing: Spacing.sm,
        childAspectRatio: 0.85,
      ),
      itemBuilder: (context, index) {
        final m      = months[index];
        final earned = daily.isMedalEarned(m.year, m.month);
        return _MedalTile(month: m, earned: earned, languageCode: languageCode);
      },
    );
  }
}

class _MedalTile extends StatelessWidget {
  final DateTime month;
  final bool     earned;
  final String   languageCode;

  const _MedalTile({
    required this.month,
    required this.earned,
    required this.languageCode,
  });

  @override
  Widget build(BuildContext context) {
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final onSurface = isDark ? ColorTokens.onSurfaceDk  : ColorTokens.onSurface;
    final onVariant = isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;
    final sunken    = isDark ? ColorTokens.surfaceSunkenDk : ColorTokens.surfaceSunken;
    final outline   = isDark ? ColorTokens.outlineDk    : ColorTokens.outline;
    const gold = Color(0xFFFFC107);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 48, height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: earned ? gold.withValues(alpha: 0.18) : sunken,
            border: Border.all(color: earned ? gold : outline, width: earned ? 2 : 1),
          ),
          child: Icon(Icons.military_tech_rounded, size: 26, color: earned ? gold : onSurface.withValues(alpha: 0.18)),
        ),
        const SizedBox(height: 4),
        Text(
          '${_monthAbbrev(month.month, languageCode)} ${month.year}',
          style: AppTextStyles.labelSmall.copyWith(
            color: earned ? onSurface : onVariant.withValues(alpha: 0.6),
            fontWeight: earned ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
