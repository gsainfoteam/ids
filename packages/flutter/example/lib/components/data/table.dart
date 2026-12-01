import 'package:flutter/material.dart' hide Table, TableCell, TableRow;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../catalog/showcase.dart';
import '../../catalog/stand_ins.dart';
import '../../catalog/strings.dart';

const _balances = [125000, 48000, 9900, 0];

final table = WidgetbookComponent(
  name: 'Table',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) {
        final strings = context.strings.demo.table;
        return ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.dimension(576)),
          child: Table(
            variant: context.knobs.object.segmented(
              label: 'variant',
              options: TableVariant.values,
              labelBuilder: (variant) => variant.name,
            ),
            size: context.knobs.object.segmented(
              label: 'size',
              options: IdsSize.values,
              labelBuilder: (size) => size.name,
            ),
            layout: context.knobs.object.segmented(
              label: 'layout',
              options: TableLayout.values,
              labelBuilder: (layout) => layout.name,
            ),
            columnWidths:
                context.knobs.object.segmented(
                      label: 'columnWidths',
                      options: const ['none', 'first 160'],
                    ) ==
                    'none'
                ? null
                : const [160],
            semanticLabel: context.knobs.stringOrNull(
              label: 'semanticLabel',
              initialValue: strings.members,
            ),
            children: [
              TableHeader(
                children: [
                  TableRow(
                    children: [
                      TableHead(child: Text(strings.name)),
                      TableHead(child: Text(strings.email)),
                      TableHead(child: Text(strings.role)),
                      TableHead(
                        align: TableAlign.end,
                        child: Text(strings.balance),
                      ),
                    ],
                  ),
                ],
              ),
              TableBody(
                children: [
                  for (final (index, person) in strings.people.indexed)
                    TableRow(
                      children: [
                        TableCell(child: Text(person.name)),
                        TableCell(child: Text(person.email)),
                        TableCell(child: Text(person.role)),
                        TableCell(
                          align: TableAlign.end,
                          child: Text(
                            strings.won(amount: grouped(_balances[index])),
                          ),
                        ),
                      ],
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
        final strings = context.strings.demo.table;
        return ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.dimension(448)),
          child: Table(
            semanticLabel: strings.members,
            children: [
              TableHeader(
                children: [
                  TableRow(
                    children: [
                      TableHead(child: Text(strings.name)),
                      TableHead(child: Text(strings.role)),
                    ],
                  ),
                ],
              ),
              TableBody(
                children: [
                  for (final person in strings.people.take(2))
                    TableRow(
                      children: [
                        TableCell(child: Text(person.name)),
                        TableCell(child: Text(person.role)),
                      ],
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
        final strings = context.strings.demo.table;
        final people = strings.people;
        final narrow = context.dimension(320);
        final wide = context.dimension(384);
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Variant × Size',
              children: [
                ShowcaseMatrix(
                  rows: IdsSize.values,
                  columns: TableVariant.values,
                  builder: (size, variant) => SizedBox(
                    width: narrow,
                    child: Table(
                      semanticLabel: '${variant.name} ${size.name}',
                      variant: variant,
                      size: size,
                      children: [
                        TableHeader(
                          children: [
                            TableRow(
                              children: [
                                TableHead(child: Text(strings.name)),
                                TableHead(
                                  align: TableAlign.end,
                                  child: Text(strings.balance),
                                ),
                              ],
                            ),
                          ],
                        ),
                        TableBody(
                          children: [
                            for (final (index, person)
                                in people.take(3).indexed)
                              TableRow(
                                children: [
                                  TableCell(child: Text(person.name)),
                                  TableCell(
                                    align: TableAlign.end,
                                    child: Text(
                                      strings.won(
                                        amount: grouped(_balances[index]),
                                      ),
                                    ),
                                  ),
                                ],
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
              title: 'Rows',
              children: [
                ShowcaseRow(
                  label: 'selected',
                  children: [
                    SizedBox(
                      width: narrow,
                      child: Table(
                        semanticLabel: strings.selectedRows,
                        children: [
                          TableHeader(
                            children: [
                              TableRow(
                                children: [
                                  TableHead(child: Text(strings.name)),
                                  TableHead(child: Text(strings.role)),
                                ],
                              ),
                            ],
                          ),
                          TableBody(
                            children: [
                              for (final (index, person) in people.indexed)
                                TableRow(
                                  selected: index == 1,
                                  children: [
                                    TableCell(child: Text(person.name)),
                                    TableCell(child: Text(person.role)),
                                  ],
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'striped · current',
                  children: [
                    SizedBox(
                      width: narrow,
                      child: Table(
                        semanticLabel: strings.stripedCurrent,
                        variant: TableVariant.striped,
                        children: [
                          TableBody(
                            children: [
                              for (final (index, person) in people.indexed)
                                TableRow(
                                  current: index == 1,
                                  children: [
                                    TableHead(child: Text(person.name)),
                                    TableCell(child: Text(person.role)),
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
              title: 'Parts',
              children: [
                ShowcaseRow(
                  label: 'caption · footer',
                  children: [
                    SizedBox(
                      width: wide,
                      child: Table(
                        semanticLabel: strings.balance,
                        children: [
                          TableCaption(child: Text(strings.asOf)),
                          TableHeader(
                            children: [
                              TableRow(
                                children: [
                                  TableHead(child: Text(strings.name)),
                                  TableHead(child: Text(strings.role)),
                                  TableHead(
                                    align: TableAlign.end,
                                    child: Text(strings.balance),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          TableBody(
                            children: [
                              for (final (index, person) in people.indexed)
                                TableRow(
                                  children: [
                                    TableCell(child: Text(person.name)),
                                    TableCell(
                                      child: Align(
                                        alignment:
                                            AlignmentDirectional.centerStart,
                                        child: StandInChip(
                                          child: Text(person.role),
                                        ),
                                      ),
                                    ),
                                    TableCell(
                                      align: TableAlign.end,
                                      child: Text(
                                        strings.won(
                                          amount: grouped(_balances[index]),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          TableFooter(
                            children: [
                              TableRow(
                                children: [
                                  TableHead(
                                    colSpan: 2,
                                    child: Text(strings.total),
                                  ),
                                  TableCell(
                                    align: TableAlign.end,
                                    child: Text(
                                      strings.won(
                                        amount: grouped(
                                          _balances.reduce((a, b) => a + b),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'align',
                  children: [
                    SizedBox(
                      width: wide,
                      child: Table(
                        semanticLabel: strings.alignment,
                        variant: TableVariant.ghost,
                        children: [
                          const TableHeader(
                            children: [
                              TableRow(
                                children: [
                                  TableHead(child: Text('start')),
                                  TableHead(
                                    align: TableAlign.center,
                                    child: Text('center'),
                                  ),
                                  TableHead(
                                    align: TableAlign.end,
                                    child: Text('end'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          TableBody(
                            children: [
                              TableRow(
                                children: [
                                  TableCell(child: Text(strings.first)),
                                  TableCell(
                                    align: TableAlign.center,
                                    child: Text(strings.second),
                                  ),
                                  TableCell(
                                    align: TableAlign.end,
                                    child: Text(strings.third),
                                  ),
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
          ],
        );
      },
    ),

    WidgetbookUseCase(
      name: 'Select a row on press',
      builder: (context) {
        final strings = context.strings.demo.table;
        return Example(
          description: context.strings.examples.table.selectARowOnPress,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.dimension(448)),
            child: Controlled<int?>(
              initial: null,
              builder: (selected, onChanged) => Table(
                semanticLabel: strings.members,
                children: [
                  TableHeader(
                    children: [
                      TableRow(
                        children: [
                          TableHead(child: Text(strings.name)),
                          TableHead(child: Text(strings.email)),
                        ],
                      ),
                    ],
                  ),
                  TableBody(
                    children: [
                      for (final (index, person) in strings.people.indexed)
                        TableRow(
                          selected: selected == index,
                          onPressed: () => onChanged(index),
                          children: [
                            TableHead(
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: StandInButton(
                                  variant: IdsVariant.ghost,
                                  size: IdsSize.tiny,
                                  onPressed: () => onChanged(index),
                                  child: Text(person.name),
                                ),
                              ),
                            ),
                            TableCell(child: Text(person.email)),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Pin the header while scrolling',
      builder: (context) {
        final strings = context.strings.demo.table;
        return Example(
          description:
              context.strings.examples.table.pinTheHeaderWhileScrolling,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: context.dimension(448),
              maxHeight: context.dimension(256),
            ),
            child: Table(
              variant: TableVariant.striped,
              semanticLabel: strings.longList,
              children: [
                TableHeader(
                  children: [
                    TableRow(
                      children: [
                        TableHead(child: Text(strings.number)),
                        TableHead(child: Text(strings.name)),
                        TableHead(
                          align: TableAlign.end,
                          child: Text(strings.score),
                        ),
                      ],
                    ),
                  ],
                ),
                TableBody(
                  children: [
                    for (var index = 0; index < 30; index++)
                      TableRow(
                        children: [
                          TableCell(child: Text('${index + 1}')),
                          TableCell(
                            child: Text(strings.student(number: index + 1)),
                          ),
                          TableCell(
                            align: TableAlign.end,
                            child: Text('${(index * 37) % 100}'),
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
    WidgetbookUseCase(
      name: 'Scroll a wide table',
      builder: (context) {
        final strings = context.strings.demo.table;
        return Example(
          description: context.strings.examples.table.scrollAWideTable,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.dimension(384)),
            child: Table(
              semanticLabel: strings.monthly,
              children: [
                TableHeader(
                  children: [
                    TableRow(
                      children: [
                        TableHead(child: Text(strings.item)),
                        for (var month = 1; month <= 12; month++)
                          TableHead(
                            align: TableAlign.end,
                            child: Text(strings.month(month: month)),
                          ),
                      ],
                    ),
                  ],
                ),
                TableBody(
                  children: [
                    for (final (row, item) in [
                      strings.sales,
                      strings.cost,
                      strings.profit,
                    ].indexed)
                      TableRow(
                        children: [
                          TableHead(child: Text(item)),
                          for (var month = 0; month < 12; month++)
                            TableCell(
                              align: TableAlign.end,
                              child: Text(
                                strings.won(
                                  amount: grouped(
                                    (row + 1) * (month + 3) * 1000,
                                  ),
                                ),
                              ),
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
