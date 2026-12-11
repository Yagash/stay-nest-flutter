import 'package:flutter/foundation.dart';

import 'pagination_utils.dart';

/// Holds pagination state (page, page size, total items) and notifies
/// listeners when it changes. Contains no data-loading logic, so it works for
/// both local lists (combine with `List.pageSlice`) and API-driven lists
/// (listen and fetch the new page; call [setTotalItems] with the response).
///
/// ```dart
/// final controller = AppPaginationController(pageSize: 10, totalItems: 95);
/// controller.addListener(() => load(controller.page, controller.pageSize));
/// AppPagination(
///   currentPage: controller.page,
///   totalItems: controller.totalItems,
///   pageSize: controller.pageSize,
///   onPageChanged: controller.goTo,
///   onPageSizeChanged: controller.setPageSize,
/// );
/// ```
class AppPaginationController extends ChangeNotifier {
  AppPaginationController({int page = 1, int pageSize = 10, int totalItems = 0})
    : assert(pageSize > 0),
      _pageSize = pageSize,
      _totalItems = totalItems < 0 ? 0 : totalItems,
      _page = 1 {
    _page = _clamp(page);
  }

  int _page;
  int _pageSize;
  int _totalItems;

  /// Current 1-based page.
  int get page => _page;
  int get pageSize => _pageSize;
  int get totalItems => _totalItems;
  int get totalPages => pageCountFor(_totalItems, _pageSize);
  bool get hasPrevious => _page > 1;
  bool get hasNext => _page < totalPages;

  /// 0-based index of the first item on the current page.
  int get startIndex => (_page - 1) * _pageSize;

  /// 0-based exclusive end index of the current page.
  int get endIndex {
    final end = startIndex + _pageSize;
    return end > _totalItems ? _totalItems : end;
  }

  int _clamp(int p) => p.clamp(1, totalPages);

  /// Goes to [page] (clamped to the valid range).
  void goTo(int page) {
    final p = _clamp(page);
    if (p == _page) return;
    _page = p;
    notifyListeners();
  }

  void nextPage() => goTo(_page + 1);
  void previousPage() => goTo(_page - 1);
  void firstPage() => goTo(1);
  void lastPage() => goTo(totalPages);

  /// Changes the page size and resets to page 1.
  void setPageSize(int size) {
    if (size <= 0) return;
    if (size == _pageSize && _page == 1) return;
    _pageSize = size;
    _page = 1;
    notifyListeners();
  }

  /// Updates the total item count (e.g. from an API response), clamping the
  /// current page if it is now out of range.
  void setTotalItems(int total) {
    final t = total < 0 ? 0 : total;
    if (t == _totalItems) return;
    _totalItems = t;
    _page = _clamp(_page);
    notifyListeners();
  }
}
