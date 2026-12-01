import 'package:flutter/gestures.dart';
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
    this.changes,
    this.ends,
  });

  final double initial;
  final double step;
  final bool enabled;
  final bool readOnly;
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
  const Price({super.key, this.changes});

  final List<RangeValues>? changes;

  @override
  State<Price> createState() => _PriceState();
}

class _PriceState extends State<Price> {
  var _values = const RangeValues(20, 70);

  @override
  Widget build(BuildContext context) => Slider.range(
    values: _values,
    semanticLabel: 'price',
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

  testWidgets('read only focuses but keeps the value', (tester) async {
    final changes = <double>[];
    await pump(tester, Volume(readOnly: true, changes: changes));
    await tester.tapAt(at(tester, 0.8));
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
}
