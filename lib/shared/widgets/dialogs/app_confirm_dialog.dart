import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// A reusable yes/no confirmation dialog that pops `true` on confirm and
/// `false` on cancel.
///
/// Prefer [showAppConfirmDialog], which also maps barrier dismissal to `false`.
///
/// ```dart
/// final ok = await showAppConfirmDialog(
///   context,
///   title: 'Delete item?',
///   message: 'This cannot be undone.',
///   confirmLabel: 'Delete',
///   isDestructive: true,
/// );
/// if (ok) onDelete();
/// ```
class AppConfirmDialog extends StatelessWidget {
  const AppConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmLabel = 'Confirm',
    this.cancelLabel = 'Cancel',
    this.isDestructive = false,
    this.icon,
    this.confirmColor,
    this.onConfirmColor,
  });

  /// Dialog heading.
  final String title;

  /// Explanation of what will happen.
  final String message;

  /// Label of the confirming button.
  final String confirmLabel;

  /// Label of the cancelling button.
  final String cancelLabel;

  /// Styles the confirm button with `colorScheme.error`.
  final bool isDestructive;

  /// Optional icon shown above the title.
  final IconData? icon;

  /// Confirm button background override.
  final Color? confirmColor;

  /// Confirm button foreground override.
  final Color? onConfirmColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bg = confirmColor ?? (isDestructive ? colors.error : null);
    final fg = onConfirmColor ?? (isDestructive ? colors.onError : null);

    return AlertDialog(
      icon: icon == null
          ? null
          : Icon(icon, color: isDestructive ? colors.error : colors.secondary),
      title: Text(title),
      content: SingleChildScrollView(child: Text(message)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xxl),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: bg,
            foregroundColor: fg,
          ),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}

/// Shows an [AppConfirmDialog]. Resolves to `true` only when confirmed;
/// cancel, back button and barrier taps resolve to `false`.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  bool isDestructive = false,
  IconData? icon,
  bool barrierDismissible = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (_) => AppConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      isDestructive: isDestructive,
      icon: icon,
    ),
  );
  return result ?? false;
}
