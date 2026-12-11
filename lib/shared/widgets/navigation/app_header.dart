import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Visual style of an [AppHeader].
enum AppHeaderVariant {
  /// Regular M3 small top app bar.
  standard,

  /// Taller bar with a large, bold title (iOS "large title"-like).
  large,

  /// No background or elevation — for headers over images / colored areas.
  transparent,
}

/// The app's top bar. Implements [PreferredSizeWidget] so it can be passed
/// directly to `Scaffold.appBar`.
///
/// A back button (or drawer menu button) is added automatically when the
/// route can pop, unless [leading] is given or [automaticallyImplyLeading]
/// is false.
///
/// ```dart
/// Scaffold(
///   appBar: AppHeader(
///     title: 'Inbox',
///     subtitle: '3 unread',
///     onSearch: () => openSearch(),
///     actions: [IconButton(tooltip: 'More', icon: Icon(Icons.more_vert), onPressed: () {})],
///     bottom: AppTabBar(tabs: tabs, selectedIndex: i, onChanged: setTab),
///   ),
/// )
/// ```
class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({
    super.key,
    this.title,
    this.titleWidget,
    this.subtitle,
    this.leading,
    this.actions,
    this.centerTitle,
    this.bottom,
    this.variant = AppHeaderVariant.standard,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.automaticallyImplyLeading = true,
    this.onSearch,
    this.searchTooltip = 'Search',
    this.searchAction,
  });

  final String? title;

  /// Custom title widget; takes precedence over [title] / [subtitle].
  final Widget? titleWidget;
  final String? subtitle;
  final Widget? leading;
  final List<Widget>? actions;
  final bool? centerTitle;

  /// Widget below the toolbar, e.g. an [AppTabBar].
  final PreferredSizeWidget? bottom;
  final AppHeaderVariant variant;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final bool automaticallyImplyLeading;

  /// When set, a search icon button is shown before [actions].
  final VoidCallback? onSearch;
  final String searchTooltip;

  /// Custom search slot (e.g. a `SearchAnchor`); takes precedence over
  /// [onSearch].
  final Widget? searchAction;

  bool get _hasSubtitle => subtitle != null && titleWidget == null;

  double get _toolbarHeight => switch (variant) {
    AppHeaderVariant.large => kToolbarHeight + AppSpacing.xxxl,
    _ when _hasSubtitle => kToolbarHeight + AppSpacing.md,
    _ => kToolbarHeight,
  };

  @override
  Size get preferredSize =>
      Size.fromHeight(_toolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = context.textStyles;
    final isLarge = variant == AppHeaderVariant.large;
    final isTransparent = variant == AppHeaderVariant.transparent;
    final fg = foregroundColor ?? colors.onSurface;

    final titleStyle =
        (isLarge
                ? styles.headlineSmall?.copyWith(fontWeight: FontWeight.w700)
                : _hasSubtitle
                ? styles.titleMedium
                : styles.titleLarge)
            ?.copyWith(color: fg);

    Widget? titleChild = titleWidget;
    if (titleChild == null && title != null) {
      final text = Text(
        title!,
        style: titleStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
      titleChild = subtitle == null
          ? text
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: (centerTitle ?? false)
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                text,
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: styles.bodySmall?.copyWith(
                    color: foregroundColor ?? colors.onSurfaceVariant,
                  ),
                ),
              ],
            );
    }

    final allActions = <Widget>[
      if (searchAction != null)
        searchAction!
      else if (onSearch != null)
        IconButton(
          tooltip: searchTooltip,
          icon: const Icon(Icons.search),
          onPressed: onSearch,
        ),
      ...?actions,
    ];

    return AppBar(
      title: titleChild,
      leading: leading,
      automaticallyImplyLeading: automaticallyImplyLeading,
      actions: allActions.isEmpty ? null : allActions,
      centerTitle: centerTitle,
      bottom: bottom,
      toolbarHeight: _toolbarHeight,
      titleSpacing: isLarge ? AppSpacing.lg : null,
      backgroundColor:
          backgroundColor ?? (isTransparent ? Colors.transparent : null),
      foregroundColor: fg,
      surfaceTintColor: isTransparent ? Colors.transparent : null,
      shadowColor: isTransparent ? Colors.transparent : null,
      elevation: elevation ?? (isTransparent ? AppElevation.none : null),
      scrolledUnderElevation: isTransparent ? AppElevation.none : null,
    );
  }
}
