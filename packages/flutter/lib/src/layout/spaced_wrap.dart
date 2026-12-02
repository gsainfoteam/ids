import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

class SpacedWrap extends Wrap {
  const SpacedWrap({
    super.key,
    super.direction,
    super.alignment,
    super.spacing,
    super.runAlignment,
    super.runSpacing,
    super.crossAxisAlignment,
    super.textDirection,
    super.verticalDirection,
    super.clipBehavior,
    super.children,
  });

  @override
  RenderWrap createRenderObject(BuildContext context) => _RenderSpacedWrap(
    direction: direction,
    alignment: alignment,
    spacing: spacing,
    runAlignment: runAlignment,
    runSpacing: runSpacing,
    crossAxisAlignment: crossAxisAlignment,
    textDirection: textDirection ?? Directionality.maybeOf(context),
    verticalDirection: verticalDirection,
    clipBehavior: clipBehavior,
  );
}

class _RenderSpacedWrap extends RenderWrap {
  _RenderSpacedWrap({
    super.direction,
    super.alignment,
    super.spacing,
    super.runAlignment,
    super.runSpacing,
    super.crossAxisAlignment,
    super.textDirection,
    super.verticalDirection,
    super.clipBehavior,
  });

  double _gapsAlong(Axis axis) =>
      direction == axis && childCount > 1 ? spacing * (childCount - 1) : 0;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      super.computeMaxIntrinsicWidth(height) + _gapsAlong(Axis.horizontal);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(width) + _gapsAlong(Axis.vertical);
}
