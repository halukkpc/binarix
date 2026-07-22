import 'dart:async';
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

import 'package:firebase_analytics/firebase_analytics.dart';

import 'package:binarix/core/ads/ad_service.dart';
import 'package:binarix/core/ads/purchase_service.dart';
import 'package:binarix/core/constants/app_constants.dart';
import 'package:binarix/core/services/audio_service.dart';
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/services/player_level_service.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/services/notification_service.dart';
import 'package:binarix/core/services/social_comparison_service.dart';
import 'package:binarix/core/widgets/atoms/app_button.dart';
import 'package:binarix/core/widgets/atoms/chunky_button.dart';
import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/plus_constraints.dart';
import 'package:binarix/features/game/domain/entities/board.dart';
import 'package:binarix/features/game/presentation/bloc/game_bloc.dart';
import 'package:binarix/features/game/presentation/bloc/game_event.dart';
import 'package:binarix/features/game/presentation/bloc/game_state.dart';
import 'package:binarix/features/game/presentation/widgets/board_widget.dart';
import 'package:binarix/features/daily_puzzle/presentation/widgets/daily_puzzle_card.dart';

/// Oyun kazanma ekranı — tamamlanan oturumun istatistiklerini ve
/// performansa göre dinamik başlık gösterir.
class GameWinPage extends StatefulWidget {
  final GameCompleted    state;
  final Board            board;
  final PlusConstraints? constraints;
  final bool             colorBlindMode;
  final bool             isDaily;
  /// Bu tamamlanmada bir streak milestone'una ulaşıldıysa 7 veya 30; yoksa null.
  final int?             streakMilestoneDays;

  const GameWinPage({
    super.key,
    required this.state,
    required this.board,
    this.constraints,
    required this.colorBlindMode,
    this.isDaily = false,
    this.streakMilestoneDays,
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

  /// Filigran yalnızca paylaşılan PNG'ye eklenir — canlı ekranda gösterilmez.
  /// Aksi halde skor panelinin arkasından sızıp render hatası gibi görünüyordu.
  bool _showWatermark = false;

  /// Bugün günlük bulmacayı çözen oyuncuların yüzde kaçından daha hızlı
  /// olunduğu (0-100). Firestore'a erişilemediyse veya örnek sayısı
  /// yetersizse null kalır — bu durumda mesaj hiç gösterilmez.
  int? _fasterThanPercent;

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

    unawaited(_runPostCelebrationPrompts());

    if (widget.isDaily) {
      unawaited(_loadSocialComparison());
    }
  }

  Future<void> _loadSocialComparison() async {
    final percent = await di
        .sl<SocialComparisonService>()
        .fasterThanPercentage(widget.state.session.elapsed.inSeconds);
    if (mounted && percent != null) {
      setState(() => _fasterThanPercent = percent);
    }
  }

  /// Kutlama animasyonları bittiğinde sırayla: (1) streak milestone modalı
  /// (varsa), (2) günlük hatırlatma izni diyaloğu (gerekiyorsa). İkisi aynı
  /// anda gösterilmesin diye art arda awaitlenir.
  ///
  /// Hatırlatma diyaloğu her kazanma sonrasında gösterilebilir (yalnızca
  /// günlükte değil) — yeni kullanıcı ilk zaferini normal bir bölümde
  /// yaşıyor ve opt-in için en iyi an bu. Sıklık [shouldShowSoftPrompt]
  /// tarafından sınırlanır: en fazla 2 kez, aralarında en az 7 gün.
  Future<void> _runPostCelebrationPrompts() async {
    if (widget.streakMilestoneDays != null) {
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      if (mounted) await _showStreakMilestoneDialog(widget.streakMilestoneDays!);
      await Future<void>.delayed(const Duration(milliseconds: 400));
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 2500));
    }
    if (mounted && di.sl<NotificationService>().shouldShowSoftPrompt) {
      await _showReminderPrompt();
    }
  }

  Future<void> _showStreakMilestoneDialog(int days) async {
    final l10n = AppLocalizations.of(context)!;
    final body = days >= 30
        ? l10n.streakMilestone30Body(days)
        : l10n.streakMilestone7Body(days);

    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title:   Text(l10n.streakMilestoneTitle),
        content: Text(body),
        actions: [
          AppButton(
            label: l10n.streakMilestoneButton,
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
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

  /// Kazanma ekranındaki "Reklamları Kaldır" bağlantısı — Ayarlar'daki
  /// akışın aynısı: onay diyaloğu → mağaza satın alma akışı → akış hiç
  /// başlatılamazsa hata diyaloğu. Satın almanın sonucu purchaseStream
  /// üzerinden asenkron gelir; reklamların kapanması mevcut
  /// [PurchaseService.onAdsRemoved] kablolamasıyla gerçekleşir.
  Future<void> _purchaseRemoveAds() async {
    final l10n = AppLocalizations.of(context)!;
    unawaited(FirebaseAnalytics.instance.logEvent(
      name: 'remove_ads_tapped',
      parameters: {'source': 'win_screen'},
    ));

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title:   Text(l10n.removeAdsConfirmTitle),
        content: Text(l10n.removeAdsConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text(l10n.removeAdsConfirmCta),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final launched = await PurchaseService.instance.buyRemoveAds();
    if (!launched && mounted) {
      final failL10n = AppLocalizations.of(context)!;
      await showDialog<void>(
        context: context,
        builder: (dialogCtx) => AlertDialog(
          title:   Text(failL10n.removeAdsFailedTitle),
          content: Text(failL10n.removeAdsFailedBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text(MaterialLocalizations.of(dialogCtx).okButtonLabel),
            ),
          ],
        ),
      );
    }
    // Satın alma (özellikle restore) bu arada tamamlandıysa bağlantı
    // bir sonraki build'de gizlenir.
    if (mounted) setState(() {});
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

      // Filigranı yalnızca yakalama anında göster; bir sonraki frame'i
      // bekleyip canlı ekrana hiç yansımadan PNG'ye eklenmesini sağla.
      setState(() => _showWatermark = true);
      await WidgetsBinding.instance.endOfFrame;

      final image = await _screenshotController.capture(
        pixelRatio: mounted ? MediaQuery.of(context).devicePixelRatio : 1.5,
      );

      if (mounted) setState(() => _showWatermark = false);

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
      if (mounted) {
        setState(() {
          _isSharing     = false;
          _showWatermark = false;
        });
      }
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
          child: Stack(
            children: [
              Column(
                children: [
                  // ── Başarı Kartı — kalan alanı doldurur, kaydırma yok ──────
                  Expanded(
                    child: Screenshot(
                      controller: _screenshotController,
                      child: _buildShareCard(context, l10n, title, mm, ss),
                    ),
                  ),

                  const SizedBox(height: AppConstants.spacingM),

              // ── Yeni Oyun Butonu — içinde seviye ilerleme çizgisi ──────
              _NewGameButton(
                label:         l10n.playAgain,
                levelLabel:    levelLabel,
                levelProgress: levelProgress,
                level:         levelInfo.level,
                onTap: () {
                  final bloc = context.read<GameBloc>();
                  Navigator.pop(context);
                  unawaited(AdService.instance.recordGameStarted());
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

              // ── "Reklamları Kaldır" bağlantısı — kullanıcının en mutlu
              // anında, göze batmayan küçük bir metin bağlantısı olarak.
              if (!PurchaseService.instance.adsRemoved)
                Center(
                  child: TextButton.icon(
                    onPressed: _purchaseRemoveAds,
                    icon: Icon(
                      Icons.block_rounded,
                      size: 16,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? ColorTokens.onSurfaceVariantDk
                          : ColorTokens.onSurfaceVariant,
                    ),
                    label: Text(
                      l10n.removeAdsTitle,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? ColorTokens.onSurfaceVariantDk
                            : ColorTokens.onSurfaceVariant,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: 2400.ms),
                ],
              ),

              // ── Confetti — layout yüksekliği almaz, kartın üstüne yağar ──
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: SizedBox(
                    height: 160,
                    child: Lottie.asset(
                      'assets/animations/confetti.json',
                      repeat: false,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.star, size: 60, color: Colors.amber),
                    ),
                  ),
                ),
              ),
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
    // Açık temada kart, krem zemin üzerinde net ayrışsın diye beyaz yüzey
    // kullanır (mavi değil). Koyu temada koyu gradyan korunur.
    final cardColor = isDark ? const Color(0xFF1A1A1A) : ColorTokens.surface;

    // İçerik renkleri: koyu temada beyaz, açık temada koyu metin.
    final onCard       = isDark ? Colors.white : ColorTokens.onSurface;
    final onCardMuted  = isDark
        ? Colors.white.withValues(alpha: 0.7)
        : ColorTokens.onSurfaceVariant;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: Spacing.brXl,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end:   Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF1A1A1A), Color(0xFF0D0D0D)]
              : [cardColor, cardColor],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.10),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Watermark — sadece paylaşım PNG'sinde görünür, canlı ekranda
          // skor panelinin arkasından sızıp render hatası gibi görünmesin.
          if (_showWatermark)
          Positioned(
            right: -15,
            bottom: -10,
            child: Opacity(
              opacity: 0.12,
              child: Row(
                children: [
                  Image.asset('assets/icon.png', width: 50, height: 50),
                  const SizedBox(width: 4),
                  Text('Binarix',
                      style: TextStyle(
                          color: onCard,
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
              children: [
                ScaleTransition(
                  scale: _titleScale,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: onCard,
                      shadows: isDark
                          ? [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.5),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.spacingL),
                // Tahta kalan boşluğu doldurur ve kare olarak ortalanır —
                // her grid boyutunda (4×4…10×10) karta sığar, kaydırma gerekmez.
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1.0,
                      child: BoardWidget(
                        board:          widget.board,
                        constraints:    widget.constraints,
                        colorBlindMode: widget.colorBlindMode,
                        interactive:    false,
                        shrinkToFit:    true,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.spacingL),
                Container(
                  padding: const EdgeInsets.all(AppConstants.spacingM),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.black.withValues(alpha: 0.04),
                    borderRadius: Spacing.brLg,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatItem(l10n.time,  '$mm:$ss', onCard, onCardMuted, isDark),
                      _StatItem(l10n.score, '${widget.state.score}', onCard, onCardMuted, isDark),
                      _StatItem(l10n.hint,  '${widget.state.session.hintsUsed}', onCard, onCardMuted, isDark),
                    ],
                  ),
                ),
                if (widget.isDaily && _fasterThanPercent != null) ...[
                  const SizedBox(height: AppConstants.spacingM),
                  Text(
                    l10n.socialComparisonFasterThan(_fasterThanPercent!),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color:      onCardMuted,
                      fontSize:   13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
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
  final int          level;
  final VoidCallback onTap;

  const _NewGameButton({
    required this.label,
    required this.levelLabel,
    required this.levelProgress,
    required this.level,
    required this.onTap,
  });

  @override
  State<_NewGameButton> createState() => _NewGameButtonState();
}

class _NewGameButtonState extends State<_NewGameButton> {
  static const double _edgeDepth = 3;

  bool _pressed = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface   = isDark ? ColorTokens.primaryDk : ColorTokens.primary;
    final edge      = isDark ? ColorTokens.primaryDarkDk : ColorTokens.primaryDark;
    final onSurface = isDark ? ColorTokens.onPrimaryDk : ColorTokens.onPrimary;

    // Ana ekrandaki "İD ile aç" kartının seviye çubuğuyla aynı renk
    // mantığı — her seviye için sabit, ardışık seviyeler arasında belirgin
    // farklılık garantili bir ton; çubuk dolarken açıktan koyuya akar.
    final levelBarColor      = DailyPuzzleCard.levelColor(widget.level, isDark: isDark);
    final levelBarColorLight = DailyPuzzleCard.levelColorLight(widget.level, isDark: isDark);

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
        decoration: BoxDecoration(color: edge, borderRadius: Spacing.brXl),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          curve: Curves.easeOut,
          margin: EdgeInsets.only(bottom: _pressed ? 0 : _edgeDepth),
          padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: 14),
          decoration: BoxDecoration(color: surface, borderRadius: Spacing.brXl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.label,
                textAlign: TextAlign.center,
                style: AppTextStyles.buttonLabel.copyWith(color: onSurface, fontSize: 22),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: Spacing.brPill,
                child: Container(
                  height: 5,
                  width:  double.infinity,
                  color:  onSurface.withValues(alpha: 0.30),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final progress  = widget.levelProgress.clamp(0.0, 1.0);
                      final fullWidth = constraints.maxWidth;
                      return ClipRect(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: SizedBox(
                            width: fullWidth * progress,
                            child: OverflowBox(
                              alignment: Alignment.centerLeft,
                              minWidth: fullWidth,
                              maxWidth: fullWidth,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [levelBarColorLight, levelBarColor],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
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
  final Color  valueColor;
  final Color  labelColor;
  final bool   withShadow;
  const _StatItem(
    this.label,
    this.value,
    this.valueColor,
    this.labelColor,
    this.withShadow,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,
            style: TextStyle(
                color: labelColor,
                fontSize: 11,
                shadows: withShadow
                    ? [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 4,
                        ),
                      ]
                    : null)),
        Text(value,
            style: TextStyle(
                color: valueColor,
                fontSize: 15,
                fontWeight: FontWeight.bold,
                shadows: withShadow
                    ? [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.4),
                          blurRadius: 6,
                        ),
                      ]
                    : null)),
      ],
    );
  }
}
