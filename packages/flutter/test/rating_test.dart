import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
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
}
