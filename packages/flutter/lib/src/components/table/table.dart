import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart' hide Table, TableCell, TableRow;

import '../../../theme/ids_provider.dart';
import '../../../tokens/ids_color_roles.dart';
import '../../../tokens/ids_enums.dart';
import '../../../tokens/ids_motion.dart';
import '../../../tokens/ids_typography.dart';
import '../scroll_area/scroll_area.dart';
import '../scroll_area/scroll_area_edges.dart';

enum TableVariant { outline, striped, ghost }

enum TableAlign { start, center, end }

enum TableLayout { auto, fixed }

enum _Section { header, body, footer }

class Table extends StatefulWidget {
  const Table({
    super.key,
    this.variant = TableVariant.outline,
    this.size = IdsSize.standard,
    this.layout = TableLayout.auto,
    this.columnWidths,
    this.semanticLabel,
    required this.children,
  });

  final TableVariant variant;
  final IdsSize size;
  final TableLayout layout;
  final List<double?>? columnWidths;
  final String? semanticLabel;
  final List<Widget> children;

  @override
  State<Table> createState() => _TableState();
}

class _TableState extends State<Table> {
  static const _headHeights = {IdsSize.standard: 40.0, IdsSize.tiny: 32.0};
  static const _paddingsX = {IdsSize.standard: 16.0, IdsSize.tiny: 12.0};
  static const _cellPaddingsY = {IdsSize.standard: 10.0, IdsSize.tiny: 6.0};
  static const _captionPaddingsY = {IdsSize.standard: 12.0, IdsSize.tiny: 8.0};
  static const _freeColumnMin = 64.0;

  static const _aligns = <TableAlign, (AlignmentGeometry, TextAlign)>{
    TableAlign.start: (AlignmentDirectional.centerStart, TextAlign.start),
    TableAlign.center: (Alignment.center, TextAlign.center),
    TableAlign.end: (AlignmentDirectional.centerEnd, TextAlign.end),
  };

  final _vertical = ScrollController();
  int? _hovered;

  @override
  void dispose() {
    _vertical.dispose();
    super.dispose();
  }

  void _hover(int row, bool inside, {required bool shown}) {
    if (inside ? _hovered == row : _hovered != row) return;
    _hovered = inside ? row : null;
    if (shown) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final colors = ids.colors;
    final size = widget.size;
    final standard = size == IdsSize.standard;
    final framed = widget.variant != TableVariant.ghost;
    final striped = widget.variant == TableVariant.striped;
    final paddingX = ids.dimension(_paddingsX[size]!);
    final line = BorderSide(color: colors.borderNeutral);
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    assert(
      widget.children.every(
        (child) =>
            child is TableHeader ||
            child is TableBody ||
            child is TableFooter ||
            child is TableCaption,
      ),
      'A Table takes only TableHeader, TableBody, TableFooter and TableCaption.',
    );
    final sections = [
      for (final section in _Section.values)
        for (final (ordinal, child)
            in widget.children
                .whereType<_TableSection>()
                .where((child) => child._section == section)
                .indexed)
          (section, child.key ?? ordinal, child.children),
    ];
    final caption = widget.children.whereType<TableCaption>().firstOrNull;

    Widget cell({
      required _Section section,
      required Widget part,
      required TableRow row,
      required int position,
      required bool lastInSection,
      required Color? background,
      required Color foreground,
    }) {
      final head = part is TableHead;
      final align = part is _TableCellPart ? part.align : TableAlign.start;
      final style = ids.textStyle(
        head
            ? (standard
                  ? IdsTypography.bodyB3Medium
                  : IdsTypography.captionC1Medium)
            : (standard
                  ? IdsTypography.bodyB3Regular
                  : IdsTypography.captionC1Regular),
        color: head && section == _Section.header
            ? colors.textNeutral
            : foreground,
      );
      final child = part is _TableCellPart ? part.child : part;
      final border = switch (section) {
        _Section.header => Border(bottom: line),
        _Section.body when lastInSection => null,
        _Section.body => Border(bottom: line),
        _Section.footer => Border(top: line),
      };
      Widget drawn = TweenAnimationBuilder<Color?>(
        tween: ColorTween(
          end: background ?? colors.bgBase.withValues(alpha: 0),
        ),
        duration: reduced ? Duration.zero : IdsMotion.fast,
        builder: (context, color, child) => DecoratedBox(
          decoration: BoxDecoration(color: color, border: border),
          child: child,
        ),
        child: Container(
          constraints: head
              ? BoxConstraints(minHeight: ids.dimension(_headHeights[size]!))
              : null,
          padding: EdgeInsets.symmetric(
            horizontal: paddingX,
            vertical: head ? 0 : ids.dimension(_cellPaddingsY[size]!),
          ).add(border?.dimensions ?? EdgeInsets.zero),
          alignment: _aligns[align]!.$1,
          child: IconTheme.merge(
            data: IconThemeData(color: style.color),
            child: DefaultTextStyle(
              style: style,
              softWrap: !head,
              textAlign: _aligns[align]!.$2,
              child: child,
            ),
          ),
        ),
      );
      if (section == _Section.body) {
        final press = row.onPressed;
        final pressable = press != null;
        drawn = MouseRegion(
          cursor: pressable ? SystemMouseCursors.click : MouseCursor.defer,
          onEnter: (_) => _hover(position, true, shown: pressable),
          onExit: (_) => _hover(position, false, shown: pressable),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: press,
            child: drawn,
          ),
        );
      }
      return Semantics(
        container: true,
        role: head && section == _Section.header
            ? SemanticsRole.columnHeader
            : SemanticsRole.cell,
        child: IndexedSemantics(index: position, child: drawn),
      );
    }

    final cells = <Widget>[];
    final selectedRows = <int>{};
    final filled = <int, Set<int>>{};
    var overlapping = false;
    var position = 0;
    var headerRows = 0;
    var columns = 0;
    for (final (section, sectionKey, sectionRows) in sections) {
      for (final (index, row) in sectionRows.indexed) {
        final selected = section == _Section.body && row.selected;
        final marked =
            section == _Section.body && (row.selected || row.current);
        if (selected) selectedRows.add(position);
        if (section == _Section.header) headerRows++;
        final hovered =
            section == _Section.body &&
            row.onPressed != null &&
            position == _hovered;
        final base = switch (section) {
          _Section.header => framed ? colors.bgBlock : colors.bgBase,
          _Section.footer => colors.bgBlock,
          _Section.body when marked => colors.bgPrimarySoft,
          _Section.body when striped && index.isOdd => colors.bgBlock,
          _Section.body => null,
        };
        final foreground = marked
            ? colors.textOnPrimarySoft
            : colors.textNeutralStrong;
        final background = !hovered
            ? base
            : marked
            ? Color.lerp(base, colors.bgPrimarySolid, IdsStateOpacity.tintHover)
            : base == null
            ? foreground.withValues(alpha: foreground.a * IdsStateOpacity.hover)
            : Color.lerp(base, foreground, IdsStateOpacity.hover);
        final taken = filled.putIfAbsent(position, () => <int>{});
        var column = 0;
        for (final (cellIndex, part) in row.children.indexed) {
          while (taken.contains(column)) {
            column++;
          }
          final (askedRows, columnSpan) = part is _TableCellPart
              ? (part.rowSpan, part.colSpan)
              : (1, 1);
          final rowSpan = math.min(askedRows, sectionRows.length - index);
          for (
            var spanned = position;
            spanned < position + rowSpan;
            spanned++
          ) {
            final columnsInRow = filled.putIfAbsent(spanned, () => <int>{});
            for (var c = column; c < column + columnSpan; c++) {
              if (!columnsInRow.add(c)) overlapping = true;
            }
          }
          cells.add(
            _Placed(
              key: row.key == null
                  ? null
                  : ValueKey((
                      section,
                      sectionKey,
                      row.key,
                      part.key ?? cellIndex,
                    )),
              wraps: part is! TableHead,
              row: position,
              column: column,
              rowSpan: rowSpan,
              columnSpan: columnSpan,
              child: cell(
                section: section,
                part: part,
                row: row,
                position: position,
                lastInSection: index + rowSpan - 1 >= sectionRows.length - 1,
                background: background,
                foreground: foreground,
              ),
            ),
          );
          column += columnSpan;
        }
        columns = [
          columns,
          column,
          for (final c in taken) c + 1,
        ].reduce(math.max);
        position++;
      }
    }

    assert(
      !overlapping,
      'A cell lies over a column that a rowSpan from an earlier row already '
      'takes. Leave that column to the spanning cell.',
    );
    assert(
      filled.values.every((columnsInRow) => columnsInRow.length == columns),
      'Every TableRow needs to cover every column. Give a cell colSpan or '
      'rowSpan to fill the gap.',
    );
    assert(
      widget.columnWidths?.every(
            (width) => width == null || (width.isFinite && width >= 0),
          ) ??
          true,
      'Table.columnWidths takes finite widths of 0 or more.',
    );
    final grid = _Grid(
      layout: widget.layout,
      fixedWidths: widget.columnWidths ?? const [],
      freeColumnMin: ids.dimension(_freeColumnMin),
      rows: position,
      columns: columns,
      headerRows: headerRows,
      selectedRows: selectedRows,
      stick: headerRows > 0 ? _vertical : null,
      semanticLabel: widget.semanticLabel,
      children: cells,
    );

    final captionBox = caption == null
        ? null
        : Padding(
            padding: EdgeInsets.symmetric(
              horizontal: paddingX,
              vertical: ids.dimension(_captionPaddingsY[size]!),
            ),
            child: DefaultTextStyle(
              style: ids.textStyle(
                standard
                    ? IdsTypography.bodyB3Regular
                    : IdsTypography.captionC1Regular,
                color: colors.textNeutral,
              ),
              child: caption.child,
            ),
          );

    final radius = framed ? ids.radius.container : 0.0;
    final edge = framed ? line.width : 0.0;
    final body = LayoutBuilder(
      builder: (context, constraints) {
        assert(
          constraints.hasBoundedWidth,
          'A Table fills its parent, so it needs a bounded width.',
        );
        final area = ScrollArea(
          orientation: ScrollAreaOrientation.both,
          size: size,
          fade: ScrollAreaFade.x,
          controller: _vertical,
          child: _TableBox(
            viewport: constraints.maxWidth,
            children: [
              FocusTraversalGroup(
                policy: WidgetOrderTraversalPolicy(),
                child: grid,
              ),
              ?captionBox,
            ],
          ),
        );
        return ScrollAreaContainerCorners(
          top: radius,
          bottom: radius,
          border: edge,
          child: area,
        );
      },
    );

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(
        shape: ids.shape(radius: radius, side: framed ? line : BorderSide.none),
      ),
      child: Padding(
        padding: EdgeInsets.all(edge),
        child: ClipPath(
          clipBehavior: framed ? Clip.antiAlias : Clip.none,
          clipper: ShapeBorderClipper(
            shape: ids.shape(radius: math.max(0.0, radius - edge)),
            textDirection: Directionality.of(context),
          ),
          child: body,
        ),
      ),
    );
  }
}

class _GridCellData extends ContainerBoxParentData<RenderBox> {
  bool wraps = true;
  int row = 0;
  int column = 0;
  int rowSpan = 1;
  int columnSpan = 1;
}

class _Placed extends ParentDataWidget<_GridCellData> {
  const _Placed({
    super.key,
    required this.wraps,
    required this.row,
    required this.column,
    required this.rowSpan,
    required this.columnSpan,
    required super.child,
  });

  final bool wraps;
  final int row;
  final int column;
  final int rowSpan;
  final int columnSpan;

  @override
  void applyParentData(RenderObject renderObject) {
    final data = renderObject.parentData! as _GridCellData;
    if (data.wraps == wraps &&
        data.row == row &&
        data.column == column &&
        data.rowSpan == rowSpan &&
        data.columnSpan == columnSpan) {
      return;
    }
    data
      ..wraps = wraps
      ..row = row
      ..column = column
      ..rowSpan = rowSpan
      ..columnSpan = columnSpan;
    renderObject.parent?.markNeedsLayout();
  }

  @override
  Type get debugTypicalAncestorWidgetClass => _Grid;
}

class _Grid extends MultiChildRenderObjectWidget {
  const _Grid({
    required this.layout,
    required this.fixedWidths,
    required this.freeColumnMin,
    required this.rows,
    required this.columns,
    required this.headerRows,
    required this.selectedRows,
    required this.stick,
    required this.semanticLabel,
    required super.children,
  });

  final TableLayout layout;
  final List<double?> fixedWidths;
  final double freeColumnMin;
  final int rows;
  final int columns;
  final int headerRows;
  final Set<int> selectedRows;
  final ScrollController? stick;
  final String? semanticLabel;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderGrid(
    layout: layout,
    fixedWidths: fixedWidths,
    freeColumnMin: freeColumnMin,
    rows: rows,
    columns: columns,
    headerRows: headerRows,
    selectedRows: selectedRows,
    stick: stick,
    extents: ScrollAreaPinnedScope.maybeOf(context),
    semanticLabel: semanticLabel,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderGrid)
      ..tableLayout = layout
      ..fixedWidths = fixedWidths
      ..freeColumnMin = freeColumnMin
      ..rows = rows
      ..columns = columns
      ..headerRows = headerRows
      ..selectedRows = selectedRows
      ..stick = stick
      ..extents = ScrollAreaPinnedScope.maybeOf(context)
      ..semanticLabel = semanticLabel
      ..textDirection = Directionality.of(context);
  }
}

class _RenderGrid extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _GridCellData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _GridCellData>
    implements ScrollAreaPinner {
  _RenderGrid({
    required TableLayout layout,
    required List<double?> fixedWidths,
    required double freeColumnMin,
    required int rows,
    required int columns,
    required int headerRows,
    required Set<int> selectedRows,
    required ScrollController? stick,
    required ScrollAreaPinnedExtents? extents,
    required String? semanticLabel,
    required TextDirection textDirection,
  }) : _layout = layout,
       _fixedWidths = fixedWidths,
       _freeColumnMin = freeColumnMin,
       _rows = rows,
       _columns = columns,
       _headerRows = headerRows,
       _selectedRows = selectedRows,
       _stick = stick,
       _extents = extents,
       _semanticLabel = semanticLabel,
       _textDirection = textDirection;

  TableLayout _layout;
  set tableLayout(TableLayout value) {
    if (value == _layout) return;
    _layout = value;
    markNeedsLayout();
  }

  List<double?> _fixedWidths;
  set fixedWidths(List<double?> value) {
    if (listEquals(value, _fixedWidths)) return;
    _fixedWidths = value;
    markNeedsLayout();
  }

  double _freeColumnMin;
  set freeColumnMin(double value) {
    if (value == _freeColumnMin) return;
    _freeColumnMin = value;
    markNeedsLayout();
  }

  List<int> get _free => [
    for (var column = 0; column < _columns; column++)
      if (_fixedAt(column) == null) column,
  ];

  double get _fixedLayoutMin => _fixedTotal + _free.length * _freeColumnMin;

  double? _fixedAt(int column) =>
      column < _fixedWidths.length ? _fixedWidths[column] : null;

  double get _fixedTotal => [
    for (var column = 0; column < _columns; column++) _fixedAt(column) ?? 0.0,
  ].fold(0.0, (sum, value) => sum + value);

  int _rows;
  set rows(int value) {
    if (value == _rows) return;
    _rows = value;
    markNeedsLayout();
  }

  int _columns;
  set columns(int value) {
    if (value == _columns) return;
    _columns = value;
    markNeedsLayout();
  }

  int _headerRows;
  set headerRows(int value) {
    if (value == _headerRows) return;
    _headerRows = value;
    markNeedsLayout();
  }

  Set<int> _selectedRows;
  set selectedRows(Set<int> value) {
    if (setEquals(value, _selectedRows)) return;
    _selectedRows = value;
    markNeedsSemanticsUpdate();
  }

  ScrollController? _stick;
  set stick(ScrollController? value) {
    if (value == _stick) return;
    if (attached) _stick?.removeListener(_scrolled);
    _stick = value;
    if (attached) _stick?.addListener(_scrolled);
    _scrolled();
  }

  ScrollAreaPinnedExtents? _extents;
  set extents(ScrollAreaPinnedExtents? value) {
    if (value == _extents) return;
    _withdraw();
    _extents = value;
    markNeedsLayout();
  }

  String? _semanticLabel;
  set semanticLabel(String? value) {
    if (value == _semanticLabel) return;
    _semanticLabel = value;
    markNeedsSemanticsUpdate();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  List<double> _tops = const [0];
  double? _reported;
  final _rowNodes = <int, SemanticsNode>{};

  double get _headerHeight => _tops[math.min(_headerRows, _tops.length - 1)];

  double get _shift {
    final position = _stick?.positions.lastOrNull;
    if (position == null || !position.hasPixels || _headerRows == 0) return 0;
    return clampDouble(
      position.pixels,
      0,
      math.max(0, size.height - _headerHeight),
    );
  }

  bool _isHeader(RenderBox child) =>
      (child.parentData! as _GridCellData).row < _headerRows;

  @override
  bool pins(RenderObject target) {
    RenderObject? cell = target;
    while (cell != null && cell.parent != this) {
      cell = cell.parent;
    }
    return cell is RenderBox && _isHeader(cell);
  }

  void _scrolled() {
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  void _withdraw() {
    final extents = _extents;
    if (extents == null || _reported == null) return;
    _reported = null;
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => extents.report(ScrollAreaPinnedEdge.top, this, null),
    );
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _GridCellData) child.parentData = _GridCellData();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _stick?.addListener(_scrolled);
    markNeedsLayout();
  }

  @override
  void detach() {
    _stick?.removeListener(_scrolled);
    _withdraw();
    super.detach();
  }

  Iterable<(RenderBox, _GridCellData)> get _cells => getChildrenAsList().map(
    (child) => (child, child.parentData! as _GridCellData),
  );

  (List<double>, List<double>) _contentWidths() {
    final mins = [
      for (var column = 0; column < _columns; column++) _fixedAt(column) ?? 0.0,
    ];
    final maxes = [...mins];
    final spanning = <(RenderBox, _GridCellData)>[];
    double most(RenderBox child) => child.getMaxIntrinsicWidth(double.infinity);
    double least(RenderBox child, _GridCellData data) =>
        data.wraps ? child.getMinIntrinsicWidth(double.infinity) : most(child);
    for (final (child, data) in _cells) {
      if (data.columnSpan > 1) {
        spanning.add((child, data));
        continue;
      }
      if (_fixedAt(data.column) != null) continue;
      mins[data.column] = math.max(mins[data.column], least(child, data));
      maxes[data.column] = math.max(maxes[data.column], most(child));
    }
    void spread(List<double> widths, _GridCellData data, double needed) {
      final end = math.min(data.column + data.columnSpan, _columns);
      final growing = [
        for (var column = data.column; column < end; column++)
          if (_fixedAt(column) == null) column,
      ];
      final short = needed - _sumOf(widths, data.column, end);
      if (short <= 0) return;
      for (final column in growing) {
        widths[column] += short / growing.length;
      }
    }

    for (final (child, data) in spanning) {
      spread(mins, data, least(child, data));
      spread(maxes, data, most(child));
    }
    for (var column = 0; column < _columns; column++) {
      maxes[column] = math.max(maxes[column], mins[column]);
    }
    return (mins, maxes);
  }

  List<double> _columnWidths(double width) {
    if (_columns == 0) return const [];
    final free = _free;
    if (_layout == TableLayout.fixed) {
      final fixedTotal = _fixedTotal;
      if (free.isEmpty && fixedTotal > 0 && width > fixedTotal) {
        return [
          for (var column = 0; column < _columns; column++)
            _fixedAt(column)! * width / fixedTotal,
        ];
      }
      final share = free.isEmpty
          ? 0.0
          : math.max(_freeColumnMin, (width - fixedTotal) / free.length);
      return [
        for (var column = 0; column < _columns; column++)
          _fixedAt(column) ?? share,
      ];
    }
    final (mins, maxes) = _contentWidths();
    final minTotal = mins.fold(0.0, (sum, value) => sum + value);
    final maxTotal = maxes.fold(0.0, (sum, value) => sum + value);
    if (width >= maxTotal) {
      final growing = free.isEmpty
          ? [for (var column = 0; column < _columns; column++) column]
          : free;
      final growingTotal = growing.fold(
        0.0,
        (sum, column) => sum + maxes[column],
      );
      final widths = [...maxes];
      for (final column in growing) {
        widths[column] += growingTotal == 0
            ? (width - maxTotal) / growing.length
            : (width - maxTotal) * maxes[column] / growingTotal;
      }
      return widths;
    }
    if (width > minTotal && maxTotal > minTotal) {
      final share = (width - minTotal) / (maxTotal - minTotal);
      return [
        for (var column = 0; column < _columns; column++)
          mins[column] + (maxes[column] - mins[column]) * share,
      ];
    }
    return mins;
  }

  static double _sumOf(List<double> values, int from, int to) =>
      values.sublist(from, to).fold(0.0, (sum, value) => sum + value);

  double _spanWidth(List<double> widths, _GridCellData data) => _sumOf(
    widths,
    data.column,
    math.min(data.column + data.columnSpan, _columns),
  );

  List<double> _rowHeights(
    List<double> widths,
    double Function(RenderBox child, double width) measure,
  ) {
    final heights = List.filled(_rows, 0.0);
    final spanning = <(_GridCellData, double)>[];
    for (final (child, data) in _cells) {
      if (data.row >= _rows) continue;
      final height = measure(child, _spanWidth(widths, data));
      if (data.rowSpan > 1) {
        spanning.add((data, height));
      } else {
        heights[data.row] = math.max(heights[data.row], height);
      }
    }
    for (final (data, height) in spanning) {
      final end = math.min(data.row + data.rowSpan, _rows);
      final have = _sumOf(heights, data.row, end);
      if (height > have) heights[end - 1] += height - have;
    }
    return heights;
  }

  double _width(BoxConstraints constraints) => constraints.hasBoundedWidth
      ? constraints.maxWidth
      : _contentWidths().$2.fold(0.0, (sum, value) => sum + value);

  @override
  double computeMinIntrinsicWidth(double height) => _layout == TableLayout.fixed
      ? _fixedLayoutMin
      : _contentWidths().$1.fold(0.0, (sum, value) => sum + value);

  @override
  double computeMaxIntrinsicWidth(double height) => _layout == TableLayout.fixed
      ? _fixedLayoutMin
      : _contentWidths().$2.fold(0.0, (sum, value) => sum + value);

  double _heightFor(double width) => _rowHeights(
    _columnWidths(width),
    (child, width) => child.getMaxIntrinsicHeight(width),
  ).fold(0.0, (sum, value) => sum + value);

  @override
  double computeMinIntrinsicHeight(double width) => _heightFor(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightFor(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final width = _width(constraints);
    return constraints.constrain(Size(width, _heightFor(width)));
  }

  @override
  void performLayout() {
    final width = _width(constraints);
    final widths = _columnWidths(width);
    final heights = _rowHeights(widths, (child, width) {
      child.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
      return child.size.height;
    });
    List<double> edges(List<double> sizes) {
      final edges = [0.0];
      for (final size in sizes) {
        edges.add(edges.last + size);
      }
      return edges;
    }

    final tops = edges(heights);
    final lefts = edges(widths);
    _tops = tops;
    final rtl = _textDirection == TextDirection.rtl;
    for (final (child, data) in _cells) {
      if (data.row >= _rows || data.column >= _columns) {
        child.layout(BoxConstraints.tight(Size.zero));
        continue;
      }
      final cellWidth = _spanWidth(widths, data);
      final cellHeight =
          tops[math.min(data.row + data.rowSpan, _rows)] - tops[data.row];
      if (child.size != Size(cellWidth, cellHeight)) {
        child.layout(
          BoxConstraints(
            minWidth: cellWidth,
            maxWidth: cellWidth,
            minHeight: cellHeight,
          ),
          parentUsesSize: true,
        );
      }
      final left = lefts[data.column];
      data.offset = Offset(
        rtl ? width - left - cellWidth : left,
        tops[data.row],
      );
    }
    size = constraints.constrain(Size(width, tops.last));
    _reportHeader();
  }

  void _reportHeader() {
    final extents = _extents;
    final height = _headerRows > 0 ? _headerHeight : null;
    if (extents == null || height == _reported) return;
    _reported = height;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (attached && _reported == height && _extents == extents) {
        extents.report(ScrollAreaPinnedEdge.top, this, height);
      }
    });
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final offset = (child.parentData! as _GridCellData).offset;
    final shift = _isHeader(child) ? _shift : 0.0;
    transform.translateByDouble(offset.dx, offset.dy + shift, 0, 1);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final shift = _shift;
    for (final header in [false, true]) {
      for (final (child, data) in _cells) {
        if (_isHeader(child) != header) continue;
        context.paintChild(
          child,
          data.offset + offset + Offset(0, header ? shift : 0),
        );
      }
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final shift = _shift;
    final cells = _cells.toList().reversed;
    for (final header in [true, false]) {
      for (final (child, data) in cells) {
        if (_isHeader(child) != header) continue;
        final hit = result.addWithPaintOffset(
          offset: data.offset + Offset(0, header ? shift : 0),
          position: position,
          hitTest: (result, transformed) =>
              child.hitTest(result, position: transformed),
        );
        if (hit) return true;
      }
    }
    return false;
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..role = SemanticsRole.table
      ..isSemanticBoundary = true
      ..explicitChildNodes = true;
    final label = _semanticLabel;
    if (label != null) {
      config
        ..label = label
        ..textDirection = _textDirection;
    }
  }

  @override
  void clearSemantics() {
    super.clearSemantics();
    _rowNodes.clear();
  }

  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    final byRow = <int, List<SemanticsNode>>{};
    for (final child in children) {
      final row = child.indexInParent;
      if (row == null || row < 0 || row >= _rows) continue;
      byRow.putIfAbsent(row, () => []).add(child);
    }
    final shift = _shift;
    final rows = <SemanticsNode>[];
    for (var row = 0; row < _rows; row++) {
      final cells = byRow[row];
      if (cells == null) continue;
      final top = _tops[row] + (row < _headerRows ? shift : 0);
      final rowNode = _rowNodes[row] ??= SemanticsNode();
      final rowConfig = SemanticsConfiguration()
        ..role = SemanticsRole.row
        ..indexInParent = row;
      if (_selectedRows.contains(row)) rowConfig.isSelected = true;
      rowNode
        ..rect = Rect.fromLTWH(0, top, size.width, _tops[row + 1] - _tops[row])
        ..updateWith(config: rowConfig, childrenInInversePaintOrder: cells);
      rows.add(rowNode);
    }
    _rowNodes.removeWhere((row, _) => row >= _rows);
    node.updateWith(config: config, childrenInInversePaintOrder: rows);
  }
}

class _TableBox extends MultiChildRenderObjectWidget {
  const _TableBox({required this.viewport, required super.children});

  final double viewport;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTableBox(viewport);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderTableBox).viewport = viewport;
}

class _TableBoxData extends ContainerBoxParentData<RenderBox> {}

class _RenderTableBox extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TableBoxData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TableBoxData> {
  _RenderTableBox(this._viewport);

  double _viewport;
  set viewport(double value) {
    if (value == _viewport) return;
    _viewport = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TableBoxData) child.parentData = _TableBoxData();
  }

  Iterable<RenderBox> get _boxes => getChildrenAsList();

  double _most(double Function(RenderBox child) measure) =>
      _boxes.map(measure).fold(0.0, math.max);

  double _sum(double Function(RenderBox child) measure) =>
      _boxes.map(measure).fold(0.0, (sum, value) => sum + value);

  double get _width => math.max(
    _viewport,
    _most((child) => child.getMinIntrinsicWidth(double.infinity)),
  );

  @override
  double computeMinIntrinsicWidth(double height) =>
      _most((child) => child.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _most((child) => child.getMaxIntrinsicWidth(height));

  @override
  double computeMinIntrinsicHeight(double width) =>
      _sum((child) => child.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _sum((child) => child.getMaxIntrinsicHeight(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final width = _width;
    final height = _sum(
      (child) =>
          child.getDryLayout(BoxConstraints.tightFor(width: width)).height,
    );
    return constraints.constrain(Size(width, height));
  }

  @override
  void performLayout() {
    final width = _width;
    var top = 0.0;
    for (final child in _boxes) {
      child.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
      (child.parentData! as _TableBoxData).offset = Offset(0, top);
      top += child.size.height;
    }
    size = constraints.constrain(Size(width, top));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

abstract class _TablePart extends StatelessWidget {
  const _TablePart({super.key});

  @override
  Widget build(BuildContext context) {
    throw FlutterError('$runtimeType must be a child of Table.');
  }
}

abstract class _TableSection extends _TablePart {
  const _TableSection(this._section, {super.key, required this.children});

  final _Section _section;
  final List<TableRow> children;
}

class TableHeader extends _TableSection {
  const TableHeader({super.key, required super.children})
    : super(_Section.header);
}

class TableBody extends _TableSection {
  const TableBody({super.key, required super.children}) : super(_Section.body);
}

class TableFooter extends _TableSection {
  const TableFooter({super.key, required super.children})
    : super(_Section.footer);
}

class TableRow extends _TablePart {
  const TableRow({
    super.key,
    this.selected = false,
    this.current = false,
    this.onPressed,
    required this.children,
  });

  final bool selected;
  final bool current;
  final VoidCallback? onPressed;
  final List<Widget> children;
}

abstract class _TableCellPart extends _TablePart {
  const _TableCellPart({
    super.key,
    this.align = TableAlign.start,
    this.colSpan = 1,
    this.rowSpan = 1,
    required this.child,
  }) : assert(colSpan > 0 && rowSpan > 0);

  final TableAlign align;
  final int colSpan;
  final int rowSpan;
  final Widget child;
}

class TableHead extends _TableCellPart {
  const TableHead({
    super.key,
    super.align,
    super.colSpan,
    super.rowSpan,
    required super.child,
  });
}

class TableCell extends _TableCellPart {
  const TableCell({
    super.key,
    super.align,
    super.colSpan,
    super.rowSpan,
    required super.child,
  });
}

class TableCaption extends _TablePart {
  const TableCaption({super.key, required this.child});

  final Widget child;
}
