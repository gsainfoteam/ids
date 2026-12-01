import 'package:flutter/material.dart' hide IconButton, TextField;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart';

import '../catalog/showcase.dart';
import '../catalog/strings.dart';
import 'themed.dart';

final buttonGroupUseCases = [
  WidgetbookUseCase(
    name: 'Playground',
    builder: (context) {
      final orientation = context.knobs.object.dropdown(
        label: 'Orientation',
        options: Axis.values,
      );
      final size = context.knobs.object.dropdown(
        label: 'Size',
        options: IdsSize.values,
      );
      final variant = context.knobs.object.dropdown(
        label: 'Variant',
        options: IdsVariant.values,
        initialOption: IdsVariant.outline,
      );
      return themed(
        context,
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: _actions(
            context,
            variant: variant,
            orientation: orientation,
            size: size,
          ),
        ),
        width: 400,
      );
    },
  ),
  WidgetbookUseCase(
    name: 'Usage',
    builder: (context) => themed(
      context,
      Center(
        child: ButtonGroup(
          semanticLabel: context.strings.demo.buttonGroupSample.clipboard,
          children: [
            Button(
              onPressed: () {},
              child: Text(context.strings.demo.buttonGroupSample.cut),
            ),
            Button(
              onPressed: () {},
              child: Text(context.strings.demo.buttonGroupSample.copy),
            ),
            Button(
              onPressed: () {},
              child: Text(context.strings.demo.buttonGroupSample.paste),
            ),
          ],
        ),
      ),
    ),
  ),
  WidgetbookUseCase(
    name: 'Gallery',
    builder: (context) => themed(
      context,
      SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            const Text('Variant'),
            for (final variant in IdsVariant.values)
              galleryRow(variant.name, [
                _actions(context, variant: variant),
                ButtonGroup(
                  variant: variant,
                  semanticLabel: context.strings.demo.buttonGroupSample.save,
                  children: [
                    _button(context.strings.demo.buttonGroupSample.save),
                    ButtonGroup.separator(),
                    _icon(
                      Icons.keyboard_arrow_down,
                      context.strings.demo.buttonGroupSample.saveOptions,
                    ),
                  ],
                ),
              ]),
            const Text('Size × Orientation'),
            for (final size in IdsSize.values)
              galleryRow(size.name, [
                ButtonGroup(
                  size: size,
                  variant: IdsVariant.outline,
                  semanticLabel: context.strings.demo.buttonGroupSample.zoom,
                  children: [
                    _icon(
                      Icons.remove,
                      context.strings.demo.buttonGroupSample.decrease,
                    ),
                    _button('100%'),
                    _icon(
                      Icons.add,
                      context.strings.demo.buttonGroupSample.increase,
                    ),
                  ],
                ),
                ButtonGroup(
                  size: size,
                  orientation: Axis.vertical,
                  variant: IdsVariant.outline,
                  semanticLabel:
                      context.strings.demo.buttonGroupSample.alignment,
                  children: [
                    _button(context.strings.demo.buttonGroupSample.top),
                    _button(context.strings.demo.buttonGroupSample.center),
                    _button(context.strings.demo.buttonGroupSample.bottom),
                  ],
                ),
              ]),
            const Text('Composition'),
            galleryRow('nested', [
              ButtonGroup(
                variant: IdsVariant.outline,
                semanticLabel: context.strings.demo.buttonGroupSample.edit,
                children: [
                  ButtonGroup(
                    semanticLabel:
                        context.strings.demo.buttonGroupSample.clipboard,
                    children: [
                      _icon(
                        Icons.content_cut,
                        context.strings.demo.buttonGroupSample.cut,
                      ),
                      _icon(
                        Icons.copy,
                        context.strings.demo.buttonGroupSample.copy,
                      ),
                      _icon(
                        Icons.content_paste,
                        context.strings.demo.buttonGroupSample.paste,
                      ),
                    ],
                  ),
                  ButtonGroup(
                    semanticLabel:
                        context.strings.demo.buttonGroupSample.history,
                    children: [
                      _icon(
                        Icons.undo,
                        context.strings.demo.buttonGroupSample.undo,
                      ),
                      _icon(
                        Icons.redo,
                        context.strings.demo.buttonGroupSample.redo,
                      ),
                    ],
                  ),
                ],
              ),
            ]),
            galleryRow('text + field', [
              ButtonGroup(
                semanticLabel: context.strings.demo.buttonGroupSample.address,
                children: [
                  const SizedBox(
                    width: 256,
                    child: TextField(
                      placeholder: 'example.com',
                      leading: Text('https://'),
                    ),
                  ),
                  _button(
                    context.strings.demo.buttonGroupSample.go,
                    variant: IdsVariant.outline,
                  ),
                ],
              ),
            ]),
            galleryRow('spaced', [
              ButtonGroup(
                variant: IdsVariant.outline,
                semanticLabel: context.strings.demo.buttonGroupSample.filter,
                children: [
                  Wrap(
                    spacing: 8,
                    children: [
                      _button(context.strings.demo.buttonGroupSample.all),
                      _button(context.strings.demo.buttonGroupSample.unread),
                      Button(
                        leading: const Icon(Icons.archive),
                        onPressed: () {},
                        child: Text(
                          context.strings.demo.buttonGroupSample.archiveFolder,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ]),
            galleryRow('rtl', [
              Directionality(
                textDirection: TextDirection.rtl,
                child: ButtonGroup(
                  variant: IdsVariant.outline,
                  semanticLabel:
                      context.strings.demo.buttonGroupSample.rightToLeft,
                  children: [
                    _button(context.strings.demo.buttonGroupSample.first),
                    _button(context.strings.demo.buttonGroupSample.second),
                    _button(context.strings.demo.buttonGroupSample.third),
                  ],
                ),
              ),
            ]),
            galleryRow('disabled', [_actions(context, disableMiddle: true)]),
          ],
        ),
      ),
      width: 620,
    ),
  ),
  WidgetbookUseCase(
    name: 'Joined',
    builder: (context) =>
        themed(context, Center(child: _actions(context)), width: 400),
  ),
  WidgetbookUseCase(
    name: 'Size and variant',
    builder: (context) => themed(
      context,
      Center(
        child: ButtonGroup(
          size: IdsSize.tiny,
          variant: IdsVariant.outline,
          semanticLabel: context.strings.demo.buttonGroupSample.zoom,
          children: [
            _icon(
              Icons.remove,
              context.strings.demo.buttonGroupSample.decrease,
            ),
            _button('100%'),
            Button(
              size: IdsSize.standard,
              variant: IdsVariant.solid,
              onPressed: () {},
              child: Text(context.strings.demo.buttonGroupSample.custom),
            ),
          ],
        ),
      ),
    ),
  ),
  WidgetbookUseCase(
    name: 'Separator',
    builder: (context) => themed(
      context,
      Center(
        child: ButtonGroup(
          variant: IdsVariant.solid,
          semanticLabel: context.strings.demo.buttonGroupSample.save,
          children: [
            _button(context.strings.demo.buttonGroupSample.save),
            ButtonGroup.separator(),
            _icon(
              Icons.keyboard_arrow_down,
              context.strings.demo.buttonGroupSample.saveOptions,
            ),
          ],
        ),
      ),
    ),
  ),
  WidgetbookUseCase(
    name: 'Labelled separator',
    builder: (context) {
      final decorative = context.knobs.boolean(label: 'Decorative');
      return themed(
        context,
        Example(
          description: context.strings.examples.buttonGroup.labelledSeparator,
          child: Center(
            child: ButtonGroup(
              orientation: Axis.vertical,
              decorativeSeparator: decorative,
              variant: IdsVariant.outline,
              semanticLabel: context.strings.demo.buttonGroupSample.fileActions,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    _button(context.strings.demo.buttonGroupSample.save),
                    ButtonGroup.separator(
                      child: Text(context.strings.demo.buttonGroupSample.or),
                    ),
                    _button(context.strings.demo.buttonGroupSample.delete),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  ),
  WidgetbookUseCase(
    name: 'Right to left',
    builder: (context) => themed(
      context,
      Center(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: ButtonGroup(
            variant: IdsVariant.outline,
            semanticLabel: context.strings.demo.buttonGroupSample.rightToLeft,
            children: [
              _button(context.strings.demo.buttonGroupSample.first),
              _button(context.strings.demo.buttonGroupSample.second),
            ],
          ),
        ),
      ),
    ),
  ),
];

Widget _actions(
  BuildContext context, {
  IdsVariant variant = IdsVariant.outline,
  Axis orientation = Axis.horizontal,
  IdsSize? size,
  bool disableMiddle = false,
}) => ButtonGroup(
  variant: variant,
  orientation: orientation,
  size: size,
  semanticLabel: context.strings.demo.buttonGroupSample.archiveActions,
  children: [
    _button(context.strings.demo.buttonGroupSample.archive),
    _button(
      context.strings.demo.buttonGroupSample.report,
      disabled: disableMiddle,
    ),
    _button(context.strings.demo.buttonGroupSample.snooze),
  ],
);

Widget _button(String text, {bool disabled = false, IdsVariant? variant}) =>
    Button(
      disabled: disabled,
      variant: variant,
      onPressed: () {},
      child: Text(text),
    );

Widget _icon(IconData icon, String label) =>
    IconButton(icon: Icon(icon), semanticLabel: label, onPressed: () {});
