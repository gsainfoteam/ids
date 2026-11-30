import 'dart:ui' show Tristate;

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
    final closed = find.semantics.byLabel('returns?').evaluate().single;
    expect(closed.flagsCollection.isExpanded, Tristate.isFalse);
    semantics.dispose();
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
