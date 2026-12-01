import 'package:flutter/material.dart' hide AspectRatio, Card;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart' hide Field;

import '../../catalog/showcase.dart';
import '../../catalog/stand_ins.dart';
import '../../catalog/strings.dart';

const _styles = {
  'bodyB2Semibold': IdsTypography.bodyB2Semibold,
  'bodyB3Regular': IdsTypography.bodyB3Regular,
  'captionC1Regular': IdsTypography.captionC1Regular,
};

const _memberSkeleton = Item(
  children: [
    ItemMedia(child: Skeleton(shape: SkeletonShape.circle)),
    ItemContent(
      children: [
        FractionallySizedBox(
          widthFactor: 1 / 3,
          child: Skeleton(
            shape: SkeletonShape.text,
            style: IdsTypography.bodyB3Medium,
          ),
        ),
        FractionallySizedBox(
          widthFactor: 1 / 2,
          child: Skeleton(
            shape: SkeletonShape.text,
            style: IdsTypography.bodyB3Regular,
          ),
        ),
      ],
    ),
  ],
);

final skeleton = WidgetbookComponent(
  name: 'Skeleton',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) {
        final style = context.knobs.objectOrNull.dropdown(
          label: 'style',
          options: _styles.keys.toList(),
          initialOption: 'bodyB3Regular',
        );
        final child = context.knobs.objectOrNull.segmented(
          label: 'child',
          options: const ['Card'],
          defaultToNull: true,
        );
        return ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.dimension(384)),
          child: Skeleton(
            shape: context.knobs.object.segmented(
              label: 'shape',
              options: SkeletonShape.values,
              initialOption: SkeletonShape.text,
              labelBuilder: (shape) => shape.name,
            ),
            lines: context.knobs.int.input(label: 'lines', initialValue: 3),
            animation: context.knobs.object.segmented(
              label: 'animation',
              options: SkeletonAnimation.values,
              labelBuilder: (animation) => animation.name,
            ),
            style: _styles[style],
            loading: context.knobs.booleanOrNull(
              label: 'loading',
              defaultToNull: true,
            ),
            child: child == null ? null : const _NoticeCard(),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) => ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.dimension(384)),
        child: const Skeleton(child: _NoticeCard()),
      ),
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final strings = context.strings.demo.skeleton;
        final notes = context.strings.notes.skeleton;
        final ids = IdsProvider.of(context);
        Widget sized(double width, Widget child) =>
            SizedBox(width: ids.dimension(width), child: child);
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Shape × Animation',
              description: notes.shape,
              children: [
                ShowcaseMatrix(
                  rows: SkeletonShape.values,
                  columns: SkeletonAnimation.values,
                  builder: (shape, animation) => shape == SkeletonShape.circle
                      ? Skeleton(shape: shape, animation: animation)
                      : sized(
                          160,
                          Skeleton(
                            shape: shape,
                            animation: animation,
                            lines: 2,
                            style: IdsTypography.bodyB3Regular,
                          ),
                        ),
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Text',
              description: notes.text,
              children: [
                for (final (label, style, lines, text) in [
                  (
                    'bodyB2Semibold',
                    IdsTypography.bodyB2Semibold,
                    1,
                    strings.title,
                  ),
                  (
                    'bodyB3Regular × 3',
                    IdsTypography.bodyB3Regular,
                    3,
                    strings.body,
                  ),
                  (
                    'captionC1Regular × 2',
                    IdsTypography.captionC1Regular,
                    2,
                    strings.meta,
                  ),
                ])
                  ShowcaseRow(
                    label: label,
                    children: [
                      sized(
                        192,
                        Skeleton(
                          shape: SkeletonShape.text,
                          lines: lines,
                          style: style,
                        ),
                      ),
                      sized(192, Text(text, style: style)),
                    ],
                  ),
              ],
            ),
            ShowcaseSection(
              title: 'Composition',
              description: notes.composition,
              children: [
                ShowcaseRow(
                  label: 'Card',
                  children: [
                    sized(
                      320,
                      Card(
                        children: [
                          Row(
                            spacing: ids.dimension(12),
                            children: const [
                              Skeleton(shape: SkeletonShape.circle),
                              Expanded(
                                child: Skeleton(
                                  shape: SkeletonShape.text,
                                  lines: 2,
                                  style: IdsTypography.bodyB3Regular,
                                ),
                              ),
                            ],
                          ),
                          const AspectRatio(ratio: 16 / 9, child: Skeleton()),
                        ],
                      ),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'ItemGroup',
                  children: [
                    sized(
                      320,
                      ItemGroup(
                        semanticLabel: strings.membersLabel,
                        children: const [
                          _memberSkeleton,
                          _memberSkeleton,
                          _memberSkeleton,
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Wrapping',
              description: notes.wrapping,
              children: [
                ShowcaseRow(
                  label: 'Card',
                  children: [
                    for (final loading in [true, false])
                      sized(
                        256,
                        Skeleton(loading: loading, child: const _NoticeCard()),
                      ),
                  ],
                ),
                ShowcaseRow(
                  label: 'Avatar',
                  children: [
                    for (final loading in [true, false])
                      Skeleton(
                        loading: loading,
                        shape: SkeletonShape.circle,
                        child: Avatar(name: strings.members.first),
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
      name: 'Show a card while it loads',
      builder: (context) => Example(
        description: context.strings.examples.skeleton.showACardWhileItLoads,
        child: _LoadingToggle(
          builder: (loading) => Skeleton(
            loading: loading,
            child: const _NoticeCard(details: true),
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Hold the height of text',
      builder: (context) {
        final ids = IdsProvider.of(context);
        final strings = context.strings.demo.skeleton;
        return Example(
          description: context.strings.examples.skeleton.holdTheHeightOfText,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: ids.dimension(24),
            children: [
              for (final (style, lines, text) in [
                (IdsTypography.bodyB3Regular, 3, strings.body),
                (IdsTypography.bodyB2Semibold, 1, strings.title),
              ])
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: ids.dimension(16),
                  children: [
                    SizedBox(
                      width: ids.dimension(160),
                      child: Skeleton(
                        shape: SkeletonShape.text,
                        lines: lines,
                        style: style,
                      ),
                    ),
                    Text(text, style: style),
                  ],
                ),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Load a list',
      builder: (context) {
        final strings = context.strings.demo.skeleton;
        return Example(
          description: context.strings.examples.skeleton.loadAList,
          child: _LoadingToggle(
            builder: (loading) => ItemGroup(
              semanticLabel: strings.membersLabel,
              children: [
                for (final name in strings.members)
                  loading
                      ? _memberSkeleton
                      : Item(
                          children: [
                            ItemMedia(child: Avatar(name: name)),
                            ItemContent(
                              children: [
                                ItemTitle(child: Text(name)),
                                ItemDescription(child: Text(strings.team)),
                              ],
                            ),
                          ],
                        ),
              ],
            ),
          ),
        );
      },
    ),
  ],
);

final skeletonChecks = WidgetbookComponent(
  name: 'Skeleton',
  useCases: [
    WidgetbookUseCase(
      name: 'Wave runs from the start edge in RTL',
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: SizedBox(
          width: context.dimension(160),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: context.dimension(16),
            children: const [
              Skeleton(animation: SkeletonAnimation.wave),
              Skeleton(
                shape: SkeletonShape.text,
                lines: 3,
                animation: SkeletonAnimation.wave,
                style: IdsTypography.bodyB3Regular,
              ),
            ],
          ),
        ),
      ),
    ),
  ],
);

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({this.details = false});

  final bool details;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings.demo.skeleton;
    return Card(
      children: [
        CardHeader(
          children: [
            CardTitle(child: Text(strings.noticeTitle)),
            CardDescription(child: Text(strings.noticeDescription)),
          ],
        ),
        if (details)
          CardFooter(
            children: [
              StandInButton(
                size: IdsSize.tiny,
                onPressed: () {},
                child: Text(strings.details),
              ),
            ],
          ),
      ],
    );
  }
}

class _LoadingToggle extends StatefulWidget {
  const _LoadingToggle({required this.builder});

  final Widget Function(bool loading) builder;

  @override
  State<_LoadingToggle> createState() => _LoadingToggleState();
}

class _LoadingToggleState extends State<_LoadingToggle> {
  var _loading = true;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings.demo.skeleton;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: context.dimension(384)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: context.dimension(16),
        children: [
          StandInButton(
            variant: IdsVariant.outline,
            onPressed: () => setState(() => _loading = !_loading),
            child: Text(_loading ? strings.finishLoading : strings.reload),
          ),
          widget.builder(_loading),
        ],
      ),
    );
  }
}
