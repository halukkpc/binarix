import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/widgets/atoms/chunky_button.dart';
import 'package:binarix/engine/plus_constraints.dart';
import 'package:binarix/features/tutorial/tutorial_bloc.dart';
import 'package:binarix/features/tutorial/tutorial_event.dart';
import 'package:binarix/features/tutorial/tutorial_kind.dart';
import 'package:binarix/features/tutorial/tutorial_state.dart';

/// 6 sayfalı interaktif tutorial — swipe devre dışı, geçişler yalnızca
/// sayfa içi butonlarla yapılır. Sayfa 0'dan geri basılınca tutorial kapanır;
/// diğer sayfalardan geri basınca önceki sayfaya döner.
class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  static const int _lastPage = 5;

  late final PageController _controller;
  late final TutorialKind _kind;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _kind = context.read<TutorialBloc>().state.kind;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    context.read<TutorialBloc>().add(TutorialPageChanged(page));
    setState(() => _page = page);
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _next() => _goToPage((_page + 1).clamp(0, _lastPage));

  void _back() {
    if (_page == 0) {
      context.read<TutorialBloc>().add(const TutorialDismissed());
      Navigator.of(context).pop();
      return;
    }
    _goToPage(_page - 1);
  }

  void _skip() {
    HapticService.instance.selectionClick();
    context.read<TutorialBloc>().add(const TutorialSkipped());
    Navigator.of(context).pop();
  }

  void _finish() {
    HapticService.instance.lightImpact();
    context.read<TutorialBloc>().add(const TutorialFinished());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _back();
      },
      child: Scaffold(
        // Açık temada arka plan [SoftBubbleBackground] tarafından sağlanır.
        backgroundColor: isDark ? ColorTokens.backgroundDk : Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              if (_page > 0) Padding(
                padding: const EdgeInsets.fromLTRB(Spacing.sm, Spacing.sm, Spacing.sm, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _back,
                      icon: Icon(
                        Icons.arrow_back_rounded,
                        color: isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  physics: const NeverScrollableScrollPhysics(),
                  children: _kind == TutorialKind.plus
                      ? [
                          _PlusWelcomePage(onPlay: _next, onSkip: _skip),
                          _PlusEqualPage(onContinue: _next),
                          _PlusDifferentPage(onContinue: _next),
                          _PlusCombinedPage(onContinue: _next),
                          _PlusPracticePage(onContinue: _next),
                          _PlusFinishPage(onFinish: _finish),
                        ]
                      : [
                          _WelcomePage(onPlay: _next, onSkip: _skip),
                          _CellTapPage(onContinue: _next),
                          _Rule1Page(onContinue: _next),
                          _Rule2Page(onContinue: _next),
                          _Rule3Page(onContinue: _next),
                          _FinishPage(onFinish: _finish),
                        ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Ortak sayfa iskeleti ───────────────────────────────────────────────────

class _TutorialPageScaffold extends StatelessWidget {
  final String title;
  final String body;
  final Widget interactive;
  final Widget bottom;

  const _TutorialPageScaffold({
    required this.title,
    required this.body,
    required this.interactive,
    required this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final onVariant = isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Spacing.lg, Spacing.md, Spacing.lg, Spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: AppTextStyles.cardTitle.copyWith(color: onSurface),
          ),
          const SizedBox(height: Spacing.sm),
          Text(
            body,
            style: AppTextStyles.bodyLarge.copyWith(color: onVariant),
          ),
          const SizedBox(height: Spacing.xl),
          Center(child: interactive),
          const SizedBox(height: Spacing.xl),
          bottom,
        ],
      ),
    );
  }
}

// ── Sayfa 0 — Karşılama ────────────────────────────────────────────────────

class _WelcomePage extends StatefulWidget {
  final VoidCallback onPlay;
  final VoidCallback onSkip;

  const _WelcomePage({required this.onPlay, required this.onSkip});

  @override
  State<_WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<_WelcomePage> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final onVariant = isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;
    final primary = isDark ? ColorTokens.primaryDk : ColorTokens.primary;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: Spacing.xxl),
          Icon(Icons.grid_view_rounded, size: 96, color: primary),
          const SizedBox(height: Spacing.lg),
          Text(
            l10n.tutorialWelcomeTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.screenTitle.copyWith(color: onSurface, fontSize: 28),
          ),
          const SizedBox(height: Spacing.sm),
          Text(
            l10n.tutorialWelcomeBody,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyLarge.copyWith(color: onVariant),
          ),
          const SizedBox(height: Spacing.xxl),
          ChunkyButton(
            label: l10n.tutorialPlayButton,
            icon: Icons.play_arrow_rounded,
            onTap: widget.onPlay,
          ),
          const SizedBox(height: Spacing.md),
          ChunkyButton(
            label: l10n.tutorialSkipButton,
            variant: ChunkyButtonVariant.neutral,
            onTap: widget.onSkip,
          ),
          const SizedBox(height: Spacing.lg),
        ],
      ),
    );
  }
}

// ── Sayfa 1 — Hücre Tıklama ─────────────────────────────────────────────────

class _CellTapPage extends StatefulWidget {
  final VoidCallback onContinue;

  const _CellTapPage({required this.onContinue});

  @override
  State<_CellTapPage> createState() => _CellTapPageState();
}

class _CellTapPageState extends State<_CellTapPage> {
  // Döngü: null → 1 → 0 → null. Tam döngü tamamlanınca (null'a dönünce) adım biter.
  int? _value;
  bool _hasCycled = false;

  void _onTap() {
    HapticService.instance.selectionClick();
    setState(() {
      if (_value == null) {
        _value = 1;
      } else if (_value == 1) {
        _value = 0;
      } else {
        _value = null;
        _hasCycled = true;
      }
    });
    if (_hasCycled) {
      context.read<TutorialBloc>().add(const TutorialStepCompleted(1));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<TutorialBloc, TutorialState>(
      buildWhen: (prev, curr) => prev.completedSteps.contains(1) != curr.completedSteps.contains(1),
      builder: (context, state) {
        final completed = state.completedSteps.contains(1);
        return _TutorialPageScaffold(
          title: l10n.tutorialCellTapTitle,
          body: l10n.tutorialCellTapBody,
          interactive: _TutorialCell(value: _value, onTap: _onTap),
          bottom: ChunkyButton(
            label: l10n.tutorialContinueButton,
            onTap: completed ? widget.onContinue : null,
          ),
        );
      },
    );
  }
}

// ── Sayfa 2 — Kural 1: Eşit sayıda 0 ve 1 ───────────────────────────────────

class _Rule1Page extends StatefulWidget {
  final VoidCallback onContinue;

  const _Rule1Page({required this.onContinue});

  @override
  State<_Rule1Page> createState() => _Rule1PageState();
}

class _Rule1PageState extends State<_Rule1Page> {
  // [1(verili), null, null, 0(verili)]
  final List<int?> _row = [1, null, null, 0];
  String? _error;
  bool _solved = false;

  void _onTap(int index) {
    if (_solved || index == 0 || index == 3) return;
    HapticService.instance.selectionClick();
    setState(() {
      _row[index] = switch (_row[index]) {
        null => 1,
        1    => 0,
        _    => null,
      };
      _error = null;
    });
    _validate();
  }

  void _validate() {
    final l10n = AppLocalizations.of(context)!;
    if (_row.contains(null)) return;

    final ones  = _row.where((v) => v == 1).length;
    final zeros = _row.where((v) => v == 0).length;

    if (ones != 2 || zeros != 2) {
      setState(() => _error = l10n.tutorialRule1ErrorCount(zeros, ones));
      return;
    }

    if (_hasThreeConsecutive(_row)) {
      setState(() => _error = l10n.tutorialRule1ErrorConsecutive);
      return;
    }

    setState(() {
      _error  = null;
      _solved = true;
    });
    HapticService.instance.lightImpact();
    context.read<TutorialBloc>().add(const TutorialStepCompleted(2));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<TutorialBloc, TutorialState>(
      buildWhen: (prev, curr) => prev.completedSteps.contains(2) != curr.completedSteps.contains(2),
      builder: (context, state) {
        final completed = state.completedSteps.contains(2);
        return _TutorialPageScaffold(
          title: l10n.tutorialRule1Title,
          body: l10n.tutorialRule1Body,
          interactive: Column(
            children: [
              _TutorialRow(values: _row, given: const [true, false, false, true], onTap: _onTap),
              if (_error != null) _ErrorBanner(_error!),
            ],
          ),
          bottom: ChunkyButton(
            label: l10n.tutorialContinueButton,
            onTap: completed ? widget.onContinue : null,
          ),
        );
      },
    );
  }
}

// ── Sayfa 3 — Kural 2: Ardışık 3 yasak ──────────────────────────────────────

class _Rule2Page extends StatefulWidget {
  final VoidCallback onContinue;

  const _Rule2Page({required this.onContinue});

  @override
  State<_Rule2Page> createState() => _Rule2PageState();
}

class _Rule2PageState extends State<_Rule2Page> {
  int? _userValue;
  bool? _isCorrect; // null = henüz çözülmedi
  String? _error;

  void _onTap() {
    if (_isCorrect == true) return;
    HapticService.instance.selectionClick();
    final l10n = AppLocalizations.of(context)!;

    final next = switch (_userValue) {
      null => 1,
      1    => 0,
      _    => null,
    };

    if (next == 1) {
      setState(() {
        _userValue = 1;
        _isCorrect = false;
        _error = l10n.tutorialRule2ErrorOnes;
      });
      return;
    }

    if (next == 0) {
      setState(() {
        _userValue = 0;
        _isCorrect = true;
        _error = null;
      });
      HapticService.instance.lightImpact();
      context.read<TutorialBloc>().add(const TutorialStepCompleted(3));
      return;
    }

    setState(() {
      _userValue = null;
      _isCorrect = null;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<TutorialBloc, TutorialState>(
      buildWhen: (prev, curr) => prev.completedSteps.contains(3) != curr.completedSteps.contains(3),
      builder: (context, state) {
        final completed = state.completedSteps.contains(3);
        return _TutorialPageScaffold(
          title: l10n.tutorialRule2Title,
          body: l10n.tutorialRule2Body,
          interactive: Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _TutorialCell(value: 1, isGiven: true),
                  const SizedBox(width: Spacing.sm),
                  const _TutorialCell(value: 1, isGiven: true),
                  const SizedBox(width: Spacing.sm),
                  _TutorialCell(
                    value: _userValue,
                    status: _isCorrect == null
                        ? _TutorialCellStatus.normal
                        : (_isCorrect! ? _TutorialCellStatus.correct : _TutorialCellStatus.wrong),
                    onTap: _isCorrect == true ? null : _onTap,
                  ),
                ],
              ),
              if (_error != null) _ErrorBanner(_error!),
            ],
          ),
          bottom: ChunkyButton(
            label: l10n.tutorialContinueButton,
            onTap: completed ? widget.onContinue : null,
          ),
        );
      },
    );
  }
}

// ── Sayfa 4 — Kural 3: Benzersiz satırlar ───────────────────────────────────

class _Rule3Page extends StatefulWidget {
  final VoidCallback onContinue;

  const _Rule3Page({required this.onContinue});

  @override
  State<_Rule3Page> createState() => _Rule3PageState();
}

class _Rule3PageState extends State<_Rule3Page> {
  static const List<int> _row1 = [1, 0, 1, 0];
  final List<int?> _row2 = [1, 0, null, null];
  String? _error;
  bool _solved = false;

  void _onTap(int index) {
    if (_solved || index == 0 || index == 1) return;
    HapticService.instance.selectionClick();
    setState(() {
      _row2[index] = switch (_row2[index]) {
        null => 1,
        1    => 0,
        _    => null,
      };
      _error = null;
    });
    _validate();
  }

  void _validate() {
    final l10n = AppLocalizations.of(context)!;
    if (_row2.contains(null)) return;

    final ones  = _row2.where((v) => v == 1).length;
    final zeros = _row2.where((v) => v == 0).length;

    if (ones != 2 || zeros != 2) {
      setState(() => _error = l10n.tutorialRule3ErrorCount(zeros, ones));
      return;
    }

    if (_hasThreeConsecutive(_row2)) {
      setState(() => _error = l10n.tutorialRule3ErrorConsecutive);
      return;
    }

    if (_row2.join(',') == _row1.join(',')) {
      setState(() => _error = l10n.tutorialRule3ErrorDuplicate);
      return;
    }

    setState(() {
      _error  = null;
      _solved = true;
    });
    HapticService.instance.lightImpact();
    context.read<TutorialBloc>().add(const TutorialStepCompleted(4));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<TutorialBloc, TutorialState>(
      buildWhen: (prev, curr) => prev.completedSteps.contains(4) != curr.completedSteps.contains(4),
      builder: (context, state) {
        final completed = state.completedSteps.contains(4);
        return _TutorialPageScaffold(
          title: l10n.tutorialRule3Title,
          body: l10n.tutorialRule3Body,
          interactive: Column(
            children: [
              const _TutorialRow(values: _row1, given: [true, true, true, true]),
              const SizedBox(height: Spacing.sm),
              _TutorialRow(values: _row2, given: const [true, true, false, false], onTap: _onTap),
              if (_error != null) _ErrorBanner(_error!),
            ],
          ),
          bottom: ChunkyButton(
            label: l10n.tutorialContinueButton,
            onTap: completed ? widget.onContinue : null,
          ),
        );
      },
    );
  }
}

// ── Sayfa 5 — Bitiş ──────────────────────────────────────────────────────────

class _FinishPage extends StatelessWidget {
  final VoidCallback onFinish;

  const _FinishPage({required this.onFinish});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final success = isDark ? ColorTokens.successColorDk : ColorTokens.successColor;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: Spacing.xl),
          Icon(Icons.emoji_events_rounded, size: 96, color: success),
          const SizedBox(height: Spacing.lg),
          Text(
            l10n.tutorialFinishTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.screenTitle.copyWith(color: onSurface, fontSize: 28),
          ),
          const SizedBox(height: Spacing.lg),
          _RuleSummaryItem(text: l10n.tutorialFinishRule1),
          const SizedBox(height: Spacing.sm),
          _RuleSummaryItem(text: l10n.tutorialFinishRule2),
          const SizedBox(height: Spacing.sm),
          _RuleSummaryItem(text: l10n.tutorialFinishRule3),
          const SizedBox(height: Spacing.xxl),
          ChunkyButton(
            label: l10n.tutorialStartPlayingButton,
            icon: Icons.play_arrow_rounded,
            variant: ChunkyButtonVariant.accent,
            onTap: onFinish,
          ),
          const SizedBox(height: Spacing.lg),
        ],
      ),
    );
  }
}

class _RuleSummaryItem extends StatelessWidget {
  final String text;

  const _RuleSummaryItem({required this.text});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final success = isDark ? ColorTokens.successColorDk : ColorTokens.successColor;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.check_circle_rounded, color: success, size: 20),
        const SizedBox(width: Spacing.sm),
        Expanded(
          child: Text(text, style: AppTextStyles.bodyMedium.copyWith(color: onSurface)),
        ),
      ],
    );
  }
}

// ── Yardımcılar ──────────────────────────────────────────────────────────────

bool _hasThreeConsecutive(List<int?> row) {
  for (var i = 0; i <= row.length - 3; i++) {
    final a = row[i], b = row[i + 1], c = row[i + 2];
    if (a != null && a == b && b == c) return true;
  }
  return false;
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner(this.message);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final error = isDark ? ColorTokens.errorDk : ColorTokens.error;
    final container = isDark ? ColorTokens.errorContainerDk : ColorTokens.errorContainer;

    return Padding(
      padding: const EdgeInsets.only(top: Spacing.md),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Spacing.sm),
        decoration: BoxDecoration(color: container, borderRadius: Spacing.brMd),
        child: Row(
          children: [
            Icon(Icons.error_outline_rounded, color: error, size: 18),
            const SizedBox(width: Spacing.xs),
            Expanded(
              child: Text(message, style: AppTextStyles.bodySmall.copyWith(color: error)),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Tutorial hücresi ────────────────────────────────────────────────────────

enum _TutorialCellStatus { normal, correct, wrong }

class _TutorialCell extends StatelessWidget {
  final int? value;
  final bool isGiven;
  final _TutorialCellStatus status;
  final VoidCallback? onTap;

  static const double _size = 56;

  const _TutorialCell({
    required this.value,
    this.isGiven = false,
    this.status = _TutorialCellStatus.normal,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color bg = switch (status) {
      _TutorialCellStatus.correct => isDark ? ColorTokens.successColorDk : ColorTokens.successColor,
      _TutorialCellStatus.wrong   => isDark ? ColorTokens.errorDk : ColorTokens.error,
      _TutorialCellStatus.normal  => switch (value) {
          1 => isGiven
              ? ColorTokens.cellFilled1.withValues(alpha: 0.82)
              : ColorTokens.cellFilled1,
          0 => isGiven
              ? ColorTokens.cellFilled0.withValues(alpha: 0.82)
              : ColorTokens.cellFilled0,
          _ => ColorTokens.getCellEmpty(isDark),
        },
    };

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: _size,
        height: _size,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: Spacing.brMd,
          border: Border.all(
            color: (isDark ? ColorTokens.borderStrongDk : ColorTokens.borderStrong)
                .withValues(alpha: 0.85),
            width: 1.2,
          ),
        ),
        alignment: Alignment.center,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (value != null)
              Text(
                '$value',
                style: TextStyle(
                  fontSize: _size * 0.45,
                  fontWeight: value == 0 ? FontWeight.w900 : FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            if (isGiven)
              Positioned(
                top: 3,
                right: 3,
                child: Icon(Icons.lock_rounded, size: 12, color: Colors.white.withValues(alpha: 0.7)),
              ),
          ],
        ),
      ),
    );
  }
}

class _TutorialRow extends StatelessWidget {
  final List<int?> values;
  final List<bool> given;
  final ValueChanged<int>? onTap;

  const _TutorialRow({
    required this.values,
    required this.given,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(values.length, (i) {
        return Padding(
          padding: EdgeInsets.only(left: i == 0 ? 0 : Spacing.sm),
          child: _TutorialCell(
            value: values[i],
            isGiven: given[i],
            onTap: given[i] || onTap == null ? null : () => onTap!(i),
          ),
        );
      }),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// Binarix+ tutorial sayfaları
// ══════════════════════════════════════════════════════════════════════════

/// İki hücre arasındaki '=' / '×' kısıt rozeti — [board_widget.dart]'taki
/// `_ConstraintBadge` ile aynı görsel dil, sabit boyutlu Row aralarına uyacak
/// şekilde basitleştirilmiş.
class _TutorialConstraintBadge extends StatelessWidget {
  final ConstraintType type;

  const _TutorialConstraintBadge({required this.type});

  static const double _size = 22;

  @override
  Widget build(BuildContext context) {
    final cs     = Theme.of(context).colorScheme;
    final symbol = type == ConstraintType.equal ? '=' : '×';

    return SizedBox(
      width:  _size,
      height: _size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: cs.surface,
          shape: BoxShape.circle,
          border: Border.all(color: cs.onSurface.withValues(alpha: 0.32), width: 1.2),
          boxShadow: [
            BoxShadow(color: cs.shadow.withValues(alpha: 0.10), blurRadius: 2),
          ],
        ),
        child: Center(
          child: Text(
            symbol,
            style: TextStyle(
              fontSize:   _size * 0.6,
              fontWeight: FontWeight.w900,
              color:      cs.onSurface,
              height:     1,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Sayfa 0 — Binarix+ Karşılama ────────────────────────────────────────────

class _PlusWelcomePage extends StatelessWidget {
  final VoidCallback onPlay;
  final VoidCallback onSkip;

  const _PlusWelcomePage({required this.onPlay, required this.onSkip});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final onVariant = isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;
    final accent = isDark ? ColorTokens.accentDk : ColorTokens.accent;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: Spacing.xxl),
          SizedBox(
            width:  96,
            height: 96,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(Icons.grid_view_rounded, size: 96, color: accent),
                Positioned(
                  right: -4,
                  top:   -4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                    child: const Icon(Icons.add_rounded, size: 18, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Spacing.lg),
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _TutorialConstraintBadge(type: ConstraintType.equal),
              SizedBox(width: Spacing.md),
              _TutorialConstraintBadge(type: ConstraintType.different),
            ],
          ),
          const SizedBox(height: Spacing.lg),
          Text(
            l10n.binarixPlusInfoTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.screenTitle.copyWith(color: onSurface, fontSize: 28),
          ),
          const SizedBox(height: Spacing.sm),
          Text(
            l10n.binarixPlusInfoBody,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyLarge.copyWith(color: onVariant),
          ),
          const SizedBox(height: Spacing.xxl),
          ChunkyButton(
            label: l10n.tutorialPlayButton,
            icon: Icons.play_arrow_rounded,
            variant: ChunkyButtonVariant.accent,
            onTap: onPlay,
          ),
          const SizedBox(height: Spacing.md),
          ChunkyButton(
            label: l10n.tutorialSkipButton,
            variant: ChunkyButtonVariant.neutral,
            onTap: onSkip,
          ),
          const SizedBox(height: Spacing.lg),
        ],
      ),
    );
  }
}

// ── Sayfa 1 — '=' İşareti ────────────────────────────────────────────────────

class _PlusEqualPage extends StatefulWidget {
  final VoidCallback onContinue;

  const _PlusEqualPage({required this.onContinue});

  @override
  State<_PlusEqualPage> createState() => _PlusEqualPageState();
}

class _PlusEqualPageState extends State<_PlusEqualPage> {
  static const int _given = 1;

  int? _value;
  _TutorialCellStatus _status = _TutorialCellStatus.normal;
  String? _error;

  void _onTap() {
    if (_status == _TutorialCellStatus.correct) return;
    HapticService.instance.selectionClick();
    final l10n = AppLocalizations.of(context)!;

    final next = switch (_value) {
      null => 1,
      1    => 0,
      _    => null,
    };

    if (next == null) {
      setState(() {
        _value  = null;
        _status = _TutorialCellStatus.normal;
        _error  = null;
      });
      return;
    }

    if (next == _given) {
      setState(() {
        _value  = next;
        _status = _TutorialCellStatus.correct;
        _error  = null;
      });
      HapticService.instance.lightImpact();
      context.read<TutorialBloc>().add(const TutorialStepCompleted(1));
      return;
    }

    setState(() {
      _value  = next;
      _status = _TutorialCellStatus.wrong;
      _error  = l10n.tutorialPlusEqualError;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<TutorialBloc, TutorialState>(
      buildWhen: (prev, curr) => prev.completedSteps.contains(1) != curr.completedSteps.contains(1),
      builder: (context, state) {
        final completed = state.completedSteps.contains(1);
        return _TutorialPageScaffold(
          title: l10n.tutorialPlusEqualTitle,
          body: l10n.tutorialPlusEqualBody,
          interactive: Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _TutorialCell(value: _given, isGiven: true),
                  const SizedBox(width: Spacing.sm),
                  const _TutorialConstraintBadge(type: ConstraintType.equal),
                  const SizedBox(width: Spacing.sm),
                  _TutorialCell(value: _value, status: _status, onTap: _onTap),
                ],
              ),
              if (_error != null) _ErrorBanner(_error!),
            ],
          ),
          bottom: ChunkyButton(
            label: l10n.tutorialContinueButton,
            onTap: completed ? widget.onContinue : null,
          ),
        );
      },
    );
  }
}

// ── Sayfa 2 — '×' İşareti ────────────────────────────────────────────────────

class _PlusDifferentPage extends StatefulWidget {
  final VoidCallback onContinue;

  const _PlusDifferentPage({required this.onContinue});

  @override
  State<_PlusDifferentPage> createState() => _PlusDifferentPageState();
}

class _PlusDifferentPageState extends State<_PlusDifferentPage> {
  static const int _given = 0;

  int? _value;
  _TutorialCellStatus _status = _TutorialCellStatus.normal;
  String? _error;

  void _onTap() {
    if (_status == _TutorialCellStatus.correct) return;
    HapticService.instance.selectionClick();
    final l10n = AppLocalizations.of(context)!;

    final next = switch (_value) {
      null => 1,
      1    => 0,
      _    => null,
    };

    if (next == null) {
      setState(() {
        _value  = null;
        _status = _TutorialCellStatus.normal;
        _error  = null;
      });
      return;
    }

    if (next != _given) {
      setState(() {
        _value  = next;
        _status = _TutorialCellStatus.correct;
        _error  = null;
      });
      HapticService.instance.lightImpact();
      context.read<TutorialBloc>().add(const TutorialStepCompleted(2));
      return;
    }

    setState(() {
      _value  = next;
      _status = _TutorialCellStatus.wrong;
      _error  = l10n.tutorialPlusDifferentError;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<TutorialBloc, TutorialState>(
      buildWhen: (prev, curr) => prev.completedSteps.contains(2) != curr.completedSteps.contains(2),
      builder: (context, state) {
        final completed = state.completedSteps.contains(2);
        return _TutorialPageScaffold(
          title: l10n.tutorialPlusDifferentTitle,
          body: l10n.tutorialPlusDifferentBody,
          interactive: Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _TutorialCell(value: _given, isGiven: true),
                  const SizedBox(width: Spacing.sm),
                  const _TutorialConstraintBadge(type: ConstraintType.different),
                  const SizedBox(width: Spacing.sm),
                  _TutorialCell(value: _value, status: _status, onTap: _onTap),
                ],
              ),
              if (_error != null) _ErrorBanner(_error!),
            ],
          ),
          bottom: ChunkyButton(
            label: l10n.tutorialContinueButton,
            onTap: completed ? widget.onContinue : null,
          ),
        );
      },
    );
  }
}

// ── Sayfa 3 — Kombine Kısıtlar ───────────────────────────────────────────────
//
// X (verili=1) ─=─ Y (boş) ─×─ Z (boş)
// Y, hem X'e '=' hem Z'ye '×' ile bağlı — birden fazla kısıta bağlı hücre örneği.

class _PlusCombinedPage extends StatefulWidget {
  final VoidCallback onContinue;

  const _PlusCombinedPage({required this.onContinue});

  @override
  State<_PlusCombinedPage> createState() => _PlusCombinedPageState();
}

class _PlusCombinedPageState extends State<_PlusCombinedPage> {
  static const int _xGiven = 1;

  int? _y;
  int? _z;
  String? _error;
  bool _solved = false;

  int? _cycle(int? value) => switch (value) {
        null => 1,
        1    => 0,
        _    => null,
      };

  void _onTapY() {
    if (_solved) return;
    HapticService.instance.selectionClick();
    setState(() {
      _y = _cycle(_y);
      _error = null;
    });
    _validate();
  }

  void _onTapZ() {
    if (_solved) return;
    HapticService.instance.selectionClick();
    setState(() {
      _z = _cycle(_z);
      _error = null;
    });
    _validate();
  }

  void _validate() {
    if (_y == null || _z == null) return;
    final l10n = AppLocalizations.of(context)!;

    if (_y != _xGiven) {
      setState(() => _error = l10n.tutorialPlusCombinedErrorEqual);
      return;
    }
    if (_z == _y) {
      setState(() => _error = l10n.tutorialPlusCombinedErrorDifferent);
      return;
    }

    setState(() {
      _error  = null;
      _solved = true;
    });
    HapticService.instance.lightImpact();
    context.read<TutorialBloc>().add(const TutorialStepCompleted(3));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<TutorialBloc, TutorialState>(
      buildWhen: (prev, curr) => prev.completedSteps.contains(3) != curr.completedSteps.contains(3),
      builder: (context, state) {
        final completed = state.completedSteps.contains(3);
        return _TutorialPageScaffold(
          title: l10n.tutorialPlusCombinedTitle,
          body: l10n.tutorialPlusCombinedBody,
          interactive: Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _TutorialCell(value: _xGiven, isGiven: true),
                  const SizedBox(width: Spacing.sm),
                  const _TutorialConstraintBadge(type: ConstraintType.equal),
                  const SizedBox(width: Spacing.sm),
                  _TutorialCell(value: _y, onTap: _onTapY),
                  const SizedBox(width: Spacing.sm),
                  const _TutorialConstraintBadge(type: ConstraintType.different),
                  const SizedBox(width: Spacing.sm),
                  _TutorialCell(value: _z, onTap: _onTapZ),
                ],
              ),
              if (_error != null) _ErrorBanner(_error!),
            ],
          ),
          bottom: ChunkyButton(
            label: l10n.tutorialContinueButton,
            onTap: completed ? widget.onContinue : null,
          ),
        );
      },
    );
  }
}

// ── Sayfa 4 — Uygulama Turu ──────────────────────────────────────────────────
//
// [A(verili=1) ─=─ B(boş), C(boş), D(verili=0)] — klasik kurallar + '=' kısıtı
// birlikte uygulanır.

class _PlusPracticePage extends StatefulWidget {
  final VoidCallback onContinue;

  const _PlusPracticePage({required this.onContinue});

  @override
  State<_PlusPracticePage> createState() => _PlusPracticePageState();
}

class _PlusPracticePageState extends State<_PlusPracticePage> {
  static const int _aGiven = 1;
  static const int _dGiven = 0;

  final List<int?> _row = [_aGiven, null, null, _dGiven];
  String? _error;
  bool _solved = false;

  void _onTap(int index) {
    if (_solved || index == 0 || index == 3) return;
    HapticService.instance.selectionClick();
    setState(() {
      _row[index] = switch (_row[index]) {
        null => 1,
        1    => 0,
        _    => null,
      };
      _error = null;
    });
    _validate();
  }

  void _validate() {
    final l10n = AppLocalizations.of(context)!;
    if (_row.contains(null)) return;

    final ones  = _row.where((v) => v == 1).length;
    final zeros = _row.where((v) => v == 0).length;

    if (ones != 2 || zeros != 2) {
      setState(() => _error = l10n.tutorialRule1ErrorCount(zeros, ones));
      return;
    }

    if (_hasThreeConsecutive(_row)) {
      setState(() => _error = l10n.tutorialRule1ErrorConsecutive);
      return;
    }

    if (_row[1] != _row[0]) {
      setState(() => _error = l10n.tutorialPlusPracticeErrorEqual);
      return;
    }

    setState(() {
      _error  = null;
      _solved = true;
    });
    HapticService.instance.lightImpact();
    context.read<TutorialBloc>().add(const TutorialStepCompleted(4));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<TutorialBloc, TutorialState>(
      buildWhen: (prev, curr) => prev.completedSteps.contains(4) != curr.completedSteps.contains(4),
      builder: (context, state) {
        final completed = state.completedSteps.contains(4);
        return _TutorialPageScaffold(
          title: l10n.tutorialPlusPracticeTitle,
          body: l10n.tutorialPlusPracticeBody,
          interactive: Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _TutorialCell(value: _row[0], isGiven: true),
                  const SizedBox(width: Spacing.xs),
                  const _TutorialConstraintBadge(type: ConstraintType.equal),
                  const SizedBox(width: Spacing.xs),
                  _TutorialCell(value: _row[1], onTap: () => _onTap(1)),
                  const SizedBox(width: Spacing.sm),
                  _TutorialCell(value: _row[2], onTap: () => _onTap(2)),
                  const SizedBox(width: Spacing.sm),
                  _TutorialCell(value: _row[3], isGiven: true),
                ],
              ),
              if (_error != null) _ErrorBanner(_error!),
            ],
          ),
          bottom: ChunkyButton(
            label: l10n.tutorialContinueButton,
            onTap: completed ? widget.onContinue : null,
          ),
        );
      },
    );
  }
}

// ── Sayfa 5 — Binarix+ Bitiş ─────────────────────────────────────────────────

class _PlusFinishPage extends StatelessWidget {
  final VoidCallback onFinish;

  const _PlusFinishPage({required this.onFinish});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final success = isDark ? ColorTokens.successColorDk : ColorTokens.successColor;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: Spacing.xl),
          Icon(Icons.emoji_events_rounded, size: 96, color: success),
          const SizedBox(height: Spacing.lg),
          Text(
            l10n.tutorialPlusFinishTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.screenTitle.copyWith(color: onSurface, fontSize: 28),
          ),
          const SizedBox(height: Spacing.lg),
          _RuleSummaryItem(text: l10n.tutorialPlusFinishRule1),
          const SizedBox(height: Spacing.sm),
          _RuleSummaryItem(text: l10n.tutorialPlusFinishRule2),
          const SizedBox(height: Spacing.sm),
          _RuleSummaryItem(text: l10n.tutorialPlusFinishRule3),
          const SizedBox(height: Spacing.xxl),
          ChunkyButton(
            label: l10n.tutorialStartPlayingButton,
            icon: Icons.play_arrow_rounded,
            variant: ChunkyButtonVariant.accent,
            onTap: onFinish,
          ),
          const SizedBox(height: Spacing.lg),
        ],
      ),
    );
  }
}
