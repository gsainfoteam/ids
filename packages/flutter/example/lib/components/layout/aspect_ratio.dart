import 'package:flutter/widgets.dart' hide AspectRatio;
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../catalog/showcase.dart';
import '../../catalog/stand_ins.dart';
import '../../catalog/strings.dart';

const _ratios = [
  ('1:1', 1.0),
  ('4:3', 4 / 3),
  ('16:9', 16 / 9),
  ('21:9', 21 / 9),
  ('3:4', 3 / 4),
];

final aspectRatio = WidgetbookComponent(
  name: 'AspectRatio',
  useCases: [
    WidgetbookUseCase(
      name: 'Playground',
      builder: (context) => SizedBox(
        width: context.dimension(320),
        child: AspectRatio(
          ratio: context.knobs.double.slider(
            label: 'ratio',
            initialValue: 16 / 9,
            min: 0.25,
            max: 4,
          ),
          child: _Tile(context.strings.demo.aspectRatio.keepsItsRatio),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Usage',
      builder: (context) => SizedBox(
        width: context.dimension(320),
        child: const AspectRatio(ratio: 16 / 9, child: _Tile('16:9')),
      ),
    ),
    WidgetbookUseCase(
      name: 'Gallery',
      builder: (context) => Showcase(
        children: [
          ShowcaseSection(
            title: 'Ratio',
            description: context.strings.notes.aspectRatio.ratio,
            children: [
              ShowcaseRow(
                children: [
                  for (final (label, ratio) in _ratios)
                    SizedBox(
                      width: context.dimension(160),
                      child: AspectRatio(ratio: ratio, child: _Tile(label)),
                    ),
                ],
              ),
            ],
          ),
          ShowcaseSection(
            title: 'Media',
            description: context.strings.notes.aspectRatio.media,
            children: [
              ShowcaseRow(
                label: 'cover (default)',
                children: [
                  SizedBox(
                    width: context.dimension(160),
                    child: _Clipped(
                      child: AspectRatio(child: _picture(context)),
                    ),
                  ),
                ],
              ),
              ShowcaseRow(
                label: 'BoxFit.contain',
                children: [
                  SizedBox(
                    width: context.dimension(160),
                    child: _Clipped(
                      muted: true,
                      child: AspectRatio(
                        child: _picture(context, BoxFit.contain),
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
    WidgetbookUseCase(
      name: 'Keep the ratio while the width changes',
      builder: (context) => Example(
        description: context
            .strings
            .examples
            .aspectRatio
            .keepTheRatioWhileTheWidthChanges,
        child: const Align(
          alignment: AlignmentDirectional.topStart,
          child: _Resizable(),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Give an image a ratio',
      builder: (context) => Example(
        description: context.strings.examples.aspectRatio.giveAnImageARatio,
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(
            width: context.dimension(240),
            child: _Clipped(child: AspectRatio(child: _picture(context))),
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'Clip content taller than the frame',
      builder: (context) {
        final ids = IdsProvider.of(context);
        return Example(
          description: context
              .strings
              .examples
              .aspectRatio
              .clipContentTallerThanTheFrame,
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: SizedBox(
              width: ids.dimension(240),
              child: _Clipped(
                muted: true,
                child: AspectRatio(
                  child: OverflowBox(
                    alignment: Alignment.topCenter,
                    minHeight: ids.dimension(384),
                    maxHeight: ids.dimension(384),
                    child: Padding(
                      padding: EdgeInsets.all(ids.dimension(12)),
                      child: Align(
                        alignment: AlignmentDirectional.topStart,
                        child: Text(
                          context.strings.demo.aspectRatio.tallContent,
                          style: ids.textStyle(
                            IdsTypography.bodyB3Regular,
                            color: ids.colors.textNeutral,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  ],
);

Widget _picture(BuildContext context, [BoxFit? fit]) {
  final colors = IdsProvider.of(context).colors;
  final start = colors.bgPrimarySolid;
  final end = colors.bgSecondarySolid;
  final dot = colors.bgBase.withValues(alpha: 0.8);
  final image = PaintedImage(
    'aspect-ratio-${start.toARGB32()}-${end.toARGB32()}-${dot.toARGB32()}',
    const Size(600, 200),
    (canvas, size) {
      final frame = Offset.zero & size;
      canvas
        ..drawRect(
          frame,
          Paint()
            ..shader = LinearGradient(colors: [start, end]).createShader(frame),
        )
        ..drawCircle(const Offset(300, 100), 60, Paint()..color = dot);
    },
  );
  return Image(
    image: image,
    fit: fit,
    semanticLabel: context.strings.demo.aspectRatio.picture,
  );
}

class _Tile extends StatelessWidget {
  const _Tile(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: ids.colors.bgPrimarySoft,
        shape: ids.shape(),
      ),
      child: Center(
        child: Text(
          label,
          style: ids.textStyle(
            IdsTypography.bodyB3Medium,
            color: ids.colors.textOnPrimarySoft,
          ),
        ),
      ),
    );
  }
}

class _Clipped extends StatelessWidget {
  const _Clipped({this.muted = false, required this.child});

  final bool muted;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    return ClipPath(
      clipper: ShapeBorderClipper(shape: ids.shape()),
      child: muted
          ? ColoredBox(color: ids.colors.bgNeutralSoft, child: child)
          : child,
    );
  }
}

class _Resizable extends StatefulWidget {
  const _Resizable();

  @override
  State<_Resizable> createState() => _ResizableState();
}

class _ResizableState extends State<_Resizable> {
  var _compact = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: context.dimension(16),
    children: [
      StandInButton(
        variant: IdsVariant.outline,
        onPressed: () => setState(() => _compact = !_compact),
        child: Text(context.strings.demo.aspectRatio.changeWidth),
      ),
      SizedBox(
        width: context.dimension(_compact ? 160 : 320),
        child: const AspectRatio(ratio: 16 / 9, child: _Tile('16:9')),
      ),
    ],
  );
}
