import 'package:flutter/material.dart' hide IconButton;
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';

import 'test_theme.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    home: IdsProvider(
      theme: testTheme,
      locale: IdsLocale.en,
      child: Material(
        child: Align(alignment: Alignment.topLeft, child: child),
      ),
    ),
  ),
);

Widget _crumb(String label, {VoidCallback? onPressed}) => BreadcrumbItem(
  child: BreadcrumbLink(onPressed: onPressed ?? () {}, child: Text(label)),
);

Widget _page(String label) =>
    BreadcrumbItem(child: BreadcrumbPage(child: Text(label)));

void main() {
  testWidgets('draws links, a current page and a separator between each', (
    tester,
  ) async {
    await _pump(
      tester,
      Breadcrumb(
        semanticLabel: 'Path',
        children: [_crumb('Home'), _crumb('Docs'), _page('Alert')],
      ),
    );
    expect(find.text('Home'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsNWidgets(2));
    expect(
      tester.getTopLeft(find.text('Docs')).dx,
      greaterThan(tester.getTopLeft(find.text('Home')).dx),
    );
  });

  testWidgets('the page is the strong text and links are muted', (
    tester,
  ) async {
    await _pump(
      tester,
      Breadcrumb(
        semanticLabel: 'Path',
        children: [_crumb('Home'), _page('Now')],
      ),
    );
    final colors = IdsProvider.of(tester.element(find.text('Now'))).colors;
    expect(
      DefaultTextStyle.of(tester.element(find.text('Now'))).style.color,
      colors.textNeutralStrong,
    );
    expect(
      DefaultTextStyle.of(tester.element(find.text('Home'))).style.color,
      colors.textNeutral,
    );
  });

  testWidgets('a link press runs its callback', (tester) async {
    var pressed = 0;
    await _pump(
      tester,
      Breadcrumb(
        semanticLabel: 'Path',
        children: [
          _crumb('Home', onPressed: () => pressed++),
          _page('Now'),
        ],
      ),
    );
    await tester.tap(find.text('Home'));
    expect(pressed, 1);
  });

  testWidgets('your own separators replace the automatic ones', (tester) async {
    await _pump(
      tester,
      Breadcrumb(
        semanticLabel: 'Path',
        children: [
          _crumb('Home'),
          const BreadcrumbSeparator(child: Text('/')),
          _page('Now'),
        ],
      ),
    );
    expect(find.text('/'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });

  testWidgets('maxItems keeps the first and the tail and folds the middle', (
    tester,
  ) async {
    await _pump(
      tester,
      Breadcrumb(
        semanticLabel: 'Path',
        maxItems: 3,
        children: [
          _crumb('Home'),
          _crumb('A'),
          _crumb('B'),
          _crumb('C'),
          _page('Now'),
        ],
      ),
    );
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('A'), findsNothing);
    expect(find.text('B'), findsNothing);
    expect(find.text('C'), findsOneWidget);
    expect(find.text('Now'), findsOneWidget);
    expect(find.byIcon(Icons.more_horiz), findsOneWidget);
  });

  testWidgets('the ellipsis shows the hidden crumbs in place', (tester) async {
    await _pump(
      tester,
      Breadcrumb(
        semanticLabel: 'Path',
        maxItems: 3,
        children: [
          _crumb('Home'),
          _crumb('A'),
          _crumb('B'),
          _crumb('C'),
          _page('Now'),
        ],
      ),
    );
    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pump();
    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.byIcon(Icons.more_horiz), findsNothing);
  });

  testWidgets('nothing folds when the path is short enough', (tester) async {
    await _pump(
      tester,
      Breadcrumb(
        semanticLabel: 'Path',
        maxItems: 4,
        children: [_crumb('Home'), _crumb('A'), _page('Now')],
      ),
    );
    expect(find.byIcon(Icons.more_horiz), findsNothing);
  });

  testWidgets('the ellipsis is named and the nav is labelled', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      Breadcrumb(
        semanticLabel: 'Path',
        maxItems: 2,
        children: [_crumb('Home'), _crumb('A'), _page('Now')],
      ),
    );
    final messages = IdsProvider.of(
      tester.element(find.byType(Breadcrumb)),
    ).messages;
    expect(find.semantics.byLabel('Path'), findsOneWidget);
    expect(find.semantics.byLabel(messages.breadcrumbMore), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the separator mirrors in right-to-left text', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: IdsProvider(
            theme: testTheme,
            child: Material(
              child: Align(
                alignment: Alignment.topRight,
                child: Breadcrumb(
                  semanticLabel: 'Path',
                  children: [_crumb('Home'), _page('Now')],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.getTopLeft(find.text('Now')).dx,
      lessThan(tester.getTopLeft(find.text('Home')).dx),
    );
    expect(
      tester
          .widget<Icon>(find.byIcon(Icons.chevron_right))
          .icon!
          .matchTextDirection,
      isTrue,
    );
  });

  testWidgets('tiny shrinks the text', (tester) async {
    await _pump(
      tester,
      Column(
        children: [
          Breadcrumb(semanticLabel: 'A', children: [_page('Big')]),
          Breadcrumb(
            semanticLabel: 'B',
            size: IdsSize.tiny,
            children: [_page('Small')],
          ),
        ],
      ),
    );
    expect(
      tester.getSize(find.text('Small')).height,
      lessThan(tester.getSize(find.text('Big')).height),
    );
  });
}
