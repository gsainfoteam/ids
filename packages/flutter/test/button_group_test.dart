import 'package:flutter/material.dart' hide Divider, IconButton, TextField;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';

import 'test_theme.dart';

void _press() {}

Future<void> _pump(
  WidgetTester tester,
  ButtonGroup group, {
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Directionality(
        textDirection: direction,
        child: IdsProvider(
          theme: testTheme,
          mode: IdsMode.light,
          child: Material(child: Center(child: group)),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

ShapeDecoration _surface(WidgetTester tester, Key key) =>
    tester
            .widget<AnimatedContainer>(
              find.descendant(
                of: find.byKey(key),
                matching: find.byType(AnimatedContainer),
              ),
            )
            .decoration!
        as ShapeDecoration;

void main() {
  testWidgets('surface borders do not add to the control width', (
    tester,
  ) async {
    const item = Key('action');
    for (final size in IdsSize.values) {
      double? width;
      for (final variant in IdsVariant.values) {
        await _pump(
          tester,
          ButtonGroup(
            size: size,
            variant: variant,
            children: const [
              Button(key: item, onPressed: _press, child: Text('Save')),
              Button(onPressed: _press, child: Text('Delete')),
            ],
          ),
        );
        final buttonWidth = tester.getSize(find.byKey(item)).width;
        width ??= buttonWidth;
        expect(buttonWidth, width, reason: variant.name);
      }
    }
  });

  testWidgets('an explicit standard size does not stretch tiny siblings', (
    tester,
  ) async {
    const tiny = Key('tiny');
    const standard = Key('standard');
    await _pump(
      tester,
      const ButtonGroup(
        size: IdsSize.tiny,
        variant: IdsVariant.outline,
        children: [
          IconButton(
            key: tiny,
            semanticLabel: 'Decrease',
            icon: Icon(Icons.remove),
            onPressed: _press,
          ),
          Button(
            key: standard,
            size: IdsSize.standard,
            variant: IdsVariant.solid,
            onPressed: _press,
            child: Text('Fit'),
          ),
        ],
      ),
    );
    final tinyRect = tester.getRect(find.byKey(tiny));
    final standardRect = tester.getRect(find.byKey(standard));
    expect(tinyRect.size, const Size.square(32));
    expect(standardRect.height, 36);
    expect(tinyRect.top, standardRect.top);
  });

  testWidgets('a one-pixel separator sits flush against both controls', (
    tester,
  ) async {
    const first = Key('separator-first');
    const line = Key('separator-line');
    const last = Key('separator-last');
    await _pump(
      tester,
      ButtonGroup(
        variant: IdsVariant.solid,
        children: [
          const Button(key: first, onPressed: _press, child: Text('Save')),
          ButtonGroup.separator(key: line),
          const IconButton(
            key: last,
            semanticLabel: 'Options',
            icon: Icon(Icons.expand_more),
            onPressed: _press,
          ),
        ],
      ),
    );
    final firstRect = tester.getRect(find.byKey(first));
    final lineRect = tester.getRect(find.byKey(line));
    final lastRect = tester.getRect(find.byKey(last));
    expect(lineRect.width, 1);
    expect(lineRect.left, firstRect.right);
    expect(lastRect.left, lineRect.right);
  });

  testWidgets('labelled separators preserve text unless decorative', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    const line = Key('labelled-line');
    for (final decorated in [false, true]) {
      await _pump(
        tester,
        ButtonGroup(
          orientation: Axis.vertical,
          decorativeSeparator: decorated,
          children: [
            const Button(onPressed: _press, child: Text('Save')),
            ButtonGroup.separator(key: line, child: const Text('or')),
            const Button(onPressed: _press, child: Text('Delete')),
          ],
        ),
      );
      expect(find.text('or'), findsOneWidget);
      expect(find.semantics.byLabel('or'), decorated ? findsNothing : findsOne);
      final divider = tester.widget<Divider>(
        find.descendant(of: find.byKey(line), matching: find.byType(Divider)),
      );
      expect(divider.orientation, Axis.horizontal);
    }
    semantics.dispose();
  });

  testWidgets('inherits group size and variant with explicit overrides', (
    tester,
  ) async {
    const inherited = Key('inherited');
    const explicit = Key('explicit');
    await _pump(
      tester,
      const ButtonGroup(
        semanticLabel: 'Actions',
        size: IdsSize.tiny,
        variant: IdsVariant.outline,
        children: [
          ButtonGroup(
            children: [
              IconButton(
                key: inherited,
                icon: Icon(Icons.add),
                semanticLabel: 'Add',
                onPressed: _press,
              ),
            ],
          ),
          Button(
            key: explicit,
            size: IdsSize.standard,
            variant: IdsVariant.solid,
            onPressed: _press,
            child: Text('Save'),
          ),
        ],
      ),
    );
    expect(tester.getSize(find.byKey(inherited)).width, 32);
    expect((_surface(tester, inherited).shape as OutlinedBorder).side.width, 1);
    expect(
      (_surface(tester, explicit).shape as OutlinedBorder).side,
      BorderSide.none,
    );
  });

  testWidgets('attached groups square the inner corners in RTL', (
    tester,
  ) async {
    const first = Key('first');
    const last = Key('last');
    await _pump(
      tester,
      const ButtonGroup(
        semanticLabel: 'Actions',
        children: [
          Button(key: first, onPressed: _press, child: Text('First')),
          Button(key: last, onPressed: _press, child: Text('Last')),
        ],
      ),
      direction: TextDirection.rtl,
    );
    final shape = _surface(tester, first).shape as RoundedRectangleBorder;
    final radius = shape.borderRadius.resolve(TextDirection.rtl);
    expect(radius.topLeft.x, 0);
    expect(radius.topRight.x, greaterThan(0));
    expect(
      tester.getRect(find.byKey(first)).left,
      tester.getRect(find.byKey(last)).right,
    );
  });
  testWidgets('attached outline controls meet without a gap', (tester) async {
    const first = Key('first');
    const last = Key('last');
    await _pump(
      tester,
      const ButtonGroup(
        variant: IdsVariant.outline,
        semanticLabel: 'Actions',
        children: [
          Button(key: first, onPressed: _press, child: Text('First')),
          Button(key: last, onPressed: _press, child: Text('Last')),
        ],
      ),
    );
    expect(
      tester.getRect(find.byKey(last)).left,
      tester.getRect(find.byKey(first)).right,
    );
  });
  testWidgets('a layout keeps its gaps, corners, shadows and Tab order', (
    tester,
  ) async {
    final first = FocusNode();
    final last = FocusNode();
    addTearDown(first.dispose);
    addTearDown(last.dispose);
    await _pump(
      tester,
      ButtonGroup(
        size: IdsSize.tiny,
        variant: IdsVariant.outline,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Button(
                focusNode: first,
                onPressed: _press,
                child: const Text('First'),
              ),
              Button(
                focusNode: last,
                onPressed: _press,
                child: const Text('Last'),
              ),
            ],
          ),
        ],
      ),
    );
    final surfaces = find.byType(AnimatedContainer);
    final firstBounds = tester.getRect(surfaces.first);
    final lastBounds = tester.getRect(surfaces.last);
    expect(lastBounds.left - firstBounds.right, 8);
    expect(firstBounds.height, 32);
    for (final widget in tester.widgetList<AnimatedContainer>(surfaces)) {
      final decoration = widget.decoration! as ShapeDecoration;
      final shape = decoration.shape as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(10));
      expect(decoration.shadows, isNotEmpty);
    }
    first.requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(last.hasPrimaryFocus, isTrue);
  });

  testWidgets('clear controls keep their own style inside scaled groups', (
    tester,
  ) async {
    await _pump(
      tester,
      ButtonGroup(
        variant: IdsVariant.solid,
        children: const [
          SizedBox(
            width: 180,
            child: TextField(clearable: true, defaultValue: 'Example'),
          ),
          Button(onPressed: _press, child: Text('Go')),
        ],
      ),
      textScale: 1.5,
    );
    final clear = find.byType(IconButton);
    expect(tester.widget<IconButton>(clear).variant, IdsVariant.ghost);
    final surface = tester.widget<AnimatedContainer>(
      find.descendant(of: clear, matching: find.byType(AnimatedContainer)),
    );
    final shape =
        (surface.decoration! as ShapeDecoration).shape
            as RoundedRectangleBorder;
    final corners = shape.borderRadius.resolve(TextDirection.ltr);
    expect(corners.topLeft.x, 10);
    expect(corners.topRight.x, 10);
    final fieldSurface = find
        .descendant(
          of: find.byType(TextField),
          matching: find.byType(AnimatedContainer),
        )
        .first;
    final button = find.byType(Button);
    expect(tester.getSize(fieldSurface).height, tester.getSize(button).height);
  });

  testWidgets('an input surface and its adjacent button have equal height', (
    tester,
  ) async {
    await _pump(
      tester,
      const ButtonGroup(
        semanticLabel: 'Address',
        children: [
          SizedBox(
            width: 256,
            child: TextField(
              placeholder: 'example.com',
              leading: Text('https://'),
            ),
          ),
          Button(onPressed: _press, child: Text('Go')),
        ],
      ),
    );
    final surfaces = find.byType(AnimatedContainer);
    expect(
      tester.getSize(surfaces.first).height,
      tester.getSize(surfaces.last).height,
    );
  });
}
