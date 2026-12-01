import 'package:flutter/material.dart' hide IconButton, TextField;
import 'package:flutter/material.dart' as material show TextField;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';

import 'test_theme.dart';

Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: IdsProvider(
        theme: testTheme,
        locale: IdsLocale.ko,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 300, child: child),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('tapping the shell padding focuses the native input', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pump(tester, TextField(focusNode: focus));

    final bounds = tester.getRect(find.byType(TextField));
    await tester.tapAt(bounds.centerLeft.translate(2, 0));
    await tester.pumpAndSettle();
    expect(focus.hasPrimaryFocus, isTrue);
  });

  testWidgets('clear button end padding follows the theme scale', (
    tester,
  ) async {
    await pump(
      tester,
      const IdsProviderScope(
        theme: IdsThemeOverrides(scale: 1.5),
        child: TextField(defaultValue: 'IDS', clearable: true),
      ),
    );

    final field = tester.getRect(find.byType(TextField));
    final clear = tester.getRect(find.byType(IconButton));
    expect(field.right - clear.right, 6);
  });

  testWidgets('dark outline uses the field surface and border tokens', (
    tester,
  ) async {
    await pump(
      tester,
      const IdsProviderScope(mode: IdsMode.dark, child: TextField()),
    );

    final surface = find.byType(AnimatedContainer);
    final theme = IdsProvider.of(tester.element(surface)).resolved;
    final decoration =
        tester.widget<AnimatedContainer>(surface).decoration!
            as ShapeDecoration;
    expect(decoration.color, theme.componentColors.bgFieldOutline);
    expect(
      (decoration.shape as RoundedRectangleBorder).side.color,
      theme.componentColors.borderFieldOutline,
    );
  });

  testWidgets('validation uses Field spacing and styling and clears on reset', (
    tester,
  ) async {
    final form = GlobalKey<FormState>();
    await pump(
      tester,
      Form(
        key: form,
        child: const Field(
          required: true,
          children: [
            FieldLabel(child: Text('Name')),
            TextField(),
            FieldHint(child: Text('Hint')),
          ],
        ),
      ),
    );

    final label = find.text('Name');
    final error = find.text(IdsLocale.ko.messages.textFieldRequired);
    final surface = find
        .descendant(
          of: find.byType(TextField),
          matching: find.byType(AnimatedContainer),
        )
        .first;
    final colors = IdsProvider.of(tester.element(label)).colors;
    Color? labelColor() =>
        DefaultTextStyle.of(tester.element(label)).style.color;
    expect(labelColor(), colors.textNeutralStrong);
    expect(form.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();

    expect(labelColor(), colors.textDanger);
    expect(find.text('Hint'), findsNothing);
    expect(tester.widget<Text>(error).style!.fontSize, 14);
    expect(tester.getTopLeft(error).dy - tester.getBottomLeft(surface).dy, 8);

    form.currentState!.reset();
    await tester.pumpAndSettle();
    expect(labelColor(), colors.textNeutralStrong);
    expect(error, findsNothing);
    expect(find.text('Hint'), findsOneWidget);
  });

  testWidgets('a provider update preserves the first registered input', (
    tester,
  ) async {
    final first = FocusNode();
    final second = FocusNode();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    var mode = IdsMode.light;
    late StateSetter rebuild;
    await pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) {
          rebuild = setState;
          return Field(
            children: [
              const FieldLabel(child: Text('Name')),
              IdsProviderScope(
                mode: mode,
                child: TextField(focusNode: first),
              ),
              TextField(focusNode: second),
            ],
          );
        },
      ),
    );

    rebuild(() => mode = IdsMode.dark);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name'));
    await tester.pumpAndSettle();
    expect(first.hasPrimaryFocus, isTrue);
    expect(second.hasPrimaryFocus, isFalse);
  });

  testWidgets(
    'moves the focus ring with the input rather than a trailing action',
    (tester) async {
      await pump(
        tester,
        TextField(
          semanticLabel: 'Search',
          trailing: IconButton(
            icon: const Icon(Icons.copy),
            semanticLabel: 'Copy',
            onPressed: () {},
          ),
        ),
      );
      final surface = find
          .descendant(
            of: find.byType(TextField),
            matching: find.byType(AnimatedContainer),
          )
          .first;
      final colors = IdsProvider.of(tester.element(surface)).colors;
      Color border() =>
          ((tester.widget<AnimatedContainer>(surface).decoration!
                          as ShapeDecoration)
                      .shape
                  as RoundedRectangleBorder)
              .side
              .color;

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(border(), colors.borderPrimaryStrong);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).selectionColor,
        colors.bgPrimarySolid.withValues(alpha: .3),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(border(), colors.borderNeutral);
    },
  );

  testWidgets(
    'Field label focuses the input and supplies size, name and required validation',
    (tester) async {
      final form = GlobalKey<FormState>();
      await pump(
        tester,
        Form(
          key: form,
          child: const Field(
            size: IdsSize.tiny,
            required: true,
            children: [
              FieldLabel(child: Text('Name')),
              TextField(),
            ],
          ),
        ),
      );
      final input = find.byType(material.TextField);
      expect(tester.getSize(find.byType(TextField)).height, 32);
      expect(find.bySemanticsLabel('Name'), findsAtLeastNWidgets(1));
      await tester.tap(find.text('Name'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<material.TextField>(input).focusNode!.hasFocus,
        isTrue,
      );
      expect(form.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.bySemanticsLabel(RegExp('값을 입력해 주세요')), findsOneWidget);
      await tester.enterText(input, 'Ada');
      expect(form.currentState!.validate(), isTrue);
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'Clear and Escape keep input focus and reset restores the default silently',
    (tester) async {
      final form = GlobalKey<FormState>();
      final values = <String>[];
      await pump(
        tester,
        Form(
          key: form,
          child: TextField(
            defaultValue: 'saved',
            clearable: true,
            semanticLabel: 'Search',
            onValueChange: values.add,
          ),
        ),
      );
      final input = find.byType(material.TextField);
      final editable = tester.widget<material.TextField>(input);
      final clear = find.byType(IconButton);
      expect(clear, findsOneWidget);
      await tester.tap(input);
      await tester.pumpAndSettle();
      await tester.tap(clear);
      await tester.pumpAndSettle();
      expect(editable.focusNode!.hasFocus, isTrue);
      expect(editable.controller!.text, '');
      expect(clear, findsNothing);
      await tester.enterText(input, 'new');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(editable.controller!.text, '');
      expect(editable.focusNode!.hasFocus, isTrue);
      expect(values, ['', 'new', '']);
      form.currentState!.reset();
      await tester.pumpAndSettle();
      expect(editable.controller!.text, 'saved');
      expect(clear, findsOneWidget);
      expect(values, ['', 'new', '']);
    },
  );

  testWidgets('controller changes are silent and Field disabled blocks edits', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'initial');
    addTearDown(controller.dispose);
    final form = GlobalKey<FormState>();
    final values = <String>[];
    final saved = <String?>[];
    bool disabled = false;
    late StateSetter update;
    await pump(
      tester,
      Form(
        key: form,
        child: StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return Field(
              disabled: disabled,
              children: [
                const FieldLabel(child: Text('Name')),
                TextField(
                  controller: controller,
                  clearable: true,
                  onValueChange: values.add,
                  onSaved: saved.add,
                ),
              ],
            );
          },
        ),
      ),
    );
    controller.text = 'programmatic';
    await tester.pump();
    form.currentState!.save();
    expect(saved, ['programmatic']);
    expect(values, isEmpty);
    expect(find.byType(IconButton), findsOneWidget);
    update(() => disabled = true);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name'));
    await tester.pumpAndSettle();
    final input = tester.widget<material.TextField>(
      find.byType(material.TextField),
    );
    expect(input.enabled, isFalse);
    expect(input.focusNode!.hasFocus, isFalse);
    expect(find.byType(IconButton), findsNothing);
    form.currentState!.reset();
    await tester.pumpAndSettle();
    expect(controller.text, 'initial');
    expect(values, isEmpty);
  });
}
