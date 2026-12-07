import 'package:flutter/material.dart';

import 'package:binarix/core/services/audio_service.dart';
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/theme/paper.dart';

/// Buton varyantları — "gazete kâğıdı" tasarımında yalnızca iki görünüm
/// vardır: dolu (mürekkep zemin) ve çerçeveli (kâğıt zemin + kalın kenar).
enum ChunkyButtonVariant {
  /// Dolu mürekkep.
  primary,

  /// Dolu mürekkep (eski turuncu vurgu).
  accent,

  /// Dolu mürekkep.
  success,

  /// Dolu kırmızı.
  danger,

  /// Çerçeveli.
  neutral,

  /// Çerçeveli.
  soft,
}

/// Uygulama genelindeki birincil buton.
///
/// Adı geçmişten kalma ("chunky" 3B kenar); artık düz, köşeleri hafif
/// yuvarlatılmış, kalın çerçeveli bir kâğıt butonudur. API korunmuştur.
class ChunkyButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final ChunkyButtonVariant variant;
  final IconData? icon;
  final Widget? trailing;
  final Color? iconColor;
  final bool fullWidth;
  final bool isLoading;
  final double height;
  final String? subtitle;

  const ChunkyButton({
    super.key,
    required this.label,
    required this.onTap,
    this.variant = ChunkyButtonVariant.primary,
    this.icon,
    this.trailing,
    this.iconColor,
    this.fullWidth = true,
    this.isLoading = false,
    this.height = 54,
    this.subtitle,
  });

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  bool _pressed = false;

  bool get _filled => switch (widget.variant) {
        ChunkyButtonVariant.neutral || ChunkyButtonVariant.soft => false,
        _ => true,
      };

  void _setPressed(bool value) {
    if (widget.onTap == null) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final p       = PaperPalette.of(context);
    final enabled = widget.onTap != null && !widget.isLoading;

    final Color bg;
    final Color fg;
    final Color edge;
    if (!enabled) {
      bg = Colors.transparent;
      fg = p.faint;
      edge = p.faint;
    } else if (_filled) {
      bg = widget.variant == ChunkyButtonVariant.danger ? p.red : p.ink;
      fg = p.onInk;
      edge = bg;
    } else {
      bg = Colors.transparent;
      fg = p.ink;
      edge = p.ink;
    }

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.isLoading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          ),
          const SizedBox(width: 8),
        ] else if (widget.icon != null) ...[
          Icon(widget.icon, color: enabled ? (widget.iconColor ?? fg) : fg, size: 20),
          const SizedBox(width: 8),
        ],
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(widget.label, style: PaperText.strong(fg, size: 16)),
            if (widget.subtitle != null)
              Text(widget.subtitle!, style: PaperText.monoStyle(fg, size: 11)),
          ],
        ),
        if (widget.trailing != null) ...[
          const SizedBox(width: 8),
          widget.trailing!,
        ],
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapCancel: enabled ? () => _setPressed(false) : null,
        onTapUp: enabled
            ? (_) {
                _setPressed(false);
                HapticService.instance.selectionClick();
                AudioService.instance.playButtonClick();
                widget.onTap?.call();
              }
            : null,
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1,
          duration: const Duration(milliseconds: 80),
          child: Container(
            width: widget.fullWidth ? double.infinity : null,
            height: widget.height,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: PaperMetrics.br,
              border: Border.all(color: edge, width: PaperMetrics.border),
            ),
            child: Center(
              child: FittedBox(fit: BoxFit.scaleDown, child: content),
            ),
          ),
        ),
      ),
    );
  }
}
