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

final alert = WidgetbookComponent(
  name: 'Alert',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) {
        final strings = context.strings.demo.alert;
        final colorScheme = context.knobs.object.dropdown<IdsColorScheme>(
          label: 'colorScheme',
          initialOption: IdsColorScheme.info,
          options: IdsColorScheme.values,
          labelBuilder: (scheme) => scheme.name,
        );
        final variant = context.knobs.object.segmented<IdsVariant>(
          label: 'variant',
          initialOption: IdsVariant.soft,
          options: _variants,
          labelBuilder: (variant) => variant.name,
        );
        final dismissible = context.knobs.boolean(label: 'close');
        final actions = context.knobs.boolean(label: 'actions');
        return SizedBox(
          width: context.dimension(420),
          child: Alert(
            key: ValueKey((colorScheme, variant, dismissible, actions)),
            colorScheme: colorScheme,
            variant: variant,
            children: [
              AlertTitle(child: Text(strings.title)),
              AlertDescription(child: Text(strings.description)),
              if (actions)
                AlertActions(
                  children: [
                    Button(
                      size: IdsSize.tiny,
                      variant: IdsVariant.outline,
                      onPressed: () {},
                      child: Text(strings.undo),
                    ),
                  ],
                ),
              if (dismissible) const AlertClose(),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) {
        final strings = context.strings.demo.alert;
        return SizedBox(
          width: context.dimension(420),
          child: Alert(
            children: [
              AlertTitle(child: Text(strings.title)),
              AlertDescription(child: Text(strings.description)),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final strings = context.strings.demo.alert;
        Widget alert(
          IdsColorScheme scheme,
          IdsVariant variant, {
          bool close = false,
          bool actions = false,
        }) => SizedBox(
          width: context.dimension(260),
          child: Alert(
            colorScheme: scheme,
            variant: variant,
            children: [
              AlertTitle(child: Text(strings.title)),
              AlertDescription(child: Text(strings.description)),
              if (actions)
                AlertActions(
                  children: [
                    Button(
                      size: IdsSize.tiny,
                      variant: IdsVariant.outline,
                      onPressed: () {},
                      child: Text(strings.undo),
                    ),
                  ],
                ),
              if (close) const AlertClose(),
            ],
          ),
        );
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Variant × Color scheme',
              description: context.strings.notes.alert.variants,
              children: [
                ShowcaseMatrix(
                  rows: IdsColorScheme.values,
                  columns: _variants,
                  builder: alert,
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Parts',
              description: context.strings.notes.alert.icon,
              children: [
                ShowcaseRow(
                  label: 'close',
                  children: [
                    alert(IdsColorScheme.success, IdsVariant.soft, close: true),
                  ],
                ),
                ShowcaseRow(
                  label: 'actions',
                  children: [
                    alert(
                      IdsColorScheme.warning,
                      IdsVariant.outline,
                      actions: true,
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'icon',
                  children: [
                    SizedBox(
                      width: context.dimension(260),
                      child: Alert(
                        colorScheme: IdsColorScheme.neutral,
                        children: [
                          const AlertIcon(child: Icon(Icons.lightbulb_outline)),
                          AlertTitle(child: Text(strings.title)),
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
      name: 'Announce a status',
      builder: (context) {
        final strings = context.strings.demo.alert;
        return Example(
          description: context.strings.examples.alert.announceAStatus,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: context.dimension(12),
            children: [
              Alert(
                colorScheme: IdsColorScheme.success,
                children: [AlertTitle(child: Text(strings.title))],
              ),
              Alert(
                colorScheme: IdsColorScheme.warning,
                children: [
                  AlertTitle(child: Text(strings.warningTitle)),
                  AlertDescription(child: Text(strings.warningDescription)),
                ],
              ),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Let people dismiss it',
      builder: (context) => Example(
        description: context.strings.examples.alert.letPeopleDismissIt,
        child: const _Dismissible(),
      ),
    ),
    WidgetbookUseCase(
      name: 'Offer a next step',
      builder: (context) {
        final strings = context.strings.demo.alert;
        return Example(
          description: context.strings.examples.alert.offerANextStep,
          child: Alert(
            colorScheme: IdsColorScheme.warning,
            variant: IdsVariant.outline,
            children: [
              AlertTitle(child: Text(strings.warningTitle)),
              AlertDescription(child: Text(strings.warningDescription)),
              AlertActions(
                children: [
                  Button(
                    size: IdsSize.tiny,
                    onPressed: () {},
                    child: Text(strings.viewPlan),
                  ),
                  Button(
                    size: IdsSize.tiny,
                    variant: IdsVariant.ghost,
                    onPressed: () {},
                    child: Text(strings.dismiss),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  ],
);

final alertChecks = WidgetbookComponent(
  name: 'Alert',
  useCases: [
    WidgetbookUseCase(
      name: 'The icon and close button swap sides in right-to-left text',
      builder: (context) {
        final strings = context.strings.demo.alert;
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SizedBox(
            width: context.dimension(360),
            child: Alert(
              children: [
                AlertTitle(child: Text(strings.title)),
                AlertDescription(child: Text(strings.description)),
                const AlertClose(),
              ],
            ),
          ),
        );
      },
    ),
  ],
);

class _Dismissible extends StatefulWidget {
  const _Dismissible();

  @override
  State<_Dismissible> createState() => _DismissibleState();
}

class _DismissibleState extends State<_Dismissible> {
  var _open = true;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings.demo.alert;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.dimension(12),
      children: [
        Alert(
          open: _open,
          onOpenChange: (open) => setState(() => _open = open),
          children: [
            AlertTitle(child: Text(strings.title)),
            AlertDescription(child: Text(strings.description)),
            const AlertClose(),
          ],
        ),
        if (!_open)
          Button(
            variant: IdsVariant.outline,
            onPressed: () => setState(() => _open = true),
            child: Text(strings.reopen),
          ),
      ],
    );
  }
}
