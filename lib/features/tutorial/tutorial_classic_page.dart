import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:binarix/app/routes.dart';
import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/features/tutorial/tutorial_manager.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

// ── Step board data ───────────────────────────────────────────────────────────

class _StepBoard {
  final List<List<int?>> given; // null = no given value (target or filler)
  final Map<String, int> targets; // "row,col" → correct value
  final int? highlightedRow;
  final bool showRowCounter;

  const _StepBoard({
    required this.given,
    required this.targets,
    this.highlightedRow,
    this.showRowCounter = false,
  });
}

const _kBoards = [
  // Step 0: No Consecutive — row 2: [1, 1, ?, 0]  target (2,2)=0
  _StepBoard(
    given: [
      [0, 1, 0, 1],
      [1, 0, 1, 0],
      [1, 1, null, 0],
      [0, 0, 1, 1],
    ],
    targets: {'2,2': 0},
  ),
  // Step 1: Balance — row 1: [0, 1, 0, ?]  target (1,3)=1
  _StepBoard(
    given: [
      [1, 0, 1, 0],
      [0, 1, 0, null],
      [0, 1, 1, 0],
      [1, 0, 0, 1],
    ],
    targets: {'1,3': 1},
    highlightedRow: 1,
    showRowCounter: true,
  ),
  // Step 2: Uniqueness — row 0: [0,1,1,0] highlighted; row 1: [0,1,?,?] targets (1,2)=0 (1,3)=1
  _StepBoard(
    given: [
      [0, 1, 1, 0],
      [0, 1, null, null],
      [1, 0, 0, 1],
      [1, 0, 1, 0],
    ],
    targets: {'1,2': 0, '1,3': 1},
    highlightedRow: 0,
  ),
  // Step 3: Practice — rows 0-1 given; targets (2,2)=0 and (3,1)=0
  _StepBoard(
    given: [
      [1, 0, 1, 0],
      [0, 1, 0, 1],
      [1, 1, null, 0],
      [0, null, 1, 1],
    ],
    targets: {'2,2': 0, '3,1': 0},
  ),
];

const _kIcons = [
  Icons.block_outlined,
  Icons.balance_outlined,
  Icons.fingerprint_outlined,
  Icons.sports_score_outlined,
];

// ── Page ──────────────────────────────────────────────────────────────────────

class TutorialClassicPage extends StatefulWidget {
  final bool fromFirstLaunch;
  const TutorialClassicPage({super.key, this.fromFirstLaunch = false});

  @override
  State<TutorialClassicPage> createState() => _TutorialClassicPageState();
}

class _TutorialClassicPageState extends State<TutorialClassicPage> {
  static const _totalSteps = 4;
  static const _cellSize = 56.0;
  static const _gap = 4.0;

  int _step = 0;
  final Map<String, int?> _answers = {};
  bool _showError = false;
  bool _stepDone = false;
  bool _showCelebration = false;
  int _errorTick = 0;
  int _correctTick = 0;

  @override
  void initState() {
    super.initState();
    if (widget.fromFirstLaunch) {
      TutorialManager(di.sl<SharedPreferences>()).markFirstLaunchShown();
    }
  }

  void _onCellTap(int row, int col) {
    final key = '$row,$col';
    final board = _kBoards[_step];
    if (!board.targets.containsKey(key)) return;
    // Already correct — ignore further taps
    if (_answers[key] != null && _answers[key] == board.targets[key]) return;

    // Cycle: null → 1 → 0 → null
    final current = _answers[key];
    final next = current == null ? 1 : (current == 1 ? 0 : null);

    setState(() {
      _answers[key] = next;
      _showError = false;
    });

    if (next == null) return;

    if (next == board.targets[key]) {
      HapticService.instance.lightImpact();
      setState(() => _correctTick++);
      _checkDone();
    } else {
      setState(() {
        _showError = true;
        _errorTick++;
      });
      final correctVal = board.targets[key];
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (!mounted) return;
        // Don't reset if the user already corrected this cell
        if (_answers[key] == correctVal) return;
        setState(() {
          _answers[key] = null;
          _showError = false;
        });
      });
    }
  }

  void _checkDone() {
    final board = _kBoards[_step];
    final allCorrect = board.targets.keys.every(
      (k) => _answers[k] == board.targets[k],
    );
    if (!allCorrect) return;
    setState(() {
      _stepDone = true;
      _showError = false;
    });
    final stepAtStart = _step;
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      if (_step == stepAtStart) _advance();
    });
  }

  void _advance() {
    if (_step < _totalSteps - 1) {
      setState(() {
        _step++;
        _answers.clear();
        _showError = false;
        _stepDone = false;
      });
    } else {
      _completeTutorial();
    }
  }

  /// Tüm adımlar tamamlandı — kutlama animasyonunu göster, ardından yönlendir.
  void _completeTutorial() {
    setState(() => _showCelebration = true);
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      _finish();
    });
  }

  void _finish() {
    if (widget.fromFirstLaunch) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.menu);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: !widget.fromFirstLaunch,
        title: Text(
          l10n.tutorialClassicTitle,
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: ColorTokens.primary,
          ),
        ),
        actions: _showCelebration
            ? null
            : [
                TextButton(
                  onPressed: _finish,
                  child: Text(
                    l10n.tutorialSkip,
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                ),
              ],
      ),
      body: SafeArea(
        child: _showCelebration
            ? _CelebrationView(
                title: l10n.tutorialCompleteTitle,
                subtitle: l10n.tutorialReady,
              )
            : Column(
          children: [
            // Progress dots
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: _ProgressDots(current: _step, total: _totalSteps),
            ),

            // Scrollable step content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  Spacing.md, 4, Spacing.md, 0,
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  child: _StepContent(
                    key: ValueKey(_step),
                    icon: _kIcons[_step],
                    title: _stepTitle(l10n),
                    desc: _stepDesc(l10n),
                    board: _kBoards[_step],
                    answers: _answers,
                    onCellTap: _onCellTap,
                    cellSize: _cellSize,
                    gap: _gap,
                    errorTick: _errorTick,
                    correctTick: _correctTick,
                  ),
                ),
              ),
            ),

            // Feedback banner
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              child: _stepDone
                  ? _feedbackBanner(
                      color: Colors.green,
                      text: _step == _totalSteps - 1
                          ? l10n.tutorialReady
                          : l10n.tutorialCorrectMove,
                    )
                  : _showError
                      ? _feedbackBanner(
                          color: Colors.red,
                          text: l10n.tutorialTryAgain,
                        )
                      : const SizedBox.shrink(),
            ),

            const SizedBox(height: Spacing.md),
          ],
        ),
      ),
    );
  }

  Widget _feedbackBanner({required MaterialColor color, required String text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: 6),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        decoration: BoxDecoration(
          color: color.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.shade200),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodySmall.copyWith(
            color: color.shade700,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  String _stepTitle(AppLocalizations l10n) => switch (_step) {
        0 => l10n.tutorial_c_1_title,
        1 => l10n.tutorial_c_2_title,
        2 => l10n.tutorial_c_3_title,
        _ => l10n.tutorial_c_4_title,
      };

  String _stepDesc(AppLocalizations l10n) => switch (_step) {
        0 => l10n.tutorial_c_1_desc,
        1 => l10n.tutorial_c_2_desc,
        2 => l10n.tutorial_c_3_desc,
        _ => l10n.tutorial_c_4_desc,
      };
}

// ── Step Content ──────────────────────────────────────────────────────────────

class _StepContent extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  final _StepBoard board;
  final Map<String, int?> answers;
  final void Function(int, int) onCellTap;
  final double cellSize;
  final double gap;
  final int errorTick;
  final int correctTick;

  const _StepContent({
    super.key,
    required this.icon,
    required this.title,
    required this.desc,
    required this.board,
    required this.answers,
    required this.onCellTap,
    required this.cellSize,
    required this.gap,
    required this.errorTick,
    required this.correctTick,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: [
        CircleAvatar(
          radius: 32,
          backgroundColor: ColorTokens.primary.withValues(alpha: 0.12),
          child: Icon(icon, size: 30, color: ColorTokens.primary),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.w800,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          desc,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(
            color: cs.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 28),
        _MiniBoard(
          board: board,
          answers: answers,
          onCellTap: onCellTap,
          cellSize: cellSize,
          gap: gap,
          errorTick: errorTick,
          correctTick: correctTick,
        ),
        if (board.showRowCounter && board.highlightedRow != null) ...[
          const SizedBox(height: 16),
          _RowCounter(
            zeros: _countInRow(board, answers, 0),
            ones: _countInRow(board, answers, 1),
            target: board.given[board.highlightedRow!].length ~/ 2,
          ),
        ],
        const SizedBox(height: 8),
      ],
    );
  }

  int _countInRow(_StepBoard board, Map<String, int?> answers, int wanted) {
    final row = board.highlightedRow!;
    var count = 0;
    for (var col = 0; col < board.given[row].length; col++) {
      final value = board.given[row][col] ?? answers['$row,$col'];
      if (value == wanted) count++;
    }
    return count;
  }
}

// ── Mini Board ────────────────────────────────────────────────────────────────

class _MiniBoard extends StatelessWidget {
  final _StepBoard board;
  final Map<String, int?> answers;
  final void Function(int, int) onCellTap;
  final double cellSize;
  final double gap;
  final int errorTick;
  final int correctTick;

  const _MiniBoard({
    required this.board,
    required this.answers,
    required this.onCellTap,
    required this.cellSize,
    required this.gap,
    required this.errorTick,
    required this.correctTick,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(4, (row) {
        return Padding(
          padding: EdgeInsets.only(bottom: row < 3 ? gap : 0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(4, (col) {
              return Padding(
                padding: EdgeInsets.only(right: col < 3 ? gap : 0),
                child: _TutorialCell(
                  value: board.given[row][col],
                  isTarget: board.targets.containsKey('$row,$col'),
                  userAnswer: answers['$row,$col'],
                  correctAnswer: board.targets['$row,$col'],
                  isHighlighted: board.highlightedRow == row,
                  size: cellSize,
                  errorTick: errorTick,
                  correctTick: correctTick,
                  onTap: () => onCellTap(row, col),
                ),
              );
            }),
          ),
        );
      }),
    );
  }
}

// ── Cell ──────────────────────────────────────────────────────────────────────

class _TutorialCell extends StatelessWidget {
  final int? value;
  final bool isTarget;
  final int? userAnswer;
  final int? correctAnswer;
  final bool isHighlighted;
  final double size;
  final int errorTick;
  final int correctTick;
  final VoidCallback onTap;

  const _TutorialCell({
    required this.value,
    required this.isTarget,
    required this.userAnswer,
    required this.correctAnswer,
    required this.isHighlighted,
    required this.size,
    required this.errorTick,
    required this.correctTick,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (value != null) return _given(cs, value!);
    if (isTarget) return GestureDetector(onTap: onTap, child: _target(cs));
    return _filler(cs);
  }

  Widget _given(ColorScheme cs, int val) {
    final isOne = val == 1;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isHighlighted
            ? Colors.amber.withValues(alpha: 0.18)
            : isOne
                ? ColorTokens.primary
                : cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(Spacing.radiusSm),
        border: isHighlighted
            ? Border.all(color: Colors.amber.shade600, width: 2)
            : !isOne
                ? Border.all(color: cs.outline, width: 1.5)
                : null,
      ),
      alignment: Alignment.center,
      child: Text(
        isOne ? '1' : '0',
        style: TextStyle(
          fontSize: size * 0.38,
          fontWeight: FontWeight.w800,
          color: isHighlighted
              ? Colors.amber.shade800
              : isOne
                  ? ColorTokens.onPrimary
                  : cs.onSurface,
        ),
      ),
    );
  }

  Widget _target(ColorScheme cs) {
    final hasAnswer = userAnswer != null;
    final isCorrect = hasAnswer && userAnswer == correctAnswer;
    final isWrong = hasAnswer && !isCorrect;

    final Color bg;
    final Color border;
    final Color textColor;

    if (isCorrect) {
      bg = Colors.green.withValues(alpha: 0.10);
      border = Colors.green;
      textColor = Colors.green.shade700;
    } else if (isWrong) {
      bg = Colors.red.withValues(alpha: 0.10);
      border = Colors.red;
      textColor = Colors.red.shade700;
    } else {
      bg = ColorTokens.primary.withValues(alpha: 0.06);
      border = ColorTokens.primary;
      textColor = ColorTokens.primary;
    }

    Widget cell = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(Spacing.radiusSm),
        border: Border.all(color: border, width: 2),
      ),
      alignment: Alignment.center,
      child: hasAnswer
          ? Text(
              userAnswer == 1 ? '1' : '0',
              style: TextStyle(
                fontSize: size * 0.38,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            )
          : null,
    );

    if (!hasAnswer) {
      cell = cell
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scaleXY(
            begin: 1.0,
            end: 1.05,
            duration: 800.ms,
            curve: Curves.easeInOut,
          );
    } else if (isWrong) {
      cell = cell
          .animate(key: ValueKey('shake_$errorTick'))
          .shake(duration: 400.ms, hz: 6, offset: const Offset(4, 0));
    } else if (isCorrect) {
      cell = cell
          .animate(key: ValueKey('correct_$correctTick'))
          .scaleXY(
            begin: 1.0,
            end: 1.18,
            duration: 180.ms,
            curve: Curves.easeOut,
          )
          .then()
          .scaleXY(
            begin: 1.18,
            end: 1.0,
            duration: 180.ms,
            curve: Curves.easeIn,
          );
    }

    return cell;
  }

  Widget _filler(ColorScheme cs) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(Spacing.radiusSm),
      ),
    );
  }
}

// ── Progress Dots ─────────────────────────────────────────────────────────────

class _ProgressDots extends StatelessWidget {
  final int current;
  final int total;

  const _ProgressDots({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final active = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: active ? 24 : 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color:
                i <= current ? ColorTokens.primary : cs.outlineVariant,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

// ── Row Counter ───────────────────────────────────────────────────────────────

class _RowCounter extends StatelessWidget {
  final int zeros;
  final int ones;
  final int target;

  const _RowCounter({
    required this.zeros,
    required this.ones,
    required this.target,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.lg,
        vertical: Spacing.sm,
      ),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(Spacing.radiusMd),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _CounterPill(label: '0', count: zeros, target: target),
          const SizedBox(width: Spacing.lg),
          _CounterPill(label: '1', count: ones, target: target),
        ],
      ),
    );
  }
}

class _CounterPill extends StatelessWidget {
  final String label;
  final int count;
  final int target;

  const _CounterPill({
    required this.label,
    required this.count,
    required this.target,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isOne = label == '1';
    final isComplete = count == target;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isOne ? ColorTokens.primary : cs.surface,
            borderRadius: BorderRadius.circular(Spacing.radiusSm),
            border: isOne ? null : Border.all(color: cs.outline, width: 1.5),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: isOne ? ColorTokens.onPrimary : cs.onSurface,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$count/$target',
          style: AppTextStyles.labelMedium.copyWith(
            fontWeight: FontWeight.w800,
            color: isComplete ? Colors.green.shade700 : cs.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

// ── Celebration ───────────────────────────────────────────────────────────────

class _CelebrationView extends StatelessWidget {
  final String title;
  final String subtitle;

  const _CelebrationView({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 160,
            child: Lottie.asset(
              'assets/animations/confetti.json',
              repeat: false,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.celebration_rounded,
                size: 72,
                color: ColorTokens.primary,
              ),
            ),
          ),
          const SizedBox(height: Spacing.lg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.titleLarge.copyWith(
              fontWeight: FontWeight.w800,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: Spacing.sm),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms)
        .scaleXY(begin: 0.9, end: 1.0, duration: 300.ms);
  }
}
