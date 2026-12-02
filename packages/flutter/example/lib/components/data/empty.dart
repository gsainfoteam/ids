import 'package:flutter/material.dart' hide Card;
import 'package:ids_flutter/ids.dart' hide Table, TableCell, TableRow;
import 'package:widgetbook/widgetbook.dart';

import '../../catalog/showcase.dart';
import '../../catalog/stand_ins.dart';
import '../../catalog/strings.dart';

const _variants = [EmptyVariant.ghost, EmptyVariant.soft, EmptyVariant.outline];

final empty = WidgetbookComponent(
  name: 'Empty',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) {
        final strings = context.strings.demo.empty;
        return ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.dimension(448)),
          child: Empty(
            variant: context.knobs.object.segmented(
              label: 'variant',
              options: _variants,
              labelBuilder: (variant) => variant.name,
            ),
            size: context.knobs.object.segmented(
              label: 'size',
              options: IdsSize.values,
              labelBuilder: (size) => size.name,
            ),
            align: context.knobs.object.segmented(
              label: 'align',
              options: EmptyAlign.values,
              labelBuilder: (align) => align.name,
            ),
            children: [
              const EmptyMedia(child: Icon(Icons.folder_open_outlined)),
              EmptyTitle(child: Text(strings.projectsTitle)),
              EmptyDescription(child: Text(strings.projectsDescription)),
              EmptyActions(
                children: [
                  StandInButton(
                    onPressed: () {},
                    icon: const Icon(Icons.add_outlined),
                    child: Text(strings.createProject),
                  ),
                  StandInButton(
                    variant: IdsVariant.outline,
                    onPressed: () {},
                    child: Text(strings.importProject),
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
        final strings = context.strings.demo.empty;
        return ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.dimension(448)),
          child: Empty(
            children: [
              const EmptyMedia(child: Icon(Icons.folder_open_outlined)),
              EmptyTitle(child: Text(strings.projectsTitle)),
              EmptyDescription(child: Text(strings.projectsDescription)),
              EmptyActions(
                children: [
                  StandInButton(
                    onPressed: () {},
                    child: Text(strings.createProject),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final strings = context.strings.demo.empty;
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Variant × Size',
              children: [
                ShowcaseMatrix(
                  rows: IdsSize.values,
                  columns: _variants,
                  builder: (size, variant) => SizedBox(
                    width: context.dimension(288),
                    child: Empty(
                      variant: variant,
                      size: size,
                      children: [
                        EmptyTitle(child: Text(variant.name)),
                        EmptyDescription(child: Text('size ${size.name}')),
                        EmptyActions(
                          children: [
                            StandInButton(
                              size: size,
                              onPressed: () {},
                              child: Text(strings.create),
                            ),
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
              description: context.strings.notes.empty.media,
              children: [
                ShowcaseMatrix(
                  rows: IdsSize.values,
                  columns: EmptyMediaVariant.values,
                  builder: (size, variant) => SizedBox(
                    width: context.dimension(224),
                    child: Empty(
                      size: size,
                      children: [
                        EmptyMedia(
                          variant: variant,
                          child: const Icon(Icons.search_outlined),
                        ),
                        EmptyTitle(child: Text(strings.noResults)),
                      ],
                    ),
                  ),
                ),
                ShowcaseRow(
                  label: 'default',
                  children: [
                    for (final variant in const [
                      EmptyVariant.outline,
                      EmptyVariant.soft,
                    ])
                      SizedBox(
                        width: context.dimension(224),
                        child: Empty(
                          variant: variant,
                          children: [
                            EmptyTitle(child: Text(strings.noMessages)),
                          ],
                        ),
                      ),
                  ],
                ),
                ShowcaseRow(
                  label: 'illustration',
                  children: [
                    SizedBox(
                      width: context.dimension(288),
                      child: Empty(
                        variant: EmptyVariant.outline,
                        children: [
                          const EmptyMedia(
                            variant: EmptyMediaVariant.ghost,
                            child: _Illustration(),
                          ),
                          EmptyTitle(child: Text(strings.emptyFolderTitle)),
                          EmptyDescription(
                            child: Text(strings.emptyFolderDescription),
                          ),
                          EmptyActions(
                            children: [
                              StandInButton(
                                onPressed: () {},
                                icon: const Icon(Icons.file_upload_outlined),
                                child: Text(strings.uploadFile),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'hidden',
                  children: [
                    SizedBox(
                      width: context.dimension(224),
                      child: Empty(
                        variant: EmptyVariant.outline,
                        size: IdsSize.tiny,
                        children: [
                          const EmptyMedia(hidden: true),
                          EmptyTitle(child: Text(strings.nothingToShow)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Align',
              children: [
                ShowcaseRow(
                  children: [
                    for (final align in EmptyAlign.values)
                      SizedBox(
                        width: context.dimension(288),
                        child: Empty(
                          variant: EmptyVariant.outline,
                          align: align,
                          children: [
                            const EmptyMedia(child: Icon(Icons.group_outlined)),
                            EmptyTitle(child: Text('align ${align.name}')),
                            EmptyDescription(
                              child: Text(strings.inviteDescription),
                            ),
                            EmptyActions(
                              children: [
                                StandInButton(
                                  onPressed: () {},
                                  child: Text(strings.invite),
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
      name: 'Show an empty card',
      builder: (context) {
        final strings = context.strings.demo.empty;
        return Example(
          description: context.strings.examples.empty.showAnEmptyCard,
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: 1,
            child: SizedBox(
              width: context.dimension(384),
              child: Card(
                children: [
                  CardHeader(
                    children: [
                      CardTitle(
                        headingLevel: 2,
                        child: Text(strings.activityTitle),
                      ),
                      CardDescription(child: Text(strings.activityDescription)),
                    ],
                  ),
                  CardContent(
                    child: Empty(
                      variant: EmptyVariant.soft,
                      size: IdsSize.tiny,
                      children: [
                        EmptyTitle(
                          headingLevel: 3,
                          child: Text(strings.noActivityTitle),
                        ),
                        EmptyDescription(
                          child: Text(strings.noActivityDescription),
                        ),
                        EmptyActions(
                          children: [
                            StandInButton(
                              size: IdsSize.tiny,
                              onPressed: () {},
                              child: Text(strings.createDocument),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Fill an empty table body',
      builder: (context) {
        final strings = context.strings.demo.empty;
        final ids = IdsProvider.of(context);
        final heading = ids.textStyle(
          IdsTypography.bodyB3Medium,
          color: ids.colors.textNeutral,
        );
        return Example(
          description: context.strings.examples.empty.fillAnEmptyTableBody,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.only(bottom: ids.dimension(8)),
                child: Text(
                  strings.members,
                  style: ids.textStyle(
                    IdsTypography.bodyB3Semibold,
                    color: ids.colors.textNeutralStrong,
                  ),
                ),
              ),
              Table(
                children: [
                  TableRow(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: ids.colors.borderNeutral),
                      ),
                    ),
                    children: [
                      for (final column in [
                        strings.memberName,
                        strings.memberEmail,
                        strings.memberRole,
                      ])
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: ids.dimension(12),
                            vertical: ids.dimension(8),
                          ),
                          child: Text(column, style: heading),
                        ),
                    ],
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.all(ids.dimension(8)),
                child: Empty(
                  size: IdsSize.tiny,
                  children: [
                    const EmptyMedia(child: Icon(Icons.group_outlined)),
                    EmptyTitle(child: Text(strings.noMembersTitle)),
                    EmptyDescription(child: Text(strings.noMembersDescription)),
                    EmptyActions(
                      children: [
                        StandInButton(
                          size: IdsSize.tiny,
                          onPressed: () {},
                          child: Text(strings.invite),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Replace a list with no matches',
      builder: (context) => Example(
        description: context.strings.examples.empty.replaceAListWithNoMatches,
        child: const Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: 1,
          child: _ListWithNoMatches(),
        ),
      ),
    ),
  ],
);

class _ListWithNoMatches extends StatefulWidget {
  const _ListWithNoMatches();

  @override
  State<_ListWithNoMatches> createState() => _ListWithNoMatchesState();
}

class _ListWithNoMatchesState extends State<_ListWithNoMatches> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings.demo.empty;
    final query = _query.text.trim().toLowerCase();
    final matches = strings.cities
        .where((city) => city.toLowerCase().contains(query))
        .toList();
    return SizedBox(
      width: context.dimension(320),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: context.dimension(8),
        children: [
          StandInTextField(
            controller: _query,
            onChanged: (_) => setState(() {}),
            placeholder: strings.searchCities,
            icon: Icons.search_outlined,
          ),
          if (matches.isNotEmpty)
            ItemGroup(
              semanticLabel: strings.cityList,
              children: [
                for (final city in matches)
                  Item(
                    size: IdsSize.tiny,
                    children: [
                      ItemContent(children: [ItemTitle(child: Text(city))]),
                    ],
                  ),
              ],
            )
          else
            Empty(
              size: IdsSize.tiny,
              children: [
                const EmptyMedia(child: Icon(Icons.search_outlined)),
                EmptyTitle(child: Text(strings.noMatchesTitle)),
                EmptyDescription(child: Text(strings.noMatchesDescription)),
                EmptyActions(
                  children: [
                    StandInButton(
                      size: IdsSize.tiny,
                      variant: IdsVariant.outline,
                      onPressed: () => setState(_query.clear),
                      child: Text(strings.clearQuery),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: context.dimension(160),
    height: context.dimension(112),
    child: CustomPaint(painter: _Folder(IdsProvider.of(context).colors)),
  );
}

class _Folder extends CustomPainter {
  const _Folder(this.colors);

  final IdsColors colors;

  static const _size = Size(160, 112);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / _size.width, size.height / _size.height)
      ..drawOval(
        Rect.fromCenter(center: const Offset(80, 102), width: 120, height: 16),
        Paint()..color = colors.bgNeutralSoft,
      )
      ..drawPath(
        Path()
          ..moveTo(28, 30)
          ..relativeLineTo(40, 0)
          ..relativeLineTo(10, 10)
          ..relativeLineTo(54, 0)
          ..relativeLineTo(0, 54)
          ..lineTo(28, 94)
          ..close(),
        Paint()..color = colors.bgPrimarySoft,
      )
      ..drawRect(
        const Rect.fromLTRB(28, 48, 132, 94),
        Paint()..color = colors.borderPrimaryStrong,
      )
      ..drawCircle(
        const Offset(118, 22),
        10,
        Paint()..color = colors.bgWarningSolid,
      );
  }

  @override
  bool shouldRepaint(_Folder oldDelegate) => oldDelegate.colors != colors;
}
