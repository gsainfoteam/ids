import 'package:flutter/material.dart' show Icons;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../theme/ids_provider.dart';
import '../../../tokens/ids_color_roles.dart';
import '../../../tokens/ids_enums.dart';
import '../../../tokens/ids_motion.dart';
import '../../../tokens/ids_typography.dart';
import '../../color/palette_scales.dart';
import '../../interaction/control_surface.dart';
import '../../interaction/interactive.dart';

typedef ChipState = ({
  bool hovered,
  bool active,
  bool focused,
  bool focusVisible,
  bool disabled,
  bool selected,
  bool removable,
  bool interactive,
});

class Chip extends StatefulWidget {
  const Chip({
    super.key,
    this.variant = IdsVariant.soft,
    this.colorScheme = IdsColorScheme.neutral,
    this.size = IdsSize.standard,
    this.selected,
    this.defaultSelected,
    this.onSelectedChange,
    this.onPressed,
    this.onRemove,
    this.disabled = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.children = const [],
  }) : assert(selected == null || defaultSelected == null),
       assert(
         variant == IdsVariant.solid ||
             variant == IdsVariant.soft ||
             variant == IdsVariant.outline,
       );

  final IdsVariant variant;
  final IdsColorScheme colorScheme;
  final IdsSize size;
  final bool? selected;
  final bool? defaultSelected;
  final ValueChanged<bool>? onSelectedChange;
  final VoidCallback? onPressed;
  final VoidCallback? onRemove;
  final bool disabled;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;
  final List<Widget> children;

  @override
  State<Chip> createState() => _ChipState();
}

class _ChipState extends State<Chip> {
  late bool _selected = widget.selected ?? widget.defaultSelected ?? false;

  bool get _selectable =>
      widget.selected != null ||
      widget.defaultSelected != null ||
      widget.onSelectedChange != null;
  bool get _isSelected => widget.selected ?? _selected;
  bool get _interactive => _selectable || widget.onPressed != null;
  bool get _removable => widget.onRemove != null;

  void _press() {
    if (_selectable) {
      final next = !_isSelected;
      if (widget.selected == null) setState(() => _selected = next);
      widget.onSelectedChange?.call(next);
    }
    widget.onPressed?.call();
  }

  void _remove() {
    if (!widget.disabled) widget.onRemove?.call();
  }

  KeyEventResult _removeOnKey(FocusNode _, KeyEvent event) {
    if (!_removable || widget.disabled || event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key != LogicalKeyboardKey.backspace &&
        key != LogicalKeyboardKey.delete) {
      return KeyEventResult.ignored;
    }
    _remove();
    return KeyEventResult.handled;
  }

  List<Widget> _arranged() {
    final arranged = <Widget>[
      for (final child in widget.children)
        if (child is ChipIcon || child is ChipLabel || child is ChipClose)
          child
        else
          ChipLabel(child: child),
    ];
    if (_removable && !arranged.any((child) => child is ChipClose)) {
      arranged.add(const ChipClose());
    }
    return arranged;
  }

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final theme = ids.resolved;
    final colors = theme.colors;
    final tiny = widget.size == IdsSize.tiny;
    final scheme = widget.colorScheme;
    final roles = controlColors(colors, scheme);
    final children = _arranged();
    final dot = children.isEmpty;
    final interactive = _interactive;
    final selected = _isSelected;
    final reducedMotion =
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
    final duration = reducedMotion ? Duration.zero : IdsMotion.fast;
    final endsWithClose = children.isNotEmpty && children.last is ChipClose;

    Widget surface(InteractiveState interaction) {
      final solid = selected || widget.variant == IdsVariant.solid;
      final base = solid
          ? roles.fill
          : widget.variant == IdsVariant.soft
          ? roles.soft
          : const Color(0x00000000);
      final layer = solid
          ? fillLayer
          : scheme == IdsColorScheme.neutral
          ? contentLayer(
              widget.variant == IdsVariant.soft ? roles.onSoft : roles.quiet,
            )
          : tintLayer(roles.fill);
      final opacity = !interactive
          ? 0.0
          : interaction.active
          ? layer.opacities.last
          : interaction.hovered
          ? layer.opacities.first
          : 0.0;
      final background = opacity == 0
          ? base
          : base.a == 0
          ? layer.color.withValues(alpha: opacity)
          : withStateLayer(base, layer.color, opacity);
      final foreground = solid
          ? roles.onFill
          : widget.variant == IdsVariant.soft
          ? roles.onSoft
          : scheme == IdsColorScheme.neutral
          ? colors.textNeutralStrong
          : colors['text-${scheme.name}'];
      final outline = widget.variant == IdsVariant.outline && !selected;
      final shape = StadiumBorder(
        side: outline
            ? BorderSide(color: colors.borderNeutral)
            : BorderSide.none,
      );
      final ring = roles.ring;
      final state = (
        hovered: interaction.hovered,
        active: interaction.active,
        focused: interaction.focused,
        focusVisible: interaction.focusVisible,
        disabled: widget.disabled,
        selected: selected,
        removable: _removable,
        interactive: interactive,
      );
      final content = dot
          ? SizedBox.square(dimension: theme.dimension(tiny ? 8 : 10))
          : Padding(
              padding: EdgeInsetsDirectional.only(
                start: theme.dimension(tiny ? 6 : 8),
                end: theme.dimension(
                  endsWithClose ? (tiny ? 2 : 4) : (tiny ? 6 : 8),
                ),
              ),
              child: SizedBox(
                height: theme.dimension(tiny ? 18 : 22),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: theme.dimension(tiny ? 2 : 4),
                  children: children,
                ),
              ),
            );
      return Opacity(
        opacity: widget.disabled ? .5 : 1,
        child: CustomPaint(
          foregroundPainter: ControlFocusRing(
            shape,
            ring.withValues(alpha: interaction.focusVisible ? .4 : 0),
            direction: Directionality.of(context),
          ),
          child: AnimatedContainer(
            duration: duration,
            decoration: ShapeDecoration(color: background, shape: shape),
            child: _ChipScope(
              state: state,
              scheme: scheme,
              tiny: tiny,
              rootIsButton: interactive,
              disabled: widget.disabled,
              foreground: foreground,
              semanticLabel: widget.semanticLabel,
              remove: _remove,
              child: DefaultTextStyle(
                style: theme.textStyle(
                  tiny
                      ? IdsTypography.captionC2Medium
                      : IdsTypography.captionC1Medium,
                  color: foreground,
                ),
                child: IconTheme(
                  data: IconThemeData(
                    size: theme.dimension(tiny ? 12 : 14),
                    color: foreground,
                  ),
                  child: content,
                ),
              ),
            ),
          ),
        ),
      );
    }

    final Widget root = Interactive(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      disabled: widget.disabled || !interactive,
      focusableWhenDisabled: false,
      onPressed: interactive ? _press : null,
      builder: (context, state) =>
          surface(interactive ? state : const InteractiveState()),
    );

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _removeOnKey,
      child: MouseRegion(
        cursor: interactive
            ? widget.disabled
                  ? SystemMouseCursors.forbidden
                  : SystemMouseCursors.click
            : MouseCursor.defer,
        child: Semantics(
          container: dot,
          button: interactive,
          toggled: _selectable ? selected : null,
          enabled: interactive ? !widget.disabled : null,
          label: dot ? widget.semanticLabel : null,
          image: dot && widget.semanticLabel != null,
          child: root,
        ),
      ),
    );
  }
}

class ChipIcon extends StatelessWidget {
  const ChipIcon({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    _ChipScope.of(context, 'ChipIcon');
    return ExcludeSemantics(child: child);
  }
}

class ChipLabel extends StatelessWidget {
  const ChipLabel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    _ChipScope.of(context, 'ChipLabel');
    return Flexible(
      child: DefaultTextStyle.merge(
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        softWrap: false,
        child: child,
      ),
    );
  }
}

class ChipClose extends StatelessWidget {
  const ChipClose({super.key, this.icon});

  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final scope = _ChipScope.of(context, 'ChipClose');
    final ids = IdsProvider.of(context);
    final theme = ids.resolved;
    final size = theme.dimension(scope.tiny ? 14 : 16);
    final label = scope.semanticLabel == null
        ? ids.messages.commonRemove
        : ids.messages.commonRemoveItem(label: scope.semanticLabel!);
    final glyph = IconTheme.merge(
      data: IconThemeData(size: theme.dimension(scope.tiny ? 11 : 13)),
      child: icon ?? const Icon(Icons.close),
    );

    if (scope.rootIsButton) {
      return ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: scope.disabled ? null : scope.remove,
          child: Opacity(
            opacity: .6,
            child: SizedBox.square(
              dimension: size,
              child: Center(child: glyph),
            ),
          ),
        ),
      );
    }
    return Semantics(
      container: true,
      button: true,
      enabled: !scope.disabled,
      label: label,
      excludeSemantics: true,
      onTap: scope.disabled ? null : scope.remove,
      child: Interactive(
        disabled: scope.disabled,
        onPressed: scope.disabled ? null : scope.remove,
        builder: (context, state) {
          final layer = state.active
              ? IdsStateOpacity.press
              : state.hovered
              ? IdsStateOpacity.hover
              : 0.0;
          return CustomPaint(
            foregroundPainter: ControlFocusRing(
              const CircleBorder(),
              scope.foreground.withValues(alpha: state.focusVisible ? .4 : 0),
            ),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: scope.foreground.withValues(alpha: layer),
                shape: const CircleBorder(),
              ),
              child: Opacity(
                opacity: .6,
                child: SizedBox.square(
                  dimension: size,
                  child: Center(child: glyph),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ChipScope extends InheritedWidget {
  const _ChipScope({
    required this.state,
    required this.scheme,
    required this.tiny,
    required this.rootIsButton,
    required this.disabled,
    required this.foreground,
    required this.semanticLabel,
    required this.remove,
    required super.child,
  });

  final ChipState state;
  final IdsColorScheme scheme;
  final bool tiny;
  final bool rootIsButton;
  final bool disabled;
  final Color foreground;
  final String? semanticLabel;
  final VoidCallback remove;

  static _ChipScope of(BuildContext context, String part) {
    final scope = context.dependOnInheritedWidgetOfExactType<_ChipScope>();
    assert(scope != null, '$part must be rendered inside a Chip.');
    return scope!;
  }

  @override
  bool updateShouldNotify(_ChipScope old) =>
      state != old.state ||
      scheme != old.scheme ||
      tiny != old.tiny ||
      rootIsButton != old.rootIsButton ||
      disabled != old.disabled ||
      foreground != old.foreground ||
      semanticLabel != old.semanticLabel;
}
