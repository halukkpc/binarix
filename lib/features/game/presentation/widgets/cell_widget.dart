import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:binarix/app/theme/app_colors.dart';
import 'package:binarix/core/constants/enums.dart';
import 'package:binarix/features/game/domain/entities/cell.dart';

/// Takuzu tahtasındaki tek hücre widget'ı.
///
/// Renk körü modu aktifken yalnızca renk değil, aynı zamanda
/// font ağırlığı, font boyutu, köşe yarıçapı ve kenar kalınlığı
/// da değişir — her biri bağımsız bir görsel ipucu sağlar:
///
/// | Boyut       | değer=1          | değer=0              |
/// |-------------|------------------|----------------------|
/// | Renk (CB)   | Koyu mavi        | Turuncu              |
/// | Font kalınlık| w900 (extra bold)| w400 (regular)      |
/// | Font boyutu  | ×0.50 (büyük)   | ×0.38 (küçük)        |
/// | Köşe        | 10 dp (yuvarlak) | 3 dp (köşeli)        |
/// | Kenar       | ince outline     | kalın koyu kenar     |
class CellWidget extends StatefulWidget {
  final Cell            cell;
  final double          size;

  /// Bağlam vurgusu: ipucunun ilgili olduğu satır/sütundaki hücreler.
  final bool            isHintGlow;

  /// Hedef vurgusu: ipucunun doğrudan işaret ettiği hücre — daha güçlü parlama.
  final bool            isHintTarget;

  final bool            isCompleted;
  final bool            colorBlindMode;
  final GameSymbolTheme symbolTheme;
  final VoidCallback?   onTap;

  const CellWidget({
    super.key,
    required this.cell,
    required this.size,
    this.isHintGlow     = false,
    this.isHintTarget   = false,
    this.isCompleted    = false,
    this.colorBlindMode = false,
    this.symbolTheme    = GameSymbolTheme.zeroOne,
    this.onTap,
  });

  @override
  State<CellWidget> createState() => _CellWidgetState();
}

class _CellWidgetState extends State<CellWidget> {
  bool _showLock = false;

  void _onGivenTap() {
    HapticFeedback.lightImpact();
    setState(() => _showLock = true);
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _showLock = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cell          = widget.cell;
    final size          = widget.size;
    final isHintGlow    = widget.isHintGlow;
    final isHintTarget  = widget.isHintTarget;
    final isCompleted   = widget.isCompleted;
    final colorBlindMode = widget.colorBlindMode;
    final symbolTheme   = widget.symbolTheme;
    final cs     = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // ── Renk paleti ──────────────────────────────────────
    final Color one  = colorBlindMode ? AppColors.cellOneColorBlind  : AppColors.cellOne;
    final Color zero = colorBlindMode 
        ? AppColors.cellZeroColorBlind 
        : (isDark ? AppColors.cellZeroDark : AppColors.cellZero);

    const Color _matteOrange = Color(0xFFE07B39);
    final Color bgColor;
    if (symbolTheme == GameSymbolTheme.blackWhite && !cell.isEmpty) {
      if (cell.isOne) {
        bgColor = cell.isGiven ? one.withValues(alpha: 0.82) : one;
      } else {
        bgColor = cell.isGiven ? _matteOrange.withValues(alpha: 0.82) : _matteOrange;
      }
    } else {
      bgColor = switch ((cell.value, cell.isGiven)) {
        (1, true)  => one.withValues(alpha: 0.82),
        (1, false) => one,
        (0, true)  => zero.withValues(alpha: 0.82),
        (0, false) => zero,
        _          => isDark ? AppColors.cellEmptyDark : AppColors.cellEmpty,
      };
    }

    // 1 (Mavi) üzerinde beyaz metin; 0 üzerinde temaya göre kontrast metin
    final Color textColor = cell.isOne
        ? Colors.white
        : isDark 
            ? Colors.white.withValues(alpha: 0.95) 
            : cs.onSurface;

    // ── Font — renk körü modunda çift boyutlu ayrım ───────
    final double     fontSize;
    final FontWeight fontWeight;
    if (colorBlindMode && !cell.isEmpty) {
      if (cell.isOne) {
        fontSize   = size * 0.50;          // 1: daha büyük
        fontWeight = FontWeight.w900;      // 1: extra bold
      } else {
        fontSize   = size * 0.38;          // 0: daha küçük
        fontWeight = FontWeight.w400;      // 0: regular
      }
    } else {
      fontSize   = size * 0.45;
      // 0 ve 1 arasındaki görsel farkı artırmak için 0'ı daha kalın yapıyoruz
      fontWeight = cell.isZero ? FontWeight.w900 : FontWeight.w700;
    }

    // ── Köşe yarıçapı — renk körü modunda şekil ayrımı ───
    final double radius;
    if (colorBlindMode && !cell.isEmpty) {
      radius = cell.isOne ? 10.0 : 3.0;   // 1: yuvarlak · 0: köşeli
    } else {
      radius = 12.0; // Yumuşak köşe (Cottagecore)
    }

    // ── Kenar — Başarı durumu, ipucu hedefi, bağlam vurgusu veya renk körü modu ──
    final Border border;
    if (isHintTarget) {
      // Hedef hücre: kalın amber kenarlık, daha belirgin
      border = Border.all(color: const Color(0xFFFFB300), width: (size * 0.08).clamp(1.5, 4.0));
    } else if (isHintGlow) {
      border = Border.all(color: AppColors.primary, width: (size * 0.06).clamp(1.0, 3.0));
    } else if (isCompleted) {
      // Başarı durumu: İnce yeşil hat
      border = Border.all(
        color: AppColors.success.withValues(alpha: 0.8),
        width: (size * 0.04).clamp(0.5, 2.0),
      );
    } else if (colorBlindMode && cell.isZero) {
      border = Border.all(
        color: cs.onSurface.withValues(alpha: 0.38),
        width: 2.0,
      );
    } else {
      border = Border.all(color: cs.outlineVariant, width: 0.5);
    }

    return Semantics(
      label: _semanticsLabel(),
      button: !cell.isGiven,
      child: GestureDetector(
        onTap: cell.isGiven
            ? _onGivenTap
            : () {
                HapticFeedback.lightImpact();
                widget.onTap?.call();
              },
child: AnimatedContainer(
          duration: const Duration(milliseconds: 250), // Yavaş, akıcı geçiş
          width:  size,
            height: size,
            decoration: BoxDecoration(
              color:        bgColor,
              border:       border,
              borderRadius: BorderRadius.circular(radius),
              boxShadow: isCompleted ? [
                BoxShadow(
                  color: AppColors.success.withValues(alpha: 0.15),
                  blurRadius: 4,
                  spreadRadius: 1,
                ),
              ] : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          alignment: Alignment.center,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Başarı ikonu (Arka planda şeffaf check)
              if (isCompleted)
                Icon(
                  Icons.check,
                  color: AppColors.success.withValues(alpha: 0.15),
                  size:  size * 0.7,
                ).animate().fade(duration: 400.ms),
              
              if (!cell.isEmpty)
                FittedBox(
                  fit: BoxFit.contain,
                  child: _buildCellContent(textColor, fontSize, fontWeight)
                      .animate(
                        key: ValueKey('${cell.value}_${colorBlindMode}_$symbolTheme'),
                      )
.scale(
                         begin:    const Offset(0.8, 0.8),
                         end:      const Offset(1.0, 1.0),
                         duration: 300.ms,
                         curve:    Curves.easeOutCubic,
                       ),
                ),

              // Kilit animasyonu — sabit hücreye dokunulduğunda kısa süre gösterilir
              if (_showLock)
                Icon(
                  Icons.lock_rounded,
                  size:  size * 0.45,
                  color: const Color(0xFFD4A017),
                )
                    .animate()
                    .fadeIn(duration: 80.ms)
                    .then()
                    .fadeOut(delay: 350.ms, duration: 150.ms),
            ],
          ),
        ).animate(target: isHintTarget ? 1 : (isHintGlow || isCompleted ? 0.6 : 0)).tint(
          color: isHintTarget
              ? const Color(0xFFFFB300).withValues(alpha: 0.18)
              : (isCompleted ? AppColors.success : AppColors.primary)
                  .withValues(alpha: 0.1),
          duration: 300.ms,
        ),
      ),
    );
  }

  /// Sembol temasına göre hücre içeriği — Text veya Icon.
  /// FittedBox tarafından boyutlandırılacağından sabit bir referans boyutu kullanılır.
  Widget _buildCellContent(Color textColor, double fontSize, FontWeight fontWeight) {
    final cell        = widget.cell;
    final size        = widget.size;
    final symbolTheme = widget.symbolTheme;

    final isDark = textColor == Colors.white.withValues(alpha: 0.95);
    final shadows = isDark ? [
      Shadow(
        color: Colors.black.withValues(alpha: 0.25),
        blurRadius: 4,
        offset: const Offset(1, 1),
      ),
    ] : null;

    switch (symbolTheme) {
      case GameSymbolTheme.zeroOne:
        return Text(
          '${cell.value}',
          style: TextStyle(
            fontSize:   fontSize,
            fontWeight: fontWeight,
            color:      textColor,
            height:     1,
            shadows:    shadows,
          ),
        );
      case GameSymbolTheme.ox:
        return Text(
          cell.isOne ? 'O' : 'X',
          style: TextStyle(
            fontSize:   fontSize,
            fontWeight: fontWeight,
            color:      textColor,
            height:     1,
            shadows:    shadows,
          ),
        );
      case GameSymbolTheme.sunMoon:
        final sunMoonColor = cell.isOne
            ? const Color(0xFFFFC107)
            : const Color(0xFF90CAF9);
        final moonIcon = Icon(
          Icons.brightness_2,
          color: cell.isEmpty ? textColor : sunMoonColor,
          size:  size * 0.55,
        );
        return cell.isOne
            ? Icon(Icons.wb_sunny, color: sunMoonColor, size: size * 0.55)
            : Transform.flip(flipX: true, child: moonIcon);
      case GameSymbolTheme.blackWhite:
        return const SizedBox.shrink();
    }
  }

  String _semanticsLabel() {
    final cell = widget.cell;
    final v = cell.isOne ? '1' : '0';
    if (cell.isEmpty)      return 'Boş hücre';
    if (cell.isGiven)      return 'Sabit hücre: $v';
    if (cell.hasViolation) return 'Kural ihlali: $v';
    return 'Hücre: $v';
  }
}
