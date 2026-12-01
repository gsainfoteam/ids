import 'package:flutter/material.dart' hide IconButton;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart' hide Field;

import '../../catalog/showcase.dart';
import '../../catalog/strings.dart';

Widget _link(String label, {Widget? icon}) => BreadcrumbItem(
  child: BreadcrumbLink(
    onPressed: () {},
    child: icon == null
        ? Text(label)
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [icon, Text(label)],
          ),
  ),
);

Widget _page(String label) =>
    BreadcrumbItem(child: BreadcrumbPage(child: Text(label)));

final breadcrumb = WidgetbookComponent(
  name: 'Breadcrumb',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) {
        final strings = context.strings.demo.breadcrumb;
        return Breadcrumb(
          semanticLabel: strings.label,
          size: context.knobs.object.segmented<IdsSize>(
            label: 'size',
            options: IdsSize.values,
            labelBuilder: (size) => size.name,
          ),
          maxItems: context.knobs.intOrNull.slider(
            label: 'maxItems',
            initialValue: null,
            min: 2,
            max: 5,
          ),
          children: [
            _link(strings.home),
            _link(strings.docs),
            _link(strings.components),
            _link(strings.navigation),
            _page(strings.page),
          ],
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) {
        final strings = context.strings.demo.breadcrumb;
        return Breadcrumb(
          semanticLabel: strings.label,
          children: [
            _link(strings.home),
            _link(strings.docs),
            _page(strings.page),
          ],
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final strings = context.strings.demo.breadcrumb;
        Widget path(IdsSize size, {int? maxItems}) => Breadcrumb(
          semanticLabel: strings.label,
          size: size,
          maxItems: maxItems,
          children: [
            _link(strings.home),
            _link(strings.docs),
            _link(strings.components),
            _link(strings.navigation),
            _page(strings.page),
          ],
        );
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Size',
              children: [
                for (final size in IdsSize.values)
                  ShowcaseRow(label: size.name, children: [path(size)]),
              ],
            ),
            ShowcaseSection(
              title: 'Collapse',
              description: context.strings.notes.breadcrumb.ellipsis,
              children: [
                for (final size in IdsSize.values)
                  ShowcaseRow(
                    label: size.name,
                    children: [path(size, maxItems: 3)],
                  ),
              ],
            ),
            ShowcaseSection(
              title: 'Content',
              children: [
                ShowcaseRow(
                  label: 'icon',
                  children: [
                    Breadcrumb(
                      semanticLabel: strings.label,
                      children: [
                        _link(
                          strings.home,
                          icon: const Icon(Icons.home_outlined),
                        ),
                        _page(strings.page),
                      ],
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'separator',
                  children: [
                    Breadcrumb(
                      semanticLabel: strings.label,
                      children: [
                        _link(strings.home),
                        const BreadcrumbSeparator(child: Text('/')),
                        _link(strings.docs),
                        const BreadcrumbSeparator(child: Text('/')),
                        _page(strings.page),
                      ],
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
      name: 'Collapse a long path',
      builder: (context) {
        final strings = context.strings.demo.breadcrumb;
        return Example(
          description: context.strings.examples.breadcrumb.collapseALongPath,
          child: Breadcrumb(
            semanticLabel: strings.label,
            maxItems: 3,
            children: [
              _link(strings.home),
              _link(strings.docs),
              _link(strings.components),
              _link(strings.navigation),
              _link(strings.forms),
              _page(strings.page),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Use your own separator',
      builder: (context) {
        final strings = context.strings.demo.breadcrumb;
        return Example(
          description: context.strings.examples.breadcrumb.useYourOwnSeparator,
          child: Breadcrumb(
            semanticLabel: strings.label,
            children: [
              _link(strings.home),
              const BreadcrumbSeparator(child: Text('/')),
              _link(strings.docs),
              const BreadcrumbSeparator(child: Text('/')),
              _page(strings.page),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Add an icon to a link',
      builder: (context) {
        final strings = context.strings.demo.breadcrumb;
        return Example(
          description: context.strings.examples.breadcrumb.addAnIconToALink,
          child: Breadcrumb(
            semanticLabel: strings.label,
            children: [
              _link(strings.home, icon: const Icon(Icons.home_outlined)),
              _link(strings.docs, icon: const Icon(Icons.menu_book_outlined)),
              _page(strings.page),
            ],
          ),
        );
      },
    ),
  ],
);

final breadcrumbChecks = WidgetbookComponent(
  name: 'Breadcrumb',
  useCases: [
    WidgetbookUseCase(
      name: 'The path runs from right to left in right-to-left text',
      builder: (context) {
        final strings = context.strings.demo.breadcrumb;
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Breadcrumb(
            semanticLabel: strings.label,
            children: [
              _link(strings.home),
              _link(strings.docs),
              _page(strings.page),
            ],
          ),
        );
      },
    ),
  ],
);
