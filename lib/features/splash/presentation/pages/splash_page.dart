import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:binarix/app/routes.dart';
import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/engine/takuzu_difficulty.dart';
import 'package:binarix/engine/takuzu_generator.dart';
import 'package:binarix/features/tutorial/tutorial_manager.dart';

// Üretim başarısız olursa kullanılan yedek 4×4 geçerli ızgara
// (her satır/sütunda 2 sıfır + 2 bir, art arda 3 aynı değer yok,
// tekrarlayan satır/sütun yok).
const _fallbackGrid = [
  [0, 1, 0, 1],
  [1, 0, 1, 0],
  [0, 1, 1, 0],
  [1, 0, 0, 1],
];

const _blue     = Color(0xFF7BA7C4);
const _pink     = Color(0xFFC47B8F);
const _cream    = Color(0xFFF5EFE8);
const _textDark = Color(0xFF3A3028);

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<int> _cellOrder;
  late final List<List<int>> _grid;

  // ── Timeline (total 2500 ms) ──────────────────────────────────────────────
  // 0 – 950 ms  : grid cells appear (50 ms stagger × 15 gaps + 200 ms fade)
  // 950 – 1150  : pause before title
  // 1150 – 1500 : "Binarix" fade-in (350 ms)
  // 1500 – 1650 : pause before subtitle
  // 1650 – 2000 : "Binary Puzzle" fade-in (350 ms)
  // 2000 – 2500 : pause then navigate
  static const _total        = 2500;
  static const _cellStagger  = 50;   // ms between cell starts
  static const _cellDuration = 200;  // ms per cell animation
  static const _titleStart   = 1150;
  static const _titleEnd     = 1500;
  static const _subStart     = 1650;
  static const _subEnd       = 2000;

  @override
  void initState() {
    super.initState();

    final rng     = Random();
    _cellOrder    = List.generate(16, (i) => i)..shuffle(rng);

    // Her açılışta rastgele dolu bir 4×4 çözüm üret; başarısız olursa
    // (teorik olarak) sabit yedek ızgaraya düş.
    final generated = TakuzuGenerator().generate(
      size:       4,
      difficulty: TakuzuDifficulty.easy,
    );
    _grid = generated != null
        ? List.generate(4, (r) => List.generate(4, (c) => generated.solution.get(r, c)))
        : _fallbackGrid;

    _ctrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: _total),
    )..addStatusListener((s) {
        if (s == AnimationStatus.completed) _navigate();
      })
      ..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _navigate() async {
    if (!mounted) return;
    final mgr = TutorialManager(di.sl<SharedPreferences>());
    if (!mgr.isFirstLaunchShown) {
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.tutorialClassic,
        arguments: {'fromFirstLaunch': true},
      );
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.menu);
    }
  }

  // Returns an [0,1] animation for cell at display order `order`.
  Animation<double> _cellAnim(int order) {
    final start = (order * _cellStagger) / _total;
    final end   = (order * _cellStagger + _cellDuration) / _total;
    return CurvedAnimation(
      parent: _ctrl,
      curve:  Interval(start, end.clamp(0.0, 1.0), curve: Curves.easeOutCubic),
    );
  }

  Animation<double> get _titleAnim => CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(
          _titleStart / _total,
          _titleEnd / _total,
          curve: Curves.easeOut,
        ),
      );

  Animation<double> get _subAnim => CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(
          _subStart / _total,
          _subEnd / _total,
          curve: Curves.easeOut,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Grid(ctrl: _ctrl, cellOrder: _cellOrder, cellAnim: _cellAnim, grid: _grid),
            const SizedBox(height: 32),
            _FadeText(
              anim: _titleAnim,
              text: 'Binarix',
              style: const TextStyle(
                fontSize:     56,
                fontWeight:   FontWeight.w700,
                color:        _textDark,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            _FadeText(
              anim: _subAnim,
              text: 'Binary Puzzle',
              style: TextStyle(
                fontSize:     14,
                fontWeight:   FontWeight.w400,
                color:        _textDark.withValues(alpha: 0.5),
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Grid ─────────────────────────────────────────────────────────────────────

class _Grid extends StatelessWidget {
  const _Grid({
    required this.ctrl,
    required this.cellOrder,
    required this.cellAnim,
    required this.grid,
  });

  final AnimationController         ctrl;
  final List<int>                   cellOrder;
  final Animation<double> Function(int order) cellAnim;
  final List<List<int>>             grid;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (_, __) => Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(4, (row) => Padding(
          padding: EdgeInsets.only(bottom: row < 3 ? 8.0 : 0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(4, (col) {
              final idx   = row * 4 + col;
              final order = cellOrder.indexOf(idx);
              final anim  = cellAnim(order);
              return Padding(
                padding: EdgeInsets.only(right: col < 3 ? 8.0 : 0),
                child: Transform.scale(
                  scale: 0.7 + 0.3 * anim.value,
                  child: Opacity(
                    opacity: anim.value,
                    child:   _Cell(value: grid[row][col]),
                  ),
                ),
              );
            }),
          ),
        )),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.value});
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width:  56,
      height: 56,
      decoration: BoxDecoration(
        color:        value == 0 ? _blue : _pink,
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: Text(
        '$value',
        style: const TextStyle(
          color:      Colors.white,
          fontSize:   22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

class _FadeText extends AnimatedWidget {
  const _FadeText({
    required Animation<double> anim,
    required this.text,
    required this.style,
  }) : super(listenable: anim);

  final String    text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final value = (listenable as Animation<double>).value;
    return Opacity(opacity: value, child: Text(text, style: style));
  }
}
