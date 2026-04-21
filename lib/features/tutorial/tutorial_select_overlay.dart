import 'package:flutter/material.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/app/theme/app_colors.dart';
import 'package:binarix/features/tutorial/tutorial_overlay.dart';
import 'package:binarix/features/tutorial/tutorial_plus_overlay.dart';

enum _TutorialMode { classic, plus }

/// Rehber giriş ekranı — kullanıcı "Binarix" veya "Binarix+" seçer,
/// ardından ilgili etkileşimli tutorial overlay gösterilir.
///
/// [onClose] hem tamamlama hem atlama durumunda çağrılır.
class TutorialSelectOverlay extends StatefulWidget {
  final AppLocalizations l10n;
  final VoidCallback     onClose;

  const TutorialSelectOverlay({
    super.key,
    required this.l10n,
    required this.onClose,
  });

  @override
  State<TutorialSelectOverlay> createState() => _TutorialSelectOverlayState();
}

class _TutorialSelectOverlayState extends State<TutorialSelectOverlay> {
  _TutorialMode? _mode;

  void _select(_TutorialMode mode) => setState(() => _mode = mode);

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration:         const Duration(milliseconds: 280),
      transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
      child: switch (_mode) {
        _TutorialMode.classic => TutorialOverlay(
            key:      const ValueKey('classic'),
            l10n:     widget.l10n,
            onFinish: widget.onClose,
            onSkip:   widget.onClose,
          ),
        _TutorialMode.plus => TutorialPlusOverlay(
            key:      const ValueKey('plus'),
            l10n:     widget.l10n,
            onFinish: widget.onClose,
            onSkip:   widget.onClose,
          ),
        null => _SelectScreen(
            key:     const ValueKey('select'),
            l10n:    widget.l10n,
            onClose: widget.onClose,
            onPick:  _select,
          ),
      },
    );
  }
}

// ── Seçim ekranı ──────────────────────────────────────────────

class _SelectScreen extends StatelessWidget {
  final AppLocalizations    l10n;
  final VoidCallback        onClose;
  final ValueChanged<_TutorialMode> onPick;

  const _SelectScreen({
    super.key,
    required this.l10n,
    required this.onClose,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.88),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Üst çubuk ─────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    color: Colors.white60,
                  ),
                ],
              ),

              const Spacer(),

              // ── Başlık ────────────────────────────────────
              const Text(
                'Rehber',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize:   32,
                  fontWeight: FontWeight.w800,
                  color:      Colors.white,
                  height:     1.1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _subtitle(context),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize:   15,
                  fontWeight: FontWeight.w500,
                  color:      Colors.white60,
                  height:     1.4,
                ),
              ),

              const SizedBox(height: 40),

              // ── Mod kartları ──────────────────────────────
              _ModeCard(
                icon:     Icons.grid_on_rounded,
                label:    'Binarix',
                desc:     _classicDesc(context),
                accentColor: AppColors.primary,
                onTap:    () => onPick(_TutorialMode.classic),
              ),
              const SizedBox(height: 16),
              _ModeCard(
                icon:     Icons.add_circle_outline_rounded,
                label:    'Binarix+',
                desc:     _plusDesc(context),
                accentColor: AppColors.secondary,
                onTap:    () => onPick(_TutorialMode.plus),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  String _subtitle(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return locale == 'tr'
        ? 'Hangi modu öğrenmek istiyorsun?'
        : 'Which mode would you like to learn?';
  }

  String _classicDesc(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return locale == 'tr'
        ? 'Yan Yana · Denge · Benzersizlik'
        : 'No Triples · Balance · Uniqueness';
  }

  String _plusDesc(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return locale == 'tr'
        ? 'Eşitlik (=) ve Zıtlık (×) kısıtları'
        : 'Equal (=) and Different (×) constraints';
  }
}

// ── Mod kartı ─────────────────────────────────────────────────

class _ModeCard extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   desc;
  final Color    accentColor;
  final VoidCallback onTap;

  const _ModeCard({
    required this.icon,
    required this.label,
    required this.desc,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding:    const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color:        Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.18),
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            // İkon alanı
            Container(
              width:      48,
              height:     48,
              decoration: BoxDecoration(
                color:        accentColor.withValues(alpha: 0.20),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accentColor, size: 24),
            ),
            const SizedBox(width: 16),
            // Metin alanı
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize:   18,
                      fontWeight: FontWeight.w800,
                      color:      Colors.white,
                      height:     1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    desc,
                    style: const TextStyle(
                      fontSize:   13,
                      fontWeight: FontWeight.w500,
                      color:      Colors.white60,
                      height:     1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white38,
              size:  16,
            ),
          ],
        ),
      ),
    );
  }
}
