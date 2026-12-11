import 'package:flutter_test/flutter_test.dart';
import 'package:state/shared/widgets/pagination/app_pagination_controller.dart';

void main() {
  test('navigates and clamps', () {
    final c = AppPaginationController(pageSize: 10, totalItems: 95);
    var notified = 0;
    c.addListener(() => notified++);

    expect(c.totalPages, 10);
    expect(c.hasPrevious, isFalse);
    c.previousPage();
    expect(c.page, 1);
    expect(notified, 0);

    c.nextPage();
    expect(c.page, 2);
    expect(c.startIndex, 10);
    expect(c.endIndex, 20);

    c.goTo(50);
    expect(c.page, 10);
    expect(c.hasNext, isFalse);
    expect(c.endIndex, 95);
    c.nextPage();
    expect(c.page, 10);
    expect(notified, 2);
  });

  test('setPageSize resets to page 1', () {
    final c = AppPaginationController(pageSize: 10, totalItems: 95, page: 4);
    expect(c.page, 4);
    c.setPageSize(20);
    expect(c.page, 1);
    expect(c.pageSize, 20);
    expect(c.totalPages, 5);
  });

  test('setTotalItems clamps the current page', () {
    final c = AppPaginationController(pageSize: 10, totalItems: 95, page: 9);
    c.setTotalItems(30);
    expect(c.page, 3);
    c.lastPage();
    expect(c.page, 3);
    c.firstPage();
    expect(c.page, 1);
  });
}
