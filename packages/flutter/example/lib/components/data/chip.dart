import 'package:flutter/material.dart' hide Chip, IconButton;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart' hide Field;

import '../../catalog/showcase.dart';
import '../../catalog/strings.dart';

const _variants = [IdsVariant.solid, IdsVariant.soft, IdsVariant.outline];

final chip = WidgetbookComponent(
  name: 'Chip',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) {
        final strings = context.strings.demo.chip;
        final selectable = context.knobs.boolean(label: 'selectable');
        final removable = context.knobs.boolean(label: 'removable');
        return Chip(
          key: ValueKey((selectable, removable)),
          variant: context.knobs.object.segmented<IdsVariant>(
            label: 'variant',
            initialOption: IdsVariant.soft,
            options: _variants,
            labelBuilder: (variant) => variant.name,
          ),
          colorScheme: context.knobs.object.dropdown<IdsColorScheme>(
            label: 'colorScheme',
            initialOption: IdsColorScheme.neutral,
            options: IdsColorScheme.values,
            labelBuilder: (scheme) => scheme.name,
          ),
          size: context.knobs.object.segmented<IdsSize>(
            label: 'size',
            options: IdsSize.values,
            labelBuilder: (size) => size.name,
          ),
          defaultSelected: selectable ? false : null,
          onSelectedChange: selectable ? (_) {} : null,
          onRemove: removable ? () {} : null,
          disabled: context.knobs.boolean(label: 'disabled'),
          children: [Text(strings.design)],
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) =>
          Chip(children: [Text(context.strings.demo.chip.design)]),
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final strings = context.strings.demo.chip;
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Variant × Color scheme',
              children: [
                ShowcaseMatrix(
                  rows: IdsColorScheme.values,
                  columns: _variants,
                  builder: (scheme, variant) => Chip(
                    variant: variant,
                    colorScheme: scheme,
                    children: [Text(strings.design)],
                  ),
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Size',
              description: context.strings.notes.chip.size,
              children: [
                for (final size in IdsSize.values)
                  ShowcaseRow(
                    label: size.name,
                    children: [
                      Chip(size: size, children: [Text(strings.design)]),
                      Chip(
                        size: size,
                        colorScheme: IdsColorScheme.primary,
                        children: [
                          ChipIcon(child: const Icon(Icons.star)),
                          ChipLabel(child: Text(strings.starred)),
                        ],
                      ),
                      Chip(
                        size: size,
                        colorScheme: IdsColorScheme.success,
                        semanticLabel: strings.online,
                        children: const [],
                      ),
                    ],
                  ),
              ],
            ),
            ShowcaseSection(
              title: 'States',
              description: context.strings.notes.chip.states,
              children: [
                ShowcaseRow(
                  label: 'selectable',
                  children: [
                    Chip(
                      defaultSelected: false,
                      onSelectedChange: (_) {},
                      children: [Text(strings.design)],
                    ),
                    Chip(
                      defaultSelected: true,
                      onSelectedChange: (_) {},
                      children: [Text(strings.design)],
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'removable',
                  children: [
                    Chip(onRemove: () {}, children: [Text(strings.design)]),
                    Chip(
                      variant: IdsVariant.outline,
                      onRemove: () {},
                      children: [Text(strings.design)],
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'interactive',
                  children: [
                    Chip(
                      onPressed: () {},
                      onRemove: () {},
                      children: [Text(strings.design)],
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'disabled',
                  children: [
                    Chip(disabled: true, children: [Text(strings.design)]),
                    Chip(
                      disabled: true,
                      onRemove: () {},
                      children: [Text(strings.design)],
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
      name: 'Pick tags',
      builder: (context) => Example(
        description: context.strings.examples.chip.pickTags,
        child: const _Tags(),
      ),
    ),
    WidgetbookUseCase(
      name: 'Remove a tag',
      builder: (context) => Example(
        description: context.strings.examples.chip.removeATag,
        child: const _Removable(),
      ),
    ),
    WidgetbookUseCase(
      name: 'Mark a status with a dot',
      builder: (context) {
        final strings = context.strings.demo.chip;
        return Example(
          description: context.strings.examples.chip.markAStatusWithADot,
          child: Row(
            spacing: context.dimension(8),
            children: [
              Chip(
                variant: IdsVariant.solid,
                colorScheme: IdsColorScheme.success,
                semanticLabel: strings.online,
                children: const [],
              ),
              Text(strings.online),
            ],
          ),
        );
      },
    ),
  ],
);

final chipChecks = WidgetbookComponent(
  name: 'Chip',
  useCases: [
    WidgetbookUseCase(
      name: 'A long label is cut with an ellipsis',
      builder: (context) => SizedBox(
        width: context.dimension(160),
        child: Chip(
          onRemove: () {},
          children: [Text(context.strings.demo.chip.long)],
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'The icon and close button swap sides in right-to-left text',
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Chip(
          onRemove: () {},
          children: [
            const ChipIcon(child: Icon(Icons.star)),
            ChipLabel(child: Text(context.strings.demo.chip.starred)),
          ],
        ),
      ),
    ),
  ],
);

class _Tags extends StatelessWidget {
  const _Tags();

  @override
  Widget build(BuildContext context) {
    final strings = context.strings.demo.chip;
    return Wrap(
      spacing: context.dimension(8),
      runSpacing: context.dimension(8),
      children: [
        for (final label in [
          strings.design,
          strings.engineering,
          strings.research,
          strings.product,
        ])
          Chip(
            colorScheme: IdsColorScheme.primary,
            defaultSelected: label == strings.design,
            onSelectedChange: (_) {},
            children: [Text(label)],
          ),
      ],
    );
  }
}

class _Removable extends StatefulWidget {
  const _Removable();

  @override
  State<_Removable> createState() => _RemovableState();
}

class _RemovableState extends State<_Removable> {
  late List<String> _tags;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final strings = context.strings.demo.chip;
    _tags = [strings.design, strings.engineering, strings.research];
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings.demo.chip;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: context.dimension(12),
      children: [
        Wrap(
          spacing: context.dimension(8),
          runSpacing: context.dimension(8),
          children: [
            for (final tag in _tags)
              Chip(
                key: ValueKey(tag),
                semanticLabel: tag,
                onRemove: () => setState(() => _tags.remove(tag)),
                children: [Text(tag)],
              ),
          ],
        ),
        if (_tags.length < 3)
          Button(
            variant: IdsVariant.outline,
            size: IdsSize.tiny,
            onPressed: () => setState(
              () => _tags = [
                strings.design,
                strings.engineering,
                strings.research,
              ],
            ),
            child: Text(strings.reset),
          ),
      ],
    );
  }
}
