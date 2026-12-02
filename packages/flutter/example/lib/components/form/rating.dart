import 'package:flutter/material.dart';
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart' hide Field;

import '../../catalog/showcase.dart';
import '../../catalog/strings.dart';

Widget _rating({
  double initial = 3,
  double step = 1,
  int max = 5,
  IdsSize? size,
  bool enabled = true,
  bool readOnly = false,
  bool invalid = false,
  bool required = false,
  bool autofocus = false,
  String? semanticLabel,
  String Function(double value, int max)? getValueLabel,
  Widget Function(BuildContext context, RatingItemState item)? itemBuilder,
}) => Controlled<double>(
  initial: initial,
  builder: (value, onChanged) => Rating(
    value: value,
    onChanged: enabled ? onChanged : null,
    step: step,
    max: max,
    size: size,
    readOnly: readOnly,
    invalid: invalid,
    required: required,
    autofocus: autofocus,
    semanticLabel: semanticLabel,
    getValueLabel: getValueLabel,
    itemBuilder: itemBuilder,
  ),
);

final rating = WidgetbookComponent(
  name: 'Rating',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) {
        final enteredValue = context.knobs.double.input(
          label: 'value',
          initialValue: 3,
        );
        final size = context.knobs.objectOrNull.segmented(
          label: 'size',
          options: IdsSize.values,
          labelBuilder: (size) => size.name,
          defaultToNull: true,
        );
        final step = context.knobs.object.segmented(
          label: 'step',
          options: const [1.0, 0.5],
          labelBuilder: (step) => '$step',
        );
        final max = context.knobs.int.slider(
          label: 'max',
          initialValue: 5,
          min: 1,
          max: 10,
        );
        final inside = enteredValue.isFinite
            ? enteredValue.clamp(0, max).toDouble()
            : 0.0;
        final value = (inside / step).round() * step;
        return KeyedSubtree(
          key: ValueKey(value),
          child: _rating(
            initial: value,
            step: step,
            max: max,
            size: size,
            enabled: context.knobs.boolean(
              label: 'onChanged',
              initialValue: true,
            ),
            readOnly: context.knobs.boolean(label: 'readOnly'),
            invalid: context.knobs.boolean(label: 'invalid'),
            required: context.knobs.boolean(label: 'required'),
            autofocus: context.knobs.boolean(label: 'autofocus'),
            semanticLabel: context.knobs.stringOrNull(
              label: 'semanticLabel',
              initialValue: context.strings.demo.rating.satisfaction,
            ),
            getValueLabel: context.knobs.boolean(label: 'getValueLabel')
                ? (value, max) => '${value.toStringAsFixed(1)} / $max'
                : null,
            itemBuilder: context.knobs.boolean(label: 'itemBuilder')
                ? (_, _) => const Icon(Icons.favorite)
                : null,
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) => Field(
        children: [
          FieldLabel(child: Text(context.strings.demo.rating.satisfaction)),
          _rating(semanticLabel: context.strings.demo.rating.satisfaction),
        ],
      ),
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final strings = context.strings.demo.rating;
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Size × Step',
              children: [
                ShowcaseMatrix(
                  rows: IdsSize.values,
                  columns: const [1.0, 0.5],
                  columnLabel: (step) => '$step',
                  builder: (size, step) => _rating(
                    size: size,
                    step: step,
                    initial: step == 1 ? 3 : 3.5,
                    semanticLabel: '${size.name} $step',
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
                    _rating(
                      initial: 0,
                      invalid: true,
                      semanticLabel: strings.error,
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'disabled',
                  children: [
                    _rating(
                      initial: 2,
                      enabled: false,
                      semanticLabel: strings.disabled,
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'readOnly',
                  children: [
                    _rating(
                      initial: 4.5,
                      step: 0.5,
                      readOnly: true,
                      semanticLabel: strings.average,
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'max 10',
                  children: [
                    _rating(
                      initial: 7,
                      max: 10,
                      size: IdsSize.tiny,
                      semanticLabel: strings.outOfTen,
                    ),
                  ],
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Glyphs',
              description: context.strings.notes.rating.glyphs,
              children: [
                ShowcaseRow(
                  label: 'heart',
                  children: [
                    _rating(
                      semanticLabel: strings.heart,
                      itemBuilder: (_, _) => const Icon(Icons.favorite),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'circle',
                  children: [
                    _rating(
                      initial: 2,
                      size: IdsSize.tiny,
                      semanticLabel: strings.dot,
                      itemBuilder: (context, _) => FractionallySizedBox(
                        widthFactor: 0.75,
                        heightFactor: 0.75,
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            color: IconTheme.of(context).color,
                            shape: const CircleBorder(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'per index',
                  children: [
                    _rating(
                      initial: 2,
                      max: 3,
                      semanticLabel: strings.difficulty,
                      itemBuilder: (_, item) => Icon(switch (item.index) {
                        0 => Icons.sentiment_satisfied,
                        2 => Icons.sentiment_dissatisfied,
                        _ => Icons.local_fire_department,
                      }),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'rtl',
                  children: [
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: _rating(
                        initial: 2.5,
                        step: 0.5,
                        semanticLabel: strings.fromTheRight,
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
      name: 'Pick half points',
      builder: (context) => Example(
        description: context.strings.examples.rating.pickHalfPoints,
        child: Field(
          children: [
            FieldLabel(child: Text(context.strings.demo.rating.satisfaction)),
            _rating(
              initial: 2.5,
              step: 0.5,
              semanticLabel: context.strings.demo.rating.satisfaction,
            ),
            FieldHint(child: Text(context.strings.demo.rating.halfHint)),
          ],
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Preview the score on hover',
      builder: (context) => Example(
        description: context.strings.examples.rating.previewTheScoreOnHover,
        child: Controlled<double>(
          initial: 3,
          builder: (value, onChanged) => Controlled<double?>(
            initial: null,
            builder: (preview, onHover) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: context.dimension(8),
              children: [
                Rating(
                  value: value,
                  onChanged: onChanged,
                  onHover: onHover,
                  semanticLabel: context.strings.demo.rating.satisfaction,
                ),
                Text(
                  context.strings.demo.rating.previewing(
                    score: '${preview ?? '-'}',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Show an average score',
      builder: (context) => Example(
        description: context.strings.examples.rating.showAnAverageScore,
        child: _rating(
          initial: 4.5,
          step: 0.5,
          readOnly: true,
          semanticLabel: context.strings.demo.rating.average,
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Change the glyph',
      builder: (context) => Example(
        description: context.strings.examples.rating.changeTheGlyph,
        child: _rating(
          semanticLabel: context.strings.demo.rating.like,
          itemBuilder: (_, _) => const Icon(Icons.favorite),
        ),
      ),
    ),
  ],
);
