import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/src/components/pagination/pagination_range.dart';

String _shape(List<PaginationEntry> entries) => entries
    .map(
      (entry) => switch (entry) {
        PaginationPreviousEntry() => '<',
        PaginationNextEntry() => '>',
        PaginationEllipsisEntry() => '…',
        PaginationPageEntry(page: final page, current: true) => '[$page]',
        PaginationPageEntry(page: final page) => '$page',
      },
    )
    .join(' ');

void main() {
  test('a short list shows every page', () {
    expect(_shape(paginationEntries(page: 1, pageCount: 5)), '< [1] 2 3 4 5 >');
  });

  test('a long list folds both ends around the current page', () {
    expect(
      _shape(paginationEntries(page: 10, pageCount: 20)),
      '< 1 … 9 [10] 11 … 20 >',
    );
  });

  test('near the start only the end folds', () {
    expect(
      _shape(paginationEntries(page: 2, pageCount: 20)),
      '< 1 [2] 3 4 5 … 20 >',
    );
  });

  test('near the end only the start folds', () {
    expect(
      _shape(paginationEntries(page: 19, pageCount: 20)),
      '< 1 … 16 17 18 [19] 20 >',
    );
  });

  test('siblings and boundaries widen the window', () {
    expect(
      _shape(
        paginationEntries(
          page: 10,
          pageCount: 30,
          siblingCount: 2,
          boundaryCount: 2,
        ),
      ),
      '< 1 2 … 8 9 [10] 11 12 … 29 30 >',
    );
  });

  test('a gap of one page shows that page instead of an ellipsis', () {
    expect(
      _shape(paginationEntries(page: 4, pageCount: 7)),
      '< 1 2 3 [4] 5 6 7 >',
    );
  });

  test('previous and next stop at the edges', () {
    final first = paginationEntries(page: 1, pageCount: 3);
    final last = paginationEntries(page: 3, pageCount: 3);
    expect((first.first as PaginationPreviousEntry).disabled, isTrue);
    expect((first.last as PaginationNextEntry).page, 2);
    expect((last.last as PaginationNextEntry).disabled, isTrue);
    expect((last.first as PaginationPreviousEntry).page, 2);
  });

  test('a page outside the range is brought inside it', () {
    expect(normalizePage(0, 5), 1);
    expect(normalizePage(99, 5), 5);
    expect(lastPageOf(0), 1);
  });

  test('no pages means no page entries', () {
    expect(paginationRange(page: 1, pageCount: 0), isEmpty);
  });
}
