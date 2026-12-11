import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'chat_message.dart';

/// Delivery status tick for a sent message.
///
/// sending = clock, sent = single check, delivered = double check,
/// read = double check in [readColor] (primary), failed = error icon.
///
/// ```dart
/// AppBubbleStatusIcon(status: MessageStatus.read)
/// ```
class AppBubbleStatusIcon extends StatelessWidget {
  const AppBubbleStatusIcon({
    super.key,
    required this.status,
    this.color,
    this.readColor,
    this.failedColor,
    this.size,
  });

  final MessageStatus status;

  /// Color for sending / sent / delivered. Defaults to onSurfaceVariant.
  final Color? color;

  /// Defaults to `colorScheme.primary`.
  final Color? readColor;

  /// Defaults to `colorScheme.error`.
  final Color? failedColor;

  /// Defaults to [AppSpacing.lg].
  final double? size;

  static IconData iconFor(MessageStatus status) => switch (status) {
    MessageStatus.sending => Icons.schedule,
    MessageStatus.sent => Icons.check,
    MessageStatus.delivered => Icons.done_all,
    MessageStatus.read => Icons.done_all,
    MessageStatus.failed => Icons.error_outline,
  };

  static String labelFor(MessageStatus status) => switch (status) {
    MessageStatus.sending => 'Sending',
    MessageStatus.sent => 'Sent',
    MessageStatus.delivered => 'Delivered',
    MessageStatus.read => 'Read',
    MessageStatus.failed => 'Failed to send',
  };

  @override
  Widget build(BuildContext context) {
    final base = color ?? context.colors.onSurfaceVariant;
    final resolved = switch (status) {
      MessageStatus.read => readColor ?? context.colors.primary,
      MessageStatus.failed => failedColor ?? context.colors.error,
      _ => base,
    };
    return Semantics(
      label: labelFor(status),
      child: Icon(
        iconFor(status),
        size: size ?? AppSpacing.lg,
        color: resolved,
      ),
    );
  }
}
