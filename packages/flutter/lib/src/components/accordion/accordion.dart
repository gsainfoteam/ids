import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Icons;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../theme/ids_provider.dart';
import '../../../tokens/ids_color_roles.dart';
import '../../../tokens/ids_enums.dart';
import '../../../tokens/ids_motion.dart';
import '../../../tokens/ids_typography.dart';
import '../../interaction/interactive.dart';
import '../../interaction/pressable_surface.dart';

enum AccordionVariant { outline, soft, ghost }

enum AccordionIndicatorPlacement { start, end }

class Accordion<T> extends StatefulWidget {
  Accordion({
    super.key,
    required T? value,
    required ValueChanged<T?>? onChanged,
    this.collapsible = true,
    this.variant = AccordionVariant.outline,
    this.size = IdsSize.standard,
    this.disabled = false,
    required this.children,
  }) : _open = [?value],
       _multiple = false,
       _onChanged = onChanged == null
           ? null
           : ((open) => onChanged(open.firstOrNull));

  const Accordion.multiple({
    super.key,
    required List<T> values,
    required ValueChanged<List<T>>? onChanged,
    this.variant = AccordionVariant.outline,
    this.size = IdsSize.standard,
    this.disabled = false,
    required this.children,
  }) : _open = values,
       _multiple = true,
       collapsible = true,
       _onChanged = onChanged;

  final List<T> _open;
  final bool _multiple;
  final ValueChanged<List<T>>? _onChanged;
  final bool collapsible;
  final AccordionVariant variant;
  final IdsSize size;
  final bool disabled;
  final List<AccordionItem<T>> children;

  @override
  State<Accordion<T>> createState() => _AccordionState<T>();
}

class _AccordionState<T> extends State<Accordion<T>> {
  static const _gaps = {
    AccordionVariant.soft: 8.0,
    AccordionVariant.ghost: 4.0,
  };

  final _triggers = <FocusNode>[];

  @override
  void initState() {
    super.initState();
    _warn(null);
  }

  @override
  void didUpdateWidget(Accordion<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _warn(oldWidget);
  }

  void _warn(Accordion<T>? old) {
    if (!kDebugMode) return;
    final values = [for (final item in widget.children) item.value];
    final repeated = values
        .where((value) => values.indexOf(value) != values.lastIndexOf(value))
        .toSet();
    if (repeated.isEmpty) return;
    final before = old == null
        ? const <Object?>[]
        : [for (final item in old.children) item.value];
    if (listEquals(values, before)) return;
    for (final value in repeated) {
      debugPrint('[IDS] Accordion: two items share the value $value.');
    }
  }

  void _toggle(T item) {
    final open = widget._open;
    final isOpen = open.contains(item);
    final List<T> next;
    if (widget._multiple) {
      next = isOpen
          ? [...open.where((entry) => entry != item)]
          : [...open, item];
    } else if (isOpen) {
      if (!widget.collapsible) return;
      next = [];
    } else {
      next = [item];
    }
    widget._onChanged?.call(next);
  }

  KeyEventResult _move(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final enabled = ReadingOrderTraversalPolicy.sort([
      for (final trigger in _triggers)
        if (trigger.canRequestFocus) trigger,
    ]).toList();
    final index = enabled.indexWhere((trigger) => trigger.hasPrimaryFocus);
    if (index < 0) return KeyEventResult.ignored;
    final count = enabled.length;
    final target = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown => (index + 1) % count,
      LogicalKeyboardKey.arrowUp => (index - 1 + count) % count,
      LogicalKeyboardKey.home => 0,
      LogicalKeyboardKey.end => count - 1,
      _ => null,
    };
    if (target == null) return KeyEventResult.ignored;
    enabled[target].requestFocus();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final items = widget.children;
    final outline = widget.variant == AccordionVariant.outline;
    return _AccordionScope(
      open: List.of(widget._open),
      variant: widget.variant,
      size: widget.size,
      disabled: widget.disabled || widget._onChanged == null,
      collapsible: widget.collapsible,
      triggers: _triggers,
      toggle: (item) => _toggle(item as T),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _move,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (index, item) in items.indexed) ...[
              if (index > 0)
                SizedBox(
                  height: outline ? 1 : ids.dimension(_gaps[widget.variant]!),
                  child: outline
                      ? ColoredBox(color: ids.colors.borderNeutral)
                      : null,
                ),
              item,
            ],
          ],
        ),
      ),
    );
  }
}

class _AccordionScope extends InheritedWidget {
  const _AccordionScope({
    required this.open,
    required this.variant,
    required this.size,
    required this.disabled,
    required this.collapsible,
    required this.triggers,
    required this.toggle,
    required super.child,
  });

  final List<Object?> open;
  final AccordionVariant variant;
  final IdsSize size;
  final bool disabled;
  final bool collapsible;
  final List<FocusNode> triggers;
  final ValueChanged<Object?> toggle;

  static _AccordionScope of(BuildContext context, String part) {
    final scope = context.dependOnInheritedWidgetOfExactType<_AccordionScope>();
    assert(scope != null, '$part must be rendered inside an Accordion.');
    return scope!;
  }

  @override
  bool updateShouldNotify(_AccordionScope old) =>
      !listEquals(open, old.open) ||
      variant != old.variant ||
      size != old.size ||
      disabled != old.disabled ||
      collapsible != old.collapsible;
}

class _ItemLink {
  FocusNode? trigger;

  String get id => 'ids-accordion-content-${identityHashCode(this)}';
}

class _OpenItem extends InheritedWidget {
  const _OpenItem({
    required this.value,
    required this.open,
    required this.disabled,
    required this.locked,
    required this.link,
    required this.title,
    required super.child,
  });

  final Object? value;
  final bool open;
  final bool disabled;
  final bool locked;
  final _ItemLink link;
  final String? title;

  static _OpenItem of(BuildContext context, String part) {
    final item = context.dependOnInheritedWidgetOfExactType<_OpenItem>();
    assert(item != null, '$part must be rendered inside an AccordionItem.');
    return item!;
  }

  @override
  bool updateShouldNotify(_OpenItem old) =>
      value != old.value ||
      open != old.open ||
      disabled != old.disabled ||
      locked != old.locked ||
      title != old.title;
}

class AccordionItem<T> extends StatefulWidget {
  const AccordionItem({
    super.key,
    required this.value,
    this.disabled = false,
    required this.children,
  });

  final T value;
  final bool disabled;
  final List<Widget> children;

  @override
  State<AccordionItem<T>> createState() => _AccordionItemState<T>();
}

class _AccordionItemState<T> extends State<AccordionItem<T>> {
  static const _softPadding = 4.0;

  final _link = _ItemLink();

  @override
  Widget build(BuildContext context) {
    final root = _AccordionScope.of(context, 'AccordionItem');
    final ids = IdsProvider.of(context);
    final open = root.open.contains(widget.value);
    final content = _OpenItem(
      value: widget.value,
      open: open,
      disabled: widget.disabled || root.disabled,
      locked: open && !root.collapsible,
      link: _link,
      title: [
        for (final child in widget.children)
          if (child case AccordionTrigger(
            child: Text(textSpan: null, :final data),
          ))
            data,
      ].firstOrNull,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: widget.children,
      ),
    );
    final soft = root.variant == AccordionVariant.soft;
    return DecoratedBox(
      decoration: soft
          ? ShapeDecoration(
              color: ids.colors.bgBlock,
              shape: ids.shape(
                radius: ids.radius.standard + ids.dimension(_softPadding),
              ),
            )
          : const BoxDecoration(),
      child: Padding(
        padding: EdgeInsets.all(soft ? ids.dimension(_softPadding) : 0),
        child: content,
      ),
    );
  }
}

class AccordionTrigger extends StatefulWidget {
  const AccordionTrigger({
    super.key,
    this.headingLevel = 3,
    this.indicatorPlacement = AccordionIndicatorPlacement.end,
    this.indicatorBuilder,
    required this.child,
  });

  final int headingLevel;
  final AccordionIndicatorPlacement indicatorPlacement;
  final Widget Function(BuildContext context, bool open)? indicatorBuilder;
  final Widget child;

  @override
  State<AccordionTrigger> createState() => _AccordionTriggerState();
}

class _AccordionTriggerState extends State<AccordionTrigger> {
  static const _paddingsY = {
    (AccordionVariant.outline, IdsSize.standard): 16.0,
    (AccordionVariant.outline, IdsSize.tiny): 12.0,
    (AccordionVariant.soft, IdsSize.standard): 12.0,
    (AccordionVariant.soft, IdsSize.tiny): 8.0,
    (AccordionVariant.ghost, IdsSize.standard): 10.0,
    (AccordionVariant.ghost, IdsSize.tiny): 6.0,
  };
  static const _paddingX = 12.0;
  static const _gap = 8.0;
  static const _icon = 16.0;
  static const _disabledOpacity = 0.5;
  static const _underlineDrop = 4.0;
  static const _underlineThickness = 1.0;
  static const _easeOut = Cubic(0, 0, 0.2, 1);

  final _node = FocusNode();
  List<FocusNode>? _list;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final triggers = _AccordionScope.of(context, 'AccordionTrigger').triggers;
    if (!identical(triggers, _list)) {
      _list?.remove(_node);
      _list = triggers..add(_node);
    }
  }

  @override
  void dispose() {
    _list?.remove(_node);
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final colors = ids.colors;
    final root = _AccordionScope.of(context, 'AccordionTrigger');
    final item = _OpenItem.of(context, 'AccordionTrigger');
    item.link.trigger = _node;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final outline = root.variant == AccordionVariant.outline;
    final standard = root.size == IdsSize.standard;
    final style = ids.textStyle(
      standard ? IdsTypography.bodyB3Medium : IdsTypography.captionC1Medium,
      color: colors.textNeutralStrong,
    );

    final trigger = Semantics(
      container: true,
      button: true,
      header: !kIsWeb,
      headingLevel: kIsWeb ? null : widget.headingLevel,
      expanded: item.open,
      enabled: !item.disabled && !item.locked,
      controlsNodes: {item.link.id},
      child: MouseRegion(
        cursor: item.disabled
            ? SystemMouseCursors.forbidden
            : item.locked
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        child: Interactive(
          focusNode: _node,
          disabled: item.disabled,
          onPressed: () => root.toggle(item.value),
          builder: (context, state) {
            final leading =
                widget.indicatorPlacement == AccordionIndicatorPlacement.start;
            final underlined = outline && state.hovered;
            final title = widget.child;
            final plainTitle = title is Text && title.textSpan == null;
            final indicator = SizedBox(
              height:
                  MediaQuery.textScalerOf(context).scale(style.fontSize!) *
                  style.height!,
              child: ExcludeSemantics(
                child: IconTheme.merge(
                  data: IconThemeData(
                    size: ids.dimension(_icon),
                    color: colors.textNeutral,
                  ),
                  child: AnimatedRotation(
                    key: ValueKey(reduced),
                    turns: item.open ? 0.5 : 0,
                    duration: reduced ? Duration.zero : IdsMotion.normal,
                    curve: _easeOut,
                    child: Builder(
                      builder: (context) =>
                          widget.indicatorBuilder?.call(context, item.open) ??
                          const Icon(Icons.keyboard_arrow_down),
                    ),
                  ),
                ),
              ),
            );
            final layer = outline
                ? null
                : state.active
                ? IdsStateOpacity.press
                : state.hovered
                ? IdsStateOpacity.hover
                : null;
            return Opacity(
              opacity: item.disabled ? _disabledOpacity : 1,
              child: AnimatedContainer(
                duration: reduced ? Duration.zero : IdsMotion.fast,
                curve: Curves.fastOutSlowIn,
                padding: EdgeInsets.symmetric(
                  horizontal: outline ? 0 : ids.dimension(_paddingX),
                  vertical: ids.dimension(
                    _paddingsY[(root.variant, root.size)]!,
                  ),
                ),
                decoration: ShapeDecoration(
                  color: layer == null
                      ? colors.textNeutralStrong.withValues(alpha: 0)
                      : colors.textNeutralStrong.withValues(
                          alpha: colors.textNeutralStrong.a * layer,
                        ),
                  shape: ids.shape(
                    radius: ids.radius.standard,
                    side: FocusRing.around(colors, state),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: ids.dimension(_gap),
                  children: [
                    if (leading) indicator,
                    Expanded(
                      child: DefaultTextStyle(
                        style: style.copyWith(
                          decoration: underlined && !plainTitle
                              ? TextDecoration.underline
                              : TextDecoration.none,
                        ),
                        child: IconTheme.merge(
                          data: IconThemeData(color: style.color),
                          child: _LoweredUnderline(
                            color: underlined && plainTitle
                                ? style.color
                                : null,
                            drop: ids.dimension(_underlineDrop),
                            thickness: ids.dimension(_underlineThickness),
                            child: widget.child,
                          ),
                        ),
                      ),
                    ),
                    if (!leading) indicator,
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
    if (!kIsWeb) return trigger;
    return Semantics(
      container: true,
      header: true,
      headingLevel: widget.headingLevel,
      child: trigger,
    );
  }
}

class _LoweredUnderline extends SingleChildRenderObjectWidget {
  const _LoweredUnderline({
    required this.color,
    required this.drop,
    required this.thickness,
    super.child,
  });

  final Color? color;
  final double drop;
  final double thickness;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLoweredUnderline(color, drop, thickness);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderLoweredUnderline renderObject,
  ) => renderObject
    ..color = color
    ..drop = drop
    ..thickness = thickness;
}

class _RenderLoweredUnderline extends RenderProxyBox {
  _RenderLoweredUnderline(this._color, this._drop, this._thickness);

  Color? _color;
  set color(Color? value) {
    if (value == _color) return;
    _color = value;
    markNeedsPaint();
  }

  double _drop;
  set drop(double value) {
    if (value == _drop) return;
    _drop = value;
    markNeedsPaint();
  }

  double _thickness;
  set thickness(double value) {
    if (value == _thickness) return;
    _thickness = value;
    markNeedsPaint();
  }

  double? _firstBaseline;

  @override
  void performLayout() {
    super.performLayout();
    _firstBaseline = child?.getDistanceToBaseline(TextBaseline.alphabetic);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final color = _color;
    RenderObject? laidOut = child;
    while (laidOut is RenderProxyBox) {
      laidOut = laidOut.child;
    }
    if (color == null || laidOut is! RenderParagraph) return;
    final firstBaseline = _firstBaseline;
    final lines = laidOut.getBoxesForSelection(
      TextSelection(
        baseOffset: 0,
        extentOffset: laidOut.text.toPlainText().length,
      ),
    );
    if (firstBaseline == null || lines.isEmpty) return;
    final ascent = firstBaseline - lines.first.top;
    final paint = Paint()..color = color;
    for (final line in lines) {
      final top = offset.dy + line.top + ascent + _drop;
      context.canvas.drawRect(
        Rect.fromLTRB(
          offset.dx + line.left,
          top,
          offset.dx + line.right,
          top + _thickness,
        ),
        paint,
      );
    }
  }
}

class AccordionContent extends StatefulWidget {
  const AccordionContent({super.key, required this.child});

  final Widget child;

  @override
  State<AccordionContent> createState() => _AccordionContentState();
}

class _AccordionContentState extends State<AccordionContent>
    with SingleTickerProviderStateMixin {
  static const _paddingsBottom = {
    (AccordionVariant.outline, IdsSize.standard): 16.0,
    (AccordionVariant.outline, IdsSize.tiny): 12.0,
    (AccordionVariant.soft, IdsSize.standard): 12.0,
    (AccordionVariant.soft, IdsSize.tiny): 8.0,
    (AccordionVariant.ghost, IdsSize.standard): 12.0,
    (AccordionVariant.ghost, IdsSize.tiny): 8.0,
  };
  static const _paddingX = 12.0;
  static const _easeOut = Cubic(0, 0, 0.2, 1);

  late final _controller = AnimationController(
    vsync: this,
    duration: IdsMotion.normal,
  )..addStatusListener((_) => setState(() {}));
  late final _height = CurvedAnimation(
    parent: _controller,
    curve: _easeOut,
    reverseCurve: _easeOut.flipped,
  );
  bool? _open;

  final _inside = FocusNode(canRequestFocus: false, skipTraversal: true);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final item = _OpenItem.of(context, 'AccordionContent');
    final open = item.open;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_open == true && !open && _inside.hasFocus) {
      item.link.trigger?.requestFocus();
    }
    if (_open == null || reduced) {
      _controller.value = open ? 1 : 0;
    } else if (open != _open) {
      open ? _controller.forward() : _controller.reverse();
    }
    _open = open;
  }

  @override
  void dispose() {
    _inside.dispose();
    _height.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final root = _AccordionScope.of(context, 'AccordionContent');
    final item = _OpenItem.of(context, 'AccordionContent');
    final open = item.open;
    final outline = root.variant == AccordionVariant.outline;
    final standard = root.size == IdsSize.standard;
    final title = item.title;
    final region = title != null && open;
    return Semantics(
      identifier: item.link.id,
      container: true,
      explicitChildNodes: true,
      role: region ? SemanticsRole.region : null,
      label: region ? title : null,
      child: Focus(
        focusNode: _inside,
        child: Visibility(
          visible: !_controller.isDismissed,
          maintainState: true,
          child: IgnorePointer(
            ignoring: !open,
            child: ExcludeFocus(
              excluding: !open,
              child: ExcludeSemantics(
                excluding: !open,
                child: AnimatedBuilder(
                  animation: _height,
                  builder: (context, child) => ClipRect(
                    child: Align(
                      alignment: AlignmentDirectional.topStart,
                      heightFactor: _height.value,
                      child: child,
                    ),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        outline ? 0 : ids.dimension(_paddingX),
                        0,
                        outline ? 0 : ids.dimension(_paddingX),
                        ids.dimension(
                          _paddingsBottom[(root.variant, root.size)]!,
                        ),
                      ),
                      child: DefaultTextStyle(
                        style: ids.textStyle(
                          standard
                              ? IdsTypography.bodyB3Regular
                              : IdsTypography.captionC1Regular,
                          color: ids.colors.textNeutralStrong,
                        ),
                        child: widget.child,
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
  }
}
