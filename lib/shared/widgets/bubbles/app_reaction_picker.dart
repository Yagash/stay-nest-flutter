import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Default emoji set offered by [AppReactionPicker].
const List<String> kDefaultReactionEmojis = [
  '👍',
  '❤️',
  '😂',
  '😮',
  '😢',
  '🙏',
];

/// A horizontal row of emoji buttons for reacting to a message.
///
/// Usually shown through [showAppReactionPicker] from a bubble long-press.
///
/// ```dart
/// AppReactionPicker(onSelected: (emoji) => react(emoji))
/// ```
class AppReactionPicker extends StatelessWidget {
  const AppReactionPicker({
    super.key,
    required this.onSelected,
    this.emojis = kDefaultReactionEmojis,
    this.selected = const {},
    this.selectedColor,
  });

  final ValueChanged<String> onSelected;
  final List<String> emojis;

  /// Emojis the current user already reacted with (highlighted).
  final Set<String> selected;

  /// Highlight background. Defaults to primaryContainer.
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final e in emojis)
          IconButton(
            tooltip: 'React with $e',
            isSelected: selected.contains(e),
            style: IconButton.styleFrom(
              backgroundColor: selected.contains(e)
                  ? selectedColor ?? context.colors.primaryContainer
                  : null,
            ),
            onPressed: () => onSelected(e),
            icon: Text(e, style: context.textStyles.headlineSmall),
          ),
      ],
    );
  }
}

/// Shows [AppReactionPicker] in a modal bottom sheet and returns the chosen
/// emoji, or null when dismissed.
///
/// ```dart
/// final emoji = await showAppReactionPicker(context);
/// if (emoji != null) toggle(message, emoji);
/// ```
Future<String?> showAppReactionPicker(
  BuildContext context, {
  List<String> emojis = kDefaultReactionEmojis,
  Set<String> selected = const {},
  String title = 'Add reaction',
}) {
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: sheetContext.textStyles.titleMedium),
            const SizedBox(height: AppSpacing.md),
            AppReactionPicker(
              emojis: emojis,
              selected: selected,
              onSelected: (e) => Navigator.of(sheetContext).pop(e),
            ),
          ],
        ),
      ),
    ),
  );
}
