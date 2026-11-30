import 'package:flutter/material.dart';
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../catalog/showcase.dart';
import '../../catalog/stand_ins.dart';
import '../../catalog/strings.dart';

final avatar = WidgetbookComponent(
  name: 'Avatar',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) {
        final images = {'portrait': portrait(210), 'broken': brokenImage};
        final fallbacks = {'business': Icons.business, 'groups': Icons.groups};
        final image = context.knobs.objectOrNull.segmented(
          label: 'image',
          options: images.keys.toList(),
          initialOption: 'portrait',
        );
        final fallback = context.knobs.objectOrNull.segmented(
          label: 'fallback',
          options: fallbacks.keys.toList(),
          defaultToNull: true,
        );
        return Avatar(
          image: images[image],
          name: context.knobs.stringOrNull(
            label: 'name',
            initialValue: 'Alice Kim',
          ),
          semanticLabel: context.knobs.stringOrNull(label: 'semanticLabel'),
          excludeFromSemantics: context.knobs.boolean(
            label: 'excludeFromSemantics',
          ),
          shape: context.knobs.objectOrNull.segmented(
            label: 'shape',
            options: AvatarShape.values,
            labelBuilder: (shape) => shape.name,
            defaultToNull: true,
          ),
          size: context.knobs.objectOrNull.segmented(
            label: 'size',
            options: IdsSize.values,
            labelBuilder: (size) => size.name,
            defaultToNull: true,
          ),
          fallback: fallbacks[fallback] == null
              ? null
              : Icon(fallbacks[fallback]),
          fallbackDelay: context.knobs.duration(
            label: 'fallbackDelay',
            initialValue: const Duration(milliseconds: 600),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) => Avatar(image: portrait(210), name: 'Alice Kim'),
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final strings = context.strings.demo.avatar;
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Shape × Size',
              children: [
                ShowcaseMatrix(
                  rows: IdsSize.values,
                  columns: AvatarShape.values,
                  builder: (size, shape) => Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: context.dimension(8),
                    children: [
                      Avatar(
                        image: portrait(shape == AvatarShape.circle ? 210 : 30),
                        name: 'Alice Kim',
                        shape: shape,
                        size: size,
                      ),
                      Avatar(name: 'Alice Kim', shape: shape, size: size),
                      Avatar(
                        name: strings.koreanName,
                        shape: shape,
                        size: size,
                      ),
                      Avatar(
                        semanticLabel: strings.noName,
                        shape: shape,
                        size: size,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Fallback',
              description: context.strings.notes.avatar.fallback,
              children: [
                ShowcaseRow(
                  label: 'image',
                  children: [Avatar(image: portrait(210), name: 'Alice Kim')],
                ),
                ShowcaseRow(
                  label: 'broken',
                  children: [
                    const Avatar(image: brokenImage, name: 'Bob Lee'),
                    Avatar(image: brokenImage, name: strings.koreanName),
                  ],
                ),
                ShowcaseRow(
                  label: 'no name',
                  children: [Avatar(semanticLabel: strings.unknownUser)],
                ),
                const ShowcaseRow(
                  label: 'custom',
                  children: [
                    Avatar(
                      name: 'Acme',
                      shape: AvatarShape.square,
                      fallback: Icon(Icons.business),
                    ),
                  ],
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Custom size',
              description: context.strings.notes.avatar.customSize,
              children: [
                ShowcaseRow(
                  label: 'SizedBox',
                  children: [
                    SizedBox.square(
                      dimension: context.dimension(64),
                      child: const Avatar(name: 'Alice Kim'),
                    ),
                    SizedBox.square(
                      dimension: context.dimension(80),
                      child: Avatar(name: strings.koreanName),
                    ),
                    SizedBox.square(
                      dimension: context.dimension(80),
                      child: Avatar(image: portrait(210), name: 'Alice Kim'),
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
      name: 'React to image loading',
      builder: (context) => Example(
        description: context.strings.examples.avatar.reactToImageLoading,
        child: const _LoadingStatus(),
      ),
    ),
    WidgetbookUseCase(
      name: 'Show initials when the image fails',
      builder: (context) => Example(
        description:
            context.strings.examples.avatar.showInitialsWhenTheImageFails,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Avatar(
            image: brokenImage,
            name: context.strings.demo.avatar.koreanName,
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Hide the name next to it',
      builder: (context) {
        final ids = IdsProvider.of(context);
        return Example(
          description: context.strings.examples.avatar.hideTheNameNextToIt,
          child: Row(
            spacing: ids.dimension(8),
            children: [
              Avatar(
                image: portrait(210),
                name: 'Alice Kim',
                excludeFromSemantics: true,
                size: IdsSize.tiny,
              ),
              Text(
                'Alice Kim',
                style: ids.textStyle(
                  IdsTypography.bodyB3Medium,
                  color: ids.colors.textNeutralStrong,
                ),
              ),
            ],
          ),
        );
      },
    ),
  ],
);

final avatarChecks = WidgetbookComponent(
  name: 'Avatar',
  useCases: [
    WidgetbookUseCase(
      name: 'Initials',
      builder: (context) {
        final strings = context.strings.demo.avatar;
        final names = [
          'Alice Kim',
          'ada lovelace king',
          strings.koreanName,
          strings.spacedKoreanName,
          'Émile Zola',
          strings.companyName,
          '🦊 Fox',
          '  ',
        ];
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: context.dimension(8),
          children: [
            for (final name in names)
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: context.dimension(12),
                children: [
                  Avatar(
                    name: name,
                    semanticLabel: name.trim().isEmpty
                        ? strings.emptyName
                        : name.trim(),
                    size: IdsSize.tiny,
                  ),
                  _Code('"$name" → "${initialsOf(name)}"'),
                ],
              ),
          ],
        );
      },
    ),
  ],
);

class _Code extends StatelessWidget {
  const _Code(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    return Text(
      text,
      style: ids.textStyle(
        IdsTypography.bodyB3Regular,
        color: ids.colors.textNeutralStrong,
        mono: true,
      ),
    );
  }
}

class _LoadingStatus extends StatefulWidget {
  const _LoadingStatus();

  @override
  State<_LoadingStatus> createState() => _LoadingStatusState();
}

class _LoadingStatusState extends State<_LoadingStatus> {
  ImageProvider _image = portrait(210);
  final _log = <AvatarStatus>[];

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final strings = context.strings.demo.avatar;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: ids.dimension(16),
      children: [
        DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(
            shape: CircleBorder(
              side: _log.lastOrNull == AvatarStatus.loaded
                  ? BorderSide(
                      color: ids.colors.borderSuccess,
                      width: ids.dimension(2),
                      strokeAlign: BorderSide.strokeAlignOutside,
                    )
                  : BorderSide.none,
            ),
          ),
          child: Avatar(
            image: _image,
            name: 'Alice Kim',
            onStatusChange: (status) => setState(() => _log.add(status)),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: ids.dimension(8),
          children: [
            StandInButton(
              size: IdsSize.tiny,
              variant: IdsVariant.outline,
              onPressed: () => setState(() => _image = brokenImage),
              child: Text(strings.useBrokenImage),
            ),
            StandInButton(
              size: IdsSize.tiny,
              variant: IdsVariant.outline,
              onPressed: () => setState(() => _image = portrait(140)),
              child: Text(strings.useAnotherPhoto),
            ),
          ],
        ),
        Semantics(
          label: strings.statusLog,
          child: _Code(_log.map((status) => status.name).join(' → ')),
        ),
      ],
    );
  }
}
