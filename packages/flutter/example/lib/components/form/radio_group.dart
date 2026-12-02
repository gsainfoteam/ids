import 'package:flutter/widgets.dart' hide RadioGroup;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart' hide Field;

import '../../catalog/showcase.dart';
import '../../catalog/strings.dart';

enum _Plan { free, pro, team }

class _Plans extends StatelessWidget {
  const _Plans({
    this.initial = _Plan.free,
    this.orientation = Axis.vertical,
    this.size,
    this.variant,
    this.disabled = false,
    this.readOnly = false,
    this.invalid = false,
    this.required = false,
    this.autofocus = false,
    this.disabledPlan,
    this.semanticLabel,
  });

  final _Plan? initial;
  final Axis orientation;
  final IdsSize? size;
  final RadioVariant? variant;
  final bool disabled;
  final bool readOnly;
  final bool invalid;
  final bool required;
  final bool autofocus;
  final _Plan? disabledPlan;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings.demo.radioGroup;
    final labels = {
      _Plan.free: strings.free,
      _Plan.pro: strings.pro,
      _Plan.team: strings.team,
    };
    return Controlled<_Plan?>(
      key: ValueKey(initial),
      initial: initial,
      builder: (value, onChanged) => RadioGroup<_Plan>(
        value: value,
        onChanged: disabled ? null : onChanged,
        orientation: orientation,
        size: size,
        variant: variant,
        readOnly: readOnly,
        invalid: invalid,
        required: required,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        children: [
          for (final plan in _Plan.values)
            Radio(
              value: plan,
              disabled: plan == disabledPlan,
              label: Text(labels[plan]!),
            ),
        ],
      ),
    );
  }
}

final radioGroup = WidgetbookComponent(
  name: 'RadioGroup',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) => _Plans(
        initial: context.knobs.objectOrNull.segmented(
          label: 'value',
          options: _Plan.values,
          initialOption: _Plan.free,
          labelBuilder: (plan) => plan.name,
        ),
        semanticLabel: context.knobs.stringOrNull(
          label: 'semanticLabel',
          initialValue: context.strings.demo.radioGroup.label,
        ),
        orientation: context.knobs.object.segmented(
          label: 'orientation',
          options: Axis.values,
          initialOption: Axis.vertical,
          labelBuilder: (axis) => axis.name,
        ),
        size: context.knobs.objectOrNull.segmented(
          label: 'size',
          options: IdsSize.values,
          labelBuilder: (size) => size.name,
          defaultToNull: true,
        ),
        variant: context.knobs.objectOrNull.segmented(
          label: 'variant',
          options: RadioVariant.values,
          labelBuilder: (variant) => variant.name,
          defaultToNull: true,
        ),
        disabled: !context.knobs.boolean(
          label: 'onChanged',
          initialValue: true,
        ),
        readOnly: context.knobs.boolean(label: 'readOnly'),
        invalid: context.knobs.boolean(label: 'invalid'),
        required: context.knobs.boolean(label: 'required'),
        autofocus: context.knobs.boolean(label: 'autofocus'),
      ),
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) {
        final strings = context.strings.demo.radioGroup;
        return Controlled<String?>(
          initial: 'free',
          builder: (value, onChanged) => RadioGroup<String>(
            value: value,
            onChanged: onChanged,
            semanticLabel: strings.label,
            children: [
              Radio(value: 'free', label: Text(strings.free)),
              Radio(value: 'pro', label: Text(strings.pro)),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final strings = context.strings.demo.radioGroup;
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Orientation × Size',
              children: [
                ShowcaseMatrix(
                  rows: IdsSize.values,
                  columns: Axis.values.reversed.toList(),
                  builder: (size, orientation) => _Plans(
                    initial: _Plan.pro,
                    size: size,
                    orientation: orientation,
                    semanticLabel: '${orientation.name} ${size.name}',
                  ),
                ),
              ],
            ),
            ShowcaseSection(
              title: 'States',
              children: [
                const ShowcaseRow(
                  label: 'soft',
                  children: [
                    _Plans(
                      initial: _Plan.pro,
                      orientation: Axis.horizontal,
                      variant: RadioVariant.soft,
                      semanticLabel: 'soft',
                    ),
                  ],
                ),
                const ShowcaseRow(
                  label: 'invalid',
                  children: [
                    _Plans(
                      initial: _Plan.pro,
                      orientation: Axis.horizontal,
                      invalid: true,
                      semanticLabel: 'invalid',
                    ),
                  ],
                ),
                const ShowcaseRow(
                  label: 'disabled',
                  children: [
                    _Plans(
                      initial: _Plan.pro,
                      orientation: Axis.horizontal,
                      disabled: true,
                      semanticLabel: 'disabled',
                    ),
                  ],
                ),
                const ShowcaseRow(
                  label: 'readOnly',
                  children: [
                    _Plans(
                      initial: _Plan.pro,
                      orientation: Axis.horizontal,
                      readOnly: true,
                      semanticLabel: 'readOnly',
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'disabled item',
                  children: [
                    _Plans(
                      orientation: Axis.horizontal,
                      disabledPlan: _Plan.team,
                      semanticLabel: strings.partlyDisabled,
                    ),
                  ],
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Composition',
              children: [
                ShowcaseRow(
                  label: 'Field',
                  children: [
                    SizedBox(
                      width: context.dimension(320),
                      child: Field(
                        children: [
                          FieldLabel(child: Text(strings.label)),
                          FieldDescription(child: Text(strings.description)),
                          _Plans(semanticLabel: strings.label),
                        ],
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
      name: 'Show a choice that cannot change',
      builder: (context) => Example(
        description:
            context.strings.examples.radioGroup.showAChoiceThatCannotChange,
        child: _Plans(
          readOnly: true,
          semanticLabel: context.strings.demo.radioGroup.label,
        ),
      ),
    ),
  ],
);

final radioGroupChecks = WidgetbookComponent(
  name: 'RadioGroup',
  useCases: [
    WidgetbookUseCase(
      name: 'Keyboard',
      builder: (context) => _Plans(
        disabledPlan: _Plan.pro,
        semanticLabel: context.strings.demo.radioGroup.label,
      ),
    ),
  ],
);
