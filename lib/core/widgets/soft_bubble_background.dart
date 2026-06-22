import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binarix/core/theme/background_palette.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_state.dart';

/// Tüm ekranların altında çizilen yumuşak, sabit baloncuk dokusu.
///
/// Sadece açık temada görünür — koyu temada [child] değişmeden döner,
/// mevcut düz koyu zemin korunur. Baloncuklar çok düşük alfa ile
/// çizildiği için tahta hücreleri ve butonlarla kontrastı bozmaz;
/// yalnızca zemine yumuşak bir doku katar.
///
/// Palet seçimi [SettingsCubit.state.backgroundPalette]'ten okunur —
/// Ayarlar > Tercihler'deki "Arka Plan Teması" seçicisiyle değiştirilir.
///
/// `MaterialApp.builder` seviyesinde, tek bir noktadan tüm ekranların
/// altına uygulanır — sayfa başına ayrıca eklenmesi gerekmez.
class SoftBubbleBackground extends StatelessWidget {
  final Widget child;

  const SoftBubbleBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) return child;

    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (prev, curr) => prev.backgroundPalette != curr.backgroundPalette,
      builder: (context, settings) {
        return Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: _BubbleCanvas(palette: settings.backgroundPalette),
              ),
            ),
            child,
          ],
        );
      },
    );
  }
}

class _BubbleCanvas extends StatelessWidget {
  final BackgroundPalette palette;

  const _BubbleCanvas({required this.palette});

  @override
  Widget build(BuildContext context) {
    final c = palette.colors;
    final bubbles = [
      _Bubble(top: -60, left: -50, size: 220, color: c.tone1, alpha: 0.30),
      _Bubble(top: 90, right: -70, size: 260, color: c.tone2, alpha: 0.35),
      _Bubble(bottom: 140, left: -80, size: 240, color: c.tone3, alpha: 0.28),
      _Bubble(bottom: -90, right: -60, size: 280, color: c.tone1, alpha: 0.32),
      _Bubble(top: 320, left: 60, size: 130, color: c.tone2, alpha: 0.22),
    ];

    return ColoredBox(
      color: c.base,
      child: Stack(
        clipBehavior: Clip.none,
        children: [for (final b in bubbles) b.build()],
      ),
    );
  }
}

/// Ayarlar'daki tema seçici için küçük, statik bir önizleme — gerçek
/// ekrandaki [_BubbleCanvas] ile aynı dizilim, sabit boyutta.
class BubblePalettePreview extends StatelessWidget {
  final BackgroundPalette palette;

  const BubblePalettePreview({super.key, required this.palette});

  @override
  Widget build(BuildContext context) {
    final c = palette.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: ColoredBox(
        color: c.base,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            _Bubble(top: -20, left: -16, size: 70, color: c.tone1, alpha: 0.35).build(),
            _Bubble(top: 24, right: -22, size: 80, color: c.tone2, alpha: 0.40).build(),
            _Bubble(bottom: -26, left: -18, size: 70, color: c.tone3, alpha: 0.32).build(),
          ],
        ),
      ),
    );
  }
}

class _Bubble {
  final double? top;
  final double? left;
  final double? right;
  final double? bottom;
  final double  size;
  final Color   color;
  final double  alpha;

  const _Bubble({
    this.top,
    this.left,
    this.right,
    this.bottom,
    required this.size,
    required this.color,
    required this.alpha,
  });

  Widget build() {
    return Positioned(
      top:    top,
      left:   left,
      right:  right,
      bottom: bottom,
      child: Container(
        width:  size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: alpha),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}
