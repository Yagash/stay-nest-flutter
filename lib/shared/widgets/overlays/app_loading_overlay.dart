import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../loaders/app_loader.dart';

/// Covers [child] with a barrier + spinner while [isLoading] is true,
/// blocking all input to it.
///
/// For imperative use (e.g. around an async call) see [AppLoadingOverlay.show]
/// and [AppLoadingOverlay.runWithLoading].
///
/// ```dart
/// AppLoadingOverlay(
///   isLoading: state.isSaving,
///   message: 'Saving…',
///   child: const CheckoutForm(),
/// )
///
/// // or
/// final order = await AppLoadingOverlay.runWithLoading(
///   context,
///   () => repository.placeOrder(cart),
///   message: 'Placing order…',
/// );
/// ```
class AppLoadingOverlay extends StatelessWidget {
  const AppLoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.message,
    this.barrierColor,
    this.surfaceColor,
    this.loaderColor,
  });

  /// Whether the overlay is visible.
  final bool isLoading;

  /// Content behind the overlay.
  final Widget child;

  /// Optional message under the spinner.
  final String? message;

  /// Barrier color override.
  final Color? barrierColor;

  /// Card color override.
  final Color? surfaceColor;

  /// Spinner color override.
  final Color? loaderColor;

  /// Shows a full-screen loading overlay above everything in the root
  /// [Overlay]. Call [AppLoadingOverlayHandle.hide] to remove it.
  static AppLoadingOverlayHandle show(
    BuildContext context, {
    String? message,
    Color? barrierColor,
  }) {
    final overlay = Overlay.of(context, rootOverlay: true);
    final entry = OverlayEntry(
      builder: (_) => _LoadingLayer(
        message: message,
        barrierColor: barrierColor,
        animate: true,
      ),
    );
    overlay.insert(entry);
    return AppLoadingOverlayHandle._(entry);
  }

  /// Shows the overlay while [task] runs and hides it afterwards (also when
  /// [task] throws). Returns [task]'s result.
  static Future<T> runWithLoading<T>(
    BuildContext context,
    Future<T> Function() task, {
    String? message,
  }) async {
    final handle = show(context, message: message);
    try {
      return await task();
    } finally {
      handle.hide();
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Stack(
      children: [
        ExcludeFocus(excluding: isLoading, child: child),
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: reduceMotion ? Duration.zero : AppDurations.fast,
            child: isLoading
                ? _LoadingLayer(
                    key: const ValueKey('loading'),
                    message: message,
                    barrierColor: barrierColor,
                    surfaceColor: surfaceColor,
                    loaderColor: loaderColor,
                  )
                : const SizedBox.shrink(key: ValueKey('idle')),
          ),
        ),
      ],
    );
  }
}

/// Handle returned by [AppLoadingOverlay.show].
class AppLoadingOverlayHandle {
  AppLoadingOverlayHandle._(this._entry);

  final OverlayEntry _entry;
  bool _hidden = false;

  /// Whether the overlay is still on screen.
  bool get isVisible => !_hidden && _entry.mounted;

  /// Removes the overlay. Safe to call more than once.
  void hide() {
    if (_hidden) return;
    _hidden = true;
    if (_entry.mounted) _entry.remove();
    _entry.dispose();
  }
}

class _LoadingLayer extends StatelessWidget {
  const _LoadingLayer({
    super.key,
    this.message,
    this.barrierColor,
    this.surfaceColor,
    this.loaderColor,
    this.animate = false,
  });

  final String? message;
  final Color? barrierColor;
  final Color? surfaceColor;
  final Color? loaderColor;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget layer = Stack(
      children: [
        Positioned.fill(
          child: ModalBarrier(
            dismissible: false,
            color: barrierColor ?? colors.scrim.withValues(alpha: 0.4),
          ),
        ),
        Center(
          child: Semantics(
            liveRegion: true,
            label: message ?? 'Loading',
            child: Material(
              color: surfaceColor ?? colors.surfaceContainerHigh,
              elevation: AppElevation.overlay,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: AppLoader(
                  size: AppLoaderSize.large,
                  message: message,
                  color: loaderColor,
                ),
              ),
            ),
          ),
        ),
      ],
    );
    layer = BlockSemantics(child: layer);
    if (!animate) return layer;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: reduceMotion ? Duration.zero : AppDurations.fast,
      builder: (context, value, child) => Opacity(opacity: value, child: child),
      child: layer,
    );
  }
}
