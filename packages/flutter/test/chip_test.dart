import 'package:flutter/material.dart' hide Chip, IconButton;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';

import 'test_theme.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  IdsMode mode = IdsMode.light,
}) => tester.pumpWidget(
  MaterialApp(
    home: IdsProvider(
      theme: testTheme,
      mode: mode,
      locale: IdsLocale.en,
      child: Material(child: Center(child: child)),
    ),
  ),
);

ShapeDecoration _surface(WidgetTester tester) =>
    tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).decoration!
        as ShapeDecoration;

IdsColors _colors(WidgetTester tester) =>
    IdsProvider.of(tester.element(find.byType(Chip))).colors;

void main() {
  testWidgets('soft neutral is the default', (tester) async {
    await _pump(tester, const Chip(children: [Text('Design')]));
    expect(_surface(tester).color, _colors(tester).bgNeutralSoft);
    expect(find.text('Design'), findsOneWidget);
  });

  testWidgets('variants and schemes pick their fill', (tester) async {
    await _pump(
      tester,
      const Chip(
        variant: IdsVariant.solid,
        colorScheme: IdsColorScheme.success,
        children: [Text('Done')],
      ),
    );
    expect(_surface(tester).color, _colors(tester).bgSuccessSolid);
    await _pump(
      tester,
      const Chip(
        variant: IdsVariant.outline,
        colorScheme: IdsColorScheme.danger,
        children: [Text('Late')],
      ),
    );
    expect(_surface(tester).color!.a, 0);
    expect(
      (_surface(tester).shape as OutlinedBorder).side.color,
      _colors(tester).borderNeutral,
    );
    expect(
      DefaultTextStyle.of(tester.element(find.text('Late'))).style.color,
      _colors(tester).textDanger,
    );
  });

  testWidgets('heights follow the size', (tester) async {
    await _pump(tester, const Chip(children: [Text('A')]));
    expect(tester.getSize(find.byType(Chip)).height, 22);
    await _pump(tester, const Chip(size: IdsSize.tiny, children: [Text('A')]));
    expect(tester.getSize(find.byType(Chip)).height, 18);
  });

  testWidgets('a chip without content is a dot', (tester) async {
    await _pump(tester, const Chip(children: []));
    expect(tester.getSize(find.byType(Chip)), const Size.square(10));
    await _pump(tester, const Chip(size: IdsSize.tiny, children: []));
    expect(tester.getSize(find.byType(Chip)), const Size.square(8));
  });

  testWidgets('a named dot is an image for assistive technology', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      const Chip(
        colorScheme: IdsColorScheme.success,
        semanticLabel: 'Online',
        children: [],
      ),
    );
    expect(find.semantics.byLabel('Online'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('pressing toggles an uncontrolled selectable chip', (
    tester,
  ) async {
    final changes = <bool>[];
    await _pump(
      tester,
      Chip(
        defaultSelected: false,
        onSelectedChange: changes.add,
        children: const [Text('Tag')],
      ),
    );
    await tester.tap(find.byType(Chip));
    await tester.pumpAndSettle();
    expect(changes, [true]);
    expect(_surface(tester).color, _colors(tester).bgNeutralSolid);
    await tester.tap(find.byType(Chip));
    await tester.pumpAndSettle();
    expect(changes, [true, false]);
  });

  testWidgets('a controlled selected only follows the parent', (tester) async {
    final changes = <bool>[];
    await _pump(
      tester,
      Chip(
        selected: false,
        onSelectedChange: changes.add,
        children: const [Text('Tag')],
      ),
    );
    await tester.tap(find.byType(Chip));
    await tester.pumpAndSettle();
    expect(changes, [true]);
    expect(_surface(tester).color, _colors(tester).bgNeutralSoft);
  });

  testWidgets('Enter and Space press an interactive chip', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    var presses = 0;
    await _pump(
      tester,
      Chip(
        focusNode: focus,
        onPressed: () => presses++,
        children: const [Text('Tag')],
      ),
    );
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(presses, 2);
  });

  testWidgets('a static chip is not focusable or pressable', (tester) async {
    await _pump(tester, const Chip(children: [Text('Tag')]));
    final semantics = tester.ensureSemantics();
    expect(find.semantics.byLabel('Tag'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(Chip)).flagsCollection.isButton,
      isFalse,
    );
    semantics.dispose();
  });

  testWidgets('the close button of a static chip removes it', (tester) async {
    final semantics = tester.ensureSemantics();
    var removed = 0;
    await _pump(
      tester,
      Chip(onRemove: () => removed++, children: const [Text('Tag')]),
    );
    final messages = IdsProvider.of(tester.element(find.byType(Chip))).messages;
    expect(find.semantics.byLabel(messages.commonRemove), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(removed, 1);
    semantics.dispose();
  });

  testWidgets('the close button names the chip when it has a label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      Chip(
        onRemove: () {},
        semanticLabel: 'Design',
        children: const [Text('Design')],
      ),
    );
    final messages = IdsProvider.of(tester.element(find.byType(Chip))).messages;
    expect(
      find.semantics.byLabel(messages.commonRemoveItem(label: 'Design')),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('an interactive chip removes with its glyph or Backspace', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    var removed = 0;
    var presses = 0;
    await _pump(
      tester,
      Chip(
        focusNode: focus,
        onPressed: () => presses++,
        onRemove: () => removed++,
        children: const [Text('Tag')],
      ),
    );
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(removed, 1);
    expect(presses, 0);
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    expect(removed, 3);
  });

  testWidgets('disabled blocks pressing and removing', (tester) async {
    var pressed = 0;
    var removed = 0;
    await _pump(
      tester,
      Chip(
        disabled: true,
        onPressed: () => pressed++,
        onRemove: () => removed++,
        children: const [Text('Tag')],
      ),
    );
    await tester.tap(find.byType(Chip), warnIfMissed: false);
    await tester.tap(find.byIcon(Icons.close), warnIfMissed: false);
    expect(pressed, 0);
    expect(removed, 0);
  });

  testWidgets('icon and label parts keep their order', (tester) async {
    await _pump(
      tester,
      const Chip(
        children: [
          ChipIcon(child: Icon(Icons.star)),
          ChipLabel(child: Text('Starred')),
        ],
      ),
    );
    expect(
      tester.getTopLeft(find.byIcon(Icons.star)).dx,
      lessThan(tester.getTopLeft(find.text('Starred')).dx),
    );
  });

  testWidgets('a long label is cut with an ellipsis', (tester) async {
    await _pump(
      tester,
      SizedBox(
        width: 80,
        child: Chip(
          children: [Text('A label that is much longer than the chip')],
        ),
      ),
    );
    final text = tester.widget<Text>(find.byType(Text));
    expect(
      DefaultTextStyle.of(tester.element(find.byType(Text))).overflow,
      TextOverflow.ellipsis,
    );
    expect(text.data, isNotEmpty);
  });
}
