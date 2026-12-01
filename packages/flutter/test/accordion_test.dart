import 'dart:ui' show PointerDeviceKind, Tristate;

import 'package:flutter/material.dart' show Icons;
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
  });

  final Faq? initial;
  final bool multiple;
  final bool collapsible;
  final bool disabled;
  final Faq? disabledItem;
  final AccordionVariant variant;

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
          disabled: widget.disabled,
          onChanged: (open) => setState(() => _open = open),
          children: _items,
        )
      : Accordion(
          value: _open.firstOrNull,
          collapsible: widget.collapsible,
          variant: widget.variant,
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

  testWidgets('the trigger reads as an expandable header', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, const Faqs(initial: Faq.shipping));
    final open = find.semantics.byLabel('shipping?').evaluate().single;
    expect(open.flagsCollection.isExpanded, Tristate.isTrue);
    expect(open.flagsCollection.isHeader, isTrue);
    expect(open.headingLevel, 3);
    final closed = find.semantics.byLabel('returns?').evaluate().single;
    expect(closed.flagsCollection.isExpanded, Tristate.isFalse);
    semantics.dispose();
  });

  testWidgets('a trigger takes a heading level and an indicator', (
    tester,
  ) async {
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
    final trigger = find.semantics.byLabel('a?').evaluate().single;
    expect(trigger.headingLevel, 2);
    expect(trigger.flagsCollection.isButton, isTrue);
    semantics.dispose();
  });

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
}
