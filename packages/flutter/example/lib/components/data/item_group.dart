import 'package:flutter/material.dart';
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../catalog/showcase.dart';
import '../../catalog/stand_ins.dart';
import '../../catalog/strings.dart';

Widget _members(
  BuildContext context, {
  ItemGroupVariant variant = ItemGroupVariant.bordered,
  IdsSize? size,
}) {
  final strings = context.strings.demo.itemGroup;
  return ItemGroup(
    variant: variant,
    size: size,
    semanticLabel: strings.members,
    children: [
      for (final name in strings.memberNames)
        Item(
          children: [
            ItemMedia(child: Avatar(name: name)),
            ItemContent(children: [ItemTitle(child: Text(name))]),
          ],
        ),
    ],
  );
}

final itemGroup = WidgetbookComponent(
  name: 'ItemGroup',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) => SizedBox(
        width: context.dimension(320),
        child: ItemGroup(
          variant: context.knobs.object.segmented(
            label: 'variant',
            options: ItemGroupVariant.values,
            labelBuilder: (variant) => variant.name,
          ),
          size: context.knobs.objectOrNull.segmented(
            label: 'size',
            options: IdsSize.values,
            labelBuilder: (size) => size.name,
          ),
          semanticLabel: context.knobs.stringOrNull(
            label: 'semanticLabel',
            initialValue: context.strings.demo.itemGroup.members,
          ),
          children: [
            for (final name in context.strings.demo.itemGroup.memberNames)
              Item(
                children: [
                  ItemMedia(child: Avatar(name: name)),
                  ItemContent(children: [ItemTitle(child: Text(name))]),
                ],
              ),
          ],
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) =>
          SizedBox(width: context.dimension(320), child: _members(context)),
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final strings = context.strings.demo.itemGroup;
        final files = context.strings.demo.item;
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Separator',
              description: context.strings.notes.itemGroup.separator,
              children: [
                ShowcaseRow(
                  children: [
                    SizedBox(
                      width: context.dimension(320),
                      child: ItemGroup(
                        variant: ItemGroupVariant.ghost,
                        semanticLabel: strings.settings,
                        children: [
                          Item(
                            children: [
                              const ItemMedia(
                                child: Icon(Icons.notifications_outlined),
                              ),
                              ItemContent(
                                children: [
                                  ItemTitle(child: Text(strings.notifications)),
                                  ItemDescription(
                                    child: Text(
                                      strings.notificationsDescription,
                                    ),
                                  ),
                                ],
                              ),
                              ItemActions(
                                children: [
                                  StandInSwitch(
                                    label: strings.notifications,
                                    initial: true,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const ItemSeparator(),
                          Item(
                            children: [
                              const ItemMedia(
                                child: Icon(Icons.dark_mode_outlined),
                              ),
                              ItemContent(
                                children: [
                                  ItemTitle(child: Text(strings.darkMode)),
                                ],
                              ),
                              ItemActions(
                                children: [
                                  StandInSwitch(label: strings.darkMode),
                                ],
                              ),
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
              title: 'Variant',
              children: [
                for (final variant in ItemGroupVariant.values)
                  ShowcaseRow(
                    label: variant.name,
                    children: [
                      SizedBox(
                        width: context.dimension(288),
                        child: ItemGroup(
                          variant: variant,
                          size: IdsSize.tiny,
                          semanticLabel: variant.name,
                          children: [
                            for (final file in [
                              files.report,
                              files.budget,
                              files.minutes,
                            ])
                              Item(
                                children: [
                                  const ItemMedia(
                                    child: Icon(
                                      Icons.insert_drive_file_outlined,
                                    ),
                                  ),
                                  ItemContent(
                                    children: [ItemTitle(child: Text(file))],
                                  ),
                                ],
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
      },
    ),
    WidgetbookUseCase(
      name: 'Choose how rows are separated',
      builder: (context) {
        final strings = context.strings.demo.itemGroup;
        final files = context.strings.demo.item;
        return Example(
          description:
              context.strings.examples.itemGroup.chooseHowRowsAreSeparated,
          child: SizedBox(
            width: context.dimension(320),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: context.dimension(24),
              children: [
                _members(context),
                ItemGroup(
                  variant: ItemGroupVariant.separated,
                  semanticLabel: strings.attachments,
                  children: [
                    for (final file in [files.report, files.budget])
                      Item(
                        children: [
                          const ItemMedia(
                            variant: ItemVariant.soft,
                            child: Icon(Icons.insert_drive_file_outlined),
                          ),
                          ItemContent(children: [ItemTitle(child: Text(file))]),
                          ItemActions(
                            children: [
                              StandInIconButton(
                                icon: const Icon(Icons.close_outlined),
                                label: strings.clear(name: file),
                                size: IdsSize.tiny,
                              ),
                            ],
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
