import 'package:flutter/material.dart';

import 'package:binarix/core/theme/paper.dart';

/// Push edilen alt sayfalar için ortak iskelet: geri oku + dar, kalın
/// başlık + altında kalın çizgi.
class BinarixScaffold extends StatelessWidget {
  final String              title;
  final Widget?             titleWidget;
  final Widget              body;
  final List<Widget>?       actions;
  final Widget?             floatingActionButton;
  final bool                centerTitle;
  final PreferredSizeWidget? bottom;

  const BinarixScaffold({
    super.key,
    required this.title,
    this.titleWidget,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.centerTitle = false,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final p = PaperPalette.of(context);
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: canPop
            ? IconButton(
                icon: Icon(Icons.arrow_back, color: p.ink),
                onPressed: () => Navigator.of(context).maybePop(),
              )
            : null,
        titleSpacing: canPop ? 0 : PaperMetrics.gutter,
        title: titleWidget ?? Text(title, style: PaperText.headline(p.ink, size: 24)),
        centerTitle: centerTitle,
        actions: actions,
        bottom: bottom ??
            PreferredSize(
              preferredSize: const Size.fromHeight(PaperMetrics.rule),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: PaperMetrics.gutter),
                child: Container(height: PaperMetrics.rule, color: p.ink),
              ),
            ),
      ),
      body: SafeArea(child: body),
      floatingActionButton: floatingActionButton,
    );
  }
}
