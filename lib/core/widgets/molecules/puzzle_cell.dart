import 'package:flutter/material.dart';

import 'package:binarix/app/theme/app_colors.dart';
import 'package:binarix/core/painters/felt_painter.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';

/// Takuzu/Binarix oyun hücresi.
///
/// Desteklenen görsel durumlar:
/// 1. Boş hücre       (value == null)
/// 2. Değer 1 oyuncu  (value == 1, isFixed == false)
/// 3. Değer 0 oyuncu  (value == 0, isFixed == false)
/// 4. Sabit hücre     (isFixed == true)
/// 5. Hata durumu     (isError == true)  → amber kenarlık
/// 6. Seçili          (isSelected == true) → primaryDark kenarlık
///
/// Animasyonlar:
/// - Dokunuş  : scale 0.9 → 1.0, 100ms, easeOutBack
/// - Değer değişimi: fade 80ms
/// - Hata     : shake ±2px yatay, 200ms
class PuzzleCell extends StatefulWidget {
  final int?         value;
  final bool         isFixed;
  final bool         isError;
  final bool         isSelected;
  final VoidCallback? onTap;
  final double       cellSize;

  /// Renk körü modu aktifse renk paleti değişir.
  final bool colorBlindMode;

  const PuzzleCell({
    super.key,
    required this.value,
    required this.cellSize,
    this.isFixed        = false,
    this.isError        = false,
    this.isSelected     = false,
    this.onTap,
    this.colorBlindMode = false,
  });

  @override
  State<PuzzleCell> createState() => _PuzzleCellState();
}

class _PuzzleCellState extends State<PuzzleCell>
    with TickerProviderStateMixin {
  // ── Animasyon kontrolcüleri ────────────────────────────────────────────────
  late final AnimationController _tapCtrl;
  late final AnimationController _fadeCtrl;
  late final AnimationController _shakeCtrl;

  late final Animation<double>   _scaleAnim;
  late final Animation<double>   _fadeAnim;
  late final Animation<double>   _shakeAnim;

  @override
  void initState() {
    super.initState();

    // Dokunuş scale animasyonu
    _tapCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _tapCtrl, curve: Curves.easeOut),
    );

    // Değer değişimi fade animasyonu
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      value: 1.0,
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(_fadeCtrl);

    // Hata shake animasyonu
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -2.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -2.0, end: 2.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 2.0, end: -2.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -2.0, end: 2.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 2.0, end: 0.0),  weight: 1),
    ]).animate(_shakeCtrl);
  }

  @override
  void didUpdateWidget(PuzzleCell old) {
    super.didUpdateWidget(old);

    // Değer değişince fade
    if (old.value != widget.value) {
      _fadeCtrl.forward(from: 0.0);
    }
    // Hata durumu başladığında shake
    if (!old.isError && widget.isError) {
      _shakeCtrl.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _tapCtrl.dispose();
    _fadeCtrl.dispose();
    _shakeCtrl.dispose();
    super.dispose();
  }

  // ── Renk hesaplama ─────────────────────────────────────────────────────────
  Color _bgColor() {
    if (widget.value == null) return ColorTokens.cellEmpty;
    if (widget.isFixed) return ColorTokens.cellFixed;
    if (widget.value == 1) {
      return widget.colorBlindMode
          ? AppColors.cellOneColorBlind
          : ColorTokens.cellFilled1;
    }
    return widget.colorBlindMode
        ? AppColors.cellZeroColorBlind
        : ColorTokens.cellFilled0;
  }

  Color _textColor() {
    if (widget.value == 1) {
      // Renk körü modunda cellOne koyu mavi (#0072B2) — beyaz metin gerekli
      return widget.colorBlindMode ? Colors.white : ColorTokens.cellTextOn1;
    }
    return ColorTokens.cellTextOn0;
  }

  // ── Kenarlık ───────────────────────────────────────────────────────────────
  Border? _border() {
    if (widget.isError) {
      return Border.all(color: ColorTokens.cellError, width: 2);
    }
    if (widget.isSelected) {
      return Border.all(color: ColorTokens.primaryDark, width: 2);
    }
    return null;
  }

  // ── FeltPainter için seed ──────────────────────────────────────────────────
  int get _feltSeed {
    final key = widget.key;
    if (key is ValueKey<int>)    return key.value;
    if (key is ValueKey<String>) return key.value.hashCode;
    return widget.value.hashCode ^ widget.isFixed.hashCode;
  }

  // ── Doku yoğunluğu ─────────────────────────────────────────────────────────
  double get _feltIntensity =>
      widget.value == null ? 0.0 : (widget.isFixed ? 0.5 : 0.7);

  @override
  Widget build(BuildContext context) {
    final size = widget.cellSize;
    final bg   = _bgColor();

    return GestureDetector(
      onTapDown: (_) => _tapCtrl.forward(),
      onTapUp:   (_) {
        _tapCtrl.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _tapCtrl.reverse(),
      child: AnimatedBuilder(
        animation: Listenable.merge([_scaleAnim, _shakeAnim]),
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(_shakeAnim.value, 0),
            child: Transform.scale(
              scale: _scaleAnim.value,
              child: child,
            ),
          );
        },
        child: RepaintBoundary(
          child: Container(
            width:  size,
            height: size,
            decoration: BoxDecoration(
              borderRadius: Spacing.brSm,
              border: _border(),
              boxShadow: widget.value != null
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 3,
                        offset: const Offset(0, 1),
                      ),
                    ]
                  : [
                      // İçe batık his — boş hücre
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                        spreadRadius: -1,
                      ),
                    ],
            ),
            child: ClipRRect(
              borderRadius: Spacing.brSm,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Keçe dokusu
                  if (widget.value != null)
                    CustomPaint(
                      painter: FeltPainter(
                        color:     bg,
                        intensity: _feltIntensity,
                        seed:      _feltSeed,
                      ),
                    )
                  else
                    ColoredBox(color: bg),

                  // Değer metni — fade geçişli
                  if (widget.value != null)
                    FadeTransition(
                      opacity: _fadeAnim,
                      child: Center(
                        child: Text(
                          '${widget.value}',
                          style: AppTextStyles.cellValue(
                            fontSize: size * 0.6,
                          ).copyWith(color: _textColor()),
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

