import 'package:flutter/material.dart' hide IconButton, TextField;
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';
import 'package:intl/intl.dart';

import 'test_theme.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    home: IdsProvider(
      theme: testTheme,
      locale: IdsLocale.en,
      child: Material(
        child: Center(child: SizedBox(width: 280, child: child)),
      ),
    ),
  ),
);

Finder get _input => find.byType(EditableText);

String _text(WidgetTester tester) =>
    tester.widget<EditableText>(_input).controller.text;

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

Finder get _up => find.bySemanticsLabel('Increase');
Finder get _down => find.bySemanticsLabel('Decrease');

void main() {
  testWidgets('arrow keys step the value and report it', (tester) async {
    final changes = <double?>[];
    await _pump(
      tester,
      NumberField(defaultValue: 5, onValueChange: changes.add),
    );
    await tester.tap(_input);
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowUp);
    await _key(tester, LogicalKeyboardKey.arrowUp);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(changes, [6, 7, 6]);
    expect(_text(tester), '6');
  });

  testWidgets('shift steps by ten times, alt by a tenth, page keys by ten', (
    tester,
  ) async {
    final changes = <double?>[];
    await _pump(
      tester,
      NumberField(defaultValue: 0, onValueChange: changes.add),
    );
    await tester.tap(_input);
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await _key(tester, LogicalKeyboardKey.arrowUp);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await _key(tester, LogicalKeyboardKey.arrowUp);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await _key(tester, LogicalKeyboardKey.pageDown);
    expect(changes, [10, 10.1, 0.1]);
  });

  testWidgets('home and end jump to the bounds', (tester) async {
    final changes = <double?>[];
    await _pump(
      tester,
      NumberField(defaultValue: 5, min: 0, max: 10, onValueChange: changes.add),
    );
    await tester.tap(_input);
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.end);
    await _key(tester, LogicalKeyboardKey.home);
    expect(changes, [10, 0]);
  });

  testWidgets('steps stay inside min and max', (tester) async {
    final changes = <double?>[];
    await _pump(
      tester,
      NumberField(
        defaultValue: 9,
        min: 0,
        max: 10,
        step: 5,
        onValueChange: changes.add,
      ),
    );
    await tester.tap(_input);
    await tester.pump();
    await _key(tester, LogicalKeyboardKey.arrowUp);
    expect(changes.last, 10);
    await _key(tester, LogicalKeyboardKey.arrowUp);
    expect(changes.last, 10);
  });

  testWidgets('a tenth step lands on 0.3, not 0.30000000000000004', (
    tester,
  ) async {
    final changes = <double?>[];
    await _pump(
      tester,
      NumberField(defaultValue: 0, step: .1, onValueChange: changes.add),
    );
    await tester.tap(_input);
    await tester.pump();
    for (var i = 0; i < 3; i++) {
      await _key(tester, LogicalKeyboardKey.arrowUp);
    }
    expect(changes.last, 0.3);
    expect(_text(tester), '0.3');
  });

  testWidgets('typing reports the number and a blur formats it', (
    tester,
  ) async {
    final changes = <double?>[];
    await _pump(tester, NumberField(onValueChange: changes.add));
    await tester.tap(_input);
    await tester.pump();
    await tester.enterText(_input, '1234.5');
    expect(changes.last, 1234.5);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(_text(tester), '1,234.5');
  });

  testWidgets('text that is not a number is refused', (tester) async {
    await _pump(tester, const NumberField(defaultValue: 4));
    await tester.tap(_input);
    await tester.pump();
    await tester.enterText(_input, '4x');
    expect(_text(tester), '4');
  });

  testWidgets('a blur snaps a typed value to the step and the bounds', (
    tester,
  ) async {
    final changes = <double?>[];
    await _pump(
      tester,
      NumberField(min: 0, max: 10, step: 5, onValueChange: changes.add),
    );
    await tester.tap(_input);
    await tester.pump();
    await tester.enterText(_input, '7');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(changes.last, 5);
    expect(_text(tester), '5');
  });

  testWidgets('a value above max marks the field invalid until it is fixed', (
    tester,
  ) async {
    await _pump(tester, const NumberField(max: 10));
    await tester.tap(_input);
    await tester.pump();
    await tester.enterText(_input, '12');
    await tester.pump();
    expect(tester.widget<TextField>(find.byType(TextField)).invalid, isTrue);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(_text(tester), '10');
    expect(tester.widget<TextField>(find.byType(TextField)).invalid, isFalse);
  });

  testWidgets('the stepper buttons step and stop at the bounds', (
    tester,
  ) async {
    final changes = <double?>[];
    await _pump(
      tester,
      NumberField(defaultValue: 9, max: 10, onValueChange: changes.add),
    );
    await tester.tap(_up);
    await tester.pump();
    await tester.tap(_up);
    await tester.pump();
    expect(changes, [10]);
    await tester.tap(_down);
    await tester.pump();
    expect(changes, [10, 9]);
  });

  testWidgets('holding a stepper button repeats the step', (tester) async {
    final changes = <double?>[];
    await _pump(
      tester,
      NumberField(defaultValue: 0, onValueChange: changes.add),
    );
    final gesture = await tester.startGesture(tester.getCenter(_up));
    await tester.pump();
    expect(changes, [1]);
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump(const Duration(milliseconds: 130));
    expect(changes.length, greaterThanOrEqualTo(3));
    await gesture.up();
    final stopped = changes.length;
    await tester.pump(const Duration(seconds: 1));
    expect(changes.length, stopped);
  });

  testWidgets('inline buttons draw plus and minus on both sides', (
    tester,
  ) async {
    final changes = <double?>[];
    await _pump(
      tester,
      NumberField(
        defaultValue: 1,
        onValueChange: changes.add,
        leading: const NumberFieldDecrement(),
        trailing: const NumberFieldIncrement(),
      ),
    );
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    expect(changes, [2, 1]);
  });

  testWidgets('assistive technology can increase and decrease', (tester) async {
    final semantics = tester.ensureSemantics();
    final changes = <double?>[];
    await _pump(
      tester,
      NumberField(
        defaultValue: 3,
        semanticLabel: 'Quantity',
        onValueChange: changes.add,
      ),
    );
    final node = find.semantics.byAction(SemanticsAction.increase);
    await tester.pump();
    tester.semantics.increase(node);
    tester.semantics.decrease(node);
    expect(changes.whereType<double>().toList(), [4, 3]);
    semantics.dispose();
  });

  testWidgets('disabled and read-only ignore keys and buttons', (tester) async {
    final changes = <double?>[];
    await _pump(
      tester,
      Column(
        children: [
          NumberField(
            defaultValue: 1,
            disabled: true,
            onValueChange: changes.add,
          ),
          NumberField(
            defaultValue: 1,
            readOnly: true,
            onValueChange: changes.add,
          ),
        ],
      ),
    );
    await tester.tap(_up.first, warnIfMissed: false);
    await tester.tap(_up.last, warnIfMissed: false);
    await tester.pump();
    expect(changes, isEmpty);
  });

  testWidgets('a controlled value follows the parent', (tester) async {
    await _pump(tester, const NumberField(value: 2));
    await tester.tap(_up);
    await tester.pump();
    expect(_text(tester), '2');
    await _pump(tester, const NumberField(value: 8));
    expect(_text(tester), '8');
  });

  testWidgets('a custom format shows and reads percentages', (tester) async {
    final changes = <double?>[];
    await _pump(
      tester,
      NumberField(
        defaultValue: 25,
        format: NumberFormat('#0.##', 'en'),
        onValueChange: changes.add,
      ),
    );
    expect(_text(tester), '25');
    await tester.tap(_input);
    await tester.pump();
    await tester.enterText(_input, '7.5');
    expect(changes.last, 7.5);
  });

  testWidgets('the Korean locale uses its own separators', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: IdsProvider(
          theme: testTheme,
          locale: IdsLocale.ko,
          child: const Material(
            child: Center(child: NumberField(defaultValue: 1234.5)),
          ),
        ),
      ),
    );
    expect(_text(tester), '1,234.5');
  });

  testWidgets('clearable empties the value', (tester) async {
    final changes = <double?>[];
    await _pump(
      tester,
      NumberField(defaultValue: 3, clearable: true, onValueChange: changes.add),
    );
    await tester.tap(_input);
    await tester.pump();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(changes.last, isNull);
    expect(_text(tester), '');
  });
}
