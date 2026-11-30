import 'package:flutter/material.dart' hide Radio, RadioGroup;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../catalog/showcase.dart';
import '../../catalog/strings.dart';

final radio = WidgetbookComponent(
  name: 'Radio',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) {
        final variant = context.knobs.objectOrNull.segmented(
          label: 'variant',
          options: RadioVariant.values,
          labelBuilder: (variant) => variant.name,
          defaultToNull: true,
        );
        final size = context.knobs.objectOrNull.segmented(
          label: 'size',
          options: IdsSize.values,
          labelBuilder: (size) => size.name,
          defaultToNull: true,
        );
        final disabled = context.knobs.boolean(label: 'disabled');
        final indicator = context.knobs.boolean(label: 'indicator');
        final label = context.knobs.stringOrNull(label: 'label');
        final semanticLabel = context.knobs.stringOrNull(
          label: 'semanticLabel',
          initialValue: context.strings.demo.radio.choice,
        );
        return Controlled<bool?>(
          initial: null,
          builder: (value, onChanged) => RadioGroup<bool>(
            value: value,
            onChanged: onChanged,
            children: [
              Radio(
                value: true,
                variant: variant,
                size: size,
                disabled: disabled,
                label: label == null ? null : Text(label),
                indicator: indicator
                    ? Icon(Icons.star, size: context.dimension(12))
                    : null,
                semanticLabel: semanticLabel,
              ),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) {
        final ids = IdsProvider.of(context);
        final strings = context.strings.demo.radio;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: ids.dimension(12),
          children: [
            Text(
              strings.delivery,
              style: ids.textStyle(
                IdsTypography.bodyB3Medium,
                color: ids.colors.textNeutralStrong,
              ),
            ),
            Controlled<String?>(
              initial: 'standard',
              builder: (value, onChanged) => RadioGroup<String>(
                value: value,
                onChanged: onChanged,
                semanticLabel: strings.delivery,
                children: [
                  Radio(value: 'standard', label: Text(strings.standard)),
                  Radio(value: 'express', label: Text(strings.express)),
                ],
              ),
            ),
          ],
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final gap = context.dimension(12);
        Widget pair({
          String name = '',
          String checkedName = '',
          IdsSize? size,
          RadioVariant? variant,
          bool invalid = false,
          bool readOnly = false,
          bool disabled = false,
        }) => Controlled<bool?>(
          initial: true,
          builder: (value, onChanged) => RadioGroup<bool>(
            value: value,
            onChanged: disabled ? null : onChanged,
            invalid: invalid,
            readOnly: readOnly,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: gap,
                children: [
                  Radio(
                    value: false,
                    size: size,
                    variant: variant,
                    semanticLabel: '$name off',
                  ),
                  Radio(
                    value: true,
                    size: size,
                    variant: variant,
                    semanticLabel: checkedName,
                  ),
                ],
              ),
            ],
          ),
        );
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Variant × Size',
              description: context.strings.notes.radio.variantSize,
              children: [
                ShowcaseMatrix(
                  rows: IdsSize.values,
                  columns: RadioVariant.values,
                  builder: (size, variant) => pair(
                    name: '${variant.name} ${size.name}',
                    checkedName: '${variant.name} ${size.name}',
                    size: size,
                    variant: variant,
                  ),
                ),
              ],
            ),
            ShowcaseSection(
              title: 'States',
              children: [
                ShowcaseRow(
                  label: 'invalid',
                  children: [
                    pair(
                      name: 'invalid',
                      checkedName: 'invalid on',
                      invalid: true,
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'disabled',
                  children: [
                    pair(
                      name: 'disabled',
                      checkedName: 'disabled on',
                      disabled: true,
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'readOnly',
                  children: [
                    pair(
                      name: 'readOnly',
                      checkedName: 'readOnly on',
                      readOnly: true,
                    ),
                  ],
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Indicator',
              children: [
                ShowcaseRow(
                  label: 'indicator',
                  children: [
                    RadioGroup<bool>(
                      value: true,
                      onChanged: (_) {},
                      children: [
                        Radio(
                          value: true,
                          semanticLabel: context.strings.demo.radio.star,
                          indicator: Icon(
                            Icons.star,
                            size: context.dimension(12),
                          ),
                        ),
                      ],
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
      name: 'Show a choice that cannot change',
      builder: (context) => Example(
        description: context.strings.examples.radio.showAChoiceThatCannotChange,
        child: Controlled<bool?>(
          initial: null,
          builder: (value, onChanged) => RadioGroup<bool>(
            value: value,
            onChanged: onChanged,
            readOnly: true,
            children: [
              Radio(
                value: true,
                semanticLabel: context.strings.demo.radio.readOnly,
              ),
            ],
          ),
        ),
      ),
    ),
  ],
);
