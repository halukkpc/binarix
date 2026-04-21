import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/app/theme/app_colors.dart';
import 'package:binarix/core/constants/app_constants.dart';
import 'package:binarix/core/constants/game_levels.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/features/achievements/presentation/cubit/achievement_cubit.dart';
import 'package:binarix/core/constants/enums.dart';
import 'package:binarix/core/widgets/atoms/app_button.dart';
import 'package:binarix/core/widgets/binarix_scaffold.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_state.dart';
import 'package:binarix/features/tutorial/tutorial_manager.dart';
import 'package:binarix/features/tutorial/tutorial_overlay.dart';
import 'package:binarix/features/tutorial/tutorial_plus_overlay.dart';
import 'package:binarix/features/game/presentation/widgets/timer_widget.dart';
import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/game/domain/entities/board.dart';
import 'package:binarix/features/game/domain/entities/game_session.dart';
import 'package:binarix/features/game/presentation/bloc/game_bloc.dart';
import 'package:binarix/features/game/presentation/bloc/game_event.dart';
import 'package:binarix/features/game/presentation/bloc/game_state.dart';
import 'package:binarix/features/game/presentation/widgets/board_widget.dart';
import 'package:binarix/features/game/presentation/pages/game_win_page.dart';
import 'package:binarix/core/ads/ad_service.dart';

class GamePage extends StatelessWidget {
  final int      gridSize;
  final String   difficulty;
  final int?     seed;
  final GameMode gameMode;
  final bool     isCampaign;
  final int?     campaignLevel;

  const GamePage({
    super.key,
    required this.gridSize,
    required this.difficulty,
    this.seed,
    this.gameMode = GameMode.classic,
    this.isCampaign = false,
    this.campaignLevel,
  });

  @override
  Widget build(BuildContext context) {
    final finalSeed = isCampaign && campaignLevel != null
        ? GameLevels.getSeed(gridSize, campaignLevel!)
        : seed;

    return BlocProvider<GameBloc>(
      create: (_) => di.sl<GameBloc>()
        ..add(StartGame(
          gridSize:   gridSize,
          difficulty: TakuzuDifficulty.values.byName(difficulty),
          seed:       finalSeed,
          gameMode:   gameMode,
          isCampaign: isCampaign,
          campaignLevel: campaignLevel,
        )),
      child: const _GameView(),
    );
  }
}

class _GameActionButton extends StatelessWidget {
  final IconData      icon;
  final String        label;
  final VoidCallback? onTap;

  const _GameActionButton({
    required this.icon,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = onTap != null;
    final color = isActive ? ColorTokens.primary : ColorTokens.onSurfaceVariant.withValues(alpha: 0.38);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameView extends StatefulWidget {
  const _GameView();

  @override
  State<_GameView> createState() => _GameViewState();
}

class _GameViewState extends State<_GameView> {
  /// gridKey: BoardWidget içindeki SizedBox'a atanır — doğru grid boyutu/konumu.
  final GlobalKey       _gridKey  = GlobalKey();
  /// rowKeys[0/1]: satır Row widget'larına atanır — keyTarget için.
  final List<GlobalKey> _rowKeys  = [GlobalKey(), GlobalKey()];
  bool                  _tutorialShown      = false;
  /// Klasik mod etkileşimli tutorial overlay'ini göster/gizle.
  bool                  _showTutorial       = false;
  /// Binary+ modu etkileşimli tutorial overlay'ini göster/gizle.
  bool                  _showPlusTutorial   = false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GameBloc, GameState>(
      listenWhen: (previous, current) {
        if (current is GameCompleted || current is GameError) return true;
        if (previous is GameInProgress && current is GameInProgress) {
          return previous.session.hintStage != current.session.hintStage;
        }
        if (current is GameInProgress && !_tutorialShown) return true;
        return false;
      },
      listener: (context, state) {
        if (state is GameCompleted) {
          _showCompletionDialog(context, state);
          _triggerAchievements(context, state);
        } else if (state is GameError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        } else if (state is GameInProgress && state.session.hintStage == 2) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:  Text(state.session.activeHint?.message ?? 'Strateji önerisi...'),
              duration: const Duration(seconds: 4),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          );
        } else if (state is GameInProgress && !_tutorialShown) {
          _tutorialShown = true;
          _maybeLaunchTutorial(context, state);
        }
      },
      buildWhen: (previous, current) {
        // Sadece anlamlı durum değişikliklerinde yeniden çiz
        if (previous is GameInProgress && current is GameInProgress) {
          return previous.session != current.session;
        }
        return true;
      },
      builder: (context, state) {
        final l10n = AppLocalizations.of(context)!;

        return BinarixScaffold(
          title: l10n.appTitle,
          actions: [
            if (state is GameInProgress) ...[
              IconButton(
                icon:    const Icon(Icons.info_outline_rounded),
                tooltip: 'Bilgi',
                onPressed: () => _showInfoDialog(context, state.session),
              ),
            ],
          ],
          body: _buildBody(context, state),
        );
      },
    );
  }



  Widget _buildBody(BuildContext context, GameState state) {
    return switch (state) {
      GameLoading() => const Center(child: CircularProgressIndicator()),
      GameError()   => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(state.message),
              const SizedBox(height: AppConstants.spacingM),
              AppButton(
                label: AppLocalizations.of(context)!.backToMenu,
                onTap: () => Navigator.of(context).pop(),
                size:  ButtonSize.large,
              ),
            ],
          ),
        ),
      GameInProgress() || GameCompleted() => _buildGame(context, state),
      GameInitial() => const SizedBox.shrink(),
    };
  }

  Widget _buildGame(BuildContext context, GameState state) {
    final session = switch (state) {
      GameInProgress(:final session) => session,
      GameCompleted(:final session)  => session,
      _ => null,
    };

    if (session == null) return const SizedBox.shrink();
    final board = session.board;
    final l10n  = AppLocalizations.of(context)!;

    final gameContent = SafeArea(
      child: Column(
        children: [
          // 1. SAYAÇ (Timer): En üstte ve tam ortalanmış
          const SizedBox(height: Spacing.md),
          Center(
            child: TimerWidget(elapsed: session.elapsed),
          ),
          
          if (state is GameInProgress) ...[
            const SizedBox(height: Spacing.xs),
            _HintCounter(hintsUsed: session.hintsUsed),
          ],

          // 2. OYUN TAHTASI: Ortada, esnek alan kaplar (overflow'u önler)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(Spacing.md),
              child: Center(
                child: BlocBuilder<SettingsCubit, SettingsState>(
                  buildWhen: (prev, curr) =>
                      prev.colorBlindMode    != curr.colorBlindMode ||
                      prev.activeSymbolTheme != curr.activeSymbolTheme,
                  builder: (context, settings) => BoardWidget(
                    board:          board,
                    interactive:    state is GameInProgress && !_showTutorial && !_showPlusTutorial,
                    activeHint:     state is GameInProgress ? state.session.activeHint : null,
                    hintStage:      state is GameInProgress ? state.session.hintStage  : 0,
                    constraints:    session.constraints,
                    colorBlindMode: settings.colorBlindMode,
                    symbolTheme:    settings.activeSymbolTheme,
                    gridKey:        _gridKey,
                    rowKeys:        _rowKeys,
                  ),
                ),
              ),
            ),
          ),

          // 3. BUTONLAR: Alt kısımda yatay sıra
          if (state is GameInProgress)
            Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.lg),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _GameActionButton(
                    icon: Icons.lightbulb_outline,
                    label: l10n.hint,
                    onTap: () => _showHintOptions(context),
                  ),
                  _GameActionButton(
                    icon: Icons.undo_rounded,
                    label: l10n.undo,
                    onTap: session.canUndo
                        ? () => context.read<GameBloc>().add(const UndoRequested())
                        : null,
                  ),
                  _GameActionButton(
                    icon: Icons.refresh_rounded,
                    label: l10n.reset,
                    onTap: () => _confirmReset(context),
                  ),
                ],
              ),
            ),
        ],
      ),
    );

    final prefs = di.sl<SharedPreferences>();

    if (_showTutorial) {
      return Stack(
        fit: StackFit.expand,
        children: [
          gameContent,
          TutorialOverlay(
            l10n: AppLocalizations.of(context)!,
            onFinish: () async {
              setState(() => _showTutorial = false);
              await TutorialManager.markCompleted(prefs);
              if (!mounted) return;
              // ignore: use_build_context_synchronously
              context.read<AchievementCubit>().unlockByTitleKey('achievement_1_title');
            },
            onSkip: () {
              setState(() => _showTutorial = false);
              TutorialManager.markCompleted(prefs);
            },
          ),
        ],
      );
    }

    if (_showPlusTutorial) {
      return Stack(
        fit: StackFit.expand,
        children: [
          gameContent,
          TutorialPlusOverlay(
            l10n: AppLocalizations.of(context)!,
            onFinish: () async {
              setState(() => _showPlusTutorial = false);
              await TutorialManager.markPlusCompleted(prefs);
              if (!mounted) return;
              // ignore: use_build_context_synchronously
              context.read<AchievementCubit>().unlockByTitleKey('achievement_41_title');
            },
            onSkip: () {
              setState(() => _showPlusTutorial = false);
              TutorialManager.markPlusCompleted(prefs);
            },
          ),
        ],
      );
    }

    return gameContent;
  }

  Future<void> _maybeLaunchTutorial(
      BuildContext context, GameInProgress state) async {
    final prefs  = di.sl<SharedPreferences>();
    final isPlus = state.session.gameMode == GameMode.plus;

    if (isPlus) {
      if (TutorialManager.isPlusCompleted(prefs)) return;
    } else {
      if (TutorialManager.isCompleted(prefs)) return;
    }

    if (isPlus) {
      // Binary+ tutorialı etkileşimli overlay olarak göster
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _showPlusTutorial = true);
      });
    } else {
      // Klasik tutorialı etkileşimli overlay olarak göster
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _showTutorial = true);
      });
    }
  }

  Future<void> _showInfoDialog(BuildContext context, GameSession session) async {
    final bloc         = context.read<GameBloc>();
    final symbolTheme  = context.read<SettingsCubit>().state.activeSymbolTheme;
    bloc.add(const GamePaused());

    final l10n   = AppLocalizations.of(context)!;
    final cs     = Theme.of(context).colorScheme;
    final n      = session.gridSize;
    final isPlus = session.gameMode == GameMode.plus;
    final board  = session.board;

    // ── İlerleme hesabı ──────────────────────────────
    int filledCount = 0;
    for (int r = 0; r < n; r++) {
      for (int c = 0; c < n; c++) {
        if (!board.cellAt(r, c).isEmpty) filledCount++;
      }
    }
    final percent = ((filledCount / (n * n)) * 100).round();

    // ── Durum analizi ────────────────────────────────
    final hasConsecutivePair = _hasConsecutivePair(board);
    final hasHalfFilledRow   = _hasHalfFilledRow(board);

    // ── Zorluk etiketi ───────────────────────────────
    final diffLabel = switch (session.difficulty.name) {
      'easy'   => l10n.easy,
      'medium' => l10n.medium,
      'hard'   => l10n.hard,
      'expert' => l10n.expert,
      _        => session.difficulty.name,
    };

    // ── Sembol tema rehberi ──────────────────────────
    final symbolGuide = switch (symbolTheme) {
      GameSymbolTheme.sunMoon    => l10n.infoPanelGuideSunMoon,
      GameSymbolTheme.blackWhite => l10n.infoPanelGuideBlackWhite,
      GameSymbolTheme.ox         => l10n.infoPanelGuideOX,
      GameSymbolTheme.zeroOne    => l10n.infoPanelGuideDefault,
    };

    await showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Dialog(
          backgroundColor: cs.surface.withValues(alpha: 0.97),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.spacingL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Başlık ───────────────────────────────
                Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: cs.primary, size: 22),
                    const SizedBox(width: AppConstants.spacingS),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        l10n.infoPanelTitle,
                        style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                          fontWeight:          FontWeight.w700,
                          color:               cs.primary,
                          leadingDistribution: TextLeadingDistribution.even,
                          height:              1.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingM),
                const Divider(height: 1),
                const SizedBox(height: AppConstants.spacingM),

                // ── Bulmaca detayları ─────────────────────
                _InfoRow(label: l10n.infoPanelSize,       value: '$n × $n'),
                const SizedBox(height: AppConstants.spacingS),
                _InfoRow(label: l10n.infoPanelDifficulty, value: diffLabel),
                const SizedBox(height: AppConstants.spacingS),
                _InfoRow(
                  label: l10n.infoPanelMode,
                  value: isPlus ? 'Binarix+' : l10n.infoPanelModeStandard,
                ),
                if (session.puzzleId != null) ...[
                  const SizedBox(height: AppConstants.spacingS),
                  _InfoRowCopyable(
                    label: l10n.infoPanelPuzzleId,
                    value: session.puzzleId!,
                    onCopy: () {
                      final messenger = ScaffoldMessenger.maybeOf(context);
                      Clipboard.setData(ClipboardData(text: session.puzzleId!));
                      messenger?.showSnackBar(SnackBar(
                        content: Text(l10n.puzzleIdCopied),
                        duration: const Duration(seconds: 2),
                        behavior: SnackBarBehavior.floating,
                      ));
                    },
                  ),
                ],
                const SizedBox(height: AppConstants.spacingS),
                _InfoRow(
                  label: l10n.infoPanelProgress(percent),
                  value: l10n.infoPanelMoves(session.moveCount),
                ),
                const SizedBox(height: AppConstants.spacingM),
                const Divider(height: 1),
                const SizedBox(height: AppConstants.spacingM),

                // ── Kurallar ─────────────────────────────
                _InfoSectionHeader(text: l10n.infoPanelRulesTitle, cs: cs),
                const SizedBox(height: AppConstants.spacingS),
                _InfoRule(number: '1', text: l10n.infoPanelRule1),
                const SizedBox(height: 8),
                _InfoRule(number: '2', text: l10n.infoPanelRule2),
                const SizedBox(height: 8),
                _InfoRule(number: '3', text: l10n.infoPanelRule3),
                if (isPlus) ...[
                  const SizedBox(height: 8),
                  _InfoRule(number: '4', text: l10n.infoPanelRule4Plus),
                ],
                const SizedBox(height: AppConstants.spacingM),
                const Divider(height: 1),
                const SizedBox(height: AppConstants.spacingM),

                // ── Rehber ve durum analizi ───────────────
                _InfoSectionHeader(text: l10n.infoPanelGuideTitle, cs: cs),
                const SizedBox(height: AppConstants.spacingS),

                _InfoLine(text: symbolGuide, cs: cs),

                if (hasConsecutivePair) ...[
                  const SizedBox(height: 8),
                  _InfoLine(
                    text:  l10n.infoPanelHintConsecutive,
                    cs:    cs,
                    isWarning: true,
                  ),
                ],
                if (hasHalfFilledRow) ...[
                  const SizedBox(height: 8),
                  _InfoLine(
                    text:  l10n.infoPanelHintEquality,
                    cs:    cs,
                    isWarning: true,
                  ),
                ],
                if (isPlus) ...[
                  const SizedBox(height: 8),
                  _InfoLine(text: l10n.infoPanelHintBinaryPlus, cs: cs),
                ],
                if (session.errorCount == 0) ...[
                  const SizedBox(height: 8),
                  _InfoLine(
                    text:    l10n.infoPanelAchievementEncouragement,
                    cs:      cs,
                    isAccent: true,
                  ),
                ],

                const SizedBox(height: AppConstants.spacingL),
                Align(
                  alignment: Alignment.centerRight,
                  child: AppButton(
                    label: l10n.infoPanelOk,
                    onTap: () => Navigator.pop(ctx),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (context.mounted) bloc.add(const GameResumed());
  }

  /// Herhangi bir satır/sütunda 2 ardışık aynı değerli dolu hücre var mı?
  bool _hasConsecutivePair(Board board) {
    final n = board.size;
    for (int r = 0; r < n; r++) {
      for (int c = 0; c < n - 1; c++) {
        final a = board.cellAt(r, c);
        final b = board.cellAt(r, c + 1);
        if (!a.isEmpty && !b.isEmpty && a.value == b.value) return true;
      }
    }
    for (int c = 0; c < n; c++) {
      for (int r = 0; r < n - 1; r++) {
        final a = board.cellAt(r, c);
        final b = board.cellAt(r + 1, c);
        if (!a.isEmpty && !b.isEmpty && a.value == b.value) return true;
      }
    }
    return false;
  }

  /// Herhangi bir satırda dolu hücre sayısı yarıyı geçiyor mu?
  bool _hasHalfFilledRow(Board board) {
    final n = board.size;
    for (int r = 0; r < n; r++) {
      int filled = 0;
      for (int c = 0; c < n; c++) {
        if (!board.cellAt(r, c).isEmpty) filled++;
      }
      if (filled > n ~/ 2) return true;
    }
    return false;
  }

  void _showHintOptions(BuildContext context) {
    final adReady = AdService.instance.isRewardedReady;

    if (!adReady) {
      // Reklam hazır değilse direkt ipucu kullan
      context.read<GameBloc>().add(const HintRequested());
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ColorTokens.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.fromLTRB(
            Spacing.md, Spacing.sm, Spacing.md, Spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: ColorTokens.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: Spacing.md),
            Text(
              'İpucu Kullan',
              style: AppTextStyles.titleMedium.copyWith(
                fontWeight: FontWeight.w800,
                color: ColorTokens.onSurface,
              ),
            ),
            const SizedBox(height: Spacing.md),
            // Normal ipucu
            InkWell(
              onTap: () {
                Navigator.pop(sheetCtx);
                context.read<GameBloc>().add(const HintRequested());
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(Spacing.md),
                decoration: BoxDecoration(
                  color: ColorTokens.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: ColorTokens.primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lightbulb_outline,
                        color: ColorTokens.primary, size: 22),
                    const SizedBox(width: Spacing.sm),
                    Expanded(
                      child: Text(
                        'İpucu Kullan',
                        style: AppTextStyles.titleSmall.copyWith(
                          fontWeight: FontWeight.w700,
                          color: ColorTokens.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: Spacing.sm),
            // Reklam izle → ücretsiz ipucu
            InkWell(
              onTap: () {
                Navigator.pop(sheetCtx);
                AdService.instance.showRewarded(
                  onRewarded: () {
                    if (context.mounted) {
                      context.read<GameBloc>().add(const HintRequested());
                    }
                  },
                  onFailed: () {
                    // Reklam gösterilemedi, ipucunu yine de ver
                    if (context.mounted) {
                      context.read<GameBloc>().add(const HintRequested());
                    }
                  },
                );
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(Spacing.md),
                decoration: BoxDecoration(
                  color: ColorTokens.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ColorTokens.outline),
                ),
                child: Row(
                  children: [
                    Icon(Icons.play_circle_outline_rounded,
                        color: ColorTokens.onSurfaceVariant, size: 22),
                    const SizedBox(width: Spacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reklam İzle → Ücretsiz İpucu',
                            style: AppTextStyles.titleSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: ColorTokens.onSurface,
                            ),
                          ),
                          Text(
                            'Kısa bir reklam izle',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: ColorTokens.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: Spacing.sm),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title:   Text(l10n.reset),
        content: Text(l10n.reset), 
        actions: [
          AppButton(
            label:    l10n.backToMenu,
            onTap:    () => Navigator.pop(context, false),
            isActive: false,
          ),
          const SizedBox(width: 8),
          AppButton(
            label: l10n.reset,
            onTap: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<GameBloc>().add(const BoardReset());
      context.read<AchievementCubit>().recordReset();
    }
  }

  Future<void> _triggerAchievements(
      BuildContext context, GameCompleted state) async {
    final cubit = context.read<AchievementCubit>();
    final s = state.session;
    final unlocked = await cubit.checkAfterGame(
      gridSize:   s.gridSize,
      difficulty: s.difficulty,
      elapsed:    s.elapsed,
      hintsUsed:  s.hintsUsed,
      errorCount: s.errorCount,
      undoCount:  s.undoCount,
      gameMode:   s.gameMode,
    );
    if (!context.mounted || unlocked.isEmpty) return;
    // Kısa bir gecikme — tamamlama dialogu açılsın, sonra toast göster
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    for (final _ in unlocked) {
      if (!context.mounted) break;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '🏆 ${l10n.achievementUnlocked}',
            style: const TextStyle(
              fontWeight:          FontWeight.w700,
              leadingDistribution: TextLeadingDistribution.even,
            ),
          ),
          duration:        const Duration(seconds: 2),
          behavior:        SnackBarBehavior.floating,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 2200));
    }
  }

  void _showCompletionDialog(BuildContext context, GameCompleted state) {
    void navigate() {
      if (!context.mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => BlocProvider.value(
            value: context.read<GameBloc>(),
            child: GameWinPage(
              state:          state,
              board:          state.session.board,
              constraints:    state.session.constraints,
              symbolTheme:    context.read<SettingsCubit>().state.activeSymbolTheme,
              colorBlindMode: context.read<SettingsCubit>().state.colorBlindMode,
            ),
          ),
        ),
      );
    }

    // Her 3 bulmacada bir interstitial göster
    final prefs = di.sl<SharedPreferences>();
    final count = (prefs.getInt('ad_game_count') ?? 0) + 1;
    prefs.setInt('ad_game_count', count);

    if (count % 3 == 0 && AdService.instance.isInterstitialReady) {
      AdService.instance.showInterstitial(onDismissed: navigate);
    } else {
      navigate();
    }
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const style = TextStyle(
      leadingDistribution: TextLeadingDistribution.even,
      height: 1.2,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label,
              style: style.copyWith(
                  fontSize: 14, color: cs.onSurface.withValues(alpha: 0.6))),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value,
              style: style.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface)),
        ),
      ],
    );
  }
}

class _InfoRowCopyable extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onCopy;
  const _InfoRowCopyable({
    required this.label,
    required this.value,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                height: 1.2,
                leadingDistribution: TextLeadingDistribution.even,
                color: cs.onSurface.withValues(alpha: 0.6),
              ),
            ),
            SizedBox(
              width: 28,
              height: 28,
              child: IconButton(
                padding: EdgeInsets.zero,
                iconSize: 16,
                icon: Icon(Icons.copy_outlined,
                    color: cs.onSurface.withValues(alpha: 0.5)),
                onPressed: onCopy,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
            color: cs.onSurface,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _InfoSectionHeader extends StatelessWidget {
  final String text;
  final ColorScheme cs;
  const _InfoSectionHeader({required this.text, required this.cs});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: TextStyle(
          fontSize:            13,
          fontWeight:          FontWeight.w700,
          color:               cs.onSurface.withValues(alpha: 0.55),
          letterSpacing:       0.8,
          leadingDistribution: TextLeadingDistribution.even,
          height:              1.2,
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final String      text;
  final ColorScheme cs;
  final bool        isWarning;
  final bool        isAccent;

  const _InfoLine({
    required this.text,
    required this.cs,
    this.isWarning = false,
    this.isAccent  = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isWarning
        ? AppColors.ruleViolation
        : isAccent
            ? cs.primary
            : cs.onSurface.withValues(alpha: 0.75);

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isWarning
                ? Icons.warning_amber_rounded
                : isAccent
                    ? Icons.emoji_events_outlined
                    : Icons.arrow_right_rounded,
            size:  16,
            color: color.withValues(alpha: 0.8),
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize:            13,
              color:               color,
              fontWeight:          (isWarning || isAccent)
                  ? FontWeight.w600
                  : FontWeight.w400,
              leadingDistribution: TextLeadingDistribution.even,
              height:              1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRule extends StatelessWidget {
  final String number;
  final String text;
  const _InfoRule({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          margin: const EdgeInsets.only(right: 8, top: 1),
          decoration: BoxDecoration(
            color: cs.primaryContainer,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: const TextStyle(
              fontSize:            11,
              fontWeight:          FontWeight.w700,
              leadingDistribution: TextLeadingDistribution.even,
              height:              1.2,
            ),
          ),
        ),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              text,
              style: TextStyle(
                fontSize:            13,
                color:               cs.onSurface.withValues(alpha: 0.8),
                leadingDistribution: TextLeadingDistribution.even,
                height:              1.2,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HintCounter extends StatelessWidget {
  final int hintsUsed;
  const _HintCounter({required this.hintsUsed});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.lightbulb_outline, size: 16, color: AppColors.ruleViolation),
        const SizedBox(width: AppConstants.spacingXS),
        Text(
          '${l10n.hint}: $hintsUsed',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.ruleViolation,
              ),
        ),
      ],
    );
  }
}
