import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Small circular avatar for chat bubbles. Shows [imageUrl] when it loads and
/// falls back to the initials of [name] (or a person icon).
///
/// ```dart
/// AppChatAvatar(name: 'Ada Lovelace', imageUrl: user.avatarUrl)
/// ```
class AppChatAvatar extends StatelessWidget {
  const AppChatAvatar({
    super.key,
    this.name,
    this.imageUrl,
    this.radius,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String? name;
  final String? imageUrl;

  /// Defaults to [AppSpacing.lg] (32 px diameter).
  final double? radius;
  final Color? backgroundColor;
  final Color? foregroundColor;

  /// Up to two initials from [name], e.g. "Ada Lovelace" -> "AL".
  static String initialsOf(String? name) {
    if (name == null) return '';
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    final first = parts.first.characters.first;
    final last = parts.length > 1 ? parts.last.characters.first : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final r = radius ?? AppSpacing.lg;
    final initials = initialsOf(name);
    final fg = foregroundColor ?? context.colors.onSecondaryContainer;
    final url = imageUrl;
    return Semantics(
      label: name == null ? 'Avatar' : 'Avatar of $name',
      image: true,
      child: ExcludeSemantics(
        child: CircleAvatar(
          radius: r,
          backgroundColor: backgroundColor ?? context.colors.secondaryContainer,
          foregroundColor: fg,
          foregroundImage: url == null || url.isEmpty
              ? null
              : NetworkImage(url),
          onForegroundImageError: url == null || url.isEmpty ? null : (_, _) {},
          child: initials.isEmpty
              ? Icon(Icons.person, size: r, color: fg)
              : Text(
                  initials,
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  style: context.textStyles.labelMedium?.copyWith(color: fg),
                ),
        ),
      ),
    );
  }
}
