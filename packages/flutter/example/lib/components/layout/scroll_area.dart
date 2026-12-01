import 'package:flutter/material.dart' hide Divider;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../catalog/showcase.dart';
import '../../catalog/strings.dart';

class _Frame extends StatelessWidget {
  const _Frame({required this.child, this.width = 224, this.height = 160});

  final Widget child;
  final double width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    return SizedBox(
      width: context.dimension(width),
      height: height == null ? null : context.dimension(height!),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(
          shape: ids.shape(side: BorderSide(color: ids.colors.borderNeutral)),
        ),
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: ids.shape()),
          child: child,
        ),
      ),
    );
  }
}

class _Text extends StatelessWidget {
  const _Text();

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    return Padding(
      padding: EdgeInsets.all(ids.dimension(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: ids.dimension(12),
        children: [
          for (final text in [
            ...context.strings.demo.scrollArea.paragraphs,
            ...context.strings.demo.scrollArea.paragraphs,
          ])
            Text(
              text,
              style: ids.textStyle(
                IdsTypography.bodyB3Regular,
                color: ids.colors.textNeutralStrong,
              ),
            ),
        ],
      ),
    );
  }
}

class _Tiles extends StatelessWidget {
  const _Tiles({this.columns = 16, this.rows = 1});

  final int columns;
  final int rows;

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final gap = ids.dimension(8);
    return Padding(
      padding: EdgeInsets.all(ids.dimension(12)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: gap,
        children: [
          for (var row = 0; row < rows; row++)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: gap,
              children: [
                for (var column = 0; column < columns; column++)
                  SizedBox(
                    width: ids.dimension(80),
                    height: ids.dimension(rows == 1 ? 80 : 48),
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: ids.colors.bgNeutralSoft,
                        shape: ids.shape(),
                      ),
                      child: Center(
                        child: Text(
                          '${row * columns + column + 1}',
                          style: ids.textStyle(
                            rows == 1
                                ? IdsTypography.bodyB3Medium
                                : IdsTypography.captionC1Regular,
                            color: ids.colors.textNeutralStrong,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

Widget _contentFor(ScrollAreaOrientation orientation) => switch (orientation) {
  ScrollAreaOrientation.vertical => const _Text(),
  ScrollAreaOrientation.horizontal => const _Tiles(),
  ScrollAreaOrientation.both => const _Tiles(columns: 12, rows: 8),
};

final scrollArea = WidgetbookComponent(
  name: 'ScrollArea',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) {
        final orientation = context.knobs.object.dropdown(
          label: 'orientation',
          options: ScrollAreaOrientation.values,
          labelBuilder: (orientation) => orientation.name,
        );
        return _Frame(
          height: orientation == ScrollAreaOrientation.horizontal ? null : 160,
          width: orientation == ScrollAreaOrientation.horizontal ? 288 : 224,
          child: ScrollArea(
            variant: context.knobs.object.dropdown(
              label: 'variant',
              options: ScrollAreaVariant.values,
              initialOption: ScrollAreaVariant.hover,
              labelBuilder: (variant) => variant.name,
            ),
            size: context.knobs.object.segmented(
              label: 'size',
              options: IdsSize.values,
              labelBuilder: (size) => size.name,
            ),
            orientation: orientation,
            fade: context.knobs.boolean(label: 'fade'),
            child: _contentFor(orientation),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) {
        final ids = IdsProvider.of(context);
        return SizedBox(
          width: context.dimension(224),
          height: context.dimension(160),
          child: ScrollArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: ids.dimension(12),
              children: [
                for (final text in context.strings.demo.scrollArea.usage)
                  Text(
                    text,
                    style: ids.textStyle(
                      IdsTypography.bodyB3Regular,
                      color: ids.colors.textNeutralStrong,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) => Showcase(
        children: [
          ShowcaseSection(
            title: 'Variant × Size',
            description: context.strings.notes.scrollArea.variantSize,
            children: [
              ShowcaseMatrix(
                rows: IdsSize.values,
                columns: const [
                  ScrollAreaVariant.hover,
                  ScrollAreaVariant.auto,
                  ScrollAreaVariant.always,
                  ScrollAreaVariant.none,
                ],
                builder: (size, variant) => _Frame(
                  child: ScrollArea(
                    variant: variant,
                    size: size,
                    child: const _Text(),
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            title: 'Orientation',
            children: [
              for (final orientation in ScrollAreaOrientation.values)
                ShowcaseRow(
                  label: orientation.name,
                  children: [
                    _Frame(
                      width: orientation == ScrollAreaOrientation.horizontal
                          ? 288
                          : 224,
                      height: orientation == ScrollAreaOrientation.horizontal
                          ? null
                          : 160,
                      child: ScrollArea(
                        variant: ScrollAreaVariant.always,
                        orientation: orientation,
                        child: _contentFor(orientation),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          ShowcaseSection(
            title: 'Fade',
            description: context.strings.notes.scrollArea.fade,
            children: [
              for (final orientation in ScrollAreaOrientation.values)
                ShowcaseRow(
                  label: orientation.name,
                  children: [
                    _Frame(
                      width: orientation == ScrollAreaOrientation.horizontal
                          ? 288
                          : 224,
                      height: orientation == ScrollAreaOrientation.horizontal
                          ? null
                          : 160,
                      child: ScrollArea(
                        variant: ScrollAreaVariant.always,
                        orientation: orientation,
                        fade: true,
                        child: _contentFor(orientation),
                      ),
                    ),
                  ],
                ),
              ShowcaseRow(
                label: 'tiny',
                children: [
                  _Frame(
                    child: ScrollArea(
                      variant: ScrollAreaVariant.always,
                      size: IdsSize.tiny,
                      fade: true,
                      child: const _Text(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ),

    WidgetbookUseCase(
      name: 'Fade the edges that hide content',
      builder: (context) => Example(
        description:
            context.strings.examples.scrollArea.fadeTheEdgesThatHideContent,
        child: _Frame(child: ScrollArea(fade: true, child: const _Text())),
      ),
    ),
    WidgetbookUseCase(
      name: 'Draw a line once the top is hidden',
      builder: (context) {
        final ids = IdsProvider.of(context);
        return Example(
          description:
              context.strings.examples.scrollArea.drawALineOnceTheTopIsHidden,
          child: _Frame(
            width: 256,
            height: 224,
            child: Controlled<bool>(
              initial: false,
              builder: (topHidden, onChanged) {
                bool track(ScrollMetrics metrics) {
                  final hidden = metrics.pixels > 0;
                  if (hidden != topHidden) onChanged(hidden);
                  return false;
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: ids.dimension(12),
                        vertical: ids.dimension(8),
                      ),
                      child: Text(
                        context.strings.demo.scrollArea.notice,
                        style: ids.textStyle(
                          IdsTypography.bodyB3Medium,
                          color: ids.colors.textNeutralStrong,
                        ),
                      ),
                    ),
                    Opacity(
                      opacity: topHidden ? 1 : 0,
                      child: const Divider(decorative: true),
                    ),
                    Expanded(
                      child: NotificationListener<ScrollMetricsNotification>(
                        onNotification: (notification) =>
                            track(notification.metrics),
                        child: NotificationListener<ScrollUpdateNotification>(
                          onNotification: (notification) =>
                              track(notification.metrics),
                          child: ScrollArea(child: const _Text()),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    ),
  ],
);
