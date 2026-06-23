import 'package:flutter/material.dart';

import 'package:binarix/core/services/audio_service.dart';
import 'package:binarix/core/services/haptic_service.dart';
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

/// Animasyonlu uygulama butonu.
///
/// Aktif  : Steel Blue arka plan + beyaz metin + hafif gölge
/// Pasif  : Steel Blue arka plan + beyaz metin
/// Basılı : scale 0.96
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

  void _onTapDown(TapDownDetails _) => _pressCtrl.forward();
  void _onTapUp(TapUpDetails _) {
    _pressCtrl.reverse();
    HapticService.instance.selectionClick();
    AudioService.instance.playButtonClick();
    widget.onTap();
  }
  void _onTapCancel() => _pressCtrl.reverse();

  Color get _bgColor =>
      widget.color ??
      (widget.isActive ? ColorTokens.buttonActive : ColorTokens.buttonInactive);

  Color get _textColor => widget.isActive
      ? ColorTokens.buttonTextActive
      : ColorTokens.buttonTextInactive;

  double get _height => widget.size == ButtonSize.large ? 56.0 : 48.0;

  List<BoxShadow> get _shadows => widget.isActive
      ? [
          // Neon Glow — geniş dış hale
          BoxShadow(
            color: ColorTokens.buttonActive.withValues(alpha: 0.60),
            blurRadius: 18,
            spreadRadius: 4,
            offset: Offset.zero,
          ),
          // Neon Glow — yakın parlak çekirdek
          BoxShadow(
            color: ColorTokens.primaryLight.withValues(alpha: 0.45),
            blurRadius: 6,
            spreadRadius: 1,
            offset: Offset.zero,
          ),
        ]
      : [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ];

  @override
  Widget build(BuildContext context) {
    final isLarge = widget.size == ButtonSize.large;

    return GestureDetector(
      onTapDown:   _onTapDown,
      onTapUp:     _onTapUp,
      onTapCancel: _onTapCancel,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: _height,
          width:  isLarge ? double.infinity : null,
          decoration: BoxDecoration(
            color:        _bgColor,
            borderRadius: Spacing.brMd,
            boxShadow:    _shadows,
          ),
          child: Center(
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
        ),
      ),
    );
  }
}
