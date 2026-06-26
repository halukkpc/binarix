import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
  late final int _startPage;
  late       int _page;

  @override
  void initState() {
    super.initState();
    final tutorialState = context.read<TutorialBloc>().state;
    _kind      = tutorialState.kind;
    _startPage = tutorialState.currentPage;
    _page      = _startPage;
    _controller = PageController(initialPage: _startPage);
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
    if (_page <= _startPage) {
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
              // Premium Progress Header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.md,
                  vertical: Spacing.sm,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _back,
                      icon: Icon(
                        _page <= _startPage ? Icons.close_rounded : Icons.arrow_back_rounded,
                        color: isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface,
                      ),
                    ),
                    const SizedBox(width: Spacing.xs),
                    Expanded(
                      child: Container(
                        height: 12,
                        decoration: BoxDecoration(
                          color: isDark
                              ? ColorTokens.surfaceSunkenDk
                              : ColorTokens.surfaceSunken,
                          borderRadius: Spacing.brPill,
                          border: Border.all(
                            color: isDark
                                ? ColorTokens.borderSubtleDk
                                : ColorTokens.borderSubtle,
                            width: 1.5,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: Spacing.brPill,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(
                              begin: 0,
                              end: (_page + 1) / (_lastPage + 1),
                            ),
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) {
                              return FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: value,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? ColorTokens.successColorDk
                                        : ColorTokens.successColor,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: Spacing.md),
                    Text(
                      '${_page + 1}/${_lastPage + 1}',
                      style: AppTextStyles.eyebrow.copyWith(
                        color: isDark
                            ? ColorTokens.onSurfaceVariantDk
                            : ColorTokens.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: Spacing.xs),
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

class _InteractiveCard extends StatelessWidget {
  final Widget child;

  const _InteractiveCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? ColorTokens.surfaceDk : ColorTokens.surface;
    final border = isDark ? ColorTokens.outlineDk : ColorTokens.outline;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: Spacing.xl, horizontal: Spacing.lg),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: Spacing.brLg,
        border: Border.all(color: border, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(child: child),
    );
  }
}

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

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Spacing.lg, Spacing.md, Spacing.lg, Spacing.lg),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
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
                    _InteractiveCard(child: interactive),
                    const SizedBox(height: Spacing.xl),
                    bottom,
                  ],
                ),
              ),
            ),
          ),
        );
      },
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
          Container(
            padding: const EdgeInsets.all(Spacing.xl),
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(
                color: primary.withValues(alpha: 0.25),
                width: 2.5,
              ),
            ),
            child: Icon(Icons.grid_view_rounded, size: 64, color: primary),
          ).animate().scale(
            duration: 500.ms,
            curve: Curves.elasticOut,
          ).rotate(
            begin: -0.05,
            end: 0,
            duration: 600.ms,
            curve: Curves.elasticOut,
          ),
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
  // Döngü: null → 0 → 1 → null. Tam döngü tamamlanınca (null'a dönünce) adım biter.
  int? _value;
  bool _hasCycled = false;

  void _onTap() {
    HapticService.instance.selectionClick();
    setState(() {
      if (_value == null) {
        _value = 0;
      } else if (_value == 0) {
        _value = 1;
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
              _ErrorSlot(_error),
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
              _ErrorSlot(_error),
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
              _ErrorSlot(_error),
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
          Container(
            padding: const EdgeInsets.all(Spacing.xl),
            decoration: BoxDecoration(
              color: success.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(
                color: success.withValues(alpha: 0.25),
                width: 2.5,
              ),
            ),
            child: Icon(Icons.emoji_events_rounded, size: 64, color: success),
          ).animate().scale(
            duration: 600.ms,
            curve: Curves.elasticOut,
          ).then().shake(
            duration: 500.ms,
            hz: 3,
          ),
          const SizedBox(height: Spacing.lg),
          Text(
            l10n.tutorialFinishTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.screenTitle.copyWith(color: onSurface, fontSize: 28),
          ),
          const SizedBox(height: Spacing.lg),
          Container(
            padding: const EdgeInsets.all(Spacing.md),
            decoration: BoxDecoration(
              color: isDark ? ColorTokens.surfaceDk : ColorTokens.surface,
              borderRadius: Spacing.brLg,
              border: Border.all(
                color: isDark ? ColorTokens.borderSubtleDk : ColorTokens.borderSubtle,
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                _RuleSummaryItem(text: l10n.tutorialFinishRule1),
                const SizedBox(height: Spacing.md),
                _RuleSummaryItem(text: l10n.tutorialFinishRule2),
                const SizedBox(height: Spacing.md),
                _RuleSummaryItem(text: l10n.tutorialFinishRule3),
              ],
            ),
          ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideY(begin: 0.1, end: 0),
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

/// Hata mesajı için sabit yükseklikli yer tutucu — mesaj görünür/kaybolur
/// olsa da altındaki "Devam" butonu yerinden kaymaz.
class _ErrorSlot extends StatelessWidget {
  final String? message;

  const _ErrorSlot(this.message);

  static const double _height = 64;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      child: message != null
          ? Padding(
              padding: const EdgeInsets.only(top: Spacing.md),
              child: _ErrorBanner(message!),
            )
          : null,
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner(this.message);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final error = isDark ? ColorTokens.errorDk : ColorTokens.error;
    final container = isDark ? ColorTokens.errorContainerDk : ColorTokens.errorContainer;

    return Container(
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
    ).animate().fadeIn(duration: 150.ms).shake(hz: 5, duration: 250.ms, curve: Curves.easeOutCubic);
  }
}

// ── Tutorial hücresi ────────────────────────────────────────────────────────

enum _TutorialCellStatus { normal, correct, wrong }

class _TutorialCell extends StatefulWidget {
  final int? value;
  final bool isGiven;
  final _TutorialCellStatus status;
  final VoidCallback? onTap;

  static const double _size = 68;

  const _TutorialCell({
    required this.value,
    this.isGiven = false,
    this.status = _TutorialCellStatus.normal,
    this.onTap,
  });

  @override
  State<_TutorialCell> createState() => _TutorialCellState();
}

class _TutorialCellState extends State<_TutorialCell> {
  bool _showLock = false;

  void _onGivenTap() {
    setState(() => _showLock = true);
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _showLock = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final value  = widget.value;
    final isGiven = widget.isGiven;
    final status = widget.status;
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

    final Border border = switch (status) {
      _TutorialCellStatus.correct => Border.all(
          color: ColorTokens.successColor.withValues(alpha: 0.8),
          width: 1.8,
        ),
      _TutorialCellStatus.wrong => Border.all(
          color: (isDark ? ColorTokens.errorDk : ColorTokens.error).withValues(alpha: 0.8),
          width: 1.8,
        ),
      _TutorialCellStatus.normal => Border.all(
          color: (isDark ? ColorTokens.borderStrongDk : ColorTokens.borderStrong)
              .withValues(alpha: 0.85),
          width: 1.2,
        ),
    };

    return GestureDetector(
      onTap: isGiven ? _onGivenTap : widget.onTap,
      child: RepaintBoundary(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: _TutorialCell._size,
        height: _TutorialCell._size,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12.0),
          border: border,
          boxShadow: status == _TutorialCellStatus.correct
              ? [
                  BoxShadow(
                    color: ColorTokens.successColor.withValues(alpha: 0.15),
                    blurRadius: 4,
                    spreadRadius: 1,
                  ),
                ]
              : [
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
            if (value != null)
              Text(
                '$value',
                style: TextStyle(
                  fontSize: _TutorialCell._size * 0.45,
                  fontWeight: value == 0 ? FontWeight.w900 : FontWeight.w700,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 4,
                      offset: const Offset(1, 1),
                    ),
                  ],
                ),
              ).animate(key: ValueKey(value)).scale(
                    begin: const Offset(0.8, 0.8),
                    end: const Offset(1.0, 1.0),
                    duration: 250.ms,
                    curve: Curves.easeOutCubic,
                  ),
            if (_showLock)
              const Icon(
                Icons.lock_rounded,
                size:  _TutorialCell._size * 0.45,
                color: Colors.black,
              )
                  .animate()
                  .fadeIn(duration: 80.ms)
                  .then()
                  .fadeOut(delay: 350.ms, duration: 150.ms),
          ],
        ),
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
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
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
      ),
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

  static const double _size = 26;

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
                fontSize:            _size * 0.66,
                fontWeight:          FontWeight.w900,
                color:               cs.onSurface,
                height:              1,
                leadingDistribution: TextLeadingDistribution.even,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hücreleri sabit küçük boşlukla yan yana dizer ve kısıt rozetlerini, gerçek
/// oyundaki [board_widget.dart]'taki `_ConstraintBadge` overlay tekniğiyle
/// aynı şekilde, hücrelerin tam kesişim noktasına bindirerek ortalar — rozet
/// bir `Row` öğesi gibi boşlukta yüzmez, hücrelere hafifçe biner.
class _ConstrainedCellRow extends StatelessWidget {
  final List<Widget> cells;
  /// Uzunluğu cells.length - 1 olmalı; null → o aralıkta rozet yok.
  final List<ConstraintType?> badges;

  static const double _gap = 6;

  const _ConstrainedCellRow({required this.cells, required this.badges});

  @override
  Widget build(BuildContext context) {
    const cellSize  = _TutorialCell._size;
    const badgeSize = _TutorialConstraintBadge._size;

    final overlays = <Widget>[];
    for (int i = 0; i < badges.length; i++) {
      final type = badges[i];
      if (type == null) continue;
      final cx = i * (cellSize + _gap) + cellSize + _gap / 2;
      overlays.add(Positioned(
        left: cx - badgeSize / 2,
        top:  cellSize / 2 - badgeSize / 2,
        child: _TutorialConstraintBadge(type: type),
      ));
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < cells.length; i++) ...[
              cells[i],
              if (i < cells.length - 1) const SizedBox(width: _gap),
            ],
          ],
        ),
        ...overlays,
      ],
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
          Container(
            width: 120,
            height: 120,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(
                color: accent.withValues(alpha: 0.25),
                width: 2.5,
              ),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(Icons.grid_view_rounded, size: 56, color: accent),
                Positioned(
                  right: -4,
                  top:   -4,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? ColorTokens.backgroundDk : Colors.white,
                        width: 2,
                      ),
                    ),
                    child: const Icon(Icons.add_rounded, size: 14, color: Colors.white),
                  ),
                ),
              ],
            ),
          ).animate().scale(
            duration: 500.ms,
            curve: Curves.elasticOut,
          ).rotate(
            begin: 0.05,
            end: 0,
            duration: 600.ms,
            curve: Curves.elasticOut,
          ),
          const SizedBox(height: Spacing.lg),
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _TutorialConstraintBadge(type: ConstraintType.equal),
              SizedBox(width: Spacing.md),
              _TutorialConstraintBadge(type: ConstraintType.different),
            ],
          ).animate().fadeIn(delay: 200.ms, duration: 350.ms),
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
              _ConstrainedCellRow(
                cells: [
                  const _TutorialCell(value: _given, isGiven: true),
                  _TutorialCell(value: _value, status: _status, onTap: _onTap),
                ],
                badges: const [ConstraintType.equal],
              ),
              _ErrorSlot(_error),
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
              _ConstrainedCellRow(
                cells: [
                  const _TutorialCell(value: _given, isGiven: true),
                  _TutorialCell(value: _value, status: _status, onTap: _onTap),
                ],
                badges: const [ConstraintType.different],
              ),
              _ErrorSlot(_error),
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
              FittedBox(
                fit: BoxFit.scaleDown,
                child: _ConstrainedCellRow(
                  cells: [
                    const _TutorialCell(value: _xGiven, isGiven: true),
                    _TutorialCell(value: _y, onTap: _onTapY),
                    _TutorialCell(value: _z, onTap: _onTapZ),
                  ],
                  badges: const [ConstraintType.equal, ConstraintType.different],
                ),
              ),
              _ErrorSlot(_error),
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
  static const int _aGiven = 0;
  static const int _dGiven = 1;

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
              FittedBox(
                fit: BoxFit.scaleDown,
                child: _ConstrainedCellRow(
                  cells: [
                    _TutorialCell(value: _row[0], isGiven: true),
                    _TutorialCell(value: _row[1], onTap: () => _onTap(1)),
                    _TutorialCell(value: _row[2], onTap: () => _onTap(2)),
                    _TutorialCell(value: _row[3], isGiven: true),
                  ],
                  badges: const [ConstraintType.equal, null, null],
                ),
              ),
              _ErrorSlot(_error),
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
          Container(
            padding: const EdgeInsets.all(Spacing.xl),
            decoration: BoxDecoration(
              color: success.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(
                color: success.withValues(alpha: 0.25),
                width: 2.5,
              ),
            ),
            child: Icon(Icons.emoji_events_rounded, size: 64, color: success),
          ).animate().scale(
            duration: 600.ms,
            curve: Curves.elasticOut,
          ).then().shake(
            duration: 500.ms,
            hz: 3,
          ),
          const SizedBox(height: Spacing.lg),
          Text(
            l10n.tutorialPlusFinishTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.screenTitle.copyWith(color: onSurface, fontSize: 28),
          ),
          const SizedBox(height: Spacing.lg),
          Container(
            padding: const EdgeInsets.all(Spacing.md),
            decoration: BoxDecoration(
              color: isDark ? ColorTokens.surfaceDk : ColorTokens.surface,
              borderRadius: Spacing.brLg,
              border: Border.all(
                color: isDark ? ColorTokens.borderSubtleDk : ColorTokens.borderSubtle,
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                _RuleSummaryItem(text: l10n.tutorialPlusFinishRule1),
                const SizedBox(height: Spacing.md),
                _RuleSummaryItem(text: l10n.tutorialPlusFinishRule2),
                const SizedBox(height: Spacing.md),
                _RuleSummaryItem(text: l10n.tutorialPlusFinishRule3),
              ],
            ),
          ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideY(begin: 0.1, end: 0),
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
