import 'package:flutter/material.dart';

import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';

/// Ayarlar ekranı satırı — renkli kare ikon + başlık/altyazı + sağda toggle.
///
/// [onChanged] verilirse satıra dokunmak da değeri tersine çevirir.
class SettingsRow extends StatelessWidget {
  final IconData? icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  const SettingsRow({
    super.key,
    required this.title,
    required this.value,
    this.icon,
    this.iconColor,
    this.subtitle,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      borderRadius: Spacing.brLg,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.sm, horizontal: Spacing.md),
        child: Row(
          children: [
            if (icon != null) ...[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor!.withValues(alpha: 0.16),
                  borderRadius: Spacing.brSm,
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: Spacing.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: AppTextStyles.titleSmall.copyWith(color: cs.onSurface)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: AppTextStyles.bodySmall.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: Spacing.sm),
            Switch.adaptive(
              value: value,
              onChanged: onChanged,
              activeThumbColor: cs.primary,
            ),
          ],
        ),
      ),
    );
  }
}
