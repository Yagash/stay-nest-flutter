import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'app_empty_state.dart';

/// A centered error message with an optional retry button.
///
/// ```dart
/// AppErrorState(
///   title: 'Could not load products',
///   message: 'Check your connection and try again.',
///   onRetry: controller.reload,
/// )
/// ```
class AppErrorState extends StatelessWidget {
  const AppErrorState({
    super.key,
    this.title = 'Something went wrong',
    this.message,
    this.onRetry,
    this.retryLabel = 'Try again',
    this.icon = Icons.error_outline,
    this.iconColor,
    this.padding,
    this.compact = false,
  });

  /// Heading text.
  final String title;

  /// Details / guidance text.
  final String? message;

  /// When non-null a retry button is shown.
  final VoidCallback? onRetry;

  /// Label of the retry button.
  final String retryLabel;

  /// Illustration icon.
  final IconData? icon;

  /// Icon color override (defaults to the error intent color).
  final Color? iconColor;

  /// Outer padding override.
  final EdgeInsetsGeometry? padding;

  /// Smaller layout for cards.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      child: AppEmptyState(
        title: title,
        message: message,
        icon: icon,
        iconColor: iconColor ?? context.semantic.error,
        actionLabel: onRetry == null ? null : retryLabel,
        actionIcon: Icons.refresh,
        onAction: onRetry,
        padding: padding,
        compact: compact,
      ),
    );
  }
}
