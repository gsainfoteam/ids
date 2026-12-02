import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../catalog/showcase.dart';
import '../../catalog/strings.dart';

String _megabytes(double bytes) =>
    '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';

final progress = WidgetbookComponent(
  name: 'Progress',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) => ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.dimension(448)),
        child: Progress(
          value: context.knobs.doubleOrNull.slider(
            label: 'value',
            initialValue: 65,
            max: 100,
          ),
          max: context.knobs.double.input(label: 'max', initialValue: 100),
          size: context.knobs.object.segmented(
            label: 'size',
            options: IdsSize.values,
            labelBuilder: (size) => size.name,
          ),
          colorScheme: context.knobs.object.dropdown(
            label: 'colorScheme',
            options: ProgressColorScheme.values,
            labelBuilder: (scheme) => scheme.name,
          ),
          getValueLabel: context.knobs.boolean(label: 'getValueLabel')
              ? (value, max) => '${value.round()} / ${max.round()}'
              : null,
          semanticLabel: context.knobs.stringOrNull(label: 'semanticLabel'),
          children: [
            ProgressLabel(child: Text(context.strings.demo.progress.uploading)),
            const ProgressValue(),
          ],
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) => ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.dimension(448)),
        child: Progress(
          value: 65,
          children: [
            ProgressLabel(
              child: Text(context.strings.demo.progress.uploadingPhotos),
            ),
            const ProgressValue(),
          ],
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final strings = context.strings.demo.progress;
        final width = context.dimension(256);
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Color scheme × Size',
              children: [
                ShowcaseMatrix(
                  rows: ProgressColorScheme.values,
                  columns: IdsSize.values,
                  builder: (colorScheme, size) => SizedBox(
                    width: width,
                    child: Progress(
                      value: 62,
                      colorScheme: colorScheme,
                      size: size,
                      children: [
                        ProgressLabel(child: Text(colorScheme.name)),
                        const ProgressValue(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            ShowcaseSection(
              title: 'States',
              children: [
                ShowcaseRow(
                  label: 'empty',
                  children: [
                    SizedBox(
                      width: width,
                      child: Progress(
                        value: 0,
                        semanticLabel: strings.notStarted,
                      ),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'complete',
                  children: [
                    SizedBox(
                      width: width,
                      child: Progress(
                        value: 100,
                        colorScheme: ProgressColorScheme.success,
                        children: [
                          ProgressLabel(child: Text(strings.done)),
                          const ProgressValue(),
                        ],
                      ),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'value: null',
                  children: [
                    SizedBox(
                      width: width,
                      child: Progress(semanticLabel: strings.processing),
                    ),
                  ],
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Parts',
              description: context.strings.notes.progress.parts,
              children: [
                ShowcaseRow(
                  label: 'value below',
                  children: [
                    SizedBox(
                      width: width,
                      child: Progress(
                        value: 30,
                        children: [
                          ProgressLabel(child: Text(strings.profileCompletion)),
                          const ProgressTrack(),
                          ProgressValue.builder(
                            builder: (state) => Text(
                              strings.itemCount(
                                value: state.value!.round(),
                                max: state.max.round(),
                              ),
                            ),
                          ),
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
      name: 'Show bytes instead of a percent',
      builder: (context) => Example(
        description:
            context.strings.examples.progress.showBytesInsteadOfAPercent,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.dimension(448)),
          child: Progress(
            value: 2411724,
            max: 8388608,
            getValueLabel: (value, max) =>
                '${_megabytes(value)} / ${_megabytes(max)}',
            children: [
              ProgressLabel(child: Text(context.strings.demo.progress.report)),
              const ProgressValue(),
            ],
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Wait without a known value',
      builder: (context) {
        final strings = context.strings.demo.progress;
        return Example(
          description: context.strings.examples.progress.waitWithoutAKnownValue,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.dimension(448)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: context.dimension(24),
              children: [
                Progress(semanticLabel: strings.preparing),
                Progress(size: IdsSize.tiny, semanticLabel: strings.converting),
              ],
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Follow a live value',
      builder: (context) => Example(
        description: context.strings.examples.progress.followALiveValue,
        child: const _LiveProgress(),
      ),
    ),
  ],
);

final progressChecks = WidgetbookComponent(
  name: 'Progress',
  useCases: [
    WidgetbookUseCase(
      name: 'Out of range',
      builder: (context) {
        final strings = context.strings.demo.progress;
        return ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.dimension(448)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: context.dimension(16),
            children: [
              Progress(
                value: 8400000,
                max: 8388608,
                semanticLabel: strings.over,
                children: const [ProgressValue()],
              ),
              Progress(
                value: -5,
                semanticLabel: strings.under,
                children: const [ProgressValue()],
              ),
              Progress(
                value: 99.6,
                semanticLabel: strings.almost,
                children: const [ProgressValue()],
              ),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Right to left',
      builder: (context) {
        final strings = context.strings.demo.progress;
        return Directionality(
          textDirection: TextDirection.rtl,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.dimension(448)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: context.dimension(16),
              children: [
                Progress(
                  value: 30,
                  children: [
                    ProgressLabel(child: Text(strings.rtlUploading)),
                    const ProgressValue(),
                  ],
                ),
                Progress(semanticLabel: strings.rtlWaiting),
              ],
            ),
          ),
        );
      },
    ),
  ],
);

class _LiveProgress extends StatefulWidget {
  const _LiveProgress();

  @override
  State<_LiveProgress> createState() => _LiveProgressState();
}

class _LiveProgressState extends State<_LiveProgress> {
  static const _tick = Duration(milliseconds: 900);
  static const _start = 10.0;
  static const _step = 15.0;

  late final Timer _timer;
  var _value = _start;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      _tick,
      (_) => setState(() => _value = _value >= 100 ? _start : _value + _step),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: context.dimension(256),
    child: Progress(
      value: _value,
      colorScheme: _value >= 100
          ? ProgressColorScheme.success
          : ProgressColorScheme.primary,
      children: [
        ProgressLabel(child: Text(context.strings.demo.progress.sync)),
        const ProgressValue(),
      ],
    ),
  );
}
