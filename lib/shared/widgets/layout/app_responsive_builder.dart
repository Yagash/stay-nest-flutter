import 'package:flutter/widgets.dart';

import '../../../core/utils/responsive.dart';

/// Maps a width to a [ScreenSize] using the shared [Breakpoints].
ScreenSize screenSizeForWidth(double width) {
  if (width >= Breakpoints.desktop) return ScreenSize.desktop;
  if (width >= Breakpoints.tablet) return ScreenSize.tablet;
  return ScreenSize.mobile;
}

/// Picks a value for [size], falling back down the chain
/// desktop -> tablet -> mobile.
T resolveForScreenSize<T>(
  ScreenSize size, {
  required T mobile,
  T? tablet,
  T? desktop,
}) => switch (size) {
  ScreenSize.desktop => desktop ?? tablet ?? mobile,
  ScreenSize.tablet => tablet ?? mobile,
  ScreenSize.mobile => mobile,
};

/// Returns a value for the current window size (MediaQuery-based), falling
/// back desktop -> tablet -> mobile.
///
/// ```dart
/// final padding = responsiveValue(context, mobile: 8.0, desktop: 24.0);
/// ```
///
/// Inside a pane whose width differs from the window, prefer
/// [AppResponsiveBuilder] and [resolveForScreenSize].
T responsiveValue<T>(
  BuildContext context, {
  required T mobile,
  T? tablet,
  T? desktop,
}) => resolveForScreenSize(
  context.screenSize,
  mobile: mobile,
  tablet: tablet,
  desktop: desktop,
);

/// Signature for [AppResponsiveBuilder.builder].
typedef AppResponsiveWidgetBuilder = Widget Function(
  BuildContext context,
  ScreenSize size,
  BoxConstraints constraints,
);

/// Builds with the [ScreenSize] of the space this widget actually gets
/// (LayoutBuilder constraints), so it works inside split panes and dialogs.
/// Falls back to the window width when the width is unbounded.
///
/// ```dart
/// AppResponsiveBuilder(
///   builder: (context, size, constraints) =>
///       Text('Layout: ${size.name} (${constraints.maxWidth.round()}px)'),
/// )
/// ```
class AppResponsiveBuilder extends StatelessWidget {
  const AppResponsiveBuilder({super.key, required this.builder});

  final AppResponsiveWidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : context.screenWidth;
        return builder(context, screenSizeForWidth(width), constraints);
      },
    );
  }
}
