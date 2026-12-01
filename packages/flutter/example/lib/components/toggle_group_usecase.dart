import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart';

import '../catalog/strings.dart';
import 'themed.dart';

enum _Period { day, week, month, year }

enum _TextFormat { bold, italic, underline, strike }

const _variants = [
  IdsVariant.ghost,
  IdsVariant.outline,
  IdsVariant.soft,
  IdsVariant.solid,
  IdsVariant.glossy,
];

final toggleGroupUseCases = [
  WidgetbookUseCase(
    name: 'Playground',
    builder: (context) {
      final multiple = context.knobs.boolean(label: 'Multiple');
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
        options: _variants,
        initialOption: IdsVariant.outline,
      );
      final disabled = context.knobs.boolean(label: 'Disabled');
      final required = context.knobs.boolean(label: 'Required');
      final loop = context.knobs.boolean(label: 'Loop', initialValue: true);
      final children = [
        Toggle(
          value: 'left',
          child: Text(context.strings.demo.toggleGroupSample.left),
        ),
        Toggle(
          value: 'center',
          child: Text(context.strings.demo.toggleGroupSample.center),
        ),
        Toggle(
          value: 'right',
          child: Text(context.strings.demo.toggleGroupSample.right),
        ),
      ];
      return themed(
        context,
        Center(
          child: multiple
              ? ToggleGroup<String>.multiple(
                  key: const ValueKey(true),
                  orientation: orientation,
                  size: size,
                  variant: variant,
                  disabled: disabled,
                  required: required,
                  loop: loop,
                  semanticLabel:
                      context.strings.demo.toggleGroupSample.alignment,
                  children: children,
                )
              : ToggleGroup<String>(
                  key: const ValueKey(false),
                  orientation: orientation,
                  size: size,
                  variant: variant,
                  disabled: disabled,
                  required: required,
                  loop: loop,
                  semanticLabel:
                      context.strings.demo.toggleGroupSample.alignment,
                  children: children,
                ),
        ),
      );
    },
  ),
  WidgetbookUseCase(
    name: 'Usage',
    builder: (context) => themed(
      context,
      Center(
        child: ToggleGroup<String>(
          semanticLabel: context.strings.demo.toggleGroupSample.view,
          defaultValue: 'list',
          children: [
            Toggle(
              value: 'list',
              child: Text(context.strings.demo.toggleGroupSample.list),
            ),
            Toggle(
              value: 'grid',
              child: Text(context.strings.demo.toggleGroupSample.grid),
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
            const Text('Variant × Size'),
            for (final size in IdsSize.values)
              galleryRow(size.name, [
                for (final variant in _variants)
                  Column(
                    spacing: 6,
                    children: [
                      Text(variant.name),
                      _alignment(context, size: size, variant: variant),
                    ],
                  ),
              ]),
            const Text('Selection'),
            galleryRow('single', [
              _date(context),
              _alignment(context, variant: IdsVariant.soft),
            ]),
            galleryRow('multiple', [
              _formats(context, IdsVariant.outline),
              _formats(context),
            ]),
            const Text('Layout'),
            galleryRow('vertical', [
              ToggleGroup(
                semanticLabel: context.strings.demo.toggleGroupSample.view,
                orientation: Axis.vertical,
                variant: IdsVariant.outline,
                defaultValue: 'list',
                children: [
                  Toggle(
                    value: 'list',
                    child: Text(context.strings.demo.toggleGroupSample.list),
                  ),
                  Toggle(
                    value: 'grid',
                    child: Text(context.strings.demo.toggleGroupSample.grid),
                  ),
                  Toggle(
                    value: 'board',
                    child: Text(context.strings.demo.toggleGroupSample.board),
                  ),
                ],
              ),
            ]),
            galleryRow('full width', [
              ToggleGroup(
                semanticLabel: context.strings.demo.toggleGroupSample.sortBy,
                defaultValue: 'new',
                variant: IdsVariant.outline,
                children: [
                  for (final (value, label) in [
                    ('new', context.strings.demo.toggleGroupSample.latest),
                    ('popular', context.strings.demo.toggleGroupSample.popular),
                    (
                      'comments',
                      context.strings.demo.toggleGroupSample.mostDiscussed,
                    ),
                  ])
                    Toggle(
                      value: value,
                      child: SizedBox(
                        width: 84,
                        child: Text(label, textAlign: TextAlign.center),
                      ),
                    ),
                ],
              ),
            ]),
            galleryRow('spaced', [
              ToggleGroup.multiple(
                semanticLabel: context.strings.demo.toggleGroupSample.tags,
                variant: IdsVariant.outline,
                defaultValue: ['react'],
                children: [
                  Wrap(
                    spacing: 8,
                    children: [
                      Toggle(value: 'react', child: Text('React')),
                      Toggle(value: 'flutter', child: Text('Flutter')),
                      Toggle(
                        value: 'design',
                        child: Text(
                          context.strings.demo.toggleGroupSample.design,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ]),
            const Text('States'),
            galleryRow('disabled group', [
              _alignment(context, variant: IdsVariant.outline, disabled: true),
            ]),
            galleryRow('disabled item', [_date(context, disableWeek: true)]),
          ],
        ),
      ),
      width: 768,
    ),
  ),
  WidgetbookUseCase(
    name: 'Keyboard',
    builder: (context) => themed(
      context,
      Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [_date(context), _formats(context, IdsVariant.outline)],
        ),
      ),
    ),
  ),
  WidgetbookUseCase(
    name: 'Radio keyboard',
    builder: (context) => themed(
      context,
      Center(
        child: ToggleGroup<_Period>(
          semanticLabel: context.strings.demo.toggleGroupSample.period,
          variant: IdsVariant.outline,
          defaultValue: _Period.week,
          children: [
            Toggle(
              value: _Period.day,
              child: Text(context.strings.demo.toggleGroupSample.day),
            ),
            Toggle(
              value: _Period.week,
              child: Text(context.strings.demo.toggleGroupSample.week),
            ),
            Toggle(
              value: _Period.month,
              disabled: true,
              child: Text(context.strings.demo.toggleGroupSample.month),
            ),
            Toggle(
              value: _Period.year,
              child: Text(context.strings.demo.toggleGroupSample.year),
            ),
          ],
        ),
      ),
      width: 400,
    ),
  ),
  WidgetbookUseCase(
    name: 'Toolbar keyboard',
    builder: (context) =>
        themed(context, Center(child: _formats(context, IdsVariant.outline))),
  ),
  WidgetbookUseCase(
    name: 'Vertical',
    builder: (context) => themed(
      context,
      Center(
        child: ToggleGroup<String>.multiple(
          semanticLabel: context.strings.demo.toggleGroupSample.panel,
          orientation: Axis.vertical,
          variant: IdsVariant.outline,
          defaultValue: ['files'],
          children: [
            Toggle(
              value: 'files',
              child: Text(context.strings.demo.toggleGroupSample.file),
            ),
            Toggle(
              value: 'search',
              child: Text(context.strings.demo.toggleGroupSample.search),
            ),
            Toggle(
              value: 'history',
              child: Text(context.strings.demo.toggleGroupSample.history),
            ),
          ],
        ),
      ),
    ),
  ),
  WidgetbookUseCase(
    name: 'Right to left',
    builder: (context) => themed(
      context,
      Directionality(
        textDirection: TextDirection.rtl,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: _alignment(context, variant: IdsVariant.outline),
        ),
      ),
    ),
  ),
  WidgetbookUseCase(
    name: 'Controlled',
    builder: (context) {
      String? view = 'list';
      return themed(
        context,
        StatefulBuilder(
          builder: (context, setState) {
            void select(String? next) => setState(() => view = next);
            return Row(
              spacing: 12,
              children: [
                ToggleGroup<String>.controlled(
                  semanticLabel: context.strings.demo.toggleGroupSample.view,
                  variant: IdsVariant.outline,
                  value: view,
                  onValueChange: select,
                  children: [
                    Toggle(
                      value: 'list',
                      child: Text(context.strings.demo.toggleGroupSample.list),
                    ),
                    Toggle(
                      value: 'grid',
                      child: Text(context.strings.demo.toggleGroupSample.grid),
                    ),
                  ],
                ),
                Button(
                  variant: IdsVariant.ghost,
                  onPressed: () => select(null),
                  child: Text(
                    context.strings.demo.toggleGroupSample.clearSelection,
                  ),
                ),
                Semantics(
                  label: context.strings.demo.toggleGroupSample.viewValue,
                  value: '$view',
                  child: Text('$view'),
                ),
              ],
            );
          },
        ),
        width: 520,
      );
    },
  ),
  WidgetbookUseCase(
    name: 'Native form',
    builder: (context) => themed(
      context,
      const Align(
        alignment: AlignmentDirectional.centerStart,
        child: _OrderForm(),
      ),
      width: 480,
    ),
  ),
];

class _OrderForm extends StatefulWidget {
  const _OrderForm();

  @override
  State<_OrderForm> createState() => _OrderFormState();
}

class _OrderFormState extends State<_OrderForm> {
  final _form = GlobalKey<FormState>();
  final _sizeFocus = FocusNode();
  String? _size;
  List<String> _toppings = const [];
  String _result = '';

  @override
  void dispose() {
    _sizeFocus.dispose();
    super.dispose();
  }

  void _submit() {
    final form = _form.currentState!;
    if (!form.validate()) {
      _sizeFocus.requestFocus();
      return;
    }
    form.save();
    setState(
      () => _result = jsonEncode({'size': _size, 'toppings': _toppings}),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = IdsProvider.of(context);
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          ToggleGroup<String>(
            semanticLabel: context.strings.demo.toggleGroupSample.size,
            required: true,
            focusNode: _sizeFocus,
            variant: IdsVariant.outline,
            onSaved: (value) => _size = value,
            children: const [
              Toggle(value: 's', child: Text('S')),
              Toggle(value: 'm', child: Text('M')),
              Toggle(value: 'l', child: Text('L')),
            ],
          ),
          ToggleGroup.multiple(
            semanticLabel: context.strings.demo.toggleGroupSample.toppings,
            defaultValue: const ['cheese'],
            variant: IdsVariant.outline,
            onSaved: (values) => _toppings = values ?? const [],
            children: [
              Toggle(
                value: 'cheese',
                child: Text(context.strings.demo.toggleGroupSample.cheese),
              ),
              Toggle(
                value: 'olive',
                child: Text(context.strings.demo.toggleGroupSample.olive),
              ),
              Toggle(
                value: 'onion',
                child: Text(context.strings.demo.toggleGroupSample.onion),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Button(
                onPressed: _submit,
                child: Text(context.strings.demo.toggleGroupSample.order),
              ),
              Button(
                variant: IdsVariant.outline,
                onPressed: () => _form.currentState!.reset(),
                child: Text(context.strings.demo.toggleGroupSample.reset),
              ),
            ],
          ),
          Semantics(
            label: context.strings.demo.toggleGroupSample.orderResult,
            liveRegion: true,
            child: Text(
              _result,
              style: theme.textStyle(
                IdsTypography.bodyB3Regular,
                color: theme.colors.textOnSurface,
                mono: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _alignment(
  BuildContext context, {
  IdsSize? size,
  IdsVariant? variant,
  bool disabled = false,
}) => ToggleGroup(
  semanticLabel: context.strings.demo.toggleGroupSample.alignment,
  defaultValue: 'center',
  size: size,
  variant: variant,
  disabled: disabled,
  children: [
    IconToggle(
      value: 'left',
      semanticLabel: context.strings.demo.toggleGroupSample.alignLeft,
      icon: Icon(Icons.format_align_left),
    ),
    IconToggle(
      value: 'center',
      semanticLabel: context.strings.demo.toggleGroupSample.alignCenter,
      icon: Icon(Icons.format_align_center),
    ),
    IconToggle(
      value: 'right',
      semanticLabel: context.strings.demo.toggleGroupSample.alignRight,
      icon: Icon(Icons.format_align_right),
    ),
  ],
);

Widget _date(BuildContext context, {bool disableWeek = false}) => ToggleGroup(
  semanticLabel: context.strings.demo.toggleGroupSample.period,
  defaultValue: disableWeek ? 'day' : 'week',
  variant: IdsVariant.outline,
  children: [
    Toggle(
      value: 'day',
      child: Text(context.strings.demo.toggleGroupSample.day),
    ),
    Toggle(
      value: 'week',
      disabled: disableWeek,
      child: Text(context.strings.demo.toggleGroupSample.week),
    ),
    Toggle(
      value: 'month',
      child: Text(context.strings.demo.toggleGroupSample.month),
    ),
  ],
);

Widget _formats(BuildContext context, [IdsVariant? variant]) =>
    ToggleGroup<_TextFormat>.multiple(
      semanticLabel: context.strings.demo.toggleGroupSample.formatting,
      defaultValue: const [_TextFormat.bold],
      variant: variant,
      children: [
        IconToggle(
          value: _TextFormat.bold,
          semanticLabel: context.strings.demo.toggleGroupSample.bold,
          icon: Icon(Icons.format_bold),
        ),
        IconToggle(
          value: _TextFormat.italic,
          semanticLabel: context.strings.demo.toggleGroupSample.italic,
          icon: Icon(Icons.format_italic),
        ),
        IconToggle(
          value: _TextFormat.underline,
          semanticLabel: context.strings.demo.toggleGroupSample.underline,
          icon: Icon(Icons.format_underlined),
        ),
        ToggleGroup.separator(),
        IconToggle(
          value: _TextFormat.strike,
          semanticLabel: context.strings.demo.toggleGroupSample.strikethrough,
          icon: Icon(Icons.strikethrough_s),
        ),
      ],
    );
