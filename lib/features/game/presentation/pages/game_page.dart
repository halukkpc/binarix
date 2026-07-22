import 'dart:async';
import 'dart:ui';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/app/routes.dart';
import 'package:binarix/core/constants/app_constants.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/core/ads/ad_service.dart';
import 'package:binarix/core/ads/banner_ad_widget.dart';
import 'package:binarix/core/ads/purchase_service.dart';
import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/services/audio_service.dart';
import 'package:binarix/core/services/daily_puzzle_service.dart';
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/services/hint_wallet_service.dart';
import 'package:binarix/core/services/notification_service.dart';
import 'package:binarix/core/services/social_comparison_service.dart';
import 'package:binarix/features/achievements/presentation/cubit/achievement_cubit.dart';
import 'package:binarix/features/achievements/presentation/widgets/achievement_toast.dart';
import 'package:binarix/features/achievements/presentation/widgets/level_up_toast.dart';
import 'package:binarix/core/widgets/atoms/app_button.dart';
import 'package:binarix/core/widgets/binarix_scaffold.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:binarix/features/settings/presentation/cubit/settings_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:binarix/features/game/presentation/widgets/timer_widget.dart';
import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/game/domain/entities/game_session.dart';
import 'package:binarix/features/game/domain/entities/session_slot.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';
import 'package:binarix/features/game/domain/services/board_violation_scanner.dart';
import 'package:binarix/features/game/presentation/bloc/game_bloc.dart';
import 'package:binarix/features/game/presentation/bloc/game_event.dart';
import 'package:binarix/features/game/presentation/bloc/game_state.dart';
import 'package:binarix/features/game/presentation/widgets/board_widget.dart';
import 'package:binarix/features/game/presentation/pages/game_win_page.dart';

class GamePage extends StatelessWidget {
  final int      gridSize;
  final String   difficulty;
  final int?     seed;
  final GameMode gameMode;
  /// true → kaydedilmiş oturumu yükle; diğer alanlar kullanılmaz.
  final bool     resume;
  /// true → günlük bulmaca modunda başlatıldı.
  final bool     isDaily;
  /// true → ID ile açılan bulmaca.
  final bool     isFromId;

  const GamePage({
    super.key,
    this.gridSize   = 0,
    this.difficulty = 'medium',
    this.seed,
    this.gameMode  = GameMode.classic,
    this.resume    = false,
    this.isDaily   = false,
    this.isFromId  = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<GameBloc>(
      create: (_) {
        final bloc = di.sl<GameBloc>();
        if (resume) {
          final slot = isDaily  ? SessionSlot.daily
                     : isFromId ? SessionSlot.id
                     : SessionSlot.difficulty;
          bloc.add(ResumeGame(slot: slot));
        } else {
          // Reklam aralığı sayacı oyun BAŞLANGICINDA artar — yarıda
          // bırakılan oyunlar da sayılır (bkz. AdService.recordGameStarted).
          unawaited(AdService.instance.recordGameStarted());
          bloc.add(StartGame(
            gridSize:   gridSize,
            difficulty: TakuzuDifficulty.values.byName(difficulty),
            seed:       seed,
            gameMode:   gameMode,
            isDaily:    isDaily,
            isFromId:   isFromId,
          ));
        }
        return bloc;
      },
      child: _GameView(isDaily: isDaily, isFromId: isFromId),
    );
  }
}

class _GameActionButton extends StatelessWidget {
  final IconData      icon;
  final String        label;
  final VoidCallback? onTap;
  final int?          count;

  const _GameActionButton({
    required this.icon,
    required this.label,
    this.onTap,
    this.count,
  });

  @override
  Widget build(BuildContext context) {
    final isDark   = Theme.of(context).brightness == Brightness.dark;
    final isActive = onTap != null;

    final activeColor   = isDark ? ColorTokens.primaryDk : ColorTokens.primary;
    final inactiveColor = isDark ? ColorTokens.onSurfaceVariantDk : ColorTokens.onSurfaceVariant;
    final color         = isActive ? activeColor : inactiveColor.withValues(alpha: 0.38);
    final badgeBg       = isDark ? ColorTokens.surfaceDk : ColorTokens.surface;
    final onPrimaryColor = isDark ? ColorTokens.onPrimaryDk : ColorTokens.onPrimary;

    return InkWell(
      onTap: onTap == null
          ? null
          : () {
              HapticService.instance.selectionClick();
              onTap!();
            },
      borderRadius: Spacing.brPill,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width:  52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: badgeBg,
                  shape: BoxShape.circle,
                  boxShadow: isActive ? Spacing.chipShadow : null,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              if (count != null && count! > 0)
                Positioned(
                  top: -2,
                  right: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: activeColor,
                      borderRadius: Spacing.brPill,
                      boxShadow: Spacing.chipShadow,
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        color: onPrimaryColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Spacing.xs),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _GameView extends StatefulWidget {
  final bool isDaily;
  final bool isFromId;
  const _GameView({this.isDaily = false, this.isFromId = false});

  @override
  State<_GameView> createState() => _GameViewState();
}

class _GameViewState extends State<_GameView> with WidgetsBindingObserver {
  /// Günlük tamamlanma yalnızca ilk GameCompleted'da işaretlenir.
  /// "Tekrar Oyna" sonraki oyunları günlük olarak saymaz.
  bool _dailyPending = true;

  /// Zen modu — sayaç, tuşlar, sesler ve görsel efektler kapanır; sakin
  /// bir çözüm ortamı oluşur. Yalnızca bu ekrana özel, kalıcı değildir.
  bool _zenMode = false;

  /// "Hataları Göster" sonucu — tahtanın altında "n hata bulundu" mesajı
  /// birkaç saniyeliğine gösterilir, sonra otomatik kaybolur.
  int?   _errorFoundCount;
  Timer? _errorMsgTimer;

  /// Her "Hataları Göster" basışında artar; tahta aynı kalsa bile sallanma
  /// vurgusunun yeniden oynamasını sağlar (kullanıcı sınırsız tekrar basabilir).
  int _showErrorsNonce = 0;

  /// Bulmaca biter bitmez tahtada birkaç saniyelik gökkuşağı dalga kutlaması
  /// gösterilir; bu süre dolunca klasik kazanma ekranına geçilir.
  bool _celebrating = false;
  static const _celebrationDuration = Duration(milliseconds: 1800);

  /// Bu tamamlanmada bir streak milestone'una ulaşıldıysa (7 veya 30),
  /// kazanma ekranında gösterilecek modal için saklanır.
  int? _pendingStreakMilestoneDays;

  /// Kutlama sırasında geri tuşuyla çıkış başladı — reklam PopScope
  /// üzerinden gösteriliyor. Gecikmeli kutlama callback'i bu bayrağı
  /// görünce kazanma ekranını açmaz; aksi halde reklam ekranın üstündeyken
  /// ikinci bir akış başlar ve pop hedefi şaşar.
  bool _popExitInProgress = false;

  // dispose() sırasında context.read güvensiz olduğundan bloc referansını
  // initState/didChangeDependencies'te saklıyoruz.
  late GameBloc _bloc;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _bloc = context.read<GameBloc>();
  }

  @override
  void dispose() {
    // Geri tuşu ile tamamlanmadan çıkılan oyunu da kaydet — "Devam Et"
    // yalnızca app-pause'a değil, normal navigasyona da güvenilir olsun.
    final state = _bloc.state;
    if (state is GameInProgress) {
      unawaited(di.sl<GameRepository>().saveSession(state.session));
    }
    // Günlük bulmaca tamamlanmadan sayfadan çıkılıyorsa (geri tuşu, hata vb.)
    // aktif oturum bayrağını temizle — aksi hâlde başka oyunlar "günlük" sayılır.
    if (widget.isDaily && _dailyPending) {
      unawaited(di.sl<DailyPuzzleService>().clearActiveDailySession());
    }
    // Zen modunda çıkılsa bile ses susturmasını geri al — başka ekranlarda
    // ses kullanıcının tercihine göre çalışmaya devam etsin.
    AudioService.instance.setZenMuted(false);
    _errorMsgTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _toggleZenMode() {
    setState(() => _zenMode = !_zenMode);
    AudioService.instance.setZenMuted(_zenMode);
    // Zen moduna girerken/çıkarken tek bir hafif dokunsal geri bildirim;
    // moda girildiyse sessizlik için haptik vermeyiz.
    if (!_zenMode) HapticService.instance.selectionClick();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // `mounted` bu State'in kendi durumunu yansıtır; _bloc ondan ayrı bir
    // nesne olduğundan, sayfa kapanırken (örn. oyun bitip otomatik pop
    // olurken) lifecycle callback'i bloc zaten close() edildikten SONRA
    // tetiklenebilir. isClosed kontrolü olmadan add() çağrısı
    // "Bad state: Cannot add new events after calling close" ile çöküyordu.
    if (mounted && !_bloc.isClosed) {
      if (state == AppLifecycleState.paused) {
        // Uygulama arka plana geçti — mevcut oturumu kaydet
        _bloc.add(const GamePaused());
      } else if (state == AppLifecycleState.resumed) {
        _bloc.add(const GameResumed());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GameBloc, GameState>(
      listenWhen: (previous, current) =>
          // GameCompleted'da previous guard'ı: "Tekrar Oyna" gibi durumda
          // aynı state tekrar emit edilse dahi dialog iki kez açılmaz.
          (current is GameCompleted && previous is! GameCompleted) ||
          current is GameError,
      listener: (context, state) async {
        if (state is GameCompleted) {
          setState(() => _celebrating = true);
          // Başarı sesi, tahtadaki gökkuşağı dalgası başlar başlamaz çalar
          // (satır/sütun tamamlama sesinin ardından, üst üste binmeden).
          AudioService.instance.playPuzzleComplete();
          _logWinAnalytics(state);
          _triggerAchievements(context, state);
          // Günlük bulmacayı tamamlandı olarak işaretle —
          // _dailyPending ile yalnızca ilk tamamlanmada çalışır.
          // markAndClearSession: mark bittikten SONRA clear çalışır (sıra garantisi).
          // Streak güncellemesi GameWinPage açılmadan ÖNCE awaitlenir —
          // aksi halde milestone modalının gösterileceği an kaçırılabilir.
          if (widget.isDaily && _dailyPending) {
            _dailyPending = false;
            final streak = await di.sl<DailyPuzzleService>().markAndClearSession();
            unawaited(FirebaseAnalytics.instance.logEvent(
              name: 'daily_completed',
              parameters: {'streak': streak.current},
            ));
            if (!mounted) return;
            _pendingStreakMilestoneDays =
                await _handleStreakMilestone(streak.previous, streak.current);
            if (!context.mounted) return;
            // Sosyal kıyaslama: çözüm süresini anonim olarak kaydet —
            // ağ çağrısı olduğundan akışı bloklamadan fire-and-forget yapılır.
            unawaited(di.sl<SocialComparisonService>()
                .recordTime(state.session.elapsed.inSeconds));
            // Hatırlatma bildirimi açıksa, metnini güncel streak sayısıyla
            // yenile — kullanıcı bugün oynadığı için bozulma riski yok.
            final notifications = di.sl<NotificationService>();
            if (notifications.isReminderEnabled) {
              final reminderL10n = AppLocalizations.of(context)!;
              unawaited(notifications.refreshReminderContent(
                title: reminderL10n.dailyReminderNotificationTitle,
                body:  reminderL10n.dailyReminderNotificationBodyStreak(streak.current),
              ));
            }
          }
          // Tahtada birkaç saniye gökkuşağı dalgası oynat, sonra klasik
          // kazanma ekranına geç.
          Future.delayed(_celebrationDuration, () {
            if (!mounted || _popExitInProgress) return;
            setState(() => _celebrating = false);
            if (context.mounted) _showCompletionDialog(context, state);
          });
        } else if (state is GameError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
          // Hata durumunda da aktif oturum bayrağını temizle.
          // Aksi hâlde menüdeki "Devam Et" başka oyunu "günlük" sayabilir.
          if (widget.isDaily) {
            unawaited(di.sl<DailyPuzzleService>().clearActiveDailySession());
          }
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

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            // Geri tuşu → session'ı bekleyerek kaydet, sonra pop yap.
            if (state is GameInProgress) {
              await di.sl<GameRepository>().saveSession(state.session);
              if (context.mounted) Navigator.of(context).pop();
              return;
            }
            // Kutlama animasyonu sırasında çıkış — kazanma ekranındaki
            // geçiş reklamı henüz tetiklenmedi. Sırası gelen reklam varsa
            // burada gösterilir; aksi halde kutlama penceresinde geri
            // tuşuna basmak reklamı tamamen atlamanın bir yolu olurdu.
            if (state is GameCompleted && _celebrating) {
              if (_popExitInProgress) return; // çift geri tuşu koruması
              _popExitInProgress = true;
              await AdService.instance.showInterstitial(onDismissed: () {
                if (context.mounted) Navigator.of(context).pop();
              });
              return;
            }
            if (context.mounted) Navigator.of(context).pop();
          },
          child: BinarixScaffold(
          title: l10n.appTitle,
          actions: [
            if (state is GameInProgress) ...[
              IconButton(
                icon: Icon(_zenMode
                    ? Icons.self_improvement_rounded
                    : Icons.self_improvement_outlined),
                tooltip: l10n.zenModeTooltip,
                color: _zenMode
                    ? (Theme.of(context).brightness == Brightness.dark
                        ? ColorTokens.primaryDk
                        : ColorTokens.primary)
                    : null,
                onPressed: _toggleZenMode,
              ),
              // Zen modunda info tuşu gizlenir; yerine aynı genişlikte
              // görünmez bir yer tutucu konur ki zen tuşunun konumu kaymasın.
              if (!_zenMode)
                IconButton(
                  icon:    const Icon(Icons.info_outline_rounded),
                  tooltip: l10n.infoTooltip,
                  onPressed: () {
                    HapticService.instance.selectionClick();
                    _showInfoDialog(context, state.session);
                  },
                )
              else
                const SizedBox(width: kMinInteractiveDimension),
            ],
          ],
          body: _buildBody(context, state),
        ),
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

    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (prev, curr) =>
          prev.colorBlindMode != curr.colorBlindMode ||
          prev.showTimer      != curr.showTimer      ||
          prev.hapticEnabled  != curr.hapticEnabled,
      builder: (context, settings) => SafeArea(
        child: Column(
          children: [
            // 1. SAYAÇ (Timer): En üstte ve tam ortalanmış
            const SizedBox(height: Spacing.md),
            if (settings.showTimer && !_zenMode)
              Center(child: TimerWidget(elapsed: session.elapsed)),

            // 2. OYUN TAHTASI: Ortada, esnek alan kaplar (overflow'u önler)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(Spacing.md),
                child: Center(
                  child: BoardWidget(
                    board:          board,
                    interactive:    state is GameInProgress,
                    constraints:    session.constraints,
                    colorBlindMode: settings.colorBlindMode,
                    // Zen modunda hata vurgusu gösterilmez.
                    violatingRows:  _zenMode ? const {} : session.violatingRows,
                    violatingCols:  _zenMode ? const {} : session.violatingCols,
                    violationNonce: _showErrorsNonce,
                    hapticEnabled:  settings.hapticEnabled && !_zenMode,
                    zenMode:        _zenMode,
                    hintCell:       session.lastHintCell,
                    hintNonce:      session.hintNonce,
                    celebrate:      _celebrating,
                  ),
                ),
              ),
            ),

            // 3. MESAJ PANELİ: İpucu ya da hata taraması sonucu (Butonların üzerinde)
            // Zen modunda gösterilmez.
            if (!_zenMode && state is GameInProgress && _errorFoundCount != null)
              _ErrorCountPanel(count: _errorFoundCount!),

            // 4. BUTONLAR: Alt kısımda yatay sıra — zen modunda gizlenir.
            if (!_zenMode && state is GameInProgress)
              Padding(
                padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.lg),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _GameActionButton(
                      icon: Icons.lightbulb_outline,
                      label: l10n.hint,
                      onTap: () => _onHintTapped(context, session.hintsUsed),
                      count: session.hintsUsed,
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
                    _GameActionButton(
                      icon: Icons.error_outline_rounded,
                      label: l10n.showErrors,
                      onTap: () => _onShowErrorsTapped(context, session),
                    ),
                  ],
                ),
              ),

            // 5. BANNER: En altta — oyun süresi boyunca pasif envanter.
            // Zen modu dahil her modda görünür; aksi halde tek dokunuşla
            // reklamsız oynama yolu açılmış olurdu.
            const BannerAdWidget(),
          ],
        ),
      ),
    );
  }

  Future<void> _showInfoDialog(BuildContext context, GameSession session) async {
    final bloc         = context.read<GameBloc>();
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

    // ── Zorluk etiketi ───────────────────────────────
    final diffLabel = switch (session.difficulty.name) {
      'easy'   => l10n.easy,
      'medium' => l10n.medium,
      'hard'   => l10n.hard,
      'expert' => l10n.expert,
      _        => session.difficulty.name,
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

                const SizedBox(height: AppConstants.spacingL),
                AppButton(
                  label: l10n.infoPanelOk,
                  onTap: () => Navigator.pop(ctx),
                  size: ButtonSize.large,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (context.mounted) bloc.add(const GameResumed());
  }
  Future<void> _confirmReset(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title:   Text(l10n.reset),
        content: Text(l10n.resetConfirmMessage),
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
    // context.read'i async öncesinde al
    final cubit = context.read<AchievementCubit>();
    // Bulmaca tamamlandı — yalnızca bu slotun kaydını temizle
    final slot = widget.isDaily  ? SessionSlot.daily
               : widget.isFromId ? SessionSlot.id
               : SessionSlot.difficulty;
    await di.sl<GameRepository>().clearSavedSession(slot: slot);
    final s = state.session;
    final result = await cubit.checkAfterGame(
      gridSize:   s.gridSize,
      difficulty: s.difficulty,
      elapsed:    s.elapsed,
      hintsUsed:  s.hintsUsed,
      errorCount: s.errorCount,
      undoCount:  s.undoCount,
      gameMode:   s.gameMode,
    );
    final unlocked    = result.unlocked;
    final leveledUpTo = result.leveledUpTo;
    if (!context.mounted || (unlocked.isEmpty && leveledUpTo == null)) {
      return;
    }
    // Kazanma ekranı açılıp giriş animasyonu (başlık + buton fade-in)
    // yerleşsin diye yeterince bekle — aksi halde başarım banner'ı kartın
    // üstüyle aynı anda belirip çakışıyordu.
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (!context.mounted) return;
    // Seviye atlama, genel ilerlemeyi gösterdiği için önce gösterilir.
    if (leveledUpTo != null) {
      LevelUpToast.show(context, leveledUpTo);
      await Future<void>.delayed(const Duration(milliseconds: 3200));
    }
    for (final achievement in unlocked) {
      if (!context.mounted) break;
      AchievementToast.show(context, achievement);
      await Future<void>.delayed(const Duration(milliseconds: 3200));
    }
  }

  /// Streak tam olarak 7 veya 30'a ulaştıysa (önceki değer eşiğin altında,
  /// yeni değer eşikte/üstünde) ödülü uygular ve Firebase Analytics'e
  /// `streak_milestone` eventini gönderir. Hangi eşiğe ulaşıldığını (7 veya
  /// 30) döndürür — kazanma ekranında modal göstermek için kullanılır.
  Future<int?> _handleStreakMilestone(int previous, int current) async {
    int? reachedDays;
    if (previous < 30 && current >= 30) {
      await di.sl<AchievementCubit>().unlockByTitleKey('achievement_61_title');
      reachedDays = 30;
    } else if (previous < 7 && current >= 7) {
      await di.sl<HintWalletService>().addCredits(3);
      reachedDays = 7;
    }
    if (reachedDays != null) {
      unawaited(FirebaseAnalytics.instance.logEvent(
        name: 'streak_milestone',
        parameters: {'days': reachedDays},
      ));
    }
    return reachedDays;
  }

  /// Her kazanmada `game_win`, kullanıcının ilk kazanmasında bir kez de
  /// `first_win` eventini gönderir. `first_open → tutorial_complete →
  /// first_win → D1 dönüş` retention hunisinin ölçülebilmesi için gerekli.
  void _logWinAnalytics(GameCompleted state) {
    final prefs = di.sl<SharedPreferences>();
    if (!(prefs.getBool('analytics_first_win_logged') ?? false)) {
      unawaited(prefs.setBool('analytics_first_win_logged', true));
      unawaited(FirebaseAnalytics.instance.logEvent(name: 'first_win'));
    }
    final s = state.session;
    unawaited(FirebaseAnalytics.instance.logEvent(
      name: 'game_win',
      parameters: {
        'grid_size':  s.gridSize,
        'difficulty': s.difficulty.name,
        'game_mode':  s.gameMode.name,
        'is_daily':   widget.isDaily ? 1 : 0,
        'seconds':    s.elapsed.inSeconds,
      },
    ));
  }

  void _onShowErrorsTapped(BuildContext context, GameSession session) {
    final count = scanBoardViolations(session.board).length;
    if (count == 0) {
      final l10n = AppLocalizations.of(context)!;
      setState(() => _errorFoundCount = null);
      _errorMsgTimer?.cancel();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:  Text(l10n.showErrorsNoneFound),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    // Sallanma vurgusunu (gerekirse aynı tahtada bile) yeniden tetikle ve
    // "n hata bulundu" mesajını birkaç saniyeliğine göster.
    setState(() {
      _showErrorsNonce++;
      _errorFoundCount = count;
    });
    _errorMsgTimer?.cancel();
    _errorMsgTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _errorFoundCount = null);
    });
    context.read<GameBloc>().add(const ErrorsCheckRequested());
  }

  void _onHintTapped(BuildContext context, int hintsUsed) {
    if (PurchaseService.instance.adsRemoved || hintsUsed < 3) {
      context.read<GameBloc>().add(const HintRequested());
      return;
    }
    // Ücretsiz hak bitti — streak milestone'undan kazanılan bonus ipucu
    // kredisi varsa reklam izletmeden onu kullan.
    final wallet = di.sl<HintWalletService>();
    if (wallet.balance > 0) {
      unawaited(wallet.consumeCredit());
      context.read<GameBloc>().add(const HintRequested());
    } else {
      _showRewardedDialog(context);
    }
  }

  Future<void> _showRewardedDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.rewardedAdDialogTitle),
        content: Text(l10n.rewardedAdDialogBody),
        actions: [
          TextButton(
            onPressed: () {
              HapticService.instance.selectionClick();
              Navigator.of(ctx).pop(false);
            },
            child: Text(l10n.rewardedAdDialogCancel),
          ),
          FilledButton.icon(
            onPressed: AdService.instance.isRewardedReady
                ? () {
                    HapticService.instance.selectionClick();
                    Navigator.of(ctx).pop(true);
                  }
                : null,
            icon: AdService.instance.isRewardedReady
                ? const Icon(Icons.play_circle_outline, size: 18)
                : const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
            label: Text(AdService.instance.isRewardedReady
                ? l10n.rewardedAdDialogWatch
                : l10n.rewardedAdLoading),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    AdService.instance.showRewarded(
      onRewarded: () {
        if (context.mounted) {
          context.read<GameBloc>().add(const HintRequested());
        }
      },
      onFailed: () {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.rewardedAdFailed),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
    );
  }

  void _showCompletionDialog(BuildContext context, GameCompleted state) {
    final settingsState = context.read<SettingsCubit>().state;
    final bloc          = context.read<GameBloc>();

    void navigateToWin() {
      if (!context.mounted) return;
      Navigator.of(context).push(
        AppRoutes.fadeRoute<void>(
          const RouteSettings(),
          (_) => BlocProvider.value(
            value: bloc,
            child: GameWinPage(
              state:               state,
              board:               state.session.board,
              constraints:         state.session.constraints,
              colorBlindMode:      settingsState.colorBlindMode,
              isDaily:             widget.isDaily,
              streakMilestoneDays: _pendingStreakMilestoneDays,
            ),
          ),
        ),
      );
    }

    AdService.instance.showInterstitial(onDismissed: navigateToWin);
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
                onPressed: () {
                  HapticService.instance.selectionClick();
                  onCopy();
                },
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

class _ErrorCountPanel extends StatelessWidget {
  const _ErrorCountPanel({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n    = AppLocalizations.of(context)!;
    final isDark  = Theme.of(context).brightness == Brightness.dark;

    final bgColor   = isDark ? ColorTokens.errorContainerDk : ColorTokens.errorContainer;
    final iconColor = isDark ? ColorTokens.errorDk : ColorTokens.error;
    final textColor = isDark ? ColorTokens.onSurfaceDk : ColorTokens.onSurface;

    final message = l10n.errorsFoundCount(count);

    return Padding(
      padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.sm),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: Spacing.brLg,
          boxShadow: Spacing.cardShadow,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline_rounded, size: 18, color: iconColor),
            const SizedBox(width: Spacing.sm),
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.bodyMedium.copyWith(
                  color:      textColor,
                  fontWeight: FontWeight.w600,
                  height:     1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

