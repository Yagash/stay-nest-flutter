import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'pagination_utils.dart';

/// Layout used by [AppPagination].
enum AppPaginationMode {
  /// Full page numbers when they fit, otherwise [compact].
  auto,

  /// Always page number buttons.
  full,

  /// Always "Page X of Y" with prev/next.
  compact,
}

/// Stateless pagination bar: page numbers with ellipses, prev/next (and
/// optional first/last) buttons, an optional page-size dropdown and a
/// "Showing 11–20 of 95" summary. Falls back to a compact
/// "Page 3 of 10" layout on narrow widths.
///
/// Pure UI — it only reports changes through [onPageChanged] /
/// [onPageSizeChanged]; pair it with `AppPaginationController` or your own
/// state.
///
/// ```dart
/// AppPagination(
///   currentPage: page,
///   totalItems: 95,
///   pageSize: 10,
///   pageSizeOptions: const [10, 20, 50],
///   onPageChanged: (p) => setState(() => page = p),
///   onPageSizeChanged: (s) => setState(() { pageSize = s; page = 1; }),
/// )
/// ```
class AppPagination extends StatelessWidget {
  const AppPagination({
    super.key,
    required this.currentPage,
    required this.onPageChanged,
    this.totalPages,
    this.totalItems,
    this.pageSize,
    this.siblingCount = 1,
    this.showFirstLast = false,
    this.showSummary = true,
    this.pageSizeOptions,
    this.onPageSizeChanged,
    this.pageSizeLabel = 'Rows per page',
    this.mode = AppPaginationMode.auto,
    this.enabled = true,
    this.activeColor,
    this.activeTextColor,
    this.textColor,
    this.radius,
    this.itemSpacing,
  }) : assert(
         totalPages != null || (totalItems != null && pageSize != null),
         'Provide totalPages, or totalItems + pageSize',
       );

  /// 1-based current page.
  final int currentPage;

  /// Called with the requested 1-based page. Null disables navigation.
  final ValueChanged<int>? onPageChanged;
  final int? totalPages;
  final int? totalItems;
  final int? pageSize;

  /// Pages shown on each side of the current one.
  final int siblingCount;
  final bool showFirstLast;

  /// Shows "Showing a–b of n" (requires [totalItems] + [pageSize]).
  final bool showSummary;

  /// When set (with [onPageSizeChanged]) shows a page-size dropdown.
  final List<int>? pageSizeOptions;
  final ValueChanged<int>? onPageSizeChanged;
  final String pageSizeLabel;
  final AppPaginationMode mode;
  final bool enabled;

  /// Background of the current page button. Defaults to `primary`.
  final Color? activeColor;

  /// Text of the current page button. Defaults to `onPrimary`.
  final Color? activeTextColor;

  /// Text of other page buttons. Defaults to `onSurface`.
  final Color? textColor;

  /// Page button corner radius. Defaults to [AppRadius.md].
  final double? radius;

  /// Gap between buttons. Defaults to [AppSpacing.xs].
  final double? itemSpacing;

  int get _pages {
    if (totalPages != null) return math.max(1, totalPages!);
    return pageCountFor(totalItems!, pageSize!);
  }

  int get _page => currentPage.clamp(1, _pages);

  bool get _canNavigate => enabled && onPageChanged != null;

  void _go(int page) {
    if (!_canNavigate) return;
    final p = page.clamp(1, _pages);
    if (p != _page) onPageChanged!(p);
  }

  /// "Showing 11–20 of 95", or null when not computable.
  String? get summaryText {
    if (totalItems == null || pageSize == null) return null;
    if (totalItems == 0) return 'No items';
    final start = (_page - 1) * pageSize! + 1;
    final end = math.min(_page * pageSize!, totalItems!);
    return 'Showing $start–$end of $totalItems';
  }

  @override
  Widget build(BuildContext context) {
    final summary = showSummary ? summaryText : null;
    final hasSizePicker =
        pageSizeOptions != null &&
        pageSizeOptions!.isNotEmpty &&
        onPageSizeChanged != null &&
        pageSize != null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final range = paginationRange(
          _page,
          _pages,
          siblingCount: siblingCount,
        );
        final scaler = MediaQuery.textScalerOf(context);
        final gap = itemSpacing ?? AppSpacing.xs;
        final slot = scaler.scale(AppSpacing.minTouchTarget) + gap;
        final navCount = showFirstLast ? 4 : 2;
        final needed = (range.length + navCount) * slot;
        final compact = switch (mode) {
          AppPaginationMode.compact => true,
          AppPaginationMode.full => false,
          AppPaginationMode.auto =>
            constraints.maxWidth.isFinite && needed > constraints.maxWidth,
        };

        final nav = compact
            ? _compactNav(context)
            : _fullNav(context, range, gap);

        final extras = <Widget>[
          if (summary != null)
            Text(
              summary,
              style: context.textStyles.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          if (hasSizePicker) _pageSizePicker(context),
        ];

        return Semantics(
          container: true,
          label: 'Pagination',
          explicitChildNodes: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              nav,
              if (extras.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.lg,
                  runSpacing: AppSpacing.xs,
                  children: extras,
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _navButton({
    required IconData icon,
    required String tooltip,
    required bool active,
    required int target,
  }) {
    return IconButton(
      icon: Icon(icon),
      tooltip: tooltip,
      onPressed: active && _canNavigate ? () => _go(target) : null,
    );
  }

  List<Widget> _leading() => [
    if (showFirstLast)
      _navButton(
        icon: Icons.first_page,
        tooltip: 'First page',
        active: _page > 1,
        target: 1,
      ),
    _navButton(
      icon: Icons.chevron_left,
      tooltip: 'Previous page',
      active: _page > 1,
      target: _page - 1,
    ),
  ];

  List<Widget> _trailing() => [
    _navButton(
      icon: Icons.chevron_right,
      tooltip: 'Next page',
      active: _page < _pages,
      target: _page + 1,
    ),
    if (showFirstLast)
      _navButton(
        icon: Icons.last_page,
        tooltip: 'Last page',
        active: _page < _pages,
        target: _pages,
      ),
  ];

  Widget _fullNav(BuildContext context, List<int?> range, double gap) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: gap,
      runSpacing: gap,
      children: [
        ..._leading(),
        for (final p in range)
          p == null
              ? const _Ellipsis()
              : _PageButton(
                  page: p,
                  selected: p == _page,
                  onTap: _canNavigate ? () => _go(p) : null,
                  activeColor: activeColor,
                  activeTextColor: activeTextColor,
                  textColor: textColor,
                  radius: radius,
                ),
        ..._trailing(),
      ],
    );
  }

  Widget _compactNav(BuildContext context) {
    return Row(
      children: [
        ..._leading(),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              'Page $_page of $_pages',
              textAlign: TextAlign.center,
              style: context.textStyles.bodyMedium,
            ),
          ),
        ),
        ..._trailing(),
      ],
    );
  }

  Widget _pageSizePicker(BuildContext context) {
    final options = {...pageSizeOptions!, pageSize!}.toList()..sort();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            pageSizeLabel,
            style: context.textStyles.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Semantics(
          label: pageSizeLabel,
          child: DropdownButton<int>(
            value: pageSize,
            underline: const SizedBox.shrink(),
            borderRadius: BorderRadius.circular(AppRadius.md),
            onChanged: enabled
                ? (v) {
                    if (v != null && v != pageSize) onPageSizeChanged!(v);
                  }
                : null,
            items: [
              for (final o in options)
                DropdownMenuItem(value: o, child: Text('$o')),
            ],
          ),
        ),
      ],
    );
  }
}

class _Ellipsis extends StatelessWidget {
  const _Ellipsis();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: AppSpacing.xl,
        child: Text(
          '…',
          textAlign: TextAlign.center,
          style: context.textStyles.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _PageButton extends StatelessWidget {
  const _PageButton({
    required this.page,
    required this.selected,
    required this.onTap,
    this.activeColor,
    this.activeTextColor,
    this.textColor,
    this.radius,
  });

  final int page;
  final bool selected;
  final VoidCallback? onTap;
  final Color? activeColor;
  final Color? activeTextColor;
  final Color? textColor;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final disabled = onTap == null;
    final bg = selected ? (activeColor ?? c.primary) : Colors.transparent;
    var fg = selected
        ? (activeTextColor ?? c.onPrimary)
        : (textColor ?? c.onSurface);
    if (disabled && !selected) fg = fg.withValues(alpha: 0.38);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius ?? AppRadius.md),
    );

    return Semantics(
      button: true,
      selected: selected,
      enabled: !disabled,
      label: selected ? 'Page $page, current page' : 'Page $page',
      excludeSemantics: true,
      child: Material(
        color: bg,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: selected ? null : onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppSpacing.minTouchTarget,
              minHeight: AppSpacing.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  '$page',
                  style: context.textStyles.labelLarge?.copyWith(
                    color: fg,
                    fontWeight: selected ? FontWeight.w700 : null,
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
