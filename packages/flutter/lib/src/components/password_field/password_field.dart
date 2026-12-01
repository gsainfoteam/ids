import 'package:flutter/material.dart' hide IconButton, TextField;
import 'package:flutter/services.dart';

import '../../../theme/ids_provider.dart';
import '../../../tokens/ids_enums.dart';
import '../field/field.dart';
import '../group/group.dart';
import '../icon_toggle/icon_toggle.dart';
import '../text_field/text_field.dart';

typedef PasswordFieldState = ({bool visible, bool capsLock, bool disabled});

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    this.controller,
    this.defaultValue,
    this.focusNode,
    this.onValueChange,
    this.onSubmitted,
    this.onSaved,
    this.validator,
    this.placeholder,
    this.semanticLabel,
    this.visible,
    this.defaultVisible = false,
    this.onVisibleChange,
    this.capsLockLabel,
    this.toggleIcon,
    this.size,
    this.variant = IdsVariant.outline,
    this.disabled = false,
    this.invalid = false,
    this.required = false,
    this.readOnly = false,
    this.clearable = false,
    this.autofocus = false,
    this.textInputAction,
    this.autofillHints = const [AutofillHints.password],
  }) : assert(controller == null || defaultValue == null),
       assert(visible == null || defaultVisible == false);

  final TextEditingController? controller;
  final String? defaultValue;
  final FocusNode? focusNode;
  final ValueChanged<String>? onValueChange;
  final ValueChanged<String>? onSubmitted;
  final FormFieldSetter<String>? onSaved;
  final FormFieldValidator<String>? validator;
  final String? placeholder;
  final String? semanticLabel;
  final bool? visible;
  final bool defaultVisible;
  final ValueChanged<bool>? onVisibleChange;
  final String? capsLockLabel;
  final Widget Function(BuildContext context, PasswordFieldState state)?
  toggleIcon;
  final IdsSize? size;
  final IdsVariant variant;
  final bool disabled;
  final bool invalid;
  final bool required;
  final bool readOnly;
  final bool clearable;
  final bool autofocus;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  late bool _visible = widget.visible ?? widget.defaultVisible;
  bool _capsLock = false;
  FocusNode? _ownedFocus;

  FocusNode get _focus => widget.focusNode ?? _ownedFocus!;
  bool get _isVisible => widget.visible ?? _visible;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) _ownedFocus = FocusNode();
    _focus.addListener(_readCapsLockOnFocus);
  }

  @override
  void didUpdateWidget(PasswordField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _ownedFocus!).removeListener(
        _readCapsLockOnFocus,
      );
      _ownedFocus?.dispose();
      _ownedFocus = widget.focusNode == null ? FocusNode() : null;
      _focus.addListener(_readCapsLockOnFocus);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_readCapsLockOnFocus);
    _ownedFocus?.dispose();
    super.dispose();
  }

  void _readCapsLockOnFocus() {
    final capsLock =
        _focus.hasFocus &&
        HardwareKeyboard.instance.lockModesEnabled.contains(
          KeyboardLockMode.capsLock,
        );
    if (capsLock != _capsLock) setState(() => _capsLock = capsLock);
  }

  void _setVisible(bool visible) {
    if (visible == _isVisible) return;
    if (widget.visible == null) setState(() => _visible = visible);
    widget.onVisibleChange?.call(visible);
  }

  void _toggle(bool visible) {
    _focus.requestFocus();
    _setVisible(visible);
  }

  void _hide() => _setVisible(false);

  KeyEventResult _readCapsLock(FocusNode _, KeyEvent event) {
    final capsLock = HardwareKeyboard.instance.lockModesEnabled.contains(
      KeyboardLockMode.capsLock,
    );
    if (capsLock != _capsLock) setState(() => _capsLock = capsLock);
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final scope = IdsProvider.of(context);
    final colors = scope.colors;
    final field = Field.maybeOf(context);
    final size = widget.size ?? field?.size ?? Group.sizeOf(context);
    final disabled = widget.disabled || (field?.disabled ?? false);
    final state = (
      visible: _isVisible,
      capsLock: _capsLock,
      disabled: disabled,
    );
    final icon =
        widget.toggleIcon?.call(context, state) ??
        Icon(
          _isVisible
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
        );

    return FormField<Object?>(
      onSaved: (_) => _hide(),
      onReset: _hide,
      builder: (_) => Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _readCapsLock,
        child: TextField(
          controller: widget.controller,
          defaultValue: widget.defaultValue,
          focusNode: _focus,
          onValueChange: widget.onValueChange,
          onSubmitted: widget.onSubmitted,
          onSaved: widget.onSaved,
          validator: widget.validator,
          placeholder: widget.placeholder,
          semanticLabel: widget.semanticLabel,
          size: size,
          variant: widget.variant,
          disabled: widget.disabled,
          invalid: widget.invalid,
          required: widget.required,
          readOnly: widget.readOnly,
          clearable: widget.clearable,
          autofocus: widget.autofocus,
          obscureText: !_isVisible,
          keyboardType: TextInputType.visiblePassword,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_capsLock)
                Semantics(
                  liveRegion: true,
                  label: widget.capsLockLabel,
                  child: Tooltip(
                    message: widget.capsLockLabel ?? '',
                    child: Icon(
                      Icons.keyboard_capslock,
                      color: colors.textNeutral,
                    ),
                  ),
                ),
              ExcludeFocus(
                child: IconToggle(
                  variant: IdsVariant.ghost,
                  size: size == IdsSize.tiny ? IdsSize.tiny : IdsSize.standard,
                  pressed: _isVisible,
                  onPressedChange: _toggle,
                  disabled: disabled || widget.readOnly,
                  icon: icon,
                  semanticLabel: scope.messages.passwordFieldShow,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
