import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/app/theme/app_colors.dart';

/// "Öğrenene Kadar Bırakma" — 3 adımlı etkileşimli tutorial overlay.
///
/// Her adımda hardcoded 4×4 bir tahta gösterilir. Kullanıcı yalnızca
/// hedef hücreye dokunabilir; diğer hücreler kilitlidir. Yanlış hamle
/// → sarsma + kırmızı kenarlı hata mesajı. Doğru hamle → yeşil flash
/// → sonraki adıma geç. 3. adım tamamlandığında [onFinish] çağrılır.
class TutorialOverlay extends StatefulWidget {
  final AppLocalizations l10n;
  final VoidCallback     onFinish;
  final VoidCallback     onSkip;

  const TutorialOverlay({
    super.key,
    required this.l10n,
    required this.onFinish,
    required this.onSkip,
  });

  @override
  State<TutorialOverlay> createState() => _TutorialOverlayState();
}

// ── Hücre verisi ─────────────────────────────────────────────

class _TC {
  final int?  value;
  final bool  given;
  final bool  target;

  const _TC({this.value, this.given = false, this.target = false});
}

// ── State ────────────────────────────────────────────────────

class _TutorialOverlayState extends State<TutorialOverlay>
    with SingleTickerProviderStateMixin {
  int     _step     = 0;
  int?    _placed;       // hedef hücrenin mevcut değeri (null = boş)
  String? _errorMsg;
  bool    _success  = false;

  late final AnimationController _shakeCtrl;
  late final Animation<double>   _shakeAnim;

  // ── Adım tahtaları ──────────────────────────────────────────
  //
  // Adım 0 — Üçlü Yasak:  Satır 0 = [0(g), 0(g), target, 1(g)]
  //   Yanlış = 0 → [0,0,0,1] = üç ardışık sıfır
  //   Doğru  = 1 → [0,0,1,1] ✓
  //
  // Adım 1 — Denge:  Satır 2 = [1(g), 1(g), 0(g), target]
  //   Yanlış = 1 → [1,1,0,1] = 3×1, 1×0 → denge bozulur
  //   Doğru  = 0 → [1,1,0,0] ✓
  //
  // Adım 2 — Benzersizlik:  Satır 0 = [1,0,1,0] referans,
  //                         Satır 3 = [1(g), 0(g), 1(g), target]
  //   Yanlış = 0 → [1,0,1,0] = satır 0 ile aynı → benzersizlik ihlali
  //   Doğru  = 1 → farklı satır ✓ (adım 2 yalnızca benzersizliği kontrol eder)

  static const List<List<List<_TC>>> _boards = [
    // ── Adım 0 ──────────────────────────────────────────────
    [
      [_TC(value: 0, given: true), _TC(value: 0, given: true), _TC(target: true), _TC(value: 1, given: true)],
      [_TC(value: 1, given: true), _TC(value: 0, given: true), _TC(value: 1, given: true), _TC(value: 0, given: true)],
      [_TC(value: 0, given: true), _TC(value: 1, given: true), _TC(value: 0, given: true), _TC(value: 1, given: true)],
      [_TC(value: 1, given: true), _TC(value: 1, given: true), _TC(value: 0, given: true), _TC(value: 0, given: true)],
    ],
    // ── Adım 1 ──────────────────────────────────────────────
    [
      [_TC(value: 1, given: true), _TC(value: 0, given: true), _TC(value: 1, given: true), _TC(value: 0, given: true)],
      [_TC(value: 0, given: true), _TC(value: 1, given: true), _TC(value: 0, given: true), _TC(value: 1, given: true)],
      [_TC(value: 1, given: true), _TC(value: 1, given: true), _TC(value: 0, given: true), _TC(target: true)],
      [_TC(value: 0, given: true), _TC(value: 0, given: true), _TC(value: 1, given: true), _TC(value: 1, given: true)],
    ],
    // ── Adım 2 ──────────────────────────────────────────────
    [
      [_TC(value: 1, given: true), _TC(value: 0, given: true), _TC(value: 1, given: true), _TC(value: 0, given: true)],
      [_TC(value: 0, given: true), _TC(value: 1, given: true), _TC(value: 0, given: true), _TC(value: 1, given: true)],
      [_TC(value: 1, given: true), _TC(value: 1, given: true), _TC(value: 0, given: true), _TC(value: 0, given: true)],
      [_TC(value: 1, given: true), _TC(value: 0, given: true), _TC(value: 1, given: true), _TC(target: true)],
    ],
  ];

  static const _wrongValues = [0, 1, 0];

  // Adım 2'de referans satırı (satır 0) vurgulanır
  static const _highlightRows = [-1, -1, 0];

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 480),
    );
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0,   end: -10.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10.0, end:  10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin:  10.0, end:  -7.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin:  -7.0, end:   7.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin:   7.0, end:   0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    super.dispose();
  }

  void _onTargetTap() {
    if (_success) return;
    HapticFeedback.lightImpact();
    // Döngü: null → 1 → 0 → null
    final next = switch (_placed) {
      null => 1,
      1    => 0,
      _    => null,
    };
    setState(() {
      _placed   = next;
      _errorMsg = null;
    });
    if (next != null) _validate(next);
  }

  void _validate(int placed) {
    if (placed == _wrongValues[_step]) {
      HapticFeedback.mediumImpact();
      final msg = switch (_step) {
        0 => widget.l10n.tutorialErrorConsecutive,
        1 => widget.l10n.tutorialErrorBalance,
        _ => widget.l10n.tutorialErrorUniqueness,
      };
      setState(() => _errorMsg = msg);
      _shakeCtrl.forward(from: 0);
    } else {
      HapticFeedback.heavyImpact();
      setState(() { _success = true; _errorMsg = null; });
      Future<void>.delayed(const Duration(milliseconds: 650), () {
        if (!mounted) return;
        if (_step < 2) {
          setState(() { _step++; _placed = null; _success = false; });
        } else {
          widget.onFinish();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final cs   = Theme.of(context).colorScheme;

    final (title, desc) = switch (_step) {
      0 => (l10n.tutorial_step_1_title, l10n.tutorial_step_1_desc),
      1 => (l10n.tutorial_step_2_title, l10n.tutorial_step_2_desc),
      _ => (l10n.tutorial_step_3_title, l10n.tutorial_step_3_desc),
    };

    return Material(
      color: Colors.black.withValues(alpha: 0.88),
      child: SafeArea(
        child: Column(
          children: [
            // ── Üst çubuk ─────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_step + 1} / 3',
                    style: TextStyle(
                      color:      Colors.white.withValues(alpha: 0.55),
                      fontSize:   13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextButton(
                    onPressed: widget.onSkip,
                    child: Text(
                      l10n.tutorialSkip,
                      style: const TextStyle(color: Colors.white60),
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // ── Adım bilgi kartı ──────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _StepInfoCard(
                step:  '${_step + 1} / 3',
                title: title,
                desc:  desc,
                cs:    cs,
              ),
            ),

            const SizedBox(height: 28),

            // ── Tahta + hata mesajı ───────────────────────
            AnimatedBuilder(
              animation: _shakeAnim,
              builder:   (context, child) => Transform.translate(
                offset: Offset(_shakeAnim.value, 0),
                child:  child,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _TutorialBoard(
                    board:        _boards[_step],
                    placed:       _placed,
                    hasError:     _errorMsg != null,
                    success:      _success,
                    highlightRow: _highlightRows[_step],
                    onTap:        _onTargetTap,
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: _errorMsg != null
                        ? Padding(
                            key:     const ValueKey('err'),
                            padding: const EdgeInsets.only(top: 16, left: 24, right: 24),
                            child:   _ErrorBanner(message: _errorMsg!),
                          )
                        : const SizedBox(key: ValueKey('none'), height: 16),
                  ),
                ],
              ),
            ),

            const Spacer(),
          ],
        ),
      ),
    );
  }
}

// ── Board widget ─────────────────────────────────────────────

class _TutorialBoard extends StatelessWidget {
  final List<List<_TC>> board;
  final int?            placed;
  final bool            hasError;
  final bool            success;
  final int             highlightRow; // -1 = yok
  final VoidCallback    onTap;

  const _TutorialBoard({
    required this.board,
    required this.placed,
    required this.hasError,
    required this.success,
    required this.highlightRow,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const cellSize = 58.0;
    const gap      = 5.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int r = 0; r < 4; r++) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int c = 0; c < 4; c++) ...[
                _buildCell(context, board[r][c], cellSize, r == highlightRow),
                if (c < 3) const SizedBox(width: gap),
              ],
            ],
          ),
          if (r < 3) const SizedBox(height: gap),
        ],
      ],
    );
  }

  Widget _buildCell(
    BuildContext context,
    _TC          cell,
    double       size,
    bool         isHighlightRow,
  ) {
    final cs = Theme.of(context).colorScheme;

    // ── Hedef hücre ─────────────────────────────────────────
    if (cell.target) {
      final Color bg;
      final Color borderColor;
      double borderWidth = 2.2;

      if (success) {
        bg          = AppColors.success.withValues(alpha: 0.25);
        borderColor = AppColors.success;
        borderWidth = 2.8;
      } else if (hasError) {
        bg          = AppColors.ruleViolation.withValues(alpha: 0.18);
        borderColor = AppColors.ruleViolation;
        borderWidth = 2.8;
      } else {
        bg          = AppColors.primary.withValues(alpha: 0.08);
        borderColor = AppColors.primary;
      }

      final Color placedCellBg = placed == 1
          ? (success ? AppColors.success : AppColors.cellOne)
          : AppColors.cellZero;

      final Color textColor = placed == 1 ? Colors.white : cs.onSurface;

      return GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration:   const Duration(milliseconds: 180),
          width:      size,
          height:     size,
          decoration: BoxDecoration(
            color:        placed != null ? placedCellBg : bg,
            borderRadius: BorderRadius.circular(7),
            border:       Border.all(color: borderColor, width: borderWidth),
          ),
          alignment: Alignment.center,
          child: placed != null
              ? Text(
                  '$placed',
                  style: TextStyle(
                    fontSize:   size * 0.45,
                    fontWeight: FontWeight.w700,
                    color:      textColor,
                    height:     1,
                  ),
                )
              : Icon(
                  Icons.touch_app_rounded,
                  color: AppColors.primary.withValues(alpha: 0.7),
                  size:  size * 0.42,
                ),
        ),
      );
    }

    // ── Verili hücre ────────────────────────────────────────
    if (cell.given && cell.value != null) {
      final Color bg = cell.value == 1
          ? (isHighlightRow
              ? AppColors.cellOne.withValues(alpha: 0.68)
              : AppColors.cellOne.withValues(alpha: 0.82))
          : (isHighlightRow
              ? AppColors.cellZero.withValues(alpha: 0.68)
              : AppColors.cellZero.withValues(alpha: 0.82));

      final Color text = cell.value == 1 ? Colors.white : cs.onSurface;

      return AnimatedContainer(
        duration:   const Duration(milliseconds: 150),
        width:      size,
        height:     size,
        decoration: BoxDecoration(
          color:        bg,
          borderRadius: BorderRadius.circular(7),
          border: isHighlightRow
              ? Border.all(
                  color: AppColors.ruleViolation.withValues(alpha: 0.55),
                  width: 1.8,
                )
              : Border.all(color: cs.outlineVariant.withValues(alpha: 0.5), width: 0.8),
        ),
        alignment: Alignment.center,
        child: Text(
          '${cell.value}',
          style: TextStyle(
            fontSize:   size * 0.45,
            fontWeight: FontWeight.w700,
            color:      text,
            height:     1,
          ),
        ),
      );
    }

    // ── Boş / kilitli hücre ─────────────────────────────────
    return Container(
      width:      size,
      height:     size,
      decoration: BoxDecoration(
        color:        cs.surface.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(7),
        border:       Border.all(
          color: cs.outlineVariant.withValues(alpha: 0.2),
          width: 0.5,
        ),
      ),
    );
  }
}

// ── Adım bilgi kartı ─────────────────────────────────────────

const _kTHB = TextHeightBehavior(
  applyHeightToFirstAscent: false,
  applyHeightToLastDescent: false,
  leadingDistribution:      TextLeadingDistribution.even,
);

class _StepInfoCard extends StatelessWidget {
  final String      step;
  final String      title;
  final String      desc;
  final ColorScheme cs;

  const _StepInfoCard({
    required this.step,
    required this.title,
    required this.desc,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:     const EdgeInsets.all(16),
      constraints: const BoxConstraints(maxWidth: 320),
      decoration: BoxDecoration(
        color:        cs.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color:      Colors.black.withValues(alpha: 0.28),
            blurRadius: 20,
            offset:     const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize:       MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            step,
            textHeightBehavior: _kTHB,
            style: TextStyle(
              fontSize:      11,
              fontWeight:    FontWeight.w600,
              color:         cs.primary.withValues(alpha: 0.65),
              letterSpacing: 1.2,
              height:        1.2,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit:       BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              title,
              textHeightBehavior: _kTHB,
              style: TextStyle(
                fontSize:   17,
                fontWeight: FontWeight.w800,
                color:      cs.onSurface,
                height:     1.2,
              ),
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit:       BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 280,
              child: Text(
                desc,
                maxLines:           4,
                overflow:           TextOverflow.ellipsis,
                textHeightBehavior: _kTHB,
                style: TextStyle(
                  fontSize:   14,
                  fontWeight: FontWeight.w500,
                  color:      cs.onSurface.withValues(alpha: 0.72),
                  height:     1.45,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Hata banner ──────────────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 320),
      padding:     const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color:        AppColors.ruleViolation.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border:       Border.all(color: AppColors.ruleViolation, width: 1.5),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.ruleViolation,
              size:  18,
            ),
            const SizedBox(width: 8),
            Text(
              message,
              style: const TextStyle(
                fontSize:   14,
                fontWeight: FontWeight.w600,
                color:      AppColors.ruleViolation,
                height:     1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
