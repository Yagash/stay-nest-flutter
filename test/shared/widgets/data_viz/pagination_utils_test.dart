import 'package:flutter_test/flutter_test.dart';
import 'package:state/shared/widgets/pagination/pagination_utils.dart';

void main() {
  group('paginationRange', () {
    test('returns all pages when they fit', () {
      expect(paginationRange(1, 1), [1]);
      expect(paginationRange(2, 5), [1, 2, 3, 4, 5]);
      expect(paginationRange(4, 7), [1, 2, 3, 4, 5, 6, 7]);
    });

    test('empty for zero pages', () {
      expect(paginationRange(1, 0), isEmpty);
    });

    test('right ellipsis near the start', () {
      expect(paginationRange(1, 20), [1, 2, 3, 4, 5, null, 20]);
      expect(paginationRange(3, 20), [1, 2, 3, 4, 5, null, 20]);
    });

    test('both ellipses in the middle', () {
      expect(paginationRange(5, 20), [1, null, 4, 5, 6, null, 20]);
      expect(paginationRange(10, 20), [1, null, 9, 10, 11, null, 20]);
    });

    test('left ellipsis near the end', () {
      expect(paginationRange(20, 20), [1, null, 16, 17, 18, 19, 20]);
      expect(paginationRange(18, 20), [1, null, 16, 17, 18, 19, 20]);
    });

    test('respects siblingCount', () {
      expect(paginationRange(10, 30, siblingCount: 2), [
        1,
        null,
        8,
        9,
        10,
        11,
        12,
        null,
        30,
      ]);
      expect(paginationRange(10, 30, siblingCount: 0), [1, null, 10, null, 30]);
    });

    test('clamps out-of-range current page', () {
      expect(paginationRange(99, 20), paginationRange(20, 20));
      expect(paginationRange(-3, 20), paginationRange(1, 20));
    });
  });

  test('pageCountFor', () {
    expect(pageCountFor(95, 10), 10);
    expect(pageCountFor(100, 10), 10);
    expect(pageCountFor(0, 10), 1);
  });

  test('pageSlice', () {
    final items = List.generate(95, (i) => i + 1);
    expect(items.pageSlice(1, 10), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
    expect(items.pageSlice(10, 10), [91, 92, 93, 94, 95]);
    expect(items.pageSlice(11, 10), isEmpty);
    expect(items.pageSlice(0, 10), isEmpty);
  });
}
