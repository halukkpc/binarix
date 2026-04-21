import 'package:flutter/material.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/features/tutorial/tutorial_select_overlay.dart';

/// Tutorial akışını tam sayfa olarak sunar.
///
/// Bottom nav sekmesi içinde [IndexedStack]'e embed edildiğinden
/// [Navigator.pop] çağırmaz — tutorialın bitiminde [TutorialSelectOverlay]
/// state'ini sıfırlayarak mod seçim ekranına döner.
class TutorialPage extends StatefulWidget {
  const TutorialPage({super.key});

  @override
  State<TutorialPage> createState() => _TutorialPageState();
}

class _TutorialPageState extends State<TutorialPage> {
  // Her reset'te yeni bir Key → TutorialSelectOverlay'i sıfırlar (_mode = null).
  Key _overlayKey = UniqueKey();

  void _reset() => setState(() => _overlayKey = UniqueKey());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TutorialSelectOverlay(
      key:     _overlayKey,
      l10n:    l10n,
      onClose: _reset,
    );
  }
}
