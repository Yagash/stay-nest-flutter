import 'package:flutter/widgets.dart';

/// Keeps the end of a scroll view clear of a floating bottom bar.
///
/// With `AppAdaptiveScaffold(floatingBottomNav: true)` content scrolls behind
/// the bar, and the body's `MediaQuery.padding.bottom` holds the bar's height.
/// Scroll views that set their own padding ignore that, so add it:
///
/// ```dart
/// ListView(padding: const EdgeInsets.all(16).withNavInset(context), ...)
/// ```
extension AppNavInset on EdgeInsets {
  EdgeInsets withNavInset(BuildContext context) =>
      copyWith(bottom: bottom + MediaQuery.paddingOf(context).bottom);
}
