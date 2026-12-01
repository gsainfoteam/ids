import 'dart:ui' show PointerDeviceKind, Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';
import 'package:ids_flutter/src/color/palette_scales.dart';

import 'test_theme.dart';

Future<void> _pump(WidgetTester tester, Widget toggle) => tester.pumpWidget(
  MaterialApp(
    home: IdsProvider(
      theme: testTheme,
      child: Material(child: Center(child: toggle)),
    ),
  ),
);

Tristate _pressed() => find.semantics
    .byLabel('Bold')
    .evaluate()
    .single
    .getSemanticsData()
    .flagsCollection
    .isToggled;

void main() {
  testWidgets('selected solid and soft toggles respond to hover and press', (
    tester,
  ) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    for (final variant in [IdsVariant.solid, IdsVariant.soft]) {
      await _pump(
        tester,
        Toggle(variant: variant, pressed: true, child: const Text('Bold')),
      );

      final surface = find.byType(AnimatedContainer);
      final colors = IdsProvider.of(tester.element(surface)).colors;
      final solid = variant == IdsVariant.solid;
      final base = solid ? colors.bgPrimarySolid : colors.bgPrimarySoft;
      final layer = solid ? IdsStateLayer.fillColor : colors.bgPrimarySolid;
      Color? fill() =>
          (tester.widget<AnimatedContainer>(surface).decoration!
                  as ShapeDecoration)
              .color;
      final center = tester.getCenter(surface);
      await mouse.moveTo(center);
      await tester.pumpAndSettle();
      expect(
        fill(),
        withStateLayer(
          base,
          layer,
          solid ? IdsStateOpacity.fillHover : IdsStateOpacity.tintHover,
        ),
      );

      await mouse.down(center);
      await tester.pumpAndSettle();
      expect(
        fill(),
        withStateLayer(
          base,
          layer,
          solid ? IdsStateOpacity.fillPress : IdsStateOpacity.tintPress,
        ),
      );
      await mouse.up();
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a surface style receives the current pressed state', (
    tester,
  ) async {
    await _pump(
      tester,
      Toggle(
        style: (state, base) => state.pressed
            ? ShapeDecoration(
                color: Colors.green,
                shape: base.shape,
                shadows: base.shadows,
              )
            : base,
        child: const Text('Bold'),
      ),
    );
    Color? fill() =>
        (tester
                    .widget<AnimatedContainer>(find.byType(AnimatedContainer))
                    .decoration!
                as ShapeDecoration)
            .color;
    expect(fill(), Colors.transparent);
    await tester.tap(find.text('Bold'));
    await tester.pumpAndSettle();
    expect(fill(), Colors.green);
  });

  testWidgets('outline toggle keeps a transparent fill with its shadow', (
    tester,
  ) async {
    await _pump(tester, const Toggle(child: Text('Bold')));
    final widget = tester.widget<AnimatedContainer>(
      find.byType(AnimatedContainer),
    );
    final decoration = widget.decoration! as ShapeDecoration;
    expect(decoration.color, Colors.transparent);
    expect(decoration.shadows, isNotEmpty);
  });

  testWidgets('selected status ghost keeps its text role over a tinted layer', (
    tester,
  ) async {
    await _pump(
      tester,
      const Toggle(
        pressed: true,
        variant: IdsVariant.ghost,
        colorScheme: IdsColorScheme.danger,
        child: Text('Bold'),
      ),
    );
    final surface = find.byType(AnimatedContainer);
    final label = tester.element(find.text('Bold'));
    final colors = IdsProvider.of(label).colors;
    final decoration =
        tester.widget<AnimatedContainer>(surface).decoration!
            as ShapeDecoration;
    expect(
      decoration.color,
      colors.bgDangerSolid.withValues(alpha: IdsStateOpacity.tintPress),
    );
    expect(DefaultTextStyle.of(label).style.color, colors.textDanger);
  });

  testWidgets('glossy toggle animates between a solid color and a gradient', (
    tester,
  ) async {
    await _pump(
      tester,
      const Toggle(variant: IdsVariant.glossy, child: Text('Bold')),
    );
    await tester.tap(find.text('Bold'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    final widget = tester.widget<AnimatedContainer>(
      find.byType(AnimatedContainer),
    );
    expect((widget.decoration! as ShapeDecoration).gradient, isNotNull);
  });

  testWidgets(
    'reports a pressed state through pointer and keyboard activation',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final changes = <bool>[];
      await _pump(
        tester,
        Toggle(
          semanticLabel: 'Bold',
          focusNode: focus,
          onPressedChange: changes.add,
          child: const Text('Bold'),
        ),
      );
      expect(_pressed(), Tristate.isFalse);
      await tester.tap(find.byType(Toggle));
      await tester.pumpAndSettle();
      expect(_pressed(), Tristate.isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(_pressed(), Tristate.isFalse);
      expect(changes, [true, false]);
      semantics.dispose();
    },
  );

  testWidgets('controlled and disabled toggles retain the supplied state', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final changes = <bool>[];
    await _pump(
      tester,
      Toggle(
        pressed: true,
        semanticLabel: 'Bold',
        onPressedChange: changes.add,
        child: const Text('Bold'),
      ),
    );
    await tester.tap(find.byType(Toggle));
    await tester.pumpAndSettle();
    expect(_pressed(), Tristate.isTrue);
    expect(changes, [false]);
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await _pump(
      tester,
      Toggle(
        pressed: false,
        disabled: true,
        focusableWhenDisabled: true,
        focusNode: focus,
        semanticLabel: 'Bold',
        onPressedChange: changes.add,
        child: const Text('Bold'),
      ),
    );
    focus.requestFocus();
    await tester.pumpAndSettle();
    expect(focus.hasPrimaryFocus, isTrue);
    await tester.tap(find.byType(Toggle));
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_pressed(), Tristate.isFalse);
    expect(changes, [false]);
    semantics.dispose();
  });

  testWidgets(
    'controlled state stays fixed after pointer and keyboard activation',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final events = <String>[];
      await _pump(
        tester,
        Toggle(
          semanticLabel: 'Bold',
          pressed: false,
          onPressed: () => events.add('pressed'),
          onPressedChange: (next) => events.add('change:$next'),
          child: const Text('Bold'),
        ),
      );
      await tester.tap(find.byType(Toggle));
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(_pressed(), Tristate.isFalse);
      expect(events, ['pressed', 'change:true', 'pressed', 'change:true']);
      semantics.dispose();
    },
  );
}
