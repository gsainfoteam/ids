import 'package:flutter/material.dart' hide IconButton;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart' hide Field;

import '../../catalog/showcase.dart';
import '../../catalog/strings.dart';

const _variants = [
  IdsVariant.solid,
  IdsVariant.soft,
  IdsVariant.outline,
  IdsVariant.ghost,
];

final pagination = WidgetbookComponent(
  name: 'Pagination',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) {
        final strings = context.strings.demo.pagination;
        return Pagination(
          semanticLabel: strings.label,
          pageCount: context.knobs.int.slider(
            label: 'pageCount',
            initialValue: 20,
            min: 1,
            max: 60,
          ),
          defaultPage: 1,
          siblingCount: context.knobs.int.slider(
            label: 'siblingCount',
            initialValue: 1,
            min: 0,
            max: 3,
          ),
          boundaryCount: context.knobs.int.slider(
            label: 'boundaryCount',
            initialValue: 1,
            min: 0,
            max: 3,
          ),
          size: context.knobs.object.segmented<IdsSize>(
            label: 'size',
            options: IdsSize.values,
            labelBuilder: (size) => size.name,
          ),
          variant: context.knobs.object.segmented<IdsVariant>(
            label: 'variant',
            initialOption: IdsVariant.soft,
            options: _variants,
            labelBuilder: (variant) => variant.name,
          ),
          disabled: context.knobs.boolean(label: 'disabled'),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) => Pagination(
        semanticLabel: context.strings.demo.pagination.label,
        pageCount: 10,
      ),
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final strings = context.strings.demo.pagination;
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Variant × Size',
              description: context.strings.notes.pagination.variant,
              children: [
                ShowcaseMatrix(
                  rows: IdsSize.values,
                  columns: _variants,
                  builder: (size, variant) => Pagination(
                    semanticLabel: strings.label,
                    pageCount: 12,
                    defaultPage: 6,
                    size: size,
                    variant: variant,
                    siblingCount: 0,
                  ),
                ),
              ],
            ),
            ShowcaseSection(
              title: 'States',
              children: [
                ShowcaseRow(
                  label: 'first page',
                  children: [
                    Pagination(semanticLabel: strings.label, pageCount: 8),
                  ],
                ),
                ShowcaseRow(
                  label: 'last page',
                  children: [
                    Pagination(
                      semanticLabel: strings.label,
                      pageCount: 8,
                      defaultPage: 8,
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'disabled',
                  children: [
                    Pagination(
                      semanticLabel: strings.label,
                      pageCount: 8,
                      defaultPage: 3,
                      disabled: true,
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
      name: 'Move through a long list',
      builder: (context) => Example(
        description: context.strings.examples.pagination.moveThroughALongList,
        child: const _Controlled(),
      ),
    ),
    WidgetbookUseCase(
      name: 'Add first and last buttons',
      builder: (context) {
        final strings = context.strings.demo.pagination;
        return Example(
          description:
              context.strings.examples.pagination.addFirstAndLastButtons,
          child: Pagination(
            semanticLabel: strings.label,
            pageCount: 40,
            defaultPage: 20,
            children: const [
              PaginationFirst(),
              PaginationPrevious(),
              PaginationLink(page: 19),
              PaginationLink(page: 20),
              PaginationLink(page: 21),
              PaginationNext(),
              PaginationLast(),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Show fewer pages',
      builder: (context) {
        final strings = context.strings.demo.pagination;
        return Example(
          description: context.strings.examples.pagination.showFewerPages,
          child: Pagination(
            semanticLabel: strings.label,
            pageCount: 40,
            defaultPage: 20,
            siblingCount: 0,
            boundaryCount: 0,
          ),
        );
      },
    ),
  ],
);

final paginationChecks = WidgetbookComponent(
  name: 'Pagination',
  useCases: [
    WidgetbookUseCase(
      name: 'The arrows point the other way in right-to-left text',
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Pagination(
          semanticLabel: context.strings.demo.pagination.label,
          pageCount: 10,
          defaultPage: 5,
        ),
      ),
    ),
  ],
);

class _Controlled extends StatefulWidget {
  const _Controlled();

  @override
  State<_Controlled> createState() => _ControlledState();
}

class _ControlledState extends State<_Controlled> {
  static const _pageCount = 24;
  var _page = 1;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings.demo.pagination;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: context.dimension(12),
      children: [
        Text('${strings.showing} $_page ${strings.of} $_pageCount'),
        Pagination(
          semanticLabel: strings.label,
          pageCount: _pageCount,
          page: _page,
          onPageChange: (page) => setState(() => _page = page),
        ),
      ],
    );
  }
}
