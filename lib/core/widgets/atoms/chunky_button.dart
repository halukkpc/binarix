import 'package:flutter/material.dart';

import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';

/// [ChunkyButton] renk varyantı — yüzey ve "edge" (alt kenar) rengini belirler.
enum ChunkyButtonVariant {
  /// Mavi — örn. "Resume" / ikincil aksiyon.
  primary,

  /// Turuncu — ana CTA.
  accent,

  /// Yeşil — "Check" / onay.
  success,

  /// Kırmızı — "Give up" / yıkıcı aksiyon.
  danger,

  /// Yüzey rengi + nötr kenarlık — düşük vurgulu aksiyon.
  neutral,

  /// Açık lavanta — seçili olmayan seçenek kartları (örn. zorluk seçici).
  soft,
}

/// Duolingo tarzı "chunky/tactile" 3D buton.
///
/// Düz renkli yüzey + altında daha koyu bir "edge" şeridi bulunur. Basılı
/// haldeyken yüzey aşağı kayar ve edge'i kapatır — fiziksel bir tuşa basma
/// hissi verir.
class ChunkyButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final ChunkyButtonVariant variant;
  final IconData? icon;
  final bool fullWidth;
  final bool isLoading;
  final double height;
  /// Etiketin altında küçük bir ikinci satır (örn. ızgara boyutu).
  final String? subtitle;

  const ChunkyButton({
    super.key,
    required this.label,
    required this.onTap,
    this.variant = ChunkyButtonVariant.primary,
    this.icon,
    this.fullWidth = true,
    this.isLoading = false,
    this.height = 56,
    this.subtitle,
  });

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  static const double _edgeDepth = 4;

  bool _pressed = false;

  ({Color surface, Color edge, Color onSurface}) _colors(bool isDark) {
    switch (widget.variant) {
      case ChunkyButtonVariant.primary:
        return (
          surface: isDark ? ColorTokens.primaryDk : ColorTokens.primary,
          edge: isDark ? ColorTokens.primaryDarkDk : ColorTokens.primaryDark,
          onSurface: isDark ? ColorTokens.onPrimaryDk : ColorTokens.onPrimary,
        );
      case ChunkyButtonVariant.accent:
        return (
          surface: isDark ? ColorTokens.accentDk : ColorTokens.accent,
          edge: isDark ? ColorTokens.accentDarkDk : ColorTokens.accentDark,
          onSurface: isDark ? ColorTokens.onAccentDk : ColorTokens.onAccent,
        );
      case ChunkyButtonVariant.success:
        return (
          surface: isDark ? ColorTokens.successColorDk : ColorTokens.successColor,
          edge: isDark ? ColorTokens.successDarkDk : ColorTokens.successDark,
          onSurface: Colors.white,
        );
      case ChunkyButtonVariant.danger:
        return (
          surface: isDark ? ColorTokens.errorDk : ColorTokens.error,
          edge: isDark ? ColorTokens.errorDarkDk : ColorTokens.errorDark,
          onSurface: Colors.white,
        );
      case ChunkyButtonVariant.neutral:
        return (
          surface: isDark ? ColorTokens.surfaceDk : ColorTokens.surface,
          edge: isDark ? ColorTokens.outlineDk : ColorTokens.outline,
          onSurface: isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface,
        );
      case ChunkyButtonVariant.soft:
        return (
          surface: isDark ? ColorTokens.primaryLightDk : ColorTokens.primaryLight,
          edge: isDark ? ColorTokens.outlineDk : ColorTokens.outline,
          onSurface: isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface,
        );
    }
  }

  void _setPressed(bool value) {
    if (widget.onTap == null) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final enabled = widget.onTap != null && !widget.isLoading;

    // Devre dışı / yükleniyor — düz dolgu, edge yok, basma yok.
    if (!enabled) {
      final bg = isDark ? ColorTokens.buttonInactiveDk : ColorTokens.buttonInactive;
      final fg = isDark ? ColorTokens.buttonTextInactiveDk : ColorTokens.buttonTextInactive;

      return Container(
        width: widget.fullWidth ? double.infinity : null,
        height: widget.height,
        decoration: BoxDecoration(color: bg, borderRadius: Spacing.brPill),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.isLoading) ...[
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                  ),
                  const SizedBox(width: Spacing.sm),
                ] else if (widget.icon != null) ...[
                  Icon(widget.icon, color: fg, size: 22),
                  const SizedBox(width: Spacing.sm),
                ],
                Text(widget.label, style: AppTextStyles.buttonLabel.copyWith(color: fg)),
              ],
            ),
          ),
        ),
      );
    }

    final colors = _colors(isDark);

    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) {
        _setPressed(false);
        HapticService.instance.selectionClick();
        widget.onTap?.call();
      },
      child: Container(
        width: widget.fullWidth ? double.infinity : null,
        height: widget.height,
        decoration: BoxDecoration(color: colors.edge, borderRadius: Spacing.brPill),
        child: Column(
          children: [
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 80),
                curve: Curves.easeOut,
                margin: EdgeInsets.only(bottom: _pressed ? 0 : _edgeDepth),
                decoration: BoxDecoration(color: colors.surface, borderRadius: Spacing.brPill),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.icon != null) ...[
                          Icon(widget.icon, color: colors.onSurface, size: 22),
                          const SizedBox(width: Spacing.sm),
                        ],
                        if (widget.subtitle == null)
                          Text(
                            widget.label,
                            style: AppTextStyles.buttonLabel.copyWith(color: colors.onSurface),
                          )
                        else
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.label,
                                style: AppTextStyles.titleSmall.copyWith(
                                  color:      colors.onSurface,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.subtitle!,
                                style: AppTextStyles.labelSmall.copyWith(
                                  color:      colors.onSurface.withValues(alpha: 0.7),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
