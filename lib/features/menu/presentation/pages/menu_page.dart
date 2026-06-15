import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/app/routes.dart';
import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/services/daily_puzzle_service.dart';
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/services/puzzle_id_service.dart';
import 'package:binarix/core/extensions/difficulty_extensions.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/widgets/atoms/app_button.dart';
import 'package:binarix/core/widgets/atoms/chunky_button.dart';
import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/daily_puzzle/presentation/widgets/daily_puzzle_card.dart';
import 'package:binarix/features/game/domain/entities/game_session.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  TakuzuDifficulty _difficulty = TakuzuDifficulty.medium;
  int _gridSize = _gridSizeFor(TakuzuDifficulty.medium);
  GameMode _gameMode = GameMode.classic;
  bool _hasSavedSession = false;
  GameSession? _savedSession;
  // Synchronous ilk değer — ilk frame'de yanlış render + hızlı-tap race'i önler
  bool _isDailyCompleted  = di.sl<DailyPuzzleService>().isCompletedToday;
  int  _dailyStreak       = di.sl<DailyPuzzleService>().currentStreak;
  // Double-tap koruması: save+navigate async sırasında ikinci taba engel
  bool _isDailyNavigating = false;
  final _puzzleIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refreshMenuState();
  }

  @override
  void dispose() {
    _puzzleIdController.dispose();
    super.dispose();
  }

  Future<void> _refreshMenuState() async {
    final prefs      = di.sl<SharedPreferences>();
    final hasSession = prefs.containsKey('binarix_session');
    final daily      = di.sl<DailyPuzzleService>();
    final saved      = hasSession
        ? await di.sl<GameRepository>().loadSavedSession()
        : null;
    if (mounted) {
      setState(() {
        _hasSavedSession  = hasSession && saved != null;
        _savedSession     = saved;
        _isDailyCompleted = daily.isCompletedToday;
        _dailyStreak      = daily.currentStreak;
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Oyun sayfasından dönerken durumu yenile
    _refreshMenuState();
  }

  void _continueGame() {
    Navigator.pushNamed(
      context,
      AppRoutes.game,
      arguments: {'resume': true},
    ).then((_) => _refreshMenuState());
  }

  Future<void> _confirmNewGame() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title:   Text(l10n.newGame),
        content: Text(l10n.discardSavedGameMessage),
        actions: [
          AppButton(
            label:    l10n.cancel,
            onTap:    () => Navigator.pop(context, false),
            isActive: false,
          ),
          const SizedBox(width: 8),
          AppButton(
            label: l10n.newGame,
            onTap: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await di.sl<GameRepository>().clearSavedSession();
      if (!mounted) return;
      setState(() {
        _hasSavedSession = false;
        _savedSession    = null;
      });
      _startGame();
    }
  }

  void _onGameModeChanged(GameMode mode) {
    setState(() {
      _gameMode = mode;
    });
  }

  void _onDifficultyChanged(TakuzuDifficulty d) {
    setState(() {
      _difficulty = d;
      _gridSize = _gridSizeFor(d);
    });
  }

  // 12×12 ve 14×14 motor tarafında destekleniyor ama şimdilik menüde sunulmuyor.
  static int _gridSizeFor(TakuzuDifficulty d) => switch (d) {
        TakuzuDifficulty.easy   => 4,
        TakuzuDifficulty.medium => 6,
        TakuzuDifficulty.hard   => 8,
        TakuzuDifficulty.expert => 10,
      };

  void _startGame() {
    Navigator.pushNamed(
      context,
      AppRoutes.game,
      arguments: {
        'gridSize':   _gridSize,
        'difficulty': _difficulty.name,
        'gameMode':   _gameMode.name,
      },
    ).then((_) => _refreshMenuState());
  }

  /// Günlük bulmaca: tamamlanmadıysa başlat, tamamlandıysa takvimi aç.
  void _onDailyTap() {
    if (_isDailyCompleted) {
      _openDailyCalendar();
    } else {
      _startDailyPuzzle();
    }
  }

  Future<void> _startDailyPuzzle() async {
    if (_isDailyCompleted || _isDailyNavigating) return;
    _isDailyNavigating = true;

    final daily = di.sl<DailyPuzzleService>();
    final seed  = daily.todaySeed;

    // Seed'i BEKLEYEREK kaydet: routes.dart'taki resume path bu değeri okur.
    // await olmadan navigation race'e girer ve hasActiveDailySession false döner.
    await daily.saveActiveDailySession(seed);

    if (!mounted) {
      _isDailyNavigating = false;
      return;
    }

    await Navigator.pushNamed(
      context,
      AppRoutes.game,
      arguments: {
        'gridSize':   6,
        'difficulty': TakuzuDifficulty.medium.name,
        'gameMode':   GameMode.classic.name,
        'seed':       seed,
        'isDaily':    true,
      },
    );

    _isDailyNavigating = false;
    _refreshMenuState();
  }

  void _openDailyCalendar() {
    Navigator.pushNamed(context, AppRoutes.dailyPuzzleCalendar)
        .then((_) => _refreshMenuState());
  }

  Future<void> _showPuzzleIdDialog() async {
    final l10n = AppLocalizations.of(context)!;
    _puzzleIdController.clear();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.enterPuzzleId),
        content: TextField(
          controller: _puzzleIdController,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(hintText: l10n.enterPuzzleIdHint),
          onSubmitted: (_) => Navigator.pop(dialogCtx, true),
        ),
        actions: [
          AppButton(
            label: l10n.goToPuzzle,
            onTap: () => Navigator.pop(dialogCtx, true),
          ),
          const SizedBox(width: 8),
          AppButton(
            label:    l10n.cancel,
            onTap:    () => Navigator.pop(dialogCtx, false),
            isActive: false,
          ),
        ],
      ),
    );

    if (submitted == true && mounted) _submitPuzzleId();
  }

  void _submitPuzzleId() {
    final l10n = AppLocalizations.of(context)!;
    final params = PuzzleIdService().decode(_puzzleIdController.text);
    if (params == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(l10n.puzzleIdInvalid),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ));
      return;
    }
    Navigator.pushNamed(context, AppRoutes.game, arguments: {
      'gridSize':   params.gridSize,
      'difficulty': params.difficulty.name,
      'seed':       params.seed,
      'gameMode':   params.gameMode.name,
    }).then((_) => _refreshMenuState());
  }

  String _savedSessionSubtitle(AppLocalizations l10n, GameSession session) {
    final size    = session.gridSize;
    final minutes = session.elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = session.elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$size×$size · ${session.difficulty.localizedLabel(l10n)} · $minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: viewport.maxHeight),
              child: IntrinsicHeight(
                child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: Spacing.md),
              // Üst çizgi — oyun kurulumu bölümünün başlangıcı
              Container(
                height: 1.2,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              const SizedBox(height: Spacing.lg),
              Text(
                l10n.menuSetupTitle,
                style: AppTextStyles.cardTitle.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ).animate().fadeIn(delay: 50.ms, duration: 400.ms),
              const SizedBox(height: Spacing.md),
              _GameModeTab(
                selected: _gameMode,
                onChanged: _onGameModeChanged,
              ).animate().fadeIn(delay: 100.ms, duration: 400.ms),
              const SizedBox(height: Spacing.lg),
              Text(
                l10n.difficulty.toUpperCase(),
                style: AppTextStyles.eyebrow.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Spacing.sm),
              _DifficultyGrid(
                selected:  _difficulty,
                l10n:      l10n,
                onChanged: _onDifficultyChanged,
              ).animate().fadeIn(delay: 150.ms, duration: 400.ms),
              const SizedBox(height: Spacing.lg),
              if (_hasSavedSession && _savedSession != null) ...[
                Column(
                  children: [
                    ChunkyButton(
                      label: l10n.continueGame,
                      icon:  Icons.play_arrow_rounded,
                      onTap: _continueGame,
                    ),
                    const SizedBox(height: Spacing.xs),
                    Text(
                      _savedSessionSubtitle(l10n, _savedSession!),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 270.ms, duration: 400.ms),
                const SizedBox(height: Spacing.sm),
                ChunkyButton(
                  label:   l10n.newGame,
                  variant: ChunkyButtonVariant.neutral,
                  onTap:   _confirmNewGame,
                ).animate().fadeIn(delay: 300.ms, duration: 400.ms),
              ] else
                FractionallySizedBox(
                  widthFactor: 0.75,
                  child: ChunkyButton(
                    label: l10n.play,
                    icon:  Icons.play_arrow_rounded,
                    onTap: _startGame,
                  ),
                ).animate().fadeIn(delay: 270.ms, duration: 400.ms),
              const SizedBox(height: 20),
              // Alt çizgi — Oyna ile Günlük Bulmaca grubu arasının ortasında
              Container(
                height: 1.2,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              const SizedBox(height: Spacing.sm),
              DailyPuzzleCard(
                streakCount:    _dailyStreak,
                todayCompleted: _isDailyCompleted,
                onPlay:         _onDailyTap,
                onOpenWithId:   _showPuzzleIdDialog,
              ).animate().fadeIn(delay: 320.ms, duration: 400.ms),
              const SizedBox(height: Spacing.lg),
            ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GameModeTab extends StatelessWidget {
  final GameMode selected;
  final ValueChanged<GameMode> onChanged;

  const _GameModeTab({
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor = isDark ? ColorTokens.surfaceSunkenDk : ColorTokens.surfaceSunken;

    return Container(
      padding: const EdgeInsets.all(Spacing.xs),
      decoration: BoxDecoration(color: trackColor, borderRadius: Spacing.brPill),
      child: Row(
        children: [
          Expanded(
            child: _TabItem(
              label: 'Binarix',
              isSelected: selected == GameMode.classic,
              onTap: () => onChanged(GameMode.classic),
            ),
          ),
          Expanded(
            child: _TabItem(
              label: 'Binarix+',
              isSelected: selected == GameMode.plus,
              onTap: () => onChanged(GameMode.plus),
              onInfoTap: () => _showBinarixPlusInfo(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// Binarix+ modunun ek '=' / '×' bitişik hücre kurallarını açıklayan diyalog.
void _showBinarixPlusInfo(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(l10n.binarixPlusInfoTitle),
      content: Text(l10n.binarixPlusInfoBody),
      actions: [
        AppButton(
          label: l10n.gotIt,
          onTap: () => Navigator.pop(context),
        ),
      ],
    ),
  );
}

class _TabItem extends StatefulWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onInfoTap;

  const _TabItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.onInfoTap,
  });

  @override
  State<_TabItem> createState() => _TabItemState();
}

class _TabItemState extends State<_TabItem> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _scale = Tween<double>(begin: 1.0, end: 0.96).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _scaleDown() => _controller.animateTo(
        1.0,
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOut,
      );

  void _scaleUp() => _controller.animateTo(
        0.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
      );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedBg   = isDark ? ColorTokens.surfaceDk : ColorTokens.surface;
    final selectedFg   = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;
    final unselectedFg = isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;
    final textColor = widget.isSelected ? selectedFg : unselectedFg;

    return GestureDetector(
      onTapDown:   (_) => _scaleDown(),
      onTapUp:     (_) => _scaleUp(),
      onTapCancel: _scaleUp,
      onTap: () {
        HapticService.instance.selectionClick();
        widget.onTap();
      },
      behavior: HitTestBehavior.opaque,
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: widget.isSelected ? selectedBg : Colors.transparent,
            borderRadius: Spacing.brPill,
            boxShadow: widget.isSelected ? Spacing.chipShadow : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.label,
                style: AppTextStyles.labelLarge.copyWith(
                  color: textColor,
                  fontWeight: widget.isSelected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              if (widget.onInfoTap != null)
                GestureDetector(
                  onTap: () {
                    HapticService.instance.selectionClick();
                    widget.onInfoTap!();
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: textColor.withValues(alpha: 0.8),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Zorluk seçimi — 2×2 ızgara halinde Kolay/Orta/Zor/Uzman [ChunkyButton]ları.
///
/// Her buton, o zorlukta oynanacak ızgara boyutunu altyazı olarak gösterir.
/// Seçili olan "primary" (edge-primary), diğerleri "soft" (açık lavanta)
/// varyantında render edilir.
class _DifficultyGrid extends StatelessWidget {
  final TakuzuDifficulty selected;
  final AppLocalizations l10n;
  final ValueChanged<TakuzuDifficulty> onChanged;

  const _DifficultyGrid({
    required this.selected,
    required this.l10n,
    required this.onChanged,
  });

  static const Map<TakuzuDifficulty, String> _sizeLabels = {
    TakuzuDifficulty.easy:   '4×4',
    TakuzuDifficulty.medium: '6×6',
    TakuzuDifficulty.hard:   '8×8',
    TakuzuDifficulty.expert: '10×10',
  };

  @override
  Widget build(BuildContext context) {
    Widget card(TakuzuDifficulty d) => Expanded(
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: ChunkyButton(
              label:    d.localizedLabel(l10n),
              subtitle: _sizeLabels[d]!,
              variant:  d == selected ? ChunkyButtonVariant.primary : ChunkyButtonVariant.soft,
              height:   64,
              onTap:    () => onChanged(d),
            ),
          ),
        );

    return Column(
      children: [
        Row(children: [card(TakuzuDifficulty.easy), card(TakuzuDifficulty.medium)]),
        const SizedBox(height: Spacing.sm),
        Row(children: [card(TakuzuDifficulty.hard), card(TakuzuDifficulty.expert)]),
      ],
    );
  }
}
