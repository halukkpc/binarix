import 'package:flutter/material.dart';
import 'package:binarix/core/constants/app_constants.dart';

enum LevelStatus { locked, active, completed }

class LevelCard extends StatelessWidget {
  final int         levelIndex;
  final LevelStatus status;
  final VoidCallback onTap;

  const LevelCard({
    super.key,
    required this.levelIndex,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme     = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    final bool isLocked    = status == LevelStatus.locked;
    final bool isCompleted = status == LevelStatus.completed;
    final bool isActive    = status == LevelStatus.active;

    Color backgroundColor;
    Color iconColor;
    double elevation = 0;
    Border? border;

    if (isLocked) {
      backgroundColor = colorScheme.surfaceContainerHighest.withValues(alpha: 0.5);
      iconColor       = colorScheme.onSurfaceVariant.withValues(alpha: 0.3);
    } else if (isCompleted) {
      backgroundColor = Colors.green.withValues(alpha: 0.15);
      iconColor       = Colors.green;
      border          = Border.all(color: Colors.green.withValues(alpha: 0.5), width: 1.5);
    } else {
      // Active
      backgroundColor = colorScheme.primaryContainer;
      iconColor       = colorScheme.onPrimaryContainer;
      elevation       = 4;
      border          = Border.all(color: colorScheme.primary, width: 2);
    }

    return InkWell(
      onTap: isLocked ? null : onTap,
      borderRadius: BorderRadius.circular(AppConstants.radiusM),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          border: border,
          boxShadow: elevation > 0 ? [
            BoxShadow(
              color: colorScheme.primary.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ] : null,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Bölüm Numarası
            Text(
              '${levelIndex + 1}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                color: isLocked 
                    ? colorScheme.onSurfaceVariant.withValues(alpha: 0.5)
                    : colorScheme.onSurface,
              ),
            ),
            
            // İkonlar (Sağ Üst veya Merkez)
            if (isLocked)
              Positioned(
                bottom: 4,
                right: 4,
                child: Icon(Icons.lock_outline_rounded, size: 14, color: iconColor),
              ),
            if (isCompleted)
              Positioned(
                bottom: 4,
                right: 4,
                child: Icon(Icons.check_circle_rounded, size: 14, color: iconColor),
              ),
            
            if (isActive)
               Positioned(
                top: 4,
                left: 4,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
