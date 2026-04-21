import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/app/theme/app_colors.dart';

// ══════════════════════════════════════════════════════════════════════════════
// TutorialPlusOverlay — 4 adımlı Binary+ etkileşimli tutorial
//
// Adım 0 — Giriş       : Bir = kısıtı, 1 hedef hücre (tanışma)
// Adım 1 — Eşitlik (=) : = kısıtı açıklanır, yanlış yanıt kırmızı flash
// Adım 2 — Zıtlık (×)  : × kısıtı açıklanır
// Adım 3 — Kombine     : Her iki kısıt aynı anda
//
// Her adımda 6×6 tahta + kısıt rozetleri (= / ×) gösterilir.
// Hedef hücreler pulse animasyonuyla parlar.
// Yanlış hamle → kırmızı flash. Doğru → yeşil → sonraki adım.
// ══════════════════════════════════════════════════════════════════════════════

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

// ── Modeller ──────────────────────────────────────────────────────────────────

class _TC {
  final int?   value;
  final bool   given;
  final int    targetIdx; // -1 = hedef değil
  const _TC({this.value, this.given = false, this.targetIdx = -1});
  bool get isTarget => targetIdx >= 0;
}

class _PBC {
  final int  row1, col1;
  final bool horizontal;
  final bool isEqual;
  const _PBC({
    required this.row1,
    required this.col1,
    required this.horizontal,
    required this.isEqual,
  });
}

class _StepData {
  final List<List<_TC>> board;
  final List<_PBC>      constraints;
  final List<int>       correctValues;
  final List<int>       wrongValues;
  const _StepData({
    required this.board,
    required this.constraints,
    required this.correctValues,
    required this.wrongValues,
  });
}

// ── Adım tahtaları (6×6) ──────────────────────────────────────────────────────

const _g = true;

/// Adım 0 — Giriş: = kısıtı, (0,0)=1 ile (0,1)=hedef
/// Kullanıcı 0 koyarsa: 1≠0 → ihlal; 1 koyarsa: 1=1 ✓
const _plus0 = _StepData(
  board: [
    [_TC(value:1,given:_g), _TC(targetIdx:0),      _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g)],
    [_TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:0,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
    [_TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
  ],
  constraints: [_PBC(row1:0, col1:0, horizontal:true, isEqual:true)],
  correctValues: [1],
  wrongValues:   [0],
);

/// Adım 1 — Eşitlik (=): (0,0)=1 ile (0,1)=hedef
const _plus1 = _StepData(
  board: [
    [_TC(value:1,given:_g), _TC(targetIdx:0),      _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
    [_TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
    [_TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
  ],
  constraints: [_PBC(row1:0, col1:0, horizontal:true, isEqual:true)],
  correctValues: [1],
  wrongValues:   [0],
);

/// Adım 2 — Zıtlık (×): (0,0)=0, (1,0)=hedef
const _plus2 = _StepData(
  board: [
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
    [_TC(targetIdx:0),      _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
    [_TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:0,given:_g)],
    [_TC(value:0,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g)],
    [_TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
  ],
  constraints: [_PBC(row1:0, col1:0, horizontal:false, isEqual:false)],
  correctValues: [1],
  wrongValues:   [0],
);

/// Adım 3 — Kombine: yatay = (1,0)–(1,1) + dikey × (0,1)–(1,1)
/// Sol=1 (=) → hedef=1; üst=0 (×) → hedef≠0 → hedef=1
const _plus3 = _StepData(
  board: [
    [_TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
    [_TC(value:1,given:_g), _TC(targetIdx:0),       _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g),  _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
    [_TC(value:1,given:_g), _TC(value:0,given:_g),  _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g),  _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g),  _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
  ],
  constraints: [
    _PBC(row1:1, col1:0, horizontal:true,  isEqual:true),
    _PBC(row1:0, col1:1, horizontal:false, isEqual:false),
  ],
  correctValues: [1],
  wrongValues:   [0],
);

const _plusSteps = [_plus0, _plus1, _plus2, _plus3];

// ── State ─────────────────────────────────────────────────────────────────────

class _TutorialPlusOverlayState extends State<TutorialPlusOverlay>
    with TickerProviderStateMixin {

  int _step = 0;
  late List<int?> _placed;
  late List<bool> _done;
  String? _errorMsg;

  late final AnimationController _pulseCtrl;
  late final AnimationController _flashCtrl;
  late final AnimationController _stepCtrl;
  late final Animation<double>   _flashAnim;
  late final Animation<double>   _stepFade;

  @override
  void initState() {
    super.initState();
    _resetStep();

    _pulseCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _flashCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 600),
    );
    _flashAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 3),
    ]).animate(_flashCtrl);

    _stepCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 320),
    );
    _stepFade = CurvedAnimation(parent: _stepCtrl, curve: Curves.easeOut);
    _stepCtrl.value = 1.0;
  }

  void _resetStep() {
    final count = _plusSteps[_step].correctValues.length;
    _placed         = List.filled(count, null);
    _done           = List.filled(count, false);
    _errorMsg       = null;
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _flashCtrl.dispose();
    _stepCtrl.dispose();
    super.dispose();
  }

  void _onTargetTap(int idx) {
    if (_done[idx]) return;
    HapticFeedback.lightImpact();

    // Döngü: null → 0 (yanlış değer önce) → 1 → null
    final next = switch (_placed[idx]) { null => 0, 0 => 1, _ => null };
    setState(() {
      _placed[idx] = next;
      _errorMsg    = null;
    });
    if (next != null) _validate(idx, next);
  }

  void _validate(int idx, int placed) {
    final step = _plusSteps[_step];
    if (placed == step.wrongValues[idx]) {
      HapticFeedback.mediumImpact();
      final msg = switch (_step) {
        1 => widget.l10n.tutorialPlusErrorEqual,
        2 => widget.l10n.tutorialPlusErrorDifferent,
        3 => widget.l10n.tutorialPlusErrorBoth,
        _ => widget.l10n.tutorialPlusErrorEqual,
      };
      setState(() => _errorMsg = msg);
      _flashCtrl.forward(from: 0);
    } else if (placed == step.correctValues[idx]) {
      HapticFeedback.heavyImpact();
      Future<void>.delayed(const Duration(milliseconds: 600), () {
        if (!mounted) return;
        setState(() => _done[idx] = true);
        if (_done.every((d) => d)) {
          Future<void>.delayed(const Duration(milliseconds: 500), _advanceStep);
        }
      });
    }
  }

  Future<void> _advanceStep() async {
    if (!mounted) return;
    if (_step >= 3) { widget.onFinish(); return; }
    await _stepCtrl.reverse();
    if (!mounted) return;
    setState(() { _step++; _resetStep(); });
    await _stepCtrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final cs   = Theme.of(context).colorScheme;

    final titles = [
      l10n.tutorial_plus_step_1_title,
      l10n.tutorial_plus_step_2_title,
      l10n.tutorial_plus_step_3_title,
      l10n.tutorial_plus_step_4_title,
    ];
    final descs = [
      l10n.tutorial_plus_step_1_desc,
      l10n.tutorial_plus_step_2_desc,
      l10n.tutorial_plus_step_3_desc,
      l10n.tutorial_plus_step_4_desc,
    ];

    return Material(
      color: Colors.black.withValues(alpha: 0.85),
      child: SafeArea(
        child: Column(
          children: [
            // ── Üst çubuk: ilerleme noktaları + atla ──────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                children: [
                  _ProgressDots(current: _step, total: 4),
                  const Spacer(),
                  TextButton(
                    onPressed: widget.onSkip,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white60,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    ),
                    child: Text(l10n.tutorialSkip, style: const TextStyle(fontSize: 13)),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // ── Tahta ─────────────────────────────────────────────
            FadeTransition(
              opacity: _stepFade,
              child: AnimatedBuilder(
                animation: _flashAnim,
                builder: (context, child) => _TutorialPlusBoard(
                  stepData:   _plusSteps[_step],
                  placed:     _placed,
                  done:       _done,
                  hasError:   _errorMsg != null,
                  flashValue: _flashAnim.value,
                  pulseCtrl:  _pulseCtrl,
                  onTap:      _onTargetTap,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ── Hata mesajı ───────────────────────────────────────
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: _errorMsg != null
                  ? Padding(
                      key:     const ValueKey('err'),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child:   _ErrorBanner(message: _errorMsg!),
                    )
                  : const SizedBox(key: ValueKey('none'), height: 0),
            ),

            const SizedBox(height: 12),

            const Spacer(),

            // ── Alt bilgi kartı ───────────────────────────────────
            FadeTransition(
              opacity: _stepFade,
              child: _BottomInfoCard(
                step:    _step,
                total:   4,
                title:   titles[_step],
                desc:    descs[_step],
                cs:      cs,
                allDone: _done.every((d) => d),
                isLast:  _step == 3,
                onNext:  _advanceStep,
                l10n:    l10n,
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ── İlerleme noktaları ────────────────────────────────────────────────────────

class _ProgressDots extends StatelessWidget {
  final int current;
  final int total;
  const _ProgressDots({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(total, (i) {
        final active = i == current;
        final done   = i < current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width:    active ? 22 : 8,
          height:   8,
          margin:   const EdgeInsets.only(right: 6),
          decoration: BoxDecoration(
            color:        done
                ? AppColors.success.withValues(alpha: 0.7)
                : active
                    ? AppColors.primary
                    : Colors.white.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

// ── Tahta widget ──────────────────────────────────────────────────────────────

class _TutorialPlusBoard extends StatelessWidget {
  final _StepData           stepData;
  final List<int?>          placed;
  final List<bool>          done;
  final bool                hasError;
  final double              flashValue;
  final AnimationController pulseCtrl;
  final void Function(int)  onTap;

  const _TutorialPlusBoard({
    required this.stepData,
    required this.placed,
    required this.done,
    required this.hasError,
    required this.flashValue,
    required this.pulseCtrl,
    required this.onTap,
  });

  static const _cellSize = 48.0;
  static const _gap      = 5.0;
  static const _stride   = _cellSize + _gap;
  static const _badgeR   = 11.0;

  @override
  Widget build(BuildContext context) {
    const totalSize = 6 * _cellSize + 5 * _gap;
    return SizedBox(
      width:  totalSize,
      height: totalSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _buildGrid(context),
          ..._buildBadges(context),
        ],
      ),
    );
  }

  Widget _buildGrid(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int r = 0; r < 6; r++) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int c = 0; c < 6; c++) ...[
                _buildCell(context, stepData.board[r][c]),
                if (c < 5) const SizedBox(width: _gap),
              ],
            ],
          ),
          if (r < 5) const SizedBox(height: _gap),
        ],
      ],
    );
  }

  Widget _buildCell(BuildContext context, _TC cell) {
    final cs = Theme.of(context).colorScheme;

    // ── Hedef hücre ───────────────────────────────────────────────────────────
    if (cell.isTarget) {
      final idx     = cell.targetIdx;
      final isDone  = done[idx];
      final isError = hasError && !isDone;
      final v       = placed[idx];

      return GestureDetector(
        onTap: () => onTap(idx),
        child: AnimatedBuilder(
          animation: pulseCtrl,
          builder: (context, _) {
            final pulse = isDone ? 0.0 : (0.4 + pulseCtrl.value * 0.6);

            Color borderColor;
            double borderWidth;
            Color bgColor;

            if (isDone) {
              borderColor = AppColors.success;
              borderWidth = 2.5;
              bgColor     = AppColors.success.withValues(alpha: 0.22);
            } else if (isError) {
              borderColor = AppColors.ruleViolation;
              borderWidth = 2.5;
              bgColor     = v != null
                  ? (v == 1 ? AppColors.cellOne : AppColors.cellZero).withValues(alpha: 0.85)
                  : AppColors.ruleViolation.withValues(alpha: 0.10);
            } else if (v != null) {
              borderColor = cs.secondary.withValues(alpha: 0.8);
              borderWidth = 2.0;
              bgColor     = (v == 1 ? AppColors.cellOne : AppColors.cellZero).withValues(alpha: 0.9);
            } else {
              borderColor = cs.secondary.withValues(alpha: pulse);
              borderWidth = 2.0;
              bgColor     = cs.secondary.withValues(alpha: 0.07);
            }

            return SizedBox(
              width:  _cellSize,
              height: _cellSize,
              child: Stack(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width:  _cellSize,
                    height: _cellSize,
                    decoration: BoxDecoration(
                      color:        bgColor,
                      borderRadius: BorderRadius.circular(8),
                      border:       Border.all(color: borderColor, width: borderWidth),
                      boxShadow: isDone
                          ? [BoxShadow(color: AppColors.success.withValues(alpha: 0.35), blurRadius: 8)]
                          : isError
                              ? null
                              : [BoxShadow(color: cs.secondary.withValues(alpha: pulse * 0.45), blurRadius: 8 * pulse)],
                    ),
                    alignment: Alignment.center,
                    child: isDone
                        ? Icon(Icons.check_rounded, color: AppColors.success, size: _cellSize * 0.45)
                        : v != null
                            ? Text(
                                '$v',
                                style: TextStyle(
                                  fontSize:   _cellSize * 0.44,
                                  fontWeight: FontWeight.w700,
                                  color:      v == 1 ? Colors.white : cs.onSurface,
                                  height:     1,
                                ),
                              )
                            : Icon(
                                Icons.touch_app_rounded,
                                color: cs.secondary.withValues(alpha: 0.6 + pulseCtrl.value * 0.4),
                                size:  _cellSize * 0.4,
                              ),
                  ),
                  // Kırmızı flash overlay
                  if (isError && flashValue > 0)
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color:        Colors.red.withValues(alpha: flashValue * 0.50),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      );
    }

    // ── Verili hücre ──────────────────────────────────────────────────────────
    if (cell.given && cell.value != null) {
      final bg   = cell.value == 1
          ? AppColors.cellOne.withValues(alpha: 0.82)
          : AppColors.cellZero.withValues(alpha: 0.82);
      final text = cell.value == 1 ? Colors.white : Theme.of(context).colorScheme.onSurface;

      return Container(
        width:  _cellSize,
        height: _cellSize,
        decoration: BoxDecoration(
          color:        bg,
          borderRadius: BorderRadius.circular(8),
          border:       Border.all(color: cs.outlineVariant.withValues(alpha: 0.45), width: 0.7),
        ),
        alignment: Alignment.center,
        child: Text(
          '${cell.value}',
          style: TextStyle(
            fontSize:   _cellSize * 0.44,
            fontWeight: FontWeight.w700,
            color:      text,
            height:     1,
          ),
        ),
      );
    }

    // ── Boş hücre ─────────────────────────────────────────────────────────────
    return Container(
      width:  _cellSize,
      height: _cellSize,
      decoration: BoxDecoration(
        color:        Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8),
        border:       Border.all(color: Colors.white.withValues(alpha: 0.12), width: 0.5),
      ),
    );
  }

  // ignore: unused_element
  ColorScheme get cs => throw UnimplementedError();

  List<Widget> _buildBadges(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return stepData.constraints.map((c) {
      final double cx, cy;
      if (c.horizontal) {
        cx = c.col1 * _stride + _cellSize + _gap / 2;
        cy = c.row1 * _stride + _cellSize / 2;
      } else {
        cx = c.col1 * _stride + _cellSize / 2;
        cy = c.row1 * _stride + _cellSize + _gap / 2;
      }
      return Positioned(
        left: cx - _badgeR,
        top:  cy - _badgeR,
        child: _ConstraintBadge(isEqual: c.isEqual, radius: _badgeR, cs: cs),
      );
    }).toList();
  }
}

// ── Kısıt rozeti ──────────────────────────────────────────────────────────────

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
    final size = radius * 2;
    return SizedBox(
      width:  size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: cs.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: isEqual
                ? AppColors.primary.withValues(alpha: 0.55)
                : AppColors.ruleViolation.withValues(alpha: 0.55),
            width: 1.6,
          ),
          boxShadow: [
            BoxShadow(color: cs.shadow.withValues(alpha: 0.15), blurRadius: 4),
          ],
        ),
        child: Center(
          child: Text(
            isEqual ? '=' : '×',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize:   size * 0.58,
              fontWeight: FontWeight.w900,
              color: isEqual
                  ? AppColors.primary
                  : AppColors.ruleViolation,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Alt bilgi kartı ───────────────────────────────────────────────────────────

class _BottomInfoCard extends StatelessWidget {
  final int              step;
  final int              total;
  final String           title;
  final String           desc;
  final ColorScheme      cs;
  final bool             allDone;
  final bool             isLast;
  final Future<void> Function() onNext;
  final AppLocalizations l10n;

  const _BottomInfoCard({
    required this.step,
    required this.total,
    required this.title,
    required this.desc,
    required this.cs,
    required this.allDone,
    required this.isLast,
    required this.onNext,
    required this.l10n,
  });

  static const _icons = [
    Icons.auto_awesome_rounded,
    Icons.drag_handle_rounded,
    Icons.close_rounded,
    Icons.join_inner_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        decoration: BoxDecoration(
          color:        cs.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color:      Colors.black.withValues(alpha: 0.35),
              blurRadius: 24,
              offset:     const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize:       MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width:  38,
                  height: 38,
                  decoration: BoxDecoration(
                    color:        cs.secondary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_icons[step], color: cs.secondary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize:   16,
                      fontWeight: FontWeight.w800,
                      color:      cs.onSurface,
                      height:     1.2,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color:        cs.secondary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${step + 1}/$total',
                    style: TextStyle(
                      fontSize:   11,
                      fontWeight: FontWeight.w700,
                      color:      cs.secondary,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Text(
              desc,
              style: TextStyle(
                fontSize:   13.5,
                fontWeight: FontWeight.w500,
                color:      cs.onSurface.withValues(alpha: 0.70),
                height:     1.5,
              ),
            ),

            const SizedBox(height: 14),

            SizedBox(
              width:  double.infinity,
              height: 44,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: allDone
                    ? FilledButton(
                        key:       const ValueKey('active'),
                        onPressed: onNext,
                        style: FilledButton.styleFrom(
                          backgroundColor: cs.secondary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          isLast ? l10n.tutorialFinish : l10n.tutorialNext,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      )
                    : Container(
                        key: const ValueKey('inactive'),
                        decoration: BoxDecoration(
                          color:        cs.surfaceContainerHighest.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.touch_app_rounded,
                              size:  16,
                              color: cs.onSurface.withValues(alpha: 0.30),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Parlayan hücreye dokun',
                              style: TextStyle(
                                fontSize:   13,
                                fontWeight: FontWeight.w600,
                                color:      cs.onSurface.withValues(alpha: 0.35),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Hata banner ───────────────────────────────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 360),
      padding:     const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color:        AppColors.ruleViolation.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
        border:       Border.all(color: AppColors.ruleViolation, width: 1.4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.ruleViolation, size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              message,
              style: const TextStyle(
                fontSize:   13.5,
                fontWeight: FontWeight.w600,
                color:      AppColors.ruleViolation,
                height:     1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
