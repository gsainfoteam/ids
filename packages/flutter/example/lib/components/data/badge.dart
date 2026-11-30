import 'package:flutter/material.dart' hide Badge;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../catalog/showcase.dart';
import '../../catalog/stand_ins.dart';
import '../../catalog/strings.dart';

const _colorSchemes = [
  BadgeColorScheme.danger,
  BadgeColorScheme.neutral,
  BadgeColorScheme.primary,
  BadgeColorScheme.secondary,
  BadgeColorScheme.tertiary,
  BadgeColorScheme.success,
  BadgeColorScheme.warning,
  BadgeColorScheme.info,
];

class _Box extends StatelessWidget {
  const _Box({this.shape});

  final ShapeBorder? shape;

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    return SizedBox.square(
      dimension: ids.dimension(40),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: ids.colors.bgNeutralSoft,
          shape: shape ?? ids.shape(),
        ),
      ),
    );
  }
}

class _Bell extends StatelessWidget {
  const _Bell({this.size = IdsSize.standard});

  final IdsSize size;

  @override
  Widget build(BuildContext context) => Icon(
    Icons.notifications_outlined,
    size: context.dimension(size == IdsSize.tiny ? 20 : 28),
  );
}

final badge = WidgetbookComponent(
  name: 'Badge',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) {
        final count = context.knobs.int.input(label: 'count', initialValue: 3);
        final max = context.knobs.int.input(label: 'max', initialValue: 99);
        final showZero = context.knobs.boolean(label: 'showZero');
        final dot = context.knobs.boolean(label: 'dot');
        final invisible = context.knobs.boolean(label: 'invisible');
        final placement = context.knobs.object.dropdown(
          label: 'placement',
          options: BadgePlacement.values,
          labelBuilder: (placement) => placement.name,
        );
        final shape = context.knobs.objectOrNull.segmented(
          label: 'shape',
          options: BadgeShape.values,
          labelBuilder: (shape) => shape.name,
          defaultToNull: true,
        );
        final variant = context.knobs.object.segmented(
          label: 'variant',
          options: BadgeVariant.values,
          labelBuilder: (variant) => variant.name,
        );
        final colorScheme = context.knobs.objectOrNull.dropdown(
          label: 'colorScheme',
          options: _colorSchemes,
          labelBuilder: (scheme) => scheme.name,
          defaultToNull: true,
        );
        final size = context.knobs.object.segmented(
          label: 'size',
          options: IdsSize.values,
          labelBuilder: (size) => size.name,
        );
        final semanticLabel = context.knobs.stringOrNull(
          label: 'semanticLabel',
        );
        return dot
            ? Badge.dot(
                invisible: invisible,
                placement: placement,
                shape: shape,
                variant: variant,
                colorScheme: colorScheme,
                size: size,
                semanticLabel: semanticLabel,
                child: _Bell(size: size),
              )
            : Badge.count(
                count: count,
                max: max,
                showZero: showZero,
                invisible: invisible,
                placement: placement,
                shape: shape,
                variant: variant,
                colorScheme: colorScheme,
                size: size,
                semanticLabel: semanticLabel,
                child: _Bell(size: size),
              );
      },
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) => const Badge.count(count: 3, child: _Bell()),
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final ids = IdsProvider.of(context);
        final strings = context.strings.demo.badge;
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Variant × Color scheme',
              children: [
                ShowcaseMatrix(
                  rows: _colorSchemes,
                  columns: BadgeVariant.values,
                  builder: (colorScheme, variant) => Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: ids.dimension(24),
                    children: [
                      Badge.count(
                        count: 5,
                        variant: variant,
                        colorScheme: colorScheme,
                      ),
                      Badge.count(
                        count: 128,
                        variant: variant,
                        colorScheme: colorScheme,
                      ),
                      Badge.count(
                        count: 7,
                        variant: variant,
                        colorScheme: colorScheme,
                        child: const _Box(),
                      ),
                      Badge.dot(
                        variant: variant,
                        colorScheme: colorScheme,
                        child: const _Box(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Placement',
              description: context.strings.notes.badge.placement,
              children: [
                for (final direction in TextDirection.values)
                  ShowcaseRow(
                    label: direction.name,
                    children: [
                      Directionality(
                        textDirection: direction,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: ids.dimension(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: ids.dimension(40),
                            children: [
                              for (final placement in BadgePlacement.values)
                                Badge.count(
                                  count: 9,
                                  placement: placement,
                                  child: const _Box(),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            ShowcaseSection(
              title: 'Shape',
              description: context.strings.notes.badge.shape,
              children: [
                ShowcaseRow(
                  label: 'avatar',
                  children: [
                    const Badge.count(
                      count: 3,
                      child: Avatar(name: 'Alice Kim'),
                    ),
                    Badge.dot(
                      colorScheme: BadgeColorScheme.success,
                      placement: BadgePlacement.bottomEnd,
                      semanticLabel: strings.online,
                      child: const Avatar(name: 'Bob Lee'),
                    ),
                    Badge.dot(
                      colorScheme: BadgeColorScheme.success,
                      placement: BadgePlacement.bottomEnd,
                      semanticLabel: strings.online,
                      child: const Avatar(
                        name: 'Acme',
                        shape: AvatarShape.square,
                      ),
                    ),
                  ],
                ),
                const ShowcaseRow(
                  label: 'circular',
                  children: [
                    Badge.count(
                      count: 2,
                      shape: BadgeShape.circular,
                      child: _Box(shape: CircleBorder()),
                    ),
                  ],
                ),
              ],
            ),
            const ShowcaseSection(
              title: 'Size',
              children: [
                ShowcaseRow(
                  label: 'standard',
                  children: [
                    Badge.count(count: 3, child: _Bell()),
                    Badge.dot(child: _Bell()),
                  ],
                ),
                ShowcaseRow(
                  label: 'tiny',
                  children: [
                    Badge.count(
                      count: 3,
                      size: IdsSize.tiny,
                      child: _Bell(size: IdsSize.tiny),
                    ),
                    Badge.dot(
                      size: IdsSize.tiny,
                      child: _Bell(size: IdsSize.tiny),
                    ),
                  ],
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Standalone',
              description: context.strings.notes.badge.standalone,
              children: [
                ShowcaseRow(
                  label: 'inline',
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: ids.dimension(8),
                      children: [
                        Icon(Icons.inbox_outlined, size: ids.dimension(20)),
                        Text(
                          strings.inbox,
                          style: ids.textStyle(
                            IdsTypography.bodyB3Medium,
                            color: ids.colors.textNeutralStrong,
                          ),
                        ),
                        const Badge.count(
                          count: 12,
                          variant: BadgeVariant.soft,
                          colorScheme: BadgeColorScheme.primary,
                          size: IdsSize.tiny,
                        ),
                      ],
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'content',
                  children: [
                    for (final size in IdsSize.values)
                      Badge(
                        content: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: ids.dimension(2),
                          children: [
                            const Icon(Icons.check_outlined),
                            Text(strings.done),
                          ],
                        ),
                        variant: BadgeVariant.soft,
                        colorScheme: BadgeColorScheme.success,
                        size: size,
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
      name: 'Show an unread count',
      builder: (context) => Example(
        description: context.strings.examples.badge.showAnUnreadCount,
        child: Row(
          spacing: context.dimension(32),
          children: const [
            Badge.count(count: 99, child: _Bell()),
            Badge.count(count: 100, child: _Bell()),
            Badge.count(count: 1200, max: 999, child: _Bell()),
            Badge.count(count: 0, child: _Bell()),
            Badge.count(count: 0, showZero: true, child: _Bell()),
          ],
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Announce the count',
      builder: (context) => Example(
        description: context.strings.examples.badge.announceTheCount,
        child: const _AnnounceTheCount(),
      ),
    ),
    WidgetbookUseCase(
      name: 'Attach to any rounded target',
      builder: (context) => Example(
        description: context.strings.examples.badge.attachToAnyRoundedTarget,
        child: Row(
          spacing: context.dimension(24),
          children: const [
            Badge.count(count: 3, child: Avatar(name: 'Alice Kim')),
            Badge.count(
              count: 3,
              shape: BadgeShape.rectangular,
              child: Avatar(name: 'Alice Kim'),
            ),
            Badge.count(
              count: 2,
              shape: BadgeShape.circular,
              child: _Box(shape: CircleBorder()),
            ),
          ],
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Show online status',
      builder: (context) => Example(
        description: context.strings.examples.badge.showOnlineStatus,
        child: const _ShowOnlineStatus(),
      ),
    ),
  ],
);

final badgeChecks = WidgetbookComponent(
  name: 'Badge',
  useCases: [
    WidgetbookUseCase(
      name: 'Every corner',
      builder: (context) => Showcase(
        children: [
          ShowcaseSection(
            title: 'Target × Placement',
            description: context.strings.notes.badge.everyCorner,
            children: [
              ShowcaseMatrix(
                rows: const ['avatar', 'circle', 'square', 'rtl'],
                columns: BadgePlacement.values,
                builder: (target, placement) {
                  Widget anchor() => switch (target) {
                    'avatar' => const Avatar(name: 'Alice Kim'),
                    'circle' => const _Box(shape: CircleBorder()),
                    'square' => const _Box(shape: RoundedRectangleBorder()),
                    _ => const _Box(),
                  };
                  final badges = Padding(
                    padding: EdgeInsets.all(context.dimension(12)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: context.dimension(24),
                      children: [
                        Badge.count(
                          count: 3,
                          placement: placement,
                          shape: target == 'circle'
                              ? BadgeShape.circular
                              : null,
                          child: anchor(),
                        ),
                        Badge.dot(
                          placement: placement,
                          shape: target == 'circle'
                              ? BadgeShape.circular
                              : null,
                          child: anchor(),
                        ),
                      ],
                    ),
                  );
                  return target == 'rtl'
                      ? Directionality(
                          textDirection: TextDirection.rtl,
                          child: badges,
                        )
                      : badges;
                },
              ),
            ],
          ),
        ],
      ),
    ),
  ],
);

class _AnnounceTheCount extends StatefulWidget {
  const _AnnounceTheCount();

  @override
  State<_AnnounceTheCount> createState() => _AnnounceTheCountState();
}

class _AnnounceTheCountState extends State<_AnnounceTheCount> {
  int _unread = 3;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings.demo.badge;
    return Wrap(
      spacing: context.dimension(24),
      runSpacing: context.dimension(16),
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Badge.count(
          count: _unread,
          semanticLabel: strings.unreadMail(count: _unread),
          child: StandInButton(
            variant: IdsVariant.outline,
            onPressed: () {},
            icon: const Icon(Icons.mail_outlined),
            child: Text(strings.inbox),
          ),
        ),
        Badge.count(
          count: _unread,
          size: IdsSize.tiny,
          child: StandInIconButton(
            icon: const Icon(Icons.notifications_outlined),
            label: strings.notifications,
          ),
        ),
        StandInButton(
          size: IdsSize.tiny,
          onPressed: () => setState(() => _unread++),
          child: Text(strings.newMail),
        ),
        StandInButton(
          size: IdsSize.tiny,
          variant: IdsVariant.outline,
          onPressed: () => setState(() => _unread = 0),
          child: Text(strings.markAllRead),
        ),
      ],
    );
  }
}

class _ShowOnlineStatus extends StatefulWidget {
  const _ShowOnlineStatus();

  @override
  State<_ShowOnlineStatus> createState() => _ShowOnlineStatusState();
}

class _ShowOnlineStatusState extends State<_ShowOnlineStatus> {
  bool _online = true;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings.demo.badge;
    return Row(
      spacing: context.dimension(16),
      children: [
        Badge.dot(
          invisible: !_online,
          colorScheme: BadgeColorScheme.success,
          placement: BadgePlacement.bottomEnd,
          semanticLabel: _online ? strings.online : strings.offline,
          child: const Avatar(name: 'Alice Kim'),
        ),
        StandInButton(
          size: IdsSize.tiny,
          variant: IdsVariant.outline,
          onPressed: () => setState(() => _online = !_online),
          child: Text(_online ? strings.goOffline : strings.goOnline),
        ),
      ],
    );
  }
}
