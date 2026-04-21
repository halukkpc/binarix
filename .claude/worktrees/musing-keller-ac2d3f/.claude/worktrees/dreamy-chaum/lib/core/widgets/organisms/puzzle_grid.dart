import 'package:flutter/material.dart';

import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/widgets/molecules/puzzle_cell.dart';

/// Tek bir hücrenin veri modeli.
class CellData {
  final int?  value;
  final bool  isFixed;
  final bool  isError;

  const CellData({
    required this.value,
    this.isFixed = false,
    this.isError = false,
  });
}

/// Responsive Takuzu/Binarix ızgarası.
///
/// Özelliker:
/// - [LayoutBuilder] ile ekran genişliğine göre otomatik hücre boyutu
/// - Izgara kenarlığı: [ColorTokens.outline], 1dp
/// - Satır/sütun tamamlama overlay animasyonu (yeşil sweep, 250ms)
///
/// Desteklenen boyutlar: 4, 6, 8, 10, 12, 14
class PuzzleGrid extends StatefulWidget {
  final int                        gridSize;
  final List<List<CellData>>       cells;
  final (int, int)?                selectedCell;
  final void Function(int, int)    onCellTap;
  final Set<(int, int)>            errorCells;
  final bool                       colorBlindMode;

  /// Tamamlanan satır/sütunlar (sweep animasyonu tetikler).
  final Set<int> completedRows;
  final Set<int> completedCols;

  const PuzzleGrid({
    super.key,
    required this.gridSize,
    required this.cells,
    required this.onCellTap,
    this.selectedCell,
    this.errorCells      = const {},
    this.colorBlindMode  = false,
    this.completedRows   = const {},
    this.completedCols   = const {},
  });

  @override
  State<PuzzleGrid> createState() => _PuzzleGridState();
}

class _PuzzleGridState extends State<PuzzleGrid>
    with TickerProviderStateMixin {

  // Her satır + sütun için bir AnimationController
  late final List<AnimationController> _rowCtrl;
  late final List<AnimationController> _colCtrl;
  late final List<Animation<double>>   _rowAnim;
  late final List<Animation<double>>   _colAnim;

  @override
  void initState() {
    super.initState();
    _rowCtrl = List.generate(
      widget.gridSize,
      (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 250),
      ),
    );
    _colCtrl = List.generate(
      widget.gridSize,
      (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 250),
      ),
    );
    _rowAnim = _rowCtrl
        .map((c) => Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(parent: c, curve: Curves.easeOut),
            ))
        .toList();
    _colAnim = _colCtrl
        .map((c) => Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(parent: c, curve: Curves.easeOut),
            ))
        .toList();
  }

  @override
  void didUpdateWidget(PuzzleGrid old) {
    super.didUpdateWidget(old);

    // Yeni tamamlanan satırları tetikle
    for (int r = 0; r < widget.gridSize; r++) {
      final wasComplete = old.completedRows.contains(r);
      final isComplete  = widget.completedRows.contains(r);
      if (!wasComplete && isComplete) {
        _rowCtrl[r].forward(from: 0.0);
      }
    }
    // Yeni tamamlanan sütunları tetikle
    for (int c = 0; c < widget.gridSize; c++) {
      final wasComplete = old.completedCols.contains(c);
      final isComplete  = widget.completedCols.contains(c);
      if (!wasComplete && isComplete) {
        _colCtrl[c].forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    for (final c in _rowCtrl) {
      c.dispose();
    }
    for (final c in _colCtrl) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Spacing.cellSize(
          screenWidth: constraints.maxWidth,
          columns:     widget.gridSize,
        );

        return Container(
          decoration: BoxDecoration(
            border:       Border.all(color: ColorTokens.outline, width: 1),
            borderRadius: Spacing.brSm,
            color:        ColorTokens.gridBackground,
          ),
          padding: const EdgeInsets.all(Spacing.gridPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(widget.gridSize, (row) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(widget.gridSize, (col) {
                  return _buildCell(context, row, col, size);
                }),
              );
            }),
          ),
        );
      },
    );
  }

  Widget _buildCell(BuildContext context, int row, int col, double size) {
    final cellData   = widget.cells[row][col];
    final isSelected = widget.selectedCell == (row, col);
    final isError    = widget.errorCells.contains((row, col)) || cellData.isError;
    final isRowDone  = widget.completedRows.contains(row);
    final isColDone  = widget.completedCols.contains(col);

    Widget cell = PuzzleCell(
      key:            ValueKey('cell_${row}_$col'),
      value:          cellData.value,
      isFixed:        cellData.isFixed,
      isError:        isError,
      isSelected:     isSelected,
      cellSize:       size,
      colorBlindMode: widget.colorBlindMode,
      onTap: cellData.isFixed ? null : () => widget.onCellTap(row, col),
    );

    // Satır tamamlama sweep overlay
    if (isRowDone) {
      cell = AnimatedBuilder(
        animation: _rowAnim[row],
        builder: (_, child) => Stack(
          children: [
            child!,
            Positioned.fill(
              child: ClipRect(
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: _rowAnim[row].value,
                  child: ColoredBox(
                    color: ColorTokens.successColor.withValues(alpha: 0.25),
                  ),
                ),
              ),
            ),
          ],
        ),
        child: cell,
      );
    }

    // Sütun tamamlama sweep overlay
    if (isColDone) {
      cell = AnimatedBuilder(
        animation: _colAnim[col],
        builder: (_, child) => Stack(
          children: [
            child!,
            Positioned.fill(
              child: ClipRect(
                child: FractionallySizedBox(
                  alignment: Alignment.topCenter,
                  heightFactor: _colAnim[col].value,
                  child: ColoredBox(
                    color: ColorTokens.successColor.withValues(alpha: 0.25),
                  ),
                ),
              ),
            ),
          ],
        ),
        child: cell,
      );
    }

    // Hücreler arası boşluk
    final isLastCol = col == widget.gridSize - 1;
    final isLastRow = row == widget.gridSize - 1;

    return Padding(
      padding: EdgeInsets.only(
        right:  isLastCol ? 0 : Spacing.cellGap,
        bottom: isLastRow ? 0 : Spacing.cellGap,
      ),
      child: cell,
    );
  }
}
