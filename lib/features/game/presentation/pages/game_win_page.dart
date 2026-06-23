import 'dart:io';
import 'package:flutter/material.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:binarix/core/constants/app_constants.dart';
import 'package:binarix/core/services/audio_service.dart';
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/services/player_level_service.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/services/notification_service.dart';
import 'package:binarix/core/widgets/atoms/app_button.dart';
import 'package:binarix/core/widgets/atoms/chunky_button.dart';
import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/plus_constraints.dart';
import 'package:binarix/features/game/domain/entities/board.dart';
import 'package:binarix/features/game/presentation/bloc/game_bloc.dart';
import 'package:binarix/features/game/presentation/bloc/game_event.dart';
import 'package:binarix/features/game/presentation/bloc/game_state.dart';
import 'package:binarix/features/game/presentation/widgets/board_widget.dart';

/// Oyun kazanma ekranı — tamamlanan oturumun istatistiklerini ve
/// performansa göre dinamik başlık gösterir.
class GameWinPage extends StatefulWidget {
  final GameCompleted    state;
  final Board            board;
  final PlusConstraints? constraints;
  final bool             colorBlindMode;
  final bool             isDaily;

  const GameWinPage({
    super.key,
    required this.state,
    required this.board,
    this.constraints,
    required this.colorBlindMode,
    this.isDaily = false,
  });

  @override
  State<GameWinPage> createState() => _GameWinPageState();
}

class _GameWinPageState extends State<GameWinPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _titleCtrl;
  late final Animation<double>   _titleScale;

  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isSharing = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _titleScale = CurvedAnimation(
      parent: _titleCtrl,
      curve: Curves.easeOutCubic,
    );
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _titleCtrl.forward();
    });

    // Günlük bulmaca tamamlandıktan sonra — kutlama animasyonları
    // bittiğinde — bağlamlı bildirim izni diyaloğunu göster.
    if (widget.isDaily && di.sl<NotificationService>().shouldShowSoftPrompt) {
      Future.delayed(const Duration(milliseconds: 2500), () {
        if (mounted) _showReminderPrompt();
      });
    }
  }

  Future<void> _showReminderPrompt() async {
    final l10n = AppLocalizations.of(context)!;
    final notifications = di.sl<NotificationService>();

    final wantsReminder = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title:   Text(l10n.dailyReminderDialogTitle),
        content: Text(l10n.dailyReminderDialogMessage),
        actions: [
          AppButton(
            label:    l10n.dailyReminderNotNow,
            onTap:    () => Navigator.pop(context, false),
            isActive: false,
          ),
          const SizedBox(width: 8),
          AppButton(
            label: l10n.dailyReminderYes,
            onTap: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (wantsReminder == true) {
      if (!mounted) return;
      final initialTime = TimeOfDay(
        hour: notifications.reminderHour,
        minute: notifications.reminderMinute,
      );
      final pickedTime = await showTimePicker(
            context: context,
            initialTime: initialTime,
            helpText: l10n.dailyReminderTimePickerTitle,
          ) ??
          initialTime;

      final granted = await notifications.requestPermissionAndSchedule(
        title:  l10n.dailyReminderNotificationTitle,
        body:   l10n.dailyReminderNotificationBody,
        hour:   pickedTime.hour,
        minute: pickedTime.minute,
      );
      // Sistem izni reddedilirse de bir "reddediş" olarak say — aksi halde
      // her günlük bulmaca sonrası aynı diyalog sonsuza dek tekrar çıkar.
      if (!granted) {
        await notifications.recordSoftDecline();
      }
    } else if (wantsReminder == false) {
      await notifications.recordSoftDecline();
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  String _resolveTitle(AppLocalizations l10n) {
    final s        = widget.state.session;
    final seconds  = s.elapsed.inSeconds;
    final isBPlus  = s.gameMode == GameMode.plus;

    if (seconds < 45 && s.errorCount == 0) {
      return l10n.win_title_lightning;
    } else if (s.errorCount == 0 && s.hintsUsed == 0) {
      return l10n.win_title_perfect;
    } else if (isBPlus && s.errorCount == 0) {
      return l10n.win_title_symbol_master;
    } else {
      return l10n.win_title_default;
    }
  }

  Future<void> _shareResult(AppLocalizations l10n) async {
    if (_isSharing) return;
    setState(() => _isSharing = true);

    try {
      final s       = widget.state.session;
      final elapsed = s.elapsed;
      final mm      = elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
      final ss      = elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
      final mode    = s.gameMode == GameMode.plus ? 'Binary+' : 'Standard';
      final title   = _resolveTitle(l10n);

      final image = await _screenshotController.capture(
        pixelRatio: mounted ? MediaQuery.of(context).devicePixelRatio : 1.5,
      );

      if (image == null) throw Exception('Capture failed');

      final tempDir = await getTemporaryDirectory();
      final file    = File('${tempDir.path}/binarix_win_card.png');
      await file.writeAsBytes(image);

      final baseMessage = l10n.shareMessageWithImage(
        title,
        '${s.gridSize}×${s.gridSize}',
        mode,
        '$mm:$ss',
      );
      final message = s.puzzleId != null
          ? '$baseMessage\n🔑 ${l10n.infoPanelPuzzleId}: ${s.puzzleId}'
          : baseMessage;

      await Share.shareXFiles([XFile(file.path)], text: message);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.shareSuccess),
            backgroundColor: ColorTokens.successColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.shareError)),
        );
      }
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n    = AppLocalizations.of(context)!;
    final s       = widget.state.session;
    final elapsed = s.elapsed;
    final mm      = elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final ss      = elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    final title   = _resolveTitle(l10n);

    final totalSolved   = di.sl<SharedPreferences>().getInt('ach_total_solved') ?? 0;
    final levelInfo      = PlayerLevelService.levelFor(totalSolved);
    final levelProgress  = levelInfo.progressFor(totalSolved);
    final levelLabel     = '${l10n.profileLevel} ${levelInfo.level} · ${levelInfo.name}';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingL,
            vertical: AppConstants.spacingM,
          ),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      SizedBox(
                        height: 140,
                        child: Lottie.asset(
                          'assets/animations/confetti.json',
                          repeat: false,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.star, size: 60, color: Colors.amber),
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacingM),

                      // ── Başarı Kartı ──────────────────────────────────────────
                      Screenshot(
                        controller: _screenshotController,
                        child: _buildShareCard(context, l10n, title, mm, ss),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppConstants.spacingM),

              // ── Yeni Oyun Butonu — içinde seviye ilerleme çizgisi ──────
              _NewGameButton(
                label:         l10n.playAgain,
                levelLabel:    levelLabel,
                levelProgress: levelProgress,
                onTap: () {
                  final bloc = context.read<GameBloc>();
                  Navigator.pop(context);
                  bloc.add(StartGame(
                    gridSize:   s.gridSize,
                    difficulty: s.difficulty,
                    gameMode:   s.gameMode,
                  ));
                },
              ).animate().fadeIn(delay: 1600.ms),

              const SizedBox(height: Spacing.sm),

              // ── Navigasyon ──────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: ChunkyButton(
                      label:   l10n.backToMenu,
                      variant: ChunkyButtonVariant.neutral,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  const SizedBox(width: Spacing.sm),
                  Expanded(
                    child: ChunkyButton(
                      label:     l10n.shareButton,
                      icon:      Icons.share_rounded,
                      variant:   ChunkyButtonVariant.neutral,
                      isLoading: _isSharing,
                      onTap:     () => _shareResult(l10n),
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 2000.ms),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShareCard(
    BuildContext context,
    AppLocalizations l10n,
    String title,
    String mm,
    String ss,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: Spacing.brXl,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end:   Alignment.bottomRight,
          colors: [
            isDark ? const Color(0xFF1A1A1A) : ColorTokens.primary.withValues(alpha: 0.9),
            isDark ? const Color(0xFF0D0D0D) : ColorTokens.primary.withValues(alpha: 0.7),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: ColorTokens.primary.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Watermark
          Positioned(
            right: -15,
            bottom: -10,
            child: Opacity(
              opacity: 0.12,
              child: Row(
                children: [
                  Image.asset('assets/icon.png', width: 50, height: 50),
                  const SizedBox(width: 4),
                  const Text('Binarix',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900)),
                ],
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ScaleTransition(
                  scale: _titleScale,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.spacingL),
                AspectRatio(
                  aspectRatio: 1.0,
                  child: BoardWidget(
                    board:          widget.board,
                    constraints:    widget.constraints,
                    colorBlindMode: widget.colorBlindMode,
                    interactive:    false,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingL),
                Container(
                  padding: const EdgeInsets.all(AppConstants.spacingM),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: Spacing.brLg,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatItem(l10n.time,  '$mm:$ss'),
                      _StatItem(l10n.score, '${widget.state.score}'),
                      _StatItem(l10n.hint,  '${widget.state.session.hintsUsed}'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Yeni Oyun" butonu — [ChunkyButton] ile aynı tactile/3D basma hissi,
/// ancak etiketin altında seviye ilerleme çizgisini barındırabilmek için
/// özel bir içerik düzenine sahip.
class _NewGameButton extends StatefulWidget {
  final String       label;
  final String       levelLabel;
  final double       levelProgress;
  final VoidCallback onTap;

  const _NewGameButton({
    required this.label,
    required this.levelLabel,
    required this.levelProgress,
    required this.onTap,
  });

  @override
  State<_NewGameButton> createState() => _NewGameButtonState();
}

class _NewGameButtonState extends State<_NewGameButton> {
  static const double _edgeDepth = 4;

  bool _pressed = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface   = isDark ? ColorTokens.primaryDk : ColorTokens.primary;
    final edge      = isDark ? ColorTokens.primaryDarkDk : ColorTokens.primaryDark;
    final onSurface = isDark ? ColorTokens.onPrimaryDk : ColorTokens.onPrimary;
    final accent    = isDark ? ColorTokens.accentDk : ColorTokens.accent;

    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) {
        _setPressed(false);
        HapticService.instance.selectionClick();
        AudioService.instance.playButtonClick();
        widget.onTap();
      },
      child: Container(
        decoration: BoxDecoration(color: edge, borderRadius: Spacing.brPill),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          curve: Curves.easeOut,
          margin: EdgeInsets.only(bottom: _pressed ? 0 : _edgeDepth),
          padding: const EdgeInsets.symmetric(horizontal: Spacing.lg, vertical: 18),
          decoration: BoxDecoration(color: surface, borderRadius: Spacing.brPill),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.label,
                textAlign: TextAlign.center,
                style: AppTextStyles.buttonLabel.copyWith(color: onSurface, fontSize: 26),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: Spacing.brPill,
                child: LinearProgressIndicator(
                  value:           widget.levelProgress.clamp(0.0, 1.0),
                  minHeight:       5,
                  backgroundColor: onSurface.withValues(alpha: 0.30),
                  valueColor:      AlwaysStoppedAnimation<Color>(accent),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.levelLabel,
                style: AppTextStyles.bodySmall.copyWith(color: onSurface.withValues(alpha: 0.85), fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  const _StatItem(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 11,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 4,
                  ),
                ])),
        Text(value,
            style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 6,
                  ),
                ])),
      ],
    );
  }
}
