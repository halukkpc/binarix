import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/app/theme/app_colors.dart';

// ══════════════════════════════════════════════════════════════════════════════
// TutorialOverlay — 5 adımlı profesyonel etkileşimli tutorial
//
// Adım 0 — Hoş Geldin   : 1 hedef hücre, temel dokunuş öğretimi
// Adım 1 — Yan Yana Yasak: 2 hedef hücre, ardışık kural
// Adım 2 — Denge         : 2 hedef hücre, denge kuralı
// Adım 3 — Benzersizlik  : 1 hedef hücre, referans satır vurgusu
// Adım 4 — Pratik        : 3 hedef hücre, tüm kurallar birden
// ══════════════════════════════════════════════════════════════════════════════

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

// ── Hücre modeli ─────────────────────────────────────────────────────────────

class _TC {
  final int?  value;   // null = boş
  final bool  given;
  final int   targetIdx; // -1 = hedef değil; 0,1,2 = hedef indeksi

  const _TC({this.value, this.given = false, this.targetIdx = -1});
  bool get isTarget => targetIdx >= 0;
}

// ── Adım verisi ───────────────────────────────────────────────────────────────

class _StepData {
  /// 6×6 tahta
  final List<List<_TC>> board;

  /// Her hedef hücrenin doğru değeri (targetIdx sırasıyla)
  final List<int> correctValues;

  /// Her hedef hücrenin yanlış değeri — bu değer girilirse hata gösterilir
  final List<int> wrongValues;

  /// Vurgulanacak referans satır (-1 = yok)
  final int highlightRow;

  const _StepData({
    required this.board,
    required this.correctValues,
    required this.wrongValues,
    this.highlightRow = -1,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// 5 adımlık tahta tanımları (6×6)
// ─────────────────────────────────────────────────────────────────────────────

// ignore_for_file: prefer_const_constructors_in_immutables

const _g = true; // given kısaltması

/// Adım 0 — Hoş Geldin
/// Satır 2 = [1(g), 0(g), _, 1(g), 0(g), 1(g)]  — target[0]=boş → doğru=0
const _step0 = _StepData(
  board: [
    [_TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
    [_TC(value:1,given:_g), _TC(value:0,given:_g), _TC(targetIdx:0),      _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
    [_TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
  ],
  correctValues: [0],
  wrongValues:   [1],
);

/// Adım 1 — Yan Yana Yasak
/// Satır 0: [1(g), 1(g), _(t0), 0(g), 1(g), 0(g)]  → doğru=0, yanlış=1
/// Satır 4: [0(g), _(t1), 0(g), 1(g), 1(g), 0(g)]  → doğru=1, yanlış=0
const _step1 = _StepData(
  board: [
    [_TC(value:1,given:_g), _TC(value:1,given:_g), _TC(targetIdx:0),      _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
    [_TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
    [_TC(value:0,given:_g), _TC(targetIdx:1),      _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
    [_TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
  ],
  correctValues: [0, 1],
  wrongValues:   [1, 0],
);

/// Adım 2 — Denge
/// Satır 1: [1(g), 0(g), 1(g), _(t0), 0(g), 1(g)]  → satırda 3×1, 2×0 var; doğru=0 (denge için 0 gerekli)
/// Satır 3: [0(g), 1(g), 0(g), 1(g), _(t1), 0(g)]  → satırda 3×0, 2×1 var; doğru=1 (denge için 1 gerekli)
const _step2 = _StepData(
  board: [
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
    [_TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(targetIdx:0),      _TC(value:0,given:_g), _TC(value:1,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(targetIdx:1),      _TC(value:0,given:_g)],
    [_TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
    [_TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
  ],
  correctValues: [0, 1],
  wrongValues:   [1, 0],
);

/// Adım 3 — Benzersizlik
/// Satır 0 (referans): [1,0,1,0,1,0]
/// Satır 5: [1(g),0(g),1(g),0(g),1(g),_(t0)] → yanlış=0 (satır 0 ile aynı → K3 ihlali), doğru=1
///
/// NOT — Bilerek kabul edilen tasarım kısıtı:
/// 6 hücreli bir satırda "yanlış cevap K3 ihlali yaratır" ve "doğru cevap K2 sağlar"
/// koşullarını aynı anda sağlamak matematiksel olarak imkânsızdır.
/// Kanıt: Yanlış cevap mevcut dengeli (3+3) bir satırın kopyasını yaratıyorsa,
/// doğru cevap (tek hücre farkı) 4+2 ya da 2+4 yapar — ikisi de dengesiz.
/// Bu adımda K3 (benzersizlik) önceliklidir; K2 ihlali pedagojik olarak göze alınmıştır.
const _step3 = _StepData(
  highlightRow: 0,
  board: [
    [_TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
    [_TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
    [_TC(value:0,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
    [_TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(targetIdx:0)],
  ],
  correctValues: [1],
  wrongValues:   [0],
);

/// Adım 4 — Pratik (3 hedef hücre)
/// Satır 0: [_(t0), 1(g), 0(g), 1(g), 0(g), 1(g)]  → doğru=0
/// Satır 2: [1(g), 0(g), _(t1), 0(g), 1(g), 0(g)]  → doğru=1  (dengeli + ardışık)
/// Satır 5: [0(g), 1(g), 1(g), 0(g), _(t2), 1(g)]  → doğru=0  (dengeli)
const _step4 = _StepData(
  board: [
    [_TC(targetIdx:0),      _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
    [_TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
    [_TC(value:1,given:_g), _TC(value:0,given:_g), _TC(targetIdx:1),      _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g)],
    [_TC(value:0,given:_g), _TC(value:1,given:_g), _TC(value:1,given:_g), _TC(value:0,given:_g), _TC(targetIdx:2),      _TC(value:1,given:_g)],
  ],
  correctValues: [0, 1, 0],
  wrongValues:   [1, 0, 1],
);

const _steps = [_step0, _step1, _step2, _step3, _step4];

// ── State ─────────────────────────────────────────────────────────────────────

class _TutorialOverlayState extends State<TutorialOverlay>
    with TickerProviderStateMixin {

  int _step = 0;

  /// Hedef hücrelerin mevcut değerleri (null = boş)
  late List<int?> _placed;

  /// Hangi hedef hücrelerin doğru girişi tamamlandığı
  late List<bool> _done;

  String? _errorMsg;
  int?    _errorTargetIdx; // hangi hedef hücre hata verdi

  // Animasyonlar
  late final AnimationController _pulseCtrl;   // parlama döngüsü
  late final AnimationController _shakeCtrl;
  late final AnimationController _stepCtrl;    // adım geçişi
  late final Animation<double>   _shakeAnim;
  late final Animation<double>   _stepFade;

  @override
  void initState() {
    super.initState();
    _resetStep();

    _pulseCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _shakeCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 450),
    );
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0,   end: -9.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -9.0,  end:  9.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin:  9.0,  end: -6.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -6.0,  end:  6.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin:  6.0,  end:  0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeOut));

    _stepCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 350),
    );
    _stepFade = CurvedAnimation(parent: _stepCtrl, curve: Curves.easeOut);
    _stepCtrl.value = 1.0;
  }

  void _resetStep() {
    final count = _steps[_step].correctValues.length;
    _placed          = List.filled(count, null);
    _done            = List.filled(count, false);
    _errorMsg        = null;
    _errorTargetIdx  = null;
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _shakeCtrl.dispose();
    _stepCtrl.dispose();
    super.dispose();
  }

  void _onTargetTap(int targetIdx) {
    if (_done[targetIdx]) return;
    HapticFeedback.lightImpact();

    final current = _placed[targetIdx];
    final next = switch (current) { null => 1, 1 => 0, _ => null };

    setState(() {
      _placed[targetIdx]  = next;
      _errorMsg           = null;
      _errorTargetIdx     = null;
    });

    if (next == null) return;
    _validate(targetIdx, next);
  }

  void _validate(int targetIdx, int placed) {
    final step = _steps[_step];
    if (placed == step.wrongValues[targetIdx]) {
      HapticFeedback.mediumImpact();
      final msg = switch (_step) {
        0 => widget.l10n.tutorialErrorBalance,
        1 => widget.l10n.tutorialErrorConsecutive,
        2 => widget.l10n.tutorialErrorBalance,
        3 => widget.l10n.tutorialErrorUniqueness,
        4 => _practiceError(targetIdx),
        _ => widget.l10n.tutorialErrorConsecutive,
      };
      setState(() {
        _errorMsg       = msg;
        _errorTargetIdx = targetIdx;
      });
      _shakeCtrl.forward(from: 0);
    } else if (placed == step.correctValues[targetIdx]) {
      HapticFeedback.heavyImpact();
      Future<void>.delayed(const Duration(milliseconds: 600), () {
        if (!mounted) return;
        setState(() => _done[targetIdx] = true);
        if (_done.every((d) => d)) {
          Future<void>.delayed(const Duration(milliseconds: 500), _advanceStep);
        }
      });
    }
  }

  String _practiceError(int idx) => switch (idx) {
    0 => widget.l10n.tutorialErrorBalance,
    1 => widget.l10n.tutorialErrorConsecutive,
    _ => widget.l10n.tutorialErrorBalance,
  };

  Future<void> _advanceStep() async {
    if (!mounted) return;
    if (_step >= 4) {
      widget.onFinish();
      return;
    }
    // Fade out
    await _stepCtrl.reverse();
    if (!mounted) return;
    setState(() {
      _step++;
      _resetStep();
    });
    // Fade in
    await _stepCtrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final cs   = Theme.of(context).colorScheme;

    final titles = [
      l10n.tutorial_step_0_title,
      l10n.tutorial_step_1_title,
      l10n.tutorial_step_2_title,
      l10n.tutorial_step_3_title,
      l10n.tutorial_step_4_title,
    ];
    final descs = [
      l10n.tutorial_step_0_desc,
      l10n.tutorial_step_1_desc,
      l10n.tutorial_step_2_desc,
      l10n.tutorial_step_3_desc,
      l10n.tutorial_step_4_desc,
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
                  _ProgressDots(current: _step, total: 5),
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
            AnimatedBuilder(
              animation: _shakeAnim,
              builder: (context, child) => Transform.translate(
                offset: Offset(_shakeAnim.value, 0),
                child:  child,
              ),
              child: FadeTransition(
                opacity: _stepFade,
                child: _TutorialBoard(
                  stepData:       _steps[_step],
                  placed:         _placed,
                  done:           _done,
                  errorTargetIdx: _errorTargetIdx,
                  pulseCtrl:      _pulseCtrl,
                  onTap:          _onTargetTap,
                ),
              ),
            ),

            const SizedBox(height: 24),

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

            const SizedBox(height: 16),

            const Spacer(),

            // ── Alt bilgi kartı ───────────────────────────────────
            FadeTransition(
              opacity: _stepFade,
              child: _BottomInfoCard(
                step:    _step,
                total:   5,
                title:   titles[_step],
                desc:    descs[_step],
                cs:      cs,
                allDone: _done.every((d) => d),
                isLast:  _step == 4,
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

// ── Tahta ─────────────────────────────────────────────────────────────────────

class _TutorialBoard extends StatelessWidget {
  final _StepData            stepData;
  final List<int?>           placed;
  final List<bool>           done;
  final int?                 errorTargetIdx;
  final AnimationController  pulseCtrl;
  final void Function(int)   onTap;

  const _TutorialBoard({
    required this.stepData,
    required this.placed,
    required this.done,
    required this.errorTargetIdx,
    required this.pulseCtrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const cellSize = 48.0;
    const gap      = 4.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int r = 0; r < 6; r++) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int c = 0; c < 6; c++) ...[
                _buildCell(context, stepData.board[r][c], cellSize, r == stepData.highlightRow),
                if (c < 5) const SizedBox(width: gap),
              ],
            ],
          ),
          if (r < 5) const SizedBox(height: gap),
        ],
      ],
    );
  }

  Widget _buildCell(BuildContext context, _TC cell, double size, bool highlight) {
    final cs = Theme.of(context).colorScheme;

    // ── Hedef hücre ───────────────────────────────────────────────────────────
    if (cell.isTarget) {
      final idx       = cell.targetIdx;
      final isDone    = done[idx];
      final isError   = errorTargetIdx == idx;
      final v         = placed[idx];

      return GestureDetector(
        onTap: () => onTap(idx),
        child: AnimatedBuilder(
          animation: pulseCtrl,
          builder: (context, child) {
            final pulse = isDone ? 0.0 : (0.4 + pulseCtrl.value * 0.6);
            return Container(
              width:     size,
              height:    size,
              decoration: BoxDecoration(
                color:        isDone
                    ? AppColors.success.withValues(alpha: 0.25)
                    : isError
                        ? AppColors.ruleViolation.withValues(alpha: 0.15)
                        : v != null
                            ? (v == 1 ? AppColors.cellOne : AppColors.cellZero).withValues(alpha: 0.9)
                            : AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDone
                      ? AppColors.success
                      : isError
                          ? AppColors.ruleViolation
                          : AppColors.primary.withValues(alpha: pulse),
                  width: isDone || isError ? 2.5 : 2.0,
                ),
                boxShadow: isDone
                    ? [BoxShadow(color: AppColors.success.withValues(alpha: 0.35), blurRadius: 8)]
                    : isError
                        ? null
                        : [BoxShadow(color: AppColors.primary.withValues(alpha: pulse * 0.5), blurRadius: 8 * pulse)],
              ),
              alignment: Alignment.center,
              child: isDone
                  ? Icon(Icons.check_rounded, color: AppColors.success, size: size * 0.45)
                  : v != null
                      ? Text(
                          '$v',
                          style: TextStyle(
                            fontSize:   size * 0.44,
                            fontWeight: FontWeight.w700,
                            color:      v == 1 ? Colors.white : cs.onSurface,
                            height:     1,
                          ),
                        )
                      : Icon(
                          Icons.touch_app_rounded,
                          color: AppColors.primary.withValues(alpha: 0.6 + pulseCtrl.value * 0.4),
                          size:  size * 0.4,
                        ),
            );
          },
        ),
      );
    }

    // ── Verili hücre ──────────────────────────────────────────────────────────
    if (cell.given && cell.value != null) {
      final isRef = highlight;
      final bg = cell.value == 1
          ? AppColors.cellOne.withValues(alpha: isRef ? 0.9 : 0.82)
          : AppColors.cellZero.withValues(alpha: isRef ? 0.9 : 0.82);
      final textColor = cell.value == 1 ? Colors.white : cs.onSurface;

      return AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width:  size,
        height: size,
        decoration: BoxDecoration(
          color:        bg,
          borderRadius: BorderRadius.circular(8),
          border: isRef
              ? Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.7), width: 1.8)
              : Border.all(color: cs.outlineVariant.withValues(alpha: 0.4), width: 0.7),
          boxShadow: isRef
              ? [BoxShadow(color: const Color(0xFFFFB300).withValues(alpha: 0.25), blurRadius: 6)]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          '${cell.value}',
          style: TextStyle(
            fontSize:   size * 0.44,
            fontWeight: FontWeight.w700,
            color:      textColor,
            height:     1,
          ),
        ),
      );
    }

    // ── Boş/kilitli hücre ─────────────────────────────────────────────────────
    return Container(
      width:  size,
      height: size,
      decoration: BoxDecoration(
        color:        cs.surface.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.15), width: 0.5),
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

  // Adım ikonları
  static const _icons = [
    Icons.waving_hand_rounded,
    Icons.block_rounded,
    Icons.balance_rounded,
    Icons.fingerprint_rounded,
    Icons.school_rounded,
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
            // Üst satır: ikon + başlık
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width:  38,
                  height: 38,
                  decoration: BoxDecoration(
                    color:        cs.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_icons[step], color: cs.primary, size: 20),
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
                    color:        cs.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${step + 1}/$total',
                    style: TextStyle(
                      fontSize:   11,
                      fontWeight: FontWeight.w700,
                      color:      cs.primary,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Açıklama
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

            // İleri / Bitir butonu — yalnızca tüm hedefler tamamlandığında aktif
            SizedBox(
              width: double.infinity,
              height: 44,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: allDone
                    ? FilledButton(
                        key:       const ValueKey('active'),
                        onPressed: onNext,
                        style: FilledButton.styleFrom(
                          backgroundColor: cs.primary,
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
                        child: Text(
                          _tapHint(step),
                          style: TextStyle(
                            fontSize:   13,
                            fontWeight: FontWeight.w600,
                            color:      cs.onSurface.withValues(alpha: 0.35),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _tapHint(int s) {
    final remaining = _steps[s].correctValues.length;
    if (remaining == 1) return '↑ Parlayan hücreye dokun';
    return '↑ $remaining hücreyi doldur';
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

// ignore: unused_element
const _dummy = math.pi; // dart:math kullanımı için
