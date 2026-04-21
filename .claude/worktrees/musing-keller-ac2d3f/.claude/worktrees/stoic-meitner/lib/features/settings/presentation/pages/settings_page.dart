import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/core/constants/enums.dart';
import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/sync/sync_service.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/widgets/binarix_scaffold.dart';
import 'package:binarix/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:binarix/features/auth/presentation/cubit/auth_state.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_state.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BinarixScaffold(
      title: l10n.settings,
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          final cubit = context.read<SettingsCubit>();
          return Container(
            color: ColorTokens.background,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Spacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Genel ──────────────────────────────────────────────
                  _SectionCard(
                    title: 'Genel',
                    icon: Icons.tune_rounded,
                    children: [
                      _ToggleRow(
                        icon: Icons.volume_up_rounded,
                        title: l10n.sound,
                        subtitle: l10n.soundDescription,
                        value: state.soundEnabled,
                        onChanged: (_) => cubit.toggleSound(),
                      ),
                      _Divider(),
                      _ToggleRow(
                        icon: Icons.vibration_rounded,
                        title: l10n.haptic,
                        subtitle: l10n.hapticDescription,
                        value: state.hapticEnabled,
                        onChanged: (_) => cubit.toggleHaptic(),
                      ),
                      _Divider(),
                      _ToggleRow(
                        icon: Icons.remove_red_eye_outlined,
                        title: l10n.colorBlindMode,
                        subtitle: l10n.colorBlindModeDescription,
                        value: state.colorBlindMode,
                        onChanged: (_) => cubit.toggleColorBlindMode(),
                      ),
                    ],
                  ),

                  const SizedBox(height: Spacing.md),

                  // ── Görünüm ────────────────────────────────────────────
                  _SectionCard(
                    title: 'Görünüm',
                    icon: Icons.palette_outlined,
                    children: [
                      _LabelRow(
                        icon: Icons.brightness_6_rounded,
                        label: l10n.theme,
                      ),
                      const SizedBox(height: Spacing.sm),
                      _ThemeSegment(
                        selected: state.themeMode,
                        onChanged: cubit.setThemeMode,
                      ),
                      const SizedBox(height: Spacing.md),
                      _Divider(),
                      const SizedBox(height: Spacing.md),
                      _LabelRow(
                        icon: Icons.language_rounded,
                        label: l10n.language,
                      ),
                      const SizedBox(height: Spacing.sm),
                      _LanguageSegment(
                        selected: state.locale,
                        onChanged: cubit.setLocale,
                        l10n: l10n,
                      ),
                    ],
                  ),

                  const SizedBox(height: Spacing.md),

                  // ── Hücre Sembolü ──────────────────────────────────────
                  _SectionCard(
                    title: 'Hücre Sembolü',
                    icon: Icons.grid_view_rounded,
                    children: [
                      Text(
                        'Tahtadaki değerler için görsel stil seçin',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: ColorTokens.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: Spacing.md),
                      _SymbolThemePicker(
                        selected: state.activeSymbolTheme,
                        onChanged: cubit.setSymbolTheme,
                      ),
                    ],
                  ),

                  const SizedBox(height: Spacing.md),

                  // ── Hesap ──────────────────────────────────────────────
                  _SectionCard(
                    title: 'Hesap',
                    icon: Icons.account_circle_outlined,
                    children: [
                      BlocBuilder<AuthCubit, AuthState>(
                        builder: (context, authState) {
                          if (authState is AuthLoading) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: Spacing.sm),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                  SizedBox(width: Spacing.sm),
                                  Text('Giriş yapılıyor...'),
                                ],
                              ),
                            );
                          }

                          if (authState is AuthAuthenticated) {
                            final user = authState.user;
                            return Column(
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 22,
                                      backgroundImage: user.photoUrl != null
                                          ? NetworkImage(user.photoUrl!)
                                          : null,
                                      backgroundColor: ColorTokens.primary.withValues(alpha: 0.15),
                                      child: user.photoUrl == null
                                          ? Text(
                                              user.displayName[0].toUpperCase(),
                                              style: AppTextStyles.titleMedium.copyWith(
                                                color: ColorTokens.primary,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: Spacing.sm),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            user.displayName,
                                            style: AppTextStyles.titleSmall.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: ColorTokens.onSurface,
                                            ),
                                          ),
                                          Text(
                                            user.email,
                                            style: AppTextStyles.bodySmall.copyWith(
                                              color: ColorTokens.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: Spacing.md),
                                _Divider(),
                                const SizedBox(height: Spacing.sm),
                                _ActionRow(
                                  icon: Icons.sync_rounded,
                                  label: 'Senkronize Et',
                                  subtitle: 'Verilerini bulutla eşitle',
                                  onTap: () => di.sl<SyncService>().sync(user.uid),
                                ),
                                _Divider(),
                                _ActionRow(
                                  icon: Icons.logout_rounded,
                                  label: 'Çıkış Yap',
                                  isDestructive: true,
                                  onTap: () => context.read<AuthCubit>().signOut(),
                                ),
                              ],
                            );
                          }

                          // AuthUnauthenticated / AuthInitial / AuthError
                          return _ActionRow(
                            icon: Icons.login_rounded,
                            label: 'Google ile Giriş Yap',
                            subtitle: authState is AuthError
                                ? (authState as AuthError).message
                                : 'Kampanya, başarımlar ve skorlar senkronize edilir',
                            subtitleColor: authState is AuthError
                                ? Theme.of(context).colorScheme.error
                                : null,
                            onTap: () => context.read<AuthCubit>().signInWithGoogle(),
                          );
                        },
                      ),
                    ],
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
}

// ── Section Card ──────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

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
              Icon(icon, size: 17, color: ColorTokens.primary),
              const SizedBox(width: 6),
              Text(
                title,
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w800,
                  color: ColorTokens.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: Spacing.md),
          ...children,
        ],
      ),
    );
  }
}

// ── Toggle Row ────────────────────────────────────────────────────────────────

class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: ColorTokens.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: ColorTokens.primary, size: 18),
        ),
        const SizedBox(width: Spacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: ColorTokens.onSurface,
                ),
              ),
              Text(
                subtitle,
                style: AppTextStyles.bodySmall.copyWith(
                  color: ColorTokens.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: ColorTokens.primary,
        ),
      ],
    );
  }
}

// ── Label Row ─────────────────────────────────────────────────────────────────

class _LabelRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _LabelRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: ColorTokens.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: ColorTokens.primary, size: 18),
        ),
        const SizedBox(width: Spacing.sm),
        Text(
          label,
          style: AppTextStyles.titleSmall.copyWith(
            fontWeight: FontWeight.w700,
            color: ColorTokens.onSurface,
          ),
        ),
      ],
    );
  }
}

// ── Divider ───────────────────────────────────────────────────────────────────

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      color: ColorTokens.outline.withValues(alpha: 0.5),
    );
  }
}

// ── Theme Segment ─────────────────────────────────────────────────────────────

class _ThemeSegment extends StatelessWidget {
  final ThemeMode selected;
  final ValueChanged<ThemeMode> onChanged;

  const _ThemeSegment({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ThemeChip(
          icon: Icons.light_mode_rounded,
          label: 'Açık',
          isSelected: selected == ThemeMode.light,
          onTap: () => onChanged(ThemeMode.light),
        ),
        const SizedBox(width: Spacing.sm),
        _ThemeChip(
          icon: Icons.auto_mode_rounded,
          label: 'Sistem',
          isSelected: selected == ThemeMode.system,
          onTap: () => onChanged(ThemeMode.system),
        ),
        const SizedBox(width: Spacing.sm),
        _ThemeChip(
          icon: Icons.dark_mode_rounded,
          label: 'Koyu',
          isSelected: selected == ThemeMode.dark,
          onTap: () => onChanged(ThemeMode.dark),
        ),
      ],
    );
  }
}

class _ThemeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeChip({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? ColorTokens.primary : ColorTokens.background,
            borderRadius: BorderRadius.circular(Spacing.radiusMd),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: ColorTokens.primary.withValues(alpha: 0.30),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.white : ColorTokens.onSurfaceVariant,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTextStyles.labelSmall.copyWith(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : ColorTokens.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Language Segment ──────────────────────────────────────────────────────────

class _LanguageSegment extends StatelessWidget {
  final Locale selected;
  final ValueChanged<Locale> onChanged;
  final AppLocalizations l10n;

  const _LanguageSegment({
    required this.selected,
    required this.onChanged,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _LangChip(
          label: l10n.turkish,
          flag: '🇹🇷',
          isSelected: selected.languageCode == 'tr',
          onTap: () => onChanged(const Locale('tr')),
        ),
        const SizedBox(width: Spacing.sm),
        _LangChip(
          label: l10n.english,
          flag: '🇬🇧',
          isSelected: selected.languageCode == 'en',
          onTap: () => onChanged(const Locale('en')),
        ),
      ],
    );
  }
}

class _LangChip extends StatelessWidget {
  final String label;
  final String flag;
  final bool isSelected;
  final VoidCallback onTap;

  const _LangChip({
    required this.label,
    required this.flag,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: Spacing.sm),
          decoration: BoxDecoration(
            color: isSelected ? ColorTokens.primary : ColorTokens.background,
            borderRadius: BorderRadius.circular(Spacing.radiusMd),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: ColorTokens.primary.withValues(alpha: 0.30),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(flag, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyles.labelMedium.copyWith(
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : ColorTokens.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Symbol Theme Picker ───────────────────────────────────────────────────────

class _SymbolThemePicker extends StatelessWidget {
  final GameSymbolTheme selected;
  final ValueChanged<GameSymbolTheme> onChanged;

  const _SymbolThemePicker({
    required this.selected,
    required this.onChanged,
  });

  static const _themes = [
    (GameSymbolTheme.zeroOne,   '1 ve 0',       Icons.looks_one_rounded,   '1',  '0'),
    (GameSymbolTheme.sunMoon,   'Güneş ve Ay',  Icons.wb_sunny_rounded,    '☀', '☾'),
    (GameSymbolTheme.ox,        'O ve X',        Icons.radio_button_on,     'O',  'X'),
    (GameSymbolTheme.blackWhite,'Turuncu ve Mavi', Icons.square_rounded,   '',   ''),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: Spacing.sm,
      mainAxisSpacing: Spacing.sm,
      childAspectRatio: 1.6,
      children: _themes.map((entry) {
        final (theme, label, _, sym1, sym0) = entry;
        final isSelected = theme == selected;
        final isColorBlock = theme == GameSymbolTheme.blackWhite;
        return GestureDetector(
          onTap: () => onChanged(theme),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(Spacing.sm),
            decoration: BoxDecoration(
              color: isSelected
                  ? ColorTokens.primary.withValues(alpha: 0.08)
                  : ColorTokens.background,
              borderRadius: BorderRadius.circular(Spacing.radiusMd),
              border: Border.all(
                color: isSelected ? ColorTokens.primary : ColorTokens.outline,
                width: isSelected ? 2.0 : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: AppTextStyles.labelSmall.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? ColorTokens.primary : ColorTokens.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Row(
                  children: [
                    _MiniCell(
                      symbol: sym1,
                      filled: true,
                      isSelected: isSelected,
                    ),
                    const SizedBox(width: 6),
                    _MiniCell(
                      symbol: sym0,
                      filled: !isColorBlock,
                      isSelected: isSelected,
                      overrideBg: isColorBlock ? const Color(0xFFE07B39) : null,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _MiniCell extends StatelessWidget {
  final String symbol;
  final bool filled;
  final bool isSelected;
  final Color? overrideBg;

  const _MiniCell({
    required this.symbol,
    required this.filled,
    required this.isSelected,
    this.overrideBg,
  });

  @override
  Widget build(BuildContext context) {
    final bg = overrideBg ?? (filled ? ColorTokens.primary : ColorTokens.surface);
    final hasFill = filled || overrideBg != null;
    final textColor = hasFill ? Colors.white : ColorTokens.onSurface;

    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: hasFill ? bg : ColorTokens.outline,
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: symbol.isEmpty
          ? const SizedBox.shrink()
          : Text(
              symbol,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: textColor,
                height: 1,
              ),
            ),
    );
  }
}

// ── Action Row ────────────────────────────────────────────────────────────────

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final Color? subtitleColor;
  final bool isDestructive;
  final VoidCallback onTap;

  const _ActionRow({
    required this.icon,
    required this.label,
    this.subtitle,
    this.subtitleColor,
    this.isDestructive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive
        ? Theme.of(context).colorScheme.error
        : ColorTokens.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Spacing.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: Spacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.titleSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isDestructive ? color : ColorTokens.onSurface,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: subtitleColor ?? ColorTokens.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: ColorTokens.onSurfaceVariant.withValues(alpha: 0.5),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
