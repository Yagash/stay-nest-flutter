import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'app_bubble_images.dart';
import 'app_bubble_reactions.dart';
import 'app_bubble_status_icon.dart';
import 'app_chat_avatar.dart';
import 'app_expandable_text.dart';
import 'chat_message.dart';

/// Corner radii for a bubble at [position] in a group.
///
/// The corners on the bubble's own side ([alignEnd] = right in LTR) shrink to
/// [joinRadius] where it joins a neighbour, and the bottom corner of the last
/// / single bubble becomes a "tail" ([tailRadius]).
BorderRadiusDirectional bubbleBorderRadius(
  BubblePosition position, {
  required bool alignEnd,
  double radius = AppRadius.xl,
  double joinRadius = AppRadius.sm,
  double tailRadius = AppRadius.none,
}) {
  final (top, bottom) = switch (position) {
    BubblePosition.single => (radius, tailRadius),
    BubblePosition.first => (radius, joinRadius),
    BubblePosition.middle => (joinRadius, joinRadius),
    BubblePosition.last => (joinRadius, tailRadius),
  };
  final big = Radius.circular(radius);
  return BorderRadiusDirectional.only(
    topStart: alignEnd ? big : Radius.circular(top),
    bottomStart: alignEnd ? big : Radius.circular(bottom),
    topEnd: alignEnd ? Radius.circular(top) : big,
    bottomEnd: alignEnd ? Radius.circular(bottom) : big,
  );
}

/// A chat message bubble with grouping, avatar, sender name, timestamp,
/// delivery status, collapsible text, image attachments and reactions.
///
/// Direction comes from [direction] or [isMe] (sent = `true`). Sent bubbles
/// default to the end side and primary colors; received bubbles to the start
/// side and surfaceContainerHighest. [alignment] overrides the side
/// independently of direction.
///
/// ```dart
/// AppChatBubble(
///   message: message,
///   isMe: message.senderId == me,
///   position: BubblePosition.last,
///   onReactionTap: (emoji) => toggle(message, emoji),
///   onLongPress: () => showAppReactionPicker(context),
/// )
/// ```
class AppChatBubble extends StatelessWidget {
  const AppChatBubble({
    super.key,
    required this.message,
    this.direction,
    this.isMe,
    this.alignment,
    this.position = BubblePosition.single,
    this.showAvatar = true,
    this.showTimestamp = true,
    this.showStatus = true,
    this.showSenderName = true,
    this.maxLines,
    this.maxWidthFactor = 0.75,
    this.onTap,
    this.onLongPress,
    this.onReactionTap,
    this.onImageTap,
    this.onRetry,
    this.backgroundColor,
    this.foregroundColor,
    this.metaColor,
    this.readStatusColor,
    this.borderRadius,
    this.padding,
    this.margin,
    this.avatarRadius,
    this.textStyle,
  });

  final ChatMessage message;

  /// Takes precedence over [isMe]. Defaults to received.
  final BubbleDirection? direction;
  final bool? isMe;

  /// Overrides which side the bubble sits on (item: alignment override).
  final BubbleAlignment? alignment;
  final BubblePosition position;

  /// Reserve an avatar column for received bubbles; the avatar itself is only
  /// drawn on the last / single bubble of a group.
  final bool showAvatar;
  final bool showTimestamp;

  /// Status ticks are only shown on sent bubbles.
  final bool showStatus;

  /// Sender name is only shown on the first / single received bubble.
  final bool showSenderName;

  /// Collapses long text with a "Read more" toggle. Null = never collapse.
  final int? maxLines;

  /// Fraction of available width a bubble may take. Defaults to 0.75.
  final double maxWidthFactor;

  final VoidCallback? onTap;

  /// Typically used to show a reaction picker.
  final VoidCallback? onLongPress;
  final ValueChanged<String>? onReactionTap;
  final ValueChanged<int>? onImageTap;

  /// When set and status is failed, a retry button is shown next to the bubble.
  final VoidCallback? onRetry;

  final Color? backgroundColor;
  final Color? foregroundColor;

  /// Timestamp / non-read status color. Defaults to foreground at 70% alpha.
  final Color? metaColor;
  final Color? readStatusColor;
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsetsGeometry? padding;

  /// Outer spacing. Defaults to a small gap inside groups, larger between.
  final EdgeInsetsGeometry? margin;
  final double? avatarRadius;
  final TextStyle? textStyle;

  BubbleDirection get resolvedDirection =>
      direction ??
      (isMe == true ? BubbleDirection.sent : BubbleDirection.received);

  bool get _isSent => resolvedDirection == BubbleDirection.sent;

  bool get _alignEnd =>
      (alignment ?? (_isSent ? BubbleAlignment.end : BubbleAlignment.start)) ==
      BubbleAlignment.end;

  bool get _isGroupEnd =>
      position == BubblePosition.last || position == BubblePosition.single;

  bool get _isGroupStart =>
      position == BubblePosition.first || position == BubblePosition.single;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bg =
        backgroundColor ??
        (_isSent ? colors.primary : colors.surfaceContainerHighest);
    final fg =
        foregroundColor ?? (_isSent ? colors.onPrimary : colors.onSurface);
    final meta = metaColor ?? fg.withValues(alpha: 0.75);
    final readColor =
        readStatusColor ??
        (bg == colors.primary ? colors.inversePrimary : colors.primary);
    final avatarR = avatarRadius ?? AppSpacing.lg;
    final hasAvatarColumn = showAvatar && !_isSent;

    final bubble = _buildBubble(context, bg, fg, meta, readColor);

    final column = Column(
      crossAxisAlignment: _alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showSenderName &&
            !_isSent &&
            _isGroupStart &&
            message.senderName != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.sm,
              end: AppSpacing.sm,
              bottom: AppSpacing.xxs,
            ),
            child: Text(
              message.senderName!,
              style: context.textStyles.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        bubble,
        if (message.reactions.isNotEmpty)
          AppBubbleReactions(
            reactions: message.reactions,
            onReactionTap: onReactionTap,
            alignment: _alignEnd ? WrapAlignment.end : WrapAlignment.start,
          ),
      ],
    );

    final retry = onRetry != null && message.status == MessageStatus.failed
        ? IconButton(
            tooltip: 'Retry sending',
            onPressed: onRetry,
            icon: Icon(Icons.refresh, color: colors.error),
          )
        : null;

    return Padding(
      padding:
          margin ??
          EdgeInsets.only(
            top: _isGroupStart ? AppSpacing.sm : AppSpacing.xxs,
            left: AppSpacing.sm,
            right: AppSpacing.sm,
          ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final reserved = hasAvatarColumn ? avatarR * 2 + AppSpacing.sm : 0.0;
          final maxBubble =
              (constraints.maxWidth - reserved) * maxWidthFactor.clamp(0, 1);
          final children = <Widget>[
            if (hasAvatarColumn) ...[
              _isGroupEnd
                  ? AppChatAvatar(
                      name: message.senderName,
                      imageUrl: message.senderAvatarUrl,
                      radius: avatarR,
                    )
                  : SizedBox(width: avatarR * 2),
              const SizedBox(width: AppSpacing.sm),
            ],
            if (retry != null && _alignEnd) retry,
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxBubble),
                child: column,
              ),
            ),
            if (retry != null && !_alignEnd) retry,
          ];
          return Row(
            mainAxisAlignment: _alignEnd
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: _alignEnd && hasAvatarColumn
                ? children.reversed.toList()
                : children,
          );
        },
      ),
    );
  }

  Widget _buildBubble(
    BuildContext context,
    Color bg,
    Color fg,
    Color meta,
    Color readColor,
  ) {
    final radius =
        borderRadius ?? bubbleBorderRadius(position, alignEnd: _alignEnd);
    final textStyle = context.textStyles.bodyMedium
        ?.copyWith(color: fg)
        .merge(this.textStyle);
    final loc = MaterialLocalizations.of(context);
    final time = loc.formatTimeOfDay(
      TimeOfDay.fromDateTime(message.timestamp),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final showMetaStatus = showStatus && _isSent;

    final metaRow = (showTimestamp || showMetaStatus)
        ? Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            children: [
              if (showTimestamp)
                Text(
                  time,
                  style: context.textStyles.labelSmall?.copyWith(color: meta),
                ),
              if (showMetaStatus)
                AppBubbleStatusIcon(
                  status: message.status,
                  color: meta,
                  readColor: readColor,
                ),
            ],
          )
        : null;

    final textWidget = message.hasText
        ? AppExpandableText(
            message.text!,
            maxLines: maxLines,
            style: textStyle,
            linkColor: fg,
          )
        : null;

    // Short text and the meta row share one line; long text pushes the meta
    // row onto its own line, aligned to the end.
    final body = Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xxs,
      children: [?textWidget, ?metaRow],
    );

    final content = Column(
      crossAxisAlignment: message.hasImages
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (message.hasImages) ...[
          AppBubbleImages(images: message.images, onImageTap: onImageTap),
          if (textWidget != null || metaRow != null)
            const SizedBox(height: AppSpacing.xs),
        ],
        if (textWidget != null || metaRow != null) body,
      ],
    );

    return Semantics(
      container: true,
      label:
          '${_isSent ? 'You' : message.senderName ?? 'Message'}'
          '${showTimestamp ? ', $time' : ''}'
          '${message.status == MessageStatus.failed ? ', failed to send' : ''}',
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding:
                padding ??
                EdgeInsets.all(
                  message.hasImages && !message.hasText
                      ? AppSpacing.xs
                      : AppSpacing.md,
                ),
            child: content,
          ),
        ),
      ),
    );
  }
}
