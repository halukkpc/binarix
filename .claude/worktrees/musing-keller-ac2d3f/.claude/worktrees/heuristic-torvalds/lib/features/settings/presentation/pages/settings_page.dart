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
import 'package:binarix/features/tutorial/tutorial_page.dart';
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
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              Spacing.md, Spacing.md, Spacing.md, Spacing.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Genel ──────────────────────────────────────────────────
                _SettingsCard(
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
                    _CardDivider(),
                    _ToggleRow(
                      icon: Icons.vibration_rounded,
                      title: l10n.haptic,
                      subtitle: l10n.hapticDescription,
                      value: state.hapticEnabled,
                      onChanged: (_) => cubit.toggleHaptic(),
                    ),
                    _CardDivider(),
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

                // ── Görünüm ────────────────────────────────────────────────
                _SettingsCard(
                  title: 'Görünüm',
                  icon: Icons.palette_outlined,
                  children: [
                    _SubLabel(
                      icon: Icons.brightness_6_rounded,
                      label: l10n.theme,
                    ),
                    const SizedBox(height: Spacing.sm),
                    SegmentedButton<ThemeMode>(
                      style: SegmentedButton.styleFrom(
                        selectedBackgroundColor: ColorTokens.primary,
                        selectedForegroundColor: Colors.white,
                        foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_rounded, size: 16),
                          label: Text('Açık'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: Icon(Icons.auto_mode_rounded, size: 16),
                          label: Text('Sistem'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_rounded, size: 16),
                          label: Text('Koyu'),
                        ),
                      ],
                      selected: {state.themeMode},
                      onSelectionChanged: (s) => cubit.setThemeMode(s.first),
                    ),
                    const SizedBox(height: Spacing.md),
                    _CardDivider(),
                    const SizedBox(height: Spacing.md),
                    _SubLabel(
                      icon: Icons.language_rounded,
                      label: l10n.language,
                    ),
                    const SizedBox(height: Spacing.sm),
                    SegmentedButton<String>(
                      style: SegmentedButton.styleFrom(
                        selectedBackgroundColor: ColorTokens.primary,
                        selectedForegroundColor: Colors.white,
                        foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                      segments: [
                        ButtonSegment(
                          value: 'tr',
                          label: Text('🇹🇷  ${l10n.turkish}'),
                        ),
                        ButtonSegment(
                          value: 'en',
                          label: Text('🇬🇧  ${l10n.english}'),
                        ),
                      ],
                      selected: {state.locale.languageCode},
                      onSelectionChanged: (s) => cubit.setLocale(Locale(s.first)),
                    ),
                  ],
                ),

                const SizedBox(height: Spacing.md),

                // ── Hücre Sembolü ──────────────────────────────────────────
                _SettingsCard(
                  title: 'Hücre Sembolü',
                  icon: Icons.grid_view_rounded,
                  children: [
                    Text(
                      'Tahtadaki değerler için görsel stil seçin',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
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

                // ── Hesap ──────────────────────────────────────────────────
                _SettingsCard(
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
                                  width: 18,
                                  height: 18,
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
                                    backgroundColor:
                                        ColorTokens.primary.withValues(alpha: 0.12),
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
                                          ),
                                        ),
                                        Text(
                                          user.email,
                                          style: AppTextStyles.bodySmall.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: Spacing.md),
                              _CardDivider(),
                              _ActionRow(
                                icon: Icons.sync_rounded,
                                label: 'Senkronize Et',
                                subtitle: 'Verilerini bulutla eşitle',
                                onTap: () => di.sl<SyncService>().sync(user.uid),
                              ),
                              _CardDivider(),
                              _ActionRow(
                                icon: Icons.logout_rounded,
                                label: 'Çıkış Yap',
                                isDestructive: true,
                                onTap: () => context.read<AuthCubit>().signOut(),
                              ),
                            ],
                          );
                        }

                        return _ActionRow(
                          icon: Icons.login_rounded,
                          label: 'Google ile Giriş Yap',
                          subtitle: authState is AuthError
                              ? (authState as AuthError).message
                              : 'Başarımlar ve skorlar senkronize edilir',
                          subtitleColor: authState is AuthError
                              ? Theme.of(context).colorScheme.error
                              : null,
                          onTap: () =>
                              context.read<AuthCubit>().signInWithGoogle(),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: Spacing.md),

                // ── Rehber ────────────────────────────────────────────────
                _SettingsCard(
                  title: 'Rehber',
                  icon: Icons.help_outline_rounded,
                  children: [
                    _ActionRow(
                      icon: Icons.menu_book_rounded,
                      label: 'Rehberi Aç',
                      subtitle: 'Oyun kurallarını ve ipuçlarını görüntüle',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const TutorialPage(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Settings Card ─────────────────────────────────────────────────────────────

class _SettingsCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SettingsCard({
    required this.title,
    required this.icon,
    required this.children,
  });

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
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: ColorTokens.primary),
              const SizedBox(width: Spacing.sm),
              Text(
                title,
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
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

// ── Sub Label ─────────────────────────────────────────────────────────────────

class _SubLabel extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SubLabel({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 15, color: cs.onSurfaceVariant),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTextStyles.labelMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: cs.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

// ── Card Divider ──────────────────────────────────────────────────────────────

class _CardDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.6),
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
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: cs.onSurfaceVariant),
          const SizedBox(width: Spacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.titleSmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: cs.onSurfaceVariant,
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
    (GameSymbolTheme.zeroOne,    '1 ve 0',         '1',  '0',  false),
    (GameSymbolTheme.sunMoon,    'Güneş ve Ay',    '☀',  '☾',  false),
    (GameSymbolTheme.ox,         'O ve X',          'O',  'X',  false),
    (GameSymbolTheme.blackWhite, 'Turuncu & Mavi',  '',   '',   true),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: Spacing.sm,
      mainAxisSpacing: Spacing.sm,
      childAspectRatio: 1.7,
      children: _themes.map((entry) {
        final (theme, label, sym1, sym0, isColorBlock) = entry;
        final isSelected = theme == selected;
        final cs = Theme.of(context).colorScheme;

        return GestureDetector(
          onTap: () => onChanged(theme),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(Spacing.sm),
            decoration: BoxDecoration(
              color: isSelected
                  ? ColorTokens.primary.withValues(alpha: 0.08)
                  : cs.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(Spacing.radiusMd),
              border: Border.all(
                color: isSelected ? ColorTokens.primary : cs.outlineVariant,
                width: isSelected ? 1.5 : 1,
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
                    color: isSelected
                        ? ColorTokens.primary
                        : cs.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Row(
                  children: [
                    _MiniCell(
                      symbol: sym1,
                      filled: true,
                      isColorBlock: isColorBlock,
                    ),
                    const SizedBox(width: 6),
                    _MiniCell(
                      symbol: sym0,
                      filled: false,
                      isColorBlock: isColorBlock,
                      overrideBg: isColorBlock
                          ? const Color(0xFFE07B39)
                          : null,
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

// ── Mini Cell ─────────────────────────────────────────────────────────────────

class _MiniCell extends StatelessWidget {
  final String symbol;
  final bool filled;
  final bool isColorBlock;
  final Color? overrideBg;

  const _MiniCell({
    required this.symbol,
    required this.filled,
    this.isColorBlock = false,
    this.overrideBg,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // isColorBlock + filled=true → mavi (primary) blok
    // isColorBlock + overrideBg → turuncu blok
    final bg = overrideBg ??
        (filled ? ColorTokens.primary : cs.surfaceContainerHighest);
    final hasFill = filled || overrideBg != null;
    final textColor = hasFill ? Colors.white : cs.onSurface;

    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: hasFill ? bg : cs.outlineVariant,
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
    final cs = Theme.of(context).colorScheme;
    final color = isDestructive ? cs.error : ColorTokens.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Spacing.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: Spacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.titleSmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDestructive ? color : cs.onSurface,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: subtitleColor ?? cs.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: cs.onSurfaceVariant.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}
