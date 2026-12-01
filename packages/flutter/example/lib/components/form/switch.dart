import 'package:flutter/material.dart' hide Switch;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart' hide Field;

import '../../catalog/showcase.dart';
import '../../catalog/strings.dart';

final switchControl = WidgetbookComponent(
  name: 'Switch',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) => Switch(
        size: context.knobs.object.segmented<IdsSize>(
          label: 'size',
          options: IdsSize.values,
          labelBuilder: (size) => size.name,
        ),
        disabled: context.knobs.boolean(label: 'disabled'),
        readOnly: context.knobs.boolean(label: 'readOnly'),
        required: context.knobs.boolean(label: 'required'),
        invalid: context.knobs.boolean(label: 'invalid'),
        semanticLabel: context.strings.demo.switchControl.airplaneMode,
      ),
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) => Switch(
        semanticLabel: context.strings.demo.switchControl.airplaneMode,
      ),
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final strings = context.strings.demo.switchControl;
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Size × State',
              children: [
                ShowcaseMatrix(
                  rows: IdsSize.values,
                  columns: const ['off', 'on'],
                  builder: (size, state) => Switch(
                    size: size,
                    defaultChecked: state == 'on',
                    semanticLabel: strings.airplaneMode,
                  ),
                ),
              ],
            ),
            ShowcaseSection(
              title: 'States',
              children: [
                for (final (label, off, on) in [
                  (
                    'disabled',
                    Switch(disabled: true),
                    Switch(disabled: true, defaultChecked: true),
                  ),
                  (
                    'readOnly',
                    Switch(readOnly: true),
                    Switch(readOnly: true, defaultChecked: true),
                  ),
                  (
                    'invalid',
                    Switch(invalid: true),
                    Switch(invalid: true, defaultChecked: true),
                  ),
                ])
                  ShowcaseRow(label: label, children: [off, on]),
              ],
            ),
            ShowcaseSection(
              title: 'Field',
              children: [
                ShowcaseRow(
                  label: 'label',
                  children: [
                    SizedBox(
                      width: context.dimension(240),
                      child: Field(
                        children: [
                          FieldLabel(child: Text(strings.notifications)),
                          const Switch(defaultChecked: true),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Thumb',
              description: context.strings.notes.switchControl.thumb,
              children: [
                ShowcaseRow(
                  label: 'icon',
                  children: [
                    Switch(
                      defaultChecked: true,
                      semanticLabel: strings.sound,
                      child: const SwitchThumb(child: Icon(Icons.volume_up)),
                    ),
                    Switch(
                      semanticLabel: strings.muted,
                      child: const SwitchThumb(child: Icon(Icons.volume_off)),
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
      name: 'Turn a setting on or off',
      builder: (context) => Example(
        description: context.strings.examples.switchControl.turnASettingOnOrOff,
        child: const _Controlled(),
      ),
    ),
    WidgetbookUseCase(
      name: 'Label it with a Field',
      builder: (context) {
        final strings = context.strings.demo.switchControl;
        return Example(
          description: context.strings.examples.switchControl.labelItWithAField,
          child: Field(
            children: [
              FieldLabel(child: Text(strings.marketing)),
              const Switch(),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Show an icon in the thumb',
      builder: (context) => Example(
        description:
            context.strings.examples.switchControl.showAnIconInTheThumb,
        child: Switch(
          defaultChecked: true,
          semanticLabel: context.strings.demo.switchControl.sound,
          child: const SwitchThumb(child: Icon(Icons.volume_up)),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Report an invalid switch',
      builder: (context) {
        final strings = context.strings.demo.switchControl;
        return Example(
          description:
              context.strings.examples.switchControl.reportAnInvalidSwitch,
          child: Form(
            child: Field(
              required: true,
              children: [
                FieldLabel(child: Text(strings.terms)),
                const Switch(invalid: true),
              ],
            ),
          ),
        );
      },
    ),
  ],
);

final switchChecks = WidgetbookComponent(
  name: 'Switch',
  useCases: [
    WidgetbookUseCase(
      name: 'The thumb moves to the left in right-to-left text',
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Switch(
          defaultChecked: true,
          semanticLabel: context.strings.demo.switchControl.airplaneMode,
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
  var _checked = false;

  @override
  Widget build(BuildContext context) => Switch(
    checked: _checked,
    onCheckedChange: (checked) => setState(() => _checked = checked),
    semanticLabel: context.strings.demo.switchControl.airplaneMode,
  );
}
