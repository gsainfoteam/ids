import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart' hide IconButton, TextField;
import 'package:flutter/material.dart' as material show TextField;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../../../theme/ids_provider.dart';
import '../../../tokens/ids_enums.dart';
import '../../../tokens/ids_typography.dart';
import '../../interaction/resize_handle.dart';
import '../../interaction/text_control_shell.dart';
import '../field/field.dart';
import '../group/group.dart';

enum TextAreaResize { auto, none, vertical, horizontal, both }

typedef TextAreaCountState = ({
  int count,
  int? maxLength,
  int? remaining,
  bool nearLimit,
  bool atLimit,
});

TextAreaCountState textAreaCountState(
  int length,
  int? maxLength, [
  int? threshold,
]) {
  final remaining = maxLength == null ? null : maxLength - length;
  final warnAt =
      threshold ??
      (maxLength == null ? 0 : (maxLength * .1).ceil().clamp(10, maxLength));
  return (
    count: length,
    maxLength: maxLength,
    remaining: remaining,
    nearLimit: remaining != null && remaining <= warnAt,
    atLimit: remaining != null && remaining <= 0,
  );
}

class TextArea extends StatefulWidget {
  const TextArea({
    super.key,
    this.controller,
    this.defaultValue,
    this.focusNode,
    this.onValueChange,
    this.onSaved,
    this.validator,
    this.placeholder,
    this.semanticLabel,
    this.top,
    this.bottom,
    this.size,
    this.variant = IdsVariant.outline,
    this.resize = TextAreaResize.auto,
    this.rows = 3,
    this.minRows,
    this.maxRows,
    this.maxLength,
    this.disabled = false,
    this.invalid = false,
    this.required = false,
    this.readOnly = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.autofillHints,
  }) : assert(controller == null || defaultValue == null),
       assert(rows > 0),
       assert(maxRows == null || maxRows >= (minRows ?? rows)),
       assert(
         variant == IdsVariant.outline ||
             variant == IdsVariant.soft ||
             variant == IdsVariant.ghost,
       );

  final TextEditingController? controller;
  final String? defaultValue;
  final FocusNode? focusNode;
  final ValueChanged<String>? onValueChange;
  final FormFieldSetter<String>? onSaved;
  final FormFieldValidator<String>? validator;
  final String? placeholder;
  final String? semanticLabel;
  final List<Widget>? top;
  final List<Widget>? bottom;
  final IdsSize? size;
  final IdsVariant variant;
  final TextAreaResize resize;
  final int rows;
  final int? minRows;
  final int? maxRows;
  final int? maxLength;
  final bool disabled;
  final bool invalid;
  final bool required;
  final bool readOnly;
  final bool autofocus;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;

  @override
  State<TextArea> createState() => _TextAreaState();
}

class _TextAreaState extends State<TextArea> {
  TextEditingController? _ownedController;
  FocusNode? _ownedFocus;
  FieldControlBinding? _fieldControl;
  String? _externalInitialValue;
  double? _width;
  double? _height;

  TextEditingController get _controller =>
      widget.controller ?? _ownedController!;
  FocusNode get _focus => widget.focusNode ?? _ownedFocus!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _ownedController = TextEditingController(text: widget.defaultValue);
    } else {
      _externalInitialValue = _controller.text;
    }
    if (widget.focusNode == null) _ownedFocus = FocusNode();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fieldControl = bindFieldControl(context, _focus, _fieldControl);
  }

  @override
  void didUpdateWidget(TextArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      if (widget.controller == null) {
        _ownedController = TextEditingController.fromValue(
          oldWidget.controller!.value,
        );
      } else {
        _ownedController?.dispose();
        _ownedController = null;
      }
      _externalInitialValue = widget.controller?.text;
    }
    if (widget.focusNode != oldWidget.focusNode) {
      _fieldControl?.dispose();
      _fieldControl = null;
      _ownedFocus?.dispose();
      _ownedFocus = widget.focusNode == null ? FocusNode() : null;
      _fieldControl = bindFieldControl(context, _focus, _fieldControl);
    }
  }

  @override
  void dispose() {
    _fieldControl?.dispose();
    _ownedController?.dispose();
    _ownedFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = IdsProvider.of(context);
    final theme = scope.resolved;
    final colors = theme.colors;
    final field = Field.maybeOf(context);
    final tiny =
        (widget.size ?? field?.size ?? Group.sizeOf(context)) == IdsSize.tiny;
    final disabled = widget.disabled || (field?.disabled ?? false);
    final required = widget.required || (field?.required ?? false);
    final initialValue = _externalInitialValue ?? widget.defaultValue ?? '';
    final label = widget.semanticLabel ?? Field.controlLabelOf(context);
    final textStyle = theme.textStyle(
      tiny ? IdsTypography.captionC1Regular : IdsTypography.bodyB3Regular,
      color: colors.textNeutralStrong,
    );
    final autoResize = widget.resize == TextAreaResize.auto;
    final resizesHeight =
        widget.resize == TextAreaResize.vertical ||
        widget.resize == TextAreaResize.both;
    final resizesWidth =
        widget.resize == TextAreaResize.horizontal ||
        widget.resize == TextAreaResize.both;
    final lineHeight = (textStyle.fontSize ?? 14) * (textStyle.height ?? 1.5);
    final inset = theme.dimension(tiny ? 8 : 12);
    final barInset = EdgeInsets.symmetric(
      horizontal: theme.dimension(tiny ? 8 : 12),
      vertical: theme.dimension(tiny ? 4 : 6),
    );

    return FormField<String>(
      initialValue: initialValue,
      enabled: !disabled,
      onReset: () => _controller.text = initialValue,
      onSaved: widget.onSaved == null
          ? null
          : (_) => widget.onSaved!(_controller.text),
      validator: (_) {
        if (disabled) return null;
        final value = _controller.text;
        return required && value.isEmpty
            ? scope.messages.textFieldRequired
            : widget.validator?.call(value);
      },
      builder: (form) {
        _fieldControl?.setInvalid(
          !disabled && (form.hasError || widget.invalid),
        );
        final invalid =
            widget.invalid || (field?.invalid ?? false) || form.hasError;
        final ring = invalid
            ? colors.borderDangerStrong
            : colors.borderPrimaryStrong;

        Widget bar(List<Widget>? children, {required bool top}) {
          if (children == null || children.isEmpty) {
            return const SizedBox.shrink();
          }
          final line = BorderSide(color: theme.componentColors.borderFieldBar);
          return DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: top ? BorderSide.none : line,
                bottom: top ? line : BorderSide.none,
              ),
            ),
            child: Padding(
              padding: barInset,
              child: DefaultTextStyle(
                style: textStyle.copyWith(color: colors.textNeutral),
                child: IconTheme(
                  data: IconThemeData(
                    size: theme.dimension(tiny ? 14 : 16),
                    color: colors.textNeutral,
                  ),
                  child: Row(
                    spacing: theme.dimension(tiny ? 2 : 4),
                    children: children,
                  ),
                ),
              ),
            ),
          );
        }

        final field_ = Semantics(
          label: label,
          validationResult: invalid
              ? SemanticsValidationResult.invalid
              : SemanticsValidationResult.none,
          child: Material(
            type: MaterialType.transparency,
            child: DefaultSelectionStyle(
              selectionColor: colors.bgPrimarySolid.withValues(alpha: .3),
              child: material.TextField(
                controller: _controller,
                focusNode: _focus,
                enabled: !disabled,
                readOnly: widget.readOnly,
                autofocus: widget.autofocus,
                style: textStyle,
                cursorColor: ring,
                expands: resizesHeight,
                minLines: resizesHeight
                    ? null
                    : autoResize
                    ? widget.minRows ?? widget.rows
                    : widget.rows,
                maxLines: resizesHeight
                    ? null
                    : autoResize
                    ? widget.maxRows
                    : widget.rows,
                keyboardType: widget.keyboardType ?? TextInputType.multiline,
                textInputAction: widget.textInputAction,
                inputFormatters: [
                  ?widget.maxLength == null
                      ? null
                      : LengthLimitingTextInputFormatter(widget.maxLength),
                  ...?widget.inputFormatters,
                ],
                autofillHints: widget.autofillHints,
                onChanged: (value) {
                  form.didChange(value);
                  widget.onValueChange?.call(value);
                },
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: inset,
                    vertical: theme.dimension(8),
                  ),
                  hintText: widget.placeholder,
                  hintStyle: textStyle.copyWith(color: colors.textNeutral),
                ),
              ),
            ),
          ),
        );

        final rowsHeight = lineHeight * widget.rows + theme.dimension(16);
        final minHeight = lineHeight + theme.dimension(16);
        final input = resizesHeight
            ? SizedBox(height: _height ?? rowsHeight, child: field_)
            : field_;

        Widget shell(double? available) {
          final scoped = ValueListenableBuilder(
            valueListenable: _controller,
            builder: (context, value, _) => _TextAreaScope(
              length: value.text.length,
              maxLength: widget.maxLength,
              tiny: tiny,
              child: TextControlShell(
                focus: _focus,
                variant: widget.variant,
                disabled: disabled,
                invalid: invalid,
                onTap: _focus.requestFocus,
                minHeight: lineHeight,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    bar(widget.top, top: true),
                    input,
                    bar(widget.bottom, top: false),
                  ],
                ),
              ),
            ),
          );
          if (widget.resize == TextAreaResize.auto ||
              widget.resize == TextAreaResize.none) {
            return scoped;
          }
          final widthAxis = ResizeAxis(
            dimension: ResizeDimension.width,
            size: math.min(
              _width ?? available ?? 0,
              available ?? double.infinity,
            ),
            min: math.min(theme.dimension(96), available ?? double.infinity),
            max: available ?? double.infinity,
            resize: (size) => setState(() => _width = size),
            reset: () => setState(() => _width = null),
          );
          final heightAxis = ResizeAxis(
            dimension: ResizeDimension.height,
            size: _height ?? rowsHeight,
            min: minHeight,
            max: double.infinity,
            resize: (size) => setState(() => _height = size),
            reset: () => setState(() => _height = null),
          );
          final stack = Stack(
            clipBehavior: Clip.none,
            fit: StackFit.passthrough,
            children: [
              scoped,
              if (widget.resize == TextAreaResize.vertical)
                ResizeEdge(axis: heightAxis, disabled: disabled),
              if (widget.resize == TextAreaResize.horizontal)
                ResizeEdge(axis: widthAxis, disabled: disabled),
              if (widget.resize == TextAreaResize.both)
                ResizeGrip(
                  width: widthAxis,
                  height: heightAxis,
                  cornerRadius: theme.radius.standard,
                  disabled: disabled,
                ),
            ],
          );
          return resizesWidth && available != null
              ? Align(
                  alignment: AlignmentDirectional.topStart,
                  child: SizedBox(width: widthAxis.size, child: stack),
                )
              : stack;
        }

        final control = resizesWidth
            ? LayoutBuilder(
                builder: (context, constraints) => shell(
                  constraints.maxWidth.isFinite ? constraints.maxWidth : null,
                ),
              )
            : shell(null);
        return Opacity(
          opacity: widget.disabled && !(field?.disabled ?? false) ? .5 : 1,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: theme.dimension(field == null ? 4 : 8),
            children: [
              control,
              if (form.errorText case final error?)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    error,
                    style: field == null
                        ? theme.textStyle(
                            IdsTypography.captionC1Regular,
                            color: colors.textDanger,
                          )
                        : DefaultTextStyle.of(
                            context,
                          ).style.copyWith(color: colors.textDanger),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class TextAreaCount extends StatefulWidget {
  const TextAreaCount({super.key, this.threshold, this.announce, this.builder});

  final int? threshold;
  final String Function(TextAreaCountState state)? announce;
  final Widget Function(BuildContext context, TextAreaCountState state)?
  builder;

  @override
  State<TextAreaCount> createState() => _TextAreaCountState();
}

class _TextAreaCountState extends State<TextAreaCount> {
  static const _typingPause = Duration(milliseconds: 600);

  Timer? _timer;
  String _spoken = '';
  String _pending = '';

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _announce(String message) {
    if (message == _pending) return;
    _pending = message;
    _timer?.cancel();
    if (message.isEmpty) {
      _spoken = '';
      return;
    }
    _timer = Timer(_typingPause, () {
      if (mounted) setState(() => _spoken = message);
    });
  }

  String _defaultAnnouncement(TextAreaCountState state) {
    final messages = IdsProvider.of(context).messages;
    return state.atLimit
        ? messages.textAreaLimitReached
        : messages.textAreaRemaining(remaining: state.remaining!);
  }

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_TextAreaScope>();
    assert(scope != null, 'TextAreaCount must be rendered inside a TextArea.');
    final theme = IdsProvider.of(context).resolved;
    final state = textAreaCountState(
      scope!.length,
      scope.maxLength,
      widget.threshold,
    );
    _announce(
      state.nearLimit
          ? (widget.announce?.call(state) ?? _defaultAnnouncement(state))
          : '',
    );
    final text = state.maxLength == null
        ? '${state.count}'
        : '${state.count}/${state.maxLength}';
    return Expanded(
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Semantics(
          liveRegion: true,
          label: _spoken,
          child: widget.builder != null
              ? widget.builder!(context, state)
              : ExcludeSemantics(
                  child: Text(
                    text,
                    style: theme
                        .textStyle(
                          scope.tiny
                              ? IdsTypography.captionC2Regular
                              : IdsTypography.captionC1Regular,
                          color: state.nearLimit
                              ? theme.colors.textNeutralStrong
                              : theme.colors.textNeutral,
                        )
                        .copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _TextAreaScope extends InheritedWidget {
  const _TextAreaScope({
    required this.length,
    required this.maxLength,
    required this.tiny,
    required super.child,
  });

  final int length;
  final int? maxLength;
  final bool tiny;

  @override
  bool updateShouldNotify(_TextAreaScope old) =>
      length != old.length || maxLength != old.maxLength || tiny != old.tiny;
}
