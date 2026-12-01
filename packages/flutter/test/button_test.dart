import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart' hide IconButton;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';
import 'package:ids_flutter/src/color/palette_scales.dart';

import 'test_theme.dart';

Future<void> pumpButton(
  WidgetTester tester,
  Widget button, {
  IdsMode mode = IdsMode.light,
}) => tester.pumpWidget(
  MaterialApp(
    home: IdsProvider(
      theme: testTheme,
      mode: mode,
      child: Center(child: button),
    ),
  ),
);

void press() {}

void main() {
  testWidgets('transparent buttons fade through hover and press', (
    tester,
  ) async {
    await pumpButton(
      tester,
      const Button(
        variant: IdsVariant.transparent,
        onPressed: press,
        child: Text('Save'),
      ),
    );
    final surface = find.byType(AnimatedContainer);
    final center = tester.getCenter(surface);
    final fade = find
        .ancestor(of: surface, matching: find.byType(FadeTransition))
        .first;
    double opacity() => tester.widget<FadeTransition>(fade).opacity.value;

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(center);
    await tester.pump();
    await tester.pump(IdsMotion.fast ~/ 2);
    expect(opacity(), inExclusiveRange(.7, 1.0));
    await tester.pumpAndSettle();
    expect(opacity(), .7);

    await mouse.down(center);
    await tester.pump();
    await tester.pump(IdsMotion.fast ~/ 2);
    expect(opacity(), inExclusiveRange(.4, .7));
    await tester.pumpAndSettle();
    expect(opacity(), .4);
    await mouse.up();
  });

  testWidgets('neutral fills use the theme roles and matching state layers', (
    tester,
  ) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    for (final mode in [IdsMode.light, IdsMode.dark]) {
      for (final variant in [IdsVariant.solid, IdsVariant.soft]) {
        await pumpButton(
          tester,
          Button(
            variant: variant,
            colorScheme: IdsColorScheme.neutral,
            onPressed: press,
            child: const Text('Save'),
          ),
          mode: mode,
        );
        await tester.pumpAndSettle();
        final surface = find.byType(AnimatedContainer);
        final colors = IdsProvider.of(tester.element(surface)).colors;
        final solid = variant == IdsVariant.solid;
        final base = solid ? colors.bgNeutralSolid : colors.bgNeutralSoft;
        final ink = solid
            ? colors.textOnNeutralSolid
            : colors.textOnNeutralSoft;
        final layer = solid ? IdsStateLayer.fillColor : ink;
        Color? fill() =>
            (tester.widget<AnimatedContainer>(surface).decoration!
                    as ShapeDecoration)
                .color;
        expect(fill(), base);
        expect(
          DefaultTextStyle.of(tester.element(find.text('Save'))).style.color,
          ink,
        );

        final center = tester.getCenter(surface);
        await mouse.moveTo(center);
        await tester.pumpAndSettle();
        expect(
          fill(),
          withStateLayer(
            base,
            layer,
            solid ? IdsStateOpacity.fillHover : IdsStateOpacity.hover,
          ),
        );
        await mouse.down(center);
        await tester.pumpAndSettle();
        expect(
          fill(),
          withStateLayer(
            base,
            layer,
            solid ? IdsStateOpacity.fillPress : IdsStateOpacity.press,
          ),
        );
        await mouse.up();
        await mouse.moveTo(Offset.zero);
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('icon button keeps square sizing and exposes one named action', (
    tester,
  ) async {
    var presses = 0;
    for (final (size, side, glyph) in [
      (IdsSize.standard, 36.0, 16.0),
      (IdsSize.tiny, 32.0, 14.0),
    ]) {
      await pumpButton(
        tester,
        IconButton(
          size: size,
          icon: const Icon(Icons.add, semanticLabel: 'Glyph'),
          semanticLabel: 'Add item',
          onPressed: () => presses++,
        ),
      );
      await tester.pumpAndSettle();
      final button = find.byType(IconButton);
      expect(tester.getSize(button), Size.square(side));
      expect(tester.getSize(find.byIcon(Icons.add)), Size.square(glyph));
      final semantics = tester.getSemantics(button).getSemanticsData();
      expect(semantics.label, 'Add item');
      expect(semantics.hasAction(SemanticsAction.tap), isTrue);
      await tester.tap(button);
    }
    expect(presses, 2);
  });

  testWidgets('sizes the label, icon and padding from the selected size', (
    tester,
  ) async {
    for (final (size, height, iconSize, start, end, gap, fontSize) in [
      (IdsSize.standard, 36.0, 16.0, 12.0, 16.0, 8.0, 14.0),
      (IdsSize.tiny, 32.0, 14.0, 10.0, 12.0, 6.0, 12.0),
    ]) {
      await pumpButton(
        tester,
        Button(
          onPressed: press,
          size: size,
          leading: const Icon(Icons.add),
          child: const Text('Add'),
        ),
      );
      await tester.pumpAndSettle();

      final button = tester.getRect(find.byType(Button));
      final labelFinder = find.text('Add');
      final label = tester.getRect(labelFinder);
      final icon = tester.getRect(find.byIcon(Icons.add));
      expect(button.height, height);
      expect(icon.size, Size.square(iconSize));
      expect(icon.left - button.left, start);
      expect(label.left - icon.right, gap);
      expect(button.right - label.right, end);
      final style = DefaultTextStyle.of(tester.element(labelFinder)).style;
      expect(style.fontSize, fontSize);
      expect(style.leadingDistribution, TextLeadingDistribution.even);
    }
  });

  testWidgets('fills a bounded width and responds to taps near the edge', (
    tester,
  ) async {
    var presses = 0;
    await pumpButton(
      tester,
      SizedBox(
        width: 280,
        child: SizedBox(
          width: double.infinity,
          child: Button(onPressed: () => presses++, child: const Text('Save')),
        ),
      ),
    );

    final button = tester.getRect(find.byType(Button));
    expect(button.size, const Size(280, 36));
    expect(tester.getCenter(find.text('Save')), button.center);
    await tester.tapAt(button.centerRight.translate(-8, 0));
    expect(presses, 1);
  });

  testWidgets('uses the generated status colors for solid and outline states', (
    tester,
  ) async {
    final surface = find.descendant(
      of: find.byType(Button),
      matching: find.byType(AnimatedContainer),
    );
    ShapeDecoration decoration() =>
        tester.widget<AnimatedContainer>(surface).decoration!
            as ShapeDecoration;
    Color? background() =>
        decoration().color ?? decoration().gradient?.colors.last;
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    await pumpButton(
      tester,
      const Button(
        onPressed: press,
        colorScheme: IdsColorScheme.danger,
        child: Text('Delete'),
      ),
    );
    final lightColors = IdsProvider.of(tester.element(surface)).colors;
    final rest = background();
    expect(rest, lightColors.bgDangerSolid);
    final center = tester.getCenter(find.byType(Button));
    await mouse.moveTo(center);
    await tester.pumpAndSettle();
    expect(
      background(),
      withStateLayer(
        lightColors.bgDangerSolid,
        IdsStateLayer.fillColor,
        IdsStateOpacity.fillHover,
      ),
    );
    await mouse.down(center);
    await tester.pump(kPressTimeout);
    expect(
      background(),
      withStateLayer(
        lightColors.bgDangerSolid,
        IdsStateLayer.fillColor,
        IdsStateOpacity.fillPress,
      ),
    );
    await mouse.up();
    await mouse.moveTo(Offset.zero);

    await pumpButton(
      tester,
      const Button(
        onPressed: press,
        variant: IdsVariant.outline,
        colorScheme: IdsColorScheme.danger,
        child: Text('Delete'),
      ),
      mode: IdsMode.dark,
    );
    await tester.pumpAndSettle();
    final darkTheme = IdsProvider.of(tester.element(surface));
    final darkColors = darkTheme.colors;
    expect(background(), darkTheme.componentColors.bgControlOutline);
    expect(
      (decoration().shape as RoundedRectangleBorder).side.color,
      darkTheme.componentColors.borderControlOutline,
    );
    expect(
      DefaultTextStyle.of(tester.element(find.text('Delete'))).style.color,
      darkColors.textDanger,
    );
    await pumpButton(
      tester,
      const Button(
        onPressed: press,
        variant: IdsVariant.glossy,
        child: Text('Delete'),
      ),
      mode: IdsMode.dark,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 75));
    await tester.pumpAndSettle();
    expect(background(), darkColors.bgPrimarySolid);
  });

  testWidgets(
    'keeps keyboard focus while saving and prevents repeat activation',
    (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      var presses = 0;
      var saving = false;
      late StateSetter update;
      await pumpButton(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return Button(
              onPressed: () => setState(() {
                presses++;
                saving = true;
              }),
              focusNode: focus,
              disabled: saving,
              busy: saving,
              focusableWhenDisabled: true,
              leading: saving ? const Spinner(decorative: true) : null,
              child: Text(saving ? 'Saving' : 'Save'),
            );
          },
        ),
      );
      final button = find.byType(Button);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focus.hasPrimaryFocus, isTrue);
      expect(
        tester
            .getSemantics(button)
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isTrue,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(presses, 1);
      expect(focus.hasPrimaryFocus, isTrue);
      expect(find.byType(Spinner), findsOneWidget);
      final data = tester.getSemantics(button).getSemanticsData();
      expect(data.label, 'Saving');
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.flagsCollection.isEnabled, Tristate.isFalse);
      expect(data.flagsCollection.isLiveRegion, isTrue);
      expect(data.hasAction(SemanticsAction.tap), isFalse);

      await tester.tap(button);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(presses, 1);
      update(() => saving = false);
      await tester.pumpAndSettle();
      expect(focus.hasPrimaryFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(presses, 2);
    },
  );

  testWidgets(
    'builder reflects keyboard focus and disabled buttons are skipped by Tab',
    (tester) async {
      final disabledFocus = FocusNode();
      addTearDown(disabledFocus.dispose);
      final states = <InteractiveState>[];
      await pumpButton(
        tester,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Button(focusNode: disabledFocus, child: const Text('Disabled')),
            Button.builder(
              key: const Key('focusable'),
              onPressed: press,
              variant: IdsVariant.outline,
              colorScheme: IdsColorScheme.secondary,
              onInteractionChange: states.add,
              builder: (_, state) =>
                  Text(state.focusVisible ? 'Focused' : 'Ready'),
            ),
          ],
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(disabledFocus.hasFocus, isFalse);
      expect(find.text('Focused'), findsOneWidget);
      expect(states.last.focusVisible, isTrue);
      final surface = find.descendant(
        of: find.byKey(const Key('focusable')),
        matching: find.byType(AnimatedContainer),
      );
      final colors = IdsProvider.of(tester.element(surface)).colors;
      final decoration =
          tester.widget<AnimatedContainer>(surface).decoration!
              as ShapeDecoration;
      expect(
        (decoration.shape as OutlinedBorder).side.color,
        colors.borderSecondaryStrong,
      );
    },
  );
}
