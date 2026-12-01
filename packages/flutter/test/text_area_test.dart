import 'package:flutter/material.dart' hide TextField;
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';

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
}
