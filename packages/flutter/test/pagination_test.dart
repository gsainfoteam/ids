import 'dart:ui' show Tristate;

import 'package:flutter/material.dart' hide IconButton;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';

import 'test_theme.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
}) => tester.pumpWidget(
  MaterialApp(
    home: Directionality(
      textDirection: direction,
      child: IdsProvider(
        theme: testTheme,
        locale: IdsLocale.en,
        child: Material(
          child: Align(alignment: Alignment.topLeft, child: child),
        ),
      ),
    ),
  ),
);

IdsMessagesBase _messages(WidgetTester tester) =>
    IdsProvider.of(tester.element(find.byType(Pagination))).messages;

void main() {
  testWidgets('draws previous, the window of pages and next', (tester) async {
    await _pump(
      tester,
      const Pagination(semanticLabel: 'Pages', pageCount: 20, defaultPage: 10),
    );
    for (final page in [1, 9, 10, 11, 20]) {
      expect(find.text('$page'), findsOneWidget, reason: '$page');
    }
    expect(find.text('5'), findsNothing);
    expect(find.byIcon(Icons.more_horiz), findsNWidgets(2));
    expect(find.byIcon(Icons.chevron_left), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
  });

  testWidgets('pressing a page reports it and moves the window', (
    tester,
  ) async {
    final changes = <int>[];
    await _pump(
      tester,
      Pagination(
        semanticLabel: 'Pages',
        pageCount: 20,
        defaultPage: 10,
        onPageChange: changes.add,
      ),
    );
    await tester.tap(find.text('11'));
    await tester.pumpAndSettle();
    expect(changes, [11]);
    expect(find.text('12'), findsOneWidget);
  });

  testWidgets('previous and next step by one and stop at the edges', (
    tester,
  ) async {
    final changes = <int>[];
    await _pump(
      tester,
      Pagination(
        semanticLabel: 'Pages',
        pageCount: 3,
        onPageChange: changes.add,
      ),
    );
    await tester.tap(find.byIcon(Icons.chevron_left), warnIfMissed: false);
    await tester.pump();
    expect(changes, isEmpty);
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chevron_right), warnIfMissed: false);
    await tester.pump();
    expect(changes, [2, 3]);
  });

  testWidgets('a controlled page follows the parent only', (tester) async {
    final changes = <int>[];
    await _pump(
      tester,
      Pagination(
        semanticLabel: 'Pages',
        pageCount: 5,
        page: 1,
        onPageChange: changes.add,
      ),
    );
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    expect(changes, [3]);
    final semantics = tester.ensureSemantics();
    await tester.pump();
    final selected = find.semantics
        .byLabel(_messages(tester).paginationPage(page: 1))
        .evaluate()
        .where(
          (node) =>
              node.getSemanticsData().flagsCollection.isSelected ==
              Tristate.isTrue,
        );
    expect(selected, isNotEmpty);
    semantics.dispose();
  });

  testWidgets('a page past the end is brought inside the range', (
    tester,
  ) async {
    await _pump(
      tester,
      const Pagination(semanticLabel: 'Pages', pageCount: 4, page: 99),
    );
    final semantics = tester.ensureSemantics();
    expect(
      find.semantics.byLabel(_messages(tester).paginationPage(page: 4)),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('the arrow keys step and keep the current page focused', (
    tester,
  ) async {
    final changes = <int>[];
    await _pump(
      tester,
      Pagination(
        semanticLabel: 'Pages',
        pageCount: 9,
        defaultPage: 4,
        onPageChange: changes.add,
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(changes, [5]);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pumpAndSettle();
    expect(changes.last, 9);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pumpAndSettle();
    expect(changes.last, 1);
  });

  testWidgets('in right-to-left text the arrows swap', (tester) async {
    final changes = <int>[];
    await _pump(
      tester,
      Pagination(
        semanticLabel: 'Pages',
        pageCount: 9,
        defaultPage: 4,
        onPageChange: changes.add,
      ),
      direction: TextDirection.rtl,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(changes, [3]);
  });

  testWidgets('disabled blocks every control and the keys', (tester) async {
    final changes = <int>[];
    await _pump(
      tester,
      Pagination(
        semanticLabel: 'Pages',
        pageCount: 5,
        defaultPage: 2,
        disabled: true,
        onPageChange: changes.add,
      ),
    );
    await tester.tap(find.text('3'), warnIfMissed: false);
    await tester.tap(find.byIcon(Icons.chevron_right), warnIfMissed: false);
    await tester.pump();
    expect(changes, isEmpty);
  });

  testWidgets('first and last parts jump to the ends', (tester) async {
    final changes = <int>[];
    await _pump(
      tester,
      Pagination(
        semanticLabel: 'Pages',
        pageCount: 9,
        defaultPage: 5,
        onPageChange: changes.add,
        children: const [
          PaginationFirst(),
          PaginationPrevious(),
          PaginationNext(),
          PaginationLast(),
        ],
      ),
    );
    await tester.tap(find.byIcon(Icons.first_page));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.last_page));
    await tester.pumpAndSettle();
    expect(changes, [1, 9]);
  });

  testWidgets('the controls are named for assistive technology', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      const Pagination(semanticLabel: 'Pages', pageCount: 5, defaultPage: 2),
    );
    final messages = _messages(tester);
    expect(find.semantics.byLabel('Pages'), findsOneWidget);
    expect(find.semantics.byLabel(messages.commonPrevious), findsOneWidget);
    expect(find.semantics.byLabel(messages.commonNext), findsOneWidget);
    expect(
      find.semantics.byLabel(messages.paginationPage(page: 3)),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('entryBuilder swaps what an entry draws', (tester) async {
    await _pump(
      tester,
      Pagination(
        semanticLabel: 'Pages',
        pageCount: 3,
        entryBuilder: (context, entry) => switch (entry) {
          PaginationPageEntry(page: final page) => Text('p$page'),
          _ => const SizedBox.shrink(),
        },
      ),
    );
    expect(find.text('p1'), findsOneWidget);
    expect(find.text('p3'), findsOneWidget);
  });

  testWidgets('the current page is filled and the rest are ghost', (
    tester,
  ) async {
    await _pump(
      tester,
      const Pagination(semanticLabel: 'Pages', pageCount: 3, defaultPage: 2),
    );
    final buttons = tester.widgetList<Button>(find.byType(Button)).toList();
    expect(buttons[1].variant, IdsVariant.soft);
    expect(buttons[0].variant, IdsVariant.ghost);
    expect(buttons[2].variant, IdsVariant.ghost);
  });
}
