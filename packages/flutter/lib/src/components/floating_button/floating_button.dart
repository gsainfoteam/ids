import 'package:flutter/widgets.dart';

import '../../../theme/ids_provider.dart';
import '../../../tokens/ids_color_roles.dart';
import '../../../tokens/ids_enums.dart';
import '../../color/palette_scales.dart';
import '../../interaction/button_control.dart';
import '../../interaction/control_surface.dart';
import '../../interaction/control_tokens.dart';
import '../../interaction/interactive.dart';
import '../group/group.dart';
import '../spinner/spinner.dart';

enum FloatingPlacement { topLeft, topRight, bottomLeft, bottomRight }

class FloatingButton extends StatelessWidget {
  const FloatingButton({
    super.key,
    required Widget this.child,
    this.onPressed,
    this.leading,
    this.trailing,
    this.variant = IdsVariant.solid,
    this.size = IdsSize.standard,
    this.colorScheme = IdsColorScheme.primary,
    this.placement = FloatingPlacement.bottomRight,
    this.iconOnly,
    this.disabled = false,
    this.busy = false,
    this.focusableWhenDisabled = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.onInteractionChange,
  }) : builder = null,
       assert(variant != IdsVariant.ghost);

  const FloatingButton.builder({
    super.key,
    required Widget Function(BuildContext, InteractiveState) this.builder,
    this.onPressed,
    this.leading,
    this.trailing,
    this.variant = IdsVariant.solid,
    this.size = IdsSize.standard,
    this.colorScheme = IdsColorScheme.primary,
    this.placement = FloatingPlacement.bottomRight,
    this.iconOnly,
    this.disabled = false,
    this.busy = false,
    this.focusableWhenDisabled = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.onInteractionChange,
  }) : child = null,
       assert(variant != IdsVariant.ghost);

  final Widget? child;
  final Widget Function(BuildContext, InteractiveState)? builder;
  final VoidCallback? onPressed;
  final Widget? leading;
  final Widget? trailing;
  final IdsVariant variant;
  final IdsSize size;
  final IdsColorScheme colorScheme;
  final FloatingPlacement? placement;
  final bool? iconOnly;
  final bool disabled;
  final bool busy;
  final bool focusableWhenDisabled;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;
  final ValueChanged<InteractiveState>? onInteractionChange;

  @override
  Widget build(BuildContext context) {
    final square = iconOnly ?? (child is Icon || child is Spinner);
    final tiny = size == IdsSize.tiny;
    final height = tiny ? 44.0 : 56.0;
    final colors = IdsProvider.of(context).colors;
    final outline = variant == IdsVariant.outline;
    final outlineInk = outline
        ? controlColors(colors, colorScheme).quiet
        : null;
    final button = Group.reset(
      child: ButtonControl(
        builder: builder,
        onPressed: onPressed,
        leading: leading,
        trailing: trailing,
        variant: variant,
        size: size,
        colorScheme: colorScheme,
        disabled: disabled,
        busy: busy,
        focusableWhenDisabled: focusableWhenDisabled,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        onInteractionChange: onInteractionChange,
        dimensions: (
          height: height,
          padding: tiny ? 16 : 20,
          iconPadding: tiny ? 12 : 16,
          iconSize: tiny ? 20 : 24,
        ),
        radius: square ? height / 2 : null,
        pressScale: .95,
        style: (state, base) {
          final opacity = switch ((state.active, state.hovered)) {
            (true, _) => IdsStateOpacity.press,
            (_, true) => IdsStateOpacity.hover,
            _ => 0.0,
          };
          final shape = base.shape;
          return ShapeDecoration(
            color: outlineInk == null
                ? base.color
                : withStateLayer(colors.bgBase, outlineInk, opacity),
            gradient: base.gradient,
            shape: outline && !state.focusVisible && shape is OutlinedBorder
                ? shape.copyWith(side: BorderSide(color: colors.borderNeutral))
                : shape,
            shadows: state.hovered ? controlShadowXl : controlShadowLg,
          );
        },
        square: square,
        child: child,
      ),
    );

    final alignment = switch (placement) {
      FloatingPlacement.topLeft => AlignmentDirectional.topStart,
      FloatingPlacement.topRight => AlignmentDirectional.topEnd,
      FloatingPlacement.bottomLeft => AlignmentDirectional.bottomStart,
      FloatingPlacement.bottomRight => AlignmentDirectional.bottomEnd,
      null => null,
    };
    if (alignment == null) return button;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(IdsProvider.of(context).dimension(24)),
        child: Align(alignment: alignment, child: button),
      ),
    );
  }
}
