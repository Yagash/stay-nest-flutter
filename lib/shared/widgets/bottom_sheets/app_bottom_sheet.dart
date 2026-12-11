import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// The standard layout of a modal bottom sheet: optional title, scrollable
/// body and an optional row of actions. Usually shown via
/// [showAppBottomSheet].
///
/// ```dart
/// final saved = await showAppBottomSheet<bool>(
///   context,
///   title: 'Filters',
///   child: const FilterForm(),
///   actions: [
///     FilledButton(
///       onPressed: () => Navigator.of(context).pop(true),
///       child: const Text('Apply'),
///     ),
///   ],
/// );
/// ```
class AppBottomSheet extends StatelessWidget {
  const AppBottomSheet({
    super.key,
    required this.child,
    this.title,
    this.actions,
    this.padding,
  });

  /// Sheet body.
  final Widget child;

  /// Optional heading.
  final String? title;

  /// Optional trailing buttons.
  final List<Widget>? actions;

  /// Body padding override.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.viewInsetsOf(context);
    return Padding(
      padding: EdgeInsets.only(bottom: insets.bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.sm,
                  AppSpacing.xl,
                  AppSpacing.md,
                ),
                child: Semantics(
                  header: true,
                  child: Text(title!, style: context.textStyles.titleLarge),
                ),
              ),
            Flexible(
              child: SingleChildScrollView(
                padding:
                    padding ??
                    const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                child: child,
              ),
            ),
            if (actions != null && actions!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.lg,
                ),
                child: OverflowBar(
                  alignment: MainAxisAlignment.end,
                  spacing: AppSpacing.sm,
                  overflowSpacing: AppSpacing.sm,
                  overflowAlignment: OverflowBarAlignment.end,
                  children: actions!,
                ),
              )
            else
              const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}

/// Shows an [AppBottomSheet] modally and resolves with the value passed to
/// `Navigator.pop`, or null when dismissed.
///
/// With [isScrollControlled] the sheet can grow up to ~90% of the screen
/// (e.g. for forms with a keyboard).
Future<T?> showAppBottomSheet<T>(
  BuildContext context, {
  required Widget child,
  String? title,
  List<Widget>? actions,
  bool isScrollControlled = false,
  bool isDismissible = true,
  bool showDragHandle = true,
  bool useSafeArea = true,
  Color? backgroundColor,
  EdgeInsetsGeometry? padding,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    isDismissible: isDismissible,
    enableDrag: isDismissible,
    showDragHandle: showDragHandle,
    useSafeArea: useSafeArea,
    backgroundColor: backgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
    ),
    constraints: isScrollControlled
        ? BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9)
        : null,
    builder: (_) => AppBottomSheet(
      title: title,
      actions: actions,
      padding: padding,
      child: child,
    ),
  );
}

/// One option of an action sheet shown by [showAppActionSheet].
class AppBottomSheetAction<T> {
  const AppBottomSheetAction({
    required this.label,
    required this.value,
    this.icon,
    this.isDestructive = false,
    this.enabled = true,
    this.subtitle,
  });

  /// Option label.
  final String label;

  /// Value returned when the option is chosen.
  final T value;

  /// Optional leading icon.
  final IconData? icon;

  /// Colors the option with `colorScheme.error`.
  final bool isDestructive;

  /// Disabled options are shown greyed out.
  final bool enabled;

  /// Optional secondary text.
  final String? subtitle;
}

/// Shows a list of [actions] in a bottom sheet and resolves with the chosen
/// action's value (null when dismissed or cancelled).
///
/// ```dart
/// final choice = await showAppActionSheet<String>(
///   context,
///   title: 'Share',
///   actions: const [
///     AppBottomSheetAction(label: 'Copy link', value: 'copy', icon: Icons.link),
///     AppBottomSheetAction(
///       label: 'Delete', value: 'delete', icon: Icons.delete, isDestructive: true,
///     ),
///   ],
/// );
/// ```
Future<T?> showAppActionSheet<T>(
  BuildContext context, {
  required List<AppBottomSheetAction<T>> actions,
  String? title,
  String? message,
  String? cancelLabel = 'Cancel',
}) {
  return showModalBottomSheet<T>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
    ),
    builder: (sheetContext) {
      final colors = sheetContext.colors;
      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                  ),
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: sheetContext.textStyles.titleMedium,
                    ),
                  ),
                ),
              if (message != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.xs,
                    AppSpacing.xl,
                    0,
                  ),
                  child: Text(
                    message,
                    style: sheetContext.textStyles.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              if (title != null || message != null)
                const SizedBox(height: AppSpacing.sm),
              for (final action in actions)
                ListTile(
                  enabled: action.enabled,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                  ),
                  leading: action.icon == null ? null : Icon(action.icon),
                  iconColor: action.isDestructive ? colors.error : null,
                  textColor: action.isDestructive ? colors.error : null,
                  title: Text(action.label),
                  subtitle: action.subtitle == null
                      ? null
                      : Text(action.subtitle!),
                  onTap: () => Navigator.of(sheetContext).pop(action.value),
                ),
              if (cancelLabel != null) ...[
                const Divider(),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                  ),
                  leading: const Icon(Icons.close),
                  title: Text(cancelLabel),
                  onTap: () => Navigator.of(sheetContext).pop(),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      );
    },
  );
}
