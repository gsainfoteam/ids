import 'package:flutter/widgets.dart';

import '../../tokens/ids_color_roles.dart';
import 'interactive.dart';

abstract final class SurfaceLayer {
  static Color over(
    Color base,
    IdsColors colors,
    InteractiveState state, {
    bool selected = false,
  }) => Color.alphaBlend(
    colors.textNeutralStrong.withValues(
      alpha: switch ((selected, state)) {
        (true, _) ||
        (_, InteractiveState(active: true)) => IdsStateOpacity.press,
        (_, InteractiveState(hovered: true)) => IdsStateOpacity.hover,
        _ => 0,
      },
    ),
    base,
  );
}

abstract final class FocusRing {
  static const _width = 3.0;
  static const _alpha = 0.4;

  static BorderSide around(IdsColors colors, InteractiveState state) =>
      BorderSide(
        color: colors.borderPrimaryStrong.withValues(
          alpha: state.focusVisible ? _alpha : 0,
        ),
        width: state.focusVisible ? _width : 0,
        strokeAlign: BorderSide.strokeAlignOutside,
      );

  static Color edge(IdsColors colors, InteractiveState state) =>
      state.focusVisible ? colors.borderPrimaryStrong : colors.borderNeutral;
}

class PressableSurface extends StatelessWidget {
  const PressableSurface({
    super.key,
    required this.onPressed,
    this.disabled = false,
    this.selected,
    this.onInteractionChange,
    required this.builder,
  });

  final VoidCallback? onPressed;
  final bool disabled;
  final bool? selected;
  final ValueChanged<InteractiveState>? onInteractionChange;
  final Widget Function(BuildContext context, InteractiveState state) builder;

  static const _disabledOpacity = 0.5;

  @override
  Widget build(BuildContext context) {
    if (onPressed == null) {
      final surface = builder(context, const InteractiveState());
      return selected == null
          ? surface
          : Semantics(container: true, selected: selected, child: surface);
    }
    return Semantics(
      button: true,
      enabled: !disabled,
      selected: selected,
      container: true,
      child: MouseRegion(
        cursor: disabled
            ? SystemMouseCursors.forbidden
            : SystemMouseCursors.click,
        child: Opacity(
          opacity: disabled ? _disabledOpacity : 1,
          child: Interactive(
            onPressed: onPressed,
            disabled: disabled,
            onInteractionChange: onInteractionChange,
            builder: builder,
          ),
        ),
      ),
    );
  }
}
