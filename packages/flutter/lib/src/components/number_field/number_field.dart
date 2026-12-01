import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show kPrimaryButton;
import 'package:flutter/material.dart' hide IconButton, TextField;
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../theme/ids_provider.dart';
import '../../../tokens/ids_color_roles.dart';
import '../../../tokens/ids_enums.dart';
import '../../interaction/interactive.dart';
import '../field/field.dart';
import '../group/group.dart';
import '../icon_button/icon_button.dart';
import '../text_field/text_field.dart';
import 'number_step.dart';

class NumberField extends StatefulWidget {
  const NumberField({
    super.key,
    this.value,
    this.defaultValue,
    this.onValueChange,
    this.onSaved,
    this.validator,
    this.min,
    this.max,
    this.step,
    this.smallStep,
    this.largeStep,
    this.format,
    this.placeholder,
    this.semanticLabel,
    this.focusNode,
    this.leading,
    this.trailing,
    this.clearable = false,
    this.size,
    this.variant = IdsVariant.outline,
    this.disabled = false,
    this.invalid = false,
    this.required = false,
    this.readOnly = false,
    this.autofocus = false,
    this.textInputAction,
  }) : assert(value == null || defaultValue == null),
       assert(min == null || max == null || min <= max),
       assert(step == null || step > 0),
       assert(smallStep == null || smallStep > 0),
       assert(largeStep == null || largeStep > 0);

  final double? value;
  final double? defaultValue;
  final ValueChanged<double?>? onValueChange;
  final FormFieldSetter<double?>? onSaved;
  final FormFieldValidator<double?>? validator;
  final double? min;
  final double? max;
  final double? step;
  final double? smallStep;
  final double? largeStep;
  final NumberFormat? format;
  final String? placeholder;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final Widget? leading;
  final Widget? trailing;
  final bool clearable;
  final IdsSize? size;
  final IdsVariant variant;
  final bool disabled;
  final bool invalid;
  final bool required;
  final bool readOnly;
  final bool autofocus;
  final TextInputAction? textInputAction;

  @override
  State<NumberField> createState() => _NumberFieldState();
}

class _NumberFieldState extends State<NumberField> {
  static const _firstRepeatDelay = 400;
  static const _repeatDelay = 120;
  static const _repeatShrink = .88;
  static const _minRepeatDelay = 30;

  final _controller = TextEditingController();
  FocusNode? _ownedFocus;
  late double? _value = widget.value ?? widget.defaultValue;
  NumberFormat? _format;
  String? _formatTag;
  bool _editing = false;
  bool _pressStepped = false;
  Timer? _repeat;

  FocusNode get _focus => widget.focusNode ?? _ownedFocus!;
  double? get _current => widget.value ?? _value;
  double get _step => widget.step ?? 1;
  double get _large => widget.largeStep ?? shiftDecimal(_step, 1);
  double get _small => widget.smallStep ?? shiftDecimal(_step, -1);
  bool get _snapsToStep => widget.step != null;
  double get _base => widget.min ?? 0;
  double get _lower => widget.min ?? double.negativeInfinity;
  double get _upper => widget.max ?? double.infinity;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) _ownedFocus = FocusNode();
    _focus.addListener(_commitOnBlur);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tag = IdsProvider.of(context).locale.locale.toLanguageTag();
    if (_formatTag != tag) {
      _formatTag = tag;
      _format = null;
    }
    _syncText();
  }

  @override
  void didUpdateWidget(NumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _ownedFocus!).removeListener(_commitOnBlur);
      _ownedFocus?.dispose();
      _ownedFocus = widget.focusNode == null ? FocusNode() : null;
      _focus.addListener(_commitOnBlur);
    }
    if (widget.format != oldWidget.format ||
        (widget.value != oldWidget.value && !_editing)) {
      _syncText();
    }
  }

  @override
  void dispose() {
    _repeat?.cancel();
    _focus.removeListener(_commitOnBlur);
    _ownedFocus?.dispose();
    _controller.dispose();
    super.dispose();
  }

  NumberFormat get _numberFormat =>
      widget.format ??
      (_format ??= NumberFormat.decimalPattern(_formatTag)
        ..maximumFractionDigits = 15);

  String _display(double? value) =>
      value == null ? '' : _numberFormat.format(value);

  void _syncText() {
    final text = _display(_current);
    if (_controller.text != text) {
      _controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  double? _read(String text) {
    final symbols = _numberFormat.symbols;
    final cleaned = text
        .replaceAll(symbols.GROUP_SEP, '')
        .replaceAll(symbols.DECIMAL_SEP, '.')
        .replaceAll(symbols.MINUS_SIGN, '-')
        .trim();
    final parsed = double.tryParse(cleaned);
    if (parsed == null || !parsed.isFinite) return null;
    return parsed == 0 ? 0 : parsed;
  }

  bool _isPartialNumber(String text) {
    final symbols = _numberFormat.symbols;
    final decimal = RegExp.escape(symbols.DECIMAL_SEP);
    final group = RegExp.escape(symbols.GROUP_SEP);
    final minus = RegExp.escape(symbols.MINUS_SIGN);
    final acceptsNegative = widget.min == null || widget.min! < 0;
    final sign = acceptsNegative ? '(?:$minus|-)?' : '';
    final acceptsFraction =
        _numberFormat.maximumFractionDigits != 0 &&
        !(_snapsToStep &&
            _step == _step.truncate() &&
            _base == _base.truncate());
    final fraction = acceptsFraction ? '(?:$decimal\\d*)?' : '';
    return RegExp('^$sign[\\d$group]*$fraction\$').hasMatch(text);
  }

  void _setValue(double? next, {bool syncText = true}) {
    final changed = next != _current;
    if (widget.value == null) _value = next;
    if (changed || widget.value != null) widget.onValueChange?.call(next);
    if (syncText) _syncText();
    if (mounted) setState(() {});
  }

  double _fit(double next) => _snapsToStep
      ? clampToStep(next, _step, _base, min: widget.min, max: widget.max)
      : next.clamp(_lower, _upper);

  void _accept(String text) {
    final next = _read(text);
    _editing = true;
    if (next != _current) {
      if (widget.value == null) _value = next;
      widget.onValueChange?.call(next);
    }
    setState(() {});
  }

  void _commit() {
    if (!_editing) return;
    _editing = false;
    final read = _read(_controller.text);
    _setValue(read == null ? null : _fit(read));
  }

  void _commitOnBlur() {
    if (!_focus.hasFocus) _commit();
  }

  bool get _locked => widget.disabled || widget.readOnly;

  bool _stepBy(int direction, double amount) {
    if (_locked) return false;
    final previous = _current;
    final from = previous ?? 0.0.clamp(_lower, _upper);
    final startsAtNearestBound = previous == null && from != 0;
    final offGrid = _snapsToStep && !isOnStep(from, _step, _base);
    var next = startsAtNearestBound
        ? from
        : offGrid
        ? snapToStep(
            from,
            _step,
            _base,
            direction > 0 ? SnapMode.up : SnapMode.down,
          )
        : addDecimal(from, direction * amount);
    if ((widget.min != null && next < widget.min!) ||
        (widget.max != null && next > widget.max!)) {
      next = _fit(next);
    }
    if (!next.isFinite) return false;
    _editing = false;
    _setValue(next);
    return next != previous;
  }

  double _peek(int direction) {
    final from = _current ?? 0;
    final next = _snapsToStep && !isOnStep(from, _step, _base)
        ? snapToStep(
            from,
            _step,
            _base,
            direction > 0 ? SnapMode.up : SnapMode.down,
          )
        : addDecimal(from, direction * _step);
    return _fit(next);
  }

  bool _jumpTo(double? bound) {
    if (_locked || bound == null) return false;
    _editing = false;
    _setValue(bound);
    return true;
  }

  void _stopRepeat() {
    _repeat?.cancel();
    _repeat = null;
  }

  Duration _delayAfter(int count) => Duration(
    milliseconds: count == 0
        ? _firstRepeatDelay
        : math.max(
            _minRepeatDelay,
            (_repeatDelay * math.pow(_repeatShrink, count)).round(),
          ),
  );

  void _startRepeat(int direction) {
    _stopRepeat();
    _pressStepped = true;
    if (!_stepBy(direction, _step)) return;
    void schedule(int count) {
      _repeat = Timer(_delayAfter(count), () {
        if (_stepBy(direction, _step)) {
          schedule(count + 1);
        } else {
          _stopRepeat();
        }
      });
    }

    schedule(0);
  }

  void _pressStep(int direction) {
    if (_pressStepped) {
      _pressStepped = false;
      return;
    }
    _stepBy(direction, _step);
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (_locked || event is KeyUpEvent) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    final amount = keyboard.isShiftPressed
        ? _large
        : keyboard.isAltPressed
        ? _small
        : _step;
    final key = event.logicalKey;
    final handled = switch (key) {
      LogicalKeyboardKey.arrowUp => _stepBy(1, amount) || true,
      LogicalKeyboardKey.arrowDown => _stepBy(-1, amount) || true,
      LogicalKeyboardKey.pageUp => _stepBy(1, _large) || true,
      LogicalKeyboardKey.pageDown => _stepBy(-1, _large) || true,
      LogicalKeyboardKey.home => _jumpTo(widget.min) || widget.min != null,
      LogicalKeyboardKey.end => _jumpTo(widget.max) || widget.max != null,
      _ => false,
    };
    return handled ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final scope = IdsProvider.of(context);
    final field = Field.maybeOf(context);
    final size = widget.size ?? field?.size ?? Group.sizeOf(context);
    final tiny = size == IdsSize.tiny;
    final current = _current;
    final outOfRange =
        current != null &&
        ((widget.min != null && current < widget.min!) ||
            (widget.max != null && current > widget.max!));
    final label = widget.semanticLabel ?? Field.controlLabelOf(context);
    final acceptsFraction =
        _numberFormat.maximumFractionDigits != 0 &&
        !(_snapsToStep &&
            _step == _step.truncate() &&
            _base == _base.truncate());
    final parts = widget.leading == null && widget.trailing == null
        ? const NumberFieldStepper()
        : null;

    return _NumberFieldScope(
      tiny: tiny,
      locked: _locked,
      canIncrease: current == null || current < _upper,
      canDecrease: current == null || current > _lower,
      pressStep: _pressStep,
      startRepeat: _startRepeat,
      stopRepeat: _stopRepeat,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _handleKey,
        child: Semantics(
          value: current == null ? null : _display(current),
          increasedValue: current == null ? null : _display(_peek(1)),
          decreasedValue: current == null ? null : _display(_peek(-1)),
          onIncrease: _locked ? null : () => _stepBy(1, _step),
          onDecrease: _locked ? null : () => _stepBy(-1, _step),
          child: TextField(
            controller: _controller,
            focusNode: _focus,
            onValueChange: _accept,
            onSubmitted: (_) => _commit(),
            onSaved: widget.onSaved == null
                ? null
                : (_) => widget.onSaved!(_current),
            validator: (_) {
              final value = _read(_controller.text);
              if (outOfRange) return scope.messages.commonInvalid;
              return widget.validator?.call(value);
            },
            placeholder: widget.placeholder,
            semanticLabel: label,
            clearable: widget.clearable,
            leading: widget.leading,
            trailing: widget.trailing ?? parts,
            size: size,
            variant: widget.variant,
            disabled: widget.disabled,
            invalid: widget.invalid || outOfRange,
            required: widget.required,
            readOnly: widget.readOnly,
            autofocus: widget.autofocus,
            textInputAction: widget.textInputAction,
            keyboardType: TextInputType.numberWithOptions(
              signed: widget.min == null || widget.min! < 0,
              decimal: acceptsFraction,
            ),
            inputFormatters: [
              TextInputFormatter.withFunction(
                (previous, next) =>
                    next.composing.isValid && !next.composing.isCollapsed ||
                        _isPartialNumber(next.text)
                    ? next
                    : previous,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NumberFieldScope extends InheritedWidget {
  const _NumberFieldScope({
    required this.tiny,
    required this.locked,
    required this.canIncrease,
    required this.canDecrease,
    required this.pressStep,
    required this.startRepeat,
    required this.stopRepeat,
    required super.child,
  });

  final bool tiny;
  final bool locked;
  final bool canIncrease;
  final bool canDecrease;
  final void Function(int direction) pressStep;
  final void Function(int direction) startRepeat;
  final VoidCallback stopRepeat;

  static _NumberFieldScope of(BuildContext context, String part) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_NumberFieldScope>();
    assert(scope != null, '$part must be rendered inside a NumberField.');
    return scope!;
  }

  @override
  bool updateShouldNotify(_NumberFieldScope old) =>
      tiny != old.tiny ||
      locked != old.locked ||
      canIncrease != old.canIncrease ||
      canDecrease != old.canDecrease;
}

class NumberFieldIncrement extends StatelessWidget {
  const NumberFieldIncrement({super.key, this.icon});

  final Widget? icon;

  @override
  Widget build(BuildContext context) =>
      _StepButton(direction: 1, icon: icon ?? const Icon(Icons.add));
}

class NumberFieldDecrement extends StatelessWidget {
  const NumberFieldDecrement({super.key, this.icon});

  final Widget? icon;

  @override
  Widget build(BuildContext context) =>
      _StepButton(direction: -1, icon: icon ?? const Icon(Icons.remove));
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.direction, required this.icon});

  final int direction;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final scope = _NumberFieldScope.of(
      context,
      direction > 0 ? 'NumberFieldIncrement' : 'NumberFieldDecrement',
    );
    final messages = IdsProvider.of(context).messages;
    final blocked =
        scope.locked ||
        !(direction > 0 ? scope.canIncrease : scope.canDecrease);
    return ExcludeFocus(
      child: Listener(
        onPointerDown: (event) {
          if (!blocked && event.buttons == kPrimaryButton) {
            scope.startRepeat(direction);
          }
        },
        onPointerUp: (_) => scope.stopRepeat(),
        onPointerCancel: (_) => scope.stopRepeat(),
        child: IconButton(
          variant: IdsVariant.ghost,
          size: scope.tiny ? IdsSize.tiny : IdsSize.standard,
          icon: icon,
          semanticLabel: direction > 0
              ? messages.numberFieldIncrement
              : messages.numberFieldDecrement,
          onPressed: blocked ? null : () => scope.pressStep(direction),
        ),
      ),
    );
  }
}

class NumberFieldStepper extends StatelessWidget {
  const NumberFieldStepper({super.key, this.increment, this.decrement});

  final Widget? increment;
  final Widget? decrement;

  @override
  Widget build(BuildContext context) {
    final scope = _NumberFieldScope.of(context, 'NumberFieldStepper');
    final theme = IdsProvider.of(context).resolved;
    final messages = IdsProvider.of(context).messages;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StackedStep(
          direction: 1,
          semanticLabel: messages.numberFieldIncrement,
          width: theme.dimension(scope.tiny ? 20 : 24),
          height: theme.dimension(scope.tiny ? 14 : 16),
          child: increment ?? const Icon(Icons.keyboard_arrow_up),
        ),
        _StackedStep(
          direction: -1,
          semanticLabel: messages.numberFieldDecrement,
          width: theme.dimension(scope.tiny ? 20 : 24),
          height: theme.dimension(scope.tiny ? 14 : 16),
          child: decrement ?? const Icon(Icons.keyboard_arrow_down),
        ),
      ],
    );
  }
}

class _StackedStep extends StatelessWidget {
  const _StackedStep({
    required this.direction,
    required this.semanticLabel,
    required this.width,
    required this.height,
    required this.child,
  });

  final int direction;
  final String semanticLabel;
  final double width;
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = _NumberFieldScope.of(context, 'NumberFieldStepper');
    final theme = IdsProvider.of(context).resolved;
    final colors = theme.colors;
    final blocked =
        scope.locked ||
        !(direction > 0 ? scope.canIncrease : scope.canDecrease);
    return ExcludeFocus(
      child: Listener(
        onPointerDown: (event) {
          if (!blocked && event.buttons == kPrimaryButton) {
            scope.startRepeat(direction);
          }
        },
        onPointerUp: (_) => scope.stopRepeat(),
        onPointerCancel: (_) => scope.stopRepeat(),
        child: Interactive(
          disabled: blocked,
          onPressed: blocked ? null : () => scope.pressStep(direction),
          builder: (context, state) {
            final layer = state.active
                ? IdsStateOpacity.press
                : state.hovered
                ? IdsStateOpacity.hover
                : 0.0;
            return Semantics(
              button: true,
              enabled: !blocked,
              label: semanticLabel,
              excludeSemantics: true,
              onTap: blocked ? null : () => scope.pressStep(direction),
              child: Opacity(
                opacity: blocked ? .5 : 1,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: colors.textNeutralStrong.withValues(alpha: layer),
                    shape: theme.shape(radius: theme.radius.indicator),
                  ),
                  child: SizedBox(
                    width: width,
                    height: height,
                    child: IconTheme(
                      data: IconThemeData(
                        size: theme.dimension(12),
                        color: colors.textNeutral,
                      ),
                      child: Center(child: child),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
