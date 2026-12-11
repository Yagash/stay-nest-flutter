import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Surface style of an [AppCard].
enum AppCardVariant {
  /// Filled `surfaceContainer`, no elevation.
  standard,

  /// Surface with an `outlineVariant` border.
  outlined,

  /// Low surface container with elevation/shadow.
  elevated,
}

/// The design system card.
///
/// Optional slots: [header] (full-bleed, e.g. an image), a title row made of
/// [leading] / [title] / [subtitle] / [trailing], a body [child], and a
/// [footer] (e.g. action buttons). Pass [onTap] to make the whole card
/// clickable (ripple, keyboard focus, button semantics).
///
/// ```dart
/// AppCard(
///   variant: AppCardVariant.outlined,
///   title: 'Monthly report',
///   subtitle: 'Updated 2h ago',
///   leading: Icon(Icons.bar_chart),
///   onTap: () => openReport(),
///   child: Text('Revenue is up 12%.'),
/// )
/// ```
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    this.variant = AppCardVariant.standard,
    this.child,
    this.header,
    this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.footer,
    this.onTap,
    this.onLongPress,
    this.padding,
    this.margin,
    this.radius,
    this.color,
    this.borderColor,
    this.elevation,
    this.semanticLabel,
    this.width,
  });

  final AppCardVariant variant;
  final Widget? child;
  final Widget? header;
  final String? title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final Widget? footer;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Inner padding of the content area. Defaults to [AppSpacing.lg].
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? radius;
  final Color? color;
  final Color? borderColor;
  final double? elevation;

  /// Label for the clickable card when the content isn't self-describing.
  final String? semanticLabel;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shapeRadius = BorderRadius.circular(radius ?? AppRadius.lg);
    final side = variant == AppCardVariant.outlined
        ? BorderSide(color: borderColor ?? c.outlineVariant)
        : (borderColor != null
              ? BorderSide(color: borderColor!)
              : BorderSide.none);
    final bg =
        color ??
        switch (variant) {
          AppCardVariant.standard => c.surfaceContainer,
          AppCardVariant.outlined => c.surface,
          AppCardVariant.elevated => c.surfaceContainerLow,
        };
    final elev =
        elevation ??
        (variant == AppCardVariant.elevated
            ? AppElevation.medium
            : AppElevation.none);

    final contentPadding = padding ?? const EdgeInsets.all(AppSpacing.lg);
    final hasTitleRow =
        title != null ||
        subtitle != null ||
        leading != null ||
        trailing != null;

    final body = <Widget>[
      if (hasTitleRow) _TitleRow(card: this),
      if (hasTitleRow && child != null) const SizedBox(height: AppSpacing.md),
      ?child,
      if (footer != null) ...[
        if (hasTitleRow || child != null) const SizedBox(height: AppSpacing.md),
        footer!,
      ],
    ];

    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?header,
        if (body.isNotEmpty)
          Padding(
            padding: contentPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: body,
            ),
          ),
      ],
    );

    if (onTap != null || onLongPress != null) {
      content = Semantics(
        button: true,
        label: semanticLabel,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: shapeRadius,
          child: content,
        ),
      );
    }

    final card = Card(
      margin: margin ?? EdgeInsets.zero,
      color: bg,
      elevation: elev,
      shadowColor: c.shadow,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: shapeRadius, side: side),
      child: content,
    );
    return width == null ? card : SizedBox(width: width, child: card);
  }
}

class _TitleRow extends StatelessWidget {
  const _TitleRow({required this.card});

  final AppCard card;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (card.leading != null) ...[
          card.leading!,
          const SizedBox(width: AppSpacing.md),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (card.title != null)
                Text(card.title!, style: context.textStyles.titleMedium),
              if (card.subtitle != null)
                Text(
                  card.subtitle!,
                  style: context.textStyles.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        if (card.trailing != null) ...[
          const SizedBox(width: AppSpacing.md),
          card.trailing!,
        ],
      ],
    );
  }
}
