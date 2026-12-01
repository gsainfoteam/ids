import 'package:flutter/material.dart' hide IconButton;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart' hide Field;

import '../../catalog/showcase.dart';
import '../../catalog/stand_ins.dart';
import '../../catalog/strings.dart';

const _variants = [
  IdsVariant.solid,
  IdsVariant.soft,
  IdsVariant.outline,
  IdsVariant.ghost,
];

final spinner = WidgetbookComponent(
  name: 'Spinner',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) => Spinner(
        size: context.knobs.objectOrNull.segmented(
          label: 'size',
          description: context.strings.notes.spinner.size,
          options: IdsSize.values,
          labelBuilder: (size) => size.name,
          defaultToNull: true,
        ),
        semanticLabel: context.knobs.stringOrNull(label: 'semanticLabel'),
        decorative: context.knobs.boolean(label: 'decorative'),
      ),
    ),
    WidgetbookUseCase(name: 'Usage', builder: (context) => const Spinner()),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final ids = IdsProvider.of(context);
        final strings = context.strings.demo.spinner;
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Size',
              children: [
                ShowcaseRow(
                  label: 'auto',
                  children: [
                    for (final (name, style) in [
                      ('b1', IdsTypography.bodyB1Regular),
                      ('b3', IdsTypography.bodyB3Regular),
                      ('c1', IdsTypography.captionC1Regular),
                    ])
                      DefaultTextStyle.merge(
                        style: style,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: ids.dimension(4),
                          children: [
                            const Spinner(decorative: true),
                            Text(name),
                          ],
                        ),
                      ),
                  ],
                ),
                for (final size in IdsSize.values)
                  ShowcaseRow(
                    label: size.name,
                    children: [Spinner(size: size, decorative: true)],
                  ),
                ShowcaseRow(
                  label: 'IconTheme 32',
                  children: [
                    IconTheme.merge(
                      data: const IconThemeData(size: 32),
                      child: const Spinner(decorative: true),
                    ),
                  ],
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Button × Size',
              description: context.strings.notes.spinner.button,
              children: [
                ShowcaseMatrix(
                  rows: IdsSize.values,
                  columns: _variants,
                  builder: (size, variant) => StandInButton(
                    size: size,
                    variant: variant,
                    onPressed: null,
                    icon: const Spinner(),
                    child: Text(strings.saving),
                  ),
                ),
                ShowcaseRow(
                  label: 'IconButton',
                  children: [
                    for (final size in IdsSize.values)
                      StandInIconButton(
                        size: size,
                        disabled: true,
                        icon: const Spinner(),
                        label: strings.saving,
                      ),
                  ],
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Color',
              description: context.strings.notes.spinner.color,
              children: [
                const ShowcaseRow(
                  label: 'textNeutralStrong',
                  children: [Spinner(decorative: true)],
                ),
                ShowcaseRow(
                  label: 'textPrimary',
                  children: [
                    IconTheme.merge(
                      data: IconThemeData(color: ids.colors.textPrimary),
                      child: const Spinner(decorative: true),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'textNeutral',
                  children: [
                    IconTheme.merge(
                      data: IconThemeData(color: ids.colors.textNeutral),
                      child: const Spinner(decorative: true),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'textOnPrimarySolid',
                  children: [
                    DecoratedBox(
                      decoration: ShapeDecoration(
                        color: ids.colors.bgPrimarySolid,
                        shape: ids.shape(),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(ids.dimension(8)),
                        child: IconTheme.merge(
                          data: IconThemeData(
                            color: ids.colors.textOnPrimarySolid,
                          ),
                          child: const Spinner(decorative: true),
                        ),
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
      name: 'Show progress beside text',
      builder: (context) {
        final ids = IdsProvider.of(context);
        final style = ids.textStyle(
          IdsTypography.bodyB3Medium,
          color: ids.colors.textNeutral,
        );
        return Example(
          description: context.strings.examples.spinner.showProgressBesideText,
          child: IconTheme.merge(
            data: IconThemeData(size: style.fontSize, color: style.color),
            child: Row(
              spacing: ids.dimension(8),
              children: [
                const Spinner(decorative: true),
                Text(context.strings.demo.spinner.loadingList, style: style),
              ],
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Show loading in a button',
      builder: (context) {
        final strings = context.strings.demo.spinner;
        return Example(
          description: context.strings.examples.spinner.showLoadingInAButton,
          child: Row(
            spacing: context.dimension(12),
            children: [
              StandInButton(
                onPressed: null,
                icon: const Spinner(),
                child: Text(strings.saving),
              ),
              StandInButton(
                size: IdsSize.tiny,
                onPressed: null,
                icon: const Spinner(),
                child: Text(strings.saving),
              ),
              StandInIconButton(
                size: IdsSize.tiny,
                icon: const Spinner(),
                label: strings.refreshing,
              ),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Show loading in a field hint',
      builder: (context) {
        final strings = context.strings.demo.spinner;
        return Example(
          description: context.strings.examples.spinner.showLoadingInAFieldHint,
          child: Field(
            size: IdsSize.tiny,
            children: [
              FieldLabel(child: Text(strings.username)),
              _Prefilled(strings.usernameValue),
              FieldHint(
                child: Row(
                  spacing: context.dimension(4),
                  children: [
                    const Spinner(),
                    Text(strings.checkingAvailability),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Announce what is loading',
      builder: (context) => Example(
        description: context.strings.examples.spinner.announceWhatIsLoading,
        child: const _Announcement(),
      ),
    ),
    WidgetbookUseCase(
      name: 'Keep it quiet inside a control',
      builder: (context) {
        final strings = context.strings.demo.spinner;
        return Example(
          description:
              context.strings.examples.spinner.keepItQuietInsideAControl,
          child: Row(
            spacing: context.dimension(12),
            children: [
              StandInButton(
                onPressed: null,
                icon: const Spinner(),
                child: Text(strings.saving),
              ),
              StandInIconButton(
                disabled: true,
                icon: const Spinner(),
                label: strings.syncing,
              ),
            ],
          ),
        );
      },
    ),
  ],
);

final spinnerChecks = WidgetbookComponent(
  name: 'Spinner',
  useCases: [
    WidgetbookUseCase(
      name: 'Reduced motion pulses instead of turning',
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: const Spinner(size: IdsSize.standard),
      ),
    ),
  ],
);

class _Prefilled extends StatefulWidget {
  const _Prefilled(this.value);

  final String value;

  @override
  State<_Prefilled> createState() => _PrefilledState();
}

class _PrefilledState extends State<_Prefilled> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      StandInTextField(controller: _controller);
}

class _Announcement extends StatefulWidget {
  const _Announcement();

  @override
  State<_Announcement> createState() => _AnnouncementState();
}

class _AnnouncementState extends State<_Announcement> {
  var _loading = false;

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final strings = context.strings.demo.spinner;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: ids.dimension(16),
      children: [
        StandInButton(
          variant: IdsVariant.outline,
          onPressed: () => setState(() => _loading = !_loading),
          child: Text(_loading ? strings.stop : strings.load),
        ),
        if (_loading)
          IconTheme.merge(
            data: IconThemeData(color: ids.colors.textNeutral),
            child: Spinner(semanticLabel: strings.loadingComments),
          )
        else
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: ids.dimension(8),
            children: [
              Icon(Icons.check_outlined, size: ids.dimension(16)),
              Text(strings.ready),
            ],
          ),
      ],
    );
  }
}
