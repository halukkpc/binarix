import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binarix/core/constants/app_constants.dart';
import 'package:binarix/core/services/audio_service.dart';
import 'package:binarix/core/theme/paper.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/widgets/paper/paper_mini_board.dart';
import 'package:binarix/engine/plus_constraints.dart';
import 'package:binarix/features/game/domain/entities/board.dart';
import 'package:binarix/features/game/presentation/bloc/game_bloc.dart';
import 'package:binarix/features/game/presentation/bloc/game_event.dart';
import 'package:binarix/features/game/presentation/widgets/cell_widget.dart';

/// Takuzu tahtasını çizen widget.
///
/// Hata Bildirimi (Yalnızca İstek Üzerine):
/// - Otomatik hata gösterimi yok — yalnızca [violatingRows]/[violatingCols]
///   dolu geldiğinde (yani kullanıcı "Hataları Göster" butonuna bastığında)
///   hatalı hatlar kırmızı renkte sallanır.
/// - Birden çok hata varsa hepsi aynı anda değil, teker teker (önce satırlar,
///   sonra sütunlar) sırayla vurgulanır; kullanıcı her hatayı ayrı görebilsin.
/// - HapticFeedback.heavyImpact() her hat vurgulandığında bir kez çalışır.
class BoardWidget extends StatefulWidget {
  final Board            board;
  final bool             interactive;
  final PlusConstraints? constraints;
  final bool             colorBlindMode;
  final Set<int>         violatingRows;
  final Set<int>         violatingCols;

  /// Her "Hataları Göster" basışında değişen sayaç. Hatalı hatlar aynı kalsa
  /// bile bu değişince sıralı vurgu yeniden oynar (sınırsız tekrar).
  final int              violationNonce;
  final bool             hapticEnabled;

  /// Zen modu — açıkken tamamlama pop dalgası ve tamamlanan satır parlaması
  /// gibi görsel efektler devre dışı kalır (sakin ortam).
  final bool             zenMode;

  /// true → hücreler dokunma-hedefi minimumunu (Spacing.minCellSize) yok
  /// sayıp verilen alana sığacak kadar küçülebilir. Yalnızca gösterim amaçlı
  /// (etkileşimsiz) yerlerde — örn. kazanma ekranı — kullanılır; büyük
  /// gridlerin (10×10) küçük kutulara sığması için.
  final bool             shrinkToFit;

  /// İpucuyla yerleştirilen hücre — `row * 100 + col`. Sadece kısa bir
  /// parlama (pulse) efekti tetiklemek için kullanılır.
  final int?             hintCell;

  /// Her ipucunda artar — aynı hücre art arda hedeflense bile efektin
  /// yeniden oynamasını sağlar.
  final int              hintNonce;

  /// Kazanma ekranı kutlaması — açıkken tüm hücreler köşeden köşeye yayılan
  /// sürekli bir gökkuşağı dalgasıyla renk değiştirir (yalnızca gösterim
  /// amaçlı, etkileşimsiz tahtalarda kullanılır).
  final bool              celebrate;

  /// Verilirse hücre dokunuşu bloğa gitmek yerine buraya iletilir
  /// (tuş takımlı giriş için hücre seçimi).
  final void Function(int row, int col)? onCellTap;

  /// Ayarlar > Rakam boyutu: Büyük.
  final bool              largeDigits;

  const BoardWidget({
    super.key,
    required this.board,
    this.interactive     = true,
    this.constraints,
    this.colorBlindMode  = false,
    this.violatingRows   = const {},
    this.violatingCols   = const {},
    this.violationNonce  = 0,
    this.hapticEnabled   = true,
    this.zenMode         = false,
    this.shrinkToFit     = false,
    this.hintCell,
    this.hintNonce       = 0,
    this.celebrate       = false,
    this.onCellTap,
    this.largeDigits     = false,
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

  final Set<int> _shakingRows = {};
  final Set<int> _shakingCols = {};

  // "Hataları Göster" — hatalı hatlar tek tek, sırayla vurgulanır. Her yeni
  // tetikleme bu sayacı artırır; devam eden oynatım kimliği eskiyince durur.
  int _violationRunId = 0;

  // İpucu parlaması — kısa süreliğine gösterilir, sonra otomatik söner.
  int? _glowCell;
  Timer? _glowTimer;

  // Başarı bildirimi — tamamlanan satır/sütun takibi
  final Set<int> _completedRows = {};
  final Set<int> _completedCols = {};
  final Set<int> _flashingRows  = {};
  final Set<int> _flashingCols  = {};

  // Satır/sütun tamamlanınca hücrelerin soldan sağa / üstten aşağı sırayla
  // zıplaması (juicy pop) — her hücre kendi index'ine göre gecikmeli başlar.
  late final AnimationController _rowPopCtrl;
  late final AnimationController _colPopCtrl;
  static const double _popStaggerMs  = 40;
  static const double _popDurationMs = 320;

  // Kazanma kutlaması — sürekli dönen gökkuşağı dalgası.
  late final AnimationController _celebrateCtrl;
  // Her kutlama başında rastgele seçilir — aynı renk sırası tekrarlanmasın.
  double _celebrateHueOffset = 0;
  final math.Random _random = math.Random();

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
    _rowPopCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 600));
    _colPopCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 600));
    _celebrateCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1800));
    if (widget.celebrate) {
      _celebrateHueOffset = _random.nextDouble() * 360;
      _celebrateCtrl.repeat();
    }

    _rowShakeAnim = _shakeSequence.animate(_rowShakeCtrl);
    _colShakeAnim = _shakeSequence.animate(_colShakeCtrl);
    _rowFlashAnim = Tween<double>(begin: 0.0, end: 0.20).animate(_rowFlashCtrl);
    _colFlashAnim = Tween<double>(begin: 0.0, end: 0.20).animate(_colFlashCtrl);

    // Flash reverse tamamlandığında overlay kaldır
    _rowFlashCtrl.addStatusListener((s) {
      if (s == AnimationStatus.dismissed && mounted) {
        setState(() => _shakingRows.clear());
      }
    });
    _colFlashCtrl.addStatusListener((s) {
      if (s == AnimationStatus.dismissed && mounted) {
        setState(() => _shakingCols.clear());
      }
    });
  }

  @override
  void didUpdateWidget(BoardWidget old) {
    super.didUpdateWidget(old);

    // ── Kazanma kutlaması ────────────────────────────────────
    if (widget.celebrate != old.celebrate) {
      if (widget.celebrate) {
        _celebrateHueOffset = _random.nextDouble() * 360;
        _celebrateCtrl.repeat();
      } else {
        _celebrateCtrl.stop();
      }
    }

    // ── İpucu parlaması ─────────────────────────────────────
    if (widget.hintNonce != old.hintNonce && widget.hintCell != null) {
      _glowTimer?.cancel();
      setState(() => _glowCell = widget.hintCell);
      _glowTimer = Timer(const Duration(milliseconds: 700), () {
        if (mounted) setState(() => _glowCell = null);
      });
    }

    // ── "Hataları Göster" vurgusu ──────────────────────────
    // Yalnızca yeni bir tarama sonucu geldiğinde (set değişip boş değilken) tetiklenir.
    // Hatalı hat kümesi değişince YA DA kullanıcı butona tekrar basınca (nonce)
    // vurguyu yeniden oynat — böylece aynı tahtada sınırsız tekrar mümkün.
    final violationsChanged = !setEquals(widget.violatingRows, old.violatingRows) ||
        !setEquals(widget.violatingCols, old.violatingCols) ||
        widget.violationNonce != old.violationNonce;
    if (violationsChanged) {
      // Her değişiklik devam eden oynatımı iptal eder (yeni tarama ya da temizlik).
      _violationRunId++;
      if (widget.violatingRows.isNotEmpty || widget.violatingCols.isNotEmpty) {
        _playViolationsSequentially(
          List<int>.of(widget.violatingRows)..sort(),
          List<int>.of(widget.violatingCols)..sort(),
          _violationRunId,
        );
      }
    }

    // ── Değişen hücreyi tespit et (başarı/tamamlanma takibi için) ──
    final n = widget.board.size;
    int? changedRow, changedCol;

    outer:
    for (int r = 0; r < n; r++) {
      for (int c = 0; c < n; c++) {
        if (widget.board.cellAt(r, c).value != old.board.cellAt(r, c).value) {
          changedRow = r;
          changedCol = c;
          break outer;
        }
      }
    }

    if (changedRow != null) {
      _updateCompletedLines(widget.board, changedRow: changedRow, changedCol: changedCol);
    }
  }

  // ── Hata Vurgusu (sıralı) ─────────────────────────────────────────────────

  /// Hatalı satır/sütunları teker teker vurgular: önce satırlar (yukarıdan
  /// aşağı), sonra sütunlar (soldan sağa). Her hat sallanıp kızarır, söner ve
  /// kısa bir aradan sonra sıradakine geçilir; böylece kullanıcı her hatayı
  /// ayrı ayrı görebilir. [runId] güncelliğini yitirirse oynatım durur.
  Future<void> _playViolationsSequentially(
    List<int> rows,
    List<int> cols,
    int runId,
  ) async {
    final queue = <({bool isRow, int index})>[
      for (final r in rows) (isRow: true, index: r),
      for (final c in cols) (isRow: false, index: c),
    ];

    for (final item in queue) {
      if (!mounted || runId != _violationRunId) return;

      if (widget.hapticEnabled) HapticFeedback.heavyImpact();
      setState(() {
        _shakingRows.clear();
        _shakingCols.clear();
        if (item.isRow) {
          _shakingRows.add(item.index);
        } else {
          _shakingCols.add(item.index);
        }
      });

      final shakeCtrl = item.isRow ? _rowShakeCtrl : _colShakeCtrl;
      final flashCtrl = item.isRow ? _rowFlashCtrl : _colFlashCtrl;

      shakeCtrl.forward(from: 0.0);
      await flashCtrl.forward(from: 0.0);
      if (!mounted || runId != _violationRunId) return;
      await flashCtrl.reverse();
      if (!mounted || runId != _violationRunId) return;

      // Hatlar arası kısa nefes payı — vurgular birbirine karışmasın.
      await Future<void>.delayed(const Duration(milliseconds: 220));
    }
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

    // Zen modunda ses/haptik/pop dalgası gibi kutlama efektleri çalınmaz.
    if (!widget.zenMode && (newlyCompletedRow || newlyCompletedCol)) {
      if (widget.hapticEnabled) HapticFeedback.lightImpact();
      AudioService.instance.playLineComplete();

      setState(() {
        if (newlyCompletedRow) _flashingRows.add(changedRow);
        if (newlyCompletedCol) _flashingCols.add(changedCol);
      });

      // Dalga süresi hücre sayısına göre değişir: her hücre kendi
      // gecikmesiyle başlar, son hücre sönümlenince dalga tamamen biter.
      final waveMs = (_popStaggerMs * (n - 1) + _popDurationMs).round();

      if (newlyCompletedRow) {
        _rowPopCtrl.duration = Duration(milliseconds: waveMs);
        _rowPopCtrl.forward(from: 0);
        Future.delayed(Duration(milliseconds: waveMs), () {
          if (mounted) setState(() => _flashingRows.remove(changedRow));
        });
      }
      if (newlyCompletedCol) {
        _colPopCtrl.duration = Duration(milliseconds: waveMs);
        _colPopCtrl.forward(from: 0);
        Future.delayed(Duration(milliseconds: waveMs), () {
          if (mounted) setState(() => _flashingCols.remove(changedCol));
        });
      }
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
      if (cell.isEmpty) return false;
      if (cell.hasViolation) return false;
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
    _glowTimer?.cancel();
    _rowShakeCtrl.dispose();
    _colShakeCtrl.dispose();
    _rowFlashCtrl.dispose();
    _colFlashCtrl.dispose();
    _rowPopCtrl.dispose();
    _colPopCtrl.dispose();
    _celebrateCtrl.dispose();
    super.dispose();
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _celebrateCtrl,
      builder: (context, _) => _buildBoard(context),
    );
  }

  Widget _buildBoard(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final n   = widget.board.size;
        const gap = 0.0;
        const frame = PaperMetrics.rule;

        // Binarix+ modunda kısıt rozetleri hücreler arası boşluğa taşar;
        // kenardaki rozetlerin kırpılmaması için ızgaraya pay ayır.
        final badgeOverflow = widget._isPlus ? 14.0 : 0.0;

        final maxW = box.maxWidth - badgeOverflow * 2 - frame * 2;
        // Izgaranın her zaman kare kalması için yüksekliği genişliğe göre kısıtla (clamp)
        double maxH = box.maxHeight.isFinite ? box.maxHeight : maxW;
        maxH = math.min(maxW, maxH - badgeOverflow * 2 - frame * 2);

        final rawW = (maxW - gap * (n - 1)) / n;
        final rawH = (maxH - gap * (n - 1)) / n;
        // Gösterim modunda (shrinkToFit) hücreler verilen alana sığacak kadar
        // küçülebilsin diye alt sınırı kaldırırız; oyunda ise dokunma-hedefi
        // minimumu korunur.
        final minCell = widget.shrinkToFit ? 1.0 : Spacing.minCellSize(n);
        final cellSize = math.min(rawW, rawH).clamp(
          minCell,
          AppConstants.cellSizeMax.toDouble(),
        );

        final gridSide = cellSize * n + gap * (n - 1);

        final p = PaperPalette.of(context);
        return Center(
          child: Padding(
            padding: EdgeInsets.all(badgeOverflow),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: PaperMetrics.br,
                border: Border.all(color: p.ink, width: frame),
              ),
              child: Padding(
                padding: const EdgeInsets.all(frame),
                child: SizedBox(
                  width:  gridSide,
                  height: gridSide,
                  child: RepaintBoundary(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        ColoredBox(
                          color: p.cell,
                          child: CustomPaint(
                            foregroundPainter: PaperGridPainter(
                              n: n,
                              line: p.line,
                              thin: 1,
                            ),
                            child: _buildGrid(context, n, cellSize, gap),
                          ),
                        ),
                        if (widget._isPlus)
                          ..._buildSymbolOverlays(context, n, cellSize, gap),
                      ],
                    ),
                  ),
                ),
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
    final rowWidget = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int c = 0; c < n; c++) ...[
          _buildCell(context, r, c, cellSize),
          if (c < n - 1) SizedBox(width: gap),
        ],
      ],
    );

    if (!_shakingRows.contains(r)) return rowWidget;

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
                  color: PaperPalette.of(context).red.withValues(alpha: _rowFlashAnim.value),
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
    final cell        = widget.board.cellAt(r, c);
    // Zen modunda tamamlanan satır/sütun parlaması gösterilmez.
    final isCompleted = !widget.zenMode &&
        (_completedRows.contains(r) || _completedCols.contains(c));
    final isRowPopping = _flashingRows.contains(r);
    final isColPopping = _flashingCols.contains(c);
    final isHintTarget = _glowCell == r * 100 + c;

    // CellWidget'taki köşe yarıçapıyla aynı formül — pop parıltısı hücrenin
    // gerçek şekline (köşeli/yuvarlak) uysun, boyuttan bağımsız sabit kalmasın.
    final double popGlowRadius = (widget.colorBlindMode && !cell.isEmpty)
        ? (cell.isOne ? 10.0 : 3.0)
        : 12.0;

    // Kutlama dalgası — köşeden köşeye fazı kaydırılmış sürekli renk/ölçek.
    double celebrateHue   = 0.0;
    double celebrateScale = 1.0;
    if (widget.celebrate) {
      final n     = widget.board.size;
      final phase = n > 1 ? (r + c) / (2 * (n - 1)) : 0.0;
      final t     = (_celebrateCtrl.value + phase) % 1.0;
      celebrateHue   = (t * 360 + _celebrateHueOffset) % 360;
      celebrateScale = 1.0 + 0.06 * math.sin(t * 2 * math.pi);
    }

    final cellWidget = CellWidget(
      cell:           cell,
      size:           cellSize,
      largeDigits:    widget.largeDigits,
      isHintGlow:     false,
      isHintTarget:   isHintTarget,
      isCompleted:    isCompleted,
      colorBlindMode: widget.colorBlindMode,
      hapticEnabled:  widget.hapticEnabled,
      celebrate:       widget.celebrate,
      celebrateHue:    celebrateHue,
      celebrateScale:  celebrateScale,
      onTap: widget.interactive
          ? () => widget.onCellTap != null
              ? widget.onCellTap!(r, c)
              : context.read<GameBloc>().add(CellTapped(row: r, col: c))
          : null,
      onGivenTap: widget.interactive && widget.onCellTap != null
          ? () => widget.onCellTap!(r, c)
          : null,
    );

    final isColShaking = _shakingCols.contains(c);

    // Hiçbir efekt aktif değilse düz hücreyi döndür.
    if (!isRowPopping && !isColPopping && !isColShaking) return cellWidget;

    // Pop (başarı) ve sütun sallama (hata) efektleri aynı hücrede aynı anda
    // tetiklenebilir (örn. bir satır tamamlanırken kesiştiği sütun hâlâ
    // önceki hata taramasından sallanıyor olabilir) — bu yüzden birbirini
    // dışlamayan, üst üste binebilen tek bir builder'da birleştiriliyor.
    return AnimatedBuilder(
      animation: Listenable.merge([
        if (isRowPopping) _rowPopCtrl,
        if (isColPopping) _colPopCtrl,
        if (isColShaking) _colShakeAnim,
        if (isColShaking) _colFlashAnim,
      ]),
      builder: (_, child) {
        // Pop: dalga şeklinde zıplama + yeşil parıltı.
        // Hücre kendi index'ine (satırda c, sütunda r) göre gecikmeli tepe yapar.
        var scale = 1.0;
        var glow  = 0.0;
        if (isRowPopping) {
          final t = _cellPopProgress(_rowPopCtrl, c);
          scale = math.max(scale, 1 + 0.14 * math.sin(math.pi * t));
          glow  = math.max(glow,  0.45 * math.sin(math.pi * t));
        }
        if (isColPopping) {
          final t = _cellPopProgress(_colPopCtrl, r);
          scale = math.max(scale, 1 + 0.14 * math.sin(math.pi * t));
          glow  = math.max(glow,  0.45 * math.sin(math.pi * t));
        }

        // Sallama: ihlal sütunundaki hücreler dikey kayar + kızarır.
        final dy    = isColShaking ? _colShakeAnim.value : 0.0;
        final flash = isColShaking ? _colFlashAnim.value : 0.0;

        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.scale(
            scale: scale,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                child!,
                if (glow > 0)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: PaperPalette.of(context).blue.withValues(alpha: glow * 0.6),
                          borderRadius: BorderRadius.circular(popGlowRadius),
                        ),
                      ),
                    ),
                  ),
                if (flash > 0)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ColoredBox(
                        color: PaperPalette.of(context).red.withValues(alpha: flash),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
      child: cellWidget,
    );
  }

  /// [index] (satırda sütun, sütunda satır) sıradaki hücrenin, verilen pop
  /// controller'ına göre yerel ilerlemesi — 0 (henüz başlamadı/bitti) ile
  /// 1 (tam tepe noktası... aslında sin eğrisinde 0.5) arası.
  double _cellPopProgress(AnimationController ctrl, int index) {
    final totalMs   = (ctrl.duration ?? Duration.zero).inMilliseconds.toDouble();
    final elapsedMs = ctrl.value * totalMs;
    final delayMs   = index * _popStaggerMs;
    return ((elapsedMs - delayMs) / _popDurationMs).clamp(0.0, 1.0);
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

    final double borderWidth = colorBlindMode ? 1.8 : 1.2;
    final double borderAlpha = colorBlindMode ? 0.55 : 0.32;
    final double textAlpha   = colorBlindMode ? 1.0  : 1.0;
    final double fontRatio   = colorBlindMode ? 0.68 : 0.66;

    return SizedBox(
      width:  size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: PaperPalette.of(context).bg,
          shape: BoxShape.circle,
          border: Border.all(
            color: cs.onSurface.withValues(alpha: colorBlindMode ? borderAlpha : 1),
            width: borderWidth,
          ),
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
                fontWeight:          FontWeight.w900,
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
