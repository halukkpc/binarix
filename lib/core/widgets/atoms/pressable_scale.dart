import 'package:flutter/material.dart';

import 'package:binarix/core/services/audio_service.dart';
import 'package:binarix/core/services/haptic_service.dart';

/// Tap'te küçülen ortak basma animasyonu — chip, CTA butonları ve nav
/// öğelerinde kullanılır.
///
/// `onTapDown`'da [scaleFactor]'e küçülür, `onTapUp`/`onTapCancel`'da 1.0'a
/// döner (her ikisi de 100ms, easeOut). Aynı anda hafif bir seçim haptiği
/// tetikler.
class PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scaleFactor;

  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.scaleFactor = 0.96,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scale = Tween<double>(begin: 1.0, end: widget.scaleFactor).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        HapticService.instance.selectionClick();
        _controller.forward();
      },
      onTapUp:     (_) => _controller.reverse(),
      onTapCancel: _controller.reverse,
      onTap: widget.onTap == null
          ? null
          : () {
              AudioService.instance.playButtonClick();
              widget.onTap!();
            },
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}
