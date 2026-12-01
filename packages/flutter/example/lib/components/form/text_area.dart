import 'package:flutter/material.dart' hide IconButton, TextField;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart' hide Field;

import '../../catalog/showcase.dart';
import '../../catalog/strings.dart';

const _variants = [IdsVariant.outline, IdsVariant.soft, IdsVariant.ghost];

final textArea = WidgetbookComponent(
  name: 'TextArea',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) {
        final strings = context.strings.demo.textArea;
        return SizedBox(
          width: context.dimension(360),
          child: TextArea(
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
            resize: context.knobs.object.dropdown<TextAreaResize>(
              label: 'resize',
              options: TextAreaResize.values,
              labelBuilder: (resize) => resize.name,
            ),
            rows: context.knobs.int.slider(
              label: 'rows',
              initialValue: 3,
              min: 1,
              max: 8,
            ),
            maxRows: context.knobs.intOrNull.slider(
              label: 'maxRows',
              initialValue: null,
              min: 3,
              max: 12,
            ),
            maxLength: context.knobs.intOrNull.slider(
              label: 'maxLength',
              initialValue: null,
              min: 10,
              max: 200,
            ),
            placeholder: strings.placeholder,
            semanticLabel: strings.label,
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
        final strings = context.strings.demo.textArea;
        return SizedBox(
          width: context.dimension(360),
          child: Field(
            children: [
              FieldLabel(child: Text(strings.label)),
              TextArea(placeholder: strings.placeholder),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final strings = context.strings.demo.textArea;
        Widget area({
          IdsVariant variant = IdsVariant.outline,
          IdsSize? size,
          bool disabled = false,
          bool readOnly = false,
          bool invalid = false,
        }) => SizedBox(
          width: context.dimension(220),
          child: TextArea(
            variant: variant,
            size: size,
            rows: 2,
            disabled: disabled,
            readOnly: readOnly,
            invalid: invalid,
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
                      area(variant: variant, size: size),
                ),
              ],
            ),
            ShowcaseSection(
              title: 'States',
              children: [
                ShowcaseRow(
                  label: 'disabled',
                  children: [area(disabled: true)],
                ),
                ShowcaseRow(
                  label: 'readOnly',
                  children: [area(readOnly: true)],
                ),
                ShowcaseRow(label: 'invalid', children: [area(invalid: true)]),
              ],
            ),
            ShowcaseSection(
              title: 'Bars',
              description: context.strings.notes.textArea.bars,
              children: [
                ShowcaseRow(
                  label: 'top',
                  children: [
                    SizedBox(
                      width: context.dimension(280),
                      child: TextArea(
                        rows: 2,
                        top: [Text(strings.label)],
                        semanticLabel: strings.label,
                      ),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'count',
                  children: [
                    SizedBox(
                      width: context.dimension(280),
                      child: TextArea(
                        rows: 2,
                        maxLength: 60,
                        defaultValue: strings.sample,
                        bottom: const [TextAreaCount()],
                        semanticLabel: strings.label,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Resize',
              description: context.strings.notes.textArea.resize,
              children: [
                for (final resize in TextAreaResize.values)
                  ShowcaseRow(
                    label: resize.name,
                    children: [
                      SizedBox(
                        width: context.dimension(260),
                        child: Padding(
                          padding: EdgeInsets.only(
                            bottom: context.dimension(12),
                          ),
                          child: TextArea(
                            resize: resize,
                            rows: 2,
                            defaultValue: strings.sample,
                            semanticLabel: strings.label,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            ShowcaseSection(
              title: 'Rows',
              description: context.strings.notes.textArea.rows,
              children: [
                ShowcaseRow(
                  label: 'rows 1 · maxRows 3',
                  children: [
                    SizedBox(
                      width: context.dimension(220),
                      child: TextArea(
                        rows: 1,
                        maxRows: 3,
                        defaultValue: strings.long,
                        semanticLabel: strings.label,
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
      name: 'Show how many characters are left',
      builder: (context) {
        final strings = context.strings.demo.textArea;
        return Example(
          description:
              context.strings.examples.textArea.showHowManyCharactersAreLeft,
          child: Field(
            children: [
              FieldLabel(child: Text(strings.label)),
              TextArea(
                maxLength: 40,
                defaultValue: strings.sample,
                bottom: const [TextAreaCount()],
              ),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Limit how tall it grows',
      builder: (context) {
        final strings = context.strings.demo.textArea;
        return Example(
          description: context.strings.examples.textArea.limitHowTallItGrows,
          child: Field(
            children: [
              FieldLabel(child: Text(strings.label)),
              TextArea(rows: 2, maxRows: 5, defaultValue: strings.long),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Let people resize it',
      builder: (context) {
        final strings = context.strings.demo.textArea;
        return Example(
          description: context.strings.examples.textArea.letPeopleResizeIt,
          child: Padding(
            padding: EdgeInsets.only(bottom: context.dimension(16)),
            child: Field(
              children: [
                FieldLabel(child: Text(strings.label)),
                const TextArea(resize: TextAreaResize.both, rows: 3),
              ],
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Add a toolbar',
      builder: (context) {
        final strings = context.strings.demo.textArea;
        return Example(
          description: context.strings.examples.textArea.addAToolbar,
          child: Field(
            children: [
              FieldLabel(child: Text(strings.label)),
              TextArea(
                top: [
                  IconButton(
                    variant: IdsVariant.ghost,
                    size: IdsSize.tiny,
                    icon: const Icon(Icons.format_bold),
                    semanticLabel: strings.bold,
                    onPressed: () {},
                  ),
                  IconButton(
                    variant: IdsVariant.ghost,
                    size: IdsSize.tiny,
                    icon: const Icon(Icons.attach_file),
                    semanticLabel: strings.attach,
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Report an invalid value',
      builder: (context) {
        final strings = context.strings.demo.textArea;
        return Example(
          description: context.strings.examples.textArea.reportAnInvalidValue,
          child: Form(
            autovalidateMode: AutovalidateMode.always,
            child: Field(
              required: true,
              children: [
                FieldLabel(child: Text(strings.label)),
                TextArea(validator: (_) => strings.error),
              ],
            ),
          ),
        );
      },
    ),
  ],
);

final textAreaChecks = WidgetbookComponent(
  name: 'TextArea',
  useCases: [
    WidgetbookUseCase(
      name: 'Long text scrolls inside once it reaches maxRows',
      builder: (context) => SizedBox(
        width: context.dimension(260),
        child: TextArea(
          rows: 2,
          maxRows: 3,
          defaultValue: context.strings.demo.textArea.long,
          semanticLabel: context.strings.demo.textArea.label,
        ),
      ),
    ),
  ],
);
