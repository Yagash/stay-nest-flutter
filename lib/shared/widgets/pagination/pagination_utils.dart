import 'dart:math' as math;

/// Computes the page buttons to show. `null` entries are ellipses.
///
/// Always shows the first and last page, the current page and
/// [siblingCount] pages on each side of it. The result length is constant
/// (`2 * siblingCount + 5`) once there are enough pages, so the control does
/// not jump around while paging.
///
/// ```dart
/// paginationRange(5, 20);          // [1, null, 4, 5, 6, null, 20]
/// paginationRange(1, 4);           // [1, 2, 3, 4]
/// ```
List<int?> paginationRange(int current, int total, {int siblingCount = 1}) {
  if (total <= 0) return const [];
  final s = math.max(0, siblingCount);
  final cur = current.clamp(1, total);
  final totalSlots = 2 * s + 5;
  if (total <= totalSlots) return [for (var i = 1; i <= total; i++) i];

  final left = math.max(cur - s, 1);
  final right = math.min(cur + s, total);
  final showLeftDots = left > 2;
  final showRightDots = right < total - 1;
  final edgeCount = 3 + 2 * s;

  if (!showLeftDots && showRightDots) {
    return [for (var i = 1; i <= edgeCount; i++) i, null, total];
  }
  if (showLeftDots && !showRightDots) {
    return [1, null, for (var i = total - edgeCount + 1; i <= total; i++) i];
  }
  return [1, null, for (var i = left; i <= right; i++) i, null, total];
}

/// Number of pages for [totalItems] split into pages of [pageSize]
/// (at least 1 so "Page 1 of 1" renders for empty lists).
int pageCountFor(int totalItems, int pageSize) {
  if (pageSize <= 0 || totalItems <= 0) return 1;
  return (totalItems / pageSize).ceil();
}

/// Slicing helper for paginating local (in-memory) data.
extension AppPageSlice<T> on List<T> {
  /// Items of 1-based [page] with [pageSize] items per page. Returns an empty
  /// list for out-of-range pages.
  ///
  /// ```dart
  /// items.pageSlice(2, 10); // items 11..20
  /// ```
  List<T> pageSlice(int page, int pageSize) {
    if (page < 1 || pageSize <= 0) return <T>[];
    final start = (page - 1) * pageSize;
    if (start >= length) return <T>[];
    return sublist(start, math.min(start + pageSize, length));
  }
}
