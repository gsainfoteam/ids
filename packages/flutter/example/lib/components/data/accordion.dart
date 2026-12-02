import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../catalog/showcase.dart';
import '../../catalog/stand_ins.dart';
import '../../catalog/strings.dart';

Widget _single({
  String? initial,
  bool collapsible = true,
  AccordionVariant variant = AccordionVariant.outline,
  IdsSize size = IdsSize.standard,
  bool disabled = false,
  required List<AccordionItem<String>> children,
}) => Controlled<String?>(
  initial: initial,
  builder: (value, onChanged) => Accordion<String>(
    value: value,
    onChanged: onChanged,
    collapsible: collapsible,
    variant: variant,
    size: size,
    disabled: disabled,
    children: children,
  ),
);

Widget _multiple({
  List<String> initial = const [],
  AccordionVariant variant = AccordionVariant.outline,
  IdsSize size = IdsSize.standard,
  bool disabled = false,
  required List<AccordionItem<String>> children,
}) => Controlled<List<String>>(
  initial: initial,
  builder: (values, onChanged) => Accordion<String>.multiple(
    values: values,
    onChanged: onChanged,
    variant: variant,
    size: size,
    disabled: disabled,
    children: children,
  ),
);

AccordionItem<String> _item(
  String value,
  Widget trigger,
  Widget content, {
  bool disabled = false,
}) => AccordionItem(
  value: value,
  disabled: disabled,
  children: [
    AccordionTrigger(child: trigger),
    AccordionContent(child: content),
  ],
);

final accordionChecks = WidgetbookComponent(
  name: 'Accordion',
  useCases: [
    WidgetbookUseCase(
      name: 'Keyboard',
      builder: (context) => ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.dimension(448)),
        child: _single(
          children: [
            ..._faqs(context),
            _item(
              'closed',
              Text(context.strings.demo.accordion.comingSoon),
              Text(context.strings.demo.accordion.inactive),
              disabled: true,
            ),
          ],
        ),
      ),
    ),
  ],
);

List<AccordionItem<String>> _faqs(BuildContext context) => [
  for (final (index, faq) in context.strings.demo.accordion.faqs.indexed)
    _item('$index', Text(faq.question), Text(faq.answer)),
];

final accordion = WidgetbookComponent(
  name: 'Accordion',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) {
        final faqs = context.strings.demo.accordion.faqs;
        final items = [
          for (final (index, faq) in faqs.indexed)
            _item('$index', Text(faq.question), Text(faq.answer)),
        ];
        final keys = [for (final item in items) item.value];
        final multiple = context.knobs.boolean(label: 'multiple');
        final value = context.knobs.objectOrNull.segmented(
          label: 'value',
          options: keys,
          initialOption: keys.first,
        );
        final values = context.knobs.iterable
            .segmented(
              label: 'values',
              options: keys,
              initialOption: [keys.first],
            )
            .toList();
        final variant = context.knobs.object.segmented(
          label: 'variant',
          options: AccordionVariant.values,
          labelBuilder: (variant) => variant.name,
        );
        final size = context.knobs.object.segmented(
          label: 'size',
          options: IdsSize.values,
          labelBuilder: (size) => size.name,
        );
        final collapsible = context.knobs.boolean(
          label: 'collapsible',
          initialValue: true,
        );
        final disabled = context.knobs.boolean(label: 'disabled');
        return ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.dimension(448)),
          child: KeyedSubtree(
            key: ValueKey(multiple ? values.join(',') : value),
            child: multiple
                ? _multiple(
                    initial: values,
                    variant: variant,
                    size: size,
                    disabled: disabled,
                    children: items,
                  )
                : _single(
                    initial: value,
                    collapsible: collapsible,
                    variant: variant,
                    size: size,
                    disabled: disabled,
                    children: items,
                  ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) {
        final faqs = context.strings.demo.accordion.faqs;
        return ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.dimension(448)),
          child: _single(
            initial: 'shipping',
            children: [
              _item('shipping', Text(faqs[0].question), Text(faqs[0].answer)),
              _item('returns', Text(faqs[1].question), Text(faqs[1].answer)),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final strings = context.strings.demo.accordion;
        final ids = IdsProvider.of(context);
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Variant × Size',
              children: [
                ShowcaseMatrix(
                  rows: IdsSize.values,
                  columns: AccordionVariant.values,
                  builder: (size, variant) => SizedBox(
                    width: context.dimension(256),
                    child: _single(
                      initial: 'a',
                      variant: variant,
                      size: size,
                      children: [
                        _item(
                          'a',
                          Text(strings.openSection),
                          Text('${variant.name} · ${size.name}'),
                        ),
                        _item(
                          'b',
                          Text(strings.closedSection),
                          Text(strings.content),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            ShowcaseSection(
              title: 'States',
              children: [
                ShowcaseRow(
                  label: 'disabled item',
                  children: [
                    SizedBox(
                      width: context.dimension(288),
                      child: _single(
                        children: [
                          _item(
                            'open',
                            Text(strings.openable),
                            Text(strings.content),
                          ),
                          _item(
                            'locked',
                            Text(strings.locked),
                            Text(strings.cannotSee),
                            disabled: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'disabled root',
                  children: [
                    SizedBox(
                      width: context.dimension(288),
                      child: _multiple(
                        initial: const ['a'],
                        disabled: true,
                        children: [
                          _item(
                            'a',
                            Text(strings.allDisabled),
                            Text(strings.stuckOpen),
                          ),
                          _item(
                            'b',
                            Text(strings.second),
                            Text(strings.content),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'not collapsible',
                  children: [
                    SizedBox(
                      width: context.dimension(288),
                      child: _single(
                        initial: 'a',
                        collapsible: false,
                        children: [
                          _item(
                            'a',
                            Text(strings.alwaysOne),
                            Text(strings.staysOpen),
                          ),
                          _item(
                            'b',
                            Text(strings.second),
                            Text(strings.content),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Composition',
              description: context.strings.notes.accordion.composition,
              children: [
                ShowcaseRow(
                  label: 'rich trigger',
                  children: [
                    SizedBox(
                      width: context.dimension(288),
                      child: _single(
                        initial: 'profile',
                        children: [
                          _item(
                            'profile',
                            Row(
                              spacing: ids.dimension(8),
                              children: [
                                Icon(
                                  Icons.person_outline,
                                  size: ids.dimension(16),
                                ),
                                Flexible(child: Text(strings.profile)),
                                const StandInChip(
                                  size: IdsSize.tiny,
                                  child: Text('2'),
                                ),
                              ],
                            ),
                            Text(strings.profileBody),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'leading indicator',
                  children: [
                    SizedBox(
                      width: context.dimension(288),
                      child: _multiple(
                        initial: const ['src'],
                        variant: AccordionVariant.ghost,
                        children: [
                          for (final (value, title, body) in [
                            ('src', strings.src, strings.srcBody),
                            ('tests', strings.tests, strings.testsBody),
                          ])
                            AccordionItem(
                              value: value,
                              children: [
                                AccordionTrigger(
                                  indicatorPlacement:
                                      AccordionIndicatorPlacement.start,
                                  child: Text(title),
                                ),
                                AccordionContent(child: Text(body)),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'plus / minus',
                  children: [
                    SizedBox(
                      width: context.dimension(288),
                      child: _single(
                        initial: 'a',
                        variant: AccordionVariant.soft,
                        children: [
                          for (final (value, title) in [
                            ('a', strings.memberBenefits),
                            ('b', strings.pointRewards),
                          ])
                            AccordionItem(
                              value: value,
                              children: [
                                AccordionTrigger(
                                  indicatorBuilder: (context, open) =>
                                      Icon(open ? Icons.remove : Icons.add),
                                  child: Text(title),
                                ),
                                AccordionContent(
                                  child: Text(strings.indicatorBody),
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
      name: 'Open one section at a time',
      builder: (context) => Example(
        description: context.strings.examples.accordion.openOneSectionAtATime,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.dimension(448)),
          child: _single(children: _faqs(context)),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Keep one section open',
      builder: (context) => Example(
        description: context.strings.examples.accordion.keepOneSectionOpen,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.dimension(448)),
          child: _single(
            initial: '0',
            collapsible: false,
            children: _faqs(context),
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Open and close every section at once',
      builder: (context) {
        final strings = context.strings.demo.accordion;
        const keys = ['general', 'notifications', 'security'];
        final ids = IdsProvider.of(context);
        return Example(
          description:
              context.strings.examples.accordion.openAndCloseEverySectionAtOnce,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.dimension(448)),
            child: Controlled<List<String>>(
              initial: const ['general'],
              builder: (open, onChanged) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: context.dimension(16),
                children: [
                  Accordion<String>.multiple(
                    values: open,
                    onChanged: onChanged,
                    children: [
                      for (final (index, section) in strings.settings.indexed)
                        _item(
                          keys[index],
                          Text(section.title),
                          Text(section.body),
                        ),
                    ],
                  ),
                  Row(
                    spacing: context.dimension(8),
                    children: [
                      StandInButton(
                        variant: IdsVariant.outline,
                        size: IdsSize.tiny,
                        onPressed: () => onChanged(const []),
                        child: Text(strings.closeAll),
                      ),
                      StandInButton(
                        variant: IdsVariant.outline,
                        size: IdsSize.tiny,
                        onPressed: () => onChanged(keys),
                        child: Text(strings.openAll),
                      ),
                    ],
                  ),
                  Semantics(
                    label: strings.openSection,
                    child: Text(
                      jsonEncode(open),
                      style: ids.textStyle(
                        IdsTypography.bodyB3Regular,
                        color: ids.colors.textNeutralStrong,
                        mono: true,
                      ),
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
      name: 'Draw plus and minus instead of a chevron',
      builder: (context) {
        final strings = context.strings.demo.accordion;
        return Example(
          description: context
              .strings
              .examples
              .accordion
              .drawPlusAndMinusInsteadOfAChevron,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.dimension(448)),
            child: _single(
              initial: 'a',
              variant: AccordionVariant.soft,
              children: [
                for (final (value, title) in [
                  ('a', strings.memberBenefits),
                  ('b', strings.pointRewards),
                ])
                  AccordionItem(
                    value: value,
                    children: [
                      AccordionTrigger(
                        indicatorBuilder: (context, open) =>
                            Icon(open ? Icons.remove : Icons.add),
                        child: Text(title),
                      ),
                      AccordionContent(child: Text(strings.indicatorBody)),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Put the header in an h2',
      builder: (context) {
        final faq = context.strings.demo.accordion.faqs.first;
        return Example(
          description: context.strings.examples.accordion.putTheHeaderInAnH2,
          child: _single(
            children: [
              AccordionItem(
                value: 'shipping',
                children: [
                  AccordionTrigger(headingLevel: 2, child: Text(faq.question)),
                  AccordionContent(child: Text(faq.answer)),
                ],
              ),
            ],
          ),
        );
      },
    ),
  ],
);
