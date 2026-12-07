import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:binarix/core/theme/paper.dart';
import 'package:binarix/features/game/domain/entities/cell.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

/// Takuzu tahtasındaki tek hücre — krem kâğıt üzerinde mürekkep rakam.
///
/// - Verilen (sabit) rakamlar siyah, oyuncunun yazdıkları lacivert.
/// - Renk körü modunda 1 kalın ve büyük, 0 ince ve küçük çizilir — rakamlar
///   renkten bağımsız olarak da ayırt edilir.
class CellWidget extends StatefulWidget {
  final Cell            cell;
  final double          size;

  /// Bağlam vurgusu: ipucunun ilgili olduğu satır/sütundaki hücreler.
  final bool            isHintGlow;

  /// Hedef vurgusu: ipucunun doğrudan işaret ettiği hücre.
  final bool            isHintTarget;

  final bool            isCompleted;
  final bool            colorBlindMode;
  final bool            hapticEnabled;
  final VoidCallback?   onTap;

  /// Sabit hücreye dokunulduğunda çağrılır (seçim modu). Null ise kısa bir
  /// kilit ikonu gösterilir.
  final VoidCallback?   onGivenTap;

  /// Ayarlar > Rakam boyutu: Büyük.
  final bool            largeDigits;

  /// Kazanma kutlaması — açıkken hücre zemini [celebrateHue] tonuna boyanır
  /// ve [celebrateScale] ile hafifçe nefes alır.
  final bool            celebrate;
  final double          celebrateHue;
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
    this.onGivenTap,
    this.largeDigits     = false,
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
    if (widget.onGivenTap != null) {
      widget.onGivenTap!();
      return;
    }
    if (widget.onTap == null) return;
    if (widget.hapticEnabled) HapticFeedback.lightImpact();
    setState(() => _showLock = true);
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _showLock = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p    = PaperPalette.of(context);
    final cell = widget.cell;
    final size = widget.size;

    // ── Zemin ────────────────────────────────────────────
    Color bg;
    if (widget.celebrate) {
      bg = HSVColor.fromAHSV(1, widget.celebrateHue, 0.22, 1).toColor();
      if (Theme.of(context).brightness == Brightness.dark) {
        bg = HSVColor.fromAHSV(1, widget.celebrateHue, 0.35, 0.32).toColor();
      }
    } else if (widget.isHintTarget) {
      bg = p.selected;
    } else if (widget.isHintGlow) {
      bg = p.highlight;
    } else {
      bg = Colors.transparent;
    }

    // ── Kenar (yalnızca ipucu hedefi) ────────────────────
    // Kenarlık hücrenin iç boşluğunu değiştirip rakamı kaydırdığından
    // seçimde kullanılmaz.
    final Border? border = widget.isHintTarget
        ? Border.all(color: p.red, width: 2)
        : null;

    // ── Rakam ────────────────────────────────────────────
    final ratio = widget.largeDigits ? 0.62 : 0.5;
    double fontSize = size * ratio;
    FontWeight weight = cell.isGiven ? FontWeight.w600 : FontWeight.w500;
    if (widget.colorBlindMode && !cell.isEmpty) {
      fontSize = cell.isOne ? size * (ratio + 0.06) : size * (ratio - 0.08);
      weight   = cell.isOne ? FontWeight.w700 : FontWeight.w400;
    }
    final Color digitColor = cell.isGiven ? p.ink : p.blue;

    return Semantics(
      label: _semanticsLabel(AppLocalizations.of(context)!),
      button: !cell.isGiven,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: cell.isGiven
            ? _onGivenTap
            : widget.onTap == null
                ? null
                : () {
                    if (widget.hapticEnabled) HapticFeedback.lightImpact();
                    widget.onTap!.call();
                  },
        child: Transform.scale(
          scale: widget.celebrate ? widget.celebrateScale : 1.0,
          child: Container(
            width:  size,
            height: size,
            decoration: BoxDecoration(color: bg, border: border),
            alignment: Alignment.center,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (!cell.isEmpty)
                  Text(
                    '${cell.value}',
                    style: PaperText.digit(digitColor, fontSize, weight: weight),
                  ).animate(key: ValueKey('${cell.value}_${widget.colorBlindMode}')).scale(
                        begin:    const Offset(0.85, 0.85),
                        end:      const Offset(1, 1),
                        duration: 180.ms,
                        curve:    Curves.easeOutCubic,
                      ),
                if (_showLock)
                  Icon(Icons.lock_outline, size: size * 0.4, color: p.muted)
                      .animate()
                      .fadeIn(duration: 80.ms)
                      .then()
                      .fadeOut(delay: 350.ms, duration: 150.ms),
              ],
            ),
          ),
        ),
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
