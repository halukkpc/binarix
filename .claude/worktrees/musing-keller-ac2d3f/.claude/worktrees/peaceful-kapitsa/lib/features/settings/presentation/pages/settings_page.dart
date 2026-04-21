import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/app/routes.dart';
import 'package:binarix/core/constants/enums.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_state.dart';

// ── Sayfa renk sabitleri ──────────────────────────────────────────────────────
const _kBg        = Color(0xFFEEF1F8);
const _kBadgeBg   = Color(0xFFE3E8F5);
const _kBadgeIcon = ColorTokens.primary;

// ── URL sabitleri (gerektiğinde güncelle) ─────────────────────────────────────
const _kRateUrl    = 'https://play.google.com/store/apps/details?id=com.binarix';
const _kPrivacyUrl = 'https://binarix.app/privacy';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) {
        setState(() => _version = '${info.version} (b${info.buildNumber})');
      }
    });
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: _kBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Text(
          l10n.settings,
          style: AppTextStyles.titleLarge.copyWith(
            fontWeight: FontWeight.w800,
            color: ColorTokens.primary,
          ),
        ),
      ),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          final cubit = context.read<SettingsCubit>();

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              Spacing.md, Spacing.xs, Spacing.md, Spacing.xxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Genel & Oyun ──────────────────────────────────────────
                const _SectionHeader('GENEL & OYUN'),
                _SettingsCard(children: [
                  _SwitchRow(
                    icon: Icons.volume_up_rounded,
                    label: l10n.sound,
                    value: state.soundEnabled,
                    onChanged: (_) => cubit.toggleSound(),
                  ),
                  const _RowDivider(),
                  _SwitchRow(
                    icon: Icons.vibration_rounded,
                    label: l10n.haptic,
                    value: state.hapticEnabled,
                    onChanged: (_) => cubit.toggleHaptic(),
                  ),
                  const _RowDivider(),
                  _SwitchRow(
                    icon: Icons.remove_red_eye_outlined,
                    label: l10n.colorBlindMode,
                    value: state.colorBlindMode,
                    onChanged: (_) => cubit.toggleColorBlindMode(),
                  ),
                ]),

                const SizedBox(height: Spacing.lg),

                // ── Görünüm ───────────────────────────────────────────────
                const _SectionHeader('GÖRÜNÜM'),
                _SettingsCard(children: [
                  _ThemeSection(
                    themeMode: state.themeMode,
                    onChanged: cubit.setThemeMode,
                  ),
                ]),

                const SizedBox(height: Spacing.lg),

                // ── Tercihler & Yardım ────────────────────────────────────
                const _SectionHeader('TERCİHLER & YARDIM'),
                _SettingsCard(children: [
                  _NavRow(
                    icon: Icons.language_rounded,
                    label: l10n.language,
                    trailing: state.locale.languageCode == 'tr'
                        ? l10n.turkish
                        : l10n.english,
                    onTap: () => _showLanguagePicker(
                      context, state, cubit, l10n,
                    ),
                  ),
                  const _RowDivider(),
                  _NavRow(
                    icon: Icons.grid_view_rounded,
                    label: 'Sembol Teması',
                    trailing: _symbolName(state.activeSymbolTheme),
                    onTap: () => _showSymbolPicker(context, state, cubit),
                  ),
                  const _RowDivider(),
                  _NavRow(
                    icon: Icons.menu_book_rounded,
                    label: 'Nasıl Oynanır?',
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.tutorial),
                  ),
                ]),

                const SizedBox(height: Spacing.lg),

                // ── Hakkında ──────────────────────────────────────────────
                const _SectionHeader('HAKKINDA'),
                _SettingsCard(children: [
                  _NavRow(
                    icon: Icons.star_outline_rounded,
                    label: 'Uygulamayı Değerlendir',
                    onTap: () => _launch(_kRateUrl),
                  ),
                  const _RowDivider(),
                  _NavRow(
                    icon: Icons.privacy_tip_outlined,
                    label: 'Gizlilik Politikası',
                    trailingIcon: Icons.open_in_new_rounded,
                    onTap: () => _launch(_kPrivacyUrl),
                  ),
                  const _RowDivider(),
                  _NavRow(
                    icon: Icons.info_outline_rounded,
                    label: 'Sürüm',
                    trailing: _version,
                    onTap: () {},
                  ),
                ]),

                const SizedBox(height: Spacing.xl),
              ],
            ),
          );
        },
      ),
    );
  }

  static String _symbolName(GameSymbolTheme t) => switch (t) {
    GameSymbolTheme.zeroOne    => '1 ve 0',
    GameSymbolTheme.sunMoon    => 'Güneş & Ay',
    GameSymbolTheme.ox         => 'O ve X',
    GameSymbolTheme.blackWhite => 'Turuncu & Mavi',
  };

  // ── Dil seçici ──────────────────────────────────────────────────────────────
  void _showLanguagePicker(
    BuildContext context,
    SettingsState state,
    SettingsCubit cubit,
    AppLocalizations l10n,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Spacing.radiusXl),
        ),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Spacing.md, Spacing.sm, Spacing.md, Spacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SheetHandle(),
              const SizedBox(height: Spacing.md),
              _SheetOption(
                label: '🇹🇷  ${l10n.turkish}',
                selected: state.locale.languageCode == 'tr',
                onTap: () {
                  cubit.setLocale(const Locale('tr'));
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: Spacing.sm),
              _SheetOption(
                label: '🇬🇧  ${l10n.english}',
                selected: state.locale.languageCode == 'en',
                onTap: () {
                  cubit.setLocale(const Locale('en'));
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: Spacing.sm),
            ],
          ),
        ),
      ),
    );
  }

  // ── Sembol seçici ────────────────────────────────────────────────────────────
  void _showSymbolPicker(
    BuildContext context,
    SettingsState state,
    SettingsCubit cubit,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Spacing.radiusXl),
        ),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Spacing.md, Spacing.sm, Spacing.md, Spacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SheetHandle(),
              const SizedBox(height: Spacing.md),
              Text(
                'Sembol Teması',
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: Spacing.md),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: Spacing.sm,
                mainAxisSpacing: Spacing.sm,
                childAspectRatio: 2.2,
                children: _SymbolThemeCard.themes.map((entry) {
                  final (theme, name, s1, s0, isColor) = entry;
                  final isSelected = theme == state.activeSymbolTheme;
                  return _SymbolThemeCard(
                    theme: theme,
                    name: name,
                    sym1: s1,
                    sym0: s0,
                    isColor: isColor,
                    isSelected: isSelected,
                    onTap: () {
                      cubit.setSymbolTheme(theme);
                      Navigator.pop(context);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: Spacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Section Header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 2),
      child: Text(
        text,
        style: AppTextStyles.labelSmall.copyWith(
          color: const Color(0xFF8890AA),
          fontWeight: FontWeight.w700,
          letterSpacing: 0.9,
        ),
      ),
    );
  }
}

// ── Settings Card ─────────────────────────────────────────────────────────────

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Spacing.radiusLg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

// ── Row Divider ───────────────────────────────────────────────────────────────

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(left: 56),
      child: Divider(height: 1, color: Color(0xFFEEF0F6)),
    );
  }
}

// ── Icon Badge ────────────────────────────────────────────────────────────────

class _IconBadge extends StatelessWidget {
  final IconData icon;
  const _IconBadge(this.icon);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: _kBadgeBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 20, color: _kBadgeIcon),
    );
  }
}

// ── Switch Row ────────────────────────────────────────────────────────────────

class _SwitchRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(Spacing.radiusLg),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: 10,
        ),
        child: Row(
          children: [
            _IconBadge(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1F36),
                ),
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              thumbColor: WidgetStateProperty.all(Colors.white),
              trackColor: WidgetStateProperty.resolveWith((states) {
                return states.contains(WidgetState.selected)
                    ? ColorTokens.primary
                    : const Color(0xFFD0D5E8);
              }),
              trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Theme Section ─────────────────────────────────────────────────────────────

class _ThemeSection extends StatelessWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onChanged;

  const _ThemeSection({required this.themeMode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tema',
            style: AppTextStyles.labelMedium.copyWith(
              color: const Color(0xFF8890AA),
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 10),
          Row(children: [
            _ThemeTile(
              icon: Icons.light_mode_rounded,
              label: 'Açık',
              selected: themeMode == ThemeMode.light,
              onTap: () => onChanged(ThemeMode.light),
            ),
            const SizedBox(width: 8),
            _ThemeTile(
              icon: Icons.dark_mode_rounded,
              label: 'Koyu',
              selected: themeMode == ThemeMode.dark,
              onTap: () => onChanged(ThemeMode.dark),
            ),
            const SizedBox(width: 8),
            _ThemeTile(
              icon: Icons.auto_mode_rounded,
              label: 'Sistem',
              selected: themeMode == ThemeMode.system,
              onTap: () => onChanged(ThemeMode.system),
            ),
          ]),
        ],
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? ColorTokens.primary : const Color(0xFFF0F2F9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 22,
                color: selected ? Colors.white : const Color(0xFF8890AA),
              ),
              const SizedBox(height: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : const Color(0xFF8890AA),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Nav Row ───────────────────────────────────────────────────────────────────

class _NavRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? trailing;
  final IconData? trailingIcon;
  final VoidCallback onTap;

  const _NavRow({
    required this.icon,
    required this.label,
    this.trailing,
    this.trailingIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Spacing.radiusLg),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: 12,
        ),
        child: Row(
          children: [
            _IconBadge(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1F36),
                ),
              ),
            ),
            if (trailing != null) ...[
              Text(
                trailing!,
                style: AppTextStyles.bodySmall.copyWith(
                  color: const Color(0xFF8890AA),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 4),
            ],
            Icon(
              trailingIcon ?? Icons.chevron_right_rounded,
              size: 20,
              color: const Color(0xFFB0B8D0),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Bottom Sheet Widgets ──────────────────────────────────────────────────────

class _SheetHandle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: const Color(0xFFD0D5E8),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _SheetOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SheetOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: selected
              ? ColorTokens.primary.withValues(alpha: 0.10)
              : const Color(0xFFF5F6FB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? ColorTokens.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? ColorTokens.primary
                      : const Color(0xFF1A1F36),
                ),
              ),
            ),
            if (selected)
              Icon(
                Icons.check_rounded,
                size: 18,
                color: ColorTokens.primary,
              ),
          ],
        ),
      ),
    );
  }
}

// ── Symbol Theme Card ─────────────────────────────────────────────────────────

class _SymbolThemeCard extends StatelessWidget {
  final GameSymbolTheme theme;
  final String name;
  final String sym1;
  final String sym0;
  final bool isColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _SymbolThemeCard({
    required this.theme,
    required this.name,
    required this.sym1,
    required this.sym0,
    required this.isColor,
    required this.isSelected,
    required this.onTap,
  });

  static const themes = [
    (GameSymbolTheme.zeroOne,    '1 ve 0',         '1', '0', false),
    (GameSymbolTheme.sunMoon,    'Güneş & Ay',     '☀', '☾', false),
    (GameSymbolTheme.ox,         'O ve X',          'O', 'X', false),
    (GameSymbolTheme.blackWhite, 'Turuncu & Mavi',  '',  '',  true),
  ];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? ColorTokens.primary.withValues(alpha: 0.08)
              : const Color(0xFFF5F6FB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? ColorTokens.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            _MiniCell(symbol: sym1, bg: ColorTokens.primary, textColor: Colors.white),
            const SizedBox(width: 6),
            _MiniCell(
              symbol: sym0,
              bg: isColor ? const Color(0xFFE07B39) : const Color(0xFFD8DCF0),
              textColor: isColor ? Colors.white : const Color(0xFF1A1F36),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? ColorTokens.primary
                      : const Color(0xFF8890AA),
                ),
              ),
            ),
            if (isSelected)
              Icon(Icons.check_rounded, size: 16, color: ColorTokens.primary),
          ],
        ),
      ),
    );
  }
}

class _MiniCell extends StatelessWidget {
  final String symbol;
  final Color bg;
  final Color textColor;

  const _MiniCell({
    required this.symbol,
    required this.bg,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      alignment: Alignment.center,
      child: symbol.isEmpty
          ? const SizedBox.shrink()
          : Text(
              symbol,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: textColor,
                height: 1,
              ),
            ),
    );
  }
}
