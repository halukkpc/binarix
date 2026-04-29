import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:binarix/app/routes.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), _navigateToMenu);
  }

  void _navigateToMenu() {
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.menu);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Binarix',
              style: TextStyle(
                fontSize:   56,
                fontWeight: FontWeight.w700,
                color:      cs.primary,
                letterSpacing: 1,
              ),
            )
                .animate()
                .scale(
                  begin:    const Offset(0.7, 0.7),
                  end:      const Offset(1.0, 1.0),
                  duration: 800.ms,
                  curve:    Curves.easeOutCubic,
                )
                .then(delay: 200.ms)
                .shimmer(
                  duration: 1000.ms,
                  color:    cs.primary.withValues(alpha: 0.3),
                ),
            const SizedBox(height: 8),
            Text(
              'Binary Puzzle',
              style: TextStyle(
                fontSize:   14,
                fontWeight: FontWeight.w400,
                color:      cs.onSurface.withValues(alpha: 0.5),
                letterSpacing: 2,
              ),
            )
                .animate()
                .fadeIn(
                  delay:    500.ms,
                  duration: 600.ms,
                ),
          ],
        ),
      ),
    );
  }
}
