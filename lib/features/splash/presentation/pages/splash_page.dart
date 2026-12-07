import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import 'package:binarix/app/routes.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  // Timeline (toplam 1800 ms)
  // 0   – 500 ms : "Binarix" fade+slide in
  // 400 – 900 ms : "Binary Puzzle" fade in
  // 1800 ms      : fade-out geçişiyle navigate
  static const _total      = 1800;
  static const _titleStart = 0.0  / _total;
  static const _titleEnd   = 500.0 / _total;
  static const _subStart   = 400.0 / _total;
  static const _subEnd     = 900.0 / _total;

  @override
  void initState() {
    super.initState();
    FlutterNativeSplash.remove();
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
    await Navigator.of(context).pushReplacementNamed(AppRoutes.menu);
  }

  Animation<double> get _titleFade => CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(_titleStart, _titleEnd, curve: Curves.easeOut),
      );

  Animation<Offset> get _titleSlide => Tween<Offset>(
        begin: const Offset(0, 0.15),
        end:   Offset.zero,
      ).animate(CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(_titleStart, _titleEnd, curve: Curves.easeOutCubic),
      ));

  Animation<double> get _subFade => CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(_subStart, _subEnd, curve: Curves.easeOut),
      );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Açık temada arka plan [SoftBubbleBackground] tarafından sağlanır.
    final bg     = isDark ? const Color(0xFF111114) : Colors.transparent;
    final title  = isDark ? Colors.white : const Color(0xFF3A3028);
    final sub    = isDark
        ? Colors.white.withValues(alpha: 0.45)
        : const Color(0xFF3A3028).withValues(alpha: 0.45);

    return Scaffold(
      backgroundColor: bg,
      body: Center(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SlideTransition(
                position: _titleSlide,
                child: FadeTransition(
                  opacity: _titleFade,
                  child: Text(
                    'Binarix',
                    style: TextStyle(
                      fontFamily:   'Archivo',
                      fontSize:     56,
                      fontWeight:   FontWeight.w700,
                      color:        title,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FadeTransition(
                opacity: _subFade,
                child: Text(
                  'Binary Puzzle',
                  style: TextStyle(
                    fontFamily:   'Archivo',
                    fontSize:     14,
                    fontWeight:   FontWeight.w400,
                    color:        sub,
                    letterSpacing: 2,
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
