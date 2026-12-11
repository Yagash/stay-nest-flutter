import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'chat_message.dart';

/// Row of emoji reaction pills shown under a chat bubble.
///
/// Reactions by the current user are highlighted. Tapping a pill calls
/// [onReactionTap] with its emoji.
///
/// ```dart
/// AppBubbleReactions(
///   reactions: message.reactions,
///   onReactionTap: (emoji) => toggle(message, emoji),
/// )
/// ```
class AppBubbleReactions extends StatelessWidget {
  const AppBubbleReactions({
    super.key,
    required this.reactions,
    this.onReactionTap,
    this.alignment = WrapAlignment.start,
    this.backgroundColor,
    this.selectedBackgroundColor,
    this.selectedBorderColor,
    this.foregroundColor,
  });

  final List<ChatReaction> reactions;
  final ValueChanged<String>? onReactionTap;
  final WrapAlignment alignment;

  /// Defaults to surfaceContainerHigh.
  final Color? backgroundColor;

  /// Defaults to primaryContainer.
  final Color? selectedBackgroundColor;

  /// Defaults to primary.
  final Color? selectedBorderColor;

  /// Defaults to onSurface.
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    if (reactions.isEmpty) return const SizedBox.shrink();
    return Wrap(
      alignment: alignment,
      children: [
        for (final r in reactions)
          _ReactionPill(
            reaction: r,
            onTap: onReactionTap == null ? null : () => onReactionTap!(r.emoji),
            background: r.reactedByMe
                ? selectedBackgroundColor ?? context.colors.primaryContainer
                : backgroundColor ?? context.colors.surfaceContainerHigh,
            border: r.reactedByMe
                ? selectedBorderColor ?? context.colors.primary
                : context.colors.outlineVariant,
            foreground: r.reactedByMe
                ? context.colors.onPrimaryContainer
                : foregroundColor ?? context.colors.onSurface,
          ),
      ],
    );
  }
}

class _ReactionPill extends StatelessWidget {
  const _ReactionPill({
    required this.reaction,
    required this.onTap,
    required this.background,
    required this.border,
    required this.foreground,
  });

  final ChatReaction reaction;
  final VoidCallback? onTap;
  final Color background;
  final Color border;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final label =
        '${reaction.emoji} reaction, ${reaction.count}'
        '${reaction.reactedByMe ? ', including you' : ''}';
    return Semantics(
      button: onTap != null,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
            minWidth: AppSpacing.minTouchTarget,
          ),
          child: Center(
            widthFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: background,
                  border: Border.all(color: border),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  child: Text(
                    reaction.count > 1
                        ? '${reaction.emoji} ${reaction.count}'
                        : reaction.emoji,
                    style: context.textStyles.labelMedium?.copyWith(
                      color: foreground,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
