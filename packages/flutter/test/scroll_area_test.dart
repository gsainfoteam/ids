import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';

import 'test_theme.dart';

Widget lines(int count) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    for (var index = 0; index < count; index++)
      SizedBox(height: 20, child: Text('line $index')),
  ],
);

Future<void> pump(WidgetTester tester, Widget area) => tester.pumpWidget(
  Directionality(
    textDirection: TextDirection.ltr,
    child: MediaQuery(
      data: const MediaQueryData(),
      child: IdsProvider(
        theme: testTheme,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 200, height: 100, child: area),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('scrolls the content with the platform', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pump(tester, ScrollArea(controller: controller, child: lines(20)));
    await tester.drag(find.text('line 0'), const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(controller.offset, 60);
  });

  testWidgets('hover shows the bar, auto and always keep it', (tester) async {
    RawScrollbar bar() =>
        tester.widget<RawScrollbar>(find.byType(RawScrollbar));

    await pump(tester, ScrollArea(child: lines(20)));
    expect(bar().thumbVisibility, isFalse);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: const Offset(50, 50));
    await tester.pump();
    expect(bar().thumbVisibility, isTrue);

    await pump(
      tester,
      ScrollArea(variant: ScrollAreaVariant.always, child: lines(20)),
    );
    expect(bar().thumbVisibility, isTrue);
    expect(bar().trackVisibility, isTrue);
    expect(bar().thickness, 8);

    await pump(
      tester,
      ScrollArea(
        variant: ScrollAreaVariant.auto,
        size: IdsSize.tiny,
        child: lines(20),
      ),
    );
    expect(bar().trackVisibility, isFalse);
    expect(bar().thickness, 6);

    await pump(
      tester,
      ScrollArea(variant: ScrollAreaVariant.none, child: lines(20)),
    );
    expect(find.byType(RawScrollbar), findsNothing);
  });

  testWidgets('both draws a bar for each axis', (tester) async {
    await pump(
      tester,
      ScrollArea(
        orientation: ScrollAreaOrientation.both,
        child: SizedBox(width: 600, child: lines(20)),
      ),
    );
    final bars = tester.widgetList<RawScrollbar>(find.byType(RawScrollbar));
    expect(bars.length, 2);
    expect(find.byType(SingleChildScrollView), findsNWidgets(2));
  });

  testWidgets('fade masks the content only when asked', (tester) async {
    await pump(tester, ScrollArea(fade: true, child: lines(20)));
    await tester.pump();
    expect(find.byType(ShaderMask), findsOne);

    await tester.drag(find.text('line 0'), const Offset(0, -60));
    await tester.pumpAndSettle();
    final mask = tester.widget<ShaderMask>(find.byType(ShaderMask));
    final shader = mask.shaderCallback(const Rect.fromLTWH(0, 0, 200, 100));
    expect(shader, isNotNull);

    await pump(tester, ScrollArea(child: lines(20)));
    expect(find.byType(ShaderMask), findsNothing);
  });

  testWidgets('desktop gets no second platform bar', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    try {
      await pump(
        tester,
        ScrollArea(variant: ScrollAreaVariant.none, child: lines(20)),
      );
      expect(find.byType(RawScrollbar), findsNothing);
      await pump(
        tester,
        ScrollArea(variant: ScrollAreaVariant.always, child: lines(20)),
      );
      expect(find.byType(RawScrollbar), findsOne);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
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
    Widget area({bool fade = true, ScrollAreaVariant? variant}) => ScrollArea(
      fade: fade,
      variant: variant ?? ScrollAreaVariant.hover,
      controller: controller,
      child: lines(20),
    );
    await pump(tester, area());
    final element = tester.element(find.text('line 0'));
    await tester.pump();
    await tester.pump();
    expect(tester.element(find.text('line 0')), same(element));

    controller.jumpTo(60);
    await pump(tester, area(fade: false, variant: ScrollAreaVariant.none));
    await pump(tester, area(variant: ScrollAreaVariant.always));
    expect(tester.element(find.text('line 0')), same(element));
    expect(controller.offset, 60);
  });

  testWidgets('the bar ignores the screen safe area', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(padding: EdgeInsets.only(bottom: 34)),
          child: IdsProvider(
            theme: testTheme,
            child: ScrollArea(
              variant: ScrollAreaVariant.always,
              child: lines(60),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.widget<RawScrollbar>(find.byType(RawScrollbar)).padding,
      EdgeInsets.zero,
    );
  });
}
