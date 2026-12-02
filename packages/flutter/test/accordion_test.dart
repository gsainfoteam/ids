import 'dart:ui' show PointerDeviceKind, SemanticsRole, Tristate;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart' show Icons;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';

import 'test_theme.dart';

enum Faq { shipping, returns, payment }

class Faqs extends StatefulWidget {
  const Faqs({
    super.key,
    this.initial,
    this.multiple = false,
    this.collapsible = true,
    this.disabled = false,
    this.disabledItem,
    this.variant = AccordionVariant.outline,
    this.size = IdsSize.standard,
  });

  final Faq? initial;
  final bool multiple;
  final bool collapsible;
  final bool disabled;
  final Faq? disabledItem;
  final AccordionVariant variant;
  final IdsSize size;

  @override
  State<Faqs> createState() => _FaqsState();
}

class _FaqsState extends State<Faqs> {
  late var _open = [?widget.initial];

  List<AccordionItem<Faq>> get _items => [
    for (final faq in Faq.values)
      AccordionItem(
        value: faq,
        disabled: faq == widget.disabledItem,
        children: [
          AccordionTrigger(child: Text('${faq.name}?')),
          AccordionContent(child: Text('${faq.name}!')),
        ],
      ),
  ];

  @override
  Widget build(BuildContext context) => widget.multiple
      ? Accordion.multiple(
          values: _open,
          variant: widget.variant,
          size: widget.size,
          disabled: widget.disabled,
          onChanged: (open) => setState(() => _open = open),
          children: _items,
        )
      : Accordion(
          value: _open.firstOrNull,
          collapsible: widget.collapsible,
          variant: widget.variant,
          size: widget.size,
          disabled: widget.disabled,
          onChanged: (open) => setState(() => _open = [?open]),
          children: _items,
        );
}

Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  WidgetsApp(
    color: const Color(0xFF000000),
    builder: (context, _) => FocusScope(
      autofocus: true,
      child: IdsProvider(
        theme: testTheme,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 320, child: child),
        ),
      ),
    ),
  ),
);

Finder answer(Faq faq) => find.text('${faq.name}!');

Future<void> press(WidgetTester tester, Faq faq) async {
  await tester.tap(find.text('${faq.name}?'));
  await tester.pumpAndSettle();
}

AnimatedContainer triggerBox(WidgetTester tester, String title) =>
    tester.widget<AnimatedContainer>(
      find
          .ancestor(
            of: find.text(title),
            matching: find.byType(AnimatedContainer),
          )
          .first,
    );

ShapeDecoration triggerDecoration(WidgetTester tester, String title) =>
    triggerBox(tester, title).decoration! as ShapeDecoration;

BorderSide triggerRing(WidgetTester tester, String title) =>
    (triggerDecoration(tester, title).shape as OutlinedBorder).side;

IdsScope idsOf(WidgetTester tester) =>
    IdsProvider.of(tester.element(find.byType(Accordion<Faq>).first));

bool hasFocus(WidgetTester tester, String title) =>
    Focus.of(tester.element(find.text(title))).hasPrimaryFocus;

List<AccordionItem<String>> letters(
  List<String> names, {
  Map<String, Widget> bodies = const {},
}) => [
  for (final name in names)
    AccordionItem(
      value: name,
      children: [
        AccordionTrigger(child: Text('$name?')),
        AccordionContent(child: bodies[name] ?? Text('$name!')),
      ],
    ),
];

SemanticsNode header(String label) => find.semantics
    .byLabel(label)
    .evaluate()
    .firstWhere((node) => node.flagsCollection.isButton);

void main() {
  testWidgets('single opens one section at a time and closes it', (
    tester,
  ) async {
    await pump(tester, const Faqs(initial: Faq.shipping));
    expect(answer(Faq.shipping), findsOne);

    await press(tester, Faq.returns);
    expect(answer(Faq.shipping), findsNothing);
    expect(answer(Faq.returns), findsOne);

    await press(tester, Faq.returns);
    expect(answer(Faq.returns), findsNothing);
  });

  testWidgets('not collapsible keeps one section open', (tester) async {
    await pump(tester, const Faqs(initial: Faq.shipping, collapsible: false));
    await press(tester, Faq.shipping);
    expect(answer(Faq.shipping), findsOne);
  });

  testWidgets('multiple opens several sections', (tester) async {
    await pump(tester, const Faqs(multiple: true));
    await press(tester, Faq.shipping);
    await press(tester, Faq.payment);
    expect(answer(Faq.shipping), findsOne);
    expect(answer(Faq.payment), findsOne);
    await press(tester, Faq.shipping);
    expect(answer(Faq.shipping), findsNothing);
  });

  testWidgets('a disabled item or root does not toggle', (tester) async {
    await pump(tester, const Faqs(disabledItem: Faq.returns));
    await tester.tap(find.text('returns?'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(answer(Faq.returns), findsNothing);

    await pump(tester, const Faqs(key: ValueKey('root'), disabled: true));
    await tester.tap(find.text('shipping?'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(answer(Faq.shipping), findsNothing);
  });

  testWidgets('arrow keys move between triggers, Enter toggles', (
    tester,
  ) async {
    await pump(tester, const Faqs(disabledItem: Faq.returns));
    bool focused(Faq faq) =>
        Focus.of(tester.element(find.text('${faq.name}?'))).hasPrimaryFocus;

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(focused(Faq.shipping), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(focused(Faq.payment), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(focused(Faq.shipping), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump();
    expect(focused(Faq.payment), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(answer(Faq.payment), findsOne);
  });

  testWidgets('the trigger reads as an expandable header', skip: kIsWeb, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, const Faqs(initial: Faq.shipping));
    final open = header('shipping?');
    expect(open.flagsCollection.isExpanded, Tristate.isTrue);
    expect(open.flagsCollection.isHeader, isTrue);
    expect(open.headingLevel, 3);
    final closed = header('returns?');
    expect(closed.flagsCollection.isExpanded, Tristate.isFalse);
    semantics.dispose();
  });

  testWidgets(
    'a trigger takes a heading level and an indicator',
    skip: kIsWeb,
    (tester) async {
      final semantics = tester.ensureSemantics();
      double? iconSize;
      await pump(
        tester,
        Accordion<String>(
          value: 'a',
          onChanged: (_) {},
          children: [
            AccordionItem(
              value: 'a',
              children: [
                AccordionTrigger(
                  headingLevel: 2,
                  indicatorBuilder: (context, open) {
                    iconSize = IconTheme.of(context).size;
                    return Text(open ? 'minus' : 'plus');
                  },
                  child: const Text('a?'),
                ),
                const AccordionContent(child: Text('a!')),
              ],
            ),
          ],
        ),
      );
      expect(find.text('minus'), findsOne);
      expect(find.byIcon(Icons.keyboard_arrow_down), findsNothing);
      expect(iconSize, 16);
      final trigger = header('a?');
      expect(trigger.headingLevel, 2);
      expect(trigger.flagsCollection.isButton, isTrue);
      semantics.dispose();
    },
  );

  testWidgets(
    'on the web the heading holds an expandable button, as React draws it',
    skip: !kIsWeb,
    (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, const Faqs(initial: Faq.shipping));
      final button = header('shipping?');
      final heading = button.parent!;
      expect(heading.flagsCollection.isHeader, isTrue);
      expect(heading.headingLevel, 3);
      expect(heading.flagsCollection.isButton, isFalse);
      expect(heading.label, isEmpty);
      expect(
        heading.getSemanticsData().hasAction(SemanticsAction.tap),
        isFalse,
      );
      expect(button.flagsCollection.isHeader, isFalse);
      expect(button.headingLevel, 0);
      expect(button.flagsCollection.isExpanded, Tristate.isTrue);
      expect(button.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      expect(
        find.semantics.byPredicate(
          (node) =>
              node.label == 'shipping?' &&
              node.getSemanticsData().role != SemanticsRole.region,
        ),
        findsOne,
      );
      expect(header('returns?').flagsCollection.isExpanded, Tristate.isFalse);
      semantics.dispose();
    },
  );

  testWidgets('a leading indicator sits before the title', (tester) async {
    await pump(
      tester,
      Accordion<String>(
        value: null,
        onChanged: (_) {},
        children: [
          AccordionItem(
            value: 'a',
            children: [
              const AccordionTrigger(
                indicatorPlacement: AccordionIndicatorPlacement.start,
                child: Text('a?'),
              ),
              const AccordionContent(child: Text('a!')),
            ],
          ),
        ],
      ),
    );
    expect(
      tester.getTopRight(find.byIcon(Icons.keyboard_arrow_down)).dx,
      lessThan(tester.getTopLeft(find.text('a?')).dx),
    );
  });

  testWidgets('hovering an outline title underlines each line below it', (
    tester,
  ) async {
    Future<void> pumpTitle(Widget title) => pump(
      tester,
      Accordion<String>(
        value: null,
        onChanged: (_) {},
        children: [
          AccordionItem(
            value: 'a',
            children: [
              AccordionTrigger(child: title),
              const AccordionContent(child: Text('a!')),
            ],
          ),
        ],
      ),
    );
    final underline = find.byWidgetPredicate(
      (widget) => '${widget.runtimeType}' == '_LoweredUnderline',
    );
    TextDecoration? titleDecoration() => tester
        .widget<RichText>(find.byType(RichText).first)
        .text
        .style!
        .decoration;
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(400, 400));
    addTearDown(mouse.removePointer);

    await pumpTitle(
      const Text('a question long enough to wrap onto more lines'),
    );
    expect(underline, isNot(paints..rect()));

    await mouse.moveTo(tester.getCenter(underline));
    await tester.pumpAndSettle();
    final title = tester.getSize(underline);
    final lines = <Rect>[];
    expect(
      underline,
      paints..everything((method, arguments) {
        if (method == #drawRect) lines.add(arguments[0] as Rect);
        return true;
      }),
    );
    expect(lines.length, greaterThan(1));
    expect(lines.every((line) => line.height == 1 && line.left == 0), isTrue);
    expect(lines.every((line) => line.width < title.width), isTrue);
    final laidOut = tester.widget<RichText>(find.byType(RichText).first);
    final painter = TextPainter(
      text: laidOut.text,
      textDirection: TextDirection.ltr,
      textScaler: laidOut.textScaler,
    )..layout(maxWidth: title.width);
    addTearDown(painter.dispose);
    expect(
      lines.first.top,
      closeTo(
        painter.computeDistanceToActualBaseline(TextBaseline.alphabetic) + 4,
        0.01,
      ),
    );
    expect(titleDecoration(), TextDecoration.none);

    await pumpTitle(
      const Text.rich(
        TextSpan(
          children: [
            TextSpan(text: 'rich '),
            WidgetSpan(child: SizedBox.square(dimension: 30)),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(underline, isNot(paints..rect()));
    expect(titleDecoration(), TextDecoration.underline);

    await pumpTitle(const Row(children: [Text('rich'), Text('title')]));
    await tester.pumpAndSettle();
    expect(underline, isNot(paints..rect()));
    expect(titleDecoration(), TextDecoration.underline);
  });

  testWidgets('closing keeps the content drawn and its state', (tester) async {
    await pump(tester, const Faqs(initial: Faq.shipping));
    final element = tester.element(find.text('shipping!'));
    await tester.tap(find.text('shipping?'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(answer(Faq.shipping), findsOne);
    await tester.pumpAndSettle();
    expect(answer(Faq.shipping), findsNothing);
    await tester.tap(find.text('shipping?'));
    await tester.pumpAndSettle();
    expect(tester.element(find.text('shipping!')), same(element));
  });

  testWidgets('switching to or from soft keeps the content state', (
    tester,
  ) async {
    Future<void> pumpVariant(AccordionVariant variant) => pump(
      tester,
      Accordion<String>(
        value: 'a',
        variant: variant,
        onChanged: (_) {},
        children: letters(['a']),
      ),
    );
    await pumpVariant(AccordionVariant.outline);
    final element = tester.element(find.text('a!'));
    for (final variant in [AccordionVariant.soft, AccordionVariant.ghost]) {
      await pumpVariant(variant);
      expect(
        tester.element(find.text('a!')),
        same(element),
        reason: '$variant',
      );
    }
  });

  testWidgets('switching from outline keeps the items between the lines', (
    tester,
  ) async {
    Future<void> pumpVariant(AccordionVariant variant) => pump(
      tester,
      Accordion<String>.multiple(
        values: const ['a', 'b', 'c'],
        variant: variant,
        onChanged: (_) {},
        children: letters(['a', 'b', 'c']),
      ),
    );
    await pumpVariant(AccordionVariant.outline);
    final element = tester.element(find.text('b!'));
    await pumpVariant(AccordionVariant.ghost);
    expect(tester.element(find.text('b!')), same(element));
  });

  testWidgets('closing content leaves semantics before it finishes', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, const Faqs(initial: Faq.shipping));
    await tester.tap(find.text('shipping?'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(answer(Faq.shipping), findsOne);
    expect(
      find.semantics.byPredicate(
        (node) => node.getSemanticsData().role == SemanticsRole.region,
      ),
      findsNothing,
    );
    expect(find.semantics.byLabel('shipping!'), findsNothing);
    await tester.pumpAndSettle();
    semantics.dispose();
  });

  testWidgets('reduced motion turned on mid-turn ends the indicator turn', (
    tester,
  ) async {
    Future<void> pumpReduced(bool reduced) => pump(
      tester,
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
          child: const Faqs(),
        ),
      ),
    );
    await pumpReduced(false);
    await tester.tap(find.text('shipping?'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await pumpReduced(true);
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('closing eases out like opening', (tester) async {
    await pump(tester, const Faqs(initial: Faq.shipping));
    final full = tester.getSize(find.byType(ClipRect).first).height;
    await tester.tap(find.text('shipping?'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 125));
    expect(
      tester.getSize(find.byType(ClipRect).first).height,
      lessThan(full * 0.5),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('content fills the item width', (tester) async {
    await pump(
      tester,
      Accordion<String>(
        value: 'a',
        onChanged: (_) {},
        children: [
          AccordionItem(
            value: 'a',
            children: [
              const AccordionTrigger(child: Text('a?')),
              AccordionContent(child: Container(key: const Key('body'))),
            ],
          ),
        ],
      ),
    );
    expect(tester.getSize(find.byKey(const Key('body'))).width, 320);
  });

  testWidgets(
    'closing a section with focus inside returns focus to its header',
    (tester) async {
      final inner = FocusNode();
      addTearDown(inner.dispose);
      Future<void> pumpOpen(String? open) => pump(
        tester,
        Accordion<String>(
          value: open,
          onChanged: (_) {},
          children: letters(
            ['a'],
            bodies: {'a': Focus(focusNode: inner, child: const Text('a!'))},
          ),
        ),
      );
      await pumpOpen('a');
      inner.requestFocus();
      await tester.pump();
      expect(inner.hasPrimaryFocus, isTrue);
      await pumpOpen(null);
      await tester.pumpAndSettle();
      expect(hasFocus(tester, 'a?'), isTrue);
    },
  );

  testWidgets('a header that cannot close reads disabled but keeps focus', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, const Faqs(initial: Faq.shipping, collapsible: false));
    final locked = header('shipping?');
    expect(locked.flagsCollection.isEnabled, Tristate.isFalse);
    final other = header('returns?');
    expect(other.flagsCollection.isEnabled, Tristate.isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<AccordionTrigger>(),
      isNotNull,
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('shipping?')));
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.basic,
    );
    semantics.dispose();
  });

  testWidgets('a trigger names the content it controls', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, const Faqs(initial: Faq.shipping));
    final trigger = header('shipping?');
    final controlled = trigger.getSemanticsData().controlsNodes!.single;
    expect(
      find.semantics.byPredicate(
        (node) => node.getSemanticsData().identifier == controlled,
      ),
      findsOne,
    );
    semantics.dispose();
  });

  testWidgets('open content is a region named by a plain title', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, const Faqs(initial: Faq.shipping));
    final region = find.semantics.byPredicate(
      (node) => node.getSemanticsData().role == SemanticsRole.region,
    );
    expect(region, findsOne);
    expect(region.evaluate().single.label, 'shipping?');
    semantics.dispose();
  });

  testWidgets('an icon in the title takes the title color', (tester) async {
    Color? color;
    await pump(
      tester,
      Accordion<String>(
        value: null,
        onChanged: (_) {},
        children: [
          AccordionItem(
            value: 'a',
            children: [
              AccordionTrigger(
                child: Builder(
                  builder: (context) {
                    color = IconTheme.of(context).color;
                    return const Text('a?');
                  },
                ),
              ),
              const AccordionContent(child: Text('a!')),
            ],
          ),
        ],
      ),
    );
    final colors = IdsProvider.of(tester.element(find.text('a?'))).colors;
    expect(color, colors.textNeutralStrong);
  });

  testWidgets('warns when two items share a value', (tester) async {
    final logs = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) => logs.add(message!);
    try {
      await pump(
        tester,
        Accordion<String>(
          value: null,
          onChanged: (_) {},
          children: [
            for (var index = 0; index < 2; index++)
              const AccordionItem(
                value: 'a',
                children: [
                  AccordionTrigger(child: Text('a?')),
                  AccordionContent(child: Text('a!')),
                ],
              ),
          ],
        ),
      );
    } finally {
      debugPrint = original;
    }
    expect(logs, ['[IDS] Accordion: two items share the value a.']);
  });

  testWidgets('each variant and size pads the trigger and the content', (
    tester,
  ) async {
    const expected = {
      (AccordionVariant.outline, IdsSize.standard): (0.0, 16.0, 16.0),
      (AccordionVariant.outline, IdsSize.tiny): (0.0, 12.0, 12.0),
      (AccordionVariant.soft, IdsSize.standard): (12.0, 12.0, 12.0),
      (AccordionVariant.soft, IdsSize.tiny): (12.0, 8.0, 8.0),
      (AccordionVariant.ghost, IdsSize.standard): (12.0, 10.0, 12.0),
      (AccordionVariant.ghost, IdsSize.tiny): (12.0, 6.0, 8.0),
    };
    for (final MapEntry(key: (variant, size), value: (x, y, bottom))
        in expected.entries) {
      await pump(
        tester,
        Faqs(
          key: ValueKey((variant, size)),
          initial: Faq.shipping,
          variant: variant,
          size: size,
        ),
      );
      expect(
        triggerBox(tester, 'shipping?').padding,
        EdgeInsets.symmetric(horizontal: x, vertical: y),
        reason: '$variant $size trigger',
      );
      expect(
        tester
            .widget<Padding>(
              find
                  .ancestor(
                    of: answer(Faq.shipping),
                    matching: find.byType(Padding),
                  )
                  .first,
            )
            .padding,
        EdgeInsets.fromLTRB(x, 0, x, bottom),
        reason: '$variant $size content',
      );
    }
  });

  testWidgets('soft items sit 8 apart and ghost items 4 apart', (tester) async {
    await pump(tester, const Faqs(variant: AccordionVariant.ghost));
    expect(
      tester.getTopLeft(find.text('returns?')).dy -
          tester.getTopLeft(find.text('shipping?')).dy -
          tester
              .getSize(
                find
                    .ancestor(
                      of: find.text('shipping?'),
                      matching: find.byType(AnimatedContainer),
                    )
                    .first,
              )
              .height,
      4,
    );

    await pump(
      tester,
      const Faqs(key: ValueKey('soft'), variant: AccordionVariant.soft),
    );
    final colors = idsOf(tester).colors;
    Rect item(String title) => tester.getRect(
      find
          .ancestor(
            of: find.text(title),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is DecoratedBox &&
                  widget.decoration is ShapeDecoration &&
                  (widget.decoration as ShapeDecoration).color ==
                      colors.bgBlock,
            ),
          )
          .first,
    );
    expect(item('returns?').top - item('shipping?').bottom, 8);
    expect(item('payment?').top - item('returns?').bottom, 8);
  });

  testWidgets('outline items are split by 1px neutral lines', (tester) async {
    await pump(tester, const Faqs());
    final colors = idsOf(tester).colors;
    final lines = find.byWidgetPredicate(
      (widget) => widget is ColoredBox && widget.color == colors.borderNeutral,
    );
    expect(lines, findsNWidgets(2));
    for (final line in lines.evaluate()) {
      expect(tester.getSize(find.byWidget(line.widget)), const Size(320, 1));
    }
    expect(
      tester.getTopLeft(lines.first).dy,
      tester.getBottomLeft(find.byType(AccordionItem<Faq>).first).dy,
    );

    for (final variant in [AccordionVariant.soft, AccordionVariant.ghost]) {
      await pump(tester, Faqs(key: ValueKey(variant), variant: variant));
      expect(lines, findsNothing, reason: '$variant');
    }
  });

  testWidgets('a soft item fills bgBlock with a 14px corner and 4px inset', (
    tester,
  ) async {
    await pump(tester, const Faqs(variant: AccordionVariant.soft));
    final ids = idsOf(tester);
    final box = find
        .ancestor(
          of: find.text('shipping?'),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is DecoratedBox &&
                widget.decoration is ShapeDecoration &&
                (widget.decoration as ShapeDecoration).color ==
                    ids.colors.bgBlock,
          ),
        )
        .first;
    final decoration =
        tester.widget<DecoratedBox>(box).decoration as ShapeDecoration;
    expect(ids.radius.standard, 10);
    expect(decoration.shape, ids.shape(radius: 14));
    final outer = tester.getRect(box);
    final trigger = tester.getRect(
      find
          .ancestor(
            of: find.text('shipping?'),
            matching: find.byType(AnimatedContainer),
          )
          .first,
    );
    expect(trigger.left - outer.left, 4);
    expect(trigger.top - outer.top, 4);
    expect(outer.right - trigger.right, 4);
    expect(outer.bottom - trigger.bottom, 4);
  });

  testWidgets('soft and ghost triggers draw hover and press layers', (
    tester,
  ) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(400, 400));
    addTearDown(mouse.removePointer);
    for (final variant in AccordionVariant.values) {
      await pump(tester, Faqs(key: ValueKey(variant), variant: variant));
      final strong = idsOf(tester).colors.textNeutralStrong;
      Color layer(double opacity) =>
          strong.withValues(alpha: strong.a * opacity);
      final outline = variant == AccordionVariant.outline;
      expect(
        triggerDecoration(tester, 'shipping?').color,
        layer(0),
        reason: '$variant rest',
      );

      await mouse.moveTo(tester.getCenter(find.text('shipping?')));
      await tester.pumpAndSettle();
      expect(
        triggerDecoration(tester, 'shipping?').color,
        layer(outline ? 0 : IdsStateOpacity.hover),
        reason: '$variant hover',
      );

      await mouse.down(tester.getCenter(find.text('shipping?')));
      await tester.pumpAndSettle();
      expect(
        triggerDecoration(tester, 'shipping?').color,
        layer(outline ? 0 : IdsStateOpacity.press),
        reason: '$variant press',
      );
      await mouse.up();
      await tester.pumpAndSettle();
      expect(
        triggerDecoration(tester, 'shipping?').color,
        layer(outline ? 0 : IdsStateOpacity.hover),
        reason: '$variant released',
      );
      await mouse.moveTo(const Offset(400, 400));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a disabled trigger fades to half and reads disabled', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    double opacity(String title) => tester
        .widget<Opacity>(
          find
              .ancestor(of: find.text(title), matching: find.byType(Opacity))
              .first,
        )
        .opacity;

    await pump(tester, const Faqs(disabledItem: Faq.returns));
    expect(opacity('returns?'), 0.5);
    expect(opacity('shipping?'), 1);
    expect(header('returns?').flagsCollection.isEnabled, Tristate.isFalse);
    expect(header('returns?').flagsCollection.isButton, isTrue);
    expect(header('shipping?').flagsCollection.isEnabled, Tristate.isTrue);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('returns?')));
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.forbidden,
    );

    await pump(tester, const Faqs(key: ValueKey('root'), disabled: true));
    for (final faq in Faq.values) {
      expect(opacity('${faq.name}?'), 0.5);
      expect(
        header('${faq.name}?').flagsCollection.isEnabled,
        Tristate.isFalse,
      );
    }

    await pump(
      tester,
      Accordion<String>(
        key: const ValueKey('no callback'),
        value: null,
        onChanged: null,
        children: letters(['a']),
      ),
    );
    expect(opacity('a?'), 0.5);
    expect(header('a?').flagsCollection.isEnabled, Tristate.isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(hasFocus(tester, 'a?'), isFalse);
    semantics.dispose();
  });

  testWidgets('keyboard focus draws a 3px primary ring, a click does not', (
    tester,
  ) async {
    await pump(tester, const Faqs());
    final strong = idsOf(tester).colors.borderPrimaryStrong;
    expect(triggerRing(tester, 'shipping?').width, 0);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(
      triggerDecoration(tester, 'shipping?').shape,
      idsOf(tester).shape(
        side: BorderSide(
          color: strong.withValues(alpha: strong.a * 0.4),
          width: 3,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ),
    );

    await tester.tap(find.text('returns?'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(hasFocus(tester, 'returns?'), isTrue);
    expect(triggerRing(tester, 'returns?').width, 0);
    expect(triggerRing(tester, 'shipping?').width, 0);
  });

  testWidgets('ArrowUp wraps to the last header, Home returns to the first', (
    tester,
  ) async {
    await pump(tester, const Faqs());
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(hasFocus(tester, 'shipping?'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(hasFocus(tester, 'payment?'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(hasFocus(tester, 'returns?'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pump();
    expect(hasFocus(tester, 'shipping?'), isTrue);
  });

  testWidgets('Space toggles the focused section on release', (tester) async {
    await pump(tester, const Faqs());
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(answer(Faq.shipping), findsNothing);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(answer(Faq.shipping), findsOne);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(answer(Faq.shipping), findsNothing);
    expect(hasFocus(tester, 'shipping?'), isTrue);
  });

  testWidgets('reduced motion opens and closes in one frame', (tester) async {
    await pump(
      tester,
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: const Faqs(),
        ),
      ),
    );
    await tester.tap(find.text('shipping?'));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(answer(Faq.shipping), findsOne);
    final clip = tester.getSize(find.byType(ClipRect).first).height;
    final body = tester
        .getSize(
          find
              .ancestor(
                of: answer(Faq.shipping),
                matching: find.byType(Padding),
              )
              .first,
        )
        .height;
    expect(clip, body);
    final rotation = tester.widget<AnimatedRotation>(
      find.byType(AnimatedRotation).first,
    );
    expect(rotation.duration, Duration.zero);
    expect(rotation.turns, 0.5);
    expect(triggerBox(tester, 'shipping?').duration, Duration.zero);

    await tester.tap(find.text('shipping?'));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(answer(Faq.shipping), findsNothing);
  });

  testWidgets('closed content stays out of focus traversal and semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final inner = FocusNode();
    addTearDown(inner.dispose);
    String? open;
    await pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => Accordion<String>(
          value: open,
          onChanged: (value) => setState(() => open = value),
          children: letters(
            ['a', 'b'],
            bodies: {'a': Focus(focusNode: inner, child: const Text('a!'))},
          ),
        ),
      ),
    );
    expect(find.semantics.byLabel('a!'), findsNothing);
    expect(
      find.semantics.byPredicate(
        (node) => node.getSemanticsData().role == SemanticsRole.region,
      ),
      findsNothing,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(hasFocus(tester, 'a?'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(inner.hasFocus, isFalse);
    expect(hasFocus(tester, 'b?'), isTrue);
    inner.requestFocus();
    await tester.pump();
    expect(inner.hasFocus, isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel('a!'), findsOne);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(inner.hasPrimaryFocus, isTrue);
    semantics.dispose();
  });

  testWidgets('keys inside a nested accordion stay with the inner one', (
    tester,
  ) async {
    await pump(
      tester,
      Accordion<String>(
        value: 'outer',
        onChanged: (_) {},
        children: [
          AccordionItem(
            value: 'outer',
            children: [
              const AccordionTrigger(child: Text('outer?')),
              AccordionContent(
                child: Accordion<String>(
                  value: null,
                  onChanged: (_) {},
                  children: letters(['x', 'y', 'z']),
                ),
              ),
            ],
          ),
          ...letters(['after']),
        ],
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(hasFocus(tester, 'outer?'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(hasFocus(tester, 'x?'), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(hasFocus(tester, 'z?'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(hasFocus(tester, 'x?'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump();
    expect(hasFocus(tester, 'z?'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pump();
    expect(hasFocus(tester, 'x?'), isTrue);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
    await tester.pump();
    expect(hasFocus(tester, 'outer?'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(hasFocus(tester, 'after?'), isTrue);
  });

  testWidgets('a single accordion reports null when its section collapses', (
    tester,
  ) async {
    final changes = <String?>[];
    await pump(
      tester,
      Accordion<String>(
        value: 'a',
        onChanged: changes.add,
        children: letters(['a', 'b']),
      ),
    );
    await tester.tap(find.text('a?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('b?'));
    await tester.pumpAndSettle();
    expect(changes, [null, 'b']);

    changes.clear();
    await pump(
      tester,
      Accordion<String>(
        key: const ValueKey('locked'),
        value: 'a',
        collapsible: false,
        onChanged: changes.add,
        children: letters(['a', 'b']),
      ),
    );
    await tester.tap(find.text('a?'));
    await tester.pumpAndSettle();
    expect(changes, isEmpty);
  });

  testWidgets('a multiple accordion reports sections in the order opened', (
    tester,
  ) async {
    final changes = <List<String>>[];
    var open = ['c'];
    await pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => Accordion<String>.multiple(
          values: open,
          onChanged: (values) {
            changes.add(values);
            setState(() => open = values);
          },
          children: letters(['a', 'b', 'c']),
        ),
      ),
    );
    await tester.tap(find.text('a?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('b?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('a?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('c?'));
    await tester.pumpAndSettle();
    expect(changes, [
      ['c', 'a'],
      ['c', 'a', 'b'],
      ['c', 'b'],
      ['b'],
    ]);
  });

  testWidgets('right-to-left mirrors the indicator and the padding', (
    tester,
  ) async {
    Future<void> pumpRtl(
      AccordionVariant variant,
      AccordionIndicatorPlacement placement,
    ) => pump(
      tester,
      Directionality(
        key: ValueKey((variant, placement)),
        textDirection: TextDirection.rtl,
        child: Accordion<String>(
          value: 'a',
          variant: variant,
          onChanged: (_) {},
          children: [
            AccordionItem(
              value: 'a',
              children: [
                AccordionTrigger(
                  indicatorPlacement: placement,
                  child: const Text('a?'),
                ),
                const AccordionContent(child: Text('a!')),
              ],
            ),
          ],
        ),
      ),
    );
    final icon = find.byType(AnimatedRotation);

    await pumpRtl(AccordionVariant.ghost, AccordionIndicatorPlacement.end);
    expect(tester.getTopLeft(icon).dx, 12);
    expect(tester.getTopRight(find.text('a?')).dx, 308);
    expect(
      tester.getTopRight(icon).dx,
      lessThan(tester.getTopLeft(find.text('a?')).dx),
    );
    expect(tester.getRect(find.text('a!')).left, 12);
    expect(tester.getRect(find.text('a!')).right, 308);

    await pumpRtl(AccordionVariant.ghost, AccordionIndicatorPlacement.start);
    expect(tester.getTopRight(icon).dx, 308);
    expect(
      tester.getTopLeft(icon).dx,
      greaterThan(tester.getTopRight(find.text('a?')).dx),
    );
  });
}
