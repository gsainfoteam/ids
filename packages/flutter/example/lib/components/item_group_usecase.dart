import 'package:flutter/material.dart';
import 'package:ids_flutter/ids.dart' as ids;
import 'package:widgetbook/widgetbook.dart';

import 'story_kit.dart';

const _files = ['보고서.pdf', '예산안.xlsx', '회의록.md'];
const _members = ['김철수', '이영희', '박민수'];

final itemGroupUseCases = [
  WidgetbookUseCase(
    name: 'Playground',
    builder: (context) {
      final variant = dropdown(
        context,
        'variant',
        ids.ItemGroupVariant.values,
        initial: ids.ItemGroupVariant.bordered,
      );
      final size = dropdown(
        context,
        'size',
        ids.IdsSize.values,
        initial: ids.IdsSize.standard,
      );
      return SizedBox(
        width: 320,
        child: ids.ItemGroup(
          variant: variant,
          size: size,
          semanticLabel: '멤버',
          children: [
            for (final name in _members)
              ids.Item(
                children: [
                  ids.ItemMedia(child: ids.Avatar(name: name)),
                  ids.ItemContent(children: [ids.ItemTitle(child: Text(name))]),
                ],
              ),
          ],
        ),
      );
    },
  ),
  WidgetbookUseCase(
    name: 'Gallery',
    builder: (context) => Showcase(
      children: [
        const ShowcaseSection(
          title: 'Separator',
          description: 'ghost 그룹 안의 Item.Separator 는 목록 항목으로 세지 않는 구분선입니다.',
          children: [
            ShowcaseRow(
              children: [
                SizedBox(
                  width: 320,
                  child: ids.ItemGroup(
                    variant: ids.ItemGroupVariant.ghost,
                    semanticLabel: '설정',
                    children: [
                      ids.Item(
                        children: [
                          ids.ItemMedia(
                            child: Icon(Icons.notifications_outlined),
                          ),
                          ids.ItemContent(
                            children: [
                              ids.ItemTitle(child: Text('알림')),
                              ids.ItemDescription(child: Text('새 메시지 알림 받기')),
                            ],
                          ),
                          ids.ItemActions(
                            children: [
                              StandInSwitch(label: '알림', initial: true),
                            ],
                          ),
                        ],
                      ),
                      ids.ItemSeparator(),
                      ids.Item(
                        children: [
                          ids.ItemMedia(child: Icon(Icons.dark_mode_outlined)),
                          ids.ItemContent(
                            children: [ids.ItemTitle(child: Text('다크 모드'))],
                          ),
                          ids.ItemActions(
                            children: [StandInSwitch(label: '다크 모드')],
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
            for (final variant in ids.ItemGroupVariant.values)
              ShowcaseRow(
                label: variant.name,
                children: [
                  SizedBox(
                    width: 288,
                    child: ids.ItemGroup(
                      variant: variant,
                      size: ids.IdsSize.tiny,
                      semanticLabel: variant.name,
                      children: [
                        for (final file in _files)
                          ids.Item(
                            children: [
                              const ids.ItemMedia(
                                child: Icon(Icons.insert_drive_file_outlined),
                              ),
                              ids.ItemContent(
                                children: [ids.ItemTitle(child: Text(file))],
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
    ),
  ),
  WidgetbookUseCase(
    name: 'Variant',
    builder: (context) => SizedBox(
      width: 320,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: [
          ids.ItemGroup(
            variant: ids.ItemGroupVariant.bordered,
            semanticLabel: '멤버',
            children: [
              for (final name in _members)
                ids.Item(
                  children: [
                    ids.ItemMedia(child: ids.Avatar(name: name)),
                    ids.ItemContent(
                      children: [ids.ItemTitle(child: Text(name))],
                    ),
                  ],
                ),
            ],
          ),
          ids.ItemGroup(
            variant: ids.ItemGroupVariant.separated,
            semanticLabel: '첨부 파일',
            children: [
              for (final file in const ['보고서.pdf', '예산안.xlsx'])
                ids.Item(
                  children: [
                    const ids.ItemMedia(
                      variant: ids.ItemVariant.soft,
                      child: Icon(Icons.insert_drive_file_outlined),
                    ),
                    ids.ItemContent(
                      children: [ids.ItemTitle(child: Text(file))],
                    ),
                    ids.ItemActions(
                      children: [
                        StandInIconButton(
                          icon: const Icon(Icons.close_outlined),
                          label: '$file 지우기',
                          size: ids.IdsSize.tiny,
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
  ),
];
