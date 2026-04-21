import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/app/theme/app_colors.dart';

/// "Deneyimle ve Öğren" — Binary+ modu için 3 adımlı etkileşimli tutorial.
///
/// Her adımda hardcoded 4×4 bir tahta ile = ve × kısıt sembolleri gösterilir.
/// Kullanıcı yalnızca hedef hücreye dokunabilir.
///
/// • Adım 1 — '=' sembolü : sol hücre=1, sağ hedef; 0 koymak ihlal
/// • Adım 2 — '×' sembolü : üst hücre=0, alt hedef; 0 koymak ihlal
/// • Adım 3 — Kombine     : sol=1 (=), üst=0 (×); hedef 0 koymak her ikisini ihlal
///
/// Yanlış hamle → kırmızı flash animasyonu + hata mesajı.
/// Doğru hamle  → yeşil flash → sonraki adıma geç.
class TutorialPlusOverlay extends StatefulWidget {
  final AppLocalizations l10n;
  final VoidCallback     onFinish;
  final VoidCallback     onSkip;

  const TutorialPlusOverlay({
    super.key,
    required this.l10n,
    required this.onFinish,
    required this.onSkip,
  });

  @override
  State<TutorialPlusOverlay> createState() => _TutorialPlusOverlayState();
}

// ── Modeller ─────────────────────────────────────────────────

/// Hücre verisi
class _TC {
  final int?  value;
  final bool  given;
  final bool  target;
  const _TC({this.value, this.given = false, this.target = false});
}

/// İki komşu hücre arasındaki kısıt
class _PBC {
  final int  row1, col1; // ilk hücre
  final bool horizontal; // yatay=true, dikey=false
  final bool isEqual;    // '='=true, '×'=false
  const _PBC({
    required this.row1,
    required this.col1,
    required this.horizontal,
    required this.isEqual,
  });
}

// ── State ────────────────────────────────────────────────────

class _TutorialPlusOverlayState extends State<TutorialPlusOverlay>
    with SingleTickerProviderStateMixin {
  int     _step    = 0;
  int?    _placed;
  String? _errorMsg;
  bool    _success = false;

  late final AnimationController _flashCtrl;
  late final Animation<double>   _flashAnim;

  // ── Tahta tanımları ────────────────────────────────────────
  //
  // Adım 0 — = sembolü:
  //   Kısıt: yatay = → (0,0)=1 ile (0,1)=hedef
  //   Yanlış=0  → [1,0] → '=' ihlali (1≠0)
  //   Doğru =1  → [1,1] ✓
  //
  // Adım 1 — × sembolü:
  //   Kısıt: dikey × → (0,0)=0 ile (1,0)=hedef
  //   Yanlış=0  → [0,0] → '×' ihlali (aynı değer)
  //   Doğru =1  → [0,1] ✓
  //
  // Adım 2 — kombine:
  //   Kısıt 1: yatay = → (1,0)=1 ile (1,1)=hedef  → hedef 1 olmalı
  //   Kısıt 2: dikey × → (0,1)=0 ile (1,1)=hedef  → hedef ≠0 → 1 olmalı
  //   Yanlış=0  → her iki kısıtı da ihlal eder
  //   Doğru =1  → her iki kısıtı da sağlar

  static const List<List<List<_TC>>> _boards = [
    // ── Adım 0 ──────────────────────────────────────────────
    [
      [_TC(value: 1, given: true), _TC(target: true),        _TC(value: 0, given: true), _TC(value: 1, given: true)],
      [_TC(value: 0, given: true), _TC(value: 1, given: true), _TC(value: 1, given: true), _TC(value: 0, given: true)],
      [_TC(value: 1, given: true), _TC(value: 0, given: true), _TC(value: 0, given: true), _TC(value: 1, given: true)],
      [_TC(value: 0, given: true), _TC(value: 1, given: true), _TC(value: 1, given: true), _TC(value: 0, given: true)],
    ],
    // ── Adım 1 ──────────────────────────────────────────────
    [
      [_TC(value: 0, given: true), _TC(value: 1, given: true), _TC(value: 0, given: true), _TC(value: 1, given: true)],
      [_TC(target: true),          _TC(value: 0, given: true), _TC(value: 1, given: true), _TC(value: 0, given: true)],
      [_TC(value: 1, given: true), _TC(value: 1, given: true), _TC(value: 0, given: true), _TC(value: 1, given: true)],
      [_TC(value: 0, given: true), _TC(value: 0, given: true), _TC(value: 1, given: true), _TC(value: 0, given: true)],
    ],
    // ── Adım 2 ──────────────────────────────────────────────
    [
      [_TC(value: 1, given: true), _TC(value: 0, given: true), _TC(value: 1, given: true), _TC(value: 0, given: true)],
      [_TC(value: 1, given: true), _TC(target: true),          _TC(value: 0, given: true), _TC(value: 1, given: true)],
      [_TC(value: 0, given: true), _TC(value: 1, given: true), _TC(value: 1, given: true), _TC(value: 0, given: true)],
      [_TC(value: 1, given: true), _TC(value: 0, given: true), _TC(value: 0, given: true), _TC(value: 1, given: true)],
    ],
  ];

  static const List<List<_PBC>> _constraints = [
    // Adım 0: yatay = → (0,0)–(0,1)
    [_PBC(row1: 0, col1: 0, horizontal: true,  isEqual: true)],
    // Adım 1: dikey × → (0,0)–(1,0)
    [_PBC(row1: 0, col1: 0, horizontal: false, isEqual: false)],
    // Adım 2: yatay = → (1,0)–(1,1)  +  dikey × → (0,1)–(1,1)
    [
      _PBC(row1: 1, col1: 0, horizontal: true,  isEqual: true),
      _PBC(row1: 0, col1: 1, horizontal: false, isEqual: false),
    ],
  ];

  // Tüm adımlarda yanlış yanıt = 0 (adım açıklaması da 0 koymayı teşvik eder)
  static const _wrongValues = [0, 0, 0];

  @override
  void initState() {
    super.initState();
    _flashCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 600),
    );
    // Flash: 0→1 (kırmızı giriş) → 1→0 (solar)
    _flashAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 3),
    ]).animate(_flashCtrl);
  }

  @override
  void dispose() {
    _flashCtrl.dispose();
    super.dispose();
  }

  void _onTargetTap() {
    if (_success) return;
    HapticFeedback.lightImpact();
    // Döngü: null → 0 (yanlış olan değeri önce dene) → 1 → null
    final next = switch (_placed) {
      null => 0,
      0    => 1,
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
        0 => widget.l10n.tutorialPlusErrorEqual,
        1 => widget.l10n.tutorialPlusErrorDifferent,
        _ => widget.l10n.tutorialPlusErrorBoth,
      };
      setState(() => _errorMsg = msg);
      _flashCtrl.forward(from: 0);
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
      0 => (l10n.tutorial_plus_step_2_title, l10n.tutorial_plus_step_2_desc),
      1 => (l10n.tutorial_plus_step_3_title, l10n.tutorial_plus_step_3_desc),
      _ => (l10n.tutorial_plus_step_4_title, l10n.tutorial_plus_step_4_desc),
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
              child: _StepInfoCard(step: '${_step + 1} / 3', title: title, desc: desc, cs: cs),
            ),

            const SizedBox(height: 28),

            // ── Tahta + hata mesajı ───────────────────────
            AnimatedBuilder(
              animation: _flashAnim,
              builder:   (context, _) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _TutorialPlusBoard(
                    board:       _boards[_step],
                    constraints: _constraints[_step],
                    placed:      _placed,
                    flashValue:  _flashAnim.value,
                    hasError:    _errorMsg != null,
                    success:     _success,
                    onTap:       _onTargetTap,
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

class _TutorialPlusBoard extends StatelessWidget {
  final List<List<_TC>> board;
  final List<_PBC>      constraints;
  final int?            placed;
  final double          flashValue; // 0.0–1.0, kırmızı flash yoğunluğu
  final bool            hasError;
  final bool            success;
  final VoidCallback    onTap;

  const _TutorialPlusBoard({
    required this.board,
    required this.constraints,
    required this.placed,
    required this.flashValue,
    required this.hasError,
    required this.success,
    required this.onTap,
  });

  static const _cellSize = 58.0;
  static const _gap      = 5.0;
  static const _step     = _cellSize + _gap; // 63.0
  static const _badgeR   = 10.0; // rozet yarıçapı

  @override
  Widget build(BuildContext context) {
    const totalSize = 4 * _cellSize + 3 * _gap; // 247.0
    return SizedBox(
      width:  totalSize,
      height: totalSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // ── Katman 1: Izgara ─────────────────────────
          _buildGrid(context),
          // ── Katman 2: Kısıt rozetleri ────────────────
          ..._buildBadges(context),
        ],
      ),
    );
  }

  Widget _buildGrid(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int r = 0; r < 4; r++) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int c = 0; c < 4; c++) ...[
                _buildCell(context, board[r][c]),
                if (c < 3) const SizedBox(width: _gap),
              ],
            ],
          ),
          if (r < 3) const SizedBox(height: _gap),
        ],
      ],
    );
  }

  Widget _buildCell(BuildContext context, _TC cell) {
    final cs = Theme.of(context).colorScheme;

    // ── Hedef hücre ─────────────────────────────────
    if (cell.target) {
      // Kırmızı flash katmanı
      final flashOverlay = flashValue > 0
          ? Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color:        Colors.red.withValues(alpha: flashValue * 0.55),
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
            )
          : null;

      final Color borderColor;
      double borderWidth = 2.2;
      if (success) {
        borderColor = AppColors.success;
        borderWidth = 2.8;
      } else if (hasError) {
        borderColor = AppColors.ruleViolation;
        borderWidth = 2.8;
      } else {
        borderColor = cs.secondary;
      }

      final Color cellBg;
      final Color textColor;
      if (placed == 1) {
        cellBg    = success ? AppColors.success : AppColors.cellOne;
        textColor = Colors.white;
      } else if (placed == 0) {
        cellBg    = AppColors.cellZero;
        textColor = cs.onSurface;
      } else {
        cellBg    = cs.secondary.withValues(alpha: 0.08);
        textColor = cs.secondary;
      }

      return GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width:  _cellSize,
          height: _cellSize,
          child: Stack(
            children: [
              AnimatedContainer(
                duration:   const Duration(milliseconds: 180),
                width:      _cellSize,
                height:     _cellSize,
                decoration: BoxDecoration(
                  color:        cellBg,
                  borderRadius: BorderRadius.circular(7),
                  border:       Border.all(color: borderColor, width: borderWidth),
                ),
                alignment: Alignment.center,
                child: placed != null
                    ? Text(
                        '$placed',
                        style: TextStyle(
                          fontSize:   _cellSize * 0.45,
                          fontWeight: FontWeight.w700,
                          color:      textColor,
                          height:     1,
                        ),
                      )
                    : Icon(
                        Icons.touch_app_rounded,
                        color: cs.secondary.withValues(alpha: 0.7),
                        size:  _cellSize * 0.42,
                      ),
              ),
              if (flashOverlay != null) flashOverlay,
            ],
          ),
        ),
      );
    }

    // ── Verili hücre ────────────────────────────────
    if (cell.given && cell.value != null) {
      final Color bg = cell.value == 1
          ? AppColors.cellOne.withValues(alpha: 0.82)
          : AppColors.cellZero.withValues(alpha: 0.82);
      final Color text = cell.value == 1 ? Colors.white : cs.onSurface;

      return Container(
        width:      _cellSize,
        height:     _cellSize,
        decoration: BoxDecoration(
          color:        bg,
          borderRadius: BorderRadius.circular(7),
          border:       Border.all(color: cs.outlineVariant.withValues(alpha: 0.5), width: 0.8),
        ),
        alignment: Alignment.center,
        child: Text(
          '${cell.value}',
          style: TextStyle(
            fontSize:   _cellSize * 0.45,
            fontWeight: FontWeight.w700,
            color:      text,
            height:     1,
          ),
        ),
      );
    }

    // ── Boş hücre ───────────────────────────────────
    return Container(
      width:      _cellSize,
      height:     _cellSize,
      decoration: BoxDecoration(
        color:        Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 0.5),
      ),
    );
  }

  List<Widget> _buildBadges(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return constraints.map((c) {
      final double cx, cy;
      if (c.horizontal) {
        cx = c.col1 * _step + _cellSize + _gap / 2;
        cy = c.row1 * _step + _cellSize / 2;
      } else {
        cx = c.col1 * _step + _cellSize / 2;
        cy = c.row1 * _step + _cellSize + _gap / 2;
      }
      return Positioned(
        left: cx - _badgeR,
        top:  cy - _badgeR,
        child: _ConstraintBadge(isEqual: c.isEqual, radius: _badgeR, cs: cs),
      );
    }).toList();
  }
}

// ── Kısıt rozeti ─────────────────────────────────────────────

class _ConstraintBadge extends StatelessWidget {
  final bool        isEqual;
  final double      radius;
  final ColorScheme cs;

  const _ConstraintBadge({
    required this.isEqual,
    required this.radius,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    final symbol = isEqual ? '=' : '×';
    final size   = radius * 2;
    return SizedBox(
      width:  size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: cs.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: cs.onSurface.withValues(alpha: 0.30),
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color:      cs.shadow.withValues(alpha: 0.12),
              blurRadius: 3,
            ),
          ],
        ),
        child: Center(
          child: Text(
            symbol,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize:   size * 0.58,
              fontWeight: FontWeight.w800,
              color:      isEqual
                  ? AppColors.primary.withValues(alpha: 0.9)
                  : AppColors.ruleViolation.withValues(alpha: 0.9),
              height:     1,
            ),
          ),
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
              color:         cs.secondary.withValues(alpha: 0.7),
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
            const Icon(Icons.warning_amber_rounded, color: AppColors.ruleViolation, size: 18),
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
