import 'package:flutter/material.dart' hide AspectRatio, Card;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../catalog/showcase.dart';
import '../../catalog/stand_ins.dart';
import '../../catalog/strings.dart';

final card = WidgetbookComponent(
  name: 'Card',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) => _NewProject(
        variant: context.knobs.object.segmented(
          label: 'variant',
          options: CardVariant.values,
          labelBuilder: (variant) => variant.name,
        ),
        size: context.knobs.object.segmented(
          label: 'size',
          options: IdsSize.values,
          labelBuilder: (size) => size.name,
        ),
        onPressed: context.knobs.boolean(label: 'onPressed') ? () {} : null,
        disabled: context.knobs.boolean(label: 'disabled'),
      ),
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) {
        final strings = context.strings.demo.card;
        return SizedBox(
          width: context.dimension(320),
          child: Card(
            children: [
              CardHeader(
                children: [
                  CardTitle(child: Text(strings.notificationsTitle)),
                  CardDescription(
                    child: Text(strings.notificationsDescription),
                  ),
                ],
              ),
              CardContent(child: Text(strings.notificationsUsage)),
            ],
          ),
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) {
        final strings = context.strings.demo.card;
        return Showcase(
          children: [
            ShowcaseSection(
              title: 'Variant × Size',
              children: [
                ShowcaseMatrix(
                  rows: IdsSize.values,
                  columns: CardVariant.values,
                  builder: (size, variant) => SizedBox(
                    width: context.dimension(224),
                    child: Card(
                      variant: variant,
                      size: size,
                      children: [
                        CardHeader(
                          children: [
                            CardTitle(child: Text(variant.name)),
                            CardDescription(child: Text('size ${size.name}')),
                            CardAction(
                              child: StandInIconButton(
                                icon: const Icon(Icons.more_horiz_outlined),
                                label: strings.more,
                                size: IdsSize.tiny,
                              ),
                            ),
                          ],
                        ),
                        CardContent(child: Text(strings.body)),
                        CardFooter(
                          children: [
                            StandInButton(
                              size: IdsSize.tiny,
                              onPressed: () {},
                              child: Text(strings.confirm),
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
              description: context.strings.notes.card.media,
              children: [
                const ShowcaseRow(
                  label: 'first',
                  children: [
                    _PhotoBook(),
                    _PhotoBook(variant: CardVariant.soft),
                  ],
                ),
                ShowcaseRow(
                  label: 'middle · last',
                  children: [
                    SizedBox(
                      width: context.dimension(256),
                      child: Card(
                        children: [
                          CardHeader(
                            children: [
                              CardTitle(child: Text(strings.walkTitle)),
                              CardDescription(child: Text(strings.walkPhotos)),
                            ],
                          ),
                          const _Photo(),
                          CardFooter(
                            children: [
                              StandInButton(
                                size: IdsSize.tiny,
                                variant: IdsVariant.ghost,
                                onPressed: () {},
                                icon: const Icon(
                                  Icons.favorite_border_outlined,
                                ),
                                child: Text(strings.like),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: context.dimension(256),
                      child: Card(
                        children: [
                          CardHeader(
                            children: [
                              CardTitle(child: Text(strings.lastPhoto)),
                            ],
                          ),
                          const _Photo(),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            ShowcaseSection(
              title: 'Sections',
              description: context.strings.notes.card.sections,
              children: [
                ShowcaseRow(
                  label: 'divider',
                  children: [
                    SizedBox(
                      width: context.dimension(288),
                      child: Card(
                        children: [
                          CardHeader(
                            divider: true,
                            children: [
                              CardTitle(
                                child: Text(strings.notificationsTitle),
                              ),
                              CardDescription(
                                child: Text(strings.notificationsDescription),
                              ),
                            ],
                          ),
                          CardContent(
                            child: Text(strings.notificationsChannels),
                          ),
                          CardFooter(
                            divider: true,
                            children: [
                              const Spacer(),
                              StandInButton(
                                size: IdsSize.tiny,
                                onPressed: () {},
                                child: Text(strings.save),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                ShowcaseRow(
                  label: 'stat',
                  children: [
                    SizedBox(
                      width: context.dimension(256),
                      child: Card(
                        children: [
                          CardHeader(
                            children: [
                              CardDescription(
                                child: Text(strings.monthlyRevenue),
                              ),
                              const CardTitle(
                                child: Text(
                                  '₩12,345,678',
                                  style: IdsTypography.headlineH4Bold,
                                ),
                              ),
                              const CardAction(
                                child: StandInChip(
                                  size: IdsSize.tiny,
                                  child: Text('+12.5%'),
                                ),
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
              title: 'Interactive',
              children: [
                ShowcaseRow(
                  label: 'onPressed',
                  children: [
                    _PhotoBook(onPressed: () {}),
                    _PhotoBook(onPressed: () {}, disabled: true),
                  ],
                ),
              ],
            ),
          ],
        );
      },
    ),
    WidgetbookUseCase(
      name: 'Put an action in the header',
      builder: (context) {
        final strings = context.strings.demo.card;
        return Example(
          description: context.strings.examples.card.putAnActionInTheHeader,
          child: _Start(
            child: SizedBox(
              width: context.dimension(320),
              child: Card(
                children: [
                  CardHeader(
                    children: [
                      CardTitle(child: Text(strings.inviteTitle)),
                      CardDescription(child: Text(strings.inviteDescription)),
                      CardAction(
                        child: StandInButton(
                          size: IdsSize.tiny,
                          variant: IdsVariant.outline,
                          onPressed: () {},
                          child: Text(strings.copyLink),
                        ),
                      ),
                    ],
                  ),
                  CardContent(
                    child: Row(
                      spacing: context.dimension(8),
                      children: [
                        const Avatar(name: 'Alice Kim', size: IdsSize.tiny),
                        Flexible(child: Text(strings.inviteMembers)),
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
      name: 'Show a photo edge to edge',
      builder: (context) => Example(
        description: context.strings.examples.card.showAPhotoEdgeToEdge,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: context.dimension(16),
          children: const [
            _PhotoBook(),
            _PhotoBook(variant: CardVariant.soft),
          ],
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Open the card from anywhere',
      builder: (context) => Example(
        description: context.strings.examples.card.openTheCardFromAnywhere,
        child: const _Start(child: _OpenFromAnywhere()),
      ),
    ),
    WidgetbookUseCase(
      name: 'Disable a pressable card',
      builder: (context) => Example(
        description: context.strings.examples.card.disableAPressableCard,
        child: _Start(child: _NewProject(onPressed: () {}, disabled: true)),
      ),
    ),
  ],
);

class _Start extends StatelessWidget {
  const _Start({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    heightFactor: 1,
    child: child,
  );
}

class _NewProject extends StatelessWidget {
  const _NewProject({
    this.variant = CardVariant.outline,
    this.size = IdsSize.standard,
    this.onPressed,
    this.disabled = false,
  });

  final CardVariant variant;
  final IdsSize size;
  final VoidCallback? onPressed;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings.demo.card;
    return SizedBox(
      width: context.dimension(320),
      child: Card(
        variant: variant,
        size: size,
        onPressed: onPressed,
        disabled: disabled,
        children: [
          CardHeader(
            children: [
              CardTitle(child: Text(strings.newProjectTitle)),
              CardDescription(child: Text(strings.newProjectDescription)),
            ],
          ),
          CardContent(child: Text(strings.newProjectContent)),
          CardFooter(
            children: [
              const Spacer(),
              StandInButton(
                variant: IdsVariant.ghost,
                onPressed: () {},
                child: Text(strings.cancel),
              ),
              StandInButton(onPressed: () {}, child: Text(strings.create)),
            ],
          ),
        ],
      ),
    );
  }
}

class _PhotoBook extends StatelessWidget {
  const _PhotoBook({
    this.variant = CardVariant.outline,
    this.onPressed,
    this.disabled = false,
  });

  final CardVariant variant;
  final VoidCallback? onPressed;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings.demo.card;
    return SizedBox(
      width: context.dimension(256),
      child: Card(
        variant: variant,
        onPressed: onPressed,
        disabled: disabled,
        children: [
          const _Photo(),
          CardHeader(
            children: [
              CardTitle(child: Text(strings.photoBookTitle)),
              const CardDescription(child: Text('₩24,000')),
            ],
          ),
          CardFooter(
            children: [
              Expanded(
                child: StandInButton(
                  onPressed: () {},
                  child: Text(strings.addToCart),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OpenFromAnywhere extends StatefulWidget {
  const _OpenFromAnywhere();

  @override
  State<_OpenFromAnywhere> createState() => _OpenFromAnywhereState();
}

class _OpenFromAnywhereState extends State<_OpenFromAnywhere> {
  var _liked = 0;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings.demo.card;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: context.dimension(12),
      children: [
        SizedBox(
          width: context.dimension(288),
          child: Card(
            onPressed: () {},
            children: [
              CardHeader(
                children: [
                  CardTitle(child: Text(strings.reviewTitle)),
                  CardDescription(child: Text(strings.reviewWhen)),
                ],
              ),
              CardFooter(
                children: [
                  StandInButton(
                    size: IdsSize.tiny,
                    variant: IdsVariant.outline,
                    onPressed: () => setState(() => _liked++),
                    icon: const Icon(Icons.favorite_border_outlined),
                    child: Text(strings.interested),
                  ),
                ],
              ),
            ],
          ),
        ),
        Semantics(label: strings.interestedCount, child: Text('$_liked')),
      ],
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo();

  @override
  Widget build(BuildContext context) => CardMedia(
    child: AspectRatio(
      ratio: 16 / 9,
      child: CustomPaint(painter: _Landscape(IdsProvider.of(context).colors)),
    ),
  );
}

class _Landscape extends CustomPainter {
  const _Landscape(this.colors);

  final IdsColors colors;

  static const _size = Size(640, 360);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _size.width, size.height / _size.height);
    final frame = Offset.zero & _size;
    canvas
      ..drawRect(
        frame,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colors.bgInfoSoft, colors.bgSurface],
          ).createShader(frame),
      )
      ..drawCircle(
        const Offset(500, 90),
        42,
        Paint()..color = colors.bgWarningSolid,
      )
      ..drawPath(
        Path()..addPolygon(const [
          Offset(0, 260),
          Offset(150, 150),
          Offset(260, 230),
          Offset(380, 120),
          Offset(520, 240),
          Offset(640, 170),
          Offset(640, 360),
          Offset(0, 360),
        ], true),
        Paint()..color = colors.bgSuccessSolid,
      )
      ..drawPath(
        Path()..addPolygon(const [
          Offset(0, 300),
          Offset(200, 220),
          Offset(360, 290),
          Offset(520, 230),
          Offset(640, 280),
          Offset(640, 360),
          Offset(0, 360),
        ], true),
        Paint()..color = colors.textSuccessStrong,
      );
  }

  @override
  bool shouldRepaint(_Landscape oldDelegate) => oldDelegate.colors != colors;
}
