import 'package:flutter/widgets.dart' hide Table, TableCell, TableRow;
import 'package:flutter/widgets.dart' as widgets show Table;
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';

import 'test_theme.dart';

Future<void> pump(WidgetTester tester, Widget table, {double width = 320}) =>
    tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: IdsProvider(
            theme: testTheme,
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(width: width, child: table),
            ),
          ),
        ),
      ),
    );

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

Color? rowColor(WidgetTester tester, int row) {
  final table = tester.widget<widgets.Table>(find.byType(widgets.Table));
  return (table.children[row].decoration as BoxDecoration?)?.color;
}

void main() {
  testWidgets('lays header, body and footer rows in one grid', (tester) async {
    await pump(tester, members());
    expect(tester.getSize(find.byType(widgets.Table)).width, 320);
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

  testWidgets('a wide table scrolls sideways', (tester) async {
    await pump(tester, members(), width: 80);
    expect(find.byType(ScrollArea), findsOne);
    expect(tester.getSize(find.byType(widgets.Table)).width, greaterThan(78));
    expect(tester.takeException(), isNull);
  });

  testWidgets('marks the header, footer, selected and striped rows', (
    tester,
  ) async {
    await pump(tester, members(selected: 1));
    final colors = IdsProvider.of(
      tester.element(find.byType(widgets.Table)),
    ).colors;
    expect(rowColor(tester, 0), colors.bgBlock);
    expect(rowColor(tester, 1), isNull);
    expect(rowColor(tester, 2), colors.bgPrimarySoft);
    expect(rowColor(tester, 4), colors.bgBlock);

    await pump(tester, members(variant: TableVariant.striped));
    expect(rowColor(tester, 2), colors.bgBlock);
    expect(rowColor(tester, 3), isNull);

    await pump(tester, members(variant: TableVariant.ghost));
    expect(rowColor(tester, 0), isNull);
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
    final standard = tester.getSize(find.byType(widgets.Table)).height;
    await pump(tester, members(size: IdsSize.tiny));
    expect(
      tester.getSize(find.byType(widgets.Table)).height,
      lessThan(standard),
    );
  });

  testWidgets('hovering a pressable row shows the state layer', (tester) async {
    await pump(tester, members(onPressed: (_) {}));
    expect(rowColor(tester, 1), isNull);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('kim')));
    await tester.pump();
    final colors = IdsProvider.of(
      tester.element(find.byType(widgets.Table)),
    ).colors;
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
    expect(tester.getSize(find.byType(widgets.Table)).width, 320);
    expect(
      tester.getSize(find.textContaining('a long')).height,
      greaterThan(tester.getSize(find.text('name')).height),
    );
  });
}
