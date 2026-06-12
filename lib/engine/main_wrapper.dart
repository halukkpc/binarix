import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/widgets/atoms/pressable_scale.dart';
import 'package:binarix/features/achievements/presentation/pages/achievements_page.dart';
import 'package:binarix/features/menu/presentation/pages/menu_page.dart';
import 'package:binarix/features/profile/presentation/pages/profile_page.dart';
import 'package:binarix/features/settings/presentation/pages/settings_page.dart';
import 'package:binarix/features/statistics/presentation/cubit/statistics_cubit.dart';
import 'package:binarix/features/statistics/presentation/pages/statistics_page.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/text_styles.dart';

/// Ana shell — bulmaca ekranı dışındaki tüm sekmeleri barındırır.
///
/// [IndexedStack] sayfa durumlarını canlı tutar; sekmeler arası geçişte
/// kaybedilen state yoktur. Oyun ekranı bu widget'ın üstüne push edilir.
class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _selectedIndex = 2; // Başlangıç: Ana ekran (ortadaki sekme)
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      BlocProvider(
        create: (_) => di.sl<StatisticsCubit>()..loadScores(),
        child: const StatisticsPage(),
      ),
      const AchievementsPage(),
      const MenuPage(),
      const ProfilePage(),
      const SettingsPage(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: ColorTokens.background,
      bottomNavigationBar: _BottomNav(
        selectedIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        l10n: l10n,
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
    );
  }
}

// ── Alt navigasyon çubuğu ─────────────────────────────────────

class _BottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final AppLocalizations l10n;

  const _BottomNav({
    required this.selectedIndex,
    required this.onTap,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      _NavItem(icon: Icons.grid_view_outlined,        activeIcon: Icons.grid_view_rounded,     label: l10n.statisticsTab),
      _NavItem(icon: Icons.emoji_events_outlined,     activeIcon: Icons.emoji_events_rounded,  label: l10n.achievements, hasBadge: true),
      _NavItem(icon: Icons.home_outlined,             activeIcon: Icons.home,                  label: l10n.navHome),
      _NavItem(icon: Icons.person_outline_rounded,    activeIcon: Icons.person_rounded,        label: l10n.profile),
      _NavItem(icon: Icons.settings_outlined,         activeIcon: Icons.settings_rounded,      label: l10n.settings),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: ColorTokens.surface,
        border: Border(top: BorderSide(color: ColorTokens.outline)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: List.generate(items.length, (i) {
            final isSelected = i == selectedIndex;
            final item = items[i];

            final iconCircle = Container(
              width:  44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? null : ColorTokens.cellEmpty,
                gradient: isSelected
                    ? const LinearGradient(
                        begin:  Alignment.topCenter,
                        end:    Alignment.bottomCenter,
                        colors: [ColorTokens.primary, ColorTokens.primaryDark],
                      )
                    : null,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: ColorTokens.primaryDark.withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                isSelected ? item.activeIcon : item.icon,
                color: isSelected ? ColorTokens.onPrimaryDk : ColorTokens.onSurfaceVariant,
                size: 22,
              ),
            );

            return Expanded(
              child: PressableScale(
                scaleFactor: 0.92,
                onTap: () => onTap(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      item.hasBadge
                          ? Stack(
                              clipBehavior: Clip.none,
                              children: [
                                iconCircle,
                                Positioned(
                                  top:   -2,
                                  right: -2,
                                  child: Container(
                                    width:  10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      shape:  BoxShape.circle,
                                      color:  Colors.amber.shade600,
                                      border: Border.all(color: ColorTokens.surface, width: 1.5),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : iconCircle,
                      const SizedBox(height: 4),
                      Text(
                        item.label,
                        style: AppTextStyles.labelSmall.copyWith(
                          fontSize:   10,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                          color: isSelected
                              ? ColorTokens.primaryDark
                              : ColorTokens.onSurfaceVariant.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String   label;
  final bool     hasBadge;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.hasBadge = false,
  });
}
