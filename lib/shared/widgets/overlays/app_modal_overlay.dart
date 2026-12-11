import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/utils/responsive.dart';

/// A centered surface for custom modal content, with a barrier and a
/// fade + scale entrance animation when shown via [AppModalOverlay.show].
///
/// Close it with `Navigator.of(context).pop(result)`.
///
/// ```dart
/// final picked = await AppModalOverlay.show<String>(
///   context,
///   builder: (context) => ColorPicker(
///     onPicked: (c) => Navigator.of(context).pop(c),
///   ),
/// );
/// ```
class AppModalOverlay extends StatelessWidget {
  const AppModalOverlay({
    super.key,
    required this.child,
    this.maxWidth,
    this.padding,
    this.backgroundColor,
    this.borderRadius,
    this.elevation,
  });

  /// Content of the modal.
  final Widget child;

  /// Max width of the surface (defaults to the tablet breakpoint).
  final double? maxWidth;

  /// Inner padding override.
  final EdgeInsetsGeometry? padding;

  /// Surface color override.
  final Color? backgroundColor;

  /// Radius override.
  final BorderRadius? borderRadius;

  /// Elevation override.
  final double? elevation;

  /// Pushes a modal route showing [builder]'s content and resolves with the
  /// value passed to `Navigator.pop` (or null when the barrier dismisses it).
  ///
  /// Set [wrapInSurface] to false to render [builder] without the default
  /// card surface.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool barrierDismissible = true,
    String barrierLabel = 'Dismiss',
    Color? barrierColor,
    bool wrapInSurface = true,
    bool useRootNavigator = true,
  }) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      barrierColor: barrierColor ?? context.colors.scrim.withValues(alpha: 0.5),
      useRootNavigator: useRootNavigator,
      transitionDuration: reduceMotion ? Duration.zero : AppDurations.medium,
      pageBuilder: (context, _, _) => SafeArea(
        child: wrapInSurface
            ? AppModalOverlay(child: Builder(builder: builder))
            : Center(child: Builder(builder: builder)),
      ),
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth ?? Breakpoints.tablet),
          child: Material(
            color: backgroundColor ?? context.colors.surfaceContainerHigh,
            elevation: elevation ?? AppElevation.overlay,
            borderRadius: borderRadius ?? BorderRadius.circular(AppRadius.xxl),
            clipBehavior: Clip.antiAlias,
            child: SingleChildScrollView(
              padding: padding ?? const EdgeInsets.all(AppSpacing.xl),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
