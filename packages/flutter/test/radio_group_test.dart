import 'dart:ui'
    show CheckedState, PointerDeviceKind, SemanticsValidationResult, Tristate;

import 'package:flutter/rendering.dart' show SemanticsNode;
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

ShapeDecoration look(WidgetTester tester, Plan plan) =>
    tester.widget<AnimatedContainer>(circle(plan)).decoration!
        as ShapeDecoration;

Color edgeOf(WidgetTester tester, Plan plan) =>
    (look(tester, plan).shape as CircleBorder).side.color;

IdsColors colorsOf(WidgetTester tester) =>
    IdsProvider.of(tester.element(circle(Plan.free))).colors;

double opacityOf(WidgetTester tester, Plan plan) => tester
    .widget<Opacity>(
      find.descendant(of: radio(plan), matching: find.byType(Opacity)).first,
    )
    .opacity;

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

  testWidgets('a vertical group fills its width and the whole row presses', (
    tester,
  ) async {
    final changes = <Plan>[];
    await pump(tester, SizedBox(width: 300, child: Plans(changes: changes)));
    expect(tester.getSize(find.byType(RadioGroup<Plan>)).width, 300);
    expect(tester.getSize(radio(Plan.pro)).width, 300);
    await tester.tapAt(
      tester.getRect(radio(Plan.pro)).centerRight - const Offset(4, 0),
    );
    expect(changes, [Plan.pro]);

    await pump(tester, const Row(children: [Plans()]));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(RadioGroup<Plan>)).width, lessThan(300));
  });

  testWidgets('announces invalid and required on the group and its radios', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      const Field(required: true, invalid: true, children: [Plans()]),
    );
    final group = find.semantics.byLabel('구독 플랜').evaluate().single;
    expect(group.validationResult, SemanticsValidationResult.invalid);
    expect(group.flagsCollection.isRequired, Tristate.isTrue);
    expect(
      tester.getSemantics(radio(Plan.pro)).validationResult,
      SemanticsValidationResult.invalid,
    );
    semantics.dispose();
  });

  testWidgets('a custom indicator takes the dot size and color', (
    tester,
  ) async {
    late Color? color;
    late double? size;
    await pump(
      tester,
      RadioGroup<bool>(
        value: true,
        onChanged: (_) {},
        children: [
          Radio(
            value: true,
            semanticLabel: 'star',
            indicator: Builder(
              builder: (context) {
                color = IconTheme.of(context).color;
                size = IconTheme.of(context).size;
                return const SizedBox.expand();
              },
            ),
          ),
        ],
      ),
    );
    final colors = IdsProvider.of(
      tester.element(find.byType(Radio<bool>)),
    ).colors;
    expect(color, colors.textOnPrimarySolid);
    expect(size, 8);
    expect(
      tester.getSize(
        find
            .descendant(
              of: find.byType(AnimatedScale),
              matching: find.byType(SizedBox),
            )
            .first,
      ),
      const Size.square(8),
    );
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

  testWidgets('a tiny invalid radio hands a custom indicator 6 and danger', (
    tester,
  ) async {
    late Color? iconColor;
    late Color? textColor;
    late double? size;
    await pump(
      tester,
      RadioGroup<bool>(
        value: true,
        onChanged: (_) {},
        size: IdsSize.tiny,
        invalid: true,
        children: [
          Radio(
            value: true,
            semanticLabel: 'star',
            indicator: Builder(
              builder: (context) {
                iconColor = IconTheme.of(context).color;
                textColor = DefaultTextStyle.of(context).style.color;
                size = IconTheme.of(context).size;
                return const SizedBox.expand();
              },
            ),
          ),
        ],
      ),
    );
    final colors = IdsProvider.of(
      tester.element(find.byType(Radio<bool>)),
    ).colors;
    expect(iconColor, colors.textOnDangerSolid);
    expect(textColor, colors.textOnDangerSolid);
    expect(size, 6);
    expect(
      tester.getSize(
        find
            .descendant(
              of: find.byType(AnimatedScale),
              matching: find.byType(SizedBox),
            )
            .first,
      ),
      const Size.square(6),
    );
  });

  testWidgets('the dot of an unchecked radio is faded out at half size', (
    tester,
  ) async {
    await pump(tester, const Plans());
    AnimatedOpacity fade(Plan plan) => tester.widget<AnimatedOpacity>(
      find.descendant(of: radio(plan), matching: find.byType(AnimatedOpacity)),
    );
    AnimatedScale scale(Plan plan) => tester.widget<AnimatedScale>(
      find.descendant(of: radio(plan), matching: find.byType(AnimatedScale)),
    );
    expect(fade(Plan.pro).opacity, 0);
    expect(scale(Plan.pro).scale, 0.5);
    expect(fade(Plan.free).opacity, 1);
    expect(scale(Plan.free).scale, 1);
  });

  testWidgets('reduced motion checks a radio in one frame', (tester) async {
    await pump(
      tester,
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: const Plans(),
        ),
      ),
    );
    expect(
      tester.widget<AnimatedContainer>(circle(Plan.pro)).duration,
      Duration.zero,
    );
    await tester.tap(circle(Plan.pro));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    final colors = colorsOf(tester);
    final drawn = tester.widget<DecoratedBox>(
      find
          .descendant(of: circle(Plan.pro), matching: find.byType(DecoratedBox))
          .first,
    );
    expect((drawn.decoration as ShapeDecoration).color, colors.bgPrimarySolid);
    expect(
      tester
          .widget<FadeTransition>(
            find.descendant(
              of: radio(Plan.pro),
              matching: find.byType(FadeTransition),
            ),
          )
          .opacity
          .value,
      1,
    );
    expect(
      tester
          .widget<ScaleTransition>(
            find.descendant(
              of: radio(Plan.free),
              matching: find.byType(ScaleTransition),
            ),
          )
          .scale
          .value,
      0.5,
    );
  });

  testWidgets('hovering darkens the edge, and the soft fill too', (
    tester,
  ) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: const Offset(500, 500));

    await pump(tester, const Plans());
    final colors = colorsOf(tester);
    final control = IdsProvider.of(
      tester.element(circle(Plan.pro)),
    ).componentColors;
    await mouse.moveTo(tester.getCenter(circle(Plan.pro)));
    await tester.pumpAndSettle();
    expect(edgeOf(tester, Plan.pro), colors.textNeutral);
    expect(look(tester, Plan.pro).color, control.bgControlOutline);

    await mouse.moveTo(tester.getCenter(circle(Plan.free)));
    await tester.pumpAndSettle();
    expect(edgeOf(tester, Plan.pro), control.borderControlOutline);
    expect(look(tester, Plan.free).color, colors.bgPrimarySolid);
    expect(edgeOf(tester, Plan.free), colors.bgPrimarySolid);

    await mouse.moveTo(const Offset(500, 500));
    await pump(tester, const Plans(variant: RadioVariant.soft));
    await mouse.moveTo(tester.getCenter(circle(Plan.pro)));
    await tester.pumpAndSettle();
    expect(edgeOf(tester, Plan.pro), colors.textNeutral);
    expect(
      look(tester, Plan.pro).color,
      Color.lerp(
        colors.bgNeutralSoft,
        colors.textNeutralStrong,
        IdsStateOpacity.hover,
      ),
    );
  });

  testWidgets('a disabled radio fades, refuses a press and says so', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final changes = <Plan>[];
    await pump(tester, Plans(disabledPlan: Plan.pro, changes: changes));
    expect(opacityOf(tester, Plan.pro), 0.5);
    expect(opacityOf(tester, Plan.free), 1);
    expect(
      tester
          .widget<MouseRegion>(
            find
                .descendant(
                  of: radio(Plan.pro),
                  matching: find.byType(MouseRegion),
                )
                .first,
          )
          .cursor,
      SystemMouseCursors.forbidden,
    );
    expect(
      tester.getSemantics(radio(Plan.pro)).flagsCollection.isEnabled,
      Tristate.isFalse,
    );

    await tester.tap(circle(Plan.pro), warnIfMissed: false);
    await tester.tap(find.text('pro'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(changes, isEmpty);
    expect(checked(tester, Plan.free), isTrue);
    expect(focused(tester, Plan.pro), isFalse);
    semantics.dispose();
  });

  testWidgets('the label text and its gap follow the size', (tester) async {
    Future<(TextStyle, double)> label(IdsSize size) async {
      await pump(tester, Plans(size: size));
      return (
        DefaultTextStyle.of(tester.element(find.text('free'))).style,
        tester.getTopLeft(find.text('free')).dx -
            tester.getTopRight(circle(Plan.free)).dx,
      );
    }

    final (standard, standardGap) = await label(IdsSize.standard);
    final ids = IdsProvider.of(tester.element(circle(Plan.free)));
    expect(
      standard,
      ids.textStyle(
        IdsTypography.bodyB3Regular,
        color: ids.colors.textNeutralStrong,
      ),
    );
    expect(standardGap, 8);

    final (tiny, tinyGap) = await label(IdsSize.tiny);
    expect(
      tiny,
      ids.textStyle(
        IdsTypography.captionC1Regular,
        color: ids.colors.textNeutralStrong,
      ),
    );
    expect(tinyGap, 6);
  });

  testWidgets('a focused invalid radio rings in danger', (tester) async {
    await pump(tester, const Plans(initial: null, invalid: true));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(focused(tester, Plan.free), isTrue);
    final colors = colorsOf(tester);
    final danger = colors.borderDangerStrong;
    expect(edgeOf(tester, Plan.free), danger);
    final ring = look(tester, Plan.free).shadows!.single;
    expect(ring.color, danger.withValues(alpha: danger.a * 0.4));
    expect(ring.spreadRadius, 3);
    expect(look(tester, Plan.pro).shadows, isEmpty);

    await pump(tester, const Plans(key: ValueKey('valid'), initial: null));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final primary = colors.borderPrimaryStrong;
    expect(edgeOf(tester, Plan.free), primary);
    expect(
      look(tester, Plan.free).shadows!.single.color,
      primary.withValues(alpha: primary.a * 0.4),
    );
  });

  testWidgets(
    'on Apple platforms a radio is selected or hinted as not selected',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, const Plans());
      final chosen = tester.getSemantics(radio(Plan.free));
      final other = tester.getSemantics(radio(Plan.pro));
      expect(chosen.flagsCollection.isSelected, Tristate.isTrue);
      expect(chosen.hint, isEmpty);
      expect(other.flagsCollection.isSelected, Tristate.isFalse);
      expect(other.hint, 'Not selected');
      semantics.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  testWidgets(
    'elsewhere a radio carries no selected flag and no hint',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, const Plans());
      for (final plan in [Plan.free, Plan.pro]) {
        final node = tester.getSemantics(radio(plan));
        expect(node.flagsCollection.isSelected, Tristate.none);
        expect(node.hint, isEmpty);
      }
      semantics.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.windows,
    }),
  );

  testWidgets('a read only group is announced as read only', (tester) async {
    final semantics = tester.ensureSemantics();
    SemanticsNode group() => find.semantics.byLabel('구독 플랜').evaluate().single;

    await pump(tester, const Plans(readOnly: true));
    expect(group().flagsCollection.isReadOnly, isTrue);

    await pump(tester, const Plans());
    expect(group().flagsCollection.isReadOnly, isFalse);
    semantics.dispose();
  });

  testWidgets('Home and End move focus in a read only group but keep the '
      'choice', (tester) async {
    final semantics = tester.ensureSemantics();
    final changes = <Plan>[];
    await pump(
      tester,
      Plans(initial: Plan.pro, readOnly: true, changes: changes),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(focused(tester, Plan.pro), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pumpAndSettle();
    expect(focused(tester, Plan.team), isTrue);
    expect(checked(tester, Plan.pro), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pumpAndSettle();
    expect(focused(tester, Plan.free), isTrue);
    expect(checked(tester, Plan.pro), isTrue);
    expect(changes, isEmpty);
    semantics.dispose();
  });

  testWidgets('an invalid Field draws its radios in danger', (tester) async {
    await pump(tester, const Field(invalid: true, children: [Plans()]));
    final colors = colorsOf(tester);
    expect(edgeOf(tester, Plan.pro), colors.borderDangerStrong);
    expect(look(tester, Plan.free).color, colors.bgDangerSolid);
  });

  testWidgets("a radio's own variant wins over the group's", (tester) async {
    await pump(
      tester,
      RadioGroup<Plan>(
        value: Plan.free,
        onChanged: (_) {},
        variant: RadioVariant.soft,
        children: const [
          Radio(value: Plan.free, semanticLabel: 'free'),
          Radio(
            value: Plan.pro,
            variant: RadioVariant.outline,
            semanticLabel: 'pro',
          ),
          Radio(value: Plan.team, semanticLabel: 'team'),
        ],
      ),
    );
    final colors = colorsOf(tester);
    final control = IdsProvider.of(
      tester.element(circle(Plan.pro)),
    ).componentColors;
    expect(look(tester, Plan.pro).color, control.bgControlOutline);
    expect(edgeOf(tester, Plan.pro), control.borderControlOutline);
    expect(look(tester, Plan.team).color, colors.bgNeutralSoft);
    expect(edgeOf(tester, Plan.team).a, 0);
  });

  testWidgets('a wrapping row keeps 12 between its lines', (tester) async {
    await pump(
      tester,
      const SizedBox(width: 100, child: Plans(orientation: Axis.horizontal)),
    );
    final free = tester.getRect(radio(Plan.free));
    final pro = tester.getRect(radio(Plan.pro));
    final team = tester.getRect(radio(Plan.team));
    expect(pro.left, free.left);
    expect(pro.top - free.bottom, 12);
    expect(team.top - pro.bottom, 12);
  });

  testWidgets('Home and End follow reading order in right to left', (
    tester,
  ) async {
    final changes = <Plan>[];
    await pump(
      tester,
      Directionality(
        textDirection: TextDirection.rtl,
        child: Plans(orientation: Axis.horizontal, changes: changes),
      ),
    );
    expect(
      tester.getCenter(radio(Plan.team)).dx,
      lessThan(tester.getCenter(radio(Plan.free)).dx),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(focused(tester, Plan.free), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pumpAndSettle();
    expect(focused(tester, Plan.team), isTrue);
    expect(checked(tester, Plan.team), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pumpAndSettle();
    expect(focused(tester, Plan.free), isTrue);
    expect(changes, [Plan.team, Plan.free]);
  });

  testWidgets('Tab enters at the first enabled radio while the chosen one is '
      'disabled, and at the chosen one once it is enabled', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, const Plans(disabledPlan: Plan.free));
    await tester.pumpAndSettle();
    expect(checked(tester, Plan.free), isTrue);
    expect(look(tester, Plan.free).color, colorsOf(tester).bgPrimarySolid);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(focused(tester, Plan.pro), isTrue);
    expect(checked(tester, Plan.free), isTrue);

    FocusManager.instance.primaryFocus!.unfocus();
    await pump(tester, const Plans());
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(focused(tester, Plan.free), isTrue);
    semantics.dispose();
  });
}
