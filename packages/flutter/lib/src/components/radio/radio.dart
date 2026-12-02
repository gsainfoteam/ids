import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' hide RadioGroup;
import 'package:flutter/widgets.dart' as widgets show RadioGroup;

import '../../../theme/ids_provider.dart';
import '../../../tokens/ids_color_roles.dart';
import '../../../tokens/ids_enums.dart';
import '../../../tokens/ids_motion.dart';
import '../../interaction/interactive.dart';
import '../field/field.dart';
import '../../../tokens/ids_typography.dart';
import 'radio_group_scope.dart';

enum RadioVariant { outline, soft }

class Radio<T> extends StatefulWidget {
  const Radio({
    super.key,
    required this.value,
    this.label,
    this.variant,
    this.size,
    this.disabled = false,
    this.indicator,
    this.semanticLabel,
  });

  final T value;
  final Widget? label;
  final RadioVariant? variant;
  final IdsSize? size;
  final bool disabled;
  final Widget? indicator;
  final String? semanticLabel;

  @override
  State<Radio<T>> createState() => _RadioState<T>();
}

class _RadioState<T> extends State<Radio<T>> with RadioClient<T> {
  static const _sizes = {IdsSize.standard: 16.0, IdsSize.tiny: 14.0};
  static const _dotSizes = {IdsSize.standard: 8.0, IdsSize.tiny: 6.0};
  static const _gaps = {IdsSize.standard: 8.0, IdsSize.tiny: 6.0};
  static const _ringWidth = 3.0;
  static const _ringAlpha = 0.4;
  static const _disabledOpacity = 0.5;
  static const _uncheckedScale = 0.5;

  RadioGroupScope<T>? _group;
  RadioGroupRegistry<T>? _choice;
  Field? _field;

  @override
  final focusNode = FocusNode();

  @override
  T get radioValue => widget.value;

  @override
  bool get tristate => false;

  @override
  bool get enabled => !(widget.disabled || _groupDisabled);

  bool get _groupDisabled =>
      (_group?.disabled ?? false) || (_field?.disabled ?? false);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _group?.radios.remove(focusNode);
    _group = RadioGroupScope.maybeOf<T>(context);
    _field = Field.maybeOf(context);
    assert(
      _group != null,
      'Radio<$T> must be rendered inside a RadioGroup<$T>.',
    );
    _choice = widgets.RadioGroup.maybeOf<T>(context);
    _list();
  }

  @override
  void didUpdateWidget(Radio<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _list();
  }

  void _list() {
    registry = enabled ? _choice : null;
    if (enabled) {
      _group?.radios[focusNode] = widget.value;
    } else {
      _group?.radios.remove(focusNode);
    }
  }

  @override
  void dispose() {
    _group?.radios.remove(focusNode);
    registry = null;
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final colors = ids.colors;
    final group = _group!;
    final field = _field;
    final size = widget.size ?? group.size ?? field?.size ?? IdsSize.standard;
    final variant = widget.variant ?? group.variant ?? RadioVariant.outline;
    final invalid = group.invalid || (field?.invalid ?? false);
    final checked = _choice?.groupValue == widget.value;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final duration = reduced ? Duration.zero : IdsMotion.fast;
    final apple =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
    final ring = invalid
        ? colors.borderDangerStrong
        : colors.borderPrimaryStrong;
    final fill = invalid ? colors.bgDangerSolid : colors.bgPrimarySolid;
    final onFill = invalid
        ? colors.textOnDangerSolid
        : colors.textOnPrimarySolid;
    final outline = variant == RadioVariant.outline;
    final dimension = ids.dimension(_sizes[size]!);
    final dotSize = ids.dimension(_dotSizes[size]!);

    Color background(InteractiveState state) {
      if (checked) return fill;
      final rest = outline
          ? ids.componentColors.bgControlOutline
          : colors.bgNeutralSoft;
      if (outline || !state.hovered) return rest;
      return Color.lerp(rest, colors.textNeutralStrong, IdsStateOpacity.hover)!;
    }

    Color edge(InteractiveState state) {
      if (checked) return fill;
      if (state.focusVisible || invalid) return ring;
      if (state.hovered) return colors.textNeutral;
      return outline
          ? ids.componentColors.borderControlOutline
          : colors.bgNeutralSoft.withValues(alpha: 0);
    }

    Widget circle(InteractiveState state) => SizedBox.square(
      dimension: dimension,
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.fastOutSlowIn,
        decoration: ShapeDecoration(
          color: background(state),
          shape: CircleBorder(side: BorderSide(color: edge(state))),
          shadows: [
            if (state.focusVisible)
              BoxShadow(
                color: ring.withValues(alpha: ring.a * _ringAlpha),
                spreadRadius: _ringWidth,
              ),
          ],
        ),
        child: Center(
          child: AnimatedOpacity(
            opacity: checked ? 1 : 0,
            duration: duration,
            curve: Curves.fastOutSlowIn,
            child: AnimatedScale(
              scale: checked ? 1 : _uncheckedScale,
              duration: duration,
              curve: Curves.fastOutSlowIn,
              child: SizedBox.square(
                dimension: dotSize,
                child: IconTheme.merge(
                  data: IconThemeData(color: onFill, size: dotSize),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: onFill),
                    child:
                        widget.indicator ??
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: onFill,
                            shape: BoxShape.circle,
                          ),
                        ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final label = widget.label;
    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: checked,
        selected: apple ? checked : null,
        hint: apple && !checked
            ? Localizations.of<WidgetsLocalizations>(
                context,
                WidgetsLocalizations,
              )?.radioButtonUnselectedLabel
            : null,
        enabled: enabled,
        validationResult: invalid
            ? SemanticsValidationResult.invalid
            : SemanticsValidationResult.none,
        label: widget.semanticLabel,
        child: MouseRegion(
          cursor: enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.forbidden,
          child: Interactive(
            focusNode: focusNode,
            disabled: !enabled,
            onPressed: () => _choice?.onChanged(widget.value),
            builder: (context, state) => Opacity(
              opacity: enabled || (field?.disabled ?? false)
                  ? 1
                  : _disabledOpacity,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: ids.dimension(_gaps[size]!),
                children: [
                  circle(state),
                  if (label != null)
                    Flexible(
                      child: ExcludeSemantics(
                        excluding: widget.semanticLabel != null,
                        child: DefaultTextStyle(
                          style: ids.textStyle(
                            size == IdsSize.standard
                                ? IdsTypography.bodyB3Regular
                                : IdsTypography.captionC1Regular,
                            color: colors.textNeutralStrong,
                          ),
                          child: label,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
