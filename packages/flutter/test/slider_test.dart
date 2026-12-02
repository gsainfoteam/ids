import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';

import 'test_theme.dart';

const _width = 216.0;

class Volume extends StatefulWidget {
  const Volume({
    super.key,
    this.initial = 50,
    this.step = 1,
    this.enabled = true,
    this.readOnly = false,
    this.largeStep,
    this.orientation = Axis.horizontal,
    this.changes,
    this.ends,
  });

  final double initial;
  final double step;
  final bool enabled;
  final bool readOnly;
  final double? largeStep;
  final Axis orientation;
  final List<double>? changes;
  final List<double>? ends;

  @override
  State<Volume> createState() => _VolumeState();
}

class _VolumeState extends State<Volume> {
  late double _value = widget.initial;

  @override
  Widget build(BuildContext context) => Slider(
    value: _value,
    step: widget.step,
    largeStep: widget.largeStep,
    orientation: widget.orientation,
    readOnly: widget.readOnly,
    semanticLabel: 'volume',
    onChanged: widget.enabled
        ? (value) {
            widget.changes?.add(value);
            setState(() => _value = value);
          }
        : null,
    onChangeEnd: widget.ends?.add,
  );
}

class Price extends StatefulWidget {
  const Price({
    super.key,
    this.changes,
    this.minStepsBetweenThumbs = 0,
    this.initial = const RangeValues(20, 70),
  });

  final List<RangeValues>? changes;
  final int minStepsBetweenThumbs;
  final RangeValues initial;

  @override
  State<Price> createState() => _PriceState();
}

class _PriceState extends State<Price> {
  late var _values = widget.initial;

  @override
  Widget build(BuildContext context) => Slider.range(
    values: _values,
    semanticLabel: 'price',
    minStepsBetweenThumbs: widget.minStepsBetweenThumbs,
    onChanged: (values) {
      widget.changes?.add(values);
      setState(() => _values = values);
    },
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
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: _width, child: child),
          ),
        ),
      ),
    ),
  ),
);

Offset at(WidgetTester tester, double ratio) {
  final box = tester.getRect(find.byType(GestureDetector).first);
  return Offset(box.left + ratio * box.width, box.center.dy);
}

Offset up(WidgetTester tester, double ratio) {
  final box = tester.getRect(find.byType(GestureDetector).first);
  return Offset(box.center.dx, box.bottom - ratio * box.height);
}

IdsColors colorsOf(WidgetTester tester) =>
    IdsProvider.of(tester.element(find.byType(Slider).first)).colors;

List<Color?> bars(WidgetTester tester) => [
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(
      of: find.byType(Slider),
      matching: find.byType(DecoratedBox),
    ),
  ))
    if (box.decoration case ShapeDecoration(
      shape: StadiumBorder(),
      :final color,
    ))
      color,
];

List<BoxShadow> thumbRing(WidgetTester tester) =>
    (tester
                .widget<AnimatedContainer>(find.byType(AnimatedContainer).first)
                .decoration!
            as ShapeDecoration)
        .shadows!;

Widget standing(Widget slider) => SizedBox(
  height: 176,
  child: Align(alignment: AlignmentDirectional.topStart, child: slider),
);

void main() {
  testWidgets('pressing the track moves the thumb there', (tester) async {
    final changes = <double>[];
    final ends = <double>[];
    await pump(tester, Volume(changes: changes, ends: ends));
    await tester.tapAt(at(tester, 0.8));
    await tester.pump();
    expect(changes, [80]);
    expect(ends, [80]);
  });

  testWidgets('dragging follows the pointer and ends once', (tester) async {
    final changes = <double>[];
    final ends = <double>[];
    await pump(tester, Volume(changes: changes, ends: ends));
    final gesture = await tester.startGesture(at(tester, 0.5));
    await gesture.moveTo(at(tester, 0.3));
    await gesture.moveTo(at(tester, 0.1));
    await gesture.up();
    await tester.pump();
    expect(changes.last, 10);
    expect(ends, [10]);
  });

  testWidgets('a held press that turns into a drag ends once', (tester) async {
    final changes = <double>[];
    final ends = <double>[];
    await pump(tester, Volume(changes: changes, ends: ends));
    final gesture = await tester.startGesture(at(tester, 0.6));
    await tester.pump(kPressTimeout + const Duration(milliseconds: 20));
    await gesture.moveTo(at(tester, 0.3));
    await gesture.moveTo(at(tester, 0.1));
    await gesture.up();
    await tester.pump();
    expect(changes.last, 10);
    expect(ends, [10]);
  });

  testWidgets('a held press lost to the page scroll ends once', (tester) async {
    final ends = <double>[];
    await pump(
      tester,
      SizedBox(
        width: 300,
        height: 400,
        child: ListView(
          children: [
            Volume(ends: ends),
            const SizedBox(height: 1000),
          ],
        ),
      ),
    );
    final gesture = await tester.startGesture(at(tester, 0.2));
    await tester.pump(kPressTimeout + const Duration(milliseconds: 20));
    await gesture.moveBy(const Offset(0, -40));
    await gesture.moveBy(const Offset(0, -40));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(ends, [20]);
  });

  testWidgets('the thumb takes its colors from the theme', (tester) async {
    await pump(tester, Volume(changes: []));
    final ids = IdsProvider.of(tester.element(find.byType(Slider).first));
    final thumb = tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .map((box) => box.decoration)
        .whereType<ShapeDecoration>()
        .firstWhere((decoration) => decoration.shape is CircleBorder);
    expect(thumb.color, ids.componentColors.bgSwitchThumb);
    expect(
      (thumb.shape as CircleBorder).side.color,
      ids.colors.borderNeutralStrong,
    );
  });

  testWidgets('a held tap still ends once', (tester) async {
    final ends = <double>[];
    await pump(tester, Volume(ends: ends));
    final gesture = await tester.startGesture(at(tester, 0.2));
    await tester.pump(kPressTimeout + const Duration(milliseconds: 20));
    await gesture.up();
    await tester.pump();
    expect(ends, [20]);
  });

  testWidgets('keys move by a step, shift and page by ten', (tester) async {
    final changes = <double>[];
    await pump(tester, Volume(changes: changes));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    expect(changes, [51, 50, 60, 50, 100, 0]);
  });

  testWidgets('right to left flips the arrows and the track', (tester) async {
    final changes = <double>[];
    await pump(tester, Volume(changes: changes), direction: TextDirection.rtl);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    expect(changes, [51]);
    await tester.tapAt(at(tester, 0.8));
    expect(changes.last, 20);
  });

  testWidgets('a decimal step lands on the step', (tester) async {
    final changes = <double>[];
    await pump(tester, Volume(initial: 0.2, step: 0.1, changes: changes));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(changes, [0.3]);
  });

  testWidgets('range thumbs never cross', (tester) async {
    final changes = <RangeValues>[];
    await pump(tester, Price(changes: changes));
    final gesture = await tester.startGesture(at(tester, 0.2));
    await gesture.moveTo(at(tester, 0.95));
    await gesture.up();
    expect(changes.last, const RangeValues(70, 70));
  });

  testWidgets('range thumbs keep minStepsBetweenThumbs apart', (tester) async {
    final changes = <RangeValues>[];
    await pump(tester, Price(changes: changes, minStepsBetweenThumbs: 10));
    final gesture = await tester.startGesture(at(tester, 0.2));
    await gesture.moveTo(at(tester, 0.95));
    await gesture.up();
    expect(changes.last, const RangeValues(60, 70));
  });

  testWidgets('read only focuses but keeps the value', (tester) async {
    final changes = <double>[];
    await pump(tester, Volume(readOnly: true, changes: changes));
    await tester.tapAt(at(tester, 0.8));
    await tester.pump();
    expect(
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<Slider>(),
      isNotNull,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(changes, isEmpty);
  });

  testWidgets('without onChanged it neither moves nor focuses', (tester) async {
    final changes = <double>[];
    await pump(tester, Volume(enabled: false, changes: changes));
    await tester.tapAt(at(tester, 0.8));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    expect(changes, isEmpty);
    expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
    expect(tester.widget<Opacity>(find.byType(Opacity).first).opacity, 0.5);
  });

  testWidgets('each thumb reads as a slider', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, const Volume());
    expect(find.semantics.byLabel('volume'), findsOne);
    final node = tester.getSemantics(find.byType(Interactive));
    expect(node.value, '50');
    expect(node.increasedValue, '51');
    expect(node.decreasedValue, '49');
    await pump(tester, const Price());
    expect(find.semantics.byLabel('Start'), findsOne);
    expect(find.semantics.byLabel('End'), findsOne);
    await pump(
      tester,
      Slider.range(
        values: const RangeValues(20, 60),
        onChanged: (_) {},
        semanticLabel: 'price',
        thumbSemanticLabels: (start: 'lowest', end: 'highest'),
      ),
    );
    expect(find.semantics.byLabel('price'), findsOne);
    expect(find.semantics.byLabel('lowest'), findsOne);
    expect(find.semantics.byLabel('highest'), findsOne);
    expect(find.semantics.byLabel('Start'), findsNothing);
    semantics.dispose();
  });

  testWidgets('marks without children tick every step', (tester) async {
    await pump(
      tester,
      Slider(
        value: 3,
        max: 10,
        onChanged: (_) {},
        semanticLabel: 'ticks',
        marks: const SliderMarks(),
      ),
    );
    expect(find.byType(SliderMark), findsNWidgets(11));
    expect(
      find.descendant(
        of: find.byType(SliderMarks),
        matching: find.byType(Text),
      ),
      findsNothing,
    );

    await pump(
      tester,
      Slider(
        value: 50,
        step: 25,
        onChanged: (_) {},
        semanticLabel: 'labels',
        formatLabel: (value) => '${value.toInt()}%',
        marks: const SliderMarks(
          children: [SliderMark(value: 0), SliderMark(value: 100)],
        ),
      ),
    );
    expect(find.text('0%'), findsOne);
    expect(find.text('100%'), findsOne);
    final thumb = tester.getRect(find.byType(AnimatedContainer));
    final tick = tester.getRect(
      find
          .descendant(
            of: find.byType(SliderMark),
            matching: find.byType(ColoredBox),
          )
          .first,
    );
    expect(tick.top - thumb.bottom, 4);
    expect(tester.getSize(find.byType(Slider)).height, 54);
  });

  testWidgets('vertical marks sit 4px past the thumb on the start side', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await pump(
        tester,
        SizedBox(
          height: 176,
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: Slider(
              value: 50,
              orientation: Axis.vertical,
              onChanged: (_) {},
              semanticLabel: 'vertical',
              marks: const SliderMarks(),
            ),
          ),
        ),
        direction: direction,
      );
      final thumb = tester.getRect(find.byType(AnimatedContainer));
      final tick = tester.getRect(
        find
            .descendant(
              of: find.byType(SliderMark),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(
        direction == TextDirection.ltr
            ? tick.left - thumb.right
            : thumb.left - tick.right,
        4,
        reason: '$direction',
      );
    }
  });

  testWidgets('follows the Figma geometry', (tester) async {
    await pump(tester, const Volume(initial: 60));
    final box = tester.getRect(find.byType(GestureDetector).first);
    expect(box.height, 44);
    final thumb = tester.getRect(find.byType(AnimatedContainer));
    expect(thumb.size, const Size.square(16));
    expect(thumb.center.dx, closeTo(box.width * 0.6, 0.001));

    await pump(
      tester,
      Slider(
        value: 50,
        size: IdsSize.tiny,
        onChanged: (_) {},
        semanticLabel: 'tiny',
      ),
    );
    expect(tester.getRect(find.byType(GestureDetector).first).height, 32);
    expect(
      tester.getSize(find.byType(AnimatedContainer)),
      const Size.square(14),
    );
  });

  testWidgets('hovering shows the value bubble', (tester) async {
    await pump(tester, const Volume(initial: 60));
    double bubble() => tester
        .widget<AnimatedOpacity>(
          find.ancestor(
            of: find.text('60'),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;
    expect(bubble(), 0);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: at(tester, 0.2));
    await tester.pump();
    expect(bubble(), 1);
  });

  testWidgets('a parent that keeps the value does not let it drift', (
    tester,
  ) async {
    final changes = <double>[];
    await pump(
      tester,
      Slider(value: 50, onChanged: changes.add, semanticLabel: 'fixed'),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    for (var press = 0; press < 3; press++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
    }
    expect(changes, [51, 51, 51]);
  });

  testWidgets('a broken range or step is a mistake', (tester) async {
    expect(
      () => Slider(value: 0, min: 10, max: 10, onChanged: null),
      throwsAssertionError,
    );
    expect(
      () => Slider(value: 0, step: 0, onChanged: null),
      throwsAssertionError,
    );
  });

  testWidgets('grabbing the thumb off centre does not jump', (tester) async {
    final changes = <double>[];
    await pump(tester, Volume(changes: changes));
    final thumb = tester.getRect(find.byType(AnimatedContainer));
    final gesture = await tester.startGesture(
      thumb.centerRight - const Offset(2, 0),
    );
    await tester.pump();
    expect(changes, isEmpty);
    await gesture.moveBy(Offset(_width / 10, 0));
    await gesture.up();
    expect(changes.last, closeTo(60, 1));
  });

  testWidgets('read only keeps the arrows on the slider', (tester) async {
    await pump(
      tester,
      const Column(children: [Volume(readOnly: true), Volume()]),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    final focused = FocusManager.instance.primaryFocus;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    expect(FocusManager.instance.primaryFocus, same(focused));
  });

  testWidgets('the bubble sits 8px above the box', (tester) async {
    await pump(
      tester,
      Padding(
        padding: const EdgeInsets.only(top: 60),
        child: Slider(value: 60, onChanged: (_) {}, semanticLabel: 'bubble'),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: at(tester, 0.6));
    await tester.pump();
    final box = tester.getRect(find.byType(GestureDetector).first);
    final bubble = tester.getRect(
      find
          .ancestor(of: find.text('60'), matching: find.byType(DecoratedBox))
          .first,
    );
    expect(box.top - bubble.bottom, 8);
    expect(bubble.size, const Size(40, 28));
  });

  testWidgets('an empty label still reads the number', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      Slider(
        value: 2,
        min: 1,
        max: 5,
        onChanged: (_) {},
        formatLabel: (value) => value == 3 ? 'middle' : '',
        semanticLabel: 'steps',
      ),
    );
    final node = find.semantics.byLabel('steps').evaluate().single;
    expect(node.value, '2');
    expect(node.increasedValue, 'middle');
    semantics.dispose();
  });

  testWidgets('a thumb grabbed off centre still reaches both ends', (
    tester,
  ) async {
    final changes = <double>[];
    await pump(tester, Volume(changes: changes));
    final thumb = tester.getRect(find.byType(AnimatedContainer));
    final gesture = await tester.startGesture(
      thumb.centerRight - const Offset(2, 0),
    );
    await gesture.moveTo(at(tester, 1) + const Offset(40, 0));
    await tester.pump();
    expect(changes.last, 100);
    await gesture.moveTo(at(tester, 0) - const Offset(40, 0));
    await gesture.up();
    expect(changes.last, 0);
  });

  testWidgets('a press hides the ring until focus comes back by key', (
    tester,
  ) async {
    await pump(tester, const Column(children: [Volume(), Volume()]));
    bool ringed() =>
        (tester
                    .widget<AnimatedContainer>(
                      find.byType(AnimatedContainer).first,
                    )
                    .decoration!
                as ShapeDecoration)
            .shadows!
            .isNotEmpty;

    await tester.tapAt(at(tester, 0.8));
    await tester.pumpAndSettle();
    expect(ringed(), isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    expect(ringed(), isTrue);
  });

  testWidgets('a vertical slider with marks takes its own height', (
    tester,
  ) async {
    await pump(
      tester,
      Column(
        children: [
          Slider(
            value: 3,
            max: 10,
            orientation: Axis.vertical,
            onChanged: (_) {},
            semanticLabel: 'vertical',
            marks: const SliderMarks(),
          ),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(Slider)).height, 176);
  });

  testWidgets('disabling it mid drag drops the bubble', (tester) async {
    var locked = false;
    await pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => Slider(
          value: 50,
          semanticLabel: 'lock',
          onChanged: locked ? null : (_) => setState(() => locked = true),
        ),
      ),
    );
    final gesture = await tester.startGesture(at(tester, 0.5));
    await gesture.moveTo(at(tester, 0.7));
    await tester.pumpAndSettle();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester
          .widget<AnimatedOpacity>(
            find.ancestor(
              of: find.text('50'),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity,
      0,
    );
  });

  testWidgets('stacked thumbs split by the first drag direction', (
    tester,
  ) async {
    for (final (direction, expected) in [
      (-0.2, const RangeValues(30, 50)),
      (0.2, const RangeValues(50, 70)),
    ]) {
      final changes = <RangeValues>[];
      await pump(
        tester,
        Price(
          key: ValueKey(direction),
          changes: changes,
          initial: const RangeValues(50, 50),
        ),
      );
      final gesture = await tester.startGesture(at(tester, 0.5));
      await gesture.moveTo(at(tester, 0.5 + direction));
      await gesture.up();
      expect(changes.last, expected, reason: 'direction $direction');
    }
  });

  testWidgets('range thumbs announce the limits the other thumb sets', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      Slider.range(
        values: const RangeValues(40, 60),
        step: 5,
        minStepsBetweenThumbs: 2,
        onChanged: (_) {},
        semanticLabel: 'price',
      ),
    );
    await pump(
      tester,
      Slider.range(
        values: const RangeValues(50, 60),
        step: 5,
        minStepsBetweenThumbs: 2,
        onChanged: (_) {},
        semanticLabel: 'price',
      ),
    );
    final start = find.semantics.byLabel('Start').evaluate().single;
    expect(start.increasedValue, '50');
    final end = find.semantics.byLabel('End').evaluate().single;
    expect(end.decreasedValue, '60');
    semantics.dispose();
  });

  testWidgets('announces invalid and adds no unnamed tap target', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      Slider(
        value: 50,
        invalid: true,
        onChanged: (_) {},
        semanticLabel: 'volume',
      ),
    );
    expect(
      find.semantics.byLabel('volume').evaluate().single.validationResult,
      SemanticsValidationResult.invalid,
    );
    expect(
      find.semantics
          .byAction(SemanticsAction.tap)
          .evaluate()
          .map((node) => node.label),
      everyElement(isNotEmpty),
    );
    semantics.dispose();
  });

  testWidgets('a disabled slider shows the not-allowed cursor', (tester) async {
    await pump(tester, const Volume(enabled: false));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: at(tester, 0.5));
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.forbidden,
    );
  });

  testWidgets('a focus node and autofocus reach the first thumb', (
    tester,
  ) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await pump(
      tester,
      Slider(
        value: 50,
        onChanged: (_) {},
        semanticLabel: 'volume',
        focusNode: node,
        autofocus: true,
      ),
    );
    await tester.pump();
    expect(node.hasFocus, isTrue);
    expect(node.hasPrimaryFocus, isFalse);
  });

  testWidgets('the value label can be replaced or dropped', (tester) async {
    await pump(
      tester,
      Slider(
        value: 50,
        onChanged: (_) {},
        semanticLabel: 'volume',
        valueLabelBuilder: (context, value) => Text('custom ${value.round()}'),
      ),
    );
    expect(find.text('custom 50'), findsOne);
    expect(find.text('50'), findsNothing);

    await pump(
      tester,
      Slider(
        value: 50,
        onChanged: (_) {},
        semanticLabel: 'volume',
        valueLabelBuilder: (context, value) => null,
      ),
    );
    expect(find.text('50'), findsNothing);
  });

  testWidgets('a long value label is not cut to the thumb area', (
    tester,
  ) async {
    await pump(
      tester,
      Slider(
        value: 50,
        onChanged: (_) {},
        semanticLabel: 'volume',
        formatLabel: (value) => 'a very long value label that is wide $value',
      ),
    );
    final text = find.textContaining('a very long value label');
    expect(
      tester.renderObject<RenderParagraph>(text).didExceedMaxLines,
      isFalse,
    );
  });

  testWidgets('step ticks count decimal steps exactly', (tester) async {
    await pump(
      tester,
      Slider(
        value: 0.1,
        max: 0.3,
        step: 0.1,
        onChanged: (_) {},
        semanticLabel: 'ticks',
        marks: const SliderMarks(),
      ),
    );
    expect(find.byType(SliderMark), findsNWidgets(4));
  });

  testWidgets('a tick mark draws no label', (tester) async {
    await pump(
      tester,
      Slider(
        value: 50,
        onChanged: (_) {},
        semanticLabel: 'ticks',
        marks: const SliderMarks(
          children: [SliderMark.tick(value: 50), SliderMark(value: 100)],
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(SliderMarks),
        matching: find.byType(Text),
      ),
      findsOne,
    );
  });

  testWidgets('the marks row grows with the text scale', (tester) async {
    Future<double> height(double scale) async {
      await pump(
        tester,
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: Slider(
            value: 50,
            onChanged: (_) {},
            semanticLabel: 'marks',
            marks: const SliderMarks(children: [SliderMark(value: 0)]),
          ),
        ),
      );
      return tester.getSize(find.byType(Slider)).height;
    }

    final one = await height(1);
    final two = await height(2);
    expect(two - one, closeTo(14, 0.01));
  });

  testWidgets('warns about values outside min and max', (tester) async {
    final logs = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) => logs.add(message!);
    try {
      await pump(
        tester,
        Slider(value: 150, onChanged: (_) {}, semanticLabel: 'volume'),
      );
    } finally {
      debugPrint = original;
    }
    expect(logs, ['[IDS] Slider: values must be between min and max.']);
  });

  testWidgets('warns when a vertical slider gets less than 176px', (
    tester,
  ) async {
    final logs = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) => logs.add(message!);
    try {
      await pump(
        tester,
        SizedBox(
          height: 100,
          child: Slider(
            value: 50,
            orientation: Axis.vertical,
            onChanged: (_) {},
            semanticLabel: 'volume',
          ),
        ),
      );
      await tester.pump();
    } finally {
      debugPrint = original;
    }
    expect(logs, [
      '[IDS] Slider: a vertical Slider needs at least 176px of height; it got 100px.',
    ]);
  });

  testWidgets('a vertical slider takes up and right up, down and left down', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      final changes = <double>[];
      await pump(
        tester,
        standing(
          Volume(
            key: ValueKey(direction),
            orientation: Axis.vertical,
            changes: changes,
          ),
        ),
        direction: direction,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      for (final key in [
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowLeft,
      ]) {
        await tester.sendKeyEvent(key);
        await tester.pump();
      }
      expect(changes, [51, 52, 51, 50, 49], reason: '$direction');
    }
  });

  testWidgets('a vertical slider maps the pointer from the bottom up', (
    tester,
  ) async {
    final changes = <double>[];
    final ends = <double>[];
    await pump(
      tester,
      standing(
        Volume(orientation: Axis.vertical, changes: changes, ends: ends),
      ),
    );
    await tester.tapAt(up(tester, 0.75));
    await tester.pump();
    expect(changes, [75]);

    final gesture = await tester.startGesture(up(tester, 0.1));
    await gesture.moveTo(up(tester, 0.3));
    await gesture.moveTo(up(tester, 0.4));
    await gesture.up();
    await tester.pump();
    expect(changes.last, 40);
    expect(ends, [75, 40]);
    final box = tester.getRect(find.byType(GestureDetector).first);
    final thumb = tester.getRect(find.byType(AnimatedContainer));
    expect(thumb.center.dy, closeTo(box.bottom - 0.4 * box.height, 0.001));
    expect(thumb.center.dx, box.center.dx);
  });

  testWidgets('largeStep sets the page and shift steps', (tester) async {
    final changes = <double>[];
    await pump(tester, Volume(largeStep: 5, changes: changes));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    expect(changes, [55, 60, 55]);
    expect(
      () => Slider(value: 0, largeStep: 0, onChanged: null),
      throwsAssertionError,
    );
  });

  testWidgets('a held key ends its change once, on release', (tester) async {
    final changes = <double>[];
    final ends = <double>[];
    await pump(tester, Volume(changes: changes, ends: ends));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowRight);
    expect(changes, [51, 52, 53]);
    expect(ends, isEmpty);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(ends, [53]);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(ends, [53, 54]);
  });

  testWidgets('losing focus mid key ends the change', (tester) async {
    final ends = <double>[];
    await pump(tester, Volume(ends: ends));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    expect(ends, isEmpty);
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pump();
    expect(ends, [51]);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    expect(ends, [51]);
  });

  testWidgets('range Home and End stop at the other thumb', (tester) async {
    for (final (gap, start, end) in [
      (0, const RangeValues(70, 70), const RangeValues(20, 20)),
      (10, const RangeValues(60, 70), const RangeValues(20, 30)),
    ]) {
      final changes = <RangeValues>[];
      await pump(
        tester,
        Price(
          key: ValueKey('start $gap'),
          changes: changes,
          minStepsBetweenThumbs: gap,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      expect(changes, [start], reason: 'gap $gap');

      changes.clear();
      await pump(
        tester,
        Price(
          key: ValueKey('end $gap'),
          changes: changes,
          minStepsBetweenThumbs: gap,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      expect(changes, [end], reason: 'gap $gap');
    }
  });

  testWidgets('a tiny Field draws a tiny slider', (tester) async {
    await pump(
      tester,
      Field(
        size: IdsSize.tiny,
        children: [
          Slider(value: 50, onChanged: (_) {}, semanticLabel: 'volume'),
        ],
      ),
    );
    expect(tester.getRect(find.byType(GestureDetector).first).height, 32);
    expect(
      tester.getSize(find.byType(AnimatedContainer)),
      const Size.square(14),
    );
    final track = tester.getSize(
      find
          .descendant(
            of: find.byType(Slider),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(track.height, 4);

    await pump(
      tester,
      Slider(value: 50, onChanged: (_) {}, semanticLabel: 'volume'),
    );
    expect(
      tester
          .getSize(
            find
                .descendant(
                  of: find.byType(Slider),
                  matching: find.byType(DecoratedBox),
                )
                .first,
          )
          .height,
      6,
    );
  });

  testWidgets('invalid fills and rings in danger, alone or from a Field', (
    tester,
  ) async {
    await pump(
      tester,
      Slider(value: 50, onChanged: (_) {}, semanticLabel: 'volume'),
    );
    final colors = colorsOf(tester);
    expect(bars(tester), [colors.borderNeutral, colors.bgPrimarySolid]);

    final semantics = tester.ensureSemantics();
    for (final fromField in [false, true]) {
      final slider = Slider(
        key: ValueKey(fromField),
        value: 50,
        invalid: !fromField,
        onChanged: (_) {},
        semanticLabel: 'volume',
      );
      await pump(
        tester,
        fromField ? Field(invalid: true, children: [slider]) : slider,
      );
      expect(bars(tester), [
        colors.borderNeutral,
        colors.bgDangerSolid,
      ], reason: 'from field $fromField');
      expect(
        find.semantics.byLabel('volume').evaluate().single.validationResult,
        SemanticsValidationResult.invalid,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(thumbRing(tester), [
        BoxShadow(
          color: colors.borderDangerStrong.withValues(
            alpha: colors.borderDangerStrong.a * 0.4,
          ),
          spreadRadius: 3,
        ),
      ]);
    }
    semantics.dispose();
  });

  testWidgets('a disabled Field blocks the slider and dims it once', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final changes = <double>[];
    await pump(
      tester,
      Field(disabled: true, children: [Volume(changes: changes)]),
    );
    expect([
      for (final opacity in tester.widgetList<Opacity>(
        find.ancestor(
          of: find.byType(GestureDetector).first,
          matching: find.byType(Opacity),
        ),
      ))
        opacity.opacity,
    ], unorderedEquals([1, 0.5]));
    await tester.tapAt(at(tester, 0.8));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(changes, isEmpty);
    expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
    final data = find.semantics
        .byLabel('volume')
        .evaluate()
        .single
        .getSemanticsData();
    expect(data.flagsCollection.isEnabled, Tristate.isFalse);
    expect(data.hasAction(SemanticsAction.increase), isFalse);
    semantics.dispose();
  });

  testWidgets('reduced motion shows the ring and bubble without animating', (
    tester,
  ) async {
    for (final reduced in [false, true]) {
      await pump(
        tester,
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Slider(value: 50, onChanged: (_) {}, semanticLabel: 'volume'),
        ),
      );
      final duration = reduced ? Duration.zero : IdsMotion.fast;
      expect(
        tester
            .widget<AnimatedContainer>(find.byType(AnimatedContainer))
            .duration,
        duration,
        reason: 'reduced $reduced',
      );
      expect(
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).duration,
        duration,
        reason: 'reduced $reduced',
      );
    }
  });

  testWidgets('a quick tap commits what the parent kept, not what it sent', (
    tester,
  ) async {
    const most = 60.0;
    var value = 50.0;
    final ends = <double>[];
    await pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => Slider(
          value: value,
          semanticLabel: 'capped',
          onChanged: (next) => setState(() => value = next.clamp(0, most)),
          onChangeEnd: ends.add,
        ),
      ),
    );
    await tester.tapAt(at(tester, 0.8));
    await tester.pump();
    expect(ends, [most]);
    await tester.tapAt(at(tester, 0.9));
    await tester.pump();
    expect(ends, [most]);
  });

  testWidgets('a quick tap ends through the callback its change built', (
    tester,
  ) async {
    var draft = 50.0;
    final draftsTheEndSaw = <double>[];
    await pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) {
          final built = draft;
          return Slider(
            value: built,
            semanticLabel: 'draft',
            onChanged: (next) => setState(() => draft = next),
            onChangeEnd: (_) => draftsTheEndSaw.add(built),
          );
        },
      ),
    );
    await tester.tapAt(at(tester, 0.8));
    await tester.pump();
    expect(draftsTheEndSaw, [80]);
  });

  testWidgets('turning read only mid drag stops the drag', (tester) async {
    var locked = false;
    final changes = <double>[];
    await pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => Slider(
          value: 50,
          readOnly: locked,
          semanticLabel: 'lock',
          onChanged: (value) {
            changes.add(value);
            setState(() => locked = true);
          },
        ),
      ),
    );
    final gesture = await tester.startGesture(at(tester, 0.5));
    await gesture.moveTo(at(tester, 0.7));
    await tester.pump();
    await gesture.moveTo(at(tester, 0.9));
    await gesture.up();
    await tester.pump();
    expect(changes, [70]);
  });

  testWidgets('a key released mid drag leaves the commit to the pointer', (
    tester,
  ) async {
    final ends = <double>[];
    await pump(tester, Volume(ends: ends));
    final gesture = await tester.startGesture(at(tester, 0.5));
    await gesture.moveTo(at(tester, 0.7));
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(ends, isEmpty);
    await gesture.moveTo(at(tester, 0.8));
    await gesture.up();
    await tester.pump();
    expect(ends, [80]);
  });

  testWidgets('a range that becomes one value mid drag drops the drag', (
    tester,
  ) async {
    var range = true;
    final ends = <Object>[];
    await pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => range
            ? Slider.range(
                values: const RangeValues(20, 70),
                semanticLabel: 'swap',
                onChanged: (_) => setState(() => range = false),
                onChangeEnd: ends.add,
              )
            : Slider(
                value: 20,
                semanticLabel: 'swap',
                onChanged: (_) {},
                onChangeEnd: ends.add,
              ),
      ),
    );
    final gesture = await tester.startGesture(at(tester, 0.7));
    await gesture.moveTo(at(tester, 0.8));
    await tester.pump();
    await gesture.moveTo(at(tester, 0.9));
    await gesture.up();
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(ends, isEmpty);
  });

  testWidgets('awkward steps stay exact and their ticks stay few', (
    tester,
  ) async {
    final changes = <double>[];
    for (final (max, step, key, landsOn) in [
      (0.000001, 0.0000001, LogicalKeyboardKey.arrowRight, 0.0000001),
      (1e-20, 1e-21, LogicalKeyboardKey.arrowRight, 1e-21),
      (10.4, 6.0, LogicalKeyboardKey.end, 10.4),
    ]) {
      await pump(
        tester,
        Slider(
          key: ValueKey(step),
          value: 0,
          max: max,
          step: step,
          semanticLabel: 'awkward',
          onChanged: changes.add,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(key);
      expect(changes.last, landsOn, reason: 'step $step');
    }

    final ranges = <RangeValues>[];
    for (final start in [0.2, 0.1]) {
      await pump(
        tester,
        Slider.range(
          key: ValueKey(start),
          values: RangeValues(start, 0.3),
          max: 1,
          step: 0.1,
          minStepsBetweenThumbs: 1,
          semanticLabel: 'gap',
          onChanged: ranges.add,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    }
    expect(ranges, [const RangeValues(0.2, 0.3)]);

    await pump(
      tester,
      Slider(
        value: 0,
        step: 0.000001,
        semanticLabel: 'dense',
        onChanged: (_) {},
        marks: const SliderMarks(),
      ),
    );
    expect(
      find.byType(SliderMark).evaluate().length,
      inInclusiveRange(_width, 2 * _width + 1),
    );
  });

  testWidgets('a step too fine to count leaves the value where it is', (
    tester,
  ) async {
    for (final step in [1e-20, 1e-310]) {
      final changes = <double>[];
      await pump(
        tester,
        Slider(
          key: ValueKey(step),
          value: 0.5,
          max: 1,
          step: step,
          semanticLabel: 'fine',
          onChanged: changes.add,
        ),
      );
      expect(tester.takeException(), isNull, reason: 'step $step');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(changes, isEmpty, reason: 'step $step');
    }
  });
}
