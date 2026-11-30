import 'package:flutter/material.dart' hide Badge;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../catalog/showcase.dart';
import '../../catalog/stand_ins.dart';
import '../../catalog/strings.dart';

Widget _photo() => Image(image: portrait(210), excludeFromSemantics: true);

final item = WidgetbookComponent(
  name: 'Item',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) {
        final strings = context.strings.demo.item;
        return SizedBox(
          width: context.dimension(384),
          child: Item(
            variant: context.knobs.objectOrNull.segmented(
              label: 'variant',
              options: ItemVariant.values,
              initialOption: ItemVariant.outline,
              labelBuilder: (variant) => variant.name,
            ),
            size: context.knobs.objectOrNull.segmented(
              label: 'size',
              options: IdsSize.values,
              labelBuilder: (size) => size.name,
            ),
            onPressed: context.knobs.boolean(label: 'onPressed') ? () {} : null,
            selected: context.knobs.booleanOrNull(
              label: 'selected',
              defaultToNull: true,
            ),
            disabled: context.knobs.boolean(label: 'disabled'),
            children: [
              ItemMedia(child: Avatar(name: strings.name)),
              ItemContent(
                children: [
                  ItemTitle(child: Text(strings.name)),
                  const ItemDescription(child: Text('kim@example.com')),
                ],
              ),
              ItemActions(
                children: [
                  StandInIconButton(
                    icon: const Icon(Icons.more_vert_outlined),
                    label: strings.more,
                    size: IdsSize.tiny,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) {
        final strings = context.strings.demo.item;
        return SizedBox(
          width: context.dimension(320),
          child: Item(
            variant: ItemVariant.outline,
            children: [
              ItemMedia(child: Avatar(name: strings.name)),
              ItemContent(
                children: [
                  ItemTitle(child: Text(strings.name)),
                  const ItemDescription(child: Text('kim@example.com')),
                ],
              ),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(name: 'Gallery', builder: (context) => const _Gallery()),
    WidgetbookUseCase(
      name: 'Open a row on press',
      builder: (context) => Example(
        description: context.strings.examples.item.openARowOnPress,
        child: const _OpenOnPress(),
      ),
    ),
    WidgetbookUseCase(
      name: 'Select a row',
      builder: (context) => Example(
        description: context.strings.examples.item.selectARow,
        child: const _Selectable(),
      ),
    ),
    WidgetbookUseCase(
      name: 'Link a row to a page',
      builder: (context) {
        final strings = context.strings.demo.item;
        return Example(
          description: context.strings.examples.item.linkARowToAPage,
          child: SizedBox(
            width: context.dimension(320),
            child: ItemGroup(
              semanticLabel: strings.frequentPages,
              children: [
                for (final (title, description) in [
                  (strings.notices, strings.noticesDescription),
                  (strings.shuttle, strings.shuttleDescription),
                ])
                  Item(
                    onPressed: () {},
                    children: [
                      ItemContent(
                        children: [
                          ItemTitle(child: Text(title)),
                          ItemDescription(child: Text(description)),
                        ],
                      ),
                      const ItemActions(
                        children: [Icon(Icons.chevron_right_outlined)],
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Build a navigation list',
      builder: (context) {
        final strings = context.strings.demo.item;
        return Example(
          description: context.strings.examples.item.buildANavigationList,
          child: SizedBox(
            width: context.dimension(224),
            child: ItemGroup(
              variant: ItemGroupVariant.ghost,
              size: IdsSize.tiny,
              semanticLabel: strings.menu,
              children: [
                Item(
                  selected: true,
                  onPressed: () {},
                  children: [
                    const ItemMedia(child: Icon(Icons.home_outlined)),
                    ItemContent(
                      children: [ItemTitle(child: Text(strings.home))],
                    ),
                  ],
                ),
                Item(
                  onPressed: () {},
                  children: [
                    const ItemMedia(child: Icon(Icons.inbox_outlined)),
                    ItemContent(
                      children: [ItemTitle(child: Text(strings.inbox))],
                    ),
                    const ItemActions(
                      children: [
                        Badge.count(
                          count: 12,
                          size: IdsSize.tiny,
                          variant: BadgeVariant.soft,
                          colorScheme: BadgeColorScheme.primary,
                        ),
                      ],
                    ),
                  ],
                ),
                const ItemSeparator(),
                Item(
                  onPressed: () {},
                  children: [
                    const ItemMedia(child: Icon(Icons.settings_outlined)),
                    ItemContent(
                      children: [ItemTitle(child: Text(strings.settings))],
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'List attached files',
      builder: (context) {
        final strings = context.strings.demo.item;
        return Example(
          description: context.strings.examples.item.listAttachedFiles,
          child: SizedBox(
            width: context.dimension(320),
            child: ItemGroup(
              variant: ItemGroupVariant.separated,
              semanticLabel: strings.attachments,
              children: [
                for (final (name, size, thumbnail) in [
                  (strings.longFile, '2.4 MB', false),
                  (strings.sitePhoto, '1.2 MB', true),
                  (strings.minutes, '3 KB', false),
                ])
                  Item(
                    variant: ItemVariant.outline,
                    children: [
                      ItemMedia(
                        variant: ItemVariant.soft,
                        child: thumbnail
                            ? _photo()
                            : const Icon(Icons.insert_drive_file_outlined),
                      ),
                      ItemContent(
                        children: [
                          ItemTitle(truncate: true, child: Text(name)),
                          ItemDescription(child: Text(size)),
                        ],
                      ),
                      ItemActions(
                        children: [
                          StandInIconButton(
                            icon: const Icon(Icons.close_outlined),
                            label: strings.remove(name: name),
                            size: IdsSize.tiny,
                          ),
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

class _Gallery extends StatelessWidget {
  const _Gallery();

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final strings = context.strings.demo.item;
    final narrow = context.dimension(224);
    final wide = context.dimension(320);
    return Showcase(
      children: [
        ShowcaseSection(
          title: 'Variant × Size',
          children: [
            ShowcaseMatrix(
              rows: IdsSize.values,
              columns: ItemVariant.values,
              builder: (size, variant) => SizedBox(
                width: context.dimension(256),
                child: Item(
                  variant: variant,
                  size: size,
                  children: [
                    const ItemMedia(
                      variant: ItemVariant.soft,
                      child: Icon(Icons.notifications_outlined),
                    ),
                    ItemContent(
                      children: [
                        ItemTitle(child: Text(variant.name)),
                        ItemDescription(child: Text('size ${size.name}')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        ShowcaseSection(
          title: 'Tile × Text',
          children: [
            ShowcaseMatrix(
              rows: IdsSize.values,
              columns: const ['title', 'one line', 'two lines'],
              builder: (size, text) => SizedBox(
                width: context.dimension(256),
                child: Item(
                  variant: ItemVariant.outline,
                  size: size,
                  children: [
                    const ItemMedia(
                      variant: ItemVariant.soft,
                      child: Icon(Icons.notifications_outlined),
                    ),
                    ItemContent(
                      children: [
                        ItemTitle(child: Text(strings.notifications)),
                        if (text == 'one line')
                          ItemDescription(child: Text(strings.newComments)),
                        if (text == 'two lines')
                          ItemDescription(child: Text(strings.newCommentsLong)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        ShowcaseSection(
          title: 'Media',
          children: [
            for (final (label, description) in [
              ('icon', null),
              ('description', strings.inboxCount),
            ])
              ShowcaseRow(
                label: label,
                children: [
                  for (final variant in ItemVariant.values)
                    SizedBox(
                      width: narrow,
                      child: Item(
                        variant: ItemVariant.outline,
                        children: [
                          ItemMedia(
                            variant: variant,
                            child: const Icon(Icons.inbox_outlined),
                          ),
                          ItemContent(
                            children: [
                              ItemTitle(child: Text('media ${variant.name}')),
                              if (description != null)
                                ItemDescription(child: Text(description)),
                            ],
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ShowcaseRow(
              label: 'image',
              children: [
                for (final variant in const [
                  ItemVariant.soft,
                  ItemVariant.outline,
                ])
                  SizedBox(
                    width: narrow,
                    child: Item(
                      variant: ItemVariant.outline,
                      children: [
                        ItemMedia(variant: variant, child: _photo()),
                        ItemContent(
                          children: [
                            ItemTitle(child: Text('image ${variant.name}')),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            ShowcaseRow(
              label: 'avatar group',
              children: [
                SizedBox(
                  width: wide,
                  child: Item(
                    variant: ItemVariant.outline,
                    children: [
                      ItemMedia(
                        child: AvatarGroup(
                          size: IdsSize.tiny,
                          max: 3,
                          semanticLabel: strings.chatMembers,
                          children: [
                            const Avatar(name: 'Alice Kim'),
                            const Avatar(name: 'Bob Lee'),
                            const Avatar(name: 'Carol Park'),
                            Avatar(name: strings.chatMember),
                          ],
                        ),
                      ),
                      ItemContent(
                        children: [
                          ItemTitle(child: Text(strings.designSystem)),
                          ItemDescription(child: Text(strings.tokensDone)),
                        ],
                      ),
                      const ItemActions(children: [Badge.count(count: 3)]),
                    ],
                  ),
                ),
              ],
            ),
            ShowcaseRow(
              label: 'two lines',
              children: [
                SizedBox(
                  width: wide,
                  child: Item(
                    variant: ItemVariant.outline,
                    children: [
                      const ItemMedia(
                        variant: ItemVariant.soft,
                        child: Icon(Icons.insert_drive_file_outlined),
                      ),
                      ItemContent(
                        children: [
                          ItemTitle(child: Text(strings.minutes)),
                          ItemDescription(child: Text(strings.longDescription)),
                        ],
                      ),
                      ItemContent(
                        children: [
                          Text(
                            strings.minutesAgo,
                            style: ids.textStyle(
                              IdsTypography.captionC1Regular,
                              color: ids.colors.textNeutral,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ShowcaseRow(
              label: 'truncate',
              children: [
                SizedBox(
                  width: wide,
                  child: Item(
                    variant: ItemVariant.outline,
                    children: [
                      const ItemMedia(
                        variant: ItemVariant.soft,
                        child: Icon(Icons.insert_drive_file_outlined),
                      ),
                      ItemContent(
                        children: [
                          ItemTitle(
                            truncate: true,
                            child: Text(strings.longFile),
                          ),
                          const ItemDescription(child: Text('2.4 MB')),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        ShowcaseSection(
          title: 'States',
          children: [
            ShowcaseRow(
              label: 'interactive',
              children: [
                SizedBox(
                  width: narrow,
                  child: Item(
                    onPressed: () {},
                    children: [
                      const ItemMedia(child: Icon(Icons.settings_outlined)),
                      ItemContent(
                        children: [ItemTitle(child: Text(strings.settings))],
                      ),
                      const ItemActions(children: [StandInKbd('⌘,')]),
                    ],
                  ),
                ),
              ],
            ),
            ShowcaseRow(
              label: 'selected',
              children: [
                SizedBox(
                  width: narrow,
                  child: Item(
                    selected: true,
                    onPressed: () {},
                    children: [
                      const ItemMedia(child: Icon(Icons.home_outlined)),
                      ItemContent(
                        children: [ItemTitle(child: Text(strings.home))],
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: narrow,
                  child: const Item(
                    selected: true,
                    variant: ItemVariant.soft,
                    children: [
                      ItemContent(
                        children: [ItemTitle(child: Text('soft · selected'))],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ShowcaseRow(
              label: 'disabled',
              children: [
                SizedBox(
                  width: narrow,
                  child: Item(
                    disabled: true,
                    onPressed: () {},
                    children: [
                      const ItemMedia(child: Icon(Icons.dark_mode_outlined)),
                      ItemContent(
                        children: [ItemTitle(child: Text(strings.darkMode))],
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
  }
}

class _OpenOnPress extends StatefulWidget {
  const _OpenOnPress();

  @override
  State<_OpenOnPress> createState() => _OpenOnPressState();
}

class _OpenOnPressState extends State<_OpenOnPress> {
  var _archived = 0;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings.demo.item;
    return SizedBox(
      width: context.dimension(384),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: context.dimension(12),
        children: [
          Item(
            variant: ItemVariant.outline,
            onPressed: () {},
            children: [
              const ItemMedia(child: Avatar(name: 'Alice Kim')),
              ItemContent(
                children: [
                  const ItemTitle(child: Text('Alice Kim')),
                  ItemDescription(child: Text(strings.sentSlides)),
                ],
              ),
              ItemActions(
                children: [
                  StandInIconButton(
                    icon: const Icon(Icons.inbox_outlined),
                    label: strings.archive,
                    size: IdsSize.tiny,
                    onPressed: () => setState(() => _archived++),
                  ),
                ],
              ),
            ],
          ),
          Semantics(label: strings.archivedCount, child: Text('$_archived')),
        ],
      ),
    );
  }
}

class _Selectable extends StatefulWidget {
  const _Selectable();

  @override
  State<_Selectable> createState() => _SelectableState();
}

class _SelectableState extends State<_Selectable> {
  var _selected = 0;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings.demo.item;
    return SizedBox(
      width: context.dimension(320),
      child: ItemGroup(
        semanticLabel: strings.files,
        children: [
          for (final (index, file) in [
            strings.report,
            strings.budget,
            strings.minutes,
          ].indexed)
            Item(
              selected: _selected == index,
              onPressed: () => setState(() => _selected = index),
              children: [
                const ItemMedia(child: Icon(Icons.insert_drive_file_outlined)),
                ItemContent(children: [ItemTitle(child: Text(file))]),
              ],
            ),
        ],
      ),
    );
  }
}
