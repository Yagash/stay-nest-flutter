import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Header block for [AppDrawer]: avatar, title and subtitle.
///
/// ```dart
/// AppDrawerHeader(
///   title: 'Jane Doe',
///   subtitle: 'jane@example.com',
///   avatar: CircleAvatar(child: Text('JD')),
/// )
/// ```
class AppDrawerHeader extends StatelessWidget {
  const AppDrawerHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.avatar,
    this.trailing,
    this.backgroundColor,
    this.foregroundColor,
    this.padding,
  });

  final String title;
  final String? subtitle;
  final Widget? avatar;

  /// Optional widget at the end of the row (e.g. a settings button).
  final Widget? trailing;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final fg = foregroundColor ?? context.colors.onSurface;
    return Container(
      color: backgroundColor,
      padding:
          padding ??
          const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
      child: Row(
        children: [
          if (avatar != null) ...[
            avatar!,
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.titleMedium?.copyWith(color: fg),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.bodySmall?.copyWith(
                      color: foregroundColor ?? context.colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
