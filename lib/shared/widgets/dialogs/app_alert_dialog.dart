import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// A themed informational dialog with an optional intent icon.
///
/// Usually shown through [showAppAlertDialog]; use the widget directly when
/// you need custom [actions].
///
/// ```dart
/// await showAppAlertDialog(
///   context,
///   title: 'Saved',
///   message: 'Your changes were saved.',
///   intent: AppIntent.success,
/// );
/// ```
class AppAlertDialog extends StatelessWidget {
  const AppAlertDialog({
    super.key,
    required this.title,
    this.message,
    this.content,
    this.intent,
    this.icon,
    this.confirmLabel = 'OK',
    this.onConfirm,
    this.actions,
    this.iconColor,
    this.backgroundColor,
    this.shape,
  });

  /// Dialog heading.
  final String title;

  /// Body text. Ignored when [content] is supplied.
  final String? message;

  /// Custom body widget.
  final Widget? content;

  /// When set, shows the intent icon tinted with the intent color.
  final AppIntent? intent;

  /// Icon override (shown even when [intent] is null).
  final IconData? icon;

  /// Label of the default close button.
  final String confirmLabel;

  /// Called by the default button (defaults to popping the dialog).
  final VoidCallback? onConfirm;

  /// Replaces the default single button.
  final List<Widget>? actions;

  /// Icon color override.
  final Color? iconColor;

  /// Background color override.
  final Color? backgroundColor;

  /// Shape override.
  final ShapeBorder? shape;

  @override
  Widget build(BuildContext context) {
    final resolvedIcon = icon ?? intent?.icon;
    final resolvedIconColor =
        iconColor ??
        (intent != null
            ? context.semantic.forIntent(intent!).main
            : context.colors.secondary);

    return AlertDialog(
      icon: resolvedIcon == null
          ? null
          : Icon(
              resolvedIcon,
              color: resolvedIconColor,
              semanticLabel: intent?.name,
            ),
      title: Text(title),
      content:
          content ??
          (message == null
              ? null
              : SingleChildScrollView(child: Text(message!))),
      backgroundColor: backgroundColor,
      shape:
          shape ??
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xxl),
          ),
      actions:
          actions ??
          [
            FilledButton(
              onPressed: onConfirm ?? () => Navigator.of(context).pop(),
              child: Text(confirmLabel),
            ),
          ],
    );
  }
}

/// Shows an [AppAlertDialog] and completes when it is closed.
Future<void> showAppAlertDialog(
  BuildContext context, {
  required String title,
  String? message,
  Widget? content,
  AppIntent? intent,
  IconData? icon,
  String confirmLabel = 'OK',
  bool barrierDismissible = true,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (_) => AppAlertDialog(
      title: title,
      message: message,
      content: content,
      intent: intent,
      icon: icon,
      confirmLabel: confirmLabel,
    ),
  );
}
