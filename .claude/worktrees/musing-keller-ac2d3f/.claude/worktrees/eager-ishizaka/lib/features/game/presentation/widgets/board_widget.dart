import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binarix/core/constants/app_constants.dart';
import 'package:binarix/core/constants/enums.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/engine/plus_constraints.dart';
import 'package:binarix/features/game/domain/entities/board.dart';
import 'package:binarix/features/game/domain/entities/hint_data.dart';
import 'package:binarix/features/game/presentation/bloc/game_bloc.dart';
import 'package:binarix/features/game/presentation/bloc/game_event.dart';
import 'package:binarix/features/game/presentation/widgets/cell_widget.dart';

enum _ViolationType { consecutive, imbalance, duplicate }

/// Takuzu tahtasını çizen widget.
///
/// Hata Bildirimi (Dolaylı):
/// - İhlal tespit edildiğinde spesifik hücre değil; tüm satır yatay,
///   tüm sütun dikey olarak sallanır.
/// - Etkilenen satır/sütun üzerine 500ms kırmızı overlay gelir.
/// - HapticFeedback.heavyImpact() + SnackBar ihlal türünü bildirir.
class BoardWidget extends StatefulWidget {
  final Board            board;
  final bool             interactive;
  final HintData?        activeHint;
  final int              hintStage;
  final PlusConstraints? constraints;
  final bool             colorBlindMode;
  final GameSymbolTheme  symbolTheme;

  /// Tutorial için: gerçek grid SizedBox'ına atanan anahtar.
  final GlobalKey?       gridKey;

  /// Tutorial için: Row widget'larına atanan anahtarlar (index = satır numarası).
  final List<GlobalKey>? rowKeys;

  const BoardWidget({
    super.key,
    required this.board,
    this.interactive    = true,
    this.activeHint,
    this.hintStage      = 0,
    this.constraints,
    this.colorBlindMode = false,
    this.symbolTheme    = GameSymbolTheme.zeroOne,
    this.gridKey,
    this.rowKeys,
  });

  bool get _isPlus => constraints != null && !constraints!.isEmpty;

  @override
  State<BoardWidget> createState() => _BoardWidgetState();
}

class _BoardWidgetState extends State<BoardWidget>
    with TickerProviderStateMixin {

  // Satır: yatay sallanma + kızarma
  late final AnimationController _rowShakeCtrl;
  late final AnimationController _rowFlashCtrl;

  // Sütun: dikey sallanma + kızarma
  late final AnimationController _colShakeCtrl;
  late final AnimationController _colFlashCtrl;

  late final Animation<double> _rowShakeAnim;
  late final Animation<double> _colShakeAnim;
  late final Animation<double> _rowFlashAnim;
  late final Animation<double> _colFlashAnim;

  int? _shakingRow;
  int? _shakingCol;

  // Başarı bildirimi — tamamlanan satır/sütun takibi
  final Set<int> _completedRows = {};
  final Set<int> _completedCols = {};
  final Set<int> _flashingRows  = {};
  final Set<int> _flashingCols  = {};

  static final _shakeSequence = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: -4.0), weight: 1),
    TweenSequenceItem(tween: Tween(begin: -4.0, end: 4.0), weight: 2),
    TweenSequenceItem(tween: Tween(begin: 4.0, end: -3.0), weight: 2),
    TweenSequenceItem(tween: Tween(begin: -3.0, end: 3.0), weight: 2),
    TweenSequenceItem(tween: Tween(begin: 3.0, end: 0.0),  weight: 1),
  ]);

  @override
  void initState() {
    super.initState();

    _rowShakeCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 300));
    _colShakeCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 300));
    _rowFlashCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 250));
    _colFlashCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 250));

    _rowShakeAnim = _shakeSequence.animate(_rowShakeCtrl);
    _colShakeAnim = _shakeSequence.animate(_colShakeCtrl);
    _rowFlashAnim = Tween<double>(begin: 0.0, end: 0.20).animate(_rowFlashCtrl);
    _colFlashAnim = Tween<double>(begin: 0.0, end: 0.20).animate(_colFlashCtrl);

    // Flash reverse tamamlandığında overlay kaldır
    _rowFlashCtrl.addStatusListener((s) {
      if (s == AnimationStatus.dismissed && mounted) {
        setState(() => _shakingRow = null);
      }
    });
    _colFlashCtrl.addStatusListener((s) {
      if (s == AnimationStatus.dismissed && mounted) {
        setState(() => _shakingCol = null);
      }
    });
  }

  @override
  void didUpdateWidget(BoardWidget old) {
    super.didUpdateWidget(old);

    // Değişen hücreyi tespit et (İster ihlal olsun ister doğru hamle)
    final n = widget.board.size;
    int? changedRow, changedCol;
    bool isNewViolation = false;

    outer:
    for (int r = 0; r < n; r++) {
      for (int c = 0; c < n; c++) {
        final newCell = widget.board.cellAt(r, c);
        final oldCell = old.board.cellAt(r, c);
        
        if (newCell.value != oldCell.value || newCell.hasViolation != oldCell.hasViolation) {
          changedRow = r;
          changedCol = c;
          if (newCell.hasViolation && !oldCell.hasViolation) {
            isNewViolation = true;
          }
          break outer;
        }
      }
    }

    if (changedRow == null) return;

    // ── İhlal Durumu ──────────────────────────────────────
    if (isNewViolation) {
      HapticFeedback.heavyImpact();

      setState(() {
        _shakingRow = changedRow;
        _shakingCol = changedCol;
      });

      _rowShakeCtrl.forward(from: 0.0);
      _colShakeCtrl.forward(from: 0.0);
      _rowFlashCtrl.forward(from: 0.0).then((_) {
        if (mounted) _rowFlashCtrl.reverse();
      });
      _colFlashCtrl.forward(from: 0.0).then((_) {
        if (mounted) _colFlashCtrl.reverse();
      });

      final msg = _violationMessage(
        _detectViolationType(widget.board, changedRow, changedCol!),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text(
                msg,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              backgroundColor: Colors.red.shade700,
              behavior:        SnackBarBehavior.floating,
              duration:        const Duration(milliseconds: 2500),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
      });
    }

    // Başarı kontrolü (Hamle ister doğru ister yanlış olsun)
    _updateCompletedLines(widget.board, changedRow: changedRow, changedCol: changedCol);
  }

  // ── Başarı / Doğrulama Mantığı ────────────────────────────────────────────

  /// Hamle sonrası satır ve sütunların başarı durumunu kontrol eder.
  void _updateCompletedLines(Board board, {int? changedRow, int? changedCol}) {
    final n = board.size;
    
    // Mevcut durumdan eksilenleri temizle (iptal olan tamamlanmış hatlar)
    final Set<int> stillValidRows = {};
    final Set<int> stillValidCols = {};

    for (int i = 0; i < n; i++) {
      if (_isLineValid(board, i, true))  stillValidRows.add(i);
      if (_isLineValid(board, i, false)) stillValidCols.add(i);
    }

    // Yeni tamamlananları tespit et (animasyon için)
    final newlyCompletedRow = (changedRow != null && 
                               stillValidRows.contains(changedRow) && 
                               !_completedRows.contains(changedRow));
    
    final newlyCompletedCol = (changedCol != null && 
                               stillValidCols.contains(changedCol) && 
                               !_completedCols.contains(changedCol));

    if (newlyCompletedRow || newlyCompletedCol) {
      HapticFeedback.lightImpact(); // Başarı için hafif titreşim
      
      setState(() {
        if (newlyCompletedRow) _flashingRows.add(changedRow);
        if (newlyCompletedCol) _flashingCols.add(changedCol);
      });

      // 400ms sonra parlamayı kaldır
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) {
          setState(() {
            if (newlyCompletedRow) _flashingRows.remove(changedRow);
            if (newlyCompletedCol) _flashingCols.remove(changedCol);
          });
        }
      });
    }

    setState(() {
      _completedRows.clear();
      _completedRows.addAll(stillValidRows);
      _completedCols.clear();
      _completedCols.addAll(stillValidCols);
    });
  }

  /// Belirli bir hattın (satır veya sütun) tüm kurallara uyup uymadığını kontrol eder.
  bool _isLineValid(Board board, int index, bool isRow) {
    final n = board.size;
    final List<int?> values = [];
    
    for (int i = 0; i < n; i++) {
      final cell = isRow ? board.cellAt(index, i) : board.cellAt(i, index);
      if (cell.isEmpty || cell.hasViolation) return false;
      values.add(cell.value);
    }

    // 1. Denge kontrolü (Eşit sayıda 0 ve 1)
    final ones = values.where((v) => v == 1).length;
    if (ones != n / 2) return false;

    // 2. 3 yan yana olmama kontrolü
    for (int i = 0; i < n - 2; i++) {
      if (values[i] == values[i+1] && values[i] == values[i+2]) return false;
    }

    // 3. Benzersizlik kontrolü (Sadece tam dolu olan diğer hatlarla kıyasla)
    // Not: Bu satırın kendisiyle kıyaslanmaması için index kontrolü yapılır.
    for (int other = 0; other < n; other++) {
      if (other == index) continue;
      
      bool otherIsFull = true;
      final List<int?> otherValues = [];
      for (int i = 0; i < n; i++) {
        final cell = isRow ? board.cellAt(other, i) : board.cellAt(i, other);
        if (cell.isEmpty) {
          otherIsFull = false;
          break;
        }
        otherValues.add(cell.value);
      }

      if (otherIsFull) {
        bool identical = true;
        for (int i = 0; i < n; i++) {
          if (values[i] != otherValues[i]) {
            identical = false;
            break;
          }
        }
        if (identical) return false;
      }
    }

    return true;
  }

  @override
  void dispose() {
    _rowShakeCtrl.dispose();
    _colShakeCtrl.dispose();
    _rowFlashCtrl.dispose();
    _colFlashCtrl.dispose();
    super.dispose();
  }

  // ── İhlal türü tespiti ────────────────────────────────────────────────────

  _ViolationType _detectViolationType(Board board, int row, int col) {
    final n = board.size;
    final v = board.cellAt(row, col).value;
    if (v == null) return _ViolationType.consecutive;

    // 3 ardışık — satır
    for (int c = 0; c <= n - 3; c++) {
      if (board.cellAt(row, c).value     == v &&
          board.cellAt(row, c + 1).value == v &&
          board.cellAt(row, c + 2).value == v) {
        return _ViolationType.consecutive;
      }
    }

    // 3 ardışık — sütun
    for (int r = 0; r <= n - 3; r++) {
      if (board.cellAt(r, col).value     == v &&
          board.cellAt(r + 1, col).value == v &&
          board.cellAt(r + 2, col).value == v) {
        return _ViolationType.consecutive;
      }
    }

    // Eşitsizlik — satır
    int cnt = 0;
    for (int c = 0; c < n; c++) {
      if (board.cellAt(row, c).value == v) cnt++;
    }
    if (cnt > n ~/ 2) return _ViolationType.imbalance;

    // Eşitsizlik — sütun
    cnt = 0;
    for (int r = 0; r < n; r++) {
      if (board.cellAt(r, col).value == v) cnt++;
    }
    if (cnt > n ~/ 2) return _ViolationType.imbalance;

    return _ViolationType.duplicate;
  }

  String _violationMessage(_ViolationType type) => switch (type) {
    _ViolationType.consecutive =>
        'İhlal: Üç ardışık aynı değer kullanılamaz!',
    _ViolationType.imbalance   =>
        'İhlal: Satır/sütunda eşit sayıda 0 ve 1 bulunmalı!',
    _ViolationType.duplicate   =>
        'İhlal: Aynı satır veya sütun tekrar edemez!',
  };

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final n   = widget.board.size;
        const gap = AppConstants.spacingXS;

        final maxW = box.maxWidth;
        // Izgaranın her zaman kare kalması için yüksekliği genişliğe göre kısıtla (clamp)
        double maxH = box.maxHeight.isFinite ? box.maxHeight : maxW;
        maxH = math.min(maxW, maxH);

        final rawW = (maxW - gap * (n - 1)) / n;
        final rawH = (maxH - gap * (n - 1)) / n;
        final cellSize = math.min(rawW, rawH).clamp(
          Spacing.minCellSize(n),
          AppConstants.cellSizeMax.toDouble(),
        );

        final gridSide = cellSize * n + gap * (n - 1);

        return Center(
          child: SizedBox(
            key:    widget.gridKey,
            width:  gridSide,
            height: gridSide,
            child: RepaintBoundary(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  _buildGrid(context, n, cellSize, gap),
                  if (widget._isPlus)
                    ..._buildSymbolOverlays(context, n, cellSize, gap),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Izgara ───────────────────────────────────────────────────────────────

  Widget _buildGrid(
    BuildContext context,
    int          n,
    double       cellSize,
    double       gap,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int r = 0; r < n; r++) ...[
          _buildRow(context, r, n, cellSize, gap),
          if (r < n - 1) SizedBox(height: gap),
        ],
      ],
    );
  }

  /// Satırı oluşturur; ihlal varsa yatay sallanma + kırmızı overlay ekler.
  Widget _buildRow(
    BuildContext context,
    int          r,
    int          n,
    double       cellSize,
    double       gap,
  ) {
    final isFlashing = _flashingRows.contains(r);
    final rowWidget = Row(
      key: (widget.rowKeys != null && r < widget.rowKeys!.length)
          ? widget.rowKeys![r]
          : null,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int c = 0; c < n; c++) ...[
          _buildCell(context, r, c, cellSize),
          if (c < n - 1) SizedBox(width: gap),
        ],
      ],
    );

    // Yeşillenme (Flash) efekti
    if (isFlashing) {
      return Stack(
        children: [
          rowWidget,
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (r != _shakingRow) return rowWidget;

    return AnimatedBuilder(
      animation: Listenable.merge([_rowShakeAnim, _rowFlashAnim]),
      builder: (_, child) => Transform.translate(
        offset: Offset(_rowShakeAnim.value, 0),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            child!,
            Positioned.fill(
              child: IgnorePointer(
                child: ColoredBox(
                  color: Colors.red.withValues(alpha: _rowFlashAnim.value),
                ),
              ),
            ),
          ],
        ),
      ),
      child: rowWidget,
    );
  }

  /// Tek hücreyi oluşturur; ihlal sütunundaysa dikey sallanma + overlay ekler.
  Widget _buildCell(
    BuildContext context,
    int          r,
    int          c,
    double       cellSize,
  ) {
    final cell       = widget.board.cellAt(r, c);
    final hint       = widget.activeHint;
    final hintActive = hint != null && widget.hintStage >= 1;

    // Hedef hücre: ipucunun doğrudan işaret ettiği hücre
    final isHintTarget = hintActive && hint.row == r && hint.col == c;

    // Bağlam vurgusu: highlightRows / highlightCols / highlightCells
    final isHintGlow = hintActive &&
        !isHintTarget &&
        (hint.highlightRows.contains(r) ||
         hint.highlightCols.contains(c) ||
         hint.highlightCells.contains(r * 100 + c));

    final isCompleted = _completedRows.contains(r) || _completedCols.contains(c);
    final isFlashing  = _flashingCols.contains(c);

    final cellWidget = CellWidget(
      cell:           cell,
      size:           cellSize,
      isHintGlow:     isHintGlow,
      isHintTarget:   isHintTarget,
      isCompleted:    isCompleted,
      colorBlindMode: widget.colorBlindMode,
      symbolTheme:    widget.symbolTheme,
      onTap: widget.interactive
          ? () => context.read<GameBloc>().add(CellTapped(row: r, col: c))
          : null,
    );

    // Sütun yeşillenme (Flash) efekti
    if (isFlashing) {
      return Stack(
        children: [
          cellWidget,
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ],
      );
    }

    // Sütun sallama: ihlal sütunundaki hücreler dikey kayar + kızarır
    if (c != _shakingCol) return cellWidget;

    return AnimatedBuilder(
      animation: Listenable.merge([_colShakeAnim, _colFlashAnim]),
      builder: (_, child) => Transform.translate(
        offset: Offset(0, _colShakeAnim.value),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            child!,
            Positioned.fill(
              child: IgnorePointer(
                child: ColoredBox(
                  color: Colors.red.withValues(alpha: _colFlashAnim.value),
                ),
              ),
            ),
          ],
        ),
      ),
      child: cellWidget,
    );
  }

  // ── Sembol overlay'leri ───────────────────────────────────────────────────

  List<Widget> _buildSymbolOverlays(
    BuildContext context,
    int          n,
    double       cellSize,
    double       gap,
  ) {
    final step = cellSize + gap;

    final badgeSize = widget.colorBlindMode
        ? (cellSize * 0.40).clamp(16.0, 28.0)
        : (cellSize * 0.31).clamp(12.0, 22.0);

    final overlays = <Widget>[];

    for (final c in widget.constraints!.items) {
      final double cx, cy;

      if (c.isHorizontal) {
        cx = c.col1 * step + cellSize + gap / 2;
        cy = c.row1 * step + cellSize / 2;
      } else {
        cx = c.col1 * step + cellSize / 2;
        cy = c.row1 * step + cellSize + gap / 2;
      }

      overlays.add(
        Positioned(
          left: cx - badgeSize / 2,
          top:  cy - badgeSize / 2,
          child: _ConstraintBadge(
            type:           c.type,
            size:           badgeSize,
            colorBlindMode: widget.colorBlindMode,
          ),
        ),
      );
    }

    return overlays;
  }
}

// ── Kısıt rozeti ─────────────────────────────────────────────────────────────

class _ConstraintBadge extends StatelessWidget {
  final ConstraintType type;
  final double         size;
  final bool           colorBlindMode;

  const _ConstraintBadge({
    required this.type,
    required this.size,
    this.colorBlindMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs     = Theme.of(context).colorScheme;
    final symbol = type == ConstraintType.equal ? '=' : '×';

    final double borderWidth = colorBlindMode ? 1.8 : 0.8;
    final double borderAlpha = colorBlindMode ? 0.55 : 0.18;
    final double textAlpha   = colorBlindMode ? 1.0  : 0.82;
    final double fontRatio   = colorBlindMode ? 0.68 : 0.60;
    final double shadowAlpha = colorBlindMode ? 0.14 : 0.08;

    return SizedBox(
      width:  size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: cs.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: cs.onSurface.withValues(alpha: borderAlpha),
            width: borderWidth,
          ),
          boxShadow: [
            BoxShadow(
              color:      cs.shadow.withValues(alpha: shadowAlpha),
              blurRadius: colorBlindMode ? 3 : 2,
            ),
          ],
        ),
        child: Center(
          child: Transform.scale(
            scale: 1.4,
            child: Text(
              symbol,
              textAlign: TextAlign.center,
              textHeightBehavior: const TextHeightBehavior(
                applyHeightToFirstAscent: false,
                applyHeightToLastDescent: false,
              ),
              style: TextStyle(
                fontSize:            size * fontRatio,
                fontWeight:          FontWeight.w800,
                color:               cs.onSurface.withValues(alpha: textAlpha),
                height:              1,
                leadingDistribution: TextLeadingDistribution.even,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
