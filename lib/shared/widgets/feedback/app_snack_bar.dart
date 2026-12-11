import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Shows a themed [SnackBar] via the nearest [ScaffoldMessenger], hiding any
/// snackbar that is currently visible.
///
/// When [intent] is null the theme's default snackbar colors are used;
/// otherwise the intent color + icon are applied.
///
/// ```dart
/// showAppSnackBar(
///   context,
///   'Item removed',
///   intent: AppIntent.warning,
///   actionLabel: 'Undo',
///   onAction: restoreItem,
/// );
/// ```
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showAppSnackBar(
  BuildContext context,
  String message, {
  AppIntent? intent,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration,
  IconData? icon,
  Color? backgroundColor,
  Color? foregroundColor,
  bool showCloseIcon = false,
}) {
  final messenger = ScaffoldMessenger.of(context);
  final intentColors = intent == null
      ? null
      : context.semantic.forIntent(intent);
  final bg = backgroundColor ?? intentColors?.main;
  final fg =
      foregroundColor ??
      intentColors?.onMain ??
      context.colors.onInverseSurface;
  final leading = icon ?? intent?.icon;

  messenger.hideCurrentSnackBar();
  return messenger.showSnackBar(
    SnackBar(
      backgroundColor: bg,
      behavior: SnackBarBehavior.floating,
      duration: duration ?? AppDurations.toast,
      showCloseIcon: showCloseIcon,
      closeIconColor: fg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      content: Row(
        children: [
          if (leading != null) ...[
            Icon(leading, color: fg),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: Text(
              message,
              style: context.textStyles.bodyMedium?.copyWith(color: fg),
            ),
          ),
        ],
      ),
      action: actionLabel == null
          ? null
          : SnackBarAction(
              label: actionLabel,
              textColor: fg,
              onPressed: onAction ?? () {},
            ),
    ),
  );
}
