import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

// ── Constraint model ──────────────────────────────────────────────────────────

enum _ConstraintType { equal, different }

class _Constraint {
  final int row1, col1, row2, col2;
  final _ConstraintType type;

  const _Constraint(
    this.row1,
    this.col1,
    this.row2,
    this.col2,
    this.type,
  );

  bool get isHorizontal => row1 == row2 && col2 == col1 + 1;
}

// ── Step board data ───────────────────────────────────────────────────────────

class _PlusStepBoard {
  final List<List<int?>> given;
  final Map<String, int> targets;
  final List<_Constraint> constraints;

  const _PlusStepBoard({
    required this.given,
    required this.targets,
    this.constraints = const [],
  });
}

const _kPlusBoards = [
  // Step 0: = sign — row 0: [1, ?, ...] with = between (0,0)-(0,1); target (0,1)=1
  _PlusStepBoard(
    given: [
      [1, null, null, null],
      [null, null, null, null],
      [null, null, null, null],
      [null, null, null, null],
    ],
    targets: {'0,1': 1},
    constraints: [
      _Constraint(0, 0, 0, 1, _ConstraintType.equal),
    ],
  ),
  // Step 1: × sign — row 0: [0, ?, ...] with × between (0,0)-(0,1); target (0,1)=1
  _PlusStepBoard(
    given: [
      [0, null, null, null],
      [null, null, null, null],
      [null, null, null, null],
      [null, null, null, null],
    ],
    targets: {'0,1': 1},
    constraints: [
      _Constraint(0, 0, 0, 1, _ConstraintType.different),
    ],
  ),
  // Step 2: Combined — row 0: [0, ?, 1, ...] with = (0,0)-(0,1) and × (0,1)-(0,2); target (0,1)=0
  _PlusStepBoard(
    given: [
      [0, null, 1, null],
      [null, null, null, null],
      [null, null, null, null],
      [null, null, null, null],
    ],
    targets: {'0,1': 0},
    constraints: [
      _Constraint(0, 0, 0, 1, _ConstraintType.equal),
      _Constraint(0, 1, 0, 2, _ConstraintType.different),
    ],
  ),
];

const _kPlusIcons = [
  Icons.drag_handle_rounded,
  Icons.close_rounded,
  Icons.hub_outlined,
];

// ── Page ──────────────────────────────────────────────────────────────────────

class TutorialPlusPage extends StatefulWidget {
  const TutorialPlusPage({super.key});

  @override
  State<TutorialPlusPage> createState() => _TutorialPlusPageState();
}

class _TutorialPlusPageState extends State<TutorialPlusPage> {
  static const _totalSteps = 3;
  static const _cellSize = 52.0;
  static const _badgeSlot = 20.0;
  static const _gap = 4.0;

  int _step = 0;
  final Map<String, int?> _answers = {};
  bool _showError = false;
  bool _stepDone = false;

  void _onCellTap(int row, int col) {
    final key = '$row,$col';
    final board = _kPlusBoards[_step];
    if (!board.targets.containsKey(key)) return;
    if (_answers[key] != null && _answers[key] == board.targets[key]) return;

    final current = _answers[key];
    final next = current == null ? 1 : (current == 1 ? 0 : null);

    setState(() {
      _answers[key] = next;
      _showError = false;
    });

    if (next == null) return;

    if (next == board.targets[key]) {
      _checkDone();
    } else {
      setState(() => _showError = true);
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (!mounted) return;
        setState(() {
          _answers[key] = null;
          _showError = false;
        });
      });
    }
  }

  void _checkDone() {
    final board = _kPlusBoards[_step];
    final allCorrect = board.targets.keys.every(
      (k) => _answers[k] == board.targets[k],
    );
    if (allCorrect) setState(() => _stepDone = true);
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
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isLastStep = _step == _totalSteps - 1;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          l10n.tutorialPlusTitle,
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: ColorTokens.primary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              l10n.tutorialSkip,
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: _ProgressDots(current: _step, total: _totalSteps),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  Spacing.md, 4, Spacing.md, 0,
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  child: _PlusStepContent(
                    key: ValueKey(_step),
                    icon: _kPlusIcons[_step],
                    title: _stepTitle(l10n),
                    desc: _stepDesc(l10n),
                    board: _kPlusBoards[_step],
                    answers: _answers,
                    onCellTap: _onCellTap,
                    cellSize: _cellSize,
                    badgeSlot: _badgeSlot,
                    gap: _gap,
                  ),
                ),
              ),
            ),

            // Error banner
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              child: _showError
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Spacing.md,
                        vertical: 6,
                      ),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 14,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Text(
                          l10n.tutorialTryAgain,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.red.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(
                Spacing.md, 6, Spacing.md, Spacing.md,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _stepDone ? _advance : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: ColorTokens.primary,
                    foregroundColor: ColorTokens.onPrimary,
                    disabledBackgroundColor:
                        ColorTokens.primary.withValues(alpha: 0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Spacing.radiusMd),
                    ),
                  ),
                  child: Text(
                    isLastStep ? l10n.tutorialFinish : l10n.tutorialNext,
                    style: AppTextStyles.titleSmall.copyWith(
                      fontWeight: FontWeight.w700,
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

  String _stepTitle(AppLocalizations l10n) => switch (_step) {
        0 => l10n.tutorial_p_1_title,
        1 => l10n.tutorial_p_2_title,
        _ => l10n.tutorial_p_3_title,
      };

  String _stepDesc(AppLocalizations l10n) => switch (_step) {
        0 => l10n.tutorial_p_1_desc,
        1 => l10n.tutorial_p_2_desc,
        _ => l10n.tutorial_p_3_desc,
      };
}

// ── Step Content ──────────────────────────────────────────────────────────────

class _PlusStepContent extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  final _PlusStepBoard board;
  final Map<String, int?> answers;
  final void Function(int, int) onCellTap;
  final double cellSize;
  final double badgeSlot;
  final double gap;

  const _PlusStepContent({
    super.key,
    required this.icon,
    required this.title,
    required this.desc,
    required this.board,
    required this.answers,
    required this.onCellTap,
    required this.cellSize,
    required this.badgeSlot,
    required this.gap,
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
        _PlusMiniBoard(
          board: board,
          answers: answers,
          onCellTap: onCellTap,
          cellSize: cellSize,
          badgeSlot: badgeSlot,
          gap: gap,
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

// ── Plus Mini Board ──────────────────────────────────────────────────────────

class _PlusMiniBoard extends StatelessWidget {
  final _PlusStepBoard board;
  final Map<String, int?> answers;
  final void Function(int, int) onCellTap;
  final double cellSize;
  final double badgeSlot;
  final double gap;

  const _PlusMiniBoard({
    super.key,
    required this.board,
    required this.answers,
    required this.onCellTap,
    required this.cellSize,
    required this.badgeSlot,
    required this.gap,
  });

  _Constraint? _hConstraint(int row, int col) {
    try {
      return board.constraints.firstWhere(
        (c) => c.isHorizontal && c.row1 == row && c.col1 == col,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(4, (row) {
        return Padding(
          padding: EdgeInsets.only(bottom: row < 3 ? gap : 0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int col = 0; col < 4; col++) ...[
                _PlusCell(
                  value: board.given[row][col],
                  isTarget: board.targets.containsKey('$row,$col'),
                  userAnswer: answers['$row,$col'],
                  correctAnswer: board.targets['$row,$col'],
                  size: cellSize,
                  onTap: () => onCellTap(row, col),
                ),
                if (col < 3)
                  _HBadge(
                    constraint: _hConstraint(row, col),
                    slot: badgeSlot,
                    height: cellSize,
                  ),
              ],
            ],
          ),
        );
      }),
    );
  }
}

// ── Plus Cell ─────────────────────────────────────────────────────────────────

class _PlusCell extends StatelessWidget {
  final int? value;
  final bool isTarget;
  final int? userAnswer;
  final int? correctAnswer;
  final double size;
  final VoidCallback onTap;

  const _PlusCell({
    required this.value,
    required this.isTarget,
    required this.userAnswer,
    required this.correctAnswer,
    required this.size,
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
        color: isOne ? ColorTokens.primary : cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(Spacing.radiusSm),
        border: !isOne ? Border.all(color: cs.outline, width: 1.5) : null,
      ),
      alignment: Alignment.center,
      child: Text(
        isOne ? '1' : '0',
        style: TextStyle(
          fontSize: size * 0.38,
          fontWeight: FontWeight.w800,
          color: isOne ? ColorTokens.onPrimary : cs.onSurface,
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

// ── Horizontal Constraint Badge ───────────────────────────────────────────────

class _HBadge extends StatelessWidget {
  final _Constraint? constraint;
  final double slot;
  final double height;

  const _HBadge({this.constraint, required this.slot, required this.height});

  @override
  Widget build(BuildContext context) {
    if (constraint == null) return SizedBox(width: slot, height: height);

    final isEqual = constraint!.type == _ConstraintType.equal;
    final badgeColor = isEqual ? Colors.green : Colors.orange;

    return SizedBox(
      width: slot,
      height: height,
      child: Center(
        child: Container(
          width: slot - 4,
          height: slot - 4,
          decoration: BoxDecoration(
            color: badgeColor.shade50,
            shape: BoxShape.circle,
            border: Border.all(color: badgeColor.shade400, width: 1.5),
          ),
          alignment: Alignment.center,
          child: Text(
            isEqual ? '=' : '×',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: badgeColor.shade700,
              height: 1,
            ),
          ),
        ),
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
            color: i <= current ? ColorTokens.primary : cs.outlineVariant,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}
