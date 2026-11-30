import 'package:flutter/material.dart';
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart';

import 'catalog/addons.dart';
import 'components/data/accordion.dart';
import 'components/data/avatar.dart';
import 'components/data/avatar_group.dart';
import 'components/data/badge.dart';
import 'components/data/card.dart';
import 'components/data/empty.dart';
import 'components/data/item.dart';
import 'components/data/item_group.dart';
import 'components/data/table.dart';
import 'components/feedback/progress.dart';
import 'components/feedback/skeleton.dart';
import 'components/feedback/spinner.dart';
import 'components/form/field.dart';
import 'components/form/radio.dart';
import 'components/form/radio_group.dart';
import 'components/form/rating.dart';
import 'components/form/slider.dart';
import 'components/layout/aspect_ratio.dart';
import 'components/layout/divider.dart';
import 'components/layout/scroll_area.dart';
import 'components/typography/label.dart';
import 'components/utility/provider.dart';

final directories = <WidgetbookNode>[
  WidgetbookCategory(
    name: 'Components',
    isInitiallyExpanded: true,
    children: [
      WidgetbookFolder(
        name: 'Form',
        children: [field, radio, radioGroup, rating, slider],
      ),
      WidgetbookFolder(
        name: 'Data',
        children: [
          accordion,
          avatar,
          avatarGroup,
          badge,
          card,
          empty,
          item,
          itemGroup,
          table,
        ],
      ),
      WidgetbookFolder(
        name: 'Feedback',
        children: [progress, skeleton, spinner],
      ),
      WidgetbookFolder(
        name: 'Layout',
        children: [aspectRatio, divider, scrollArea],
      ),
      WidgetbookFolder(name: 'Typography', children: [label]),
      WidgetbookFolder(name: 'Utility', children: [provider]),
    ],
  ),
  WidgetbookCategory(
    name: 'Checks',
    isInitiallyExpanded: false,
    children: [
      WidgetbookFolder(
        name: 'Form',
        children: [fieldChecks, radioGroupChecks, sliderChecks],
      ),
      WidgetbookFolder(
        name: 'Data',
        children: [
          accordionChecks,
          avatarChecks,
          avatarGroupChecks,
          badgeChecks,
        ],
      ),
      WidgetbookFolder(
        name: 'Feedback',
        children: [progressChecks, skeletonChecks, spinnerChecks],
      ),
      WidgetbookFolder(name: 'Layout', children: [dividerChecks]),
      WidgetbookFolder(name: 'Typography', children: [labelChecks]),
      WidgetbookFolder(name: 'Utility', children: [providerChecks]),
    ],
  ),
];

void main() {
  runApp(const WidgetbookApp());
}

class WidgetbookApp extends StatelessWidget {
  const WidgetbookApp({super.key, this.initialRoute = '/'});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return Widgetbook.material(
      initialRoute: initialRoute,
      appBuilder: (context, child) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          fontFamily: IdsTypography.sansFontFamily,
          package: IdsTypography.sansFontPackage,
        ),
        home: child,
      ),
      addons: [
        IdsThemeAddon(),
        IdsLocaleAddon(),
        TextScaleAddon(min: 1, max: 3, divisions: 4),
      ],
      directories: directories,
    );
  }
}
