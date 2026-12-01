import 'package:flutter/widgets.dart';

import '../../interaction/interactive.dart';
import '../toggle/toggle.dart';

class IconToggle extends Toggle {
  const IconToggle({
    super.key,
    required Widget icon,
    super.pressed,
    super.defaultPressed,
    super.onPressedChange,
    super.onPressed,
    super.variant,
    super.size,
    super.colorScheme,
    super.value,
    super.disabled,
    super.focusableWhenDisabled,
    super.focusNode,
    super.autofocus,
    required String semanticLabel,
    super.onInteractionChange,
    super.style,
  }) : super(semanticLabel: semanticLabel, child: icon);

  const IconToggle.builder({
    super.key,
    required Widget Function(BuildContext, InteractiveState) icon,
    super.pressed,
    super.defaultPressed,
    super.onPressedChange,
    super.onPressed,
    super.variant,
    super.size,
    super.colorScheme,
    super.value,
    super.disabled,
    super.focusableWhenDisabled,
    super.focusNode,
    super.autofocus,
    required String semanticLabel,
    super.onInteractionChange,
    super.style,
  }) : super.builder(semanticLabel: semanticLabel, builder: icon);

  @override
  bool get square => true;
}
