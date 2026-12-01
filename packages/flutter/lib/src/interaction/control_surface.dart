import 'package:flutter/painting.dart';
import 'package:flutter/rendering.dart' show CustomPainter;

import '../../theme/ids_resolved_theme.dart';
import '../../tokens/ids_color_roles.dart';
import '../../tokens/ids_enums.dart';
import '../color/oklch.dart';
import '../color/palette_scales.dart';
import 'control_tokens.dart';
import 'interactive.dart';

const _black = Color(0xff000000);
const _white = Color(0xffffffff);
const _transparent = Color(0x00000000);
typedef ControlColors = ({
  Color fill,
  Color onFill,
  Color soft,
  Color onSoft,
  Color quiet,
  Color ring,
});

ControlColors controlColors(IdsColors colors, IdsColorScheme scheme) {
  return switch (scheme) {
    IdsColorScheme.primary => (
      fill: colors.bgPrimarySolid,
      onFill: colors.textOnPrimarySolid,
      soft: colors.bgPrimarySoft,
      onSoft: colors.textOnPrimarySoft,
      quiet: colors.textNeutralStrong,
      ring: colors.borderPrimaryStrong,
    ),
    IdsColorScheme.secondary => (
      fill: colors.bgSecondarySolid,
      onFill: colors.textOnSecondarySolid,
      soft: colors.bgSecondarySoft,
      onSoft: colors.textOnSecondarySoft,
      quiet: colors.textNeutralStrong,
      ring: colors.borderSecondaryStrong,
    ),
    IdsColorScheme.tertiary => (
      fill: colors.bgTertiarySolid,
      onFill: colors.textOnTertiarySolid,
      soft: colors.bgTertiarySoft,
      onSoft: colors.textOnTertiarySoft,
      quiet: colors.textNeutralStrong,
      ring: colors.borderTertiaryStrong,
    ),
    IdsColorScheme.danger => (
      fill: colors.bgDangerSolid,
      onFill: colors.textOnDangerSolid,
      soft: colors.bgDangerSoft,
      onSoft: colors.textOnDangerSoft,
      quiet: colors.textDanger,
      ring: colors.borderDangerStrong,
    ),
    IdsColorScheme.success => (
      fill: colors.bgSuccessSolid,
      onFill: colors.textOnSuccessSolid,
      soft: colors.bgSuccessSoft,
      onSoft: colors.textOnSuccessSoft,
      quiet: colors.textSuccess,
      ring: colors.borderSuccessStrong,
    ),
    IdsColorScheme.warning => (
      fill: colors.bgWarningSolid,
      onFill: colors.textOnWarningSolid,
      soft: colors.bgWarningSoft,
      onSoft: colors.textOnWarningSoft,
      quiet: colors.textWarning,
      ring: colors.borderWarningStrong,
    ),
    IdsColorScheme.info => (
      fill: colors.bgInfoSolid,
      onFill: colors.textOnInfoSolid,
      soft: colors.bgInfoSoft,
      onSoft: colors.textOnInfoSoft,
      quiet: colors.textInfo,
      ring: colors.borderInfoStrong,
    ),
    IdsColorScheme.neutral => (
      fill: colors.bgNeutralSolid,
      onFill: colors.textOnNeutralSolid,
      soft: colors.bgNeutralSoft,
      onSoft: colors.textOnNeutralSoft,
      quiet: colors.textNeutralStrong,
      ring: colors.borderPrimaryStrong,
    ),
  };
}

({Color foreground, ShapeDecoration decoration, Color focusColor})
controlSurface(
  IdsResolvedTheme theme,
  IdsVariant variant,
  IdsColorScheme scheme,
  InteractiveState state, {
  BorderRadiusGeometry? corners,
  double? radius,
  bool toggle = false,
  bool invalid = false,
}) {
  final colors = theme.colors;
  final roles = controlColors(colors, scheme);
  final status = switch (scheme) {
    IdsColorScheme.danger ||
    IdsColorScheme.success ||
    IdsColorScheme.warning ||
    IdsColorScheme.info => true,
    _ => false,
  };
  final active = state.active;
  final hovered = state.hovered && !active;
  Color drawLayer(Color base, StateLayer layer, {bool pressed = false}) {
    final opacity = active || pressed
        ? layer.opacities.last
        : hovered
        ? layer.opacities.first
        : 0.0;
    if (opacity == 0) return base;
    return base == _transparent
        ? layer.color.withValues(alpha: opacity)
        : withStateLayer(base, layer.color, opacity);
  }

  final outline = variant == IdsVariant.outline;
  final quietBase = outline && !toggle
      ? theme.componentColors.bgControlOutline
      : _transparent;
  final quietBackground = drawLayer(
    quietBase,
    status ? tintLayer(roles.fill) : contentLayer(roles.quiet),
    pressed:
        toggle && state.pressed && (outline || variant == IdsVariant.ghost),
  );

  final (background, foreground) = switch ((toggle, state.pressed, variant)) {
    (true, true, IdsVariant.transparent) => (
      _transparent,
      switch (scheme) {
        IdsColorScheme.primary => colors.textPrimary,
        IdsColorScheme.secondary => colors.textSecondary,
        IdsColorScheme.tertiary => colors.textTertiary,
        IdsColorScheme.neutral => colors.textNeutralStrong,
        _ => roles.quiet,
      },
    ),
    (true, false, IdsVariant.transparent) => (
      _transparent,
      colors.textNeutralStrong,
    ),
    (true, false, _) => (quietBackground, roles.quiet),
    (_, _, IdsVariant.solid) => (
      drawLayer(roles.fill, fillLayer),
      roles.onFill,
    ),
    (_, _, IdsVariant.soft) => (
      drawLayer(
        roles.soft,
        scheme == IdsColorScheme.neutral
            ? contentLayer(roles.onSoft)
            : tintLayer(roles.fill),
      ),
      roles.onSoft,
    ),
    (_, _, IdsVariant.outline || IdsVariant.ghost) => (
      quietBackground,
      roles.quiet,
    ),
    (_, _, IdsVariant.glossy) => (roles.fill, roles.onFill),
    (_, _, IdsVariant.transparent) => (_transparent, roles.quiet),
  };
  final glossy = variant == IdsVariant.glossy && (!toggle || state.pressed);
  final ring = invalid ? colors.borderDangerStrong : roles.ring;
  final border = invalid
      ? ring
      : switch (variant) {
          IdsVariant.outline =>
            toggle
                ? colors.borderNeutral
                : theme.componentColors.borderControlOutline,
          IdsVariant.glossy when glossy => glossyControlBorder(roles.fill),
          _ => null,
        };
  final buttonShadows = switch (variant) {
    IdsVariant.outline => controlShadowXs,
    IdsVariant.solid when !toggle || state.pressed => controlShadowXs,
    IdsVariant.glossy when glossy && (!active || toggle) => controlShadowSm,
    _ => const <BoxShadow>[],
  };

  return (
    foreground: foreground,
    decoration: ShapeDecoration(
      color: glossy ? null : background,
      gradient: glossy
          ? glossyControlGradient(
              roles.fill,
              !toggle && active,
              !toggle && hovered,
            )
          : null,
      shape: theme.shape(
        corners: corners,
        radius: radius,
        side: border == null
            ? BorderSide.none
            : BorderSide(color: state.focusVisible ? ring : border),
      ),
      shadows: buttonShadows,
    ),
    focusColor: ring.withValues(alpha: state.focusVisible ? .40 : 0),
  );
}

class ControlFocusRing extends CustomPainter {
  const ControlFocusRing(this.shape, this.color, {this.direction});

  final ShapeBorder shape;
  final Color color;
  final TextDirection? direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0 || size.isEmpty) return;
    final rect = Offset.zero & size;
    final edge = shape.getOuterPath(rect, textDirection: direction);
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(rect.inflate(4))
      ..addPath(edge, Offset.zero);
    canvas.save();
    canvas.clipPath(outside);
    canvas.drawPath(
      edge,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(ControlFocusRing old) =>
      old.shape != shape || old.color != color || old.direction != direction;
}

Color glossyControlBorder(Color fill) => mixOklab(fill, _black, .20);

LinearGradient glossyControlGradient(Color fill, bool active, bool hovered) {
  final tint = _white.withValues(alpha: hovered ? .30 : .20);
  final top = Color.alphaBlend(tint, fill);
  return LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: active
        ? [Color.alphaBlend(const Color(0x33000000), fill), fill, fill]
        : [Color.alphaBlend(const Color(0x59ffffff), top), top, fill],
    stops: active ? const [0, .07, 1] : const [0, .03, 1],
  );
}

class ControlShapeDecoration extends ShapeDecoration {
  ControlShapeDecoration(ShapeDecoration source)
    : super(
        color: source.color,
        gradient: source.gradient,
        image: source.image,
        shadows: source.shadows,
        shape: source.shape,
      );

  @override
  EdgeInsetsGeometry get padding => EdgeInsets.zero;

  @override
  ShapeDecoration? lerpFrom(Decoration? a, double t) {
    final decoration = a is ShapeDecoration
        ? _lerp(a, this, t)
        : super.lerpFrom(a, t);
    return decoration == null ? null : ControlShapeDecoration(decoration);
  }

  @override
  ShapeDecoration? lerpTo(Decoration? b, double t) {
    final decoration = b is ShapeDecoration
        ? _lerp(this, b, t)
        : super.lerpTo(b, t);
    return decoration == null ? null : ControlShapeDecoration(decoration);
  }

  static ShapeDecoration? _lerp(
    ShapeDecoration a,
    ShapeDecoration b,
    double t,
  ) {
    if (t == 0) return a;
    if (t == 1) return b;
    return ShapeDecoration.lerp(
      a.color != null && b.gradient != null ? _asGradient(a) : a,
      b.color != null && a.gradient != null ? _asGradient(b) : b,
      t,
    );
  }

  static ShapeDecoration _asGradient(ShapeDecoration source) => ShapeDecoration(
    gradient: LinearGradient(colors: [source.color!, source.color!]),
    image: source.image,
    shadows: source.shadows,
    shape: source.shape,
  );
}
