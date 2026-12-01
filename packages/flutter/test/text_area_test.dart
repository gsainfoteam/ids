import 'package:flutter/material.dart' hide TextField;
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';
import 'package:ids_flutter/src/interaction/resize_handle.dart';
import 'package:ids_flutter/src/interaction/text_control_shell.dart';

import 'test_theme.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    home: IdsProvider(
      theme: testTheme,
      child: Material(
        child: Center(child: SizedBox(width: 320, child: child)),
      ),
    ),
  ),
);

Finder get _input => find.byType(EditableText);

double _height(WidgetTester tester) =>
    tester.getSize(find.byType(TextArea)).height;

void main() {
  testWidgets('typing reports the value and keeps it in the controller', (
    tester,
  ) async {
    final changes = <String>[];
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await _pump(
      tester,
      TextArea(controller: controller, onValueChange: changes.add),
    );
    await tester.enterText(_input, 'hello');
    expect(changes, ['hello']);
    expect(controller.text, 'hello');
  });

  testWidgets('defaultValue starts the text and form reset restores it', (
    tester,
  ) async {
    final formKey = GlobalKey<FormState>();
    await _pump(
      tester,
      Form(
        key: formKey,
        child: const TextArea(defaultValue: 'draft'),
      ),
    );
    expect(find.text('draft'), findsOneWidget);
    await tester.enterText(_input, 'changed');
    formKey.currentState!.reset();
    await tester.pump();
    expect(find.text('draft'), findsOneWidget);
  });

  testWidgets('rows set the starting height and the text grows past it', (
    tester,
  ) async {
    await _pump(tester, const TextArea(rows: 2));
    final two = _height(tester);
    await _pump(tester, const TextArea(rows: 4));
    final four = _height(tester);
    expect(four, greaterThan(two));
    await tester.enterText(_input, List.filled(8, 'line').join('\n'));
    await tester.pump();
    expect(_height(tester), greaterThan(four));
  });

  testWidgets('maxRows stops the growth', (tester) async {
    await _pump(tester, const TextArea(rows: 2, maxRows: 3));
    await tester.enterText(_input, List.filled(10, 'line').join('\n'));
    await tester.pump();
    final capped = _height(tester);
    await _pump(tester, const TextArea(rows: 3, maxRows: 3));
    expect(_height(tester), closeTo(capped, .5));
  });

  testWidgets('maxLength refuses the extra characters', (tester) async {
    await _pump(tester, const TextArea(maxLength: 5));
    await tester.enterText(_input, 'abcdefgh');
    expect(find.text('abcde'), findsOneWidget);
  });

  testWidgets('the count shows the length and the limit', (tester) async {
    await _pump(
      tester,
      const TextArea(maxLength: 100, bottom: [TextAreaCount()]),
    );
    expect(find.text('0/100'), findsOneWidget);
    await tester.enterText(_input, 'abc');
    await tester.pump();
    expect(find.text('3/100'), findsOneWidget);
  });

  testWidgets('the count without a limit shows the length only', (
    tester,
  ) async {
    await _pump(tester, const TextArea(bottom: [TextAreaCount()]));
    await tester.enterText(_input, 'abcd');
    await tester.pump();
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('near the limit the count is announced after a typing pause', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      const TextArea(maxLength: 20, bottom: [TextAreaCount()]),
    );
    await tester.enterText(_input, 'a' * 15);
    await tester.pump();
    expect(find.semantics.byLabel(RegExp('5')), findsNothing);
    await tester.pump(const Duration(milliseconds: 700));
    final messages = IdsProvider.of(
      tester.element(find.byType(TextArea)),
    ).messages;
    expect(
      find.semantics.byLabel(messages.textAreaRemaining(remaining: 5)),
      findsOneWidget,
    );
    await tester.enterText(_input, 'a' * 20);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(
      find.semantics.byLabel(messages.textAreaLimitReached),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('a custom announcement replaces the default sentence', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      TextArea(
        maxLength: 10,
        bottom: [TextAreaCount(announce: (state) => '${state.remaining} left')],
      ),
    );
    await tester.enterText(_input, 'a' * 9);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.semantics.byLabel('1 left'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('top and bottom bars draw their children', (tester) async {
    await _pump(
      tester,
      const TextArea(top: [Text('Top')], bottom: [Text('Bottom')]),
    );
    expect(find.text('Top'), findsOneWidget);
    expect(find.text('Bottom'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Top')).dy,
      lessThan(tester.getTopLeft(_input).dy),
    );
    expect(
      tester.getTopLeft(find.text('Bottom')).dy,
      greaterThan(tester.getBottomLeft(_input).dy),
    );
  });

  testWidgets('required blocks the form until there is text', (tester) async {
    final formKey = GlobalKey<FormState>();
    await _pump(
      tester,
      Form(key: formKey, child: const TextArea(required: true)),
    );
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    final messages = IdsProvider.of(
      tester.element(find.byType(TextArea)),
    ).messages;
    expect(find.text(messages.textFieldRequired), findsOneWidget);
    await tester.enterText(_input, 'x');
    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets('disabled and read-only refuse typing', (tester) async {
    await _pump(
      tester,
      const Column(
        children: [
          TextArea(disabled: true, defaultValue: 'locked'),
          TextArea(readOnly: true, defaultValue: 'fixed'),
        ],
      ),
    );
    final fields = tester.widgetList<EditableText>(_input).toList();
    expect(fields.first.focusNode.canRequestFocus, isFalse);
    expect(fields.last.readOnly, isTrue);
  });

  testWidgets('the Field label names the area', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      const Field(
        children: [
          FieldLabel(child: Text('Message')),
          TextArea(),
        ],
      ),
    );
    expect(find.semantics.byLabel('Message'), findsWidgets);
    semantics.dispose();
  });

  testWidgets('tiny uses the caption size', (tester) async {
    await _pump(
      tester,
      const Column(
        children: [
          TextArea(defaultValue: 'a'),
          TextArea(size: IdsSize.tiny, defaultValue: 'b'),
        ],
      ),
    );
    final styles = tester
        .widgetList<EditableText>(_input)
        .map((input) => input.style.fontSize!)
        .toList();
    expect(styles[1], lessThan(styles[0]));
  });
  resizeTests();
}

void resizeTests() {
  void testResize(
    String name,
    Future<void> Function(WidgetTester tester) body,
  ) => testWidgets(name, (tester) async {
    await body(tester);
    await tester.pump(const Duration(seconds: 1));
  });

  double shellWidth(WidgetTester tester) =>
      tester.getSize(find.byType(TextControlShell)).width;

  Finder handle() => find.byType(ResizeEdge);

  double heightOfInput(WidgetTester tester) =>
      tester.getSize(find.byType(TextArea)).height;

  group('resize', () {
    testResize('auto and none draw no handle', (tester) async {
      for (final resize in [TextAreaResize.auto, TextAreaResize.none]) {
        await _pump(tester, TextArea(resize: resize));
        expect(find.byType(ResizeEdge), findsNothing);
        expect(find.byType(ResizeGrip), findsNothing);
      }
    });

    testResize('none keeps the rows and scrolls inside', (tester) async {
      await _pump(tester, const TextArea(resize: TextAreaResize.none, rows: 2));
      final before = tester.getSize(find.byType(TextArea)).height;
      await tester.enterText(_input, List.filled(12, 'line').join('\n'));
      await tester.pump();
      expect(tester.getSize(find.byType(TextArea)).height, before);
    });

    testResize('vertical, horizontal and both pick their handle', (
      tester,
    ) async {
      await _pump(tester, const TextArea(resize: TextAreaResize.vertical));
      expect(find.byType(ResizeEdge), findsOneWidget);
      expect(find.byType(ResizeGrip), findsNothing);
      await _pump(tester, const TextArea(resize: TextAreaResize.horizontal));
      expect(find.byType(ResizeEdge), findsOneWidget);
      await _pump(tester, const TextArea(resize: TextAreaResize.both));
      expect(find.byType(ResizeGrip), findsOneWidget);
      expect(find.byType(ResizeEdge), findsNothing);
    });

    testResize('dragging the bottom edge changes the height', (tester) async {
      await _pump(tester, const TextArea(resize: TextAreaResize.vertical));
      final before = heightOfInput(tester);
      await tester.drag(handle(), const Offset(0, 60));
      await tester.pump();
      expect(heightOfInput(tester), closeTo(before + 60, 1));
      await tester.drag(handle(), const Offset(0, -500));
      await tester.pump();
      expect(heightOfInput(tester), lessThan(before));
      expect(heightOfInput(tester), greaterThan(0));
    });

    testResize('the height never goes under one line', (tester) async {
      await _pump(tester, const TextArea(resize: TextAreaResize.vertical));
      await tester.drag(handle(), const Offset(0, -2000));
      await tester.pump();
      expect(heightOfInput(tester), greaterThan(10));
    });

    testResize('the arrow keys step the height and Shift steps further', (
      tester,
    ) async {
      await _pump(tester, const TextArea(resize: TextAreaResize.vertical));
      final before = heightOfInput(tester);
      handle().evaluate();
      final focus = Focus.of(
        tester.element(find.byType(ResizeEdge)),
        scopeOk: true,
      );
      focus.requestFocus();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(heightOfInput(tester), closeTo(before + 16, 1));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      expect(heightOfInput(tester), closeTo(before + 16 + 64, 1));
    });

    testResize('a double tap brings the height back', (tester) async {
      await _pump(tester, const TextArea(resize: TextAreaResize.vertical));
      final before = heightOfInput(tester);
      await tester.drag(handle(), const Offset(0, 80));
      await tester.pump();
      await tester.tap(handle());
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(handle());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(heightOfInput(tester), closeTo(before, 1));
    });

    testResize('Escape while dragging puts the height back', (tester) async {
      await _pump(tester, const TextArea(resize: TextAreaResize.vertical));
      final before = heightOfInput(tester);
      final gesture = await tester.startGesture(tester.getCenter(handle()));
      await gesture.moveBy(const Offset(0, 80));
      await tester.pump();
      expect(heightOfInput(tester), greaterThan(before + 40));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(heightOfInput(tester), closeTo(before, 1));
      await gesture.up();
    });

    testResize('the horizontal edge narrows the area and stops at the min', (
      tester,
    ) async {
      await _pump(tester, const TextArea(resize: TextAreaResize.horizontal));
      final before = shellWidth(tester);
      expect(before, 320);
      await tester.drag(handle(), const Offset(-100, 0));
      await tester.pump();
      expect(shellWidth(tester), closeTo(220, 1));
      await tester.drag(handle(), const Offset(-1000, 0));
      await tester.pump();
      expect(shellWidth(tester), closeTo(96, 1));
      await tester.drag(handle(), const Offset(1000, 0));
      await tester.pump();
      expect(shellWidth(tester), closeTo(320, 1));
    });

    testResize(
      'in right-to-left text the edge sits on the left and drags the other way',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: IdsProvider(
                theme: testTheme,
                child: Material(
                  child: Center(
                    child: SizedBox(
                      width: 320,
                      child: const TextArea(resize: TextAreaResize.horizontal),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        final edge = tester.getCenter(find.byType(ResizeEdge));
        final shell = tester.getRect(find.byType(TextControlShell));
        expect(edge.dx, lessThan(shell.center.dx));
        await tester.drag(find.byType(ResizeEdge), const Offset(100, 0));
        await tester.pump();
        expect(shellWidth(tester), closeTo(220, 1));
      },
    );

    testResize('the corner grip resizes both ways', (tester) async {
      await _pump(tester, const TextArea(resize: TextAreaResize.both));
      final size = tester.getSize(find.byType(TextControlShell));
      final grip = find.byType(ResizeGrip);
      await tester.drag(grip, const Offset(-60, 40));
      await tester.pump();
      final next = tester.getSize(find.byType(TextControlShell));
      expect(next.width, closeTo(size.width - 60, 1));
      expect(next.height, closeTo(size.height + 40, 1));
    });

    testResize('disabled blocks the handle', (tester) async {
      await _pump(
        tester,
        const TextArea(resize: TextAreaResize.vertical, disabled: true),
      );
      final before = heightOfInput(tester);
      await tester.drag(handle(), const Offset(0, 60), warnIfMissed: false);
      await tester.pump();
      expect(heightOfInput(tester), before);
    });

    testResize('the edge is named and can be nudged by assistive technology', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, const TextArea(resize: TextAreaResize.vertical));
      final before = heightOfInput(tester);
      final node = find.semantics.byAction(SemanticsAction.increase);
      tester.semantics.increase(node);
      await tester.pump();
      expect(heightOfInput(tester), closeTo(before + 16, 1));
      semantics.dispose();
    });
  });
}
