import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Keçe (felt) doku CustomPainter.
///
/// PuzzleCell ve AppButton tarafından ortaklaşa kullanılır.
///
/// Parametreler:
/// - [color]     — base renk
/// - [intensity] — 0.0–1.0 arası doku yoğunluğu (varsayılan 0.7)
/// - [seed]      — widget instance başına farklı rastgele desen üretmek için
///
/// Performans notu:
/// - [shouldRepaint] false döndürür (statik doku, her frame'de yeniden çizilmez)
/// - RepaintBoundary ile sarmalamak büyük ızgaralarda önerilir
class FeltPainter extends CustomPainter {
  final Color  color;
  final double intensity;
  final int    seed;

  const FeltPainter({
    required this.color,
    this.intensity = 0.7,
    this.seed = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rng    = math.Random(seed);
    final w      = size.width;
    final h      = size.height;
    final r      = color.r.toInt();
    final g      = color.g.toInt();
    final b      = color.b.toInt();

    // ── Base dolgu ──────────────────────────────────────────────────────────
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = color,
    );

    // ── Ana lifler ──────────────────────────────────────────────────────────
    // Yoğunluğa göre lif sayısı (~8000 * intensity).
    // 12×12+ ızgaralarda intensity otomatik düşürülmeli (çağıran tarafından).
    final primaryCount = (8000 * intensity).toInt();
    for (int i = 0; i < primaryCount; i++) {
      final px     = rng.nextDouble() * w;
      final py     = rng.nextDouble() * h;
      final angle  = rng.nextDouble() * math.pi;
      final length = 1.0 + rng.nextDouble() * 4.0;  // 1–5px
      final alpha  = 0.05 + rng.nextDouble() * 0.09; // 0.05–0.14
      final dr     = (rng.nextInt(23) - 11);          // ±11
      final dg     = (rng.nextInt(23) - 11);
      final db     = (rng.nextInt(23) - 11);

      final paint = Paint()
        ..color = Color.fromRGBO(
          (r + dr).clamp(0, 255),
          (g + dg).clamp(0, 255),
          (b + db).clamp(0, 255),
          alpha,
        )
        ..strokeWidth = 0.2 + rng.nextDouble() * 0.4  // 0.2–0.6px
        ..strokeCap   = StrokeCap.round;

      final dx = math.cos(angle) * length;
      final dy = math.sin(angle) * length;
      canvas.drawLine(
        Offset(px, py),
        Offset(px + dx, py + dy),
        paint,
      );
    }

    // ── Dolgu lifleri (kısa) ────────────────────────────────────────────────
    final fillCount = (5000 * intensity).toInt();
    for (int i = 0; i < fillCount; i++) {
      final px     = rng.nextDouble() * w;
      final py     = rng.nextDouble() * h;
      final angle  = rng.nextDouble() * math.pi;
      final length = 0.5 + rng.nextDouble() * 1.5;   // 0.5–2px
      final alpha  = 0.03 + rng.nextDouble() * 0.07; // 0.03–0.10

      final paint = Paint()
        ..color = Color.fromRGBO(r, g, b, alpha)
        ..strokeWidth = 0.1 + rng.nextDouble() * 0.3  // 0.1–0.4px
        ..strokeCap   = StrokeCap.round;

      final dx = math.cos(angle) * length;
      final dy = math.sin(angle) * length;
      canvas.drawLine(
        Offset(px, py),
        Offset(px + dx, py + dy),
        paint,
      );
    }

    // ── Grain noise ─────────────────────────────────────────────────────────
    final grainCount = (1500 * intensity).toInt();
    for (int i = 0; i < grainCount; i++) {
      final px    = rng.nextDouble() * w;
      final py    = rng.nextDouble() * h;
      final light = rng.nextBool(); // beyaz veya siyah nokta
      final alpha = 0.025 + rng.nextDouble() * 0.01; // 0.025–0.035

      canvas.drawCircle(
        Offset(px, py),
        0.5,
        Paint()
          ..color = light
              ? Color.fromRGBO(255, 255, 255, alpha)
              : Color.fromRGBO(0, 0, 0, alpha),
      );
    }
  }

  @override
  bool shouldRepaint(FeltPainter oldDelegate) =>
      oldDelegate.color     != color     ||
      oldDelegate.intensity != intensity ||
      oldDelegate.seed      != seed;
}
