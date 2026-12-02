import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart' hide Table, TableCell, TableRow;
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';

import 'test_theme.dart';

const colorFade = TweenAnimationBuilder<Color?>;

Future<void> pump(
  WidgetTester tester,
  Widget table, {
  double width = 320,
  double? height,
  TextDirection direction = TextDirection.ltr,
  bool reduced = false,
}) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: direction,
      child: MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: IdsProvider(
          theme: testTheme,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: width, height: height, child: table),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Table members({
  TableVariant variant = TableVariant.outline,
  IdsSize size = IdsSize.standard,
  int? selected,
  ValueChanged<int>? onPressed,
}) => Table(
  variant: variant,
  size: size,
  children: [
    const TableCaption(child: Text('caption')),
    const TableHeader(
      children: [
        TableRow(
          children: [
            TableHead(child: Text('name')),
            TableHead(align: TableAlign.end, child: Text('balance')),
          ],
        ),
      ],
    ),
    TableBody(
      children: [
        for (final (index, name) in ['kim', 'lee', 'park'].indexed)
          TableRow(
            selected: index == selected,
            onPressed: onPressed == null ? null : () => onPressed(index),
            children: [
              TableCell(child: Text(name)),
              TableCell(align: TableAlign.end, child: Text('${index * 1000}')),
            ],
          ),
      ],
    ),
    const TableFooter(
      children: [
        TableRow(
          children: [
            TableHead(child: Text('total')),
            TableCell(align: TableAlign.end, child: Text('3000')),
          ],
        ),
      ],
    ),
  ],
);

const _rowTexts = ['name', 'kim', 'lee', 'park', 'total'];

Finder cellBox(String text) =>
    find.ancestor(of: find.text(text), matching: find.byType(colorFade)).first;

BoxDecoration cellDecoration(WidgetTester tester, String text) =>
    tester
            .widget<DecoratedBox>(
              find
                  .descendant(
                    of: cellBox(text),
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            )
            .decoration
        as BoxDecoration;

Color? rowColor(WidgetTester tester, int row) {
  final color = cellDecoration(tester, _rowTexts[row]).color;
  return color == null || color.a == 0 ? null : color;
}

IdsColors colorsOf(WidgetTester tester) =>
    IdsProvider.of(tester.element(find.byType(Table))).colors;

TableRow row(List<Widget> cells, {bool selected = false}) =>
    TableRow(selected: selected, children: cells);

void main() {
  testWidgets('lays header, body and footer rows in one grid', (tester) async {
    await pump(tester, members());
    expect(tester.getSize(find.byType(Table)).width, 320);
    expect(
      tester.getTopLeft(find.text('balance')).dx,
      greaterThan(tester.getTopLeft(find.text('name')).dx),
    );
    expect(
      tester.getTopRight(find.text('0')).dx,
      closeTo(tester.getTopRight(find.text('balance')).dx, 0.5),
    );
    expect(
      tester.getTopLeft(find.text('caption')).dy,
      greaterThan(tester.getBottomLeft(find.text('total')).dy),
    );
  });

  testWidgets('the header comes first and the footer last', (tester) async {
    await pump(
      tester,
      const Table(
        children: [
          TableFooter(
            children: [
              TableRow(children: [TableCell(child: Text('foot'))]),
            ],
          ),
          TableBody(
            children: [
              TableRow(children: [TableCell(child: Text('body'))]),
            ],
          ),
          TableHeader(
            children: [
              TableRow(children: [TableHead(child: Text('head'))]),
            ],
          ),
        ],
      ),
    );
    final head = tester.getTopLeft(find.text('head')).dy;
    final body = tester.getTopLeft(find.text('body')).dy;
    final foot = tester.getTopLeft(find.text('foot')).dy;
    expect(head, lessThan(body));
    expect(body, lessThan(foot));
  });

  testWidgets('a child that is not a section is a mistake', (tester) async {
    await pump(tester, const Table(children: [Text('stray')]));
    expect(tester.takeException(), isAssertionError);
  });

  testWidgets('lines take a pixel under every row but the last body row', (
    tester,
  ) async {
    await pump(tester, members(variant: TableVariant.ghost));
    expect(tester.getSize(cellBox('name')).height, 40);
    expect(cellDecoration(tester, 'name').border!.bottom.width, 1);
    expect(tester.getSize(cellBox('kim')).height, 41);
    expect(tester.getSize(cellBox('park')).height, 40);
    expect(cellDecoration(tester, 'park').border, isNull);
    expect(cellDecoration(tester, 'total').border!.top.width, 1);
  });

  testWidgets('cells span columns and rows', (tester) async {
    await pump(
      tester,
      Table(
        variant: TableVariant.ghost,
        children: [
          TableBody(
            children: [
              row(const [
                TableCell(rowSpan: 2, child: Text('tall')),
                TableCell(child: Text('b')),
                TableCell(child: Text('c')),
              ]),
              row(const [
                TableCell(child: Text('e')),
                TableCell(child: Text('f')),
              ]),
              row(const [TableCell(colSpan: 3, child: Text('wide'))]),
            ],
          ),
        ],
      ),
    );
    final tall = tester.getRect(cellBox('tall'));
    final b = tester.getRect(cellBox('b'));
    final e = tester.getRect(cellBox('e'));
    final wide = tester.getRect(cellBox('wide'));
    expect(tall.top, b.top);
    expect(tall.bottom, e.bottom);
    expect(e.left, b.left);
    expect(wide.left, 0);
    expect(wide.width, 320);
    expect(wide.top, tall.bottom);
  });

  testWidgets('spare width goes to the columns by their content', (
    tester,
  ) async {
    await pump(
      tester,
      const Table(
        variant: TableVariant.ghost,
        children: [
          TableBody(
            children: [
              TableRow(
                children: [
                  TableCell(child: SizedBox(width: 18, height: 10)),
                  TableCell(child: SizedBox(width: 58, height: 10)),
                ],
              ),
            ],
          ),
        ],
      ),
      width: 400,
    );
    final widths = [
      for (final box in find.byType(colorFade).evaluate())
        (box.renderObject! as RenderBox).size.width,
    ];
    final first = 18.0 + 32;
    final second = 58.0 + 32;
    final spare = 400 - first - second;
    expect(widths[0], closeTo(first + spare * first / (first + second), 0.01));
    expect(
      widths[1],
      closeTo(second + spare * second / (first + second), 0.01),
    );
  });

  testWidgets('fixed layout shares the width equally', (tester) async {
    await pump(
      tester,
      const Table(
        layout: TableLayout.fixed,
        variant: TableVariant.ghost,
        children: [
          TableBody(
            children: [
              TableRow(
                children: [
                  TableCell(child: Text('a')),
                  TableCell(child: Text('a much longer cell')),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    expect(tester.getSize(cellBox('a')).width, 160);
    expect(tester.getSize(cellBox('a much longer cell')).width, 160);
  });

  testWidgets('column widths fix a column and the rest share the room', (
    tester,
  ) async {
    Widget table(TableLayout layout) => Table(
      layout: layout,
      variant: TableVariant.ghost,
      columnWidths: const [200, null],
      children: const [
        TableBody(
          children: [
            TableRow(
              children: [
                TableCell(child: Text('a')),
                TableCell(child: Text('b')),
              ],
            ),
          ],
        ),
      ],
    );
    await pump(tester, table(TableLayout.fixed));
    expect(tester.getSize(cellBox('a')).width, 200);
    expect(tester.getSize(cellBox('b')).width, 120);

    await pump(tester, table(TableLayout.auto));
    expect(tester.getSize(cellBox('a')).width, 200);
    expect(tester.getSize(cellBox('b')).width, 120);

    await pump(tester, table(TableLayout.fixed), width: 150);
    expect(tester.getSize(cellBox('a')).width, 200);
  });

  testWidgets('a current row looks selected but is not announced so', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      const Table(
        children: [
          TableBody(
            children: [
              TableRow(
                current: true,
                children: [TableCell(child: Text('now'))],
              ),
            ],
          ),
        ],
      ),
    );
    final colors = colorsOf(tester);
    expect(cellDecoration(tester, 'now').color, colors.bgPrimarySoft);
    expect(
      DefaultTextStyle.of(tester.element(find.text('now'))).style.color,
      colors.textOnPrimarySoft,
    );
    final cell = tester.getSemantics(find.text('now'));
    expect(cell.parent!.getSemanticsData().role, SemanticsRole.row);
    expect(
      cell.parent!.getSemanticsData().flagsCollection.isSelected,
      isNot(Tristate.isTrue),
    );
    semantics.dispose();
  });

  testWidgets('a wide table scrolls sideways, caption and all', (tester) async {
    await pump(tester, members(), width: 80);
    expect(find.byType(ScrollArea), findsOne);
    expect(tester.takeException(), isNull);
    final caption = tester.getTopLeft(find.text('caption')).dx;
    await tester.drag(find.text('kim'), const Offset(-40, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('caption')).dx, lessThan(caption));
  });

  testWidgets('the header stays on top while the body scrolls', (tester) async {
    await pump(
      tester,
      Table(
        children: [
          const TableHeader(
            children: [
              TableRow(children: [TableHead(child: Text('head'))]),
            ],
          ),
          TableBody(
            children: [
              for (var index = 0; index < 30; index++)
                row([TableCell(child: Text('row $index'))]),
            ],
          ),
        ],
      ),
      height: 200,
    );
    await tester.pump();
    final top = tester.getTopLeft(find.text('head')).dy;
    await tester.drag(find.text('row 2'), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('head')).dy, top);
    expect(tester.getTopLeft(find.text('row 2')).dy, lessThan(top));
  });

  testWidgets('the vertical bar starts below the pinned header', (
    tester,
  ) async {
    await pump(
      tester,
      Table(
        children: [
          const TableHeader(
            children: [
              TableRow(children: [TableHead(child: Text('head'))]),
            ],
          ),
          TableBody(
            children: [
              for (var index = 0; index < 30; index++)
                row([TableCell(child: Text('row $index'))]),
            ],
          ),
        ],
      ),
      height: 200,
    );
    await tester.pump();
    await tester.drag(find.text('row 2'), const Offset(0, -10));
    await tester.pump();
    final bar = tester.getRect(
      find
          .descendant(
            of: find.byKey(const ValueKey(Axis.vertical)),
            matching: find.byType(AnimatedContainer),
          )
          .first,
    );
    expect(bar.top, greaterThanOrEqualTo(40 + 2));
  });

  testWidgets('marks the header, footer, selected and striped rows', (
    tester,
  ) async {
    await pump(tester, members(selected: 1));
    final colors = colorsOf(tester);
    expect(rowColor(tester, 0), colors.bgBlock);
    expect(rowColor(tester, 1), isNull);
    expect(rowColor(tester, 2), colors.bgPrimarySoft);
    expect(rowColor(tester, 4), colors.bgBlock);

    await pump(tester, members(variant: TableVariant.striped));
    expect(rowColor(tester, 2), colors.bgBlock);
    expect(rowColor(tester, 3), isNull);

    await pump(tester, members(variant: TableVariant.ghost));
    expect(rowColor(tester, 0), colors.bgBase);
  });

  testWidgets('row colours fade unless motion is reduced', (tester) async {
    await pump(tester, members());
    expect(
      tester.widget<TweenAnimationBuilder<Color?>>(cellBox('kim')).duration,
      IdsMotion.fast,
    );
    await pump(tester, members(), reduced: true);
    expect(
      tester.widget<TweenAnimationBuilder<Color?>>(cellBox('kim')).duration,
      Duration.zero,
    );
  });

  testWidgets('a pressable row presses anywhere', (tester) async {
    final pressed = <int>[];
    await pump(tester, members(onPressed: pressed.add));
    await tester.tap(find.text('2000'));
    await tester.tap(find.text('lee'));
    expect(pressed, [2, 1]);
  });

  testWidgets('a tiny table is shorter', (tester) async {
    await pump(tester, members());
    final standard = tester.getSize(find.byType(Table)).height;
    await pump(tester, members(size: IdsSize.tiny));
    expect(tester.getSize(find.byType(Table)).height, lessThan(standard));
  });

  testWidgets('hovering a pressable row shows the state layer', (tester) async {
    await pump(tester, members(onPressed: (_) {}));
    expect(rowColor(tester, 1), isNull);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('kim')));
    await tester.pumpAndSettle();
    final colors = colorsOf(tester);
    expect(
      rowColor(tester, 1),
      colors.textNeutralStrong.withValues(
        alpha: colors.textNeutralStrong.a * IdsStateOpacity.hover,
      ),
    );
  });

  testWidgets('a tall row presses beside its short cells', (tester) async {
    final pressed = <int>[];
    await pump(
      tester,
      Table(
        children: [
          TableBody(
            children: [
              TableRow(
                onPressed: () => pressed.add(0),
                children: const [
                  TableCell(child: Text('short')),
                  TableCell(child: Text('one\ntwo\nthree\nfour')),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    final tall = tester.getRect(find.textContaining('one'));
    final short = tester.getRect(find.text('short'));
    await tester.tapAt(Offset(short.center.dx, tall.top + 2));
    expect(pressed, [0]);
  });

  testWidgets('auto layout wraps long cells before it scrolls', (tester) async {
    await pump(
      tester,
      const Table(
        children: [
          TableBody(
            children: [
              TableRow(
                children: [
                  TableCell(child: Text('name')),
                  TableCell(
                    child: Text(
                      'a long description that has to wrap onto more lines '
                      'because the table is narrow',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    expect(tester.getSize(find.byType(Table)).width, 320);
    expect(
      tester.getSize(find.textContaining('a long')).height,
      greaterThan(tester.getSize(find.text('name')).height),
    );
  });

  testWidgets('right to left lays columns from the right', (tester) async {
    await pump(tester, members(), direction: TextDirection.rtl);
    expect(
      tester.getTopRight(find.text('name')).dx,
      greaterThan(tester.getTopRight(find.text('balance')).dx),
    );
    expect(tester.getTopLeft(find.text('0')).dx, closeTo(16 + 1, 1));
  });

  testWidgets('icons in a cell take the cell text colour', (tester) async {
    await pump(
      tester,
      const Table(
        children: [
          TableBody(
            children: [
              TableRow(
                selected: true,
                children: [TableCell(child: Icon(IconData(0xe000)))],
              ),
            ],
          ),
        ],
      ),
    );
    final icon = IconTheme.of(tester.element(find.byType(Icon)));
    expect(icon.color, colorsOf(tester).textOnPrimarySoft);
  });

  testWidgets('screen readers get a table of rows and cells', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      Table(
        semanticLabel: 'Members',
        children: [
          const TableHeader(
            children: [
              TableRow(children: [TableHead(child: Text('name'))]),
            ],
          ),
          TableBody(
            children: [
              TableRow(
                selected: true,
                onPressed: () {},
                children: const [TableCell(child: Text('kim'))],
              ),
            ],
          ),
        ],
      ),
    );
    final table = tester.getSemantics(find.byType(Table));
    SemanticsNode? tableNode;
    void find_(SemanticsNode node) {
      if (node.getSemanticsData().role == SemanticsRole.table) tableNode = node;
      node.visitChildren((child) {
        find_(child);
        return true;
      });
    }

    find_(table);
    expect(tableNode, isNotNull);
    expect(tableNode!.label, 'Members');
    final rows = <SemanticsNode>[];
    tableNode!.visitChildren((child) {
      rows.add(child);
      return true;
    });
    expect(
      [for (final row in rows) row.getSemanticsData().role],
      [SemanticsRole.row, SemanticsRole.row],
    );
    final header = <SemanticsNode>[];
    rows[0].visitChildren((child) {
      header.add(child);
      return true;
    });
    expect(header.single.getSemanticsData().role, SemanticsRole.columnHeader);
    expect(
      rows[1].getSemanticsData().flagsCollection.isSelected,
      Tristate.isTrue,
    );
    final cells = <SemanticsNode>[];
    rows[1].visitChildren((child) {
      cells.add(child);
      return true;
    });
    expect(
      cells.single.getSemanticsData().hasAction(SemanticsAction.tap),
      isFalse,
    );
    semantics.dispose();
  });

  testWidgets('a cell that grows by itself grows its row in fixed layout', (
    tester,
  ) async {
    late StateSetter grow;
    var lines = 1;
    await pump(
      tester,
      Table(
        layout: TableLayout.fixed,
        variant: TableVariant.ghost,
        children: [
          TableBody(
            children: [
              TableRow(
                children: [
                  TableCell(
                    child: StatefulBuilder(
                      builder: (context, setState) {
                        grow = setState;
                        return SizedBox(
                          key: const Key('grower'),
                          height: 20.0 * lines,
                        );
                      },
                    ),
                  ),
                  const TableCell(child: SizedBox(height: 60)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    grow(() => lines = 10);
    await tester.pump();
    expect(tester.getSize(find.byKey(const Key('grower'))).height, 200);
    expect(tester.getSize(find.byType(Table)).height, 200 + 20);
  });

  testWidgets('a caption leaves cells without intrinsic sizes alone', (
    tester,
  ) async {
    await pump(
      tester,
      Table(
        layout: TableLayout.fixed,
        children: [
          const TableCaption(child: Text('caption')),
          TableBody(
            children: [
              TableRow(
                children: [
                  TableCell(
                    child: LayoutBuilder(
                      builder: (context, constraints) =>
                          const SizedBox(height: 20),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('caption'), findsOne);
  });

  testWidgets('keyed rows keep their cell state when a row goes', (
    tester,
  ) async {
    Widget table(List<String> names) => Table(
      children: [
        TableBody(
          children: [
            for (final name in names)
              TableRow(
                key: ValueKey(name),
                children: [
                  TableCell(
                    child: _Counter(key: ValueKey('counter $name'), name: name),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
    await pump(tester, table(['a', 'b', 'c']));
    await tester.tap(find.text('b:0'));
    await tester.pump();
    expect(find.text('b:1'), findsOne);
    await pump(tester, table(['b', 'c']));
    expect(find.text('b:1'), findsOne);
    expect(find.text('c:0'), findsOne);
  });

  testWidgets('fixed widths stretch when every column is fixed', (
    tester,
  ) async {
    await pump(
      tester,
      const Table(
        layout: TableLayout.fixed,
        variant: TableVariant.ghost,
        columnWidths: [100, 300],
        children: [
          TableBody(
            children: [
              TableRow(
                children: [
                  TableCell(child: Text('a')),
                  TableCell(child: Text('b')),
                ],
              ),
            ],
          ),
        ],
      ),
      width: 400,
    );
    expect(tester.getSize(cellBox('a')).width, 100);
    expect(tester.getSize(cellBox('b')).width, 300);
    await pump(
      tester,
      const Table(
        layout: TableLayout.fixed,
        variant: TableVariant.ghost,
        columnWidths: [50, 150],
        children: [
          TableBody(
            children: [
              TableRow(
                children: [
                  TableCell(child: Text('a')),
                  TableCell(child: Text('b')),
                ],
              ),
            ],
          ),
        ],
      ),
      width: 400,
    );
    expect(tester.getSize(cellBox('a')).width, 100);
    expect(tester.getSize(cellBox('b')).width, 300);
  });

  testWidgets('a row span stops at the end of its section', (tester) async {
    await pump(
      tester,
      const Table(
        variant: TableVariant.ghost,
        children: [
          TableHeader(
            children: [
              TableRow(
                children: [
                  TableHead(rowSpan: 2, child: Text('head')),
                  TableHead(child: Text('other')),
                ],
              ),
            ],
          ),
          TableBody(
            children: [
              TableRow(
                children: [
                  TableCell(child: Text('first')),
                  TableCell(child: Text('second')),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    expect(tester.getSize(cellBox('head')).height, 40);
    expect(tester.getRect(cellBox('first')).left, 0);
  });

  testWidgets('a row that leaves a column empty is a mistake', (tester) async {
    await pump(
      tester,
      const Table(
        children: [
          TableHeader(
            children: [
              TableRow(children: [TableHead(child: Text('one'))]),
            ],
          ),
          TableBody(
            children: [
              TableRow(
                children: [
                  TableCell(child: Text('a')),
                  TableCell(child: Text('b')),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    expect(tester.takeException(), isAssertionError);
  });

  testWidgets('a table needs a bounded width', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: IdsProvider(
          theme: testTheme,
          child: const UnconstrainedBox(child: Table(children: [])),
        ),
      ),
    );
    expect(tester.takeException(), isNotNull);
  });

  testWidgets('tiny rows are 32, 29 and 28 tall', (tester) async {
    await pump(
      tester,
      members(variant: TableVariant.ghost, size: IdsSize.tiny),
    );
    expect(tester.getSize(cellBox('name')).height, 32);
    expect(tester.getSize(cellBox('kim')).height, closeTo(29, 1));
    expect(
      tester.getSize(cellBox('park')).height,
      tester.getSize(cellBox('kim')).height - 1,
    );
  });

  testWidgets('a pinned header takes the taps on it', (tester) async {
    final pressed = <int>[];
    await pump(
      tester,
      Table(
        children: [
          const TableHeader(
            children: [
              TableRow(children: [TableHead(child: Text('head'))]),
            ],
          ),
          TableBody(
            children: [
              for (var index = 0; index < 30; index++)
                TableRow(
                  onPressed: () => pressed.add(index),
                  children: [TableCell(child: Text('row $index'))],
                ),
            ],
          ),
        ],
      ),
      height: 200,
    );
    await tester.drag(find.text('row 2'), const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getCenter(find.text('head')));
    expect(pressed, isEmpty);
  });

  testWidgets('switching to ghost keeps the scroll position', (tester) async {
    Widget table(TableVariant variant) => Table(
      variant: variant,
      children: [
        TableBody(
          children: [
            for (var index = 0; index < 30; index++)
              TableRow(children: [TableCell(child: Text('row $index'))]),
          ],
        ),
      ],
    );
    await pump(tester, table(TableVariant.outline), height: 200);
    await tester.drag(find.text('row 2'), const Offset(0, -100));
    await tester.pumpAndSettle();
    final top = tester.getTopLeft(find.text('row 5')).dy;
    await pump(tester, table(TableVariant.ghost), height: 200);
    expect(tester.getTopLeft(find.text('row 5')).dy, closeTo(top, 2));
  });

  testWidgets('rows read again after rows change', (tester) async {
    final semantics = tester.ensureSemantics();
    Widget table(int count, int selected) => Table(
      children: [
        TableBody(
          children: [
            for (var index = 0; index < count; index++)
              TableRow(
                selected: index == selected,
                children: [TableCell(child: Text('row $index'))],
              ),
          ],
        ),
      ],
    );
    await pump(tester, table(3, 0));
    await pump(tester, table(2, 1));
    final row = tester.getSemantics(find.text('row 1')).parent!;
    expect(row.getSemanticsData().role, SemanticsRole.row);
    expect(row.getSemanticsData().flagsCollection.isSelected, Tristate.isTrue);
    expect(
      tester
          .getSemantics(find.text('row 0'))
          .parent!
          .getSemanticsData()
          .flagsCollection
          .isSelected,
      isNot(Tristate.isTrue),
    );
    semantics.dispose();
  });

  testWidgets('a free column keeps 64 when fixed columns take the room', (
    tester,
  ) async {
    await pump(
      tester,
      const Table(
        layout: TableLayout.fixed,
        variant: TableVariant.ghost,
        columnWidths: [240, 120, null],
        children: [
          TableBody(
            children: [
              TableRow(
                children: [
                  TableCell(child: Text('a')),
                  TableCell(child: Text('b')),
                  TableCell(child: Text('free')),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    expect(tester.getSize(cellBox('free')).width, 64);
    await tester.drag(find.text('a'), const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(tester.getRect(cellBox('free')).right, lessThanOrEqualTo(320));
  });

  testWidgets('a header label too long for the table scrolls into view', (
    tester,
  ) async {
    const label = 'a header label of several words';
    await pump(
      tester,
      const Table(
        children: [
          TableHeader(
            children: [
              TableRow(
                children: [
                  TableHead(child: Text(label)),
                  TableHead(child: Text('another label of several words')),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    final drawn = tester.renderObject<RenderParagraph>(find.text(label));
    expect(
      drawn.size.width,
      greaterThanOrEqualTo(drawn.getMaxIntrinsicWidth(double.infinity)),
    );
  });

  testWidgets('a row keeps its cells when it becomes pressable', (
    tester,
  ) async {
    Widget table(VoidCallback? onPressed) => Table(
      children: [
        TableBody(
          children: [
            TableRow(
              onPressed: onPressed,
              children: const [TableCell(child: _Counter(name: 'a'))],
            ),
          ],
        ),
      ],
    );
    await pump(tester, table(null));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('a:0')));
    await tester.tap(find.text('a:0'));
    await tester.pumpAndSettle();
    expect(cellDecoration(tester, 'a:1').color!.a, 0);

    await pump(tester, table(() {}));
    expect(find.text('a:1'), findsOne);
    expect(cellDecoration(tester, 'a:1').color!.a, greaterThan(0));

    await pump(tester, table(null));
    expect(find.text('a:1'), findsOne);
    expect(cellDecoration(tester, 'a:1').color!.a, 0);
  });

  testWidgets('rows in different sections may share a key', (tester) async {
    const shared = ValueKey('summary');
    await pump(
      tester,
      const Table(
        children: [
          TableHeader(
            children: [
              TableRow(
                key: shared,
                children: [TableHead(child: Text('head'))],
              ),
            ],
          ),
          TableBody(
            children: [
              TableRow(
                key: shared,
                children: [TableCell(child: Text('one'))],
              ),
            ],
          ),
          TableBody(
            children: [
              TableRow(
                key: shared,
                children: [TableCell(child: Text('two'))],
              ),
            ],
          ),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('two'), findsOne);
  });

  testWidgets('a spanning cell widens only the columns without a set width', (
    tester,
  ) async {
    const wide = ValueKey('wide');
    await pump(
      tester,
      const Table(
        variant: TableVariant.ghost,
        columnWidths: [80, null],
        children: [
          TableBody(
            children: [
              TableRow(
                children: [
                  TableCell(
                    colSpan: 2,
                    child: SizedBox(key: wide, width: 400, height: 10),
                  ),
                ],
              ),
              TableRow(
                children: [
                  TableCell(child: Text('a')),
                  TableCell(child: Text('b')),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    expect(tester.getSize(find.byKey(wide)).width, 400);
    expect(tester.getSize(cellBox('a')).width, 80);
  });

  testWidgets('a cell laid over a row span is a mistake', (tester) async {
    await pump(
      tester,
      const Table(
        children: [
          TableBody(
            children: [
              TableRow(
                children: [
                  TableCell(child: Text('a')),
                  TableCell(rowSpan: 2, child: Text('tall')),
                  TableCell(child: Text('c')),
                ],
              ),
              TableRow(children: [TableCell(colSpan: 2, child: Text('over'))]),
            ],
          ),
        ],
      ),
    );
    expect(tester.takeException(), isAssertionError);
  });

  for (final direction in TextDirection.values) {
    testWidgets(
      'Tab follows the rows, not the pinned header, in ${direction.name}',
      (tester) async {
        final nodes = {
          for (final name in [
            'head start',
            'head end',
            for (var index = 0; index < 30; index++) ...[
              'row $index start',
              'row $index end',
            ],
          ])
            name: FocusNode(debugLabel: name),
        };
        addTearDown(() {
          for (final node in nodes.values) {
            node.dispose();
          }
        });
        Widget control(String name) =>
            Focus(focusNode: nodes[name], child: Text(name));
        await pump(
          tester,
          Table(
            children: [
              TableHeader(
                children: [
                  TableRow(
                    children: [
                      TableHead(child: control('head start')),
                      TableHead(child: control('head end')),
                    ],
                  ),
                ],
              ),
              TableBody(
                children: [
                  for (var index = 0; index < 30; index++)
                    row([
                      TableCell(child: control('row $index start')),
                      TableCell(child: control('row $index end')),
                    ]),
                ],
              ),
            ],
          ),
          height: 200,
          direction: direction,
        );
        final vertical = tester.state<ScrollableState>(
          find.byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          ),
        );
        vertical.position.jumpTo(
          tester.getTopLeft(find.text('row 5 start')).dy -
              tester.getBottomLeft(find.text('head start')).dy,
        );
        await tester.pumpAndSettle();
        String focused() => primaryFocus!.debugLabel!;

        nodes['row 5 start']!.requestFocus();
        await tester.pump();
        primaryFocus!.previousFocus();
        await tester.pumpAndSettle();
        expect(focused(), 'row 4 end');

        primaryFocus!.nextFocus();
        await tester.pumpAndSettle();
        expect(focused(), 'row 5 start');
        primaryFocus!.nextFocus();
        await tester.pumpAndSettle();
        expect(focused(), 'row 5 end');

        nodes['row 0 start']!.requestFocus();
        await tester.pump();
        primaryFocus!.previousFocus();
        await tester.pumpAndSettle();
        expect(focused(), 'head end');
      },
    );
  }
}

class _Counter extends StatefulWidget {
  const _Counter({super.key, required this.name});

  final String name;

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => setState(() => _count++),
    child: Text('${widget.name}:$_count'),
  );
}
