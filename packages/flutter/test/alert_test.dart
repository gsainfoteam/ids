import 'package:flutter/material.dart' hide IconButton;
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
      child: Material(
        child: Center(child: SizedBox(width: 360, child: child)),
      ),
    ),
  ),
);

ShapeDecoration _surface(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find
                  .descendant(
                    of: find.byType(Alert),
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            )
            .decoration
        as ShapeDecoration;

void main() {
  testWidgets('info soft is the default and draws the status icon', (
    tester,
  ) async {
    await _pump(
      tester,
      const Alert(
        children: [
          AlertTitle(child: Text('Heads up')),
          AlertDescription(child: Text('Something changed.')),
        ],
      ),
    );
    final colors = IdsProvider.of(tester.element(find.byType(Alert))).colors;
    expect(_surface(tester).color, colors.bgInfoSoft);
    expect(find.byIcon(Icons.info_outline), findsOneWidget);
    expect(find.text('Heads up'), findsOneWidget);
  });

  testWidgets('every scheme has its own glyph and neutral has none', (
    tester,
  ) async {
    for (final (scheme, icon) in [
      (IdsColorScheme.success, Icons.check_circle_outline),
      (IdsColorScheme.warning, Icons.warning_amber_outlined),
      (IdsColorScheme.danger, Icons.cancel_outlined),
      (IdsColorScheme.primary, Icons.info_outline),
    ]) {
      await _pump(
        tester,
        Alert(
          colorScheme: scheme,
          children: const [AlertTitle(child: Text('T'))],
        ),
      );
      expect(find.byIcon(icon), findsOneWidget, reason: scheme.name);
    }
    await _pump(
      tester,
      const Alert(
        colorScheme: IdsColorScheme.neutral,
        children: [AlertTitle(child: Text('T'))],
      ),
    );
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('an AlertIcon with hidden removes the icon', (tester) async {
    await _pump(
      tester,
      const Alert(
        children: [
          AlertIcon(hidden: true),
          AlertTitle(child: Text('T')),
        ],
      ),
    );
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('a custom AlertIcon child replaces the glyph', (tester) async {
    await _pump(
      tester,
      const Alert(
        children: [
          AlertIcon(child: Icon(Icons.star)),
          AlertTitle(child: Text('T')),
        ],
      ),
    );
    expect(find.byIcon(Icons.star), findsOneWidget);
    expect(find.byIcon(Icons.info_outline), findsNothing);
  });

  testWidgets('variants pick their own surface', (tester) async {
    for (final (variant, check) in <(IdsVariant, Color Function(IdsColors))>[
      (IdsVariant.solid, (colors) => colors.bgDangerSolid),
      (IdsVariant.soft, (colors) => colors.bgDangerSoft),
      (IdsVariant.outline, (colors) => colors.bgSurface),
    ]) {
      await _pump(
        tester,
        Alert(
          colorScheme: IdsColorScheme.danger,
          variant: variant,
          children: const [AlertTitle(child: Text('T'))],
        ),
      );
      final colors = IdsProvider.of(tester.element(find.byType(Alert))).colors;
      expect(_surface(tester).color, check(colors), reason: variant.name);
    }
    await _pump(
      tester,
      const Alert(
        variant: IdsVariant.ghost,
        children: [AlertTitle(child: Text('T'))],
      ),
    );
    expect(_surface(tester).color!.a, 0);
  });

  testWidgets('the outline variant draws a neutral line', (tester) async {
    await _pump(
      tester,
      const Alert(
        variant: IdsVariant.outline,
        children: [AlertTitle(child: Text('T'))],
      ),
    );
    final colors = IdsProvider.of(tester.element(find.byType(Alert))).colors;
    final lines = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(Alert),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => box.decoration)
        .whereType<ShapeDecoration>()
        .map((decoration) => decoration.shape)
        .whereType<OutlinedBorder>()
        .map((shape) => shape.side.color);
    expect(lines, contains(colors.borderNeutral));
  });

  testWidgets('the title takes the scheme color on outline and ghost', (
    tester,
  ) async {
    await _pump(
      tester,
      const Alert(
        colorScheme: IdsColorScheme.danger,
        variant: IdsVariant.outline,
        children: [
          AlertTitle(child: Text('Title')),
          AlertDescription(child: Text('Body')),
        ],
      ),
    );
    final colors = IdsProvider.of(tester.element(find.byType(Alert))).colors;
    expect(
      DefaultTextStyle.of(tester.element(find.text('Title'))).style.color,
      colors.textDanger,
    );
    expect(
      DefaultTextStyle.of(tester.element(find.text('Body'))).style.color,
      colors.textNeutral,
    );
  });

  testWidgets('the close button closes an uncontrolled alert with a fade', (
    tester,
  ) async {
    final changes = <bool>[];
    await _pump(
      tester,
      Alert(
        onOpenChange: changes.add,
        children: const [
          AlertTitle(child: Text('T')),
          AlertClose(),
        ],
      ),
    );
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(changes, [false]);
    expect(find.byType(Alert), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('T'), findsNothing);
  });

  testWidgets('a controlled alert stays until the parent closes it', (
    tester,
  ) async {
    final changes = <bool>[];
    await _pump(
      tester,
      Alert(
        open: true,
        onOpenChange: changes.add,
        children: const [
          AlertTitle(child: Text('T')),
          AlertClose(),
        ],
      ),
    );
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(changes, [false]);
    expect(find.text('T'), findsOneWidget);
    await _pump(
      tester,
      Alert(
        open: false,
        children: const [
          AlertTitle(child: Text('T')),
          AlertClose(),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('T'), findsNothing);
    await _pump(
      tester,
      Alert(
        open: true,
        children: const [
          AlertTitle(child: Text('T')),
          AlertClose(),
        ],
      ),
    );
    expect(find.text('T'), findsOneWidget);
  });

  testWidgets('defaultOpen false starts closed', (tester) async {
    await _pump(
      tester,
      const Alert(
        defaultOpen: false,
        children: [
          AlertTitle(child: Text('T')),
          AlertClose(),
        ],
      ),
    );
    expect(find.text('T'), findsNothing);
  });

  testWidgets('Escape closes a dismissible alert and only that one', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    final changes = <bool>[];
    await _pump(
      tester,
      Alert(
        onOpenChange: changes.add,
        children: [
          const AlertTitle(child: Text('T')),
          AlertActions(
            children: [Focus(focusNode: focus, child: const Text('Undo'))],
          ),
          const AlertClose(),
        ],
      ),
    );
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(changes, [false]);
  });

  testWidgets('Escape does nothing without a close button', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    final changes = <bool>[];
    await _pump(
      tester,
      Alert(
        onOpenChange: changes.add,
        children: [
          AlertActions(
            children: [Focus(focusNode: focus, child: const Text('Undo'))],
          ),
        ],
      ),
    );
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(changes, isEmpty);
  });

  testWidgets('the alert is a live region and the close button is named', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      const Alert(
        semanticLabel: 'Saved',
        children: [
          AlertTitle(child: Text('T')),
          AlertClose(),
        ],
      ),
    );
    final messages = IdsProvider.of(
      tester.element(find.byType(Alert)),
    ).messages;
    expect(find.semantics.byLabel(messages.commonClose), findsOneWidget);
    expect(find.semantics.byLabel('Saved'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('actions wrap their children', (tester) async {
    await _pump(
      tester,
      const Alert(
        children: [
          AlertTitle(child: Text('T')),
          AlertActions(children: [Text('Undo'), Text('Dismiss')]),
        ],
      ),
    );
    expect(find.text('Undo'), findsOneWidget);
    expect(find.text('Dismiss'), findsOneWidget);
  });

  testWidgets('dark mode reads the dark roles', (tester) async {
    await _pump(
      tester,
      const Alert(
        colorScheme: IdsColorScheme.success,
        children: [AlertTitle(child: Text('T'))],
      ),
      mode: IdsMode.dark,
    );
    final colors = IdsProvider.of(tester.element(find.byType(Alert))).colors;
    expect(_surface(tester).color, colors.bgSuccessSoft);
  });
}
