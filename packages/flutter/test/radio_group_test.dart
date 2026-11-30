import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide RadioGroup;
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';

import 'test_theme.dart';

enum Plan { free, pro, team }

class Plans extends StatefulWidget {
  const Plans({
    super.key,
    this.initial = Plan.free,
    this.enabled = true,
    this.readOnly = false,
    this.invalid = false,
    this.size,
    this.variant,
    this.orientation = Axis.vertical,
    this.disabledPlan,
    this.radioSize,
    this.semanticLabel,
    this.changes,
  });

  final Plan? initial;
  final bool enabled;
  final bool readOnly;
  final bool invalid;
  final IdsSize? size;
  final RadioVariant? variant;
  final Axis orientation;
  final Plan? disabledPlan;
  final IdsSize? radioSize;
  final String? semanticLabel;
  final List<Plan>? changes;

  @override
  State<Plans> createState() => _PlansState();
}

class _PlansState extends State<Plans> {
  late Plan? _plan = widget.initial;

  @override
  Widget build(BuildContext context) => RadioGroup<Plan>(
    value: _plan,
    onChanged: widget.enabled
        ? (plan) {
            widget.changes?.add(plan);
            setState(() => _plan = plan);
          }
        : null,
    readOnly: widget.readOnly,
    invalid: widget.invalid,
    size: widget.size,
    variant: widget.variant,
    orientation: widget.orientation,
    semanticLabel: '구독 플랜',
    children: [
      for (final plan in Plan.values)
        Radio(
          value: plan,
          disabled: plan == widget.disabledPlan,
          size: widget.radioSize,
          semanticLabel: widget.semanticLabel,
          label: Text(plan.name),
        ),
    ],
  );
}

Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  WidgetsApp(
    color: const Color(0xFF000000),
    builder: (context, _) => FocusScope(
      autofocus: true,
      child: IdsProvider(
        theme: testTheme,
        child: Align(alignment: Alignment.topLeft, child: child),
      ),
    ),
  ),
);

Finder radio(Plan plan) => find.byWidgetPredicate(
  (widget) => widget is Radio<Plan> && widget.value == plan,
);

Finder circle(Plan plan) =>
    find.descendant(of: radio(plan), matching: find.byType(AnimatedContainer));

bool checked(WidgetTester tester, Plan plan) =>
    tester.getSemantics(radio(plan)).flagsCollection.isChecked ==
    CheckedState.isTrue;

bool focused(WidgetTester tester, Plan plan) =>
    Focus.of(tester.element(circle(plan))).hasPrimaryFocus;

void main() {
  testWidgets('pressing a radio or its label chooses it', (tester) async {
    final semantics = tester.ensureSemantics();
    final changes = <Plan>[];
    await pump(tester, Plans(changes: changes));
    expect(checked(tester, Plan.free), isTrue);

    await tester.tap(circle(Plan.pro));
    await tester.pumpAndSettle();
    expect(checked(tester, Plan.pro), isTrue);
    expect(checked(tester, Plan.free), isFalse);

    await tester.tap(find.text('team'));
    await tester.pumpAndSettle();
    expect(checked(tester, Plan.team), isTrue);

    await tester.tap(find.text('team'));
    expect(changes, [Plan.pro, Plan.team]);
    semantics.dispose();
  });

  testWidgets('each radio is named by its label inside a radio group', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, const Plans());
    expect(
      tester.getSemantics(radio(Plan.free)),
      matchesSemantics(
        label: 'free',
        hasCheckedState: true,
        isChecked: true,
        isInMutuallyExclusiveGroup: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    expect(find.semantics.byLabel('구독 플랜'), findsOne);
    semantics.dispose();
  });

  testWidgets('arrow keys move and choose, skipping a disabled radio', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final changes = <Plan>[];
    await pump(tester, Plans(disabledPlan: Plan.pro, changes: changes));

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(focused(tester, Plan.free), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(focused(tester, Plan.team), isTrue);
    expect(checked(tester, Plan.team), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(focused(tester, Plan.free), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pumpAndSettle();
    expect(focused(tester, Plan.team), isTrue);
    expect(checked(tester, Plan.team), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pumpAndSettle();
    expect(focused(tester, Plan.free), isTrue);
    expect(changes, [Plan.team, Plan.free, Plan.team, Plan.free]);
    semantics.dispose();
  });

  testWidgets('Tab enters at the chosen radio and Space chooses', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, const Plans(initial: Plan.pro));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(focused(tester, Plan.pro), isTrue);
    await tester.pumpAndSettle();
    final ring =
        (tester.widget<AnimatedContainer>(circle(Plan.pro)).decoration!
                as ShapeDecoration)
            .shadows!
            .last;
    expect(ring.spreadRadius, 3);

    await pump(tester, const Plans(key: ValueKey('empty'), initial: null));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(focused(tester, Plan.free), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(checked(tester, Plan.free), isTrue);
    semantics.dispose();
  });

  testWidgets('read only keeps the choice but lets focus move', (tester) async {
    final semantics = tester.ensureSemantics();
    final changes = <Plan>[];
    await pump(tester, Plans(readOnly: true, changes: changes));

    await tester.tap(circle(Plan.pro));
    await tester.pumpAndSettle();
    expect(checked(tester, Plan.free), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(focused(tester, Plan.team), isTrue);
    expect(checked(tester, Plan.free), isTrue);
    expect(changes, isEmpty);
    semantics.dispose();
  });

  testWidgets('a group without onChanged disables every radio', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, const Plans(enabled: false));
    await tester.tap(circle(Plan.pro), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(checked(tester, Plan.free), isTrue);
    expect(
      tester.getSemantics(radio(Plan.pro)).flagsCollection.isEnabled,
      Tristate.isFalse,
    );
    expect(
      tester
          .widget<Opacity>(
            find
                .descendant(of: radio(Plan.pro), matching: find.byType(Opacity))
                .first,
          )
          .opacity,
      0.5,
    );
    semantics.dispose();
  });

  testWidgets('size comes from the radio, the group, then the Field', (
    tester,
  ) async {
    await pump(tester, const Plans());
    expect(tester.getSize(circle(Plan.free)), const Size.square(16));

    await pump(
      tester,
      const Field(
        children: [Plans(size: IdsSize.tiny, radioSize: IdsSize.standard)],
      ),
    );
    expect(tester.getSize(circle(Plan.free)), const Size.square(16));

    await pump(tester, const Plans(size: IdsSize.tiny));
    expect(tester.getSize(circle(Plan.free)), const Size.square(14));

    await pump(tester, const Field(size: IdsSize.tiny, children: [Plans()]));
    expect(tester.getSize(circle(Plan.free)), const Size.square(14));
  });

  testWidgets('draws its variant, and danger when invalid', (tester) async {
    ShapeDecoration decoration() =>
        tester.widget<AnimatedContainer>(circle(Plan.pro)).decoration!
            as ShapeDecoration;
    BorderSide side() => (decoration().shape as CircleBorder).side;
    final ids = IdsProvider.of;

    await pump(tester, const Plans());
    final context = tester.element(circle(Plan.pro));
    final colors = ids(context).colors;
    expect(decoration().color, ids(context).componentColors.bgControlOutline);
    expect(side().color, ids(context).componentColors.borderControlOutline);

    await pump(tester, const Plans(variant: RadioVariant.soft));
    expect(decoration().color, colors.bgNeutralSoft);
    expect(side().color.a, 0);

    await pump(tester, const Plans(invalid: true));
    expect(side().color, colors.borderDangerStrong);

    ShapeDecoration chosen() =>
        tester.widget<AnimatedContainer>(circle(Plan.free)).decoration!
            as ShapeDecoration;
    expect(chosen().color, colors.bgDangerSolid);
    await pump(tester, const Plans(key: ValueKey('valid')));
    expect(chosen().color, colors.bgPrimarySolid);
    expect((chosen().shape as CircleBorder).side.color, colors.bgPrimarySolid);
  });

  testWidgets('lays its radios in a column or a wrapping row', (tester) async {
    await pump(tester, const Plans());
    expect(
      tester.getTopLeft(radio(Plan.pro)).dy -
          tester.getBottomLeft(radio(Plan.free)).dy,
      12,
    );

    await pump(tester, const Plans(orientation: Axis.horizontal));
    expect(
      tester.getTopLeft(radio(Plan.pro)).dx -
          tester.getTopRight(radio(Plan.free)).dx,
      24,
    );
  });

  testWidgets('a disabled Field disables its radios and fades once', (
    tester,
  ) async {
    final changes = <Plan>[];
    await pump(
      tester,
      Field(disabled: true, children: [Plans(changes: changes)]),
    );
    await tester.tap(circle(Plan.pro), warnIfMissed: false);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(changes, isEmpty);
    expect(focused(tester, Plan.free), isFalse);
    expect(
      find.descendant(
        of: radio(Plan.pro),
        matching: find.byWidgetPredicate(
          (widget) => widget is Opacity && widget.opacity < 1,
        ),
      ),
      findsNothing,
    );
  });

  testWidgets('a semantic label replaces the label in the name', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, const Plans(semanticLabel: 'plan'));
    expect(tester.getSemantics(radio(Plan.free)).label, 'plan');
    semantics.dispose();
  });

  testWidgets('left and right follow the screen in right to left', (
    tester,
  ) async {
    await pump(
      tester,
      const Directionality(
        textDirection: TextDirection.rtl,
        child: Plans(orientation: Axis.horizontal),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      tester.getCenter(radio(Plan.pro)).dx,
      lessThan(tester.getCenter(radio(Plan.free)).dx),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(focused(tester, Plan.pro), isTrue);
    expect(checked(tester, Plan.pro), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(focused(tester, Plan.team), isTrue);
  });

  testWidgets('focusing the group hands focus to the chosen radio', (
    tester,
  ) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    Widget group(Plan? value, {bool autofocus = false}) => RadioGroup<Plan>(
      value: value,
      onChanged: (_) {},
      focusNode: node,
      autofocus: autofocus,
      children: [
        for (final plan in Plan.values)
          Radio(value: plan, disabled: plan == Plan.free),
      ],
    );

    await pump(tester, group(Plan.team, autofocus: true));
    await tester.pump();
    expect(focused(tester, Plan.team), isTrue);

    await pump(
      tester,
      KeyedSubtree(key: const ValueKey(2), child: group(null)),
    );
    node.requestFocus();
    await tester.pump();
    expect(focused(tester, Plan.pro), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(node.hasPrimaryFocus, isFalse);
  });

  testWidgets('a Radio outside a RadioGroup is a mistake', (tester) async {
    await pump(tester, const Radio(value: Plan.free));
    expect(
      tester.takeException(),
      isA<AssertionError>().having(
        (error) => error.message,
        'message',
        'Radio<Plan> must be rendered inside a RadioGroup<Plan>.',
      ),
    );
  });
}
