import 'dart:async';
import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../theme/ids_provider.dart';
import '../../../tokens/ids_enums.dart';
import '../../interaction/interactive.dart';
import '../../layout/spaced_wrap.dart';
import '../field/field.dart';

class RatingItemState {
  const RatingItemState({
    required this.index,
    required this.fill,
    required this.value,
    required this.previewValue,
    required this.disabled,
    required this.readOnly,
    required this.invalid,
  });

  final int index;
  final double fill;
  final double value;
  final double? previewValue;
  final bool disabled;
  final bool readOnly;
  final bool invalid;

  double get itemValue => index + 1.0;
}

class Rating extends StatefulWidget {
  const Rating({
    super.key,
    required this.value,
    required this.onChanged,
    this.onHover,
    this.max = 5,
    this.step = 1,
    this.size,
    this.readOnly = false,
    this.invalid = false,
    this.required = false,
    this.getValueLabel,
    this.semanticLabel,
    this.itemBuilder,
    this.focusNode,
    this.autofocus = false,
  }) : assert(max > 0, 'Rating: max must be a positive integer.'),
       assert(step == 1 || step == 0.5, 'Rating: step must be 1 or 0.5.');

  final double value;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double?>? onHover;
  final int max;
  final double step;
  final IdsSize? size;
  final bool readOnly;
  final bool invalid;
  final bool required;
  final String Function(double value, int max)? getValueLabel;
  final String? semanticLabel;
  final Widget Function(BuildContext context, RatingItemState item)?
  itemBuilder;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<Rating> createState() => _RatingState();
}

class _RatingState extends State<Rating> {
  static const _items = {IdsSize.standard: 28.0, IdsSize.tiny: 22.0};
  static const _heights = {IdsSize.standard: 44.0, IdsSize.tiny: 32.0};
  static const _gap = 6.0;
  static const _ringWidth = 3.0;
  static const _ringAlpha = 0.4;
  static const _previewOpacity = 0.5;
  static const _disabledOpacity = 0.5;

  final _ownNode = FocusNode();
  double? _hover;
  double? _pressed;
  bool _focused = false;
  Field? _field;

  FocusNode get _node => widget.focusNode ?? _ownNode;

  bool get _enabled => widget.onChanged != null && !(_field?.disabled ?? false);

  bool get _interactive => _enabled && !widget.readOnly;

  double _normalize(double score) {
    final finite = score.isFinite ? score : 0.0;
    final clamped = finite.clamp(0, widget.max).toDouble();
    return (clamped / widget.step).round() * widget.step;
  }

  double get _current => _normalize(widget.value);

  @override
  void initState() {
    super.initState();
    _warn(null);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _field = Field.maybeOf(context);
  }

  @override
  void didUpdateWidget(Rating oldWidget) {
    super.didUpdateWidget(oldWidget);
    _warn(oldWidget);
  }

  @override
  void dispose() {
    _ownNode.dispose();
    super.dispose();
  }

  void _warn(Rating? old) {
    if (!kDebugMode) return;
    final value = widget.value;
    final outside = value.isFinite && (value < 0 || value > widget.max);
    if (outside &&
        (old == null || old.value != value || old.max != widget.max)) {
      debugPrint('[IDS] Rating: value must be between 0 and max.');
    }
    final unnamed = !widget.readOnly && widget.semanticLabel == null;
    final wasUnnamed =
        old != null && !old.readOnly && old.semanticLabel == null;
    if (unnamed && !wasUnnamed) {
      debugPrint('[IDS] Rating: add a semanticLabel so it has a name.');
    }
  }

  void _choose(double score) {
    final next = _normalize(score);
    if (!_interactive || next == _current) return;
    widget.onChanged?.call(next);
  }

  void _preview(double? score) {
    if (!_interactive || score == _hover) return;
    setState(() => _hover = score);
    widget.onHover?.call(score);
  }

  double _scoreAt(int index, Offset position, double width) {
    if (widget.step == 1) return index + 1.0;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final startHalf = rtl ? position.dx > width / 2 : position.dx < width / 2;
    return index + (startHalf ? 0.5 : 1.0);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || !_interactive) return KeyEventResult.ignored;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final at = _current;
    final step = widget.step;
    final keyboard = HardwareKeyboard.instance;
    final shortcut =
        keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isAltPressed;
    final digit = shortcut ? null : int.tryParse(event.character ?? '');
    final target = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => at + step,
      LogicalKeyboardKey.arrowDown => at - step,
      LogicalKeyboardKey.arrowRight => rtl ? at - step : at + step,
      LogicalKeyboardKey.arrowLeft => rtl ? at + step : at - step,
      LogicalKeyboardKey.home => 0.0,
      LogicalKeyboardKey.end => widget.max.toDouble(),
      _ when digit != null && digit <= widget.max => digit.toDouble(),
      _ => null,
    };
    if (target == null) return KeyEventResult.ignored;
    _choose(target);
    _preview(null);
    return KeyEventResult.handled;
  }

  String _valueLabel(double score) =>
      widget.getValueLabel?.call(score, widget.max) ??
      IdsProvider.of(
        context,
      ).messages.ratingValueLabel(max: widget.max, value: score);

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final colors = ids.colors;
    final size = widget.size ?? _field?.size ?? IdsSize.standard;
    final item = ids.dimension(_items[size]!);
    final invalid = widget.invalid || (_field?.invalid ?? false);
    final filled = invalid ? colors.bgDangerSolid : colors.bgPrimarySolid;
    final empty = colors.borderNeutralStrong;
    final ring = invalid
        ? colors.borderDangerStrong
        : colors.borderPrimaryStrong;
    final glow = ring.withValues(alpha: ring.a * _ringAlpha);
    final custom = widget.itemBuilder != null;
    final current = _current;
    final hover = _interactive ? _hover : null;
    final shown = hover ?? current;
    final interactive = _interactive;
    final required = widget.required || (_field?.required ?? false);

    List<Widget> items({required bool focused}) => [
      for (var index = 0; index < widget.max; index++)
        _Item(
          size: item,
          fill: (shown - index).clamp(0.0, 1.0),
          filled: filled.withValues(
            alpha: filled.a * (hover == null ? 1 : _previewOpacity),
          ),
          empty: empty,
          glow: focused && !custom ? glow : null,
          glyph: switch (widget.itemBuilder) {
            final builder? => (context) => builder(
              context,
              RatingItemState(
                index: index,
                fill: (shown - index).clamp(0.0, 1.0),
                value: current,
                previewValue: hover,
                disabled: !_enabled,
                readOnly: widget.readOnly,
                invalid: invalid,
              ),
            ),
            null => null,
          },
          onHover: interactive
              ? (position) => _preview(_scoreAt(index, position, item))
              : null,
          onDown: interactive
              ? (position) => _pressed = _scoreAt(index, position, item)
              : null,
          onRelease: () => scheduleMicrotask(() => _pressed = null),
        ),
    ];

    Widget row({bool focused = false}) => ConstrainedBox(
      constraints: BoxConstraints(minHeight: ids.dimension(_heights[size]!)),
      child: SpacedWrap(
        spacing: ids.dimension(_gap),
        runSpacing: ids.dimension(_gap),
        runAlignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: items(focused: focused),
      ),
    );

    final name = widget.semanticLabel;
    if (widget.readOnly) {
      final score = _valueLabel(current);
      return Semantics(
        container: true,
        image: true,
        label: name == null ? score : '$name: $score',
        child: ExcludeSemantics(child: row()),
      );
    }

    final step = widget.step;
    return Opacity(
      opacity: _enabled || (_field?.disabled ?? false) ? 1 : _disabledOpacity,
      child: Semantics(
        container: true,
        slider: true,
        label: name,
        focusable: _enabled,
        focused: _focused,
        isRequired: required,
        validationResult: invalid
            ? SemanticsValidationResult.invalid
            : SemanticsValidationResult.none,
        value: _valueLabel(current),
        increasedValue: _valueLabel(_normalize(current + step)),
        decreasedValue: _valueLabel(_normalize(current - step)),
        onIncrease: interactive ? () => _choose(current + step) : null,
        onDecrease: interactive ? () => _choose(current - step) : null,
        enabled: _enabled,
        child: ExcludeSemantics(
          child: MouseRegion(
            cursor: _enabled ? MouseCursor.defer : SystemMouseCursors.forbidden,
            onExit: (_) => _preview(null),
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onKeyEvent: _key,
              onFocusChange: (focused) {
                if (!focused) _preview(null);
                if (focused != _focused) setState(() => _focused = focused);
              },
              child: Interactive(
                focusNode: _node,
                autofocus: widget.autofocus,
                disabled: !_enabled,
                onPressed: () {
                  final score = _pressed;
                  _pressed = null;
                  if (score == null) return;
                  _choose(score);
                  _preview(null);
                },
                builder: (context, state) => DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: ids.shape(radius: ids.radius.standard),
                    shadows: [
                      if (state.focusVisible && custom)
                        BoxShadow(color: glow, spreadRadius: _ringWidth),
                    ],
                  ),
                  child: row(focused: state.focusVisible),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.size,
    required this.fill,
    required this.filled,
    required this.empty,
    required this.glow,
    required this.glyph,
    required this.onHover,
    required this.onDown,
    required this.onRelease,
  });

  final double size;
  final double fill;
  final Color filled;
  final Color empty;
  final Color? glow;
  final WidgetBuilder? glyph;
  final ValueChanged<Offset>? onHover;
  final ValueChanged<Offset>? onDown;
  final VoidCallback onRelease;

  @override
  Widget build(BuildContext context) {
    final custom = glyph;
    Widget tinted(Color color, {bool outline = false}) => SizedBox.square(
      dimension: size,
      child: custom == null
          ? CustomPaint(
              painter: _Star(
                fill: outline ? null : color,
                stroke: outline ? color : null,
              ),
            )
          : IconTheme.merge(
              data: IconThemeData(color: color, size: size),
              child: Center(child: Builder(builder: custom)),
            ),
    );

    final ring = glow;
    final drawn = Stack(
      clipBehavior: Clip.none,
      alignment: AlignmentDirectional.centerStart,
      children: [
        if (ring != null)
          SizedBox.square(
            dimension: size,
            child: CustomPaint(
              painter: _Star(fill: ring, spread: ring),
            ),
          ),
        tinted(empty, outline: custom == null),
        ClipRect(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: fill,
            child: tinted(filled),
          ),
        ),
      ],
    );

    final hover = onHover;
    final down = onDown;
    if (hover == null || down == null) return drawn;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onHover: (event) => hover(event.localPosition),
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (event) => down(event.localPosition),
        onPointerUp: (_) => onRelease(),
        onPointerCancel: (_) => onRelease(),
        child: drawn,
      ),
    );
  }
}

class _Star extends CustomPainter {
  const _Star({this.fill, this.stroke, this.spread});

  final Color? fill;
  final Color? stroke;
  final Color? spread;

  static const _strokeWidth = 2.0;
  static const _spreadWidth = 3.0;

  static final _unit = Path()
    ..moveTo(0.44603, 0.06042)
    ..cubicTo(0.48201, -0.02014, 0.51799, -0.02014, 0.55397, 0.06042)
    ..lineTo(0.62327, 0.21561)
    ..cubicTo(0.64691, 0.26854, 0.68769, 0.29789, 0.74560, 0.30365)
    ..lineTo(0.92064, 0.32107)
    ..cubicTo(1.01058, 0.33003, 1.02408, 0.36583, 0.96111, 0.42849)
    ..lineTo(0.83951, 0.54951)
    ..cubicTo(0.79835, 0.59047, 0.78298, 0.63944, 0.79339, 0.69643)
    ..lineTo(0.83159, 0.90549)
    ..cubicTo(0.84863, 0.99874, 0.81667, 1.02299, 0.73571, 0.97823)
    ..lineTo(0.57631, 0.89010)
    ..cubicTo(0.52544, 0.86197, 0.47456, 0.86197, 0.42369, 0.89010)
    ..lineTo(0.26429, 0.97823)
    ..cubicTo(0.18333, 1.02299, 0.15138, 0.99874, 0.16841, 0.90549)
    ..lineTo(0.20661, 0.69643)
    ..cubicTo(0.21702, 0.63944, 0.20165, 0.59047, 0.16049, 0.54951)
    ..lineTo(0.03889, 0.42849)
    ..cubicTo(-0.02407, 0.36583, -0.01058, 0.33003, 0.07937, 0.32107)
    ..lineTo(0.25440, 0.30365)
    ..cubicTo(0.31231, 0.29789, 0.35309, 0.26854, 0.37672, 0.21561)
    ..lineTo(0.44603, 0.06042)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final path = _unit.transform(
      Matrix4.diagonal3Values(size.width, size.height, 1).storage,
    );
    if (spread case final color?) {
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = _spreadWidth * 2,
      );
    }
    if (fill case final color?) canvas.drawPath(path, Paint()..color = color);
    if (stroke case final color?) {
      canvas
        ..save()
        ..clipPath(path)
        ..drawPath(
          path,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = _strokeWidth * 2,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_Star old) =>
      old.fill != fill || old.stroke != stroke || old.spread != spread;
}
