import 'package:flutter/widgets.dart';

import '../group/group.dart';

import '../../interaction/button_control.dart';
import '../../interaction/interactive.dart';
import '../../../tokens/ids_enums.dart';

class Button extends StatelessWidget implements IdsGroupedControl {
  const Button({
    super.key,
    required Widget this.child,
    this.onPressed,
    this.leading,
    this.trailing,
    this.variant,
    this.size,
    this.colorScheme = IdsColorScheme.primary,
    this.disabled = false,
    this.busy = false,
    this.focusableWhenDisabled = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.selected,
    this.onInteractionChange,
  }) : builder = null;

  const Button.builder({
    super.key,
    required Widget Function(BuildContext, InteractiveState) this.builder,
    this.onPressed,
    this.leading,
    this.trailing,
    this.variant,
    this.size,
    this.colorScheme = IdsColorScheme.primary,
    this.disabled = false,
    this.busy = false,
    this.focusableWhenDisabled = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.selected,
    this.onInteractionChange,
  }) : child = null;

  final Widget? child;
  final Widget Function(BuildContext, InteractiveState)? builder;
  final VoidCallback? onPressed;
  final Widget? leading;
  final Widget? trailing;
  final IdsVariant? variant;
  final IdsSize? size;
  final IdsColorScheme colorScheme;
  final bool disabled;
  final bool busy;
  final bool focusableWhenDisabled;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;
  final bool? selected;
  final ValueChanged<InteractiveState>? onInteractionChange;

  @override
  Widget build(BuildContext context) => ButtonControl(
    builder: builder,
    onPressed: onPressed,
    leading: leading,
    trailing: trailing,
    variant: variant ?? Group.variantOf(context) ?? IdsVariant.solid,
    size: size ?? Group.sizeOf(context) ?? IdsSize.standard,
    colorScheme: colorScheme,
    disabled: disabled,
    busy: busy,
    focusableWhenDisabled: focusableWhenDisabled,
    focusNode: focusNode,
    autofocus: autofocus,
    semanticLabel: semanticLabel,
    selected: selected,
    onInteractionChange: onInteractionChange,
    child: child,
  );
}
