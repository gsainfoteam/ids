import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide RadioGroup;
import 'package:flutter/widgets.dart' as widgets show RadioGroup;

import '../../../theme/ids_provider.dart';
import '../../../tokens/ids_enums.dart';
import '../../layout/spaced_wrap.dart';
import '../field/field.dart';
import '../radio/radio.dart';
import '../radio/radio_group_scope.dart';

class RadioGroup<T> extends StatefulWidget {
  const RadioGroup({
    super.key,
    required this.value,
    required this.onChanged,
    this.orientation = Axis.vertical,
    this.size,
    this.variant,
    this.readOnly = false,
    this.invalid = false,
    this.required = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    required this.children,
  });

  final T? value;
  final ValueChanged<T>? onChanged;
  final Axis orientation;
  final IdsSize? size;
  final RadioVariant? variant;
  final bool readOnly;
  final bool invalid;
  final bool required;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;
  final List<Widget> children;

  @override
  State<RadioGroup<T>> createState() => _RadioGroupState<T>();
}

class _RadioGroupState<T> extends State<RadioGroup<T>> {
  static const _gap = 12.0;
  static const _inlineGap = 24.0;

  final _radios = <FocusNode, T>{};
  FocusNode? _localFocus;

  FocusNode get _rootFocus =>
      widget.focusNode ?? (_localFocus ??= FocusNode(skipTraversal: true));

  @override
  void dispose() {
    _localFocus?.dispose();
    super.dispose();
  }

  void _handOnFocus(bool focused) {
    if (!focused || !_rootFocus.hasPrimaryFocus) return;
    final ordered = ReadingOrderTraversalPolicy.sort(_radios.keys);
    final chosen = ordered.where((radio) => _radios[radio] == widget.value);
    (chosen.firstOrNull ?? ordered.firstOrNull)?.requestFocus();
  }

  void _select(T? value) {
    if (widget.readOnly || value == widget.value) return;
    widget.onChanged?.call(value as T);
  }

  KeyEventResult _moveByKey(FocusNode node, KeyEvent event) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final step = switch (event.logicalKey) {
      LogicalKeyboardKey.home => -_radios.length,
      LogicalKeyboardKey.end => _radios.length,
      LogicalKeyboardKey.arrowLeft when rtl => 1,
      LogicalKeyboardKey.arrowRight when rtl => -1,
      _ => null,
    };
    final current = _radios.keys.where((radio) => radio.hasPrimaryFocus);
    if (step == null || current.isEmpty) return KeyEventResult.ignored;
    if (event is KeyUpEvent) return KeyEventResult.handled;
    final ordered = ReadingOrderTraversalPolicy.sort(_radios.keys).toList();
    final index = ordered.indexOf(current.first) + step;
    final target = step.abs() == 1
        ? ordered[index % ordered.length]
        : ordered[index.clamp(0, ordered.length - 1)];
    target.requestFocus();
    _select(_radios[target]);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final field = Field.maybeOf(context);
    final invalid = widget.invalid || (field?.invalid ?? false);
    return Semantics(
      label: widget.semanticLabel,
      readOnly: widget.readOnly ? true : null,
      isRequired: widget.required || (field?.required ?? false),
      validationResult: invalid
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      child: widgets.RadioGroup<T>(
        groupValue: widget.value,
        onChanged: _select,
        child: RadioGroupScope<T>(
          size: widget.size,
          variant: widget.variant,
          disabled: widget.onChanged == null,
          invalid: widget.invalid,
          radios: _radios,
          child: Focus(
            focusNode: _rootFocus,
            autofocus: widget.autofocus,
            skipTraversal: true,
            onFocusChange: _handOnFocus,
            onKeyEvent: _moveByKey,
            child: switch (widget.orientation) {
              Axis.vertical => _FillOrHug(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: ids.dimension(_gap),
                  children: widget.children,
                ),
              ),
              Axis.horizontal => SpacedWrap(
                spacing: ids.dimension(_inlineGap),
                runSpacing: ids.dimension(_gap),
                crossAxisAlignment: WrapCrossAlignment.center,
                children: widget.children,
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _FillOrHug extends SingleChildRenderObjectWidget {
  const _FillOrHug({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFillOrHug();
}

class _RenderFillOrHug extends RenderProxyBox {
  BoxConstraints _fit(BoxConstraints constraints, RenderBox child) =>
      constraints.hasBoundedWidth
      ? constraints
      : constraints.tighten(
          width: child.getMaxIntrinsicWidth(constraints.maxHeight),
        );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return child.getDryLayout(_fit(constraints, child));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_fit(constraints, child), parentUsesSize: true);
    size = child.size;
  }
}
