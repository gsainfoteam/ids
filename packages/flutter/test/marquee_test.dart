import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart' hide IconButton;
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';

import 'test_theme.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool reduceMotion = false,
  double width = 300,
  double height = 120,
}) => tester.pumpWidget(
  MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: MaterialApp(
      home: IdsProvider(
        theme: testTheme,
        locale: IdsLocale.en,
        child: Material(
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: width, height: height, child: child),
          ),
        ),
      ),
    ),
  ),
);

List<Widget> get _items => const [Text('Alpha'), Text('Beta'), Text('Gamma')];

double _offset(WidgetTester tester) => tester
    .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
    .controller!
    .offset;

void main() {
  testWidgets('the content repeats once so the loop has no gap', (
    tester,
  ) async {
    await _pump(tester, Marquee(semanticLabel: 'Partners', children: _items));
    await tester.pump();
    expect(find.text('Alpha'), findsNWidgets(2));
  });

  testWidgets('it moves at the named speed in pixels per second', (
    tester,
  ) async {
    await _pump(tester, Marquee(semanticLabel: 'Partners', children: _items));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final start = _offset(tester);
    await tester.pump(const Duration(seconds: 2));
    expect(_offset(tester) - start, closeTo(100, 8));
  });

  testWidgets('speed names and a number pick the pace', (tester) async {
    for (final (marquee, expected) in [
      (
        Marquee(
          semanticLabel: 'Partners',
          speed: MarqueeSpeed.fast,
          children: _items,
        ),
        200.0,
      ),
      (
        Marquee(
          semanticLabel: 'Partners',
          pixelsPerSecond: 20,
          children: _items,
        ),
        40.0,
      ),
    ]) {
      await _pump(tester, marquee);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      final start = _offset(tester);
      await tester.pump(const Duration(seconds: 2));
      expect(_offset(tester) - start, closeTo(expected, 12));
    }
  });

  testWidgets('end runs the other way and wraps without a jump', (
    tester,
  ) async {
    await _pump(
      tester,
      Marquee(
        semanticLabel: 'Partners',
        direction: MarqueeDirection.end,
        children: _items,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final start = _offset(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(_offset(tester), lessThan(start));
  });

  testWidgets('a vertical marquee scrolls up the column', (tester) async {
    await _pump(
      tester,
      Marquee(
        semanticLabel: 'News',
        direction: MarqueeDirection.up,
        children: _items,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final scroll = tester.widget<SingleChildScrollView>(
      find.byType(SingleChildScrollView),
    );
    expect(scroll.scrollDirection, Axis.vertical);
    final start = _offset(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(_offset(tester), greaterThan(start));
  });

  testWidgets('hovering pauses and leaving resumes', (tester) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: const Offset(900, 900));
    await _pump(tester, Marquee(semanticLabel: 'Partners', children: _items));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await mouse.moveTo(tester.getCenter(find.byType(Marquee)));
    await tester.pump();
    await tester.pump();
    final held = _offset(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(_offset(tester), held);
    await mouse.moveTo(const Offset(900, 900));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(seconds: 1));
    expect(_offset(tester), greaterThan(held));
  });

  testWidgets('playing false holds still and the pause part toggles it', (
    tester,
  ) async {
    final changes = <bool>[];
    await _pump(
      tester,
      Marquee(
        semanticLabel: 'Partners',
        onPlayingChange: changes.add,
        children: [..._items, const MarqueePause()],
      ),
    );
    await tester.pump();
    await tester.tap(find.byIcon(Icons.pause));
    await tester.pump();
    expect(changes, [false]);
    await tester.pump();
    final held = _offset(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(_offset(tester), held);
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pump();
    expect(changes, [false, true]);
  });

  testWidgets('a controlled playing follows the parent only', (tester) async {
    final changes = <bool>[];
    await _pump(
      tester,
      Marquee(
        semanticLabel: 'Partners',
        playing: true,
        onPlayingChange: changes.add,
        children: [..._items, const MarqueePause()],
      ),
    );
    await tester.pump();
    await tester.tap(find.byIcon(Icons.pause));
    await tester.pump();
    expect(changes, [false]);
    expect(find.byIcon(Icons.pause), findsOneWidget);
  });

  testWidgets('the pause button is named and pressed while paused', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      Marquee(
        semanticLabel: 'Partners',
        defaultPlaying: false,
        children: [..._items, const MarqueePause()],
      ),
    );
    await tester.pump();
    final messages = IdsProvider.of(
      tester.element(find.byType(Marquee)),
    ).messages;
    final pause = find.semantics
        .byLabel(messages.commonPause)
        .evaluate()
        .single;
    expect(pause.getSemanticsData().flagsCollection.isToggled, Tristate.isTrue);
    expect(find.semantics.byLabel('Partners'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the repeated copy is hidden from assistive technology', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, Marquee(semanticLabel: 'Partners', children: _items));
    await tester.pump();
    final labels = find.semantics.byLabel(RegExp('Alpha')).evaluate();
    expect(labels, hasLength(1));
    semantics.dispose();
  });

  testWidgets('with reduced motion nothing moves and the pause part is gone', (
    tester,
  ) async {
    await _pump(
      tester,
      Marquee(
        semanticLabel: 'Partners',
        children: [..._items, const MarqueePause()],
      ),
      reduceMotion: true,
    );
    await tester.pump();
    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.byIcon(Icons.pause), findsNothing);
  });

  testWidgets('fade masks the edges and plain does not', (tester) async {
    await _pump(tester, Marquee(semanticLabel: 'Partners', children: _items));
    expect(find.byType(ShaderMask), findsOneWidget);
    await _pump(
      tester,
      Marquee(
        semanticLabel: 'Partners',
        variant: MarqueeVariant.plain,
        children: _items,
      ),
    );
    expect(find.byType(ShaderMask), findsNothing);
  });

  testWidgets('a few short items still fill the width before they loop', (
    tester,
  ) async {
    await _pump(
      tester,
      Marquee(semanticLabel: 'Partners', children: const [Text('A')]),
    );
    await tester.pump();
    final first = tester.getTopLeft(find.text('A').first).dx;
    final second = tester.getTopLeft(find.text('A').last).dx;
    expect(second - first, greaterThanOrEqualTo(300));
  });
}
