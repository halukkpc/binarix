import 'package:flutter/material.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/services/audio_service.dart';
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/theme/paper.dart';
import 'package:binarix/features/daily_puzzle/presentation/pages/daily_puzzle_calendar_page.dart';
import 'package:binarix/features/menu/presentation/pages/menu_page.dart';
import 'package:binarix/features/settings/presentation/pages/settings_page.dart';
import 'package:binarix/features/statistics/presentation/cubit/statistics_cubit.dart';
import 'package:binarix/features/statistics/presentation/pages/stats_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Ana shell — Oyna · Arşiv · İstatistik · Ayarlar.
///
/// Sayfalar bir [Stack] içinde canlı tutulur; sekmeler arası geçişte state
/// kaybolmaz. Oyun ekranı bu widget'ın üstüne push edilir.
class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _selected = 0;
  late final StatisticsCubit _statisticsCubit;

  /// Arşiv sekmesi her açıldığında takvimi tazelemek için artırılır.
  int _archiveRefresh = 0;

  @override
  void initState() {
    super.initState();
    _statisticsCubit = di.sl<StatisticsCubit>()..loadScores();
  }

  @override
  void dispose() {
    _statisticsCubit.close();
    super.dispose();
  }

  void _onTap(int i) {
    // Sekmeler dispose edilmediğinden, dönüşte verileri tazele.
    if (i == 1) _archiveRefresh++;
    if (i == 2) _statisticsCubit.loadScores();
    setState(() => _selected = i);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pages = <Widget>[
      const MenuPage(),
      DailyPuzzleCalendarPage(embedded: true, refreshToken: _archiveRefresh),
      BlocProvider.value(
        value: _statisticsCubit,
        child: const StatsPage(),
      ),
      const SettingsPage(),
    ];

    return Scaffold(
      bottomNavigationBar: _PaperNavBar(
        selected: _selected,
        onTap: _onTap,
        items: [
          _NavItem(Icons.grid_on_outlined, l10n.navPlay),
          _NavItem(Icons.inventory_2_outlined, l10n.navArchive),
          _NavItem(Icons.bar_chart_rounded, l10n.statisticsTab),
          _NavItem(Icons.settings_outlined, l10n.settings),
        ],
      ),
      body: Stack(
        children: [
          for (var i = 0; i < pages.length; i++)
            Offstage(
              offstage: i != _selected,
              child: TickerMode(enabled: i == _selected, child: pages[i]),
            ),
        ],
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem(this.icon, this.label);
}

class _PaperNavBar extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onTap;
  final List<_NavItem> items;

  const _PaperNavBar({
    required this.selected,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final p = PaperPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(top: BorderSide(color: p.ink, width: PaperMetrics.rule)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Semantics(
                    selected: i == selected,
                    button: true,
                    label: items[i].label,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (i == selected) return;
                        HapticService.instance.selectionClick();
                        AudioService.instance.playButtonClick();
                        onTap(i);
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            items[i].icon,
                            size: 24,
                            color: i == selected ? p.ink : p.muted,
                          ),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              items[i].label,
                              maxLines: 1,
                              style: PaperText.strong(
                                i == selected ? p.ink : p.muted,
                                size: 12.5,
                              ).copyWith(
                                fontWeight: i == selected ? FontWeight.w700 : FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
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
