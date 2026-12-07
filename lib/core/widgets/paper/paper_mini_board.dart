import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:binarix/core/theme/paper.dart';
import 'package:binarix/features/game/domain/entities/board.dart';
import 'package:binarix/features/game/domain/entities/cell.dart';

/// Izgara çizgileri: hücreler arasında eşit kalınlıkta ince çizgiler.
///
/// Takuzu'da Sudoku'daki gibi bloklar yoktur; tahtanın içi bölmelere
/// ayrılmaz.
class PaperGridPainter extends CustomPainter {
  final int n;
  final Color line;
  final double thin;

  const PaperGridPainter({
    required this.n,
    required this.line,
    this.thin = 1,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final step  = size.width / n;
    final paint = Paint()
      ..color = line
      ..strokeWidth = thin;
    for (var i = 1; i < n; i++) {
      final d = step * i;
      canvas.drawLine(Offset(d, 0), Offset(d, size.height), paint);
      canvas.drawLine(Offset(0, d), Offset(size.width, d), paint);
    }
  }

  @override
  bool shouldRepaint(PaperGridPainter old) =>
      old.n != n || old.line != line || old.thin != thin;
}

/// Etkileşimsiz küçük tahta önizlemesi (ana ekran, öğretici).
///
/// Verilen rakamlar mürekkep renginde, oyuncunun yerleştirdikleri kırmızı
/// çizilir.
class PaperMiniBoard extends StatelessWidget {
  final Board board;

  /// Hücre boyutuna oranla rakam büyüklüğü.
  final double digitRatio;

  const PaperMiniBoard({super.key, required this.board, this.digitRatio = 0.5});

  @override
  Widget build(BuildContext context) {
    final p = PaperPalette.of(context);
    final n = board.size;
    return LayoutBuilder(
      builder: (context, box) {
        final side = math.min(
          box.maxWidth,
          box.maxHeight.isFinite ? box.maxHeight : box.maxWidth,
        );
        final cell = (side - PaperMetrics.border * 2) / n;
        return SizedBox(
          width: side,
          height: side,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: p.cell,
              borderRadius: PaperMetrics.br,
              border: Border.all(color: p.ink, width: PaperMetrics.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(PaperMetrics.radius - 1),
              child: CustomPaint(
                foregroundPainter: PaperGridPainter(
                  n: n,
                  line: p.line,
                ),
                child: Column(
                  children: [
                    for (var r = 0; r < n; r++)
                      Row(
                        children: [
                          for (var c = 0; c < n; c++)
                            SizedBox(
                              width: cell,
                              height: cell,
                              child: Center(child: _digit(p, board.cellAt(r, c), cell)),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget? _digit(PaperPalette p, Cell cell, double size) {
    if (cell.isEmpty) return null;
    return Text(
      '${cell.value}',
      style: PaperText.digit(
        cell.isGiven ? p.ink : p.red,
        size * digitRatio,
      ),
    );
  }
}
