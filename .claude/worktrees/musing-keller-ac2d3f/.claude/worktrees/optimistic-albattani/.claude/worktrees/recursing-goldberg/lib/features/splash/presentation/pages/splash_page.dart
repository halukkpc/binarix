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
                fontSize:   48,
                fontWeight: FontWeight.w900,
                color:      cs.primary,
                letterSpacing: 2,
              ),
            )
                .animate()
                .scale(
                  begin:    const Offset(0.6, 0.6),
                  end:      const Offset(1.0, 1.0),
                  duration: 600.ms,
                  curve:    Curves.easeOutBack,
                )
                .then(delay: 100.ms)
                .shimmer(
                  duration: 700.ms,
                  color:    cs.primary.withValues(alpha: 0.6),
                ),
            const SizedBox(height: 12),
            Text(
              'Binary Puzzle',
              style: TextStyle(
                fontSize:   15,
                fontWeight: FontWeight.w400,
                color:      cs.onSurface.withValues(alpha: 0.45),
                letterSpacing: 1.5,
              ),
            )
                .animate()
                .fadeIn(
                  delay:    400.ms,
                  duration: 500.ms,
                ),
          ],
        ),
      ),
    );
  }
}
