import 'package:flutter/material.dart';

import 'package:binarix/core/painters/felt_painter.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';

/// Buton boyutu.
enum ButtonSize {
  /// 48dp yükseklik, esnek genişlik.
  normal,

  /// 56dp yükseklik, tam genişlik.
  large,
}

/// Keçe dokulu, animasyonlu uygulama butonu.
///
/// Aktif  : Steel Blue keçe doku + beyaz metin + hafif gölge
/// Pasif  : #D5DAE0 keçe doku + koyu gri metin
/// Basılı : scale 0.96 + inset shadow efekti
///
/// Animasyonlar:
/// - Basma    : 150ms scale geçişi
/// - Durum değişimi : 200ms renk geçişi (AnimatedContainer)
class AppButton extends StatefulWidget {
  final String       label;
  final VoidCallback onTap;
  final bool         isActive;
  final ButtonSize   size;

  /// Renk override (yoksa tema rengi kullanılır).
  final Color?       color;

  const AppButton({
    super.key,
    required this.label,
    required this.onTap,
    this.isActive = true,
    this.size     = ButtonSize.normal,
    this.color,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressCtrl;
  late final Animation<double>   _scaleAnim;

  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _pressCtrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    setState(() => _pressed = true);
    _pressCtrl.forward();
  }

  void _onTapUp(TapUpDetails _) {
    setState(() => _pressed = false);
    _pressCtrl.reverse();
    widget.onTap();
  }

  void _onTapCancel() {
    setState(() => _pressed = false);
    _pressCtrl.reverse();
  }

  Color get _bgColor =>
      widget.color ??
      (widget.isActive ? ColorTokens.buttonActive : ColorTokens.buttonInactive);

  Color get _textColor => widget.isActive
      ? ColorTokens.buttonTextActive
      : ColorTokens.buttonTextInactive;

  double get _height => widget.size == ButtonSize.large ? 56.0 : 48.0;

  List<BoxShadow> get _shadows {
    if (_pressed) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.15),
          blurRadius: 2,
          offset: const Offset(0, 1),
          spreadRadius: -1,
        ),
      ];
    }
    if (widget.isActive) {
      return [
        BoxShadow(
          color: ColorTokens.buttonActive.withValues(alpha: 0.44),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ];
    }
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.10),
        blurRadius: 8,
        offset: const Offset(0, 3),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isLarge = widget.size == ButtonSize.large;

    return GestureDetector(
      onTapDown:  _onTapDown,
      onTapUp:    _onTapUp,
      onTapCancel: _onTapCancel,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: RepaintBoundary(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: _height,
            width:  isLarge ? double.infinity : null,
            decoration: BoxDecoration(
              borderRadius: Spacing.brMd,
              boxShadow: _shadows,
            ),
            child: ClipRRect(
              borderRadius: Spacing.brMd,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Keçe dokusu
                  CustomPaint(
                    painter: FeltPainter(
                      color:     _bgColor,
                      intensity: widget.isActive ? 0.7 : 0.5,
                      seed:      widget.label.hashCode,
                    ),
                  ),
                  // Etiket
                  Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isLarge ? Spacing.xl : Spacing.lg,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.label,
                          style: AppTextStyles.labelLarge.copyWith(
                            color: _textColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
