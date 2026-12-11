import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Themed pull-to-refresh wrapper around [RefreshIndicator].
///
/// * Set [scrollable] to false when [child] is not itself scrollable — it is
///   then wrapped in an always-scrollable view filling the available height
///   so the pull gesture still works.
/// * Errors thrown by [onRefresh] are caught and passed to [onError]
///   (they never crash the widget; without [onError] they are reported via
///   [FlutterError.reportError] so they still show up in logs).
///
/// ```dart
/// AppRefreshWrapper(
///   onRefresh: () => repository.reload(),
///   onError: (e, _) => showError(e),
///   child: ListView(children: tiles),
/// )
/// ```
class AppRefreshWrapper extends StatelessWidget {
  const AppRefreshWrapper({
    super.key,
    required this.onRefresh,
    required this.child,
    this.scrollable = true,
    this.onError,
    this.color,
    this.backgroundColor,
    this.semanticsLabel = 'Pull to refresh',
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  /// Whether [child] is already a scrollable (ListView, CustomScrollView…).
  final bool scrollable;
  final void Function(Object error, StackTrace stackTrace)? onError;

  /// Spinner color. Defaults to `colors.primary`.
  final Color? color;

  /// Spinner background. Defaults to `colors.surfaceContainer`.
  final Color? backgroundColor;
  final String semanticsLabel;

  Future<void> _refresh() async {
    try {
      await onRefresh();
    } catch (error, stackTrace) {
      if (onError != null) {
        onError!(error, stackTrace);
      } else {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'AppRefreshWrapper',
            context: ErrorDescription('while running onRefresh'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = scrollable
        ? child
        : LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.hasBoundedHeight
                      ? constraints.maxHeight
                      : 0,
                  minWidth: constraints.maxWidth,
                ),
                child: child,
              ),
            ),
          );
    return RefreshIndicator(
      onRefresh: _refresh,
      color: color ?? context.colors.primary,
      backgroundColor: backgroundColor ?? context.colors.surfaceContainer,
      semanticsLabel: semanticsLabel,
      child: content,
    );
  }
}
