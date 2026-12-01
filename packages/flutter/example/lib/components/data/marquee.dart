import 'package:flutter/material.dart' hide Chip, IconButton;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart' hide Field;

import '../../catalog/showcase.dart';
import '../../catalog/strings.dart';

List<Widget> _partners(BuildContext context) => [
  for (final name in context.strings.demo.marquee.items)
    Chip(variant: IdsVariant.outline, children: [Text(name)]),
];

List<Widget> _headlines(BuildContext context) => [
  for (final line in context.strings.demo.marquee.headlines) Text(line),
];

final marquee = WidgetbookComponent(
  name: 'Marquee',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) {
        final strings = context.strings.demo.marquee;
        final direction = context.knobs.object.dropdown<MarqueeDirection>(
          label: 'direction',
          options: MarqueeDirection.values,
          labelBuilder: (direction) => direction.name,
        );
        final vertical =
            direction == MarqueeDirection.up ||
            direction == MarqueeDirection.down;
        return SizedBox(
          width: context.dimension(420),
          height: vertical ? context.dimension(120) : null,
          child: Marquee(
            key: ValueKey(direction),
            semanticLabel: strings.label,
            direction: direction,
            speed: context.knobs.object.segmented<MarqueeSpeed>(
              label: 'speed',
              initialOption: MarqueeSpeed.normal,
              options: MarqueeSpeed.values,
              labelBuilder: (speed) => speed.name,
            ),
            variant: context.knobs.object.segmented<MarqueeVariant>(
              label: 'variant',
              options: MarqueeVariant.values,
              labelBuilder: (variant) => variant.name,
            ),
            size: context.knobs.object.segmented<IdsSize>(
              label: 'size',
              options: IdsSize.values,
              labelBuilder: (size) => size.name,
            ),
            children: [
              ...(vertical ? _headlines(context) : _partners(context)),
              if (context.knobs.boolean(label: 'pause')) const MarqueePause(),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) => SizedBox(
        width: context.dimension(420),
        child: Marquee(
          semanticLabel: context.strings.demo.marquee.label,
          children: _partners(context),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final strings = context.strings.demo.marquee;
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Direction',
              children: [
                for (final direction in const [
                  MarqueeDirection.start,
                  MarqueeDirection.end,
                ])
                  ShowcaseRow(
                    label: direction.name,
                    children: [
                      SizedBox(
                        width: context.dimension(360),
                        child: Marquee(
                          semanticLabel: strings.label,
                          direction: direction,
                          children: _partners(context),
                        ),
                      ),
                    ],
                  ),
                for (final direction in const [
                  MarqueeDirection.up,
                  MarqueeDirection.down,
                ])
                  ShowcaseRow(
                    label: direction.name,
                    children: [
                      SizedBox(
                        width: context.dimension(240),
                        height: context.dimension(96),
                        child: Marquee(
                          semanticLabel: strings.news,
                          direction: direction,
                          children: _headlines(context),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            ShowcaseSection(
              title: 'Variant',
              children: [
                for (final variant in MarqueeVariant.values)
                  ShowcaseRow(
                    label: variant.name,
                    children: [
                      SizedBox(
                        width: context.dimension(360),
                        child: Marquee(
                          semanticLabel: strings.label,
                          variant: variant,
                          children: _partners(context),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            ShowcaseSection(
              title: 'Speed',
              description: context.strings.notes.marquee.speed,
              children: [
                for (final speed in MarqueeSpeed.values)
                  ShowcaseRow(
                    label: speed.name,
                    children: [
                      SizedBox(
                        width: context.dimension(360),
                        child: Marquee(
                          semanticLabel: strings.label,
                          speed: speed,
                          children: _partners(context),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            ShowcaseSection(
              title: 'Pause',
              children: [
                for (final size in IdsSize.values)
                  ShowcaseRow(
                    label: size.name,
                    children: [
                      SizedBox(
                        width: context.dimension(360),
                        child: Marquee(
                          semanticLabel: strings.label,
                          size: size,
                          children: [
                            ..._partners(context),
                            const MarqueePause(),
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
      name: 'Scroll a logo strip',
      builder: (context) => Example(
        description: context.strings.examples.marquee.scrollALogoStrip,
        child: Marquee(
          semanticLabel: context.strings.demo.marquee.label,
          children: _partners(context),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Let people pause it',
      builder: (context) => Example(
        description: context.strings.examples.marquee.letPeoplePauseIt,
        child: Marquee(
          semanticLabel: context.strings.demo.marquee.label,
          children: [..._partners(context), const MarqueePause()],
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Run it vertically',
      builder: (context) => Example(
        description: context.strings.examples.marquee.runItVertically,
        child: SizedBox(
          height: context.dimension(96),
          child: Marquee(
            semanticLabel: context.strings.demo.marquee.news,
            direction: MarqueeDirection.up,
            children: _headlines(context),
          ),
        ),
      ),
    ),
  ],
);

final marqueeChecks = WidgetbookComponent(
  name: 'Marquee',
  useCases: [
    WidgetbookUseCase(
      name: 'The strip runs toward the start in right-to-left text',
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: SizedBox(
          width: context.dimension(360),
          child: Marquee(
            semanticLabel: context.strings.demo.marquee.label,
            children: _partners(context),
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'With reduced motion the items wrap and the pause button is gone',
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: context.dimension(8),
          children: [
            Text(context.strings.notes.marquee.reduced),
            SizedBox(
              width: context.dimension(280),
              child: Marquee(
                semanticLabel: context.strings.demo.marquee.label,
                children: [..._partners(context), const MarqueePause()],
              ),
            ),
          ],
        ),
      ),
    ),
  ],
);
