import 'dart:ui' show SemanticsValidationResult, Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';
import 'package:ids_flutter/src/layout/spaced_wrap.dart';

import 'test_theme.dart';

class Score extends StatefulWidget {
  const Score({
    super.key,
    this.initial = 0,
    this.step = 1,
    this.enabled = true,
    this.readOnly = false,
    this.changes,
    this.hovers,
  });

  final double initial;
  final double step;
  final bool enabled;
  final bool readOnly;
  final List<double>? changes;
  final List<double?>? hovers;

  @override
  State<Score> createState() => _ScoreState();
}

class _ScoreState extends State<Score> {
  late double _value = widget.initial;

  @override
  Widget build(BuildContext context) => Rating(
    value: _value,
    step: widget.step,
    readOnly: widget.readOnly,
    semanticLabel: 'score',
    onHover: widget.hovers?.add,
    onChanged: widget.enabled
        ? (value) {
            widget.changes?.add(value);
            setState(() => _value = value);
          }
        : null,
  );
}

Future<void> pump(
  WidgetTester tester,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
}) => tester.pumpWidget(
  WidgetsApp(
    color: const Color(0xFF000000),
    builder: (context, _) => Directionality(
      textDirection: direction,
      child: FocusScope(
        autofocus: true,
        child: IdsProvider(
          theme: testTheme,
          child: Align(alignment: Alignment.topLeft, child: child),
        ),
      ),
    ),
  ),
);

Finder item(int index) => find
    .descendant(of: find.byType(SpacedWrap), matching: find.byType(Listener))
    .at(index);

Offset half(WidgetTester tester, int index, {required bool start}) {
  final rect = tester.getRect(item(index));
  return Offset(
    start ? rect.left + rect.width / 4 : rect.right - rect.width / 4,
    rect.center.dy,
  );
}

IdsColors colorsOf(WidgetTester tester) =>
    IdsProvider.of(tester.element(find.byType(Rating).first)).colors;

Color faded(Color color, double factor) =>
    color.withValues(alpha: color.a * factor);

List<BoxShadow> rowRing(WidgetTester tester) =>
    (tester
                .widget<DecoratedBox>(
                  find
                      .descendant(
                        of: find.byType(Interactive),
                        matching: find.byType(DecoratedBox),
                      )
                      .first,
                )
                .decoration
            as ShapeDecoration)
        .shadows!;

List<double> ownOpacities(WidgetTester tester) => [
  for (final opacity in tester.widgetList<Opacity>(
    find.ancestor(of: find.byType(SpacedWrap), matching: find.byType(Opacity)),
  ))
    opacity.opacity,
];

void main() {
  testWidgets('pressing an item scores it', (tester) async {
    final changes = <double>[];
    await pump(tester, Score(changes: changes));
    await tester.tap(item(2));
    await tester.pump();
    await tester.tap(item(2));
    expect(changes, [3]);
  });

  testWidgets('a half step scores by the half pressed', (tester) async {
    final changes = <double>[];
    await pump(tester, Score(step: 0.5, changes: changes));
    await tester.tapAt(half(tester, 1, start: true));
    await tester.pump();
    await tester.tapAt(half(tester, 3, start: false));
    expect(changes, [1.5, 4]);

    changes.clear();
    await pump(
      tester,
      Score(key: const ValueKey('rtl'), step: 0.5, changes: changes),
      direction: TextDirection.rtl,
    );
    final rect = tester.getRect(find.byType(SpacedWrap));
    await tester.tapAt(Offset(rect.right - 2, rect.center.dy));
    expect(changes, [0.5]);
  });

  testWidgets('keys change the score', (tester) async {
    final changes = <double>[];
    await pump(tester, Score(initial: 2, changes: changes));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.digit4);
    expect(changes, [3, 2, 5, 0, 4]);
  });

  testWidgets('hovering previews the score', (tester) async {
    final hovers = <double?>[];
    await pump(tester, Score(initial: 1, hovers: hovers));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(item(3)));
    await tester.pump();
    await mouse.moveTo(const Offset(500, 500));
    await tester.pump();
    expect(hovers, [4, null]);
  });

  testWidgets('reads as an adjustable score', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, const Score(initial: 3));
    final node = find.semantics.byLabel('score').evaluate().single;
    expect(node.value, '3 out of 5');
    expect(node.increasedValue, '4 out of 5');

    await pump(
      tester,
      const Score(
        key: ValueKey('average'),
        initial: 4.5,
        step: 0.5,
        readOnly: true,
      ),
    );
    expect(find.semantics.byLabel('score: 4.5 out of 5'), findsOne);
    semantics.dispose();
  });

  testWidgets('announces focus, invalid and required', (tester) async {
    final semantics = tester.ensureSemantics();
    SemanticsNode node() => find.semantics.byLabel('score').evaluate().single;
    await pump(
      tester,
      Field(
        required: true,
        invalid: true,
        children: [Rating(value: 2, onChanged: (_) {}, semanticLabel: 'score')],
      ),
    );
    expect(node().validationResult, SemanticsValidationResult.invalid);
    expect(node().flagsCollection.isRequired, Tristate.isTrue);
    expect(node().flagsCollection.isFocused, Tristate.isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(node().flagsCollection.isFocused, Tristate.isTrue);
    semantics.dispose();
  });

  testWidgets('takes a focus node and autofocus', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await pump(
      tester,
      Rating(
        value: 2,
        onChanged: (_) {},
        semanticLabel: 'score',
        focusNode: node,
        autofocus: true,
      ),
    );
    await tester.pump();
    expect(node.hasFocus, isTrue);
  });

  testWidgets('a key choice clears the hover preview', (tester) async {
    final hovers = <double?>[];
    await pump(tester, Score(initial: 1, hovers: hovers));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(item(3)));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(hovers, [4, null]);
  });

  testWidgets('a disabled rating shows the not-allowed cursor', (tester) async {
    await pump(tester, const Score(enabled: false));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.byType(SpacedWrap)));
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.forbidden,
    );
  });

  testWidgets('a glyph builder gets each item state', (tester) async {
    final items = <int, RatingItemState>{};
    await pump(
      tester,
      Rating(
        value: 2.5,
        step: 0.5,
        max: 3,
        onChanged: (_) {},
        semanticLabel: 'score',
        itemBuilder: (context, item) {
          items[item.index] = item;
          return const SizedBox.expand();
        },
      ),
    );
    expect(
      [
        for (final i in [0, 1, 2]) items[i]!.fill,
      ],
      [1, 1, 0.5],
    );
    expect(items[2]!.itemValue, 3);
    expect(items[0]!.value, 2.5);
    expect(items[0]!.previewValue, isNull);
    expect(items[0]!.disabled, isFalse);
  });

  testWidgets('warns about an out-of-range value and a missing name', (
    tester,
  ) async {
    final logs = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) => logs.add(message!);
    try {
      await pump(tester, Rating(value: 7, onChanged: (_) {}));
    } finally {
      debugPrint = original;
    }
    expect(logs, [
      '[IDS] Rating: value must be between 0 and max.',
      '[IDS] Rating: add a semanticLabel so it has a name.',
    ]);
  });

  testWidgets('read only and disabled ratings do not change', (tester) async {
    final changes = <double>[];
    await pump(tester, Score(readOnly: true, changes: changes));
    await tester.tap(find.byType(SpacedWrap), warnIfMissed: false);
    await pump(tester, Score(enabled: false, changes: changes));
    await tester.tap(find.byType(SpacedWrap), warnIfMissed: false);
    expect(
      find.descendant(
        of: find.byType(SpacedWrap),
        matching: find.byType(Listener),
      ),
      findsNothing,
    );
    expect(changes, isEmpty);
  });

  testWidgets('a half fill clips the glyph at its middle', (tester) async {
    await pump(tester, const Score(initial: 2.5, step: 0.5));
    final align = tester.widgetList<Align>(
      find.descendant(of: find.byType(ClipRect), matching: find.byType(Align)),
    );
    expect([for (final a in align) a.widthFactor], [1, 1, 0.5, 0, 0]);
  });

  testWidgets('follows the Figma size, gap and star', (tester) async {
    await pump(tester, const Score(initial: 3));
    expect(tester.getSize(item(0)), const Size.square(28));
    expect(tester.getTopLeft(item(1)).dx - tester.getTopRight(item(0)).dx, 6);
    expect(tester.getSize(find.byType(SpacedWrap)).height, 44);
    expect(find.byType(Icon), findsNothing);

    int glows() => tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byType(SpacedWrap),
            matching: find.byType(CustomPaint),
          ),
        )
        .where((paint) => paint.painter.toString().contains('_Star'))
        .length;
    final resting = glows();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(glows(), resting + 5);
  });

  testWidgets('a custom glyph reads the empty and filled colors', (
    tester,
  ) async {
    final drawn = <Color?>[];
    late IdsColors colors;
    await pump(
      tester,
      Builder(
        builder: (context) {
          colors = IdsProvider.of(context).colors;
          return Rating(
            value: 1,
            max: 2,
            onChanged: (_) {},
            itemBuilder: (context, _) {
              drawn.add(IconTheme.of(context).color);
              return const SizedBox.expand();
            },
          );
        },
      ),
    );
    expect(drawn.toSet(), {colors.borderNeutralStrong, colors.bgPrimarySolid});
  });

  testWidgets('stays on one line in a parent that sizes to its content', (
    tester,
  ) async {
    await pump(tester, const IntrinsicWidth(child: Score(initial: 3)));
    expect(tester.getSize(find.byType(SpacedWrap)), const Size(164, 44));
  });

  testWidgets('pressing a star focuses the rating without a ring', (
    tester,
  ) async {
    final changes = <double>[];
    await pump(tester, Score(initial: 1, changes: changes));
    final resting = find.byType(CustomPaint).evaluate().length;
    await tester.tap(item(3));
    await tester.pump();
    expect(find.byType(CustomPaint).evaluate().length, resting);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(changes, [4, 5]);
  });

  testWidgets('stars sit in the middle of the control height', (tester) async {
    await pump(tester, const Score(initial: 3));
    final box = tester.getRect(find.byType(SpacedWrap));
    expect(tester.getRect(item(0)).center.dy, box.center.dy);
  });

  testWidgets(
    'invalid draws the fill and the ring in danger, alone or from a Field',
    (tester) async {
      for (final fromField in [false, true]) {
        final drawn = <Color?>[];
        final states = <bool>[];
        final rating = Rating(
          key: ValueKey(fromField),
          value: 1,
          max: 2,
          invalid: !fromField,
          onChanged: (_) {},
          semanticLabel: 'score',
          itemBuilder: (context, item) {
            drawn.add(IconTheme.of(context).color);
            states.add(item.invalid);
            return const SizedBox.expand();
          },
        );
        await pump(
          tester,
          fromField ? Field(invalid: true, children: [rating]) : rating,
        );
        final colors = colorsOf(tester);
        expect(drawn.toSet(), {
          colors.borderNeutralStrong,
          colors.bgDangerSolid,
        }, reason: 'from field $fromField');
        expect(states, everyElement(isTrue));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(rowRing(tester), [
          BoxShadow(
            color: faded(colors.borderDangerStrong, 0.4),
            spreadRadius: 3,
          ),
        ]);
      }
    },
  );

  testWidgets('a custom glyph rings the whole row on key focus', (
    tester,
  ) async {
    await pump(
      tester,
      Rating(
        value: 1,
        max: 3,
        onChanged: (_) {},
        semanticLabel: 'score',
        itemBuilder: (context, _) => const SizedBox.expand(),
      ),
    );
    expect(rowRing(tester), isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final colors = colorsOf(tester);
    expect(rowRing(tester), [
      BoxShadow(color: faded(colors.borderPrimaryStrong, 0.4), spreadRadius: 3),
    ]);
    expect(
      find.byType(CustomPaint).evaluate().where((element) {
        final painter = (element.widget as CustomPaint).painter;
        return painter.toString().contains('_Star');
      }),
      isEmpty,
    );
  });

  testWidgets('tiny draws a 22px glyph in a 32px cell, by size or Field.size', (
    tester,
  ) async {
    for (final rating in [
      Rating(
        value: 2,
        size: IdsSize.tiny,
        onChanged: (_) {},
        semanticLabel: 'score',
      ),
      Field(
        size: IdsSize.tiny,
        children: [Rating(value: 2, onChanged: (_) {}, semanticLabel: 'score')],
      ),
    ]) {
      await pump(tester, rating);
      expect(tester.getSize(item(0)), const Size.square(22));
      expect(tester.getTopLeft(item(1)).dx - tester.getTopRight(item(0)).dx, 6);
      final cell = tester.getRect(find.byType(SpacedWrap));
      expect(cell.height, 32);
      expect(tester.getRect(item(0)).center.dy, cell.center.dy);
    }
  });

  testWidgets('a disabled Rating dims itself, a disabled Field dims it once', (
    tester,
  ) async {
    final changes = <double>[];
    await pump(tester, const Score(initial: 2, enabled: false));
    expect(ownOpacities(tester), [0.5]);

    await pump(
      tester,
      Field(
        disabled: true,
        children: [
          Rating(value: 2, onChanged: changes.add, semanticLabel: 'score'),
        ],
      ),
    );
    expect(ownOpacities(tester), unorderedEquals([1, 0.5]));
    await tester.tap(find.byType(SpacedWrap), warnIfMissed: false);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(changes, isEmpty);
    expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
  });

  testWidgets('the shown score snaps into 0 to max on the step', (
    tester,
  ) async {
    final logs = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) => logs.add(message!);
    try {
      for (final (value, step, shown) in [
        (7.0, 1.0, 5.0),
        (-1.0, 1.0, 0.0),
        (double.nan, 1.0, 0.0),
        (2.3, 0.5, 2.5),
        (2.2, 0.5, 2.0),
        (2.7, 1.0, 3.0),
      ]) {
        final values = <double>{};
        await pump(
          tester,
          Rating(
            key: ValueKey('$value $step'),
            value: value,
            step: step,
            onChanged: (_) {},
            semanticLabel: 'score',
            itemBuilder: (context, item) {
              values.add(item.value);
              return const SizedBox.expand();
            },
          ),
        );
        expect(values, {shown}, reason: '$value at step $step');
      }
    } finally {
      debugPrint = original;
    }
    expect(logs, [
      '[IDS] Rating: value must be between 0 and max.',
      '[IDS] Rating: value must be between 0 and max.',
    ]);
  });

  testWidgets('left lowers, up raises, and right to left flips the sides', (
    tester,
  ) async {
    final changes = <double>[];
    await pump(tester, Score(initial: 2, changes: changes));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(changes, [1, 2]);

    changes.clear();
    await pump(
      tester,
      Score(key: const ValueKey('rtl'), initial: 2, changes: changes),
      direction: TextDirection.rtl,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    for (final key in [
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowDown,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
    }
    expect(changes, [1, 2, 3, 2]);
  });

  testWidgets('a digit above max or with a modifier held is not a score', (
    tester,
  ) async {
    final changes = <double>[];
    await pump(tester, Score(initial: 2, changes: changes));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit7);
    for (final modifier in [
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.metaLeft,
      LogicalKeyboardKey.altLeft,
    ]) {
      await tester.sendKeyDownEvent(modifier);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit4);
      await tester.sendKeyUpEvent(modifier);
    }
    expect(changes, isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit0);
    expect(changes, [0]);
  });

  testWidgets('a max below one or a step other than 1 or 0.5 is a mistake', (
    tester,
  ) async {
    expect(
      () => Rating(value: 0, max: 0, onChanged: null),
      throwsAssertionError,
    );
    expect(
      () => Rating(value: 0, step: 0.25, onChanged: null),
      throwsAssertionError,
    );
  });

  testWidgets(
    'getValueLabel words the value, its neighbours and a read-only score',
    (tester) async {
      final semantics = tester.ensureSemantics();
      String words(double value, int max) => '$value of $max stars';
      await pump(
        tester,
        Rating(
          value: 2,
          onChanged: (_) {},
          semanticLabel: 'score',
          getValueLabel: words,
        ),
      );
      final node = find.semantics.byLabel('score').evaluate().single;
      expect(node.value, '2.0 of 5 stars');
      expect(node.increasedValue, '3.0 of 5 stars');
      expect(node.decreasedValue, '1.0 of 5 stars');

      await pump(
        tester,
        Rating(
          key: const ValueKey('read only'),
          value: 4,
          readOnly: true,
          onChanged: (_) {},
          semanticLabel: 'score',
          getValueLabel: words,
        ),
      );
      expect(find.semantics.byLabel('score: 4.0 of 5 stars'), findsOne);
      semantics.dispose();
    },
  );

  testWidgets('decreasedValue reads one step down and both stop at the ends', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    SemanticsNode node() => find.semantics.byLabel('score').evaluate().single;
    await pump(tester, const Score(initial: 3));
    expect(node().decreasedValue, '2 out of 5');
    await pump(tester, const Score(key: ValueKey('empty')));
    expect(node().decreasedValue, '0 out of 5');
    await pump(tester, const Score(key: ValueKey('full'), initial: 5));
    expect(node().increasedValue, '5 out of 5');
    semantics.dispose();
  });

  testWidgets('increase and decrease actions change the score', (tester) async {
    final semantics = tester.ensureSemantics();
    final changes = <double>[];
    await pump(tester, Score(initial: 3, changes: changes));
    tester.semantics.increase(find.semantics.byLabel('score'));
    await tester.pump();
    tester.semantics.decrease(find.semantics.byLabel('score'));
    await tester.pump();
    expect(changes, [4, 3]);
    semantics.dispose();
  });

  testWidgets('a disabled rating reads as disabled with no actions', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, const Score(initial: 3, enabled: false));
    final data = find.semantics
        .byLabel('score')
        .evaluate()
        .single
        .getSemanticsData();
    expect(data.flagsCollection.isEnabled, Tristate.isFalse);
    expect(data.hasAction(SemanticsAction.increase), isFalse);
    expect(data.hasAction(SemanticsAction.decrease), isFalse);
    semantics.dispose();
  });

  testWidgets('an unnamed read-only rating reads its score and does not warn', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final logs = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) => logs.add(message!);
    try {
      await pump(tester, Rating(value: 3, readOnly: true, onChanged: (_) {}));
    } finally {
      debugPrint = original;
    }
    expect(logs, isEmpty);
    final node = find.semantics.byLabel('3 out of 5').evaluate().single;
    expect(node.flagsCollection.isImage, isTrue);
    semantics.dispose();
  });

  testWidgets('hovering fills up to the pointer at half strength', (
    tester,
  ) async {
    final drawn = <Color?>[];
    final previews = <double?>{};
    await pump(
      tester,
      Rating(
        value: 1,
        max: 3,
        onChanged: (_) {},
        semanticLabel: 'score',
        itemBuilder: (context, item) {
          drawn.add(IconTheme.of(context).color);
          previews.add(item.previewValue);
          return const SizedBox.expand();
        },
      ),
    );
    final colors = colorsOf(tester);
    expect(drawn.toSet(), {colors.borderNeutralStrong, colors.bgPrimarySolid});

    drawn.clear();
    previews.clear();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(item(1)));
    await tester.pump();
    expect(drawn.toSet(), {
      colors.borderNeutralStrong,
      faded(colors.bgPrimarySolid, 0.5),
    });
    expect(previews, {2});
  });

  testWidgets('wraps into rows 6px apart when wider than its parent', (
    tester,
  ) async {
    await pump(
      tester,
      SizedBox(
        width: 100,
        child: Rating(
          value: 3,
          max: 10,
          onChanged: (_) {},
          semanticLabel: 'score',
        ),
      ),
    );
    expect(tester.getTopLeft(item(3)).dx, tester.getTopLeft(item(0)).dx);
    expect(tester.getTopLeft(item(3)).dy - tester.getBottomLeft(item(0)).dy, 6);
    expect(tester.getSize(find.byType(SpacedWrap)), const Size(100, 130));
  });
}
