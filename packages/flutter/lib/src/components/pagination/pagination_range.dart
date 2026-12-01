import 'dart:math' as math;

sealed class PaginationEntry {
  const PaginationEntry();
}

class PaginationPreviousEntry extends PaginationEntry {
  const PaginationPreviousEntry({required this.page, required this.disabled});

  final int page;
  final bool disabled;
}

class PaginationNextEntry extends PaginationEntry {
  const PaginationNextEntry({required this.page, required this.disabled});

  final int page;
  final bool disabled;
}

class PaginationPageEntry extends PaginationEntry {
  const PaginationPageEntry({required this.page, required this.current});

  final int page;
  final bool current;
}

class PaginationEllipsisEntry extends PaginationEntry {
  const PaginationEllipsisEntry({required this.atStart});

  final bool atStart;
}

int _wholeAtLeast(num value, int min) =>
    value.isFinite ? math.max(min, value.floor()) : min;

List<int> _inclusive(int start, int end) =>
    start > end ? const [] : [for (var i = start; i <= end; i++) i];

int lastPageOf(int pageCount) => _wholeAtLeast(pageCount, 1);

int normalizePage(int page, int pageCount) =>
    _wholeAtLeast(page, 1).clamp(1, lastPageOf(pageCount));

const _startEllipsis = -1;
const _endEllipsis = -2;

List<int> paginationRange({
  required int page,
  required int pageCount,
  int siblingCount = 1,
  int boundaryCount = 1,
}) {
  final count = _wholeAtLeast(pageCount, 0);
  if (count == 0) return const [];
  final current = normalizePage(page, count);
  final siblings = _wholeAtLeast(siblingCount, 0);
  final boundary = _wholeAtLeast(boundaryCount, 0);

  final startPages = _inclusive(1, math.min(boundary, count));
  final endPages = _inclusive(
    math.max(count - boundary + 1, boundary + 1),
    count,
  );
  final firstAfterStartGap = boundary + 2;
  final lastBeforeEndGap = count - boundary - 1;
  final windowStart = math.max(
    math.min(current - siblings, count - boundary - siblings * 2 - 1),
    firstAfterStartGap,
  );
  final windowEnd = math.min(
    math.max(current + siblings, boundary + siblings * 2 + 2),
    lastBeforeEndGap,
  );
  final pageAfterStart = boundary + 1;
  final pageBeforeEnd = count - boundary;
  final startGap = windowStart > firstAfterStartGap
      ? [_startEllipsis]
      : pageAfterStart < pageBeforeEnd
      ? [pageAfterStart]
      : const <int>[];
  final endGap = windowEnd < lastBeforeEndGap
      ? [_endEllipsis]
      : pageBeforeEnd > boundary
      ? [pageBeforeEnd]
      : const <int>[];
  return [
    ...startPages,
    ...startGap,
    ..._inclusive(windowStart, windowEnd),
    ...endGap,
    ...endPages,
  ];
}

List<PaginationEntry> paginationEntries({
  required int page,
  required int pageCount,
  int siblingCount = 1,
  int boundaryCount = 1,
}) {
  final lastPage = lastPageOf(pageCount);
  final current = normalizePage(page, lastPage);
  return [
    PaginationPreviousEntry(
      page: math.max(1, current - 1),
      disabled: current <= 1,
    ),
    for (final item in paginationRange(
      page: page,
      pageCount: pageCount,
      siblingCount: siblingCount,
      boundaryCount: boundaryCount,
    ))
      switch (item) {
        _startEllipsis => const PaginationEllipsisEntry(atStart: true),
        _endEllipsis => const PaginationEllipsisEntry(atStart: false),
        _ => PaginationPageEntry(page: item, current: item == current),
      },
    PaginationNextEntry(
      page: math.min(lastPage, current + 1),
      disabled: current >= lastPage,
    ),
  ];
}
