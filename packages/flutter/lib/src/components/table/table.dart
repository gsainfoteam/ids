import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart' hide Table, TableCell, TableRow;
import 'package:flutter/widgets.dart' as widgets show Table, TableRow;

import '../../../theme/ids_provider.dart';
import '../../../tokens/ids_enums.dart';
import '../../../tokens/ids_color_roles.dart';
import '../../../tokens/ids_typography.dart';
import '../scroll_area/scroll_area.dart';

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
    required this.children,
  });

  final TableVariant variant;
  final IdsSize size;
  final TableLayout layout;
  final List<Widget> children;

  @override
  State<Table> createState() => _TableState();
}

class _TableState extends State<Table> {
  static const _headHeights = {IdsSize.standard: 40.0, IdsSize.tiny: 32.0};
  static const _paddingsX = {IdsSize.standard: 16.0, IdsSize.tiny: 12.0};
  static const _cellPaddingsY = {IdsSize.standard: 10.0, IdsSize.tiny: 6.0};
  static const _captionPaddingsY = {IdsSize.standard: 12.0, IdsSize.tiny: 8.0};

  static const _aligns = <TableAlign, (AlignmentGeometry, TextAlign)>{
    TableAlign.start: (AlignmentDirectional.centerStart, TextAlign.start),
    TableAlign.center: (Alignment.center, TextAlign.center),
    TableAlign.end: (AlignmentDirectional.centerEnd, TextAlign.end),
  };

  int? _hovered;

  void _hover(int row, bool inside) {
    if (inside && _hovered != row) setState(() => _hovered = row);
    if (!inside && _hovered == row) setState(() => _hovered = null);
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

    final sections = [
      for (final child in widget.children)
        if (child is TableHeader)
          (_Section.header, child.children)
        else if (child is TableBody)
          (_Section.body, child.children)
        else if (child is TableFooter)
          (_Section.footer, child.children),
    ];
    final caption = widget.children.whereType<TableCaption>().firstOrNull;

    Widget cell(
      _Section section,
      Widget part,
      TableRow row,
      int position,
      Color foreground,
    ) {
      final head = part is TableHead;
      final align = switch (part) {
        TableHead(:final align) || TableCell(:final align) => align,
        _ => TableAlign.start,
      };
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
      final child = switch (part) {
        TableHead(:final child) || TableCell(:final child) => child,
        _ => part,
      };
      Widget drawn = Container(
        constraints: head
            ? BoxConstraints(minHeight: ids.dimension(_headHeights[size]!))
            : null,
        padding: EdgeInsets.symmetric(
          horizontal: paddingX,
          vertical: head ? 0 : ids.dimension(_cellPaddingsY[size]!),
        ),
        alignment: _aligns[align]!.$1,
        child: DefaultTextStyle(
          style: style,
          softWrap: !head,
          textAlign: _aligns[align]!.$2,
          child: child,
        ),
      );
      final press = row.onPressed;
      if (section == _Section.body && press != null) {
        drawn = MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => _hover(position, true),
          onExit: (_) => _hover(position, false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: press,
            child: drawn,
          ),
        );
      }
      return drawn;
    }

    final rows = <widgets.TableRow>[];
    for (final (section, sectionRows) in sections) {
      for (final (index, row) in sectionRows.indexed) {
        final selected = section == _Section.body && row.selected;
        final hovered =
            section == _Section.body &&
            row.onPressed != null &&
            rows.length == _hovered;
        final base = switch (section) {
          _Section.header => framed ? colors.bgBlock : null,
          _Section.footer => colors.bgBlock,
          _Section.body when selected => colors.bgPrimarySoft,
          _Section.body when striped && index.isOdd => colors.bgBlock,
          _Section.body => null,
        };
        final foreground = selected
            ? colors.textOnPrimarySoft
            : colors.textNeutralStrong;
        final background = !hovered
            ? base
            : selected
            ? Color.lerp(base, colors.bgPrimarySolid, IdsStateOpacity.tintHover)
            : base == null
            ? foreground.withValues(alpha: foreground.a * IdsStateOpacity.hover)
            : Color.lerp(base, foreground, IdsStateOpacity.hover);
        rows.add(
          widgets.TableRow(
            decoration: background == null
                ? null
                : BoxDecoration(color: background),
            children: [
              for (final part in row.children)
                cell(section, part, row, rows.length, foreground),
            ],
          ),
        );
      }
    }

    final columns = rows.firstOrNull?.children.length ?? 0;
    assert(
      rows.every((row) => row.children.length == columns),
      'Every TableRow in a Table needs the same number of cells.',
    );
    final table = widgets.Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.intrinsicHeight,
      defaultColumnWidth: widget.layout == TableLayout.fixed
          ? const FlexColumnWidth()
          : const IntrinsicColumnWidth(flex: 1),
      border: TableBorder(horizontalInside: line),
      children: rows,
    );

    Widget body = LayoutBuilder(
      builder: (context, constraints) {
        assert(
          constraints.hasBoundedWidth,
          'A Table fills its parent, so it needs a bounded width.',
        );
        return ScrollArea(
          orientation: ScrollAreaOrientation.horizontal,
          size: size,
          fade: true,
          child: _AtLeastMinContent(
            viewport: constraints.maxWidth,
            child: table,
          ),
        );
      },
    );

    if (caption != null) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          body,
          Padding(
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
          ),
        ],
      );
    }

    if (!framed) return body;
    final shape = ids.shape(radius: ids.radius.container, side: line);
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(shape: shape),
      child: ClipPath(
        clipper: ShapeBorderClipper(
          shape: ids.shape(radius: ids.radius.container),
          textDirection: Directionality.of(context),
        ),
        child: body,
      ),
    );
  }
}

class _AtLeastMinContent extends SingleChildRenderObjectWidget {
  const _AtLeastMinContent({required this.viewport, super.child});

  final double viewport;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderAtLeastMinContent(viewport);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderAtLeastMinContent renderObject,
  ) => renderObject.viewport = viewport;
}

class _RenderAtLeastMinContent extends RenderProxyBox {
  _RenderAtLeastMinContent(this._viewport);

  double _viewport;
  set viewport(double value) {
    if (value == _viewport) return;
    _viewport = value;
    markNeedsLayout();
  }

  BoxConstraints _fit(RenderBox child) => BoxConstraints.tightFor(
    width: math.max(_viewport, child.getMinIntrinsicWidth(double.infinity)),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(child.getDryLayout(_fit(child)));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_fit(child), parentUsesSize: true);
    size = constraints.constrain(child.size);
  }
}

abstract class _TablePart extends StatelessWidget {
  const _TablePart({super.key});

  @override
  Widget build(BuildContext context) {
    throw FlutterError('$runtimeType must be a child of Table.');
  }
}

class TableHeader extends _TablePart {
  const TableHeader({super.key, required this.children});

  final List<TableRow> children;
}

class TableBody extends _TablePart {
  const TableBody({super.key, required this.children});

  final List<TableRow> children;
}

class TableFooter extends _TablePart {
  const TableFooter({super.key, required this.children});

  final List<TableRow> children;
}

class TableRow extends _TablePart {
  const TableRow({
    super.key,
    this.selected = false,
    this.onPressed,
    required this.children,
  });

  final bool selected;
  final VoidCallback? onPressed;
  final List<Widget> children;
}

class TableHead extends _TablePart {
  const TableHead({
    super.key,
    this.align = TableAlign.start,
    required this.child,
  });

  final TableAlign align;
  final Widget child;
}

class TableCell extends _TablePart {
  const TableCell({
    super.key,
    this.align = TableAlign.start,
    required this.child,
  });

  final TableAlign align;
  final Widget child;
}

class TableCaption extends _TablePart {
  const TableCaption({super.key, required this.child});

  final Widget child;
}
