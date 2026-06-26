import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/widgets/atoms/chunky_button.dart';
import 'package:binarix/features/menu/presentation/pages/menu_page.dart';
import 'package:binarix/features/profile/presentation/pages/profile_page.dart';
import 'package:binarix/features/settings/presentation/pages/settings_page.dart';
import 'package:binarix/features/statistics/presentation/cubit/statistics_cubit.dart';
import 'package:binarix/features/statistics/presentation/pages/stats_achievements_page.dart';
import 'package:binarix/features/tutorial/tutorial_bloc.dart';
import 'package:binarix/features/tutorial/tutorial_event.dart';
import 'package:binarix/features/tutorial/tutorial_kind.dart';
import 'package:binarix/core/services/audio_service.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';

/// Ana shell — bulmaca ekranı dışındaki tüm sekmeleri barındırır.
///
/// [IndexedStack] sayfa durumlarını canlı tutar; sekmeler arası geçişte
/// kaybedilen state yoktur. Oyun ekranı bu widget'ın üstüne push edilir.
///
/// Alt navigasyonda 5 görsel slot var ama yalnızca 4 gerçek sayfa: "Eğitmen"
/// slotu bir sayfa değil, doğrudan tutorial overlay'ini tetikleyen bir
/// eylem butonudur — bu yüzden [_pages] listesinde karşılığı yoktur.
class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _selectedPage = 1; // Başlangıç: Ana ekran (sayfa indeksi, nav slotu değil)
  late final List<Widget> _pages;
  late final StatisticsCubit _statisticsCubit;

  @override
  void initState() {
    super.initState();
    _statisticsCubit = di.sl<StatisticsCubit>()..loadScores();
    _pages = [
      BlocProvider.value(
        value: _statisticsCubit,
        child: const StatsAchievementsPage(),
      ),
      const MenuPage(),
      const ProfilePage(),
      const SettingsPage(),
    ];
  }

  // Alt navigasyondaki "Eğitmen" slotu (nav index 1) bir sayfa olmadığından
  // nav index ↔ sayfa index eşlemesi 1:1 değil; bu slotu atlayarak kaydırır.
  int _pageIndexForNav(int navIndex) => navIndex == 0 ? 0 : navIndex - 1;
  int _navIndexForPage(int pageIndex) => pageIndex == 0 ? 0 : pageIndex + 1;

  void _onNavTap(int navIndex) {
    if (navIndex == 1) {
      // Eğitmen — Binarix / Binarix+ eğitimlerinden birini seçtirir, sayfa değiştirmez.
      _showTutorialPicker();
      return;
    }
    final pageIndex = _pageIndexForNav(navIndex);
    // İstatistik/Başarım sekmesi [IndexedStack] benzeri yapıda asla
    // dispose edilmediğinden, ilk açılıştan sonra tamamlanan
    // bulmacalar eski (önbellekteki) veriyle gösterilmeye devam
    // ederdi — sekmeye her dönüşte skorları tazele.
    if (pageIndex == 0) _statisticsCubit.loadScores();
    setState(() => _selectedPage = pageIndex);
  }

  void _showTutorialPicker() {
    final l10n    = AppLocalizations.of(context)!;
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final bloc    = context.read<TutorialBloc>();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? ColorTokens.surfaceDk : ColorTokens.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Spacing.radiusXl)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, Spacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 36, height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? ColorTokens.outlineDk : ColorTokens.outline,
                    borderRadius: Spacing.brXs,
                  ),
                ),
              ),
              const SizedBox(height: Spacing.md),
              Text(
                l10n.tutorialChooseKind,
                style: AppTextStyles.titleSmall.copyWith(
                  color: isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface,
                ),
              ),
              const SizedBox(height: Spacing.md),
              ChunkyButton(
                label:   'Binarix',
                variant: ChunkyButtonVariant.primary,
                onTap: () {
                  Navigator.pop(sheetCtx);
                  bloc.add(const TutorialStarted(force: true, kind: TutorialKind.classic, startPage: 1));
                },
              ),
              const SizedBox(height: Spacing.sm),
              ChunkyButton(
                label:   'Binarix+',
                variant: ChunkyButtonVariant.accent,
                onTap: () {
                  Navigator.pop(sheetCtx);
                  bloc.add(const TutorialStarted(force: true, kind: TutorialKind.plus, startPage: 1));
                },
              ),
              const SizedBox(height: Spacing.sm),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n   = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      // Açık temada arka plan [SoftBubbleBackground] tarafından sağlanır.
      backgroundColor: isDark ? ColorTokens.backgroundDk : Colors.transparent,
      bottomNavigationBar: _BottomNav(
        selectedIndex: _navIndexForPage(_selectedPage),
        onTap: _onNavTap,
        l10n: l10n,
      ),
      body: Stack(
        children: List.generate(_pages.length, (i) =>
          AnimatedOpacity(
            opacity:  i == _selectedPage ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 200),
            curve:    Curves.easeIn,
            child: IgnorePointer(
              ignoring: i != _selectedPage,
              child: _pages[i],
            ),
          ),
        ),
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

  static const double _btnSize  = 56;
  static const double _edge     = 4;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final items = [
      _NavItem(icon: Icons.grid_view_rounded,   label: l10n.navStatsAchievements),
      _NavItem(icon: Icons.school_rounded,       label: l10n.navTutorial),
      _NavItem(icon: Icons.home_rounded,         label: l10n.navHome),
      _NavItem(icon: Icons.person_rounded,       label: l10n.profile),
      _NavItem(icon: Icons.settings_rounded,     label: l10n.settings),
    ];

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(items.length, (i) {
              final isSelected = i == selectedIndex;
              final item       = items[i];

              final surface = isSelected
                  ? (isDark ? ColorTokens.primaryDk    : ColorTokens.primary)
                  : (isDark ? ColorTokens.surfaceSunkenDk : ColorTokens.surfaceSunken);
              final edge = isSelected
                  ? (isDark ? ColorTokens.primaryDarkDk : ColorTokens.primaryDark)
                  : (isDark ? ColorTokens.outlineDk     : ColorTokens.outline);
              final iconColor = isSelected
                  ? (isDark ? ColorTokens.onPrimaryDk : ColorTokens.onPrimary)
                  : (isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant);
              final labelColor = isSelected
                  ? (isDark ? ColorTokens.primaryDk    : ColorTokens.primaryDark)
                  : (isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant);

              return Expanded(
                child: _ChunkyCircleButton(
                  icon:       item.icon,
                  label:      item.label,
                  size:       _btnSize,
                  edgeDepth:  _edge,
                  surface:    surface,
                  edge:       edge,
                  iconColor:  iconColor,
                  labelColor: labelColor,
                  onTap:      () => onTap(i),
                ),
              );
            }),
        ),
      ),
    );
  }
}

class _ChunkyCircleButton extends StatefulWidget {
  final IconData icon;
  final String   label;
  final double   size;
  final double   edgeDepth;
  final Color    surface;
  final Color    edge;
  final Color    iconColor;
  final Color    labelColor;
  final VoidCallback onTap;

  const _ChunkyCircleButton({
    required this.icon,
    required this.label,
    required this.size,
    required this.edgeDepth,
    required this.surface,
    required this.edge,
    required this.iconColor,
    required this.labelColor,
    required this.onTap,
  });

  @override
  State<_ChunkyCircleButton> createState() => _ChunkyCircleButtonState();
}

class _ChunkyCircleButtonState extends State<_ChunkyCircleButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown:   (_) => setState(() => _pressed = true),
      onTapUp:     (_) {
        setState(() => _pressed = false);
        AudioService.instance.playButtonClick();
        widget.onTap();
      },
      onTapCancel: ()  => setState(() => _pressed = false),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width:  widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: widget.edge,
              shape: BoxShape.circle,
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 80),
              curve: Curves.easeOut,
              margin: EdgeInsets.only(bottom: _pressed ? 0 : widget.edgeDepth),
              decoration: BoxDecoration(
                color:  widget.surface,
                shape:  BoxShape.circle,
              ),
              child: Icon(widget.icon, color: widget.iconColor, size: 24),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.label,
            textAlign: TextAlign.center,
            maxLines:  2,
            overflow:  TextOverflow.ellipsis,
            style: AppTextStyles.labelSmall.copyWith(
              fontSize:   10,
              fontWeight: FontWeight.w600,
              color:      widget.labelColor,
              height:     1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String   label;

  const _NavItem({required this.icon, required this.label});
}
