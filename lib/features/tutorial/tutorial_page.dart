import 'package:flutter/material.dart';

import 'package:binarix/app/routes.dart';
import 'package:binarix/core/services/haptic_service.dart';
import 'package:binarix/core/theme/color_tokens.dart';
import 'package:binarix/core/theme/spacing.dart';
import 'package:binarix/core/theme/text_styles.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

class TutorialPage extends StatelessWidget {
  const TutorialPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Text(
          l10n.tutorialSelectTitle,
          style: AppTextStyles.titleLarge.copyWith(
            fontWeight: FontWeight.w800,
            color: ColorTokens.primary,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          Spacing.md, Spacing.md, Spacing.md, Spacing.xxl,
        ),
        children: [
          _TutorialCard(
            icon: Icons.grid_3x3_rounded,
            label: l10n.tutorialSelectClassicLabel,
            desc: l10n.tutorialSelectClassicDesc,
            accentColor: ColorTokens.primary,
            onTap: () => Navigator.of(context).pushNamed(
              AppRoutes.tutorialClassic,
              arguments: {'fromFirstLaunch': false},
            ),
          ),
          const SizedBox(height: Spacing.md),
          _TutorialCard(
            icon: Icons.add_circle_outline_rounded,
            label: l10n.tutorialSelectPlusLabel,
            desc: l10n.tutorialSelectPlusDesc,
            accentColor: Colors.orange.shade700,
            onTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.tutorialPlus),
          ),
        ],
      ),
    );
  }
}

// ── Tutorial Card ─────────────────────────────────────────────────────────────

class _TutorialCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String desc;
  final Color accentColor;
  final VoidCallback onTap;

  const _TutorialCard({
    required this.icon,
    required this.label,
    required this.desc,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Material(
      color: cs.surface,
      borderRadius: BorderRadius.circular(Spacing.radiusLg),
      child: InkWell(
        onTap: () {
          HapticService.instance.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(Spacing.radiusLg),
        child: Container(
          padding: const EdgeInsets.all(Spacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Spacing.radiusLg),
            border: Border.all(
              color: cs.outlineVariant,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: cs.shadow.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(Spacing.radiusMd),
                ),
                child: Icon(icon, size: 28, color: accentColor),
              ),
              const SizedBox(width: Spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppTextStyles.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      desc,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: cs.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: cs.onSurfaceVariant.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
