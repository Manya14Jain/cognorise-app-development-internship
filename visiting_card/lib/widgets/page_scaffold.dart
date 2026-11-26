import 'package:flutter/material.dart';

/// Widest the content column grows; beyond this, lines get hard to read on
/// tablets and desktop browsers, so the column centres instead of stretching.
const maxContentWidth = 960.0;
const _pagePadding = 24.0;

/// Shared frame for every screen: optional app bar plus a scrollable,
/// centred, width-capped body. One frame is what keeps the screens consistent.
class PageScaffold extends StatelessWidget {
  const PageScaffold({super.key, this.title, required this.child});

  /// Shown in the app bar; null hides the app bar (used by the home screen).
  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: title == null ? null : AppBar(title: Text(title!)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(_pagePadding),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
