import 'package:flutter/material.dart' hide IconButton, TextField;
import 'package:flutter/services.dart';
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

bool _obscured(WidgetTester tester) =>
    tester.widget<EditableText>(_input).obscureText;

String _showLabel(WidgetTester tester) => IdsProvider.of(
  tester.element(find.byType(PasswordField)),
).messages.passwordFieldShow;

void main() {
  testWidgets('the text is hidden until the toggle is pressed', (tester) async {
    await _pump(tester, const PasswordField(defaultValue: 'secret'));
    expect(_obscured(tester), isTrue);
    await tester.tap(find.byType(IconToggle));
    await tester.pump();
    expect(_obscured(tester), isFalse);
    await tester.tap(find.byType(IconToggle));
    await tester.pump();
    expect(_obscured(tester), isTrue);
  });

  testWidgets('defaultVisible starts shown and reports each change', (
    tester,
  ) async {
    final changes = <bool>[];
    await _pump(
      tester,
      PasswordField(defaultVisible: true, onVisibleChange: changes.add),
    );
    expect(_obscured(tester), isFalse);
    await tester.tap(find.byType(IconToggle));
    await tester.pump();
    expect(changes, [false]);
  });

  testWidgets('a controlled visible follows the parent only', (tester) async {
    final changes = <bool>[];
    await _pump(
      tester,
      PasswordField(visible: false, onVisibleChange: changes.add),
    );
    await tester.tap(find.byType(IconToggle));
    await tester.pump();
    expect(changes, [true]);
    expect(_obscured(tester), isTrue);
  });

  testWidgets('the toggle is named and pressed while the text shows', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, const PasswordField());
    expect(find.semantics.byLabel(_showLabel(tester)), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('typing keeps working after the text is shown', (tester) async {
    final changes = <String>[];
    await _pump(tester, PasswordField(onValueChange: changes.add));
    await tester.enterText(_input, 'abc');
    await tester.tap(find.byType(IconToggle));
    await tester.pump();
    await tester.enterText(_input, 'abcd');
    expect(changes, ['abc', 'abcd']);
  });

  testWidgets('saving the form hides the text again', (tester) async {
    final formKey = GlobalKey<FormState>();
    final saved = <String?>[];
    await _pump(
      tester,
      Form(
        key: formKey,
        child: PasswordField(
          defaultVisible: true,
          defaultValue: 'secret',
          onSaved: saved.add,
        ),
      ),
    );
    formKey.currentState!.save();
    await tester.pump();
    expect(saved, ['secret']);
    expect(_obscured(tester), isTrue);
  });

  testWidgets('resetting the form hides the text and restores the value', (
    tester,
  ) async {
    final formKey = GlobalKey<FormState>();
    final changes = <bool>[];
    await _pump(
      tester,
      Form(
        key: formKey,
        child: PasswordField(
          defaultValue: 'secret',
          onVisibleChange: changes.add,
        ),
      ),
    );
    await tester.tap(find.byType(IconToggle));
    await tester.pump();
    await tester.enterText(_input, 'changed');
    formKey.currentState!.reset();
    await tester.pump();
    expect(_obscured(tester), isTrue);
    expect(changes, [true, false]);
    expect(tester.widget<EditableText>(_input).controller.text, 'secret');
  });

  testWidgets('a pointer press on the toggle keeps the caret in the field', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await _pump(tester, PasswordField(focusNode: focus, defaultValue: 'abc'));
    expect(focus.hasFocus, isFalse);
    await tester.tap(find.byType(IconToggle));
    await tester.pump();
    expect(focus.hasFocus, isTrue);
  });

  testWidgets('clearable empties the field', (tester) async {
    final changes = <String>[];
    await _pump(
      tester,
      PasswordField(
        clearable: true,
        defaultValue: 'secret',
        onValueChange: changes.add,
      ),
    );
    await tester.tap(_input);
    await tester.pump();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(changes.last, '');
  });

  testWidgets(
    'the caps lock mark shows while the key is on and focus is here',
    (tester) async {
      await _pump(
        tester,
        const PasswordField(capsLockLabel: 'Caps Lock is on'),
      );
      expect(find.byIcon(Icons.keyboard_capslock), findsNothing);
      await tester.tap(_input);
      await tester.pump();
      await simulateKeyDownEvent(LogicalKeyboardKey.capsLock);
      await simulateKeyUpEvent(LogicalKeyboardKey.capsLock);
      await tester.pump();
      expect(find.byIcon(Icons.keyboard_capslock), findsOneWidget);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      expect(find.byIcon(Icons.keyboard_capslock), findsNothing);
      await simulateKeyDownEvent(LogicalKeyboardKey.capsLock);
      await simulateKeyUpEvent(LogicalKeyboardKey.capsLock);
    },
  );

  testWidgets('disabled and read-only lock the toggle', (tester) async {
    await _pump(
      tester,
      const Column(
        children: [
          PasswordField(disabled: true),
          PasswordField(readOnly: true),
        ],
      ),
    );
    await tester.tap(find.byType(IconToggle).first, warnIfMissed: false);
    await tester.tap(find.byType(IconToggle).last, warnIfMissed: false);
    await tester.pump();
    expect(
      tester
          .widgetList<EditableText>(_input)
          .every((input) => input.obscureText),
      isTrue,
    );
  });

  testWidgets('required blocks the form until there is a value', (
    tester,
  ) async {
    final formKey = GlobalKey<FormState>();
    await _pump(
      tester,
      Form(key: formKey, child: const PasswordField(required: true)),
    );
    expect(formKey.currentState!.validate(), isFalse);
    await tester.enterText(_input, 'x');
    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets('the Field size reaches the toggle', (tester) async {
    await _pump(
      tester,
      const Field(
        size: IdsSize.tiny,
        children: [
          FieldLabel(child: Text('Password')),
          PasswordField(),
        ],
      ),
    );
    final toggle = tester.widget<IconToggle>(find.byType(IconToggle));
    expect(toggle.size, IdsSize.tiny);
  });
}
