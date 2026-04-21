import 'package:flutter/material.dart';

/// Tüm sayfalarda tutarlı scaffold iskelet sağlar.
/// AppBar, body padding ve arka plan rengini merkezi olarak yönetir.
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
    this.centerTitle = true,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:       titleWidget ?? Text(title),
        centerTitle: centerTitle,
        actions:     actions,
        bottom:      bottom,
      ),
      body: SafeArea(child: body),
      floatingActionButton: floatingActionButton,
    );
  }
}
