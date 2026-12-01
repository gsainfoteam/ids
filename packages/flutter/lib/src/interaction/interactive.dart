import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

@immutable
class InteractiveState {
  const InteractiveState({
    this.hovered = false,
    this.active = false,
    this.focused = false,
    this.focusVisible = false,
    this.pressed = false,
    this.disabled = false,
  });

  final bool hovered;

  final bool active;

  final bool focused;

  final bool focusVisible;

  final bool pressed;

  final bool disabled;

  @override
  bool operator ==(Object other) =>
      other is InteractiveState &&
      other.hovered == hovered &&
      other.active == active &&
      other.focused == focused &&
      other.focusVisible == focusVisible &&
      other.pressed == pressed &&
      other.disabled == disabled;

  @override
  int get hashCode =>
      Object.hash(hovered, active, focused, focusVisible, pressed, disabled);

  @override
  String toString() =>
      'InteractiveState(hovered: $hovered, active: $active, focused: $focused, '
      'focusVisible: $focusVisible, pressed: $pressed, disabled: $disabled)';
}

class Interactive extends StatefulWidget {
  const Interactive({
    super.key,
    required this.builder,
    this.onPressed,
    this.disabled = false,
    this.focusableWhenDisabled = false,
    this.focusOnTap = true,
    this.pressed = false,
    this.onInteractionChange,
    this.focusNode,
    this.autofocus = false,
    this.activateOnEnter = true,
    this.activateOnSpace = true,
    this.excludePointerSemantics = false,
    this.skipTraversal = false,
  });

  final Widget Function(BuildContext context, InteractiveState state) builder;

  final VoidCallback? onPressed;

  final bool disabled;
  final bool focusableWhenDisabled;
  final bool focusOnTap;
  final bool pressed;

  final ValueChanged<InteractiveState>? onInteractionChange;

  final FocusNode? focusNode;
  final bool autofocus;
  final bool activateOnEnter;
  final bool activateOnSpace;
  final bool excludePointerSemantics;
  final bool skipTraversal;

  @override
  State<Interactive> createState() => _InteractiveState();
}

class _InteractiveState extends State<Interactive> {
  bool _hovered = false;
  bool _active = false;
  bool _focused = false;
  bool _focusVisible = false;

  bool _pointerFocus = false;
  bool _spaceHeld = false;
  bool _primary = false;
  FocusNode? _listened;

  FocusNode? _internalNode;
  FocusNode get _node => widget.focusNode ?? (_internalNode ??= FocusNode());

  InteractiveState? _reported;

  InteractiveState get _state => InteractiveState(
    hovered: _hovered && !widget.disabled,
    active: _active,
    focused: _focused,
    focusVisible: _focusVisible,
    pressed: widget.pressed,
    disabled: widget.disabled,
  );

  @override
  void initState() {
    super.initState();
    _listenTo(_node);
    _reportAfterFrame();
  }

  @override
  void didUpdateWidget(Interactive oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_node != _listened) _listenTo(_node);
    if (widget.disabled == oldWidget.disabled &&
        widget.pressed == oldWidget.pressed) {
      return;
    }
    if (widget.disabled) {
      _active = false;
      _spaceHeld = false;
    }
    _reportAfterFrame();
  }

  @override
  void dispose() {
    _listened?.removeListener(_handlePrimaryFocus);
    _internalNode?.dispose();
    super.dispose();
  }

  void _set(VoidCallback fn) {
    if (!mounted) return;
    setState(fn);
    _report();
  }

  void _report() {
    final state = _state;
    if (state == _reported) return;
    _reported = state;
    widget.onInteractionChange?.call(state);
  }

  void _reportAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _report();
    });
  }

  static void _ignorePress() {}

  void _press() {
    if (widget.focusOnTap && !_node.hasPrimaryFocus) {
      _pointerFocus = true;
      _node.requestFocus();
      scheduleMicrotask(_forgetThePressOnceFocusSettles);
    }
    widget.onPressed?.call();
  }

  void _forgetThePressOnceFocusSettles() => _pointerFocus = false;

  void _listenTo(FocusNode node) {
    _listened?.removeListener(_handlePrimaryFocus);
    _listened = node..addListener(_handlePrimaryFocus);
    _primary = node.hasPrimaryFocus;
  }

  void _handlePrimaryFocus() {
    final primary = _node.hasPrimaryFocus;
    if (primary == _primary) return;
    _primary = primary;
    final visible =
        primary &&
        !_pointerFocus &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    _pointerFocus = false;
    if (!primary) _spaceHeld = false;
    _set(() {
      _focusVisible = visible;
      if (!primary) _active = false;
    });
  }

  void _handleFocusChange(bool focused) {
    if (focused == _focused) return;
    _set(() {
      _focused = focused;
      if (!focused) _active = false;
    });
    if (!focused) _spaceHeld = false;
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (!node.hasPrimaryFocus) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    if (event is KeyDownEvent &&
        !_focusVisible &&
        !widget.disabled &&
        !keyboard.isControlPressed &&
        !keyboard.isAltPressed &&
        !keyboard.isMetaPressed &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional) {
      _set(() => _focusVisible = true);
    }
    final key = event.logicalKey;
    final enter =
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter;
    if (!((key == LogicalKeyboardKey.space && widget.activateOnSpace) ||
        (enter && widget.activateOnEnter))) {
      return KeyEventResult.ignored;
    }
    if (widget.disabled) return KeyEventResult.handled;
    if (event is KeyDownEvent) {
      if (!enter) _spaceHeld = true;
      _set(() => _active = true);
      if (enter) widget.onPressed?.call();
    } else if (event is KeyUpEvent) {
      _set(() => _active = false);
      if (!enter && _spaceHeld) widget.onPressed?.call();
      _spaceHeld = false;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !widget.disabled;
    return Focus(
      focusNode: _node,
      autofocus: widget.autofocus,
      skipTraversal: widget.skipTraversal,
      canRequestFocus:
          widget.focusOnTap && (enabled || widget.focusableWhenDisabled),
      onFocusChange: _handleFocusChange,
      onKeyEvent: _handleKey,
      child: MouseRegion(
        onEnter: (event) {
          if (event.kind == PointerDeviceKind.mouse) {
            _set(() => _hovered = true);
          }
        },
        onExit: (event) {
          if (event.kind == PointerDeviceKind.mouse) {
            _set(() {
              _hovered = false;
              _active = false;
            });
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => _set(() => _active = true) : null,
          onTapUp: enabled ? (_) => _set(() => _active = false) : null,
          onTapCancel: enabled
              ? () {
                  if (_active) _set(() => _active = false);
                }
              : null,
          onTap: enabled ? _press : _ignorePress,
          excludeFromSemantics: !enabled || widget.excludePointerSemantics,
          child: widget.builder(context, _state),
        ),
      ),
    );
  }
}
