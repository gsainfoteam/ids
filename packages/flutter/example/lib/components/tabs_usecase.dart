import 'package:flutter/material.dart' hide TextField;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart';

import '../catalog/showcase.dart';
import '../catalog/strings.dart';
import 'themed.dart';

final tabsUseCases = [
  WidgetbookUseCase(
    name: 'Playground',
    builder: (context) {
      final variant = context.knobs.object.dropdown(
        label: 'variant',
        options: TabsVariant.values,
      );
      final orientation = context.knobs.object.dropdown(
        label: 'Orientation',
        options: Axis.values,
      );
      final direction = context.knobs.object.dropdown(
        label: 'Direction',
        options: const [TextDirection.ltr, TextDirection.rtl],
      );
      final size = context.knobs.object.dropdown(
        label: 'Size',
        options: IdsSize.values,
      );
      final mode = context.knobs.object.dropdown(
        label: 'Activation mode',
        options: TabsActivationMode.values,
      );
      final scheme = context.knobs.object.dropdown(
        label: 'Color scheme',
        options: const [
          IdsColorScheme.primary,
          IdsColorScheme.secondary,
          IdsColorScheme.tertiary,
        ],
      );
      final loop = context.knobs.boolean(label: 'Loop', initialValue: true);
      return themed(
        context,
        Directionality(
          textDirection: direction,
          child: Center(
            child: Tabs(
              defaultValue: 'overview',
              variant: variant,
              orientation: orientation,
              size: size,
              activationMode: mode,
              colorScheme: scheme,
              loop: loop,
              children: _playgroundParts(context),
            ),
          ),
        ),
        width: 400,
      );
    },
  ),
  WidgetbookUseCase(
    name: 'Usage',
    builder: (context) => themed(
      context,
      Tabs<String>(
        defaultValue: 'overview',
        children: [
          TabsList(
            semanticLabel: context.strings.demo.tabsSample.productInformation,
            children: [
              TabsTrigger(
                value: 'overview',
                child: Text(context.strings.demo.tabsSample.overview),
              ),
              TabsTrigger(
                value: 'reviews',
                child: Text(context.strings.demo.tabsSample.reviews),
              ),
            ],
          ),
          TabsContent(
            value: 'overview',
            child: Text(context.strings.demo.tabsSample.overviewDetails),
          ),
          TabsContent(
            value: 'reviews',
            child: Text(context.strings.demo.tabsSample.reviewDetails),
          ),
        ],
      ),
    ),
  ),
  WidgetbookUseCase(
    name: 'Gallery',
    builder: (context) => Showcase(
      children: [
        ShowcaseSection(
          title: 'Variant × Size',
          children: [
            ShowcaseMatrix(
              rows: TabsVariant.values,
              columns: IdsSize.values,
              builder: (variant, size) => SizedBox(
                width: context.dimension(380),
                child: Tabs(
                  defaultValue: 'overview',
                  size: size,
                  variant: variant,
                  children: _productParts(context),
                ),
              ),
            ),
          ],
        ),
        ShowcaseSection(
          title: 'Vertical',
          children: [
            for (final variant in TabsVariant.values)
              ShowcaseRow(
                label: variant.name,
                children: [
                  SizedBox(
                    width: context.dimension(340),
                    child: _settings(
                      context,
                      orientation: Axis.vertical,
                      variant: variant,
                    ),
                  ),
                ],
              ),
          ],
        ),
        ShowcaseSection(
          title: 'States',
          children: [
            ShowcaseRow(
              label: 'disabled trigger',
              children: [
                SizedBox(
                  width: context.dimension(300),
                  child: _settings(context, disableAlerts: true),
                ),
              ],
            ),
            ShowcaseRow(
              label: 'icons',
              children: [
                SizedBox(
                  width: context.dimension(300),
                  child: _settings(
                    context,
                    variant: TabsVariant.pill,
                    icons: true,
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
    name: 'Keyboard',
    builder: (context) => themed(
      context,
      Center(
        child: Tabs(
          defaultValue: 'overview',
          children: [
            TabsList(
              semanticLabel: context.strings.demo.tabsSample.productInformation,
              children: [
                TabsTrigger(
                  value: 'overview',
                  child: Text(context.strings.demo.tabsSample.overview),
                ),
                TabsTrigger(
                  value: 'specs',
                  disabled: true,
                  child: Text(context.strings.demo.tabsSample.specifications),
                ),
                TabsTrigger(
                  value: 'reviews',
                  child: Text(context.strings.demo.tabsSample.reviews),
                ),
                TabsTrigger(value: 'qna', child: Text('Q&A')),
              ],
            ),
            TabsContent(
              value: 'overview',
              child: Text(
                context
                    .strings
                    .demo
                    .tabsSample
                    .alightweightwirelesskeyboardwith,
              ),
            ),
            TabsContent(
              value: 'specs',
              child: Text(context.strings.demo.tabsSample.weight450G),
            ),
            TabsContent(
              value: 'reviews',
              child: Text(context.strings.demo.tabsSample.reviewCount),
            ),
            TabsContent(
              value: 'qna',
              child: Text(
                context.strings.demo.tabsSample.all12QuestionsHaveBeenAnswered,
              ),
            ),
          ],
        ),
      ),
      width: 570,
    ),
  ),
  WidgetbookUseCase(
    name: 'Manual activation',
    builder: (context) => themed(
      context,
      Center(
        child: Tabs(
          defaultValue: 'inbox',
          activationMode: TabsActivationMode.manual,
          children: [
            TabsList(
              semanticLabel: context.strings.demo.tabsSample.mailbox,
              children: [
                TabsTrigger(
                  value: 'inbox',
                  child: Text(context.strings.demo.tabsSample.inbox),
                ),
                TabsTrigger(
                  value: 'sent',
                  child: Text(context.strings.demo.tabsSample.sent),
                ),
                TabsTrigger(
                  value: 'spam',
                  child: Text(context.strings.demo.tabsSample.spam),
                ),
                TabsTrigger(
                  value: 'archive',
                  child: Text(context.strings.demo.tabsSample.archiveFolder),
                ),
              ],
            ),
            TabsContent(
              value: 'inbox',
              child: Text(context.strings.demo.tabsSample.newMailCount),
            ),
            TabsContent(
              value: 'sent',
              child: Text(context.strings.demo.tabsSample.sentMailCount),
            ),
            TabsContent(
              value: 'spam',
              child: Text(context.strings.demo.tabsSample.noSpam),
            ),
            TabsContent(
              value: 'archive',
              child: Text(context.strings.demo.tabsSample.archivedMail),
            ),
          ],
        ),
      ),
      width: 500,
    ),
  ),
  WidgetbookUseCase(
    name: 'Vertical',
    builder: (context) => themed(
      context,
      Center(
        child: Tabs(
          defaultValue: 'profile',
          orientation: Axis.vertical,
          variant: TabsVariant.pill,
          children: [
            TabsList(
              semanticLabel: context.strings.demo.tabsSample.settings,
              children: [
                TabsTrigger(
                  value: 'profile',
                  child: Text(context.strings.demo.tabsSample.profile),
                ),
                TabsTrigger(
                  value: 'alerts',
                  child: Text(context.strings.demo.tabsSample.notifications),
                ),
                TabsTrigger(
                  value: 'account',
                  child: Text(context.strings.demo.tabsSample.account),
                ),
              ],
            ),
            TabsContent(
              value: 'profile',
              child: Text(
                context.strings.demo.tabsSample.changeYourNameAndPhoto,
              ),
            ),
            TabsContent(
              value: 'alerts',
              child: Text(
                context
                    .strings
                    .demo
                    .tabsSample
                    .chooseWhereToReceiveNotifications,
              ),
            ),
            TabsContent(
              value: 'account',
              child: Text(
                context
                    .strings
                    .demo
                    .tabsSample
                    .changeYourPasswordOrCloseYourAccount,
              ),
            ),
          ],
        ),
      ),
    ),
  ),
  WidgetbookUseCase(
    name: 'Right to left',
    builder: (context) => themed(
      context,
      Center(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Tabs(
            defaultValue: 'one',
            children: [
              TabsList(
                semanticLabel: context.strings.demo.tabsSample.step,
                children: [
                  TabsTrigger(
                    value: 'one',
                    child: Text(context.strings.demo.tabsSample.one),
                  ),
                  TabsTrigger(
                    value: 'two',
                    child: Text(context.strings.demo.tabsSample.two),
                  ),
                  TabsTrigger(
                    value: 'three',
                    child: Text(context.strings.demo.tabsSample.three),
                  ),
                ],
              ),
              TabsContent(
                value: 'one',
                child: Text(context.strings.demo.tabsSample.first),
              ),
              TabsContent(
                value: 'two',
                child: Text(context.strings.demo.tabsSample.second),
              ),
              TabsContent(
                value: 'three',
                child: Text(context.strings.demo.tabsSample.third),
              ),
            ],
          ),
        ),
      ),
    ),
  ),
  WidgetbookUseCase(
    name: 'Controlled',
    builder: (context) =>
        themed(context, const Center(child: _ControlledTabs()), width: 380),
  ),
  WidgetbookUseCase(
    name: 'Typed parts',
    builder: (context) => themed(context, const Center(child: _TypedTabs())),
  ),
  WidgetbookUseCase(
    name: 'Keep panel mounted',
    builder: (context) => themed(
      context,
      Align(
        alignment: Alignment.topCenter,
        child: Tabs(
          defaultValue: 'write',
          variant: TabsVariant.enclosed,
          children: [
            TabsList(
              semanticLabel: context.strings.demo.tabsSample.comment,
              children: [
                TabsTrigger(
                  value: 'write',
                  child: Text(context.strings.demo.tabsSample.write),
                ),
                TabsTrigger(
                  value: 'preview',
                  child: Text(context.strings.demo.tabsSample.preview),
                ),
              ],
            ),
            TabsContent(
              value: 'write',
              forceMount: true,
              child: Padding(
                padding: EdgeInsets.all(4),
                child: TextField(
                  semanticLabel: context.strings.demo.tabsSample.comment,
                  placeholder: context.strings.demo.tabsSample.leaveAComment,
                ),
              ),
            ),
            TabsContent(
              value: 'preview',
              forceMount: true,
              skipTraversal: true,
              child: Text(
                context.strings.demo.tabsSample.thisTextAppearsInThePreview,
              ),
            ),
          ],
        ),
      ),
      width: 480,
    ),
  ),
];

class _ControlledTabs extends StatefulWidget {
  const _ControlledTabs();

  @override
  State<_ControlledTabs> createState() => _ControlledTabsState();
}

class _ControlledTabsState extends State<_ControlledTabs> {
  String _tab = 'profile';

  void _select(String tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      Tabs(
        value: _tab,
        onValueChange: _select,
        variant: TabsVariant.pill,
        children: [
          TabsList(
            semanticLabel: context.strings.demo.tabsSample.settings,
            children: [
              TabsTrigger(
                value: 'profile',
                child: Text(context.strings.demo.tabsSample.profile),
              ),
              TabsTrigger(
                value: 'alerts',
                child: Text(context.strings.demo.tabsSample.notifications),
              ),
            ],
          ),
          TabsContent(
            value: 'profile',
            child: Text(context.strings.demo.tabsSample.nameAndPhoto),
          ),
          TabsContent(
            value: 'alerts',
            child: Text(
              context.strings.demo.tabsSample.whereToReceiveNotifications,
            ),
          ),
        ],
      ),
      Button(
        variant: IdsVariant.outline,
        onPressed: () => _select('alerts'),
        child: Text(context.strings.demo.tabsSample.goToNotificationSettings),
      ),
      Semantics(
        label: context.strings.demo.tabsSample.tabValue,
        child: Text(_tab),
      ),
    ],
  );
}

enum _Section { docs, api }

class _TypedTabs extends StatefulWidget {
  const _TypedTabs();

  @override
  State<_TypedTabs> createState() => _TypedTabsState();
}

class _TypedTabsState extends State<_TypedTabs> {
  _Section _section = _Section.docs;

  @override
  Widget build(BuildContext context) => Tabs<_Section>(
    value: _section,
    onValueChange: (section) => setState(() => _section = section),
    variant: TabsVariant.pill,
    children: [
      TabsList(
        semanticLabel: context.strings.demo.tabsSample.docs,
        children: [
          TabsTrigger<_Section>(
            value: _Section.docs,
            child: Text(context.strings.demo.tabsSample.docs),
          ),
          TabsTrigger<_Section>(
            value: _Section.api,
            style: (state, base) => state.selected
                ? ShapeDecoration(
                    color: IdsProvider.of(context).colors.bgInfoSoft,
                    shape: base.shape,
                    shadows: base.shadows,
                  )
                : base,
            child: const Text('API'),
          ),
        ],
      ),
      TabsContent<_Section>(
        value: _Section.docs,
        child: Text(context.strings.demo.tabsSample.gettingStartedAndGuides),
      ),
      TabsContent<_Section>(
        value: _Section.api,
        child: Text(context.strings.demo.tabsSample.propertiesOfAllComponents),
      ),
    ],
  );
}

Widget _productList(BuildContext context) => TabsList(
  semanticLabel: context.strings.demo.tabsSample.productInformation,
  children: [
    TabsTrigger(
      value: 'overview',
      child: Text(context.strings.demo.tabsSample.overview),
    ),
    TabsTrigger(
      value: 'reviews',
      child: Text(context.strings.demo.tabsSample.reviews),
    ),
    TabsTrigger(value: 'qna', child: Text('Q&A')),
  ],
);

List<Widget> _productParts(BuildContext context) => [
  _productList(context),
  TabsContent(
    value: 'overview',
    child: Text(context.strings.demo.tabsSample.overviewDetails),
  ),
  TabsContent(
    value: 'reviews',
    child: Text(context.strings.demo.tabsSample.reviewDetails),
  ),
  TabsContent(
    value: 'qna',
    child: Text(context.strings.demo.tabsSample.questionsAndAnswers),
  ),
];

List<Widget> _playgroundParts(BuildContext context) => [
  _productList(context),
  TabsContent(
    value: 'overview',
    child: Text(
      context.strings.demo.tabsSample.alightweightwirelesskeyboardwith,
    ),
  ),
  TabsContent(
    value: 'reviews',
    child: Text(context.strings.demo.tabsSample.reviewCount),
  ),
  TabsContent(
    value: 'qna',
    child: Text(context.strings.demo.tabsSample.all12QuestionsHaveBeenAnswered),
  ),
];

Widget _settings(
  BuildContext context, {
  Axis orientation = Axis.horizontal,
  TabsVariant variant = TabsVariant.underline,
  bool disableAlerts = false,
  bool icons = false,
}) => Tabs(
  defaultValue: 'profile',
  orientation: orientation,
  variant: variant,
  children: [
    TabsList(
      semanticLabel: context.strings.demo.tabsSample.settings,
      children: [
        for (final trigger in <Widget>[
          TabsTrigger(
            value: 'profile',
            leading: icons ? const Icon(Icons.person) : null,
            child: Text(context.strings.demo.tabsSample.profile),
          ),
          TabsTrigger(
            value: 'alerts',
            disabled: disableAlerts,
            leading: icons ? const Icon(Icons.notifications) : null,
            child: Text(context.strings.demo.tabsSample.notifications),
          ),
          TabsTrigger(
            value: 'account',
            leading: icons ? const Icon(Icons.settings) : null,
            child: Text(context.strings.demo.tabsSample.account),
          ),
        ])
          if (orientation == Axis.horizontal)
            Flexible(child: trigger)
          else
            trigger,
      ],
    ),
    TabsContent(
      value: 'profile',
      child: Text(context.strings.demo.tabsSample.nameAndPhoto),
    ),
    TabsContent(
      value: 'alerts',
      child: Text(context.strings.demo.tabsSample.whereToReceiveNotifications),
    ),
    TabsContent(
      value: 'account',
      child: Text(context.strings.demo.tabsSample.passwordAndAccountClosure),
    ),
  ],
);
