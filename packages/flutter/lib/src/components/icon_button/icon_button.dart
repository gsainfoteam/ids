import 'package:flutter/widgets.dart';

import '../../../tokens/ids_enums.dart';
import '../../interaction/button_control.dart';
import '../../interaction/interactive.dart';

class IconButton extends StatelessWidget {
  const IconButton({
    super.key,
    required Widget icon,
    this.onPressed,
    this.variant = IdsVariant.ghost,
    this.size = IdsSize.standard,
    this.colorScheme = IdsColorScheme.primary,
    this.disabled = false,
    this.busy = false,
    this.focusableWhenDisabled = false,
    this.focusNode,
    this.autofocus = false,
    required this.semanticLabel,
    this.onInteractionChange,
  }) : _icon = icon,
       _builder = null;

  const IconButton.builder({
    super.key,
    required Widget Function(BuildContext, InteractiveState) icon,
    this.onPressed,
    this.variant = IdsVariant.ghost,
    this.size = IdsSize.standard,
    this.colorScheme = IdsColorScheme.primary,
    this.disabled = false,
    this.busy = false,
    this.focusableWhenDisabled = false,
    this.focusNode,
    this.autofocus = false,
    required this.semanticLabel,
    this.onInteractionChange,
  }) : _icon = null,
       _builder = icon;

  final Widget? _icon;
  final Widget Function(BuildContext, InteractiveState)? _builder;
  final VoidCallback? onPressed;
  final IdsVariant variant;
  final IdsSize size;
  final IdsColorScheme colorScheme;
  final bool disabled;
  final bool busy;
  final bool focusableWhenDisabled;
  final FocusNode? focusNode;
  final bool autofocus;
  final String semanticLabel;
  final ValueChanged<InteractiveState>? onInteractionChange;

  @override
  Widget build(BuildContext context) => ButtonControl(
    builder: _builder,
    square: true,
    onPressed: onPressed,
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
    child: _icon,
  );
}
