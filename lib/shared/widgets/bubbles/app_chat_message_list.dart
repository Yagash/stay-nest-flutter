import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'app_chat_bubble.dart';
import 'chat_message.dart';
import 'message_grouping.dart';

/// A scrollable conversation: groups messages (same sender within
/// [groupingWindow]), inserts "Today" / "Yesterday" / date separators and
/// builds an [AppChatBubble] for each message.
///
/// All interactions are surfaced through callbacks so the caller owns state.
///
/// ```dart
/// AppChatMessageList(
///   messages: messages,
///   currentUserId: me.id,
///   onReactionTap: (m, emoji) => controller.toggleReaction(m, emoji),
///   onMessageLongPress: (m) => pickReaction(m),
/// )
/// ```
class AppChatMessageList extends StatelessWidget {
  const AppChatMessageList({
    super.key,
    required this.messages,
    required this.currentUserId,
    this.groupingWindow = const Duration(minutes: 5),
    this.showAvatars = true,
    this.showDateSeparators = true,
    this.collapsedMaxLines = 6,
    this.onMessageTap,
    this.onMessageLongPress,
    this.onReactionTap,
    this.onImageTap,
    this.onRetry,
    this.controller,
    this.padding,
    this.shrinkWrap = false,
    this.physics,
    this.now,
    this.todayLabel = 'Today',
    this.yesterdayLabel = 'Yesterday',
    this.dateFormatter,
    this.sentBubbleColor,
    this.sentTextColor,
    this.receivedBubbleColor,
    this.receivedTextColor,
    this.emptyBuilder,
  });

  final List<ChatMessage> messages;
  final String currentUserId;
  final Duration groupingWindow;
  final bool showAvatars;
  final bool showDateSeparators;
  final int? collapsedMaxLines;
  final ValueChanged<ChatMessage>? onMessageTap;
  final ValueChanged<ChatMessage>? onMessageLongPress;
  final void Function(ChatMessage message, String emoji)? onReactionTap;
  final void Function(ChatMessage message, int imageIndex)? onImageTap;
  final ValueChanged<ChatMessage>? onRetry;
  final ScrollController? controller;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  /// Reference "now" for Today / Yesterday labels. Defaults to the clock.
  final DateTime? now;
  final String todayLabel;
  final String yesterdayLabel;

  /// Formats older dates. Defaults to `MaterialLocalizations.formatMediumDate`.
  final String Function(DateTime date)? dateFormatter;
  final Color? sentBubbleColor;
  final Color? sentTextColor;
  final Color? receivedBubbleColor;
  final Color? receivedTextColor;
  final WidgetBuilder? emptyBuilder;

  @override
  Widget build(BuildContext context) {
    if (messages.isEmpty && emptyBuilder != null) return emptyBuilder!(context);
    final entries = groupMessages(
      messages,
      currentUserId: currentUserId,
      window: groupingWindow,
      dateSeparators: showDateSeparators,
    );
    final loc = MaterialLocalizations.of(context);
    final format = dateFormatter ?? loc.formatMediumDate;
    final reference = now ?? DateTime.now();

    return ListView.builder(
      controller: controller,
      shrinkWrap: shrinkWrap,
      physics: physics,
      padding: padding ?? const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        return switch (entries[index]) {
          ChatDateSeparatorEntry(:final date) => AppChatDateSeparator(
            label: chatDateLabel(
              date,
              now: reference,
              formatDate: format,
              today: todayLabel,
              yesterday: yesterdayLabel,
            ),
          ),
          ChatMessageEntry(:final message, :final direction, :final position) =>
            AppChatBubble(
              key: ValueKey(message.id),
              message: message,
              direction: direction,
              position: position,
              showAvatar: showAvatars,
              maxLines: collapsedMaxLines,
              backgroundColor: direction == BubbleDirection.sent
                  ? sentBubbleColor
                  : receivedBubbleColor,
              foregroundColor: direction == BubbleDirection.sent
                  ? sentTextColor
                  : receivedTextColor,
              onTap: onMessageTap == null ? null : () => onMessageTap!(message),
              onLongPress: onMessageLongPress == null
                  ? null
                  : () => onMessageLongPress!(message),
              onReactionTap: onReactionTap == null
                  ? null
                  : (emoji) => onReactionTap!(message, emoji),
              onImageTap: onImageTap == null
                  ? null
                  : (i) => onImageTap!(message, i),
              onRetry: onRetry == null ? null : () => onRetry!(message),
            ),
        };
      },
    );
  }
}

/// Centered pill label separating days in a conversation.
///
/// ```dart
/// AppChatDateSeparator(label: 'Today')
/// ```
class AppChatDateSeparator extends StatelessWidget {
  const AppChatDateSeparator({
    super.key,
    required this.label,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String label;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: backgroundColor ?? context.colors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Text(
                label,
                style: context.textStyles.labelMedium?.copyWith(
                  color: foregroundColor ?? context.colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
