import 'dart:ui' show ImageByteFormat, PictureRecorder, SemanticsRole;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart' hide TextField;
import 'package:flutter/material.dart' as material show TextField;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';
import 'package:ids_flutter/src/interaction/control_surface.dart';

import 'test_theme.dart';

enum _Section { docs, api }

Future<void> _pump(
  WidgetTester tester,
  Widget tabs, {
  TextDirection direction = TextDirection.ltr,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: IdsProvider(
        theme: testTheme,
        child: Material(
          child: Directionality(
            textDirection: direction,
            child: Center(child: SizedBox(width: 300, child: tabs)),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'pill uses the brand fill and segmented uses a content-wide track',
    (tester) async {
      for (final variant in [TabsVariant.pill, TabsVariant.segmented]) {
        await _pump(
          tester,
          Tabs(
            key: ValueKey(variant),
            variant: variant,
            colorScheme: IdsColorScheme.secondary,
            defaultValue: 'first',
            children: const [
              TabsList(
                children: [
                  TabsTrigger(value: 'first', child: Text('First')),
                  TabsTrigger(value: 'second', child: Text('Second')),
                ],
              ),
            ],
          ),
        );
        final first = find.text('First');
        final ids = IdsProvider.of(tester.element(first));
        final segmented = variant == TabsVariant.segmented;
        final selectedFill = segmented
            ? ids.componentColors.bgSegment
            : ids.colors.bgSecondarySoft;
        final selectedText = segmented
            ? ids.colors.textNeutralStrong
            : ids.colors.textOnSecondarySoft;
        final triggers = find.bySubtype<TabsTrigger>();
        final surfaces = find.byType(AnimatedContainer);
        Color? fillAt(int index) =>
            (tester.widget<AnimatedContainer>(surfaces.at(index)).decoration
                    as ShapeDecoration)
                .color;

        expect(fillAt(0), selectedFill);
        expect(
          DefaultTextStyle.of(tester.element(first)).style.color,
          selectedText,
        );
        expect(tester.getSize(triggers.first).height, segmented ? 28 : 36);
        if (segmented) {
          final track = find.byWidgetPredicate(
            (widget) =>
                widget is DecoratedBox &&
                widget.decoration is ShapeDecoration &&
                (widget.decoration as ShapeDecoration).color ==
                    ids.colors.bgNeutralSoft,
          );
          expect(tester.getSize(track).height, 36);
          expect(tester.getSize(track).width, lessThan(300));
        }

        await tester.tap(find.text('Second'));
        await tester.pumpAndSettle();
        expect(fillAt(0), isNull);
        expect(fillAt(1), selectedFill);
      }
    },
  );

  testWidgets('underline and enclosed selections use the tab color scheme', (
    tester,
  ) async {
    for (final variant in [TabsVariant.underline, TabsVariant.enclosed]) {
      await _pump(
        tester,
        Tabs(
          variant: variant,
          colorScheme: IdsColorScheme.secondary,
          defaultValue: 'first',
          children: const [
            TabsList(
              children: [
                TabsTrigger(value: 'first', child: Text('First')),
                TabsTrigger(value: 'second', child: Text('Second')),
              ],
            ),
          ],
        ),
      );
      final first = tester.element(find.text('First'));
      final second = tester.element(find.text('Second'));
      final colors = IdsProvider.of(first).colors;
      expect(DefaultTextStyle.of(first).style.color, colors.textSecondary);
      expect(DefaultTextStyle.of(second).style.color, colors.textNeutral);
      if (variant == TabsVariant.underline) {
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is DecoratedBox &&
                widget.decoration is BoxDecoration &&
                (widget.decoration as BoxDecoration).color ==
                    colors.borderSecondaryStrong,
          ),
          findsOneWidget,
        );
      }
    }
  });

  testWidgets('vertical tabs stay anchored when panel widths differ', (
    tester,
  ) async {
    await _pump(
      tester,
      const Center(
        child: Tabs(
          orientation: Axis.vertical,
          defaultValue: 'first',
          children: [
            TabsList(
              children: [
                TabsTrigger(value: 'first', child: Text('First')),
                TabsTrigger(value: 'second', child: Text('Second')),
              ],
            ),
            TabsContent(value: 'first', child: SizedBox(width: 160)),
            TabsContent(value: 'second', child: SizedBox(width: 80)),
          ],
        ),
      ),
    );
    final bar = find.byType(TabsList);
    final before = tester.getRect(bar);
    await tester.tap(find.text('Second'));
    await tester.pumpAndSettle();
    expect(tester.getRect(bar), before);
  });

  testWidgets('vertical panels constrain fields while mounted offstage', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'Draft');
    addTearDown(controller.dispose);
    await _pump(
      tester,
      Tabs(
        orientation: Axis.vertical,
        defaultValue: 'first',
        children: [
          const TabsList(
            children: [
              TabsTrigger(value: 'first', child: Text('Editor')),
              TabsTrigger(value: 'second', child: Text('Notes')),
            ],
          ),
          TabsContent(
            value: 'first',
            forceMount: true,
            child: TextField(controller: controller),
          ),
          const TabsContent(
            value: 'second',
            forceMount: true,
            child: Text(
              'A panel with enough text to wrap at the available width.',
            ),
          ),
        ],
      ),
    );
    final editor = find.byType(TextField);
    final tabs = find.bySubtype<Tabs>();
    final list = find.byType(TabsList);
    expect(
      tester.getRect(editor).right,
      lessThanOrEqualTo(tester.getRect(tabs).right),
    );
    expect(
      tester.getRect(editor).left,
      greaterThan(tester.getRect(list).right),
    );
    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();
    expect(editor, findsNothing);
    await tester.tap(find.text('Editor'));
    await tester.pumpAndSettle();
    expect(find.text('Draft'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('expanded labels truncate and update the panel name', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final label = ValueNotifier(
      'A very long tab name that cannot fit in half the bar',
    );
    final focus = FocusNode();
    addTearDown(label.dispose);
    addTearDown(focus.dispose);
    await _pump(
      tester,
      Tabs(
        defaultValue: 'first',
        children: [
          TabsList(
            children: [
              Expanded(
                child: ValueListenableBuilder(
                  valueListenable: label,
                  builder: (_, text, _) => TabsTrigger(
                    value: 'first',
                    focusNode: focus,
                    child: Text(text),
                  ),
                ),
              ),
              const Expanded(
                child: TabsTrigger(value: 'second', child: Text('Other')),
              ),
            ],
          ),
          const TabsContent(value: 'first', child: Text('First panel')),
          const TabsContent(value: 'second', child: Text('Second panel')),
        ],
      ),
    );
    expect(tester.getSize(find.bySubtype<TabsTrigger>().first).width, 150);
    final content = find.bySubtype<TabsContent>().first;
    final panel = find.descendant(
      of: content,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.role == SemanticsRole.tabPanel,
      ),
    );
    String? panelName() => tester.widget<Semantics>(panel).properties.label;
    expect(panelName(), label.value);
    label.value = 'Renamed';
    await tester.pumpAndSettle();
    expect(panelName(), 'Renamed');
    focus.requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
    expect(focus.hasPrimaryFocus, isTrue);
    expect(find.text('First panel'), findsOneWidget);
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('tab positions stay stable when selection moves', (tester) async {
    for (final variant in TabsVariant.values) {
      await _pump(
        tester,
        Tabs(
          key: ValueKey(variant),
          variant: variant,
          defaultValue: 'first',
          children: const [
            TabsList(
              children: [
                TabsTrigger(value: 'first', child: Text('First')),
                TabsTrigger(value: 'second', child: Text('Second')),
              ],
            ),
            TabsContent(value: 'first', child: Text('First panel')),
            TabsContent(value: 'second', child: Text('Second panel')),
          ],
        ),
      );
      final triggers = find.bySubtype<TabsTrigger>();
      final before = [
        for (var i = 0; i < 2; i++) tester.getRect(triggers.at(i)),
      ];
      await tester.tap(find.text('Second'));
      await tester.pumpAndSettle();
      expect(find.text('Second panel'), findsOneWidget);
      for (var i = 0; i < before.length; i++) {
        expect(tester.getRect(triggers.at(i)), before[i]);
      }
    }
  });

  testWidgets('enclosed focus preserves square corners against the panel', (
    tester,
  ) async {
    final manager = FocusManager.instance;
    final previousStrategy = manager.highlightStrategy;
    manager.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() => manager.highlightStrategy = previousStrategy);
    for (final (axis, direction, expected) in [
      (Axis.horizontal, TextDirection.ltr, [false, false, true, true]),
      (Axis.vertical, TextDirection.ltr, [false, true, false, true]),
      (Axis.vertical, TextDirection.rtl, [true, false, true, false]),
    ]) {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await _pump(
        tester,
        Tabs(
          variant: TabsVariant.enclosed,
          colorScheme: IdsColorScheme.tertiary,
          orientation: axis,
          defaultValue: 'first',
          children: [
            TabsList(
              children: [
                TabsTrigger(
                  value: 'first',
                  focusNode: focus,
                  child: const Text('First'),
                ),
              ],
            ),
            const TabsContent(value: 'first', child: Text('Panel')),
          ],
        ),
        direction: direction,
      );
      focus.requestFocus();
      await tester.pumpAndSettle();
      final paint = find.descendant(
        of: find.bySubtype<TabsTrigger>(),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint &&
              widget.foregroundPainter is ControlFocusRing,
        ),
      );
      final painter =
          tester.widget<CustomPaint>(paint).foregroundPainter!
              as ControlFocusRing;
      final colors = IdsProvider.of(tester.element(paint)).colors;
      expect(painter.color, colors.borderPrimaryStrong.withValues(alpha: .4));
      const size = Size(72, 36);
      final pixels = await tester.runAsync(() async {
        final recorder = PictureRecorder();
        final canvas = Canvas(recorder)..translate(8, 8);
        painter.paint(canvas, size);
        final picture = recorder.endRecording();
        final image = await picture.toImage(88, 52);
        final bytes = (await image.toByteData(
          format: ImageByteFormat.rawRgba,
        ))!;
        final pixels = [
          for (final (x, y) in [(6, 6), (81, 6), (6, 45), (81, 45)])
            bytes.getUint8((y * image.width + x) * 4 + 3) != 0,
        ];
        image.dispose();
        picture.dispose();
        return pixels;
      });
      expect(pixels, expected, reason: '$axis / $direction');
      final edges = await tester.runAsync(() async {
        final recorder = PictureRecorder();
        final canvas = Canvas(recorder);
        painter.shape.paint(
          canvas,
          Offset.zero & size,
          textDirection: direction,
        );
        final picture = recorder.endRecording();
        final image = await picture.toImage(
          size.width.toInt(),
          size.height.toInt(),
        );
        final bytes = (await image.toByteData(
          format: ImageByteFormat.rawRgba,
        ))!;
        final edges = [
          for (final (x, y) in [(36, 0), (71, 18), (36, 35), (0, 18)])
            bytes.getUint32((y * image.width + x) * 4),
        ];
        image.dispose();
        picture.dispose();
        return edges;
      });
      final primary =
          (colors.borderPrimaryStrong.toARGB32() << 8 & 0xffffffff) | 0xff;
      expect(edges, [
        primary,
        axis == Axis.vertical && direction == TextDirection.ltr ? 0 : primary,
        axis == Axis.horizontal ? 0 : primary,
        axis == Axis.vertical && direction == TextDirection.rtl ? 0 : primary,
      ]);
    }
  });

  testWidgets('horizontal tab bars fill bounded width without panel shifts', (
    tester,
  ) async {
    const tabs = Tabs(
      defaultValue: 'a',
      children: [
        TabsList(
          children: [
            TabsTrigger(value: 'a', child: Text('First')),
            TabsTrigger(value: 'b', child: Text('Second')),
          ],
        ),
        TabsContent(
          value: 'a',
          forceMount: true,
          child: SizedBox(width: 260, height: 24),
        ),
        TabsContent(
          value: 'b',
          forceMount: true,
          child: SizedBox(key: Key('smaller-panel'), width: 140, height: 24),
        ),
      ],
    );
    await _pump(tester, const Center(child: tabs));
    final bar = find.byType(TabsList);
    final before = tester.getRect(bar);
    expect(before.width, 300);
    await tester.tap(find.text('Second'));
    await tester.pumpAndSettle();
    expect(tester.getRect(bar), before);
    expect(tester.getSize(find.byKey(const Key('smaller-panel'))).width, 300);

    await _pump(
      tester,
      const SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: tabs,
      ),
    );
    expect(tester.getSize(bar).width, lessThan(300));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'automatic activation skips disabled tabs and uses logical arrows',
    (tester) async {
      final first = FocusNode();
      final last = FocusNode();
      addTearDown(first.dispose);
      addTearDown(last.dispose);
      final changes = <String>[];
      await _pump(
        tester,
        Tabs(
          onValueChange: changes.add,
          children: [
            TabsList(
              children: [
                TabsTrigger(
                  value: 'first',
                  focusNode: first,
                  child: const Text('First'),
                ),
                const TabsTrigger(
                  value: 'skip',
                  disabled: true,
                  child: Text('Skip'),
                ),
                TabsTrigger(
                  value: 'last',
                  focusNode: last,
                  child: const Text('Last'),
                ),
              ],
            ),
            const TabsContent(value: 'first', child: Text('First panel')),
            const TabsContent(value: 'last', child: Text('Last panel')),
          ],
        ),
        direction: TextDirection.rtl,
      );
      expect(find.text('First panel'), findsOneWidget);
      first.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(last.hasPrimaryFocus, isTrue);
      expect(find.text('Last panel'), findsOneWidget);
      expect(changes, ['last']);
    },
  );

  testWidgets('manual mode focuses on arrows and switches on Space', (
    tester,
  ) async {
    final first = FocusNode();
    final last = FocusNode();
    addTearDown(first.dispose);
    addTearDown(last.dispose);
    await _pump(
      tester,
      Tabs(
        defaultValue: 'first',
        activationMode: TabsActivationMode.manual,
        orientation: Axis.vertical,
        children: [
          TabsList(
            children: [
              TabsTrigger(
                value: 'first',
                focusNode: first,
                child: const Text('First'),
              ),
              TabsTrigger(
                value: 'last',
                focusNode: last,
                child: const Text('Last'),
              ),
            ],
          ),
          const TabsContent(value: 'first', child: Text('First panel')),
          const TabsContent(value: 'last', child: Text('Last panel')),
        ],
      ),
    );
    first.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(last.hasPrimaryFocus, isTrue);
    expect(find.text('First panel'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(find.text('Last panel'), findsOneWidget);
  });

  testWidgets(
    'controlled tabs stay selected until the caller updates the value',
    (tester) async {
      final archiveFocus = FocusNode();
      addTearDown(archiveFocus.dispose);
      final changes = <String>[];
      await _pump(
        tester,
        Tabs<String>(
          value: 'inbox',
          activationMode: TabsActivationMode.manual,
          onValueChange: changes.add,
          children: [
            TabsList(
              children: [
                TabsTrigger<String>(value: 'inbox', child: const Text('Inbox')),
                TabsTrigger<String>.builder(
                  value: 'archive',
                  focusNode: archiveFocus,
                  builder: (context, state) => const Text('Archive'),
                ),
                TabsTrigger<String>(value: 'sent', child: const Text('Sent')),
              ],
            ),
            TabsContent<String>(
              value: 'inbox',
              child: const Text('Inbox panel'),
            ),
            TabsContent<String>(
              value: 'archive',
              child: const Text('Archive panel'),
            ),
            TabsContent<String>(value: 'sent', child: const Text('Sent panel')),
          ],
        ),
      );
      await tester.tap(find.text('Archive'));
      await tester.pumpAndSettle();
      expect(archiveFocus.hasPrimaryFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(changes, ['archive', 'archive', 'archive']);
      expect(find.text('Inbox panel'), findsOneWidget);
      expect(find.text('Archive panel'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(changes.last, 'sent');
      expect(find.text('Inbox panel'), findsOneWidget);
    },
  );

  testWidgets('Tab moves from the selected trigger to a visible panel ring', (
    tester,
  ) async {
    final trigger = FocusNode();
    final panel = FocusNode();
    final focusManager = FocusManager.instance;
    final originalStrategy = focusManager.highlightStrategy;
    focusManager.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() => focusManager.highlightStrategy = originalStrategy);
    addTearDown(trigger.dispose);
    addTearDown(panel.dispose);
    await _pump(
      tester,
      Tabs(
        defaultValue: 'editor',
        children: [
          TabsList(
            children: [
              TabsTrigger(
                value: 'editor',
                focusNode: trigger,
                child: const Text('Editor'),
              ),
            ],
          ),
          TabsContent(
            value: 'editor',
            focusNode: panel,
            child: const TextField(),
          ),
        ],
      ),
    );
    final panelPaint = find.descendant(
      of: find.bySubtype<TabsContent>(),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint &&
            widget.foregroundPainter is ControlFocusRing,
      ),
    );
    double ringAlpha() =>
        (tester.widget<CustomPaint>(panelPaint.first).foregroundPainter!
                as ControlFocusRing)
            .color
            .a;

    trigger.requestFocus();
    await tester.pumpAndSettle();
    expect(ringAlpha(), 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(panel.hasPrimaryFocus, isTrue);
    expect(ringAlpha(), .4);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(panel.hasFocus, isTrue);
    expect(panel.hasPrimaryFocus, isFalse);
    expect(ringAlpha(), 0);
  });

  testWidgets('typed parts report the same value type as the root', (
    tester,
  ) async {
    final selected = ValueNotifier(_Section.docs);
    addTearDown(selected.dispose);
    final changes = <_Section>[];
    await _pump(
      tester,
      ValueListenableBuilder(
        valueListenable: selected,
        builder: (context, value, _) => Tabs(
          value: value,
          onValueChange: (_Section value) {
            changes.add(value);
            selected.value = value;
          },
          children: [
            TabsList(
              children: [
                TabsTrigger<_Section>(
                  value: _Section.docs,
                  child: const Text('Docs'),
                ),
                TabsTrigger<_Section>.builder(
                  value: _Section.api,
                  style: (state, base) => state.selected
                      ? ShapeDecoration(color: Colors.green, shape: base.shape)
                      : base,
                  builder: (context, state) {
                    final _Section value = state.value;
                    return Text(value.name);
                  },
                ),
              ],
            ),
            TabsContent<_Section>(
              value: _Section.docs,
              child: const Text('Guide'),
            ),
            TabsContent<_Section>.builder(
              value: _Section.api,
              builder: (context, state) {
                final _Section value = state.value;
                return Text('${value.name} reference');
              },
            ),
          ],
        ),
      ),
    );

    expect(find.text('Guide'), findsOneWidget);
    await tester.tap(find.text('api'));
    await tester.pumpAndSettle();
    expect(changes, [_Section.api]);
    expect(find.text('api reference'), findsOneWidget);
    final triggerSurface = tester.widget<AnimatedContainer>(
      find.ancestor(
        of: find.text('api'),
        matching: find.byType(AnimatedContainer),
      ),
    );
    expect((triggerSurface.decoration! as ShapeDecoration).color, Colors.green);
    selected.value = _Section.docs;
    await tester.pumpAndSettle();
    expect(find.text('Guide'), findsOneWidget);
    expect(changes, [_Section.api]);
  });

  testWidgets('trigger builder reports selection separately from press state', (
    tester,
  ) async {
    late TabsTriggerState<String> triggerState;
    await _pump(
      tester,
      Tabs(
        defaultValue: 'docs',
        children: [
          TabsList(
            children: [
              TabsTrigger.builder(
                value: 'docs',
                builder: (context, state) {
                  triggerState = state;
                  return const Text('Docs');
                },
              ),
              const TabsTrigger(value: 'api', child: Text('API')),
            ],
          ),
        ],
      ),
    );

    expect(triggerState.selected, isTrue);
    expect(triggerState.interaction.pressed, isFalse);
    await tester.tap(find.text('API'));
    await tester.pumpAndSettle();
    expect(triggerState.selected, isFalse);
    expect(triggerState.interaction.pressed, isFalse);
  });

  testWidgets('vertical tab paint fills the shared trigger width', (
    tester,
  ) async {
    await _pump(
      tester,
      const Tabs(
        defaultValue: 'api',
        orientation: Axis.vertical,
        variant: TabsVariant.pill,
        children: [
          TabsList(
            children: [
              TabsTrigger(value: 'docs', child: Text('Documentation')),
              TabsTrigger(value: 'api', child: Text('API')),
            ],
          ),
        ],
      ),
    );
    final tabs = find.bySubtype<TabsTrigger>();
    final first = tester.getSize(tabs.first);
    final last = tester.getSize(tabs.last);
    final surface = find.descendant(
      of: tabs.last,
      matching: find.byType(AnimatedContainer),
    );
    expect(last.width, first.width);
    expect(tester.getSize(surface).width, last.width);
  });

  testWidgets('clicking another tab after keyboard navigation hides the ring', (
    tester,
  ) async {
    final focusManager = FocusManager.instance;
    final strategy = focusManager.highlightStrategy;
    focusManager.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() => focusManager.highlightStrategy = strategy);

    final docsFocus = FocusNode();
    final apiFocus = FocusNode();
    addTearDown(docsFocus.dispose);
    addTearDown(apiFocus.dispose);
    await _pump(
      tester,
      Tabs(
        defaultValue: 'docs',
        children: [
          TabsList(
            children: [
              TabsTrigger(
                value: 'docs',
                focusNode: docsFocus,
                child: const Text('Docs'),
              ),
              TabsTrigger(
                value: 'api',
                focusNode: apiFocus,
                child: const Text('API'),
              ),
            ],
          ),
        ],
      ),
    );

    double ringAlpha(FocusNode focus) {
      final trigger = find.byWidgetPredicate(
        (widget) => widget is TabsTrigger && widget.focusNode == focus,
      );
      final paints = tester.widgetList<CustomPaint>(
        find.descendant(of: trigger, matching: find.byType(CustomPaint)),
      );
      return paints
          .map((paint) => paint.foregroundPainter)
          .whereType<ControlFocusRing>()
          .single
          .color
          .a;
    }

    await tester.tap(find.text('Docs'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(apiFocus.hasPrimaryFocus, isTrue);
    expect(ringAlpha(apiFocus), .4);

    await tester.tap(find.text('Docs'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(docsFocus.hasPrimaryFocus, isTrue);
    expect(docsFocus.skipTraversal, isFalse);
    expect(ringAlpha(docsFocus), 0);
    expect(ringAlpha(apiFocus), 0);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(ringAlpha(apiFocus), .4);
  });

  testWidgets(
    'forceMount preserves input and keeps its hidden panel offstage',
    (tester) async {
      final input = FocusNode();
      final preview = FocusNode();
      addTearDown(input.dispose);
      addTearDown(preview.dispose);
      await _pump(
        tester,
        Tabs(
          defaultValue: 'editor',
          children: [
            const TabsList(
              children: [
                TabsTrigger(value: 'editor', child: Text('Editor')),
                TabsTrigger(value: 'help', child: Text('Help')),
              ],
            ),
            TabsContent(
              value: 'editor',
              forceMount: true,
              child: TextField(focusNode: input),
            ),
            TabsContent(
              value: 'help',
              focusNode: preview,
              forceMount: true,
              skipTraversal: true,
              child: const Text('Help panel'),
            ),
          ],
        ),
      );
      await tester.enterText(find.byType(material.TextField), 'draft');
      await tester.tap(find.text('Help'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(TextField, skipOffstage: false), findsOneWidget);
      expect(input.canRequestFocus, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(preview.hasPrimaryFocus, isFalse);
      expect(input.hasFocus, isFalse);
      preview.requestFocus();
      await tester.pump();
      expect(preview.hasPrimaryFocus, isTrue);
      await tester.tap(find.text('Editor'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<material.TextField>(find.byType(material.TextField))
            .controller!
            .text,
        'draft',
      );
    },
  );
}
