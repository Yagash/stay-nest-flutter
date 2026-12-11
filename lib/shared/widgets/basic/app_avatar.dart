import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Preset diameters for [AppAvatar].
enum AppAvatarSize {
  xs(24),
  sm(32),
  md(40),
  lg(56),
  xl(72);

  const AppAvatarSize(this.diameter);
  final double diameter;
}

/// Presence indicator shown at the bottom-right of an [AppAvatar].
enum AppAvatarStatus { online, away, busy, offline }

/// A circular avatar showing, in priority order: a network image
/// ([imageUrl]), an [icon], or the initials of [name]. If the image fails to
/// load, the initials (or icon) remain visible as a fallback.
///
/// The background color is derived deterministically from [name] using the
/// theme's container colors, so the same person always gets the same color.
///
/// ```dart
/// AppAvatar(
///   name: 'Ada Lovelace',
///   imageUrl: user.photoUrl,
///   size: AppAvatarSize.lg,
///   status: AppAvatarStatus.online,
///   onTap: openProfile,
/// )
/// ```
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.imageUrl,
    this.image,
    this.name,
    this.icon,
    this.size = AppAvatarSize.md,
    this.diameter,
    this.status,
    this.onTap,
    this.backgroundColor,
    this.foregroundColor,
    this.semanticLabel,
  });

  final String? imageUrl;

  /// Explicit image provider; wins over [imageUrl].
  final ImageProvider? image;
  final String? name;
  final IconData? icon;
  final AppAvatarSize size;

  /// Custom diameter; wins over [size].
  final double? diameter;
  final AppAvatarStatus? status;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final String? semanticLabel;

  /// Up to two uppercase initials from [name] ("Ada Lovelace" -> "AL").
  static String initialsOf(String? name) {
    final parts = (name ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    final first = parts.first.characters.first;
    final last = parts.length > 1 ? parts.last.characters.first : '';
    return (first + last).toUpperCase();
  }

  static (Color, Color) _paletteFor(BuildContext context, String? name) {
    final c = context.colors;
    final s = context.semantic;
    final palette = <(Color, Color)>[
      (c.primaryContainer, c.onPrimaryContainer),
      (c.secondaryContainer, c.onSecondaryContainer),
      (c.tertiaryContainer, c.onTertiaryContainer),
      (s.successContainer, s.onSuccessContainer),
      (s.infoContainer, s.onInfoContainer),
      (s.warningContainer, s.onWarningContainer),
    ];
    if (name == null || name.isEmpty) {
      return (c.surfaceContainerHighest, c.onSurfaceVariant);
    }
    var hash = 0;
    for (final unit in name.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return palette[hash % palette.length];
  }

  TextStyle? _initialsStyle(BuildContext context, double d) {
    final t = context.textStyles;
    if (d <= 28) return t.labelSmall;
    if (d <= 36) return t.labelMedium;
    if (d <= 48) return t.titleSmall;
    if (d <= 64) return t.titleLarge;
    return t.headlineSmall;
  }

  Color _statusColor(BuildContext context, AppAvatarStatus s) => switch (s) {
    AppAvatarStatus.online => context.semantic.success,
    AppAvatarStatus.away => context.semantic.warning,
    AppAvatarStatus.busy => context.semantic.error,
    AppAvatarStatus.offline => context.colors.outline,
  };

  @override
  Widget build(BuildContext context) {
    final d = diameter ?? size.diameter;
    final (paletteBg, paletteFg) = _paletteFor(context, name);
    final bg = backgroundColor ?? paletteBg;
    final fg = foregroundColor ?? paletteFg;
    final initials = initialsOf(name);
    final provider =
        image ?? (imageUrl == null ? null : NetworkImage(imageUrl!));

    final fallback = icon != null || initials.isEmpty
        ? Icon(icon ?? Icons.person_outline, size: d * 0.55, color: fg)
        : Padding(
            padding: EdgeInsets.all(d * 0.15),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                initials,
                style: _initialsStyle(context, d)?.copyWith(color: fg),
              ),
            ),
          );

    Widget avatar = CircleAvatar(
      radius: d / 2,
      backgroundColor: bg,
      foregroundColor: fg,
      foregroundImage: provider,
      // Swallow the error: the initials/icon child stays visible.
      onForegroundImageError: provider == null ? null : (_, _) {},
      child: fallback,
    );

    if (status != null) {
      final dot = (d * 0.28).clamp(AppSpacing.sm, AppSpacing.lg);
      avatar = Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          PositionedDirectional(
            end: 0,
            bottom: 0,
            child: Container(
              width: dot,
              height: dot,
              decoration: BoxDecoration(
                color: _statusColor(context, status!),
                shape: BoxShape.circle,
                border: Border.all(
                  color: context.colors.surface,
                  width: AppSpacing.xxs,
                ),
              ),
            ),
          ),
        ],
      );
    }

    avatar = SizedBox.square(dimension: d, child: avatar);

    if (onTap != null) {
      avatar = ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AppSpacing.minTouchTarget,
          minHeight: AppSpacing.minTouchTarget,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Center(widthFactor: 1, heightFactor: 1, child: avatar),
          ),
        ),
      );
    }

    final label = [
      semanticLabel ?? name ?? 'Avatar',
      if (status != null) status!.name,
    ].join(', ');
    return Semantics(
      label: label,
      image: onTap == null,
      button: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: avatar,
    );
  }
}
