import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// One crumb in [AppBreadcrumbs].
@immutable
class AppBreadcrumb {
  const AppBreadcrumb({required this.label, this.onTap, this.icon});

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
}

/// How [AppBreadcrumbs] behaves when it doesn't fit in one line.
enum AppBreadcrumbsOverflow { wrap, scroll }

/// Breadcrumb trail. The last item is the current page: it is not tappable
/// and is announced as "current page".
///
/// With [maxItems], middle items collapse into a "…" button that opens a menu
/// listing the hidden crumbs.
///
/// ```dart
/// AppBreadcrumbs(
///   maxItems: 3,
///   items: [
///     AppBreadcrumb(label: 'Home', icon: Icons.home, onTap: () => go('/')),
///     AppBreadcrumb(label: 'Shop', onTap: () => go('/shop')),
///     AppBreadcrumb(label: 'Shoes', onTap: () => go('/shop/shoes')),
///     const AppBreadcrumb(label: 'Running'),
///   ],
/// )
/// ```
class AppBreadcrumbs extends StatelessWidget {
  const AppBreadcrumbs({
    super.key,
    required this.items,
    this.separator,
    this.maxItems,
    this.overflow = AppBreadcrumbsOverflow.wrap,
    this.linkColor,
    this.currentColor,
    this.textStyle,
    this.semanticLabel = 'Breadcrumb',
    this.collapsedTooltip = 'Show hidden pages',
  }) : assert(maxItems == null || maxItems >= 2, 'maxItems must be >= 2');

  final List<AppBreadcrumb> items;

  /// Widget between crumbs. Defaults to a chevron icon.
  final Widget? separator;

  /// Max visible crumbs (including the "…" button is NOT counted). When the
  /// list is longer, the first crumb and the last `maxItems - 1` crumbs are
  /// shown.
  final int? maxItems;
  final AppBreadcrumbsOverflow overflow;
  final Color? linkColor;
  final Color? currentColor;
  final TextStyle? textStyle;
  final String semanticLabel;
  final String collapsedTooltip;

  /// Splits [items] into (visible-before, hidden, visible-after) according to
  /// [maxItems]. Exposed for testing.
  static ({
    List<AppBreadcrumb> head,
    List<AppBreadcrumb> hidden,
    List<AppBreadcrumb> tail,
  })
  collapse(List<AppBreadcrumb> items, int? maxItems) {
    if (maxItems == null || items.length <= maxItems) {
      return (head: items, hidden: const [], tail: const []);
    }
    final tailCount = maxItems - 1;
    return (
      head: items.sublist(0, 1),
      hidden: items.sublist(1, items.length - tailCount),
      tail: items.sublist(items.length - tailCount),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final colors = context.colors;
    final base = textStyle ?? context.textStyles.bodyMedium;
    final parts = collapse(items, maxItems);
    final sep =
        separator ??
        Icon(
          Icons.chevron_right,
          size: AppSpacing.lg + AppSpacing.xxs,
          color: colors.onSurfaceVariant,
        );

    final canFlex = overflow == AppBreadcrumbsOverflow.wrap;
    Widget crumb(AppBreadcrumb item, {required bool isLast}) {
      final color = isLast
          ? (currentColor ?? colors.onSurface)
          : (linkColor ?? colors.primary);
      final style = base?.copyWith(
        color: color,
        fontWeight: isLast ? FontWeight.w600 : null,
      );
      final content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (item.icon != null) ...[
            Icon(item.icon, size: AppSpacing.lg + AppSpacing.xxs, color: color),
            const SizedBox(width: AppSpacing.xs),
          ],
          if (canFlex)
            Flexible(
              child: Text(
                item.label,
                style: style,
                overflow: TextOverflow.ellipsis,
              ),
            )
          else
            Text(item.label, style: style),
        ],
      );
      if (isLast) {
        return Semantics(
          container: true,
          label: '${item.label}, current page',
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: content,
          ),
        );
      }
      if (item.onTap == null) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: content,
        );
      }
      return TextButton(
        onPressed: item.onTap,
        style: TextButton.styleFrom(
          foregroundColor: color,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          minimumSize: const Size(AppSpacing.minTouchTarget, 0),
        ),
        child: content,
      );
    }

    final ellipsis = PopupMenuButton<int>(
      tooltip: collapsedTooltip,
      itemBuilder: (_) => [
        for (var i = 0; i < parts.hidden.length; i++)
          PopupMenuItem(
            value: i,
            enabled: parts.hidden[i].onTap != null,
            child: Text(parts.hidden[i].label),
          ),
      ],
      onSelected: (i) => parts.hidden[i].onTap?.call(),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AppSpacing.minTouchTarget,
          minHeight: AppSpacing.minTouchTarget,
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            '…',
            style: base?.copyWith(color: linkColor ?? colors.primary),
          ),
        ),
      ),
    );

    final children = <Widget>[];
    void add(Widget w) {
      if (children.isNotEmpty) children.add(ExcludeSemantics(child: sep));
      children.add(w);
    }

    final visible = [...parts.head, ...parts.tail];
    for (var i = 0; i < visible.length; i++) {
      if (i == parts.head.length && parts.hidden.isNotEmpty) add(ellipsis);
      add(crumb(visible[i], isLast: i == visible.length - 1));
    }

    final Widget body = switch (overflow) {
      AppBreadcrumbsOverflow.wrap => Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: children,
      ),
      AppBreadcrumbsOverflow.scroll => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        reverse: true,
        child: Row(mainAxisSize: MainAxisSize.min, children: children),
      ),
    };
    return Semantics(container: true, label: semanticLabel, child: body);
  }
}
