import 'package:flutter/material.dart' hide Checkbox, IconButton, TextField;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart';

import 'catalog/addons.dart';
import 'components/button_usecase.dart';
import 'components/data/avatar.dart';
import 'components/data/avatar_group.dart';
import 'components/data/badge.dart';
import 'components/data/card.dart';
import 'components/data/empty.dart';
import 'components/data/item.dart';
import 'components/data/item_group.dart';
import 'components/feedback/skeleton.dart';
import 'components/icon_button_usecase.dart';
import 'components/kbd_usecase.dart';
import 'components/text_field_usecase.dart';
import 'components/button_group_usecase.dart';
import 'components/checkbox_usecase.dart';
import 'components/checkbox_group_usecase.dart';
import 'components/floating_button_usecase.dart';
import 'components/toggle_usecase.dart';
import 'components/toggle_group_usecase.dart';
import 'components/icon_toggle_usecase.dart';
import 'components/tabs_usecase.dart';
import 'components/feedback/spinner.dart';
import 'components/form/field.dart';
import 'components/layout/aspect_ratio.dart';
import 'components/layout/divider.dart';
import 'components/typography/label.dart';
import 'components/utility/provider.dart';

final directories = <WidgetbookNode>[
  WidgetbookCategory(
    name: 'Components',
    isInitiallyExpanded: true,
    children: [
      WidgetbookFolder(
        name: 'Action',
        children: [
          WidgetbookComponent(name: 'Button', useCases: buttonUseCases),
          WidgetbookComponent(name: 'IconButton', useCases: iconButtonUseCases),
          WidgetbookComponent(name: 'IconButton', useCases: iconButtonUseCases),
          WidgetbookComponent(
            name: 'ButtonGroup',
            useCases: buttonGroupUseCases,
          ),
          WidgetbookComponent(
            name: 'FloatingButton',
            useCases: floatingButtonUseCases,
          ),
          WidgetbookComponent(name: 'Toggle', useCases: toggleUseCases),
          WidgetbookComponent(
            name: 'ToggleGroup',
            useCases: toggleGroupUseCases,
          ),
          WidgetbookComponent(name: 'IconToggle', useCases: iconToggleUseCases),
        ],
      ),
      WidgetbookFolder(name: 'Form', children: [field]),
      WidgetbookFolder(
        name: 'Data',
        children: [avatar, avatarGroup, badge, card, empty, item, itemGroup],
      ),
      WidgetbookFolder(name: 'Feedback', children: [skeleton, spinner]),
      WidgetbookFolder(name: 'Layout', children: [aspectRatio, divider]),
      WidgetbookFolder(name: 'Typography', children: [label]),
      WidgetbookFolder(
        name: 'Navigation',
        children: [WidgetbookComponent(name: 'Tabs', useCases: tabsUseCases)],
      ),
      WidgetbookFolder(
        name: 'Form',
        children: [
          field,
          WidgetbookComponent(name: 'TextField', useCases: textFieldUseCases),
          WidgetbookComponent(name: 'TextField', useCases: textFieldUseCases),
          WidgetbookComponent(name: 'Checkbox', useCases: checkboxUseCases),
          WidgetbookComponent(
            name: 'CheckboxGroup',
            useCases: checkboxGroupUseCases,
          ),
        ],
      ),
      WidgetbookFolder(name: 'Feedback', children: [spinner]),
      WidgetbookFolder(name: 'Layout', children: [divider]),
      WidgetbookFolder(
        name: 'Typography',
        children: [
          label,
          WidgetbookComponent(name: 'Kbd', useCases: kbdUseCases),
        ],
      ),
      WidgetbookFolder(name: 'Utility', children: [provider]),
    ],
  ),
  WidgetbookCategory(
    name: 'Checks',
    isInitiallyExpanded: false,
    children: [
      WidgetbookFolder(name: 'Form', children: [fieldChecks]),
      WidgetbookFolder(
        name: 'Data',
        children: [avatarChecks, avatarGroupChecks, badgeChecks],
      ),
      WidgetbookFolder(
        name: 'Feedback',
        children: [skeletonChecks, spinnerChecks],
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
