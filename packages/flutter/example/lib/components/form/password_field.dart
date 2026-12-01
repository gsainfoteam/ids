import 'package:flutter/material.dart' hide IconButton, TextField;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart' hide Field;

import '../../catalog/showcase.dart';
import '../../catalog/strings.dart';

const _variants = [IdsVariant.outline, IdsVariant.soft, IdsVariant.ghost];

final passwordField = WidgetbookComponent(
  name: 'PasswordField',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) {
        final strings = context.strings.demo.passwordField;
        return SizedBox(
          width: context.dimension(320),
          child: PasswordField(
            variant: context.knobs.object.segmented<IdsVariant>(
              label: 'variant',
              options: _variants,
              labelBuilder: (variant) => variant.name,
            ),
            size: context.knobs.object.segmented<IdsSize>(
              label: 'size',
              options: IdsSize.values,
              labelBuilder: (size) => size.name,
            ),
            placeholder: strings.placeholder,
            semanticLabel: strings.label,
            capsLockLabel: strings.capsLock,
            disabled: context.knobs.boolean(label: 'disabled'),
            readOnly: context.knobs.boolean(label: 'readOnly'),
            required: context.knobs.boolean(label: 'required'),
            invalid: context.knobs.boolean(label: 'invalid'),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) {
        final strings = context.strings.demo.passwordField;
        return SizedBox(
          width: context.dimension(320),
          child: Field(
            children: [
              FieldLabel(child: Text(strings.label)),
              PasswordField(placeholder: strings.placeholder),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final strings = context.strings.demo.passwordField;
        Widget field({
          IdsVariant variant = IdsVariant.outline,
          IdsSize? size,
          bool disabled = false,
          bool readOnly = false,
          bool invalid = false,
          bool visible = false,
        }) => SizedBox(
          width: context.dimension(240),
          child: PasswordField(
            variant: variant,
            size: size,
            disabled: disabled,
            readOnly: readOnly,
            invalid: invalid,
            defaultVisible: visible,
            defaultValue: strings.sample,
            semanticLabel: strings.label,
          ),
        );
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Variant × Size',
              children: [
                ShowcaseMatrix(
                  rows: IdsSize.values,
                  columns: _variants,
                  builder: (size, variant) =>
                      field(variant: variant, size: size),
                ),
              ],
            ),
            ShowcaseSection(
              title: 'States',
              children: [
                ShowcaseRow(label: 'visible', children: [field(visible: true)]),
                ShowcaseRow(
                  label: 'disabled',
                  children: [field(disabled: true)],
                ),
                ShowcaseRow(
                  label: 'readOnly',
                  children: [field(readOnly: true)],
                ),
                ShowcaseRow(label: 'invalid', children: [field(invalid: true)]),
              ],
            ),
            ShowcaseSection(
              title: 'Toggle',
              description: context.strings.notes.passwordField.toggle,
              children: [
                ShowcaseRow(
                  label: 'icon',
                  children: [
                    SizedBox(
                      width: context.dimension(240),
                      child: PasswordField(
                        defaultValue: strings.sample,
                        semanticLabel: strings.label,
                        toggleIcon: (context, state) => Icon(
                          state.visible ? Icons.lock_open : Icons.lock_outline,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Control the visibility',
      builder: (context) => Example(
        description:
            context.strings.examples.passwordField.controlTheVisibility,
        child: const _Controlled(),
      ),
    ),
    WidgetbookUseCase(
      name: 'Warn when Caps Lock is on',
      builder: (context) {
        final strings = context.strings.demo.passwordField;
        return Example(
          description:
              context.strings.examples.passwordField.warnWhenCapsLockIsOn,
          child: Field(
            children: [
              FieldLabel(child: Text(strings.label)),
              PasswordField(capsLockLabel: strings.capsLock),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Hide again when the form saves',
      builder: (context) {
        return Example(
          description: context.strings.examples.passwordField.validateOnSubmit,
          child: const _Submit(),
        );
      },
    ),
  ],
);

final passwordFieldChecks = WidgetbookComponent(
  name: 'PasswordField',
  useCases: [
    WidgetbookUseCase(
      name: 'The toggle stays at the end in right-to-left text',
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: SizedBox(
          width: context.dimension(280),
          child: PasswordField(
            defaultValue: context.strings.demo.passwordField.sample,
            semanticLabel: context.strings.demo.passwordField.label,
          ),
        ),
      ),
    ),
  ],
);

class _Controlled extends StatefulWidget {
  const _Controlled();

  @override
  State<_Controlled> createState() => _ControlledState();
}

class _ControlledState extends State<_Controlled> {
  var _visible = false;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings.demo.passwordField;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.dimension(12),
      children: [
        Field(
          children: [
            FieldLabel(child: Text(strings.label)),
            PasswordField(
              defaultValue: strings.sample,
              visible: _visible,
              onVisibleChange: (visible) => setState(() => _visible = visible),
            ),
          ],
        ),
        Text(_visible ? strings.showing : strings.hidden),
      ],
    );
  }
}

class _Submit extends StatefulWidget {
  const _Submit();

  @override
  State<_Submit> createState() => _SubmitState();
}

class _SubmitState extends State<_Submit> {
  final _form = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final strings = context.strings.demo.passwordField;
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: context.dimension(12),
        children: [
          Field(
            required: true,
            children: [
              FieldLabel(child: Text(strings.label)),
              PasswordField(
                defaultVisible: true,
                defaultValue: strings.sample,
                validator: (value) =>
                    (value ?? '').length < 8 ? strings.error : null,
                onSaved: (_) {},
              ),
            ],
          ),
          Button(
            onPressed: () => _form.currentState!.save(),
            child: Text(strings.label),
          ),
        ],
      ),
    );
  }
}
