import 'package:flutter/material.dart' hide IconButton, TextField;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart' hide Field;

import '../../catalog/showcase.dart';
import '../../catalog/strings.dart';

const _variants = [IdsVariant.outline, IdsVariant.soft, IdsVariant.ghost];

final numberField = WidgetbookComponent(
  name: 'NumberField',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) {
        final strings = context.strings.demo.numberField;
        return SizedBox(
          width: context.dimension(240),
          child: NumberField(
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
            min: context.knobs.doubleOrNull.input(label: 'min'),
            max: context.knobs.doubleOrNull.input(label: 'max'),
            step: context.knobs.doubleOrNull.input(label: 'step'),
            placeholder: strings.placeholder,
            semanticLabel: strings.label,
            clearable: context.knobs.boolean(label: 'clearable'),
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
        final strings = context.strings.demo.numberField;
        return SizedBox(
          width: context.dimension(240),
          child: Field(
            children: [
              FieldLabel(child: Text(strings.label)),
              const NumberField(defaultValue: 2, min: 0, max: 10),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final strings = context.strings.demo.numberField;
        Widget field({
          IdsVariant variant = IdsVariant.outline,
          IdsSize? size,
          bool disabled = false,
          bool readOnly = false,
          bool invalid = false,
          Widget? leading,
          Widget? trailing,
        }) => SizedBox(
          width: context.dimension(200),
          child: NumberField(
            variant: variant,
            size: size,
            disabled: disabled,
            readOnly: readOnly,
            invalid: invalid,
            leading: leading,
            trailing: trailing,
            defaultValue: 12,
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
              title: 'Buttons',
              description: context.strings.notes.numberField.stepper,
              children: [
                ShowcaseRow(label: 'stepper', children: [field()]),
                ShowcaseRow(
                  label: 'inline',
                  children: [
                    field(
                      leading: const NumberFieldDecrement(),
                      trailing: const NumberFieldIncrement(),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'none',
                  children: [field(trailing: const SizedBox.shrink())],
                ),
              ],
            ),
          ],
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Keep a quantity between limits',
      builder: (context) {
        final strings = context.strings.demo.numberField;
        return Example(
          description:
              context.strings.examples.numberField.keepAQuantityBetweenLimits,
          child: Field(
            children: [
              FieldLabel(child: Text(strings.label)),
              const NumberField(defaultValue: 3, min: 0, max: 20, step: 1),
              FieldHint(child: Text(context.strings.notes.numberField.bounds)),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Step by a tenth',
      builder: (context) {
        final strings = context.strings.demo.numberField;
        return Example(
          description: context.strings.examples.numberField.stepByATenth,
          child: Field(
            children: [
              FieldLabel(child: Text(strings.ratio)),
              const NumberField(defaultValue: 0, min: 0, max: 1, step: .1),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Format a currency',
      builder: (context) {
        final strings = context.strings.demo.numberField;
        return Example(
          description: context.strings.examples.numberField.formatACurrency,
          child: Field(
            children: [
              FieldLabel(child: Text(strings.price)),
              NumberField(
                defaultValue: 12500,
                min: 0,
                step: 500,
                format: NumberFormat.currency(
                  locale: 'en_US',
                  symbol: r'$',
                  decimalDigits: 0,
                ),
              ),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Put the buttons on both sides',
      builder: (context) {
        final strings = context.strings.demo.numberField;
        return Example(
          description:
              context.strings.examples.numberField.putTheButtonsOnBothSides,
          child: Field(
            children: [
              FieldLabel(child: Text(strings.label)),
              const NumberField(
                defaultValue: 1,
                min: 0,
                leading: NumberFieldDecrement(),
                trailing: NumberFieldIncrement(),
              ),
            ],
          ),
        );
      },
    ),
  ],
);

final numberFieldChecks = WidgetbookComponent(
  name: 'NumberField',
  useCases: [
    WidgetbookUseCase(
      name: 'The stepper stays at the end in right-to-left text',
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: SizedBox(
          width: context.dimension(220),
          child: NumberField(
            defaultValue: 12,
            semanticLabel: context.strings.demo.numberField.label,
          ),
        ),
      ),
    ),
  ],
);
