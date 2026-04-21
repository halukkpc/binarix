import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';
import 'package:binarix/core/widgets/binarix_scaffold.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_state.dart';
import 'package:binarix/core/constants/enums.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BinarixScaffold(
      title: l10n.settings,
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(Spacing.md),
            children: [
              _SettingsSection(
                title: 'Görünüm',
                children: [
                  _SettingsSwitchTile(
                    icon: Icons.visibility_outlined,
                    title: 'Renk Körlüğü Modu',
                    subtitle: 'Hücreleri sembollerle belirginleştir',
                    value: state.colorBlindMode,
                    onChanged: (val) => context.read<SettingsCubit>().updateColorBlindMode(val),
                  ),
                  const Divider(indent: 50, endIndent: 16, height: 1),
                  _SettingsDropdownTile<GameSymbolTheme>(
                    icon: Icons.palette_outlined,
                    title: 'Sembol Teması',
                    value: state.activeSymbolTheme,
                    items: GameSymbolTheme.values.map((e) {
                      return DropdownMenuItem(
                        value: e,
                        child: Text(e.name.toUpperCase()),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) context.read<SettingsCubit>().updateSymbolTheme(val);
                    },
                  ),
                ],
              ),
              const SizedBox(height: Spacing.md),
              _SettingsSection(
                title: 'Oynanış',
                children: [
                  _SettingsSwitchTile(
                    icon: Icons.vibration_outlined,
                    title: 'Titreşim',
                    subtitle: 'Hatalı hamlelerde geri bildirim ver',
                    value: true, // Varsayılan değer veya Cubit'ten gelen veri
                    onChanged: (val) {
                      // Cubit tetiklenecek
                    },
                  ),
                ],
              ),
              const SizedBox(height: Spacing.md),
              _SettingsSection(
                title: 'Uygulama',
                children: [
                  _SettingsActionTile(
                    icon: Icons.info_outline_rounded,
                    title: 'Hakkında',
                    onTap: () {
                      // Hakkında sayfasına yönlendirme
                    },
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: Spacing.sm, bottom: Spacing.xs),
          child: Text(
            title.toUpperCase(),
            style: AppTextStyles.labelSmall.copyWith(
              color: ColorTokens.onSurfaceVariant.withValues(alpha: 0.6),
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: ColorTokens.surface,
            borderRadius: BorderRadius.circular(Spacing.radiusLg),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _SettingsSwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      secondary: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: ColorTokens.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: ColorTokens.primary, size: 20),
      ),
      title: Text(title, style: AppTextStyles.titleMedium.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: AppTextStyles.bodySmall.copyWith(color: ColorTokens.onSurfaceVariant)),
      value: value,
      onChanged: onChanged,
      activeColor: ColorTokens.primary,
    );
  }
}

class _SettingsDropdownTile<T> extends StatelessWidget {
  final IconData icon;
  final String title;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  const _SettingsDropdownTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: ColorTokens.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: ColorTokens.primary, size: 20),
      ),
      title: Text(title, style: AppTextStyles.titleMedium.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
      trailing: DropdownButton<T>(
        value: value,
        items: items,
        onChanged: onChanged,
        underline: const SizedBox.shrink(),
        icon: const Icon(Icons.keyboard_arrow_down_rounded),
        style: AppTextStyles.bodyMedium.copyWith(color: ColorTokens.primary, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _SettingsActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _SettingsActionTile({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: ColorTokens.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: ColorTokens.primary, size: 20),
      ),
      title: Text(title, style: AppTextStyles.titleMedium.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.chevron_right_rounded, color: ColorTokens.onSurfaceVariant),
    );
  }
}