import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide Table, TableCell, TableRow;
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';
import 'package:ids_flutter/src/components/scroll_area/scroll_area_edges.dart';

import 'test_theme.dart';

Widget lines(int count) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    for (var index = 0; index < count; index++)
      SizedBox(height: 20, child: Text('line $index')),
  ],
);

Widget grid() => SizedBox(width: 600, child: lines(20));

Future<void> pump(
  WidgetTester tester,
  Widget area, {
  TextDirection direction = TextDirection.ltr,
  IdsTheme theme = testTheme,
  bool reduced = false,
  Size size = const Size(200, 100),
}) async {
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFFFFFFFF),
      builder: (context, _) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
        child: Directionality(
          textDirection: direction,
          child: IdsProvider(
            theme: theme,
            child: FocusScope(
              autofocus: true,
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: size.width,
                  height: size.height,
                  child: area,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

Finder bar(Axis axis) => find.byKey(ValueKey(axis));

Finder _boxes(Axis axis) =>
    find.descendant(of: bar(axis), matching: find.byType(AnimatedContainer));

Rect trackOf(WidgetTester tester, Axis axis) =>
    tester.getRect(_boxes(axis).first);

Rect thumbOf(WidgetTester tester, Axis axis) =>
    tester.getRect(_boxes(axis).at(1));

Color? colorOf(WidgetTester tester, Finder box) =>
    ((tester.widget<AnimatedContainer>(box).decoration) as ShapeDecoration)
        .color;

double opacityOf(WidgetTester tester, Axis axis) => tester
    .widget<AnimatedOpacity>(
      find.descendant(of: bar(axis), matching: find.byType(AnimatedOpacity)),
    )
    .opacity;

Future<TestGesture> mouseAt(WidgetTester tester, Offset location) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(mouse.removePointer);
  await mouse.addPointer(location: location);
  await tester.pump();
  return mouse;
}

Future<List<String>> warningsOf(Future<void> Function() run) async {
  final printed = <String>[];
  final original = debugPrint;
  debugPrint = (message, {wrapWidth}) => printed.add(message ?? '');
  try {
    await run();
  } finally {
    debugPrint = original;
  }
  return printed.where((line) => line.startsWith('[IDS]')).toList();
}

void main() {
  testWidgets('scrolls the content with the platform', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pump(tester, ScrollArea(controller: controller, child: lines(20)));
    await tester.drag(find.text('line 0'), const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(controller.offset, 60);
  });

  testWidgets('hover shows the bar while the pointer is over it', (
    tester,
  ) async {
    await pump(tester, ScrollArea(child: lines(20)));
    expect(opacityOf(tester, Axis.vertical), 0);
    final mouse = await mouseAt(tester, const Offset(50, 50));
    expect(opacityOf(tester, Axis.vertical), 1);

    await mouse.moveTo(const Offset(500, 500));
    await tester.pump(const Duration(milliseconds: 299));
    expect(opacityOf(tester, Axis.vertical), 1);
    await tester.pump(const Duration(milliseconds: 2));
    expect(opacityOf(tester, Axis.vertical), 0);
  });

  testWidgets('scrolling shows the bar until it settles', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pump(tester, ScrollArea(controller: controller, child: lines(20)));
    controller.jumpTo(40);
    await tester.pump();
    expect(opacityOf(tester, Axis.vertical), 1);
    await tester.pump(const Duration(milliseconds: 790));
    expect(opacityOf(tester, Axis.vertical), 1);
    await tester.pump(const Duration(milliseconds: 20));
    expect(opacityOf(tester, Axis.vertical), 0);
  });

  testWidgets('reduced motion hides without the wait', (tester) async {
    await pump(tester, ScrollArea(child: lines(20)), reduced: true);
    final mouse = await mouseAt(tester, const Offset(50, 50));
    expect(opacityOf(tester, Axis.vertical), 1);
    await mouse.moveTo(const Offset(500, 500));
    await tester.pump();
    expect(opacityOf(tester, Axis.vertical), 0);
  });

  testWidgets('auto shows while it overflows, none draws nothing', (
    tester,
  ) async {
    await pump(
      tester,
      ScrollArea(variant: ScrollAreaVariant.auto, child: lines(20)),
    );
    expect(opacityOf(tester, Axis.vertical), 1);
    expect(colorOf(tester, _boxes(Axis.vertical).first)!.a, 0);

    await pump(
      tester,
      ScrollArea(variant: ScrollAreaVariant.auto, child: lines(2)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(opacityOf(tester, Axis.vertical), 0);

    await pump(
      tester,
      ScrollArea(variant: ScrollAreaVariant.none, child: lines(20)),
    );
    expect(bar(Axis.vertical), findsNothing);
  });

  testWidgets('always keeps the track without overflow', (tester) async {
    await pump(
      tester,
      ScrollArea(variant: ScrollAreaVariant.always, child: lines(2)),
    );
    expect(opacityOf(tester, Axis.vertical), 1);
    expect(_boxes(Axis.vertical), findsOne);
    final ids = IdsProvider.of(tester.element(bar(Axis.vertical)));
    expect(
      colorOf(tester, _boxes(Axis.vertical).first),
      ids.colors.bgNeutralSoft.withValues(
        alpha: ids.colors.bgNeutralSoft.a / 2,
      ),
    );
  });

  testWidgets('the bar is a pill 2px off the side, 8 or 6 wide', (
    tester,
  ) async {
    await pump(
      tester,
      ScrollArea(variant: ScrollAreaVariant.always, child: lines(20)),
    );
    expect(
      trackOf(tester, Axis.vertical),
      const Rect.fromLTRB(190, 2, 198, 98),
    );

    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.always,
        size: IdsSize.tiny,
        child: lines(20),
      ),
    );
    await tester.pumpAndSettle();
    expect(trackOf(tester, Axis.vertical).width, 6);

    await pump(
      tester,
      ScrollArea(variant: ScrollAreaVariant.always, child: lines(20)),
      theme: scaledTheme,
    );
    await tester.pumpAndSettle();
    expect(trackOf(tester, Axis.vertical).width, 12);
  });

  testWidgets('hovering the bar grows it 2px toward the content', (
    tester,
  ) async {
    await pump(tester, ScrollArea(child: lines(20)));
    await mouseAt(tester, const Offset(194, 50));
    await tester.pumpAndSettle();
    final track = trackOf(tester, Axis.vertical);
    expect(track.width, 10);
    expect(track.right, 198);
    final ids = IdsProvider.of(tester.element(bar(Axis.vertical)));
    expect(
      colorOf(tester, _boxes(Axis.vertical).first),
      ids.colors.bgNeutralSoft.withValues(
        alpha: ids.colors.bgNeutralSoft.a / 2,
      ),
    );
  });

  testWidgets('the thumb shows its share and keeps 20px at least', (
    tester,
  ) async {
    await pump(
      tester,
      ScrollArea(variant: ScrollAreaVariant.always, child: lines(20)),
    );
    expect(
      thumbOf(tester, Axis.vertical).height,
      closeTo(96 * 100 / 400, 0.01),
    );

    await pump(
      tester,
      ScrollArea(variant: ScrollAreaVariant.always, child: lines(400)),
    );
    expect(thumbOf(tester, Axis.vertical).height, 20);
  });

  testWidgets('thumb colours follow hover and drag', (tester) async {
    await pump(
      tester,
      ScrollArea(variant: ScrollAreaVariant.always, child: lines(20)),
    );
    final colors = IdsProvider.of(tester.element(bar(Axis.vertical))).colors;
    final thumb = _boxes(Axis.vertical).at(1);
    expect(
      colorOf(tester, thumb),
      colors.borderNeutralStrong.withValues(
        alpha: colors.borderNeutralStrong.a * 0.6,
      ),
    );
    final mouse = await mouseAt(
      tester,
      tester.getCenter(_boxes(Axis.vertical).at(1)),
    );
    expect(colorOf(tester, thumb), colors.borderNeutralStrong);
    await mouse.down(tester.getCenter(_boxes(Axis.vertical).at(1)));
    await tester.pump();
    expect(colorOf(tester, thumb), colors.textNeutral);
    await mouse.up();
  });

  testWidgets('dragging the thumb scrolls by the content ratio', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.always,
        controller: controller,
        child: lines(20),
      ),
    );
    final travel = 96 - thumbOf(tester, Axis.vertical).height;
    final mouse = await mouseAt(
      tester,
      tester.getCenter(_boxes(Axis.vertical).at(1)),
    );
    await mouse.down(tester.getCenter(_boxes(Axis.vertical).at(1)));
    await mouse.moveBy(const Offset(-150, 12));
    await tester.pump();
    expect(controller.offset, closeTo(12 * 300 / travel, 0.01));
    await mouse.up();
  });

  testWidgets('pressing the track pages 87.5% of the view at once', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.always,
        controller: controller,
        child: lines(20),
      ),
    );
    final mouse = await mouseAt(tester, const Offset(194, 90));
    await mouse.down(const Offset(194, 90));
    await tester.pump();
    expect(controller.offset, 87.5);
    await mouse.up();
    await tester.pump();

    await mouse.down(const Offset(194, 4));
    await tester.pump();
    expect(controller.offset, 0);
    await mouse.up();
  });

  testWidgets('a touch held on the thumb grabs it within 48px', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.always,
        controller: controller,
        child: lines(20),
      ),
    );
    final thumb = thumbOf(tester, Axis.vertical);
    final touch = await tester.startGesture(
      Offset(thumb.center.dx - 18, thumb.center.dy),
    );
    await tester.pump(const Duration(milliseconds: 110));
    final colors = IdsProvider.of(tester.element(bar(Axis.vertical))).colors;
    expect(colorOf(tester, _boxes(Axis.vertical).at(1)), colors.textNeutral);
    await touch.moveBy(const Offset(0, 20));
    await tester.pump();
    final travel = 96 - thumb.height;
    expect(controller.offset, closeTo(20 * 300 / travel, 0.01));
    await touch.up();
  });

  testWidgets('a swipe that starts on the thumb scrolls the content', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.always,
        controller: controller,
        child: SizedBox(width: 200, child: lines(20)),
      ),
    );
    final thumb = thumbOf(tester, Axis.vertical);
    await tester.dragFrom(
      Offset(thumb.center.dx - 18, thumb.bottom + 10),
      const Offset(0, -60),
    );
    await tester.pumpAndSettle();
    expect(controller.offset, 40);

    await tester.dragFrom(Offset(thumb.center.dx, 60), const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(controller.offset, 100);
  });

  testWidgets('a touch on the bar reaches the content, a click does not', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    var pressed = 0;
    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.always,
        controller: controller,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => pressed++,
          child: SizedBox(width: 200, child: lines(20)),
        ),
      ),
    );
    await tester.tapAt(const Offset(194, 90));
    await tester.pump();
    expect(pressed, 1);
    expect(controller.offset, 0);

    final mouse = await mouseAt(tester, const Offset(194, 90));
    await mouse.down(const Offset(194, 90));
    await mouse.up();
    await tester.pump();
    expect(pressed, 1);
    expect(controller.offset, 87.5);
  });

  testWidgets('both draws two bars that leave each other room', (tester) async {
    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.always,
        orientation: ScrollAreaOrientation.both,
        child: grid(),
      ),
    );
    expect(find.byType(SingleChildScrollView), findsNWidgets(2));
    expect(
      trackOf(tester, Axis.vertical),
      const Rect.fromLTRB(190, 2, 198, 90),
    );
    expect(
      trackOf(tester, Axis.horizontal),
      const Rect.fromLTRB(2, 90, 190, 98),
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is ShapeDecoration &&
            (widget.decoration as ShapeDecoration).shape is CircleBorder,
      ),
      findsOne,
    );
  });

  testWidgets('declaration order places the bars', (tester) async {
    Widget area() => ScrollArea(
      variant: ScrollAreaVariant.always,
      children: [
        const ScrollAreaScrollbar(orientation: Axis.vertical),
        const ScrollAreaScrollbar(orientation: Axis.horizontal),
        grid(),
      ],
    );

    await pump(tester, area());
    expect(find.byType(SingleChildScrollView), findsNWidgets(2));
    expect(trackOf(tester, Axis.vertical).left, 2);
    expect(trackOf(tester, Axis.horizontal).top, 2);

    await pump(tester, area(), direction: TextDirection.rtl);
    expect(trackOf(tester, Axis.vertical).right, 198);

    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.always,
        children: const [
          SizedBox(width: 600, height: 50),
          ScrollAreaScrollbar(orientation: Axis.horizontal),
        ],
      ),
    );
    expect(find.byType(SingleChildScrollView), findsOne);
    expect(bar(Axis.vertical), findsNothing);
    expect(trackOf(tester, Axis.horizontal).bottom, 98);
  });

  testWidgets('rtl starts the horizontal thumb from the right', (tester) async {
    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.always,
        orientation: ScrollAreaOrientation.horizontal,
        child: const SizedBox(width: 800, height: 50),
      ),
      direction: TextDirection.rtl,
    );
    expect(
      thumbOf(tester, Axis.horizontal).right,
      trackOf(tester, Axis.horizontal).right,
    );
  });

  testWidgets('bar ends clear a rounded container corner', (tester) async {
    Widget area() => ScrollAreaContainerCorners(
      top: 16,
      bottom: 16,
      border: 1,
      child: ScrollArea(variant: ScrollAreaVariant.always, child: lines(20)),
    );

    await pump(tester, area());
    expect(trackOf(tester, Axis.vertical).top, closeTo(9.517, 0.01));

    await pump(
      tester,
      area(),
      theme: const IdsTheme(
        primary: IdsThemeColor.seed(Color(0xFF155DFC)),
        cornerShape: IdsCornerShape.squircle,
      ),
    );
    expect(trackOf(tester, Axis.vertical).top, closeTo(4.81, 0.01));
  });

  testWidgets('content in the corner keeps the bars off it', (tester) async {
    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.none,
        children: [
          lines(20),
          const ScrollAreaCorner(
            child: SizedBox(key: Key('grip'), width: 16, height: 16),
          ),
        ],
      ),
    );
    expect(
      tester.getRect(find.byKey(const Key('grip'))).bottomRight,
      const Offset(200, 100),
    );

    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.always,
        children: [
          lines(20),
          const ScrollAreaCorner(child: SizedBox(width: 16, height: 16)),
        ],
      ),
    );
    await tester.pump();
    expect(trackOf(tester, Axis.vertical).bottom, 100 - 18);
  });

  testWidgets('a pinned header pushes the bar and thumb down', (tester) async {
    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.always,
        child: Column(
          children: [
            const ScrollAreaPinned(
              edge: ScrollAreaPinnedEdge.top,
              child: SizedBox(height: 40, width: 100),
            ),
            lines(5),
          ],
        ),
      ),
    );
    await tester.pump();
    expect(trackOf(tester, Axis.vertical).top, 42);
    final track = trackOf(tester, Axis.vertical).height;
    expect(
      thumbOf(tester, Axis.vertical).height,
      closeTo(track * 60 / 100, 0.01),
    );
  });

  testWidgets('a viewport takes the app list and its controller', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.always,
        children: [
          ScrollAreaViewport(
            child: ListView.builder(
              controller: controller,
              itemCount: 20,
              itemExtent: 20,
              itemBuilder: (context, index) => Text('row $index'),
            ),
          ),
        ],
      ),
    );
    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(
      thumbOf(tester, Axis.vertical).height,
      closeTo(96 * 100 / 400, 0.01),
    );
    final mouse = await mouseAt(tester, const Offset(194, 90));
    await mouse.down(const Offset(194, 90));
    await tester.pump();
    expect(controller.offset, 87.5);
    await mouse.up();
  });

  testWidgets('the wheel stops at an edge only where the area scrolls', (
    tester,
  ) async {
    final outer = ScrollController();
    addTearDown(outer.dispose);
    Widget page(Widget area) => ListView(
      controller: outer,
      children: [
        SizedBox(height: 100, child: area),
        const SizedBox(height: 1000),
      ],
    );

    await pump(
      tester,
      page(ScrollArea(child: lines(20))),
      size: const Size(200, 300),
    );
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(pointer.hover(const Offset(50, 50)));
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 1000)));
    await tester.pump();
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 50)));
    await tester.pump();
    expect(outer.offset, 0);

    await pump(
      tester,
      page(
        ScrollArea(
          orientation: ScrollAreaOrientation.horizontal,
          child: const SizedBox(width: 800, height: 50),
        ),
      ),
      size: const Size(200, 300),
    );
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 50)));
    await tester.pump();
    expect(outer.offset, 50);
  });

  testWidgets('desktop gets no second platform bar', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    try {
      await pump(
        tester,
        ScrollArea(
          variant: ScrollAreaVariant.always,
          children: [
            ScrollAreaViewport(child: ListView(children: [lines(20)])),
          ],
        ),
      );
      expect(find.byType(RawScrollbar), findsNothing);
      await pump(tester, ScrollArea(child: lines(20)));
      expect(find.byType(RawScrollbar), findsNothing);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('android draws no overscroll glow', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      await pump(tester, ScrollArea(child: lines(20)));
      expect(find.byType(GlowingOverscrollIndicator), findsNothing);
      expect(find.byType(StretchingOverscrollIndicator), findsNothing);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('fade masks only the axes asked for', (tester) async {
    await pump(tester, ScrollArea(fade: ScrollAreaFade.y, child: lines(20)));
    expect(find.byType(ShaderMask), findsOne);

    await pump(tester, ScrollArea(fade: ScrollAreaFade.x, child: lines(20)));
    expect(find.byType(ShaderMask), findsNothing);

    await pump(
      tester,
      ScrollArea(
        fade: ScrollAreaFade.both,
        orientation: ScrollAreaOrientation.both,
        child: grid(),
      ),
    );
    expect(find.byType(ShaderMask), findsNWidgets(2));

    await pump(tester, ScrollArea(child: lines(20)));
    expect(find.byType(ShaderMask), findsNothing);
  });

  testWidgets('long text with nothing to focus becomes a Tab stop', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pump(
      tester,
      ScrollArea(
        fade: ScrollAreaFade.y,
        controller: controller,
        child: lines(40),
      ),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final focused = FocusManager.instance.primaryFocus!;
    expect(focused.debugLabel, 'ScrollArea');
    final ring = tester.widgetList<DecoratedBox>(
      find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.position == DecorationPosition.foreground,
      ),
    );
    expect(
      ring.any(
        (box) =>
            ((box.decoration as ShapeDecoration).shape as OutlinedBorder)
                .side
                .width ==
            3,
      ),
      isTrue,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    expect(controller.offset, 50);
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    expect(controller.offset, 50 + 87.5);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    expect(controller.offset, 700);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    expect(controller.offset, 0);
  });

  testWidgets('content that takes focus keeps the area out of Tab', (
    tester,
  ) async {
    await pump(
      tester,
      ScrollArea(
        child: Column(
          children: [
            Focus(debugLabel: 'inside', child: const SizedBox(height: 20)),
            lines(20),
          ],
        ),
      ),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'inside');

    await pump(tester, ScrollArea(child: lines(2)));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.debugLabel, isNot('ScrollArea'));
  });

  testWidgets('keyboard focus stops clear of the fade', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pump(
      tester,
      ScrollArea(
        fade: ScrollAreaFade.y,
        controller: controller,
        child: Column(
          children: [
            for (var index = 0; index < 12; index++)
              Focus(
                debugLabel: 'item $index',
                child: const SizedBox(height: 30),
              ),
          ],
        ),
      ),
    );
    for (var index = 0; index < 5; index++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    final focused = FocusManager.instance.primaryFocus!;
    expect(focused.debugLabel, 'item 4');
    final rect = tester.getRect(
      find.byWidgetPredicate(
        (widget) => widget is Focus && widget.debugLabel == 'item 4',
      ),
    );
    expect(rect.bottom, lessThanOrEqualTo(100 - 24 + 0.01));
  });

  testWidgets('semanticLabel names the area as a region', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, ScrollArea(semanticLabel: 'Terms', child: lines(20)));
    final data = tester
        .getSemantics(find.byType(ScrollArea))
        .getSemanticsData();
    expect(data.label, 'Terms');
    expect(data.role, SemanticsRole.region);
    semantics.dispose();
  });

  testWidgets('development warnings', (tester) async {
    final warnings = await warningsOf(() async {
      await pump(
        tester,
        ScrollArea(
          children: [
            lines(20),
            const ScrollAreaScrollbar(),
            const ScrollAreaScrollbar(),
          ],
        ),
      );
      await pump(tester, const ScrollAreaScrollbar());
      await pump(tester, const ScrollAreaCorner());
    });
    expect(warnings, [
      contains('two ScrollAreaScrollbars'),
      contains('ScrollAreaScrollbar draws only'),
      contains('ScrollAreaCorner draws only'),
    ]);
  });

  testWidgets('a horizontal area takes the controller', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pump(
      tester,
      ScrollArea(
        orientation: ScrollAreaOrientation.horizontal,
        controller: controller,
        child: const SizedBox(width: 600, height: 50),
      ),
    );
    expect(controller.hasClients, isTrue);
  });

  testWidgets('the child keeps its state through fade and variant changes', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    Widget area({
      ScrollAreaFade? fade = ScrollAreaFade.y,
      ScrollAreaVariant? variant,
    }) => ScrollArea(
      fade: fade,
      variant: variant ?? ScrollAreaVariant.hover,
      controller: controller,
      child: lines(20),
    );
    await pump(tester, area());
    final element = tester.element(find.text('line 0'));
    controller.jumpTo(60);
    await pump(tester, area(fade: null, variant: ScrollAreaVariant.none));
    await pump(tester, area(variant: ScrollAreaVariant.always));
    expect(tester.element(find.text('line 0')), same(element));
    expect(controller.offset, 60);
  });

  testWidgets('a table frame hands its corner to the scroll area', (
    tester,
  ) async {
    await pump(
      tester,
      ScrollAreaContainerCorners(
        top: 16,
        bottom: 0,
        border: 1,
        child: ScrollArea(variant: ScrollAreaVariant.always, child: lines(20)),
      ),
    );
    expect(trackOf(tester, Axis.vertical).top, closeTo(9.517, 0.01));
    expect(trackOf(tester, Axis.vertical).bottom, 98);
  });

  testWidgets('a pinned edge survives the ring and a fade change', (
    tester,
  ) async {
    Widget area(ScrollAreaFade? fade) => ScrollArea(
      variant: ScrollAreaVariant.always,
      fade: fade,
      child: Column(
        children: [
          const ScrollAreaPinned(
            edge: ScrollAreaPinnedEdge.top,
            child: SizedBox(height: 40, width: 100),
          ),
          lines(20),
        ],
      ),
    );
    await pump(tester, area(ScrollAreaFade.y));
    await tester.pump();
    expect(trackOf(tester, Axis.vertical).top, 42);
    final element = tester.element(find.text('line 0'));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'ScrollArea');
    expect(tester.element(find.text('line 0')), same(element));
    expect(trackOf(tester, Axis.vertical).top, 42);

    await pump(tester, area(null));
    await tester.pump();
    expect(trackOf(tester, Axis.vertical).top, 42);
  });

  testWidgets('a reversed list draws and drives its bar from the bottom', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.always,
        children: [
          ScrollAreaViewport(
            child: ListView.builder(
              controller: controller,
              reverse: true,
              itemCount: 20,
              itemExtent: 20,
              itemBuilder: (context, index) => Text('row $index'),
            ),
          ),
        ],
      ),
    );
    expect(
      thumbOf(tester, Axis.vertical).bottom,
      trackOf(tester, Axis.vertical).bottom,
    );
    final mouse = await mouseAt(tester, const Offset(194, 10));
    await mouse.down(const Offset(194, 10));
    await tester.pump();
    expect(controller.offset, 87.5);
    await mouse.up();
    await tester.pump();
    expect(
      thumbOf(tester, Axis.vertical).bottom,
      lessThan(trackOf(tester, Axis.vertical).bottom),
    );
  });

  testWidgets('a mouse click does not move the content off the fade', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    try {
      final controller = ScrollController(initialScrollOffset: 50);
      addTearDown(controller.dispose);
      final nodes = [for (var index = 0; index < 12; index++) FocusNode()];
      addTearDown(() {
        for (final node in nodes) {
          node.dispose();
        }
      });
      await pump(
        tester,
        ScrollArea(
          fade: ScrollAreaFade.y,
          controller: controller,
          child: Column(
            children: [
              for (final node in nodes)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: node.requestFocus,
                  child: Focus(
                    focusNode: node,
                    child: const SizedBox(height: 30, width: 200),
                  ),
                ),
            ],
          ),
        ),
      );
      final mouse = await mouseAt(tester, const Offset(50, 85));
      await mouse.down(const Offset(50, 85));
      await mouse.up();
      await tester.pump();
      expect(nodes.any((node) => node.hasPrimaryFocus), isTrue);
      expect(controller.offset, 50);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('a viewport whose list goes away drops its bar', (tester) async {
    Widget area(Widget child) => ScrollArea(
      variant: ScrollAreaVariant.always,
      children: [ScrollAreaViewport(child: child)],
    );
    await pump(tester, area(ListView(children: [lines(20)])));
    expect(_boxes(Axis.vertical), findsNWidgets(2));
    await pump(tester, area(const SizedBox.expand()));
    await tester.pump();
    expect(_boxes(Axis.vertical), findsOne);
    final mouse = await mouseAt(tester, const Offset(194, 90));
    await mouse.down(const Offset(194, 90));
    await mouse.up();
    expect(tester.takeException(), isNull);
  });

  testWidgets('switching to both keeps the vertical thumb', (tester) async {
    Widget area(ScrollAreaOrientation orientation) => ScrollArea(
      variant: ScrollAreaVariant.always,
      orientation: orientation,
      child: grid(),
    );
    await pump(tester, area(ScrollAreaOrientation.vertical));
    expect(_boxes(Axis.vertical), findsNWidgets(2));
    await pump(tester, area(ScrollAreaOrientation.both));
    expect(_boxes(Axis.vertical), findsNWidgets(2));
    expect(_boxes(Axis.horizontal), findsNWidgets(2));
    await pump(tester, area(ScrollAreaOrientation.vertical));
    expect(_boxes(Axis.vertical), findsNWidgets(2));
  });

  testWidgets('the wheel over a bar scrolls its axis', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.always,
        controller: controller,
        child: lines(20),
      ),
    );
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(pointer.hover(const Offset(194, 50)));
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 40)));
    await tester.pump();
    expect(controller.offset, 40);
  });

  testWidgets('a thumb drag keeps an outer drag from moving', (tester) async {
    var outer = 0.0;
    await pump(
      tester,
      GestureDetector(
        onVerticalDragUpdate: (details) => outer += details.delta.dy,
        child: ScrollArea(variant: ScrollAreaVariant.always, child: lines(20)),
      ),
    );
    final thumb = tester.getCenter(_boxes(Axis.vertical).at(1));
    final mouse = await mouseAt(tester, thumb);
    await mouse.down(thumb);
    await mouse.moveBy(const Offset(0, 30));
    await mouse.up();
    await tester.pump();
    expect(outer, 0);
  });

  testWidgets('a nested scroll area does not take the outer corner', (
    tester,
  ) async {
    await pump(
      tester,
      ScrollAreaContainerCorners(
        top: 16,
        bottom: 16,
        border: 1,
        child: ScrollArea(
          variant: ScrollAreaVariant.none,
          child: SizedBox(
            height: 300,
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 200,
                height: 100,
                child: ScrollArea(
                  variant: ScrollAreaVariant.always,
                  child: lines(20),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(trackOf(tester, Axis.vertical).top, 2);
  });

  testWidgets('a labelled tab stop is one node with its name', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, ScrollArea(semanticLabel: 'Terms', child: lines(20)));
    await tester.pump();
    final data = tester
        .getSemantics(find.byType(ScrollArea))
        .getSemanticsData();
    expect(data.label, 'Terms');
    expect(data.flagsCollection.isFocused, isNot(Tristate.none));
    semantics.dispose();
  });

  testWidgets('a bar on an axis the orientation leaves out warns', (
    tester,
  ) async {
    final warnings = await warningsOf(() async {
      await pump(
        tester,
        ScrollArea(
          orientation: ScrollAreaOrientation.vertical,
          children: [
            lines(20),
            const ScrollAreaScrollbar(orientation: Axis.horizontal),
          ],
        ),
      );
      await pump(
        tester,
        ScrollArea(
          orientation: ScrollAreaOrientation.vertical,
          children: [
            lines(21),
            const ScrollAreaScrollbar(orientation: Axis.horizontal),
          ],
        ),
      );
    });
    expect(warnings, [contains('leaves out')]);
  });

  testWidgets('content that becomes focusable takes Tab from the area', (
    tester,
  ) async {
    late StateSetter set;
    var focusable = false;
    await pump(
      tester,
      ScrollArea(
        child: StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return Column(
              children: [
                if (focusable)
                  Focus(debugLabel: 'late', child: const SizedBox(height: 20)),
                lines(20),
              ],
            );
          },
        ),
      ),
    );
    await tester.pump();
    set(() => focusable = true);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'late');
  });

  testWidgets('hover shows both bars when one axis scrolls', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pump(
      tester,
      ScrollArea(
        orientation: ScrollAreaOrientation.both,
        controller: controller,
        child: grid(),
      ),
    );
    controller.jumpTo(30);
    await tester.pump();
    expect(opacityOf(tester, Axis.vertical), 1);
    expect(opacityOf(tester, Axis.horizontal), 1);
  });

  testWidgets('a hidden bar lets presses through to the content', (
    tester,
  ) async {
    var pressed = 0;
    await pump(
      tester,
      ScrollArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => pressed++,
          child: SizedBox(width: 200, child: lines(20)),
        ),
      ),
    );
    await tester.tapAt(const Offset(194, 50), kind: PointerDeviceKind.touch);
    expect(pressed, 1);
  });

  testWidgets('a pixel of overflow is not an overflow', (tester) async {
    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.auto,
        child: const SizedBox(height: 100.5, width: 10),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(opacityOf(tester, Axis.vertical), 0);
  });

  testWidgets('the corner dot hides where the curve would cut it', (
    tester,
  ) async {
    Finder dot() => find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration is ShapeDecoration &&
          (widget.decoration as ShapeDecoration).shape is CircleBorder,
    );
    await pump(
      tester,
      ScrollAreaContainerCorners(
        top: 16,
        bottom: 16,
        border: 1,
        child: ScrollArea(
          variant: ScrollAreaVariant.always,
          orientation: ScrollAreaOrientation.both,
          child: grid(),
        ),
      ),
    );
    expect(dot(), findsNothing);
  });

  testWidgets('right to left drags the horizontal thumb toward the end', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.always,
        orientation: ScrollAreaOrientation.horizontal,
        controller: controller,
        child: const SizedBox(width: 800, height: 50),
      ),
      direction: TextDirection.rtl,
    );
    final thumb = tester.getCenter(_boxes(Axis.horizontal).at(1));
    final mouse = await mouseAt(tester, thumb);
    await mouse.down(thumb);
    await mouse.moveBy(const Offset(-20, 0));
    await tester.pump();
    expect(controller.offset, greaterThan(0));
    await mouse.up();
  });

  testWidgets('space, page up and right to left arrows', (tester) async {
    final vertical = ScrollController();
    addTearDown(vertical.dispose);
    await pump(tester, ScrollArea(controller: vertical, child: lines(40)));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(vertical.offset, 87.5);
    await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
    expect(vertical.offset, 0);

    final horizontal = ScrollController();
    addTearDown(horizontal.dispose);
    await pump(
      tester,
      ScrollArea(
        orientation: ScrollAreaOrientation.horizontal,
        controller: horizontal,
        child: const SizedBox(width: 800, height: 50),
      ),
      direction: TextDirection.rtl,
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    expect(horizontal.offset, 50);
  });

  testWidgets('a pinned start column pushes the horizontal bar along', (
    tester,
  ) async {
    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.always,
        orientation: ScrollAreaOrientation.horizontal,
        child: const Row(
          children: [
            ScrollAreaPinned(
              edge: ScrollAreaPinnedEdge.start,
              child: SizedBox(width: 60, height: 50),
            ),
            SizedBox(width: 800, height: 50),
          ],
        ),
      ),
    );
    await tester.pump();
    expect(trackOf(tester, Axis.horizontal).left, 62);
  });

  testWidgets('content that stops taking focus hands Tab back to the area', (
    tester,
  ) async {
    final focusable = ValueNotifier(true);
    addTearDown(focusable.dispose);
    await pump(
      tester,
      ScrollArea(
        child: ValueListenableBuilder(
          valueListenable: focusable,
          builder: (context, focusable, _) => Column(
            children: [
              Focus(
                debugLabel: 'inside',
                canRequestFocus: focusable,
                child: const SizedBox(height: 20),
              ),
              lines(20),
            ],
          ),
        ),
      ),
    );
    focusable.value = false;
    await tester.pump();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'ScrollArea');
  });

  testWidgets('a viewport child that drops its list alone drops the bar', (
    tester,
  ) async {
    final listed = ValueNotifier(true);
    addTearDown(listed.dispose);
    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.always,
        children: [
          ScrollAreaViewport(
            child: ValueListenableBuilder(
              valueListenable: listed,
              builder: (context, listed, _) => listed
                  ? ListView(children: [lines(20)])
                  : const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
    expect(_boxes(Axis.vertical), findsNWidgets(2));
    listed.value = false;
    await tester.pump();
    await tester.pump();
    expect(_boxes(Axis.vertical), findsOne);
  });

  testWidgets('keyboard focus stops clear of a pinned header', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    final nodes = [
      for (var index = 0; index < 12; index++)
        FocusNode(debugLabel: 'item $index'),
    ];
    addTearDown(() {
      for (final node in nodes) {
        node.dispose();
      }
    });
    await pump(
      tester,
      ScrollArea(
        controller: controller,
        child: Column(
          children: [
            const ScrollAreaPinned(
              edge: ScrollAreaPinnedEdge.top,
              child: SizedBox(height: 40, width: 100),
            ),
            for (final node in nodes)
              Focus(focusNode: node, child: const SizedBox(height: 30)),
          ],
        ),
      ),
    );
    nodes[7].requestFocus();
    await tester.pump();
    controller.jumpTo(210);
    await tester.pump();
    double topOf(int index) => tester
        .getRect(
          find.byWidgetPredicate(
            (widget) => widget is Focus && widget.focusNode == nodes[index],
          ),
        )
        .top;
    expect(topOf(7), 40);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(nodes[6].hasPrimaryFocus, isTrue);
    expect(topOf(6), 40);
  });

  testWidgets('a thumb drag does not move a list that replaces the dragged', (
    tester,
  ) async {
    final first = ScrollController();
    final second = ScrollController();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    Widget area(ScrollController controller) => ScrollArea(
      variant: ScrollAreaVariant.always,
      children: [
        ScrollAreaViewport(
          child: ListView.builder(
            key: ObjectKey(controller),
            controller: controller,
            itemCount: 20,
            itemExtent: 20,
            itemBuilder: (context, index) => Text('row $index'),
          ),
        ),
      ],
    );
    await pump(tester, area(first));
    final grip = tester.getCenter(_boxes(Axis.vertical).at(1));
    final mouse = await mouseAt(tester, grip);
    await mouse.down(grip);
    await mouse.moveBy(const Offset(0, 12));
    await tester.pump();
    expect(first.offset, greaterThan(0));

    await pump(tester, area(second));
    await mouse.moveBy(const Offset(0, 12));
    await tester.pump();
    expect(second.offset, 0);
    await mouse.up();
  });

  testWidgets('a table keeps keyboard focus below its pinned header', (
    tester,
  ) async {
    final head = FocusNode(debugLabel: 'head');
    final cells = [
      for (var index = 0; index < 12; index++)
        FocusNode(debugLabel: 'cell $index'),
    ];
    addTearDown(() {
      for (final node in [head, ...cells]) {
        node.dispose();
      }
    });
    Widget control(FocusNode node) =>
        Focus(focusNode: node, child: const SizedBox(width: 40, height: 20));
    Rect rectOf(FocusNode node) => tester.getRect(
      find.byWidgetPredicate(
        (widget) => widget is Focus && widget.focusNode == node,
      ),
    );
    await pump(
      tester,
      size: const Size(320, 160),
      Table(
        children: [
          TableHeader(
            children: [
              TableRow(children: [TableHead(child: control(head))]),
            ],
          ),
          TableBody(
            children: [
              for (final node in cells)
                TableRow(children: [TableCell(child: control(node))]),
            ],
          ),
        ],
      ),
    );
    await tester.pump();
    final headerBottom = tester.getRect(find.byType(Table)).top + 40;
    for (var index = 0; index <= 9; index++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(cells[8].hasPrimaryFocus, isTrue);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    for (var index = 7; index >= 5; index--) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(cells[index].hasPrimaryFocus, isTrue);
      expect(rectOf(cells[index]).top, greaterThanOrEqualTo(headerBottom));
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

    final scrolled = rectOf(cells[5]).top;
    head.requestFocus();
    await tester.pump();
    expect(head.hasPrimaryFocus, isTrue);
    expect(rectOf(cells[5]).top, scrolled);
  });

  testWidgets('an endless list draws no thumb and End leaves it in place', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.always,
        children: [
          ScrollAreaViewport(
            child: ListView.builder(
              controller: controller,
              itemExtent: 20,
              itemBuilder: (context, index) => Text('row $index'),
            ),
          ),
        ],
      ),
    );
    expect(_boxes(Axis.vertical), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(controller.offset, 0);
  });
}
