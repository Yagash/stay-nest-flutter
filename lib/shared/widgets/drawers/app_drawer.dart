import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../navigation/app_nav_item.dart';

/// Navigation drawer driven by the shared [AppNavItem] model.
///
/// Pass either a flat [items] list or grouped [sections] (rendered with
/// titles and dividers). [selectedIndex] is the index across all items in
/// order. The active item uses the theme's `secondaryContainer` /
/// `onSecondaryContainer` (overridable) with a bold label and is announced
/// as selected.
///
/// Works as `Scaffold.drawer` (closes itself on selection) or inline, e.g. as
/// a permanent side panel.
///
/// ```dart
/// Scaffold(
///   drawer: AppDrawer(
///     header: AppDrawerHeader(title: 'Jane Doe'),
///     items: items,
///     selectedIndex: index,
///     onSelected: (i) => setState(() => index = i),
///     footer: ListTile(leading: Icon(Icons.logout), title: Text('Sign out')),
///   ),
/// )
/// ```
class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    this.items,
    this.sections,
    required this.selectedIndex,
    required this.onSelected,
    this.header,
    this.footer,
    this.closeOnSelect = true,
    this.backgroundColor,
    this.selectedColor,
    this.selectedForegroundColor,
    this.foregroundColor,
    this.width,
    this.elevation,
    this.semanticLabel = 'Navigation menu',
  }) : assert(
         (items == null) != (sections == null),
         'Provide either items or sections',
       );

  final List<AppNavItem>? items;
  final List<AppNavSection>? sections;
  final int? selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget? header;
  final Widget? footer;

  /// Closes the enclosing Scaffold drawer after a selection.
  final bool closeOnSelect;
  final Color? backgroundColor;

  /// Active item container color. Defaults to `colors.secondaryContainer`.
  final Color? selectedColor;

  /// Active item icon/label color. Defaults to `colors.onSecondaryContainer`.
  final Color? selectedForegroundColor;
  final Color? foregroundColor;
  final double? width;
  final double? elevation;
  final String semanticLabel;

  List<AppNavSection> get _sections =>
      sections ?? [AppNavSection(items: items!)];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final activeBg = selectedColor ?? colors.secondaryContainer;
    final activeFg = selectedForegroundColor ?? colors.onSecondaryContainer;
    final fg = foregroundColor ?? colors.onSurfaceVariant;

    void select(int index) {
      onSelected(index);
      if (closeOnSelect) Scaffold.maybeOf(context)?.closeDrawer();
    }

    final children = <Widget>[];
    var flatIndex = 0;
    for (var s = 0; s < _sections.length; s++) {
      final section = _sections[s];
      if (s > 0) {
        children.add(
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.sm,
            ),
            child: Divider(height: 1),
          ),
        );
      }
      if (section.title != null) {
        children.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.xl,
              AppSpacing.sm,
            ),
            child: Semantics(
              header: true,
              child: Text(
                section.title!,
                style: context.textStyles.titleSmall?.copyWith(color: fg),
              ),
            ),
          ),
        );
      }
      for (final item in section.items) {
        final index = flatIndex++;
        final selected = index == selectedIndex;
        Widget tile = Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: ListTile(
            selected: selected,
            selectedTileColor: activeBg,
            selectedColor: activeFg,
            iconColor: fg,
            textColor: fg,
            minTileHeight: AppSpacing.minTouchTarget + AppSpacing.sm,
            shape: const StadiumBorder(),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
            ),
            leading: item.buildIcon(selected: selected),
            title: Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.labelLarge?.copyWith(
                color: selected ? activeFg : fg,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            onTap: () => select(index),
          ),
        );
        if (item.tooltip != null) {
          tile = Tooltip(message: item.tooltip, child: tile);
        }
        children.add(tile);
      }
    }

    return Drawer(
      backgroundColor: backgroundColor,
      width: width,
      elevation: elevation,
      semanticLabel: semanticLabel,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?header,
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                children: children,
              ),
            ),
            if (footer != null) ...[const Divider(height: 1), footer!],
          ],
        ),
      ),
    );
  }
}
