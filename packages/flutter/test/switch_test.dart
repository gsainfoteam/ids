import 'dart:ui' show Tristate;

import 'package:flutter/material.dart' hide Switch;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';

import 'test_theme.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  IdsMode mode = IdsMode.light,
  TextDirection direction = TextDirection.ltr,
}) => tester.pumpWidget(
  MaterialApp(
    home: Directionality(
      textDirection: direction,
      child: IdsProvider(
        theme: testTheme,
        mode: mode,
        child: Material(child: Center(child: child)),
      ),
    ),
  ),
);

Finder get _track => find.byType(AnimatedContainer).first;

ShapeDecoration _decoration(WidgetTester tester) =>
    tester.widget<AnimatedContainer>(_track).decoration! as ShapeDecoration;

void main() {
  testWidgets('tap toggles and reports the next value', (tester) async {
    final changes = <bool>[];
    await _pump(tester, Switch(onCheckedChange: changes.add));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(changes, [true, false]);
  });

  testWidgets('space toggles from the keyboard, enter does not', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    final changes = <bool>[];
    await _pump(tester, Switch(focusNode: focus, onCheckedChange: changes.add));
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(changes, isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(changes, [true]);
  });

  testWidgets('controlled value does not move until the parent changes it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, const Switch(checked: false));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    final node = find.semantics
        .byPredicate(
          (node) =>
              node.getSemanticsData().flagsCollection.isToggled !=
              Tristate.none,
        )
        .evaluate()
        .single;
    expect(node.getSemanticsData().flagsCollection.isToggled, Tristate.isFalse);
    semantics.dispose();
  });

  testWidgets('disabled and read-only ignore input', (tester) async {
    final changes = <bool>[];
    await _pump(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Switch(disabled: true, onCheckedChange: changes.add),
          Switch(readOnly: true, onCheckedChange: changes.add),
        ],
      ),
    );
    await tester.tap(find.byType(Switch).first);
    await tester.tap(find.byType(Switch).last);
    await tester.pumpAndSettle();
    expect(changes, isEmpty);
  });

  testWidgets('track and thumb follow the size', (tester) async {
    for (final (size, track, thumb) in [
      (IdsSize.standard, const Size(36, 20), 16.0),
      (IdsSize.tiny, const Size(28, 16), 12.0),
    ]) {
      await _pump(tester, Switch(size: size));
      await tester.pumpAndSettle();
      expect(tester.getSize(_track), track);
      final dot = find.descendant(
        of: find.byType(Switch),
        matching: find.byType(SwitchThumb),
      );
      expect(tester.getSize(dot), Size.square(thumb));
    }
  });

  testWidgets('checked uses the primary fill, off uses the neutral line', (
    tester,
  ) async {
    await _pump(tester, const Switch(defaultChecked: false));
    final colors = IdsProvider.of(tester.element(_track)).colors;
    expect(_decoration(tester).color, colors.borderNeutral);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(_decoration(tester).color, colors.bgPrimarySolid);
  });

  testWidgets('invalid switches in the danger scheme', (tester) async {
    await _pump(tester, const Switch(defaultChecked: true, invalid: true));
    final colors = IdsProvider.of(tester.element(_track)).colors;
    expect(_decoration(tester).color, colors.bgDangerSolid);
  });

  testWidgets('the thumb sits at the logical end when checked', (tester) async {
    for (final direction in TextDirection.values) {
      await _pump(tester, const Switch(checked: true), direction: direction);
      final track = tester.getRect(_track);
      final thumb = tester.getRect(find.byType(SwitchThumb));
      if (direction == TextDirection.ltr) {
        expect(thumb.right, closeTo(track.right - 2, .5));
      } else {
        expect(thumb.left, closeTo(track.left + 2, .5));
      }
    }
  });

  testWidgets('required blocks the form until it is on', (tester) async {
    final formKey = GlobalKey<FormState>();
    await _pump(
      tester,
      Form(key: formKey, child: const Switch(required: true)),
    );
    expect(formKey.currentState!.validate(), isFalse);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets('the Field label names the switch', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      const Field(
        children: [
          FieldLabel(child: Text('Notifications')),
          Switch(),
        ],
      ),
    );
    final named = find.semantics
        .byLabel('Notifications')
        .evaluate()
        .where(
          (node) =>
              node.getSemanticsData().flagsCollection.isToggled !=
              Tristate.none,
        );
    expect(named, hasLength(1));
    semantics.dispose();
  });

  testWidgets('a custom thumb shows an icon', (tester) async {
    await _pump(
      tester,
      const Switch(child: SwitchThumb(child: Icon(IconData(0xe156)))),
    );
    expect(find.byType(Icon), findsOneWidget);
  });
}
