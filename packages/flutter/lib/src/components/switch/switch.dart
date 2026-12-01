import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../../../theme/ids_provider.dart';
import '../../../tokens/ids_enums.dart';
import '../../../tokens/ids_motion.dart';
import '../../interaction/control_surface.dart';
import '../../interaction/control_tokens.dart';
import '../../interaction/interactive.dart';
import '../field/field.dart';

typedef SwitchState = ({
  bool checked,
  bool disabled,
  bool readOnly,
  bool required,
  bool invalid,
  bool hovered,
  bool active,
  bool focused,
  bool focusVisible,
});

class Switch extends StatefulWidget {
  const Switch({
    super.key,
    this.checked,
    this.defaultChecked,
    this.onCheckedChange,
    this.onSaved,
    this.validator,
    this.size,
    this.disabled = false,
    this.readOnly = false,
    this.required = false,
    this.invalid = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.child,
    this.builder,
    this.style,
  }) : assert(checked == null || defaultChecked == null),
       assert(child == null || builder == null);

  final bool? checked;
  final bool? defaultChecked;
  final ValueChanged<bool>? onCheckedChange;
  final FormFieldSetter<bool>? onSaved;
  final FormFieldValidator<bool>? validator;
  final IdsSize? size;
  final bool disabled;
  final bool readOnly;
  final bool required;
  final bool invalid;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;
  final Widget? child;
  final Widget Function(BuildContext context, SwitchState state)? builder;
  final ShapeDecoration Function(SwitchState state, ShapeDecoration base)?
  style;

  @override
  State<Switch> createState() => _SwitchState();
}

class _SwitchState extends State<Switch> {
  final _form = GlobalKey<FormFieldState<bool>>();
  late final _localFocus = FocusNode();
  FieldControlBinding? _fieldControl;

  FocusNode get _focus => widget.focusNode ?? _localFocus;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fieldControl = bindFieldControl(context, _focus, _fieldControl);
  }

  @override
  void didUpdateWidget(Switch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      _fieldControl = bindFieldControl(context, _focus, _fieldControl);
    }
    if (widget.checked != oldWidget.checked &&
        _form.currentState?.hasError == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final field = _form.currentState;
        if (mounted && field != null && field.hasError) field.validate();
      });
    }
  }

  @override
  void dispose() {
    _fieldControl?.dispose();
    _localFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = IdsProvider.of(context);
    final theme = scope.resolved;
    final colors = theme.colors;
    final field = Field.maybeOf(context);
    final disabled = widget.disabled || (field?.disabled ?? false);
    final required = widget.required || (field?.required ?? false);
    final tiny = (widget.size ?? field?.size) == IdsSize.tiny;
    final trackSize = Size(
      theme.dimension(tiny ? 28 : 36),
      theme.dimension(tiny ? 16 : 20),
    );
    final padding = theme.dimension(2);
    final reducedMotion =
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
    final duration = reducedMotion ? Duration.zero : IdsMotion.fast;
    final label = widget.semanticLabel ?? Field.controlLabelOf(context);

    return FormField<bool>(
      key: _form,
      initialValue: widget.checked ?? widget.defaultChecked ?? false,
      enabled: !disabled,
      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
      onSaved: widget.onSaved == null
          ? null
          : (value) => widget.onSaved!(widget.checked ?? value ?? false),
      validator: (value) {
        if (disabled) return null;
        final checked = widget.checked ?? value ?? false;
        if (required && !checked) return scope.messages.checkboxRequired;
        return widget.validator?.call(checked);
      },
      builder: (form) {
        final checked = widget.checked ?? form.value ?? false;
        final invalid =
            widget.invalid || (field?.invalid ?? false) || form.hasError;
        _fieldControl?.setInvalid(
          !disabled && (form.hasError || widget.invalid),
        );
        final accent = invalid ? colors.bgDangerSolid : colors.bgPrimarySolid;
        final onAccent = invalid
            ? colors.textOnDangerSolid
            : colors.textOnPrimarySolid;
        final ring = invalid
            ? colors.borderDangerStrong
            : colors.borderPrimaryStrong;
        final readOnly = widget.readOnly;

        void toggle() {
          final next = !checked;
          form.didChange(next);
          widget.onCheckedChange?.call(next);
        }

        final activate = readOnly ? null : toggle;

        return Semantics(
          container: true,
          toggled: checked,
          enabled: !disabled,
          readOnly: readOnly,
          onTap: disabled ? null : activate,
          validationResult: invalid
              ? SemanticsValidationResult.invalid
              : SemanticsValidationResult.none,
          label: label,
          child: Interactive(
            focusNode: _focus,
            autofocus: widget.autofocus,
            activateOnEnter: false,
            excludePointerSemantics: true,
            disabled: disabled,
            onPressed: activate,
            builder: (context, interaction) {
              final state = (
                checked: checked,
                disabled: disabled,
                readOnly: readOnly,
                required: required,
                invalid: invalid,
                hovered: interaction.hovered,
                active: interaction.active,
                focused: interaction.focused,
                focusVisible: interaction.focusVisible,
              );
              final decoration = ShapeDecoration(
                color: checked ? accent : colors.borderNeutral,
                shape: theme.shape(radius: trackSize.height / 2),
                shadows: controlShadowXs,
              );
              final styled =
                  widget.style?.call(state, decoration) ?? decoration;
              final thumb =
                  widget.child ??
                  widget.builder?.call(context, state) ??
                  const SwitchThumb();
              return MouseRegion(
                cursor: disabled
                    ? SystemMouseCursors.forbidden
                    : SystemMouseCursors.click,
                child: Opacity(
                  opacity: disabled && !(field?.disabled ?? false) ? .5 : 1,
                  child: TweenAnimationBuilder<Color?>(
                    tween: ColorTween(
                      end: ring.withValues(
                        alpha: interaction.focusVisible ? .4 : 0,
                      ),
                    ),
                    duration: duration,
                    builder: (context, color, child) => CustomPaint(
                      foregroundPainter: ControlFocusRing(
                        styled.shape,
                        color!,
                        direction: Directionality.of(context),
                      ),
                      child: child,
                    ),
                    child: AnimatedContainer(
                      width: trackSize.width,
                      height: trackSize.height,
                      padding: EdgeInsets.all(padding),
                      duration: duration,
                      decoration: styled,
                      foregroundDecoration: ShapeDecoration(
                        shape: theme.shape(
                          radius: trackSize.height / 2,
                          side: BorderSide(
                            color: interaction.focusVisible
                                ? ring
                                : const Color(0x00000000),
                          ),
                        ),
                      ),
                      child: _SwitchScope(
                        state: state,
                        duration: duration,
                        diameter: trackSize.height - padding * 2,
                        thumbColor: checked
                            ? onAccent
                            : theme.componentColors.bgSwitchThumb,
                        iconColor: checked ? accent : colors.textNeutral,
                        child: AnimatedAlign(
                          duration: duration,
                          alignment: checked
                              ? AlignmentDirectional.centerEnd
                              : AlignmentDirectional.centerStart,
                          child: thumb,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class SwitchThumb extends StatelessWidget {
  const SwitchThumb({super.key, this.child, this.builder})
    : assert(child == null || builder == null);

  final Widget? child;
  final Widget? Function(BuildContext context, SwitchState state)? builder;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_SwitchScope>();
    assert(scope != null, 'SwitchThumb must be rendered inside a Switch.');
    final content = child ?? builder?.call(context, scope!.state);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: scope!.duration,
          width: scope.diameter,
          height: scope.diameter,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: scope.thumbColor,
            shape: const CircleBorder(),
            shadows: controlShadowSm,
          ),
          child: content == null
              ? null
              : IconTheme(
                  data: IconThemeData(
                    size: scope.diameter * .75,
                    color: scope.iconColor,
                  ),
                  child: content,
                ),
        ),
      ),
    );
  }
}

class _SwitchScope extends InheritedWidget {
  const _SwitchScope({
    required this.state,
    required this.duration,
    required this.diameter,
    required this.thumbColor,
    required this.iconColor,
    required super.child,
  });

  final SwitchState state;
  final Duration duration;
  final double diameter;
  final Color thumbColor;
  final Color iconColor;

  @override
  bool updateShouldNotify(_SwitchScope old) =>
      state != old.state ||
      duration != old.duration ||
      diameter != old.diameter ||
      thumbColor != old.thumbColor ||
      iconColor != old.iconColor;
}
