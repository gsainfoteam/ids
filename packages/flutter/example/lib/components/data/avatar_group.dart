import 'package:flutter/material.dart';
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../catalog/showcase.dart';
import '../../catalog/stand_ins.dart';
import '../../catalog/strings.dart';

List<Widget> _members(BuildContext context) => [
  Avatar(image: portrait(210), name: 'Alice Kim'),
  Avatar(image: portrait(30), name: 'Bob Lee'),
  const Avatar(name: 'Carol Park'),
  Avatar(image: portrait(140), name: context.strings.demo.avatar.koreanName),
  const Avatar(name: 'Eve Choi'),
];

final avatarGroup = WidgetbookComponent(
  name: 'AvatarGroup',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) => AvatarGroup(
        max: context.knobs.intOrNull.input(label: 'max', initialValue: 3),
        total: context.knobs.intOrNull.input(
          label: 'total',
          defaultToNull: true,
        ),
        layout: context.knobs.object.segmented(
          label: 'layout',
          options: AvatarGroupLayout.values,
          labelBuilder: (layout) => layout.name,
        ),
        stacking: context.knobs.object.segmented(
          label: 'stacking',
          options: AvatarGroupStacking.values,
          labelBuilder: (stacking) => stacking.name,
        ),
        size: context.knobs.object.segmented(
          label: 'size',
          options: IdsSize.values,
          labelBuilder: (size) => size.name,
        ),
        shape: context.knobs.object.segmented(
          label: 'shape',
          options: AvatarShape.values,
          labelBuilder: (shape) => shape.name,
        ),
        overflowFirst: context.knobs.boolean(label: 'overflowFirst'),
        semanticLabel: context.knobs.stringOrNull(
          label: 'semanticLabel',
          initialValue: context.strings.demo.avatarGroup.attendees,
        ),
        children: _members(context),
      ),
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) => AvatarGroup(
        semanticLabel: context.strings.demo.avatarGroup.attendees,
        children: _members(context).sublist(0, 3),
      ),
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final ids = IdsProvider.of(context);
        final members = _members(context);
        Widget onBackground(String label, Decoration decoration) => ShowcaseRow(
          label: label,
          children: [
            DecoratedBox(
              decoration: decoration,
              child: Padding(
                padding: EdgeInsets.all(ids.dimension(12)),
                child: AvatarGroup(
                  max: 4,
                  semanticLabel: label,
                  children: members,
                ),
              ),
            ),
          ],
        );
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Layout × Size',
              children: [
                ShowcaseMatrix(
                  rows: IdsSize.values,
                  columns: AvatarGroupLayout.values,
                  builder: (size, layout) => AvatarGroup(
                    layout: layout,
                    size: size,
                    max: 3,
                    semanticLabel: '${layout.name} ${size.name}',
                    children: members,
                  ),
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Stacking',
              description: context.strings.notes.avatarGroup.stacking,
              children: [
                ShowcaseRow(
                  label: 'firstOnTop',
                  children: [
                    AvatarGroup(
                      semanticLabel: 'firstOnTop',
                      children: members.sublist(0, 4),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'lastOnTop',
                  children: [
                    AvatarGroup(
                      stacking: AvatarGroupStacking.lastOnTop,
                      semanticLabel: 'lastOnTop',
                      children: members.sublist(0, 4),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'square',
                  children: [
                    AvatarGroup(
                      shape: AvatarShape.square,
                      semanticLabel: 'square',
                      children: members.sublist(0, 4),
                    ),
                    AvatarGroup(
                      shape: AvatarShape.square,
                      size: IdsSize.tiny,
                      semanticLabel: 'square tiny',
                      children: members.sublist(0, 4),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'rtl',
                  children: [
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: ids.dimension(24),
                        children: [
                          AvatarGroup(
                            max: 3,
                            semanticLabel: 'rtl',
                            children: members,
                          ),
                          AvatarGroup(
                            shape: AvatarShape.square,
                            stacking: AvatarGroupStacking.lastOnTop,
                            semanticLabel: 'rtl square',
                            children: members.sublist(0, 3),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Any background',
              description: context.strings.notes.avatarGroup.anyBackground,
              children: [
                onBackground(
                  'bgNeutralSoft',
                  ShapeDecoration(
                    color: ids.colors.bgNeutralSoft,
                    shape: ids.shape(),
                  ),
                ),
                onBackground(
                  'bgPrimarySolid',
                  ShapeDecoration(
                    color: ids.colors.bgPrimarySolid,
                    shape: ids.shape(),
                  ),
                ),
                onBackground(
                  'gradient',
                  ShapeDecoration(
                    gradient: LinearGradient(
                      colors: [
                        ids.colors.bgPrimarySolid,
                        ids.colors.bgSecondarySolid,
                        ids.colors.bgTertiarySolid,
                      ],
                    ),
                    shape: ids.shape(),
                  ),
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Overflow',
              children: [
                ShowcaseRow(
                  label: 'max 2',
                  children: [
                    AvatarGroup(
                      max: 2,
                      semanticLabel: 'max 2',
                      children: members,
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'total 128',
                  children: [
                    AvatarGroup(
                      total: 128,
                      semanticLabel: 'total 128',
                      children: members.sublist(0, 3),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'overflowBuilder',
                  children: [
                    AvatarGroup(
                      max: 2,
                      overflowFirst: true,
                      overflowBuilder: (count) => SizedBox.expand(
                        child: ColoredBox(
                          color: ids.colors.bgPrimarySolid,
                          child: Center(
                            child: Text(
                              '$count+',
                              style: TextStyle(
                                color: ids.colors.textOnPrimarySolid,
                              ),
                            ),
                          ),
                        ),
                      ),
                      semanticLabel: 'overflowBuilder',
                      children: members,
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
      name: 'Gather the rest into a count',
      builder: (context) => Example(
        description:
            context.strings.examples.avatarGroup.gatherTheRestIntoACount,
        child: _start(
          AvatarGroup(
            max: 3,
            semanticLabel: context.strings.demo.avatarGroup.attendees,
            children: _members(context),
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Show a total from the server',
      builder: (context) => Example(
        description:
            context.strings.examples.avatarGroup.showATotalFromTheServer,
        child: _start(
          AvatarGroup(
            total: 128,
            semanticLabel: context.strings.demo.avatarGroup.attendees,
            children: _members(context).sublist(0, 3),
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Choose which avatar sits on top',
      builder: (context) => Example(
        description:
            context.strings.examples.avatarGroup.chooseWhichAvatarSitsOnTop,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: context.dimension(16),
          children: [
            for (final stacking in AvatarGroupStacking.values)
              AvatarGroup(
                max: 3,
                stacking: stacking,
                semanticLabel: context.strings.demo.avatarGroup.attendees,
                children: _members(context),
              ),
          ],
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Set the size for the whole group',
      builder: (context) => Example(
        description:
            context.strings.examples.avatarGroup.setTheSizeForTheWholeGroup,
        child: _start(
          AvatarGroup(
            size: IdsSize.tiny,
            shape: AvatarShape.square,
            semanticLabel: context.strings.demo.avatarGroup.sizePropagation,
            children: const [
              Avatar(name: 'Alice Kim'),
              Avatar(
                name: 'Bob Lee',
                size: IdsSize.standard,
                shape: AvatarShape.circle,
              ),
            ],
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Put the count first',
      builder: (context) {
        final strings = context.strings.demo.avatarGroup;
        return Example(
          description: context.strings.examples.avatarGroup.putTheCountFirst,
          child: _start(
            AvatarGroup(
              max: 2,
              overflowFirst: true,
              overflowBuilder: (count) => Text('$count+'),
              overflowLabel: (count) => strings.andMore(count: count),
              semanticLabel: strings.reviewers,
              children: _members(context),
            ),
          ),
        );
      },
    ),
  ],
);

final avatarGroupChecks = WidgetbookComponent(
  name: 'AvatarGroup',
  useCases: [
    WidgetbookUseCase(
      name: 'Last on top',
      builder: (context) => AvatarGroup(
        max: 3,
        stacking: AvatarGroupStacking.lastOnTop,
        semanticLabel: context.strings.demo.avatarGroup.attendees,
        children: _members(context),
      ),
    ),
  ],
);

Widget _start(Widget child) =>
    Align(alignment: AlignmentDirectional.centerStart, child: child);
