import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:binarix/core/services/haptic_service.dart';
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
  bool get isVertical   => col1 == col2 && row2 == row1 + 1;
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
  // Step 0: = sign — [1,?,0,0]; = between (0,0)-(0,1); target (0,1)=1
  _PlusStepBoard(
    given: [
      [1, null, 0, 0],
      [0, 1, 1, 0],
      [1, 0, 0, 1],
      [0, 1, 0, 1],
    ],
    targets: {'0,1': 1},
    constraints: [
      _Constraint(0, 0, 0, 1, _ConstraintType.equal),
    ],
  ),
  // Step 1: × sign — [0,?,0,1]; × between (0,0)-(0,1); target (0,1)=1
  _PlusStepBoard(
    given: [
      [0, null, 0, 1],
      [1, 0, 1, 0],
      [0, 1, 1, 0],
      [1, 1, 0, 0],
    ],
    targets: {'0,1': 1},
    constraints: [
      _Constraint(0, 0, 0, 1, _ConstraintType.different),
    ],
  ),
  // Step 2: Combined = and × — [0,?,1,?]; = (0,0)-(0,1) and × (0,1)-(0,2); targets (0,1)=0 (0,3)=1
  _PlusStepBoard(
    given: [
      [0, null, 1, null],
      [1, 0, 0, 1],
      [0, 1, 1, 0],
      [1, 1, 0, 0],
    ],
    targets: {'0,1': 0, '0,3': 1},
    constraints: [
      _Constraint(0, 0, 0, 1, _ConstraintType.equal),
      _Constraint(0, 1, 0, 2, _ConstraintType.different),
    ],
  ),
  // Step 3: Practice — rows 2-3 given; targets in rows 0-1 using = × and balance
  _PlusStepBoard(
    given: [
      [1, null, null, 0],
      [null, 0, 1, null],
      [1, 0, 1, 0],
      [0, 1, 0, 1],
    ],
    targets: {'0,1': 1, '0,2': 0, '1,0': 0, '1,3': 1},
    constraints: [
      _Constraint(0, 0, 0, 1, _ConstraintType.equal),
      _Constraint(0, 1, 0, 2, _ConstraintType.different),
      _Constraint(1, 0, 1, 1, _ConstraintType.equal),
    ],
  ),
];

const _kPlusIcons = [
  Icons.drag_handle_rounded,
  Icons.close_rounded,
  Icons.hub_outlined,
  Icons.sports_score_outlined,
];

// ── Page ──────────────────────────────────────────────────────────────────────

class TutorialPlusPage extends StatefulWidget {
  const TutorialPlusPage({super.key});

  @override
  State<TutorialPlusPage> createState() => _TutorialPlusPageState();
}

class _TutorialPlusPageState extends State<TutorialPlusPage> {
  static const _totalSteps = 4;
  static const _cellSize = 52.0;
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
      HapticService.instance.lightImpact();
      _checkDone();
    } else {
      setState(() => _showError = true);
      final correctVal = board.targets[key];
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (!mounted) return;
        if (_answers[key] == correctVal) return;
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
                    gap: _gap,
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
        0 => l10n.tutorial_p_1_title,
        1 => l10n.tutorial_p_2_title,
        2 => l10n.tutorial_p_3_title,
        _ => l10n.tutorial_p_4_title,
      };

  String _stepDesc(AppLocalizations l10n) => switch (_step) {
        0 => l10n.tutorial_p_1_desc,
        1 => l10n.tutorial_p_2_desc,
        2 => l10n.tutorial_p_3_desc,
        _ => l10n.tutorial_p_4_desc,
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
          gap: gap,
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

// ── Plus Mini Board ───────────────────────────────────────────────────────────
// Matches BoardWidget's Stack+Positioned overlay approach for constraint badges.

class _PlusMiniBoard extends StatelessWidget {
  final _PlusStepBoard board;
  final Map<String, int?> answers;
  final void Function(int, int) onCellTap;
  final double cellSize;
  final double gap;

  const _PlusMiniBoard({
    required this.board,
    required this.answers,
    required this.onCellTap,
    required this.cellSize,
    required this.gap,
  });

  @override
  Widget build(BuildContext context) {
    const n = 4;
    final step = cellSize + gap;
    final gridSide = cellSize * n + gap * (n - 1);
    final badgeSize = (cellSize * 0.31).clamp(12.0, 22.0);

    return SizedBox(
      width: gridSide,
      height: gridSide,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Grid cells
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int row = 0; row < n; row++) ...[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int col = 0; col < n; col++) ...[
                      _PlusCell(
                        value: board.given[row][col],
                        isTarget: board.targets.containsKey('$row,$col'),
                        userAnswer: answers['$row,$col'],
                        correctAnswer: board.targets['$row,$col'],
                        size: cellSize,
                        onTap: () => onCellTap(row, col),
                      ),
                      if (col < n - 1) SizedBox(width: gap),
                    ],
                  ],
                ),
                if (row < n - 1) SizedBox(height: gap),
              ],
            ],
          ),
          // Constraint badge overlays — identical positioning to BoardWidget
          for (final c in board.constraints)
            Positioned(
              left: c.isHorizontal
                  ? c.col1 * step + cellSize + gap / 2 - badgeSize / 2
                  : c.col1 * step + cellSize / 2 - badgeSize / 2,
              top: c.isHorizontal
                  ? c.row1 * step + cellSize / 2 - badgeSize / 2
                  : c.row1 * step + cellSize + gap / 2 - badgeSize / 2,
              child: _ConstraintBadge(type: c.type, size: badgeSize),
            ),
        ],
      ),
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

// ── Constraint Badge — matches _ConstraintBadge in board_widget.dart ─────────

class _ConstraintBadge extends StatelessWidget {
  final _ConstraintType type;
  final double size;

  const _ConstraintBadge({required this.type, required this.size});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final symbol = type == _ConstraintType.equal ? '=' : '×';

    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: cs.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: cs.onSurface.withValues(alpha: 0.18),
            width: 0.8,
          ),
          boxShadow: [
            BoxShadow(
              color: cs.shadow.withValues(alpha: 0.08),
              blurRadius: 2,
            ),
          ],
        ),
        child: Center(
          child: Transform.scale(
            scale: 1.4,
            child: Text(
              symbol,
              textAlign: TextAlign.center,
              textHeightBehavior: const TextHeightBehavior(
                applyHeightToFirstAscent: false,
                applyHeightToLastDescent: false,
              ),
              style: TextStyle(
                fontSize: size * 0.60,
                fontWeight: FontWeight.w800,
                color: cs.onSurface.withValues(alpha: 0.82),
                height: 1,
                leadingDistribution: TextLeadingDistribution.even,
              ),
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
