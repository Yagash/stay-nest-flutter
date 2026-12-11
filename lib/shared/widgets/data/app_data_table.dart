import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Column definition for [AppDataTable].
///
/// Provide [cellBuilder] for custom cells or [valueGetter] for plain text.
/// The column becomes sortable when [sortComparator] or [sortValue] is set.
///
/// ```dart
/// AppDataColumn<User>(
///   label: 'Age',
///   numeric: true,
///   valueGetter: (u) => u.age,
///   sortValue: (u) => u.age,
/// )
/// ```
@immutable
class AppDataColumn<T> {
  const AppDataColumn({
    required this.label,
    this.cellBuilder,
    this.valueGetter,
    this.sortComparator,
    this.sortValue,
    this.numeric = false,
    this.tooltip,
    this.width,
  }) : assert(
         cellBuilder != null || valueGetter != null,
         'Provide cellBuilder or valueGetter',
       );

  final String label;
  final Widget Function(BuildContext context, T row)? cellBuilder;
  final Object? Function(T row)? valueGetter;

  /// Custom comparator (takes precedence over [sortValue]).
  final int Function(T a, T b)? sortComparator;

  /// Key to sort by.
  final Comparable<Object?> Function(T row)? sortValue;
  final bool numeric;
  final String? tooltip;

  /// Fixed column width (applied to header and cells).
  final double? width;

  /// Effective ascending comparator, or null when the column isn't sortable.
  int Function(T a, T b)? get comparator {
    if (sortComparator != null) return sortComparator;
    final key = sortValue;
    if (key == null) return null;
    return (a, b) => Comparable.compare(key(a), key(b));
  }

  bool get sortable => comparator != null;
}

/// Returns a new list with [rows] stably sorted by [compare].
List<T> sortAppDataRows<T>(
  List<T> rows,
  int Function(T a, T b) compare, {
  bool ascending = true,
}) {
  final indexed = [for (var i = 0; i < rows.length; i++) (i, rows[i])];
  indexed.sort((a, b) {
    final c = ascending ? compare(a.$2, b.$2) : compare(b.$2, a.$2);
    return c != 0 ? c : a.$1.compareTo(b.$1);
  });
  return [for (final e in indexed) e.$2];
}

/// Themed, generic data table built on Flutter's [DataTable].
///
/// * Sorting: columns with a comparator are sortable. Rows are sorted locally
///   unless [onSort] is given (controlled / server-side mode: the table only
///   updates the sort indicator and you supply already-sorted [rows]).
/// * Selection: [selectable] adds checkboxes; changes are reported through
///   [onSelectionChanged].
/// * [isLoading] shows a progress bar and dims the content; [emptyMessage]
///   shows when [rows] is empty.
/// * Scrolls horizontally when wider than the available space.
///
/// ```dart
/// AppDataTable<User>(
///   rows: users,
///   columns: [
///     AppDataColumn(label: 'Name', valueGetter: (u) => u.name,
///         sortValue: (u) => u.name),
///     AppDataColumn(label: 'Age', numeric: true, valueGetter: (u) => u.age,
///         sortValue: (u) => u.age),
///   ],
///   selectable: true,
///   onSelectionChanged: (selected) => print(selected.length),
///   onRowTap: (u) => openUser(u),
/// )
/// ```
class AppDataTable<T> extends StatefulWidget {
  const AppDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.sortable = true,
    this.initialSortColumn,
    this.initialAscending = true,
    this.onSort,
    this.selectable = false,
    this.initialSelection,
    this.onSelectionChanged,
    this.onRowTap,
    this.emptyMessage = 'No data',
    this.isLoading = false,
    this.striped = false,
    this.headerColor,
    this.headerTextStyle,
    this.stripeColor,
    this.borderColor,
    this.borderRadius,
    this.columnSpacing,
    this.dataRowMinHeight,
    this.dataRowMaxHeight,
  });

  final List<AppDataColumn<T>> columns;
  final List<T> rows;

  /// Global switch for sorting (columns still need a comparator).
  final bool sortable;
  final int? initialSortColumn;
  final bool initialAscending;

  /// Controlled sorting: when set, rows are not sorted locally.
  final void Function(int columnIndex, bool ascending)? onSort;
  final bool selectable;
  final Set<T>? initialSelection;
  final ValueChanged<Set<T>>? onSelectionChanged;
  final ValueChanged<T>? onRowTap;
  final String emptyMessage;
  final bool isLoading;
  final bool striped;
  final Color? headerColor;
  final TextStyle? headerTextStyle;
  final Color? stripeColor;
  final Color? borderColor;
  final double? borderRadius;
  final double? columnSpacing;
  final double? dataRowMinHeight;
  final double? dataRowMaxHeight;

  @override
  State<AppDataTable<T>> createState() => _AppDataTableState<T>();
}

class _AppDataTableState<T> extends State<AppDataTable<T>> {
  late int? _sortColumn = widget.initialSortColumn;
  late bool _ascending = widget.initialAscending;
  late final Set<T> _selected = {...?widget.initialSelection};
  final _hScroll = ScrollController();

  @override
  void didUpdateWidget(covariant AppDataTable<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.rows, widget.rows)) {
      final before = _selected.length;
      _selected.retainAll(widget.rows);
      if (_selected.length != before) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => widget.onSelectionChanged?.call(Set.unmodifiable(_selected)),
        );
      }
    }
    if (_sortColumn != null && _sortColumn! >= widget.columns.length) {
      _sortColumn = null;
    }
  }

  @override
  void dispose() {
    _hScroll.dispose();
    super.dispose();
  }

  List<T> get _visibleRows {
    final index = _sortColumn;
    if (widget.onSort != null || !widget.sortable || index == null) {
      return widget.rows;
    }
    final cmp = widget.columns[index].comparator;
    if (cmp == null) return widget.rows;
    return sortAppDataRows(widget.rows, cmp, ascending: _ascending);
  }

  void _handleSort(int index, bool ascending) {
    setState(() {
      _sortColumn = index;
      _ascending = ascending;
    });
    widget.onSort?.call(index, ascending);
  }

  void _setSelected(T row, bool selected) {
    setState(() => selected ? _selected.add(row) : _selected.remove(row));
    widget.onSelectionChanged?.call(Set.unmodifiable(_selected));
  }

  void _selectAll(bool? selected) {
    setState(() {
      if (selected ?? false) {
        _selected.addAll(widget.rows);
      } else {
        _selected.clear();
      }
    });
    widget.onSelectionChanged?.call(Set.unmodifiable(_selected));
  }

  Widget _sized(double? width, Widget child) =>
      width == null ? child : SizedBox(width: width, child: child);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = context.textStyles;
    final rows = _visibleRows;
    final radius = BorderRadius.circular(widget.borderRadius ?? AppRadius.lg);

    final table = DataTable(
      sortColumnIndex: widget.sortable ? _sortColumn : null,
      sortAscending: _ascending,
      showCheckboxColumn: widget.selectable,
      onSelectAll: widget.selectable ? _selectAll : null,
      columnSpacing: widget.columnSpacing,
      dataRowMinHeight: widget.dataRowMinHeight ?? AppSpacing.minTouchTarget,
      dataRowMaxHeight: widget.dataRowMaxHeight ?? double.infinity,
      headingRowColor: WidgetStatePropertyAll(
        widget.headerColor ?? colors.surfaceContainerHigh,
      ),
      headingTextStyle:
          widget.headerTextStyle ??
          styles.titleSmall?.copyWith(color: colors.onSurface),
      dataTextStyle: styles.bodyMedium?.copyWith(color: colors.onSurface),
      columns: [
        for (final col in widget.columns)
          DataColumn(
            label: _sized(col.width, Text(col.label)),
            numeric: col.numeric,
            tooltip: col.tooltip,
            onSort: widget.sortable && col.sortable ? _handleSort : null,
          ),
      ],
      rows: [
        for (var r = 0; r < rows.length; r++)
          DataRow(
            selected: _selected.contains(rows[r]),
            onSelectChanged: widget.selectable
                ? (v) => _setSelected(rows[r], v ?? false)
                : null,
            color: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return colors.secondaryContainer.withValues(alpha: 0.6);
              }
              if (widget.striped && r.isOdd) {
                return widget.stripeColor ?? colors.surfaceContainerLow;
              }
              return null;
            }),
            cells: [
              for (final col in widget.columns)
                DataCell(
                  _sized(
                    col.width,
                    col.cellBuilder?.call(context, rows[r]) ??
                        Text('${col.valueGetter!(rows[r]) ?? ''}'),
                  ),
                  onTap: widget.onRowTap == null
                      ? null
                      : () => widget.onRowTap!(rows[r]),
                ),
            ],
          ),
      ],
    );

    final scrollable = LayoutBuilder(
      builder: (context, constraints) {
        final content = constraints.hasBoundedWidth
            ? ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: table,
              )
            : table;
        return Scrollbar(
          controller: _hScroll,
          child: SingleChildScrollView(
            controller: _hScroll,
            scrollDirection: Axis.horizontal,
            child: content,
          ),
        );
      },
    );

    final showEmpty = rows.isEmpty && !widget.isLoading;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: widget.borderColor ?? colors.outlineVariant),
        borderRadius: radius,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                AnimatedOpacity(
                  duration: AppDurations.fast,
                  opacity: widget.isLoading ? 0.5 : 1,
                  child: AbsorbPointer(
                    absorbing: widget.isLoading,
                    child: scrollable,
                  ),
                ),
                if (widget.isLoading)
                  const Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: LinearProgressIndicator(semanticsLabel: 'Loading'),
                  ),
              ],
            ),
            if (rows.isEmpty && widget.isLoading)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Center(
                  child: CircularProgressIndicator(semanticsLabel: 'Loading'),
                ),
              ),
            if (showEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Text(
                  widget.emptyMessage,
                  textAlign: TextAlign.center,
                  style: styles.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
