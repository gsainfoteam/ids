import 'package:flutter/material.dart' hide Divider;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../catalog/showcase.dart';
import '../../catalog/strings.dart';

class _Frame extends StatelessWidget {
  const _Frame({required this.child, this.width = 224, this.height = 160})
    : framed = true;

  const _Frame.forOrientation(
    ScrollAreaOrientation orientation, {
    required this.child,
  }) : width = orientation == ScrollAreaOrientation.horizontal ? 288 : 224,
       height = orientation == ScrollAreaOrientation.horizontal ? null : 160,
       framed = orientation != ScrollAreaOrientation.horizontal;

  final Widget child;
  final double width;
  final double? height;
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    return SizedBox(
      width: context.dimension(width),
      height: height == null ? null : context.dimension(height!),
      child: framed
          ? DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: ShapeDecoration(
                shape: ids.shape(
                  side: BorderSide(color: ids.colors.borderNeutral),
                ),
              ),
              child: ClipPath(
                clipper: ShapeBorderClipper(shape: ids.shape()),
                child: child,
              ),
            )
          : child,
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

class _StartedAway extends StatefulWidget {
  const _StartedAway({required this.orientation, required this.child});

  final ScrollAreaOrientation orientation;
  final Widget child;

  @override
  State<_StartedAway> createState() => _StartedAwayState();
}

class _StartedAwayState extends State<_StartedAway> {
  static const _clearOfBothEdges = 120.0;

  final _vertical = ScrollController(initialScrollOffset: _clearOfBothEdges);
  final _horizontal = ScrollController(initialScrollOffset: _clearOfBothEdges);

  @override
  void dispose() {
    _vertical.dispose();
    _horizontal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var content = widget.child;
    if (widget.orientation != ScrollAreaOrientation.vertical) {
      content = SingleChildScrollView(
        controller: _horizontal,
        scrollDirection: Axis.horizontal,
        child: content,
      );
    }
    if (widget.orientation != ScrollAreaOrientation.horizontal) {
      content = SingleChildScrollView(controller: _vertical, child: content);
    }
    return content;
  }
}

Widget _fadeRow(
  ScrollAreaOrientation orientation, {
  ScrollAreaVariant variant = ScrollAreaVariant.always,
  ScrollAreaFade fade = ScrollAreaFade.both,
  IdsSize size = IdsSize.standard,
}) => _Frame.forOrientation(
  orientation,
  child: ScrollArea(
    variant: variant,
    size: size,
    orientation: orientation,
    fade: fade,
    children: [
      ScrollAreaViewport(
        child: _StartedAway(
          orientation: orientation,
          child: _contentFor(orientation),
        ),
      ),
    ],
  ),
);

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
        final orientation = context.knobs.objectOrNull.dropdown(
          label: 'orientation',
          options: ScrollAreaOrientation.values,
          initialOption: ScrollAreaOrientation.vertical,
          labelBuilder: (orientation) => orientation.name,
        );
        final verticalBar = context.knobs.object.segmented(
          label: 'vertical bar',
          options: const ['after', 'before', 'omitted'],
          description: context.strings.notes.scrollArea.placement,
        );
        final horizontalBar = context.knobs.object.segmented(
          label: 'horizontal bar',
          options: const ['after', 'before', 'omitted'],
        );
        final scrolls =
            orientation ??
            switch ((verticalBar, horizontalBar)) {
              (_, 'omitted') => ScrollAreaOrientation.vertical,
              ('omitted', _) => ScrollAreaOrientation.horizontal,
              _ => ScrollAreaOrientation.both,
            };
        final vertical = scrolls == ScrollAreaOrientation.horizontal
            ? 'omitted'
            : verticalBar;
        final horizontal = scrolls == ScrollAreaOrientation.vertical
            ? 'omitted'
            : horizontalBar;
        final wide = scrolls == ScrollAreaOrientation.horizontal;
        return _Frame(
          height: wide ? null : 160,
          width: wide ? 288 : 224,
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
            fade: context.knobs.objectOrNull.segmented(
              label: 'fade',
              options: ScrollAreaFade.values,
              labelBuilder: (fade) => fade.name,
              defaultToNull: true,
            ),
            semanticLabel: context.knobs.stringOrNull(label: 'semanticLabel'),
            children: [
              if (vertical == 'before')
                const ScrollAreaScrollbar(orientation: Axis.vertical),
              if (horizontal == 'before')
                const ScrollAreaScrollbar(orientation: Axis.horizontal),
              _contentFor(scrolls),
              if (vertical == 'after')
                const ScrollAreaScrollbar(orientation: Axis.vertical),
              if (horizontal == 'after')
                const ScrollAreaScrollbar(orientation: Axis.horizontal),
            ],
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
            semanticLabel: context.strings.demo.scrollArea.guide,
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
                    _Frame.forOrientation(
                      orientation,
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
            title: 'Placement by declaration order',
            description: context.strings.notes.scrollArea.placement,
            children: [
              ShowcaseRow(
                label: 'after',
                children: [
                  _Frame(
                    child: ScrollArea(
                      variant: ScrollAreaVariant.always,
                      children: const [
                        _Tiles(columns: 12, rows: 8),
                        ScrollAreaScrollbar(orientation: Axis.vertical),
                        ScrollAreaScrollbar(orientation: Axis.horizontal),
                      ],
                    ),
                  ),
                ],
              ),
              ShowcaseRow(
                label: 'before',
                children: [
                  _Frame(
                    child: ScrollArea(
                      variant: ScrollAreaVariant.always,
                      children: const [
                        ScrollAreaScrollbar(orientation: Axis.vertical),
                        ScrollAreaScrollbar(orientation: Axis.horizontal),
                        _Tiles(columns: 12, rows: 8),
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
                    child: _Frame(
                      child: ScrollArea(
                        variant: ScrollAreaVariant.always,
                        orientation: ScrollAreaOrientation.both,
                        child: const _Tiles(columns: 12, rows: 8),
                      ),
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
                  children: [_fadeRow(orientation)],
                ),
              ShowcaseRow(
                label: 'rtl',
                children: [
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: _fadeRow(ScrollAreaOrientation.both),
                  ),
                ],
              ),
              ShowcaseRow(
                label: 'tiny',
                children: [
                  _fadeRow(ScrollAreaOrientation.vertical, size: IdsSize.tiny),
                ],
              ),
              ShowcaseRow(
                label: 'none',
                children: [
                  _fadeRow(
                    ScrollAreaOrientation.horizontal,
                    variant: ScrollAreaVariant.none,
                    fade: ScrollAreaFade.x,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
    WidgetbookUseCase(
      name: 'Read long text with the keyboard',
      builder: (context) => Example(
        description:
            context.strings.examples.scrollArea.readLongTextWithTheKeyboard,
        child: _Frame(
          child: ScrollArea(
            semanticLabel: context.strings.demo.scrollArea.terms,
            child: const _Text(),
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Put a scrollbar on the start side',
      builder: (context) => Example(
        description:
            context.strings.examples.scrollArea.putAScrollbarOnTheStartSide,
        child: _Frame(
          child: ScrollArea(
            variant: ScrollAreaVariant.always,
            children: const [
              ScrollAreaScrollbar(orientation: Axis.vertical),
              _Tiles(columns: 12, rows: 8),
              ScrollAreaScrollbar(orientation: Axis.horizontal),
            ],
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Scroll a listbox itself',
      builder: (context) {
        final ids = IdsProvider.of(context);
        return Example(
          description: context.strings.examples.scrollArea.scrollAListboxItself,
          child: _Frame(
            height: 192,
            child: ScrollArea(
              semanticLabel: context.strings.demo.scrollArea.cities,
              children: [
                ScrollAreaViewport(
                  child: ListView.builder(
                    padding: EdgeInsets.all(ids.dimension(4)),
                    itemCount: 30,
                    itemBuilder: (context, index) => DecoratedBox(
                      decoration: ShapeDecoration(
                        color: index == 0 ? ids.colors.bgNeutralSoft : null,
                        shape: ids.shape(),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: ids.dimension(10),
                          vertical: ids.dimension(6),
                        ),
                        child: Text(
                          context.strings.demo.scrollArea.city(
                            number: index + 1,
                          ),
                          style: ids.textStyle(
                            IdsTypography.bodyB3Regular,
                            color: ids.colors.textNeutralStrong,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Fade the edges that hide content',
      builder: (context) => Example(
        description:
            context.strings.examples.scrollArea.fadeTheEdgesThatHideContent,
        child: _Frame(
          child: ScrollArea(fade: ScrollAreaFade.both, child: const _Text()),
        ),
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
