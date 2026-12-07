import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/app/routes.dart';
import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/extensions/difficulty_extensions.dart';
import 'package:binarix/core/services/daily_puzzle_service.dart';
import 'package:binarix/core/services/notification_service.dart';
import 'package:binarix/core/services/puzzle_id_service.dart';
import 'package:binarix/core/theme/paper.dart';
import 'package:binarix/core/widgets/paper/paper_mini_board.dart';
import 'package:binarix/core/widgets/paper/paper_widgets.dart';
import 'package:binarix/engine/game_mode.dart';
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/features/game/domain/entities/board.dart';
import 'package:binarix/features/game/domain/entities/game_session.dart';
import 'package:binarix/features/game/domain/entities/session_slot.dart';
import 'package:binarix/features/game/domain/repositories/game_repository.dart';
import 'package:binarix/features/tutorial/tutorial_bloc.dart';
import 'package:binarix/features/tutorial/tutorial_event.dart';
import 'package:binarix/features/tutorial/tutorial_kind.dart';

/// Ana ekran ("Oyna") — günün bulmacası + yeni oyun.
class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  static const _gridSizes = [6, 8, 10, 12];
  static const _dailyGridSize = 6;
  static const _dailyDifficulty = TakuzuDifficulty.medium;

  GameMode _gameMode = GameMode.classic;
  int _gridSize = 6;
  GameSession? _savedSession;
  GameSession? _savedIdSession;
  // Synchronous ilk değer — ilk frame'de yanlış render + hızlı-tap race'i önler
  bool _isDailyCompleted  = di.sl<DailyPuzzleService>().isCompletedToday;
  bool _isDailyInProgress = di.sl<DailyPuzzleService>().isTodaySessionSaved;
  // Double-tap koruması: save+navigate async sırasında ikinci taba engel
  bool _isDailyNavigating = false;
  Board? _dailyPreview;
  int? _dailyPreviewSeed;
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _refreshMenuState();
  }

  Future<void> _refreshMenuState() async {
    // Oyun sayfasından dönüşte dispose() içindeki unawaited saveSession'ın
    // SharedPreferences'a yazmasına fırsat tanı (platform channel gecikmesi).
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final repo  = di.sl<GameRepository>();
    final daily = di.sl<DailyPuzzleService>();

    final diffSession  = await repo.loadSavedSession(slot: SessionSlot.difficulty);
    final dailySession = await repo.loadSavedSession(slot: SessionSlot.daily);
    final idSession    = await repo.loadSavedSession(slot: SessionSlot.id);

    if (!mounted) return;
    setState(() {
      _savedSession      = diffSession;
      _savedIdSession    = idSession;
      // Yalnızca BUGÜNÜN yarım kalmış bulmacası "Devam Et" yaptırır;
      // arşivden oynanan başka bir gün bu butonu etkilemez.
      _isDailyInProgress = dailySession != null && daily.isTodaySessionSaved;
      _isDailyCompleted  = daily.isCompletedToday;
      if (_isDailyInProgress) _dailyPreview = dailySession!.board;
    });
    _refreshReminderContent(daily);
    unawaited(_loadDailyPreview(daily, inProgress: _isDailyInProgress));
  }

  /// Günün bulmacasının küçük önizlemesi. Devam eden oturum varsa onun
  /// tahtası, tamamlandıysa çözüm, değilse boş bulmaca gösterilir.
  Future<void> _loadDailyPreview(DailyPuzzleService daily, {required bool inProgress}) async {
    if (inProgress) return;
    final seed = daily.todaySeed;
    if (_dailyPreview != null && _dailyPreviewSeed == seed && !_isDailyCompleted) return;
    try {
      final session = await di.sl<GameRepository>().generatePuzzle(
        gridSize:   _dailyGridSize,
        difficulty: _dailyDifficulty,
        seed:       seed,
      );
      if (!mounted) return;
      setState(() {
        _dailyPreviewSeed = seed;
        _dailyPreview = _isDailyCompleted ? _solvedBoard(session) : session.board;
      });
    } catch (_) {
      // Önizleme yalnızca süs; üretim hatası ekranı bozmamalı.
    }
  }

  /// Verilen hücreleri koruyup boşları çözümle doldurur (oyuncu rakamı olarak).
  Board _solvedBoard(GameSession s) {
    var b = s.board;
    for (var r = 0; r < b.size; r++) {
      for (var c = 0; c < b.size; c++) {
        if (b.cellAt(r, c).isEmpty) {
          b = b.setCell(r, c, s.solution.cellAt(r, c).copyWith(isGiven: false));
        }
      }
    }
    return b;
  }

  /// Hatırlatma bildirimi açıksa, metnini güncel streak durumuna göre yeniler.
  void _refreshReminderContent(DailyPuzzleService daily) {
    final notifications = di.sl<NotificationService>();
    if (!notifications.isReminderEnabled) return;
    final l10n = AppLocalizations.of(context)!;
    final body = daily.isStreakBroken
        ? l10n.dailyReminderNotificationBodyBroken
        : daily.currentStreak > 0
            ? l10n.dailyReminderNotificationBodyStreak(daily.currentStreak)
            : l10n.dailyReminderNotificationBody;
    unawaited(notifications.refreshReminderContent(
      title: l10n.dailyReminderNotificationTitle,
      body:  body,
    ));
  }

  void _continueGame({SessionSlot slot = SessionSlot.difficulty}) {
    Navigator.pushNamed(
      context,
      AppRoutes.game,
      arguments: {
        'resume':     true,
        'resumeSlot': slot.name,
        'isDaily':    slot == SessionSlot.daily,
        'isFromId':   slot == SessionSlot.id,
      },
    ).then((_) => _refreshMenuState());
  }

  void _startGame(int gridSize, TakuzuDifficulty difficulty, GameMode mode) {
    _guardedNavigate(
      () => Navigator.pushNamed(
        context,
        AppRoutes.game,
        arguments: {
          'gridSize':   gridSize,
          'difficulty': difficulty.name,
          'gameMode':   mode.name,
        },
      ).then((_) => _refreshMenuState()),
      sessionActive: _savedSession != null,
    );
  }

  /// [sessionActive] doğruysa kayıtlı oyunun silineceği uyarısını göster.
  Future<void> _guardedNavigate(VoidCallback action, {required bool sessionActive}) async {
    if (!sessionActive) {
      action();
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.discardSavedGameTitle),
        content: Text(l10n.discardSavedGameMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.newGame),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) action();
  }

  /// Günlük bulmaca: tamamlanmadıysa başlat/devam et, tamamlandıysa arşivi aç.
  void _onDailyTap() {
    if (_isDailyCompleted) {
      Navigator.pushNamed(context, AppRoutes.dailyPuzzleCalendar)
          .then((_) => _refreshMenuState());
    } else if (_isDailyInProgress) {
      _resumeDailyPuzzle();
    } else {
      _startDailyPuzzle();
    }
  }

  /// Bugünün yarım kalan bulmacasına devam eder. Aktif oturum bayrağı
  /// oyun ekranından çıkınca silindiği için önce yeniden kurulur — böylece
  /// bitirince doğru gün tamamlandı sayılır.
  Future<void> _resumeDailyPuzzle() async {
    if (_isDailyNavigating) return;
    _isDailyNavigating = true;
    final daily = di.sl<DailyPuzzleService>();
    await daily.saveActiveDailySession(daily.todaySeed);
    if (!mounted) {
      _isDailyNavigating = false;
      return;
    }
    await Navigator.pushNamed(
      context,
      AppRoutes.game,
      arguments: {
        'resume':     true,
        'resumeSlot': SessionSlot.daily.name,
        'isDaily':    true,
      },
    );
    _isDailyNavigating = false;
    _refreshMenuState();
  }

  Future<void> _startDailyPuzzle() async {
    if (_isDailyCompleted || _isDailyNavigating) return;
    _isDailyNavigating = true;

    final daily = di.sl<DailyPuzzleService>();
    final seed  = daily.todaySeed;

    // Seed'i BEKLEYEREK kaydet: routes.dart'taki resume path bu değeri okur.
    await daily.saveActiveDailySession(seed);

    if (!mounted) {
      _isDailyNavigating = false;
      return;
    }

    await Navigator.pushNamed(
      context,
      AppRoutes.game,
      arguments: {
        'gridSize':   _dailyGridSize,
        'difficulty': _dailyDifficulty.name,
        'gameMode':   GameMode.classic.name,
        'seed':       seed,
        'isDaily':    true,
      },
    );

    _isDailyNavigating = false;
    _refreshMenuState();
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
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: Text(l10n.goToPuzzle),
          ),
        ],
      ),
    );

    if (submitted == true && mounted) {
      _guardedNavigate(_submitPuzzleId, sessionActive: _savedIdSession != null);
    }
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
      'isFromId':   true,
    }).then((_) => _refreshMenuState());
  }

  // ── Yeni oyun sayfası ─────────────────────────────────

  Future<void> _openNewGameSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheet) => _NewGameSheet(
          mode: _gameMode,
          gridSize: _gridSize,
          onMode: (m) {
            setSheet(() {});
            setState(() => _gameMode = m);
            // Binarix+ ilk kez seçildiğinde eğiticiyi aç — TutorialBloc
            // `tutorial_plus_seen` tercihini kontrol ettiğinden tekrar açılmaz.
            if (m == GameMode.plus) {
              context.read<TutorialBloc>().add(const TutorialStarted(kind: TutorialKind.plus));
            }
          },
          onSize: (s) {
            setSheet(() {});
            setState(() => _gridSize = s);
          },
          onStart: (d) {
            Navigator.pop(sheetCtx);
            _startGame(_gridSize, d, _gameMode);
          },
          onOpenId: () {
            Navigator.pop(sheetCtx);
            _showPuzzleIdDialog();
          },
          sizes: _gridSizes,
          currentMode: () => _gameMode,
          currentSize: () => _gridSize,
        ),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n   = AppLocalizations.of(context)!;
    final p      = PaperPalette.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now    = DateTime.now();
    final dateLine = DateFormat('d MMMM EEEE', locale).format(now);

    // Yarım oyunlardan biri tek satırda gösterilir (önce zorluk seçilerek
    // açılan, yoksa ID ile açılan).
    final resume = _savedSession != null
        ? (session: _savedSession!, slot: SessionSlot.difficulty)
        : _savedIdSession != null
            ? (session: _savedIdSession!, slot: SessionSlot.id)
            : null;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, viewport) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: PaperMetrics.gutter),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: viewport.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 40),
                    PaperMasthead(title: l10n.appTitle, subtitle: dateLine),
                    const Spacer(),
                    const SizedBox(height: 28),
                    _DailySection(
                      preview: _dailyPreview,
                      completed: _isDailyCompleted,
                      inProgress: _isDailyInProgress,
                      onTap: _onDailyTap,
                    ),
                    const Spacer(),
                    const SizedBox(height: 28),
                    Container(height: 1, color: p.ink),
                    _HomeRow(
                      title: _sentence(l10n.newGame, locale),
                      icon: Icons.add,
                      onTap: _openNewGameSheet,
                    ),
                    Container(height: 1, color: p.ink),
                    if (resume != null)
                      _HomeRow(
                        title: _resumeLabel(l10n, resume.session),
                        icon: Icons.arrow_forward,
                        muted: true,
                        onTap: () => _continueGame(slot: resume.slot),
                      ),
                    const Spacer(flex: 2),
                    const SizedBox(height: 20),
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

/// "Yarım oyun · Zor 8×8" (Binarix+ ise sonuna eklenir).
String _resumeLabel(AppLocalizations l10n, GameSession s) {
  final n = s.gridSize;
  final plus = s.gameMode == GameMode.plus ? ' · Binarix+' : '';
  return '${l10n.unfinishedGame} · ${s.difficulty.localizedLabel(l10n)} $n×$n$plus';
}

/// "Yeni Oyun" → "Yeni oyun": tasarım cümle düzeni kullanıyor.
String _sentence(String s, String locale) {
  if (s.isEmpty) return s;
  final lower = locale.startsWith('tr')
      ? s.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase()
      : s.toLowerCase();
  return s[0] + lower.substring(1);
}

class _DailySection extends StatelessWidget {
  final Board? preview;
  final bool completed;
  final bool inProgress;
  final VoidCallback onTap;

  const _DailySection({
    required this.preview,
    required this.completed,
    required this.inProgress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n   = AppLocalizations.of(context)!;
    final p      = PaperPalette.of(context);
    final streak = di.sl<DailyPuzzleService>().currentStreak;

    final label = completed
        ? l10n.solvedToday
        : inProgress
            ? l10n.continueGame
            : l10n.startPuzzle;

    final meta = [
      l10n.todaysPuzzle,
      TakuzuDifficulty.medium.localizedLabel(l10n),
      if (streak > 0) l10n.streakDays(streak),
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(meta, textAlign: TextAlign.center, style: PaperText.monoStyle(p.muted, size: 12.5)),
        const SizedBox(height: 12),
        Center(
          child: SizedBox(
            width: 200,
            child: AspectRatio(
              aspectRatio: 1,
              child: preview == null
                  ? DecoratedBox(
                      decoration: BoxDecoration(
                        color: p.cell,
                        borderRadius: PaperMetrics.br,
                        border: Border.all(color: p.ink, width: PaperMetrics.border),
                      ),
                    )
                  : GestureDetector(
                      onTap: onTap,
                      child: PaperMiniBoard(board: preview!),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        PaperButton(
          label: label,
          onTap: onTap,
          filled: !completed,
          height: 52,
          trailingIcon: completed ? Icons.check : Icons.arrow_forward,
        ),
      ],
    );
  }
}

/// Ana ekranın alt kısmındaki ince çizgili satır ("Yeni oyun +").
class _HomeRow extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final bool muted;

  const _HomeRow({
    required this.title,
    required this.icon,
    required this.onTap,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = PaperPalette.of(context);
    final c = muted ? p.muted : p.ink;
    return PaperTap(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: muted ? 12 : 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: muted
                    ? PaperText.text(c, size: 14)
                    : PaperText.headline(c, size: 20),
              ),
            ),
            Icon(icon, color: c, size: muted ? 20 : 24),
          ],
        ),
      ),
    );
  }
}

class _NewGameSheet extends StatelessWidget {
  final GameMode mode;
  final int gridSize;
  final List<int> sizes;
  final ValueChanged<GameMode> onMode;
  final ValueChanged<int> onSize;
  final ValueChanged<TakuzuDifficulty> onStart;
  final VoidCallback onOpenId;
  final GameMode Function() currentMode;
  final int Function() currentSize;

  const _NewGameSheet({
    required this.mode,
    required this.gridSize,
    required this.sizes,
    required this.onMode,
    required this.onSize,
    required this.onStart,
    required this.onOpenId,
    required this.currentMode,
    required this.currentSize,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p    = PaperPalette.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final m = currentMode();
    final s = currentSize();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(PaperMetrics.gutter, 24, PaperMetrics.gutter, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(_sentence(l10n.newGame, locale),
                      style: PaperText.headline(p.ink, size: 30)),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.close, color: p.ink, size: 26),
                ),
              ],
            ),
            const SizedBox(height: 10),
            PaperRule(color: p.ink),
            const SizedBox(height: 18),
            Text(l10n.modeLabel, style: PaperText.strong(p.ink, size: 17)),
            const SizedBox(height: 10),
            PaperSegmented<GameMode>(
              values: GameMode.values,
              selected: m,
              onChanged: onMode,
              builder: (ctx, v, sel) => Text(
                v == GameMode.plus ? 'Binarix+' : 'Binarix',
                style: paperSegmentLabel(ctx, sel),
              ),
            ),
            const SizedBox(height: 18),
            Text(l10n.gridSize, style: PaperText.strong(p.ink, size: 17)),
            const SizedBox(height: 10),
            PaperSegmented<int>(
              values: sizes,
              selected: s,
              onChanged: onSize,
              builder: (ctx, v, sel) => Text('$v×$v', style: paperSegmentLabel(ctx, sel)),
            ),
            const SizedBox(height: 22),
            PaperSectionLabel(l10n.difficulty),
            for (final d in TakuzuDifficulty.values)
              PaperSettingRow(
                title: d.localizedLabel(l10n),
                subtitle: '$s×$s · ${m == GameMode.plus ? 'Binarix+' : 'Binarix'}',
                trailing: Icon(Icons.arrow_forward, color: p.ink, size: 22),
                onTap: () => onStart(d),
              ),
            const SizedBox(height: 14),
            Center(
              child: GestureDetector(
                onTap: onOpenId,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    l10n.dailyPuzzleOpenWithId,
                    style: PaperText.monoStyle(p.ink, size: 13).copyWith(
                      decoration: TextDecoration.underline,
                      decorationColor: p.ink,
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
}
