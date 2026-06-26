import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/features/game/domain/entities/cell.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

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
  final bool            hapticEnabled;
  final VoidCallback?   onTap;

  /// Kazanma ekranındaki gökkuşağı dalga kutlaması — açıkken hücre kenarlığı
  /// [celebrateHue] rengine boyanır ve [celebrateScale] ile hafifçe büyür/küçülür.
  final bool            celebrate;

  /// 0-360 arası, bu hücre için (komşu hücrelerle fazı kaydırılmış) anlık ton.
  final double          celebrateHue;

  /// Nefes alma efekti için anlık ölçek (1.0 etrafında küçük salınım).
  final double          celebrateScale;

  const CellWidget({
    super.key,
    required this.cell,
    required this.size,
    this.isHintGlow      = false,
    this.isHintTarget    = false,
    this.isCompleted     = false,
    this.colorBlindMode  = false,
    this.hapticEnabled   = true,
    this.onTap,
    this.celebrate       = false,
    this.celebrateHue    = 0.0,
    this.celebrateScale  = 1.0,
  });

  @override
  State<CellWidget> createState() => _CellWidgetState();
}

class _CellWidgetState extends State<CellWidget> {
  bool _showLock = false;

  void _onGivenTap() {
    if (widget.hapticEnabled) HapticFeedback.lightImpact();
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
    final cs     = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // ── Renk paleti ──────────────────────────────────────
    final Color one;
    final Color zero;
    if (colorBlindMode) {
      one  = ColorTokens.cellOneColorBlind;
      zero = ColorTokens.cellZeroColorBlind;
    } else {
      one  = ColorTokens.cellFilled1;
      zero = ColorTokens.cellFilled0;
    }

    final Color bgColor = switch ((cell.value, cell.isGiven)) {
      (1, true)  => one.withValues(alpha: 0.82),
      (1, false) => one,
      (0, true)  => zero.withValues(alpha: 0.82),
      (0, false) => zero,
      _          => ColorTokens.getCellEmpty(isDark),
    };

    // Her iki değer de aynı (beyaz) metin rengini kullanır
    const Color textColor = Colors.white;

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
    final Color? celebrateColor = widget.celebrate
        ? HSVColor.fromAHSV(1.0, widget.celebrateHue, 0.75, 1.0).toColor()
        : null;

    final Border border;
    if (celebrateColor != null) {
      // Kutlama: gökkuşağı dalgası en yüksek öncelikli görsel — diğer
      // vurguların (ipucu, başarı hattı vb.) üzerine geçer.
      border = Border.all(color: celebrateColor, width: (size * 0.08).clamp(2.0, 5.0));
    } else if (isHintTarget) {
      // Hedef hücre: kalın amber kenarlık, daha belirgin
      border = Border.all(color: const Color(0xFFFFB300), width: (size * 0.08).clamp(1.5, 4.0));
    } else if (isHintGlow) {
      border = Border.all(color: ColorTokens.primary, width: (size * 0.06).clamp(1.0, 3.0));
    } else if (isCompleted) {
      // Başarı durumu: İnce yeşil hat
      border = Border.all(
        color: ColorTokens.successColor.withValues(alpha: 0.8),
        width: (size * 0.04).clamp(0.5, 2.0),
      );
    } else if (colorBlindMode && cell.isZero) {
      border = Border.all(
        color: cs.onSurface.withValues(alpha: 0.38),
        width: 2.0,
      );
    } else {
      // Hücreyi zemin renginden net şekilde ayıran belirgin kontur —
      // boş hücreler zemine çok yakın renkte olduğundan kontur tek ayrım.
      border = Border.all(
        color: (isDark ? ColorTokens.borderStrongDk : ColorTokens.borderStrong)
            .withValues(alpha: 0.85),
        width: 1.2,
      );
    }

    return Semantics(
      label: _semanticsLabel(AppLocalizations.of(context)!),
      button: !cell.isGiven,
      child: GestureDetector(
        onTap: cell.isGiven
            ? _onGivenTap
            : () {
                if (widget.hapticEnabled) HapticFeedback.lightImpact();
                widget.onTap?.call();
              },
child: Transform.scale(
          scale: widget.celebrate ? widget.celebrateScale : 1.0,
          child: AnimatedContainer(
          duration: const Duration(milliseconds: 250), // Yavaş, akıcı geçiş
          width:  size,
            height: size,
            decoration: BoxDecoration(
              color:        bgColor,
              border:       border,
              borderRadius: BorderRadius.circular(radius),
              boxShadow: celebrateColor != null ? [
                BoxShadow(
                  color: celebrateColor.withValues(alpha: 0.45),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ] : isCompleted ? [
                BoxShadow(
                  color: ColorTokens.successColor.withValues(alpha: 0.15),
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
                  color: ColorTokens.successColor.withValues(alpha: 0.15),
                  size:  size * 0.7,
                ).animate().fade(duration: 400.ms),
              
              if (!cell.isEmpty)
                FittedBox(
                  fit: BoxFit.contain,
                  child: _buildCellContent(textColor, fontSize, fontWeight)
                      .animate(
                        key: ValueKey('${cell.value}_$colorBlindMode'),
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
                  color: bgColor.computeLuminance() < 0.5 ? Colors.white : Colors.black,
                )
                    .animate()
                    .fadeIn(duration: 80.ms)
                    .then()
                    .fadeOut(delay: 350.ms, duration: 150.ms),
            ],
          ),
        ).animate(target: isHintTarget ? 1 : (isHintGlow ? 0.6 : 0)).tint(
          color: isHintTarget
              ? const Color(0xFFFFB300).withValues(alpha: 0.18)
              : ColorTokens.primary.withValues(alpha: 0.1),
          duration: 300.ms,
        ),
        ),
      ),
    );
  }

  Widget _buildCellContent(Color textColor, double fontSize, FontWeight fontWeight) {
    final cell = widget.cell;

    final hasShadow = textColor == Colors.white || textColor == Colors.white.withValues(alpha: 0.95);
    final shadows = hasShadow ? [
      Shadow(
        color: Colors.black.withValues(alpha: 0.25),
        blurRadius: 4,
        offset: const Offset(1, 1),
      ),
    ] : null;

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
  }

  String _semanticsLabel(AppLocalizations l10n) {
    final cell = widget.cell;
    final v = cell.isOne ? '1' : '0';
    if (cell.isEmpty)      return l10n.cellEmpty;
    if (cell.isGiven)      return l10n.cellFixedLabel(v);
    if (cell.hasViolation) return l10n.violationDuplicate;
    return l10n.cellValueLabel(v);
  }
}
