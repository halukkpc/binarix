import 'package:flutter/material.dart';

import 'package:binarix/core/services/audio_service.dart';
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/theme/paper.dart';
import 'package:binarix/core/theme/spacing.dart';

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

  double get _height => widget.size == ButtonSize.large ? 54.0 : 46.0;

  @override
  Widget build(BuildContext context) {
    final isLarge = widget.size == ButtonSize.large;
    final p       = PaperPalette.of(context);
    final filled  = widget.isActive;
    final bg      = widget.color ?? (filled ? p.ink : Colors.transparent);
    final fg      = filled ? p.onInk : p.ink;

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
            color:        bg,
            borderRadius: PaperMetrics.br,
            border:       Border.all(color: filled ? bg : p.ink, width: PaperMetrics.border),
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
                  style: PaperText.strong(fg, size: 15),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
