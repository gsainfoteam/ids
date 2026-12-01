import 'package:flutter/material.dart' hide Checkbox, IconButton, TextField;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart';

import 'catalog/addons.dart';
import 'components/button_usecase.dart';
import 'components/data/avatar.dart';
import 'components/data/avatar_group.dart';
import 'components/data/badge.dart';
import 'components/data/chip.dart';
import 'components/data/card.dart';
import 'components/data/empty.dart';
import 'components/data/item.dart';
import 'components/data/item_group.dart';
import 'components/data/marquee.dart';
import 'components/feedback/alert.dart';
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
import 'components/form/number_field.dart';
import 'components/form/password_field.dart';
import 'components/form/switch.dart';
import 'components/form/text_area.dart';
import 'components/layout/aspect_ratio.dart';
import 'components/navigation/pagination.dart';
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
          WidgetbookComponent(
            name: 'ButtonGroup',
            useCases: buttonGroupUseCases,
          ),
          WidgetbookComponent(
            name: 'FloatingButton',
            useCases: floatingButtonUseCases,
          ),
          WidgetbookComponent(name: 'IconButton', useCases: iconButtonUseCases),
          WidgetbookComponent(name: 'IconToggle', useCases: iconToggleUseCases),
          WidgetbookComponent(name: 'Toggle', useCases: toggleUseCases),
          WidgetbookComponent(
            name: 'ToggleGroup',
            useCases: toggleGroupUseCases,
          ),
        ],
      ),
      WidgetbookFolder(
        name: 'Form',
        children: [
          WidgetbookComponent(name: 'Checkbox', useCases: checkboxUseCases),
          WidgetbookComponent(
            name: 'CheckboxGroup',
            useCases: checkboxGroupUseCases,
          ),
          field,
          numberField,
          passwordField,
          switchControl,
          textArea,
          WidgetbookComponent(name: 'TextField', useCases: textFieldUseCases),
        ],
      ),
      WidgetbookFolder(
        name: 'Data',
        children: [
          avatar,
          avatarGroup,
          badge,
          card,
          chip,
          empty,
          item,
          itemGroup,
          marquee,
        ],
      ),
      WidgetbookFolder(name: 'Feedback', children: [alert, skeleton, spinner]),
      WidgetbookFolder(name: 'Layout', children: [aspectRatio, divider]),
      WidgetbookFolder(
        name: 'Navigation',
        children: [
          pagination,
          WidgetbookComponent(name: 'Tabs', useCases: tabsUseCases),
        ],
      ),
      WidgetbookFolder(
        name: 'Typography',
        children: [
          WidgetbookComponent(name: 'Kbd', useCases: kbdUseCases),
          label,
        ],
      ),
      WidgetbookFolder(name: 'Utility', children: [provider]),
    ],
  ),
  WidgetbookCategory(
    name: 'Checks',
    isInitiallyExpanded: false,
    children: [
      WidgetbookFolder(
        name: 'Form',
        children: [
          fieldChecks,
          switchChecks,
          textAreaChecks,
          passwordFieldChecks,
        ],
      ),
      WidgetbookFolder(
        name: 'Data',
        children: [
          avatarChecks,
          avatarGroupChecks,
          badgeChecks,
          chipChecks,
          marqueeChecks,
        ],
      ),
      WidgetbookFolder(
        name: 'Feedback',
        children: [alertChecks, skeletonChecks, spinnerChecks],
      ),
      WidgetbookFolder(name: 'Layout', children: [dividerChecks]),
      WidgetbookFolder(name: 'Navigation', children: [paginationChecks]),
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
