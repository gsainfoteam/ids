import 'package:flutter/material.dart' hide Slider;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart' hide Field;

import '../../catalog/showcase.dart';
import '../../catalog/strings.dart';

String _won(double value) => '₩${grouped(value.round())}';

Widget _single({
  double initial = 50,
  double min = 0,
  double max = 100,
  double step = 1,
  Axis orientation = Axis.horizontal,
  IdsSize? size,
  bool enabled = true,
  bool readOnly = false,
  bool invalid = false,
  double? largeStep,
  String Function(double value)? formatLabel,
  bool valueLabel = true,
  String? semanticLabel,
  SliderMarks? marks,
  bool autofocus = false,
  ValueChanged<double>? onChangeEnd,
}) => Controlled<double>(
  initial: initial,
  builder: (value, onChanged) => Slider(
    value: value,
    onChanged: enabled ? onChanged : null,
    onChangeEnd: onChangeEnd,
    min: min,
    max: max,
    step: step,
    orientation: orientation,
    size: size,
    readOnly: readOnly,
    invalid: invalid,
    largeStep: largeStep,
    formatLabel: formatLabel,
    valueLabelBuilder: valueLabel ? null : (context, value) => null,
    semanticLabel: semanticLabel,
    marks: marks,
    autofocus: autofocus,
  ),
);

Widget _range({
  RangeValues initial = const RangeValues(20, 70),
  double min = 0,
  double max = 100,
  double step = 1,
  Axis orientation = Axis.horizontal,
  IdsSize? size,
  bool enabled = true,
  bool readOnly = false,
  bool invalid = false,
  double? largeStep,
  String Function(double value)? formatLabel,
  bool valueLabel = true,
  String? semanticLabel,
  ({String start, String end})? thumbSemanticLabels,
  int minStepsBetweenThumbs = 0,
  SliderMarks? marks,
  bool autofocus = false,
}) => Controlled<RangeValues>(
  initial: initial,
  builder: (values, onChanged) => Slider.range(
    values: values,
    onChanged: enabled ? onChanged : null,
    min: min,
    max: max,
    step: step,
    orientation: orientation,
    size: size,
    readOnly: readOnly,
    invalid: invalid,
    largeStep: largeStep,
    formatLabel: formatLabel,
    valueLabelBuilder: valueLabel ? null : (context, value) => null,
    semanticLabel: semanticLabel,
    thumbSemanticLabels: thumbSemanticLabels,
    minStepsBetweenThumbs: minStepsBetweenThumbs,
    marks: marks,
    autofocus: autofocus,
  ),
);

final slider = WidgetbookComponent(
  name: 'Slider',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) {
        final strings = context.strings.demo.slider;
        final knobs = context.knobs;
        final enteredValue = knobs.double.input(
          label: 'value',
          initialValue: 50,
        );
        final enteredStart = knobs.double.input(
          label: 'values.start',
          initialValue: 20,
        );
        final enteredEnd = knobs.double.input(
          label: 'values.end',
          initialValue: 70,
        );
        final enteredMin = knobs.double.input(label: 'min', initialValue: 0);
        final enteredMax = knobs.double.input(label: 'max', initialValue: 100);
        final (min, max) =
            enteredMin.isFinite &&
                enteredMax.isFinite &&
                enteredMax > enteredMin
            ? (enteredMin, enteredMax)
            : enteredMin + 1 > enteredMin
            ? (enteredMin, enteredMin + 1)
            : (0.0, 100.0);
        final enteredStep = knobs.double.input(label: 'step', initialValue: 1);
        final step = enteredStep > 0 ? enteredStep : 1.0;
        double inside(double entered) =>
            entered.isFinite ? entered.clamp(min, max).toDouble() : min;
        final value = inside(enteredValue);
        final start = inside(enteredStart);
        final end = inside(enteredEnd);
        final values = RangeValues(
          start < end ? start : end,
          start < end ? end : start,
        );
        final orientation = knobs.object.segmented(
          label: 'orientation',
          options: Axis.values.reversed.toList(),
          labelBuilder: (axis) => axis.name,
        );
        final size = knobs.objectOrNull.segmented(
          label: 'size',
          options: IdsSize.values,
          labelBuilder: (size) => size.name,
          defaultToNull: true,
        );
        final enabled = knobs.boolean(label: 'onChanged', initialValue: true);
        final readOnly = knobs.boolean(label: 'readOnly');
        final invalid = knobs.boolean(label: 'invalid');
        final enteredLargeStep = knobs.doubleOrNull.input(
          label: 'largeStep',
          initialValue: null,
        );
        final largeStep = enteredLargeStep != null && enteredLargeStep > 0
            ? enteredLargeStep
            : null;
        final formatLabel = knobs.boolean(label: 'formatLabel')
            ? (double value) => '${value.round()}%'
            : null;
        final valueLabel = knobs.boolean(
          label: 'valueLabelBuilder',
          initialValue: true,
        );
        final marks = knobs.boolean(label: 'marks')
            ? const SliderMarks()
            : null;
        final autofocus = knobs.boolean(label: 'autofocus');
        final semanticLabel = knobs.stringOrNull(
          label: 'semanticLabel',
          initialValue: strings.volume,
        );
        final range = knobs.boolean(label: 'Slider.range');
        final minStepsBetweenThumbs = knobs.int.slider(
          label: 'minStepsBetweenThumbs',
          initialValue: 0,
          min: 0,
          max: 10,
        );
        final thumbSemanticLabels = knobs.boolean(label: 'thumbSemanticLabels')
            ? (start: strings.lowestPrice, end: strings.highestPrice)
            : null;
        return Padding(
          padding: EdgeInsets.only(top: context.dimension(32)),
          child: SizedBox(
            width: context.dimension(320),
            child: KeyedSubtree(
              key: ValueKey(range ? values : value),
              child: range
                  ? _range(
                      initial: values,
                      min: min,
                      max: max,
                      step: step,
                      orientation: orientation,
                      size: size,
                      enabled: enabled,
                      readOnly: readOnly,
                      invalid: invalid,
                      largeStep: largeStep,
                      formatLabel: formatLabel,
                      valueLabel: valueLabel,
                      semanticLabel: semanticLabel,
                      thumbSemanticLabels: thumbSemanticLabels,
                      minStepsBetweenThumbs: minStepsBetweenThumbs,
                      marks: marks,
                      autofocus: autofocus,
                    )
                  : _single(
                      initial: value,
                      min: min,
                      max: max,
                      step: step,
                      orientation: orientation,
                      size: size,
                      enabled: enabled,
                      readOnly: readOnly,
                      invalid: invalid,
                      largeStep: largeStep,
                      formatLabel: formatLabel,
                      valueLabel: valueLabel,
                      semanticLabel: semanticLabel,
                      marks: marks,
                      autofocus: autofocus,
                    ),
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) => Padding(
        padding: EdgeInsets.only(top: context.dimension(32)),
        child: SizedBox(
          width: context.dimension(320),
          child: Field(
            children: [
              FieldLabel(child: Text(context.strings.demo.slider.volume)),
              _single(
                initial: 40,
                semanticLabel: context.strings.demo.slider.volume,
              ),
            ],
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final strings = context.strings.demo.slider;
        final width = context.dimension(256);
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Size × Mode',
              children: [
                ShowcaseMatrix(
                  rows: IdsSize.values,
                  columns: const ['single', 'range'],
                  builder: (size, mode) => SizedBox(
                    width: width,
                    child: mode == 'range'
                        ? _range(
                            size: size,
                            semanticLabel: '${size.name} range',
                          )
                        : _single(
                            initial: 40,
                            size: size,
                            semanticLabel: '${size.name} single',
                          ),
                  ),
                ),
              ],
            ),
            ShowcaseSection(
              title: 'States',
              children: [
                for (final (label, invalid, enabled, readOnly) in const [
                  ('invalid', true, true, false),
                  ('disabled', false, false, false),
                  ('readOnly', false, true, true),
                ])
                  ShowcaseRow(
                    label: label,
                    children: [
                      SizedBox(
                        width: width,
                        child: _single(
                          initial: 60,
                          invalid: invalid,
                          enabled: enabled,
                          readOnly: readOnly,
                          semanticLabel: label,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            ShowcaseSection(
              title: 'Marks and labels',
              children: [
                ShowcaseRow(
                  label: 'marks',
                  children: [
                    SizedBox(
                      width: width,
                      child: _single(
                        step: 25,
                        formatLabel: (value) => '${value.toInt()}%',
                        semanticLabel: strings.steps,
                        marks: const SliderMarks(
                          children: [
                            SliderMark(value: 0),
                            SliderMark(value: 25),
                            SliderMark(value: 50),
                            SliderMark(value: 75),
                            SliderMark(value: 100),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'step ticks',
                  children: [
                    SizedBox(
                      width: width,
                      child: _single(
                        initial: 3,
                        max: 10,
                        semanticLabel: strings.ticks,
                        marks: const SliderMarks(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Layout',
              children: [
                ShowcaseRow(
                  label: 'vertical',
                  children: [
                    SizedBox(
                      height: context.dimension(192),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: context.dimension(32),
                        children: [
                          _single(
                            initial: 60,
                            orientation: Axis.vertical,
                            semanticLabel: strings.vertical,
                          ),
                          _range(
                            initial: const RangeValues(20, 80),
                            orientation: Axis.vertical,
                            semanticLabel: strings.verticalRange,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'rtl',
                  children: [
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: SizedBox(
                        width: width,
                        child: _single(
                          initial: 30,
                          semanticLabel: strings.fromTheRight,
                        ),
                      ),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'Field',
                  children: [
                    SizedBox(
                      width: width,
                      child: Field(
                        children: [
                          FieldLabel(child: Text(strings.brightness)),
                          _single(
                            initial: 70,
                            semanticLabel: strings.brightness,
                          ),
                          FieldHint(child: Text(strings.screenBrightness)),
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
      name: 'Choose a range',
      builder: (context) => Example(
        description: context.strings.examples.slider.chooseARange,
        child: Padding(
          padding: EdgeInsets.only(top: context.dimension(32)),
          child: SizedBox(
            width: context.dimension(320),
            child: Controlled<RangeValues>(
              initial: const RangeValues(40, 60),
              builder: (values, onChanged) => Slider.range(
                values: values,
                onChanged: onChanged,
                step: 5,
                minStepsBetweenThumbs: 2,
                semanticLabel: context.strings.demo.slider.priceRange,
              ),
            ),
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Save when the drag ends',
      builder: (context) => Example(
        description: context.strings.examples.slider.saveWhenTheDragEnds,
        child: Padding(
          padding: EdgeInsets.only(top: context.dimension(32)),
          child: SizedBox(
            width: context.dimension(320),
            child: Controlled<double?>(
              initial: null,
              builder: (saved, onSaved) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: context.dimension(12),
                children: [
                  _single(
                    onChangeEnd: onSaved,
                    semanticLabel: context.strings.demo.slider.volume,
                  ),
                  if (saved != null)
                    Text(
                      context.strings.demo.slider.saved(value: saved.round()),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Label the steps',
      builder: (context) {
        final strings = context.strings.demo.slider;
        final names = ['', strings.easy, '', strings.normal, '', strings.hard];
        return Example(
          description: context.strings.examples.slider.labelTheSteps,
          child: SizedBox(
            width: context.dimension(320),
            child: _single(
              initial: 3,
              min: 1,
              max: 5,
              formatLabel: (value) => names[value.round()],
              semanticLabel: strings.difficulty,
              marks: const SliderMarks(
                children: [
                  SliderMark(value: 1),
                  SliderMark(value: 3),
                  SliderMark(value: 5),
                ],
              ),
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Show the value while dragging',
      builder: (context) => Example(
        description: context.strings.examples.slider.showTheValueWhileDragging,
        child: Padding(
          padding: EdgeInsets.only(top: context.dimension(32)),
          child: SizedBox(
            width: context.dimension(320),
            child: _single(
              formatLabel: (value) => '${value.round()}%',
              semanticLabel: context.strings.demo.slider.brightness,
            ),
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Name each thumb',
      builder: (context) {
        final strings = context.strings.demo.slider;
        return Example(
          description: context.strings.examples.slider.nameEachThumb,
          child: Padding(
            padding: EdgeInsets.only(top: context.dimension(32)),
            child: SizedBox(
              width: context.dimension(320),
              child: Controlled<RangeValues>(
                initial: const RangeValues(20000, 60000),
                builder: (values, onChanged) => Slider.range(
                  values: values,
                  onChanged: onChanged,
                  max: 100000,
                  step: 1000,
                  formatLabel: _won,
                  semanticLabel: strings.price,
                  thumbSemanticLabels: (
                    start: strings.lowestPrice,
                    end: strings.highestPrice,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Place it vertically',
      builder: (context) => Example(
        description: context.strings.examples.slider.placeItVertically,
        child: SizedBox(
          height: context.dimension(192),
          child: _single(
            initial: 60,
            orientation: Axis.vertical,
            semanticLabel: context.strings.demo.slider.vertical,
          ),
        ),
      ),
    ),
  ],
);

final sliderChecks = WidgetbookComponent(
  name: 'Slider',
  useCases: [
    WidgetbookUseCase(
      name: 'Keyboard',
      builder: (context) => Padding(
        padding: EdgeInsets.only(top: context.dimension(32)),
        child: SizedBox(
          width: context.dimension(320),
          child: _single(semanticLabel: context.strings.demo.slider.volume),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Right to left',
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.only(top: context.dimension(32)),
          child: SizedBox(
            width: context.dimension(320),
            child: _single(
              initial: 20,
              semanticLabel: context.strings.demo.slider.rightToLeft,
            ),
          ),
        ),
      ),
    ),
  ],
);
