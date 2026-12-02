import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart' show RangeValues;
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../theme/ids_provider.dart';
import '../../../tokens/ids_enums.dart';
import '../../../tokens/ids_motion.dart';
import '../../../tokens/ids_typography.dart';
import '../../interaction/interactive.dart';
import '../field/field.dart';

class Slider extends StatefulWidget {
  Slider({
    super.key,
    required double value,
    required ValueChanged<double>? onChanged,
    ValueChanged<double>? onChangeEnd,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.largeStep,
    this.orientation = Axis.horizontal,
    this.size,
    this.readOnly = false,
    this.invalid = false,
    this.formatLabel,
    this.valueLabelBuilder,
    this.semanticLabel,
    this.marks,
    this.focusNode,
    this.autofocus = false,
  }) : assert(min < max, 'Slider: min must be less than max.'),
       assert(step > 0, 'Slider: step must be positive.'),
       assert(
         largeStep == null || largeStep > 0,
         'Slider: largeStep must be positive.',
       ),
       thumbSemanticLabels = null,
       minStepsBetweenThumbs = 0,
       _values = [value],
       _onChanged = onChanged == null
           ? null
           : ((values) => onChanged(values.first)),
       _onChangeEnd = onChangeEnd == null
           ? null
           : ((values) => onChangeEnd(values.first));

  Slider.range({
    super.key,
    required RangeValues values,
    required ValueChanged<RangeValues>? onChanged,
    ValueChanged<RangeValues>? onChangeEnd,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.largeStep,
    this.orientation = Axis.horizontal,
    this.size,
    this.readOnly = false,
    this.invalid = false,
    this.formatLabel,
    this.valueLabelBuilder,
    this.semanticLabel,
    this.thumbSemanticLabels,
    this.minStepsBetweenThumbs = 0,
    this.marks,
    this.focusNode,
    this.autofocus = false,
  }) : assert(min < max, 'Slider: min must be less than max.'),
       assert(step > 0, 'Slider: step must be positive.'),
       assert(
         minStepsBetweenThumbs >= 0,
         'Slider: minStepsBetweenThumbs must not be negative.',
       ),
       assert(
         largeStep == null || largeStep > 0,
         'Slider: largeStep must be positive.',
       ),
       _values = [values.start, values.end],
       _onChanged = onChanged == null
           ? null
           : ((values) => onChanged(RangeValues(values.first, values.last))),
       _onChangeEnd = onChangeEnd == null
           ? null
           : ((values) => onChangeEnd(RangeValues(values.first, values.last)));

  final List<double> _values;
  final ValueChanged<List<double>>? _onChanged;
  final ValueChanged<List<double>>? _onChangeEnd;
  final double min;
  final double max;
  final double step;
  final double? largeStep;
  final Axis orientation;
  final IdsSize? size;
  final bool readOnly;
  final bool invalid;
  final String Function(double value)? formatLabel;
  final Widget? Function(BuildContext context, double value)? valueLabelBuilder;
  final String? semanticLabel;
  final ({String start, String end})? thumbSemanticLabels;
  final int minStepsBetweenThumbs;
  final SliderMarks? marks;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<Slider> createState() => _SliderState();
}

class _SliderState extends State<Slider> {
  static const _thumbs = {IdsSize.standard: 16.0, IdsSize.tiny: 14.0};
  static const _tracks = {IdsSize.standard: 6.0, IdsSize.tiny: 4.0};
  static const _heights = {IdsSize.standard: 44.0, IdsSize.tiny: 32.0};
  static const _verticalLength = 176.0;
  static const _largeStepFactor = 10;
  static const _mostDecimalPlacesToStringAsFixedTakes = 20;
  static const _marksGap = 4.0;
  static const _marksHeight = 20.0;
  static const _marksWidth = 40.0;

  final _nodes = [FocusNode(), FocusNode()];
  FocusNode? _ownRoot;
  bool _tied = false;
  bool _warnedShort = false;

  FocusNode get _root =>
      widget.focusNode ?? (_ownRoot ??= FocusNode(skipTraversal: true));
  int? _dragging;
  bool _hovering = false;
  List<double>? _changeStart;
  bool _tapHandedOff = false;
  List<double>? _sent;
  bool _pointerFocus = false;
  double _grab = 0;
  double _thumbExtent = 0;
  Field? _field;

  bool get _range => widget._values.length == 2;

  bool get _enabled =>
      widget._onChanged != null && !(_field?.disabled ?? false);

  bool get _canChange => _enabled && !widget.readOnly;

  List<double> get _values {
    final low = widget.min;
    final high = widget.max;
    return [
      for (final value in widget._values)
        value.isFinite ? value.clamp(low, high).toDouble() : low,
    ]..sort();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _field = Field.maybeOf(context);
  }

  @override
  void initState() {
    super.initState();
    _warn(null);
  }

  @override
  void didUpdateWidget(Slider oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sent = null;
    if (oldWidget._values.length != widget._values.length) {
      _dragging = null;
      _changeStart = null;
      _tied = false;
    }
    _warn(oldWidget);
  }

  void _warn(Slider? old) {
    if (!kDebugMode) return;
    final values = widget._values;
    if (old != null &&
        listEquals(old._values, values) &&
        old.min == widget.min &&
        old.max == widget.max) {
      return;
    }
    final outside = values.any(
      (value) => value.isFinite && (value < widget.min || value > widget.max),
    );
    if (outside) {
      debugPrint('[IDS] Slider: values must be between min and max.');
    }
    if (values.length == 2 && values.first > values.last) {
      debugPrint('[IDS] Slider: the range start must not pass its end.');
    }
  }

  List<double> get _current => _sent ?? _values;

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    _ownRoot?.dispose();
    super.dispose();
  }

  double _snap(double raw) {
    final low = widget.min;
    final step = widget.step;
    final steps = ((raw - low) / step).roundToDouble();
    if (!steps.isFinite) return raw.clamp(low, widget.max).toDouble();
    return _onTheGrid(low + steps * step).clamp(low, widget.max).toDouble();
  }

  double _onTheGrid(double value, [double? beside]) {
    final places = [
      widget.step,
      widget.min,
      ?beside,
    ].map(_decimalPlaces).reduce(math.max);
    if (places > _mostDecimalPlacesToStringAsFixedTakes) return value;
    return double.parse(value.toStringAsFixed(places));
  }

  static int _decimalPlaces(double number) {
    final [digits, ...exponent] = number.toString().split('e');
    final point = digits.indexOf('.');
    final written = point < 0 || digits.endsWith('.0')
        ? 0
        : digits.length - point - 1;
    final shifted = exponent.isEmpty ? 0 : int.parse(exponent.single);
    return math.max(0, written - shifted);
  }

  (double, double) _bounds(int index, List<double> values) {
    final gap = widget.minStepsBetweenThumbs * widget.step;
    double apart(int other, double by) =>
        _onTheGrid(values[other] + by, values[other]);
    return (
      index > 0 ? apart(index - 1, gap) : widget.min,
      index < values.length - 1 ? apart(index + 1, -gap) : widget.max,
    );
  }

  double _reach(int index, double raw, List<double> values) {
    final (lower, upper) = _bounds(index, values);
    if (lower > upper) return values[index];
    return _snap(raw).clamp(lower, upper).toDouble();
  }

  void _move(int index, double raw) {
    final values = _current;
    final (lower, upper) = _bounds(index, values);
    if (lower > upper) return;
    final next = _snap(raw).clamp(lower, upper).toDouble();
    if (next == values[index]) return;
    final sent = [...values]..[index] = next;
    if (_sent == null) {
      WidgetsBinding.instance
        ..addPostFrameCallback((_) => _sent = null)
        ..scheduleFrame();
    }
    _sent = sent;
    widget._onChanged?.call(sent);
  }

  void _begin() => _changeStart ??= _current;

  void _end() {
    final start = _changeStart;
    _changeStart = null;
    if (start == null) return;
    if (_sent == null) return _commit(start);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _commit(start);
    });
  }

  void _commit(List<double> start) {
    final values = _values;
    if (start.length == values.length && !listEquals(start, values)) {
      widget._onChangeEnd?.call(values);
    }
  }

  void _endUnlessDragging() {
    if (_dragging == null) _end();
  }

  int _closest(double target) {
    final values = _current;
    if (values.length == 1) return 0;
    if (values.first == values.last) return target < values.first ? 0 : 1;
    final toFirst = (values.first - target).abs();
    final toLast = (values.last - target).abs();
    return toLast < toFirst ? 1 : 0;
  }

  double _valueAt(Offset position, Size box) {
    final vertical = widget.orientation == Axis.vertical;
    final rtl = !vertical && Directionality.of(context) == TextDirection.rtl;
    final length = vertical ? box.height : box.width;
    final distance = vertical
        ? box.height - position.dy
        : rtl
        ? box.width - position.dx
        : position.dx;
    final ratio = length <= 0 ? 0.0 : distance / length;
    return widget.min + ratio * (widget.max - widget.min);
  }

  void _press(Offset position, Size box) {
    final raw = _valueAt(position, box);
    final index = _closest(raw);
    final length = widget.orientation == Axis.vertical ? box.height : box.width;
    final thumbSpan = length <= 0
        ? 0
        : _thumbExtent / 2 / length * (widget.max - widget.min);
    final offset = _current[index] - raw;
    _grab = offset.abs() <= thumbSpan ? offset : 0;
    _pointerFocus = true;
    final values = _current;
    _tied = _range && values.first == values.last && offset.abs() <= thumbSpan;
    _nodes[index].requestFocus();
    if (!_canChange) return;
    _begin();
    setState(() => _dragging = index);
    if (!_tied) _move(index, raw + _grab);
  }

  void _drag(Offset position, Size box) {
    var index = _dragging;
    if (index == null) return;
    final raw = _valueAt(position, box) + _grab;
    if (_tied) {
      final shared = _current.first;
      if (_snap(raw) == shared) return;
      _tied = false;
      index = raw < shared ? 0 : 1;
      _nodes[index].requestFocus();
      setState(() => _dragging = index);
    }
    _move(index, raw);
  }

  void _release() {
    _tapHandedOff = false;
    _tied = false;
    if (_dragging != null) setState(() => _dragging = null);
    _end();
  }

  void _tapCancelled() {
    _tapHandedOff = true;
    scheduleMicrotask(() {
      if (mounted && _tapHandedOff) _release();
    });
  }

  void _dragStarted(Offset position, Size box) {
    _tapHandedOff = false;
    _press(position, box);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final index = _nodes.indexWhere((node) => node.hasPrimaryFocus);
    if (index < 0 || index >= _values.length) return KeyEventResult.ignored;
    if (event is KeyUpEvent) {
      _endUnlessDragging();
      return KeyEventResult.ignored;
    }
    if (_pointerFocus) setState(() => _pointerFocus = false);
    final rtl =
        widget.orientation == Axis.horizontal &&
        Directionality.of(context) == TextDirection.rtl;
    final large = widget.largeStep ?? widget.step * _largeStepFactor;
    final small = HardwareKeyboard.instance.isShiftPressed
        ? large
        : widget.step;
    final at = _current[index];
    final target = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => at + small,
      LogicalKeyboardKey.arrowDown => at - small,
      LogicalKeyboardKey.arrowRight => rtl ? at - small : at + small,
      LogicalKeyboardKey.arrowLeft => rtl ? at + small : at - small,
      LogicalKeyboardKey.pageUp => at + large,
      LogicalKeyboardKey.pageDown => at - large,
      LogicalKeyboardKey.home => widget.min,
      LogicalKeyboardKey.end => widget.max,
      _ => null,
    };
    if (target == null) return KeyEventResult.ignored;
    if (!_canChange) return KeyEventResult.handled;
    _begin();
    _move(index, target);
    return KeyEventResult.handled;
  }

  static String _plain(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();

  String _label(double value) =>
      widget.formatLabel?.call(value) ?? _plain(value);

  String _spoken(double value) {
    final label = _label(value);
    return label.isEmpty ? _plain(value) : label;
  }

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final colors = ids.colors;
    final size = widget.size ?? _field?.size ?? IdsSize.standard;
    final thumb = ids.dimension(_thumbs[size]!);
    _thumbExtent = thumb;
    if (!_canChange) {
      _dragging = null;
      _changeStart = null;
    }
    final track = ids.dimension(_tracks[size]!);
    final cross = ids.dimension(_heights[size]!);
    final invalid = widget.invalid || (_field?.invalid ?? false);
    final fill = invalid ? colors.bgDangerSolid : colors.bgPrimarySolid;
    final vertical = widget.orientation == Axis.vertical;
    final rtl = !vertical && Directionality.of(context) == TextDirection.rtl;
    final values = _values;
    final messages = ids.messages;
    final edge = BorderSide(
      color: colors.textNeutralStrong.withValues(
        alpha: colors.textNeutralStrong.a * 0.1,
      ),
    );

    Widget bar(Color color, {BorderSide side = BorderSide.none}) =>
        DecoratedBox(
          decoration: ShapeDecoration(
            color: color,
            shape: StadiumBorder(side: side),
          ),
        );

    Widget slider = LayoutBuilder(
      builder: (context, constraints) {
        final length = vertical
            ? (constraints.hasBoundedHeight
                  ? constraints.maxHeight
                  : ids.dimension(_verticalLength))
            : constraints.maxWidth;
        assert(
          vertical || constraints.hasBoundedWidth,
          'A horizontal Slider fills its parent, so it needs a bounded width.',
        );
        final shortest = ids.dimension(_verticalLength);
        final short = vertical && length < shortest;
        if (kDebugMode && short && !_warnedShort) {
          debugPrint(
            '[IDS] Slider: a vertical Slider needs at least '
            '${shortest.round()}px of height; it got ${length.round()}px.',
          );
        }
        _warnedShort = short;
        final box = vertical ? Size(cross, length) : Size(length, cross);
        double center(double value) =>
            (value - widget.min) / (widget.max - widget.min) * length;

        Widget along(
          double start,
          double extent,
          double thickness,
          Widget child,
        ) {
          final inset = (cross - thickness) / 2;
          return vertical
              ? Positioned(
                  bottom: start,
                  height: extent,
                  left: inset,
                  width: thickness,
                  child: child,
                )
              : Positioned(
                  left: rtl ? null : start,
                  right: rtl ? start : null,
                  width: extent,
                  top: inset,
                  height: thickness,
                  child: child,
                );
        }

        final rangeStart = _range ? center(values.first) : 0.0;
        final rangeEnd = center(values.last);
        final GestureDragStartCallback? start = _enabled
            ? (details) => _dragStarted(details.localPosition, box)
            : null;
        final GestureDragUpdateCallback? update = _enabled
            ? (details) => _drag(details.localPosition, box)
            : null;
        final GestureDragEndCallback? end = _enabled ? (_) => _release() : null;
        final cancel = _enabled ? _release : null;
        VoidCallback? nudge(int index, double to) => _canChange
            ? () {
                _begin();
                _move(index, to);
                _end();
              }
            : null;

        return MouseRegion(
          cursor: _enabled ? MouseCursor.defer : SystemMouseCursors.forbidden,
          onEnter: (_) => setState(() => _hovering = true),
          onExit: (_) => setState(() => _hovering = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            dragStartBehavior: DragStartBehavior.down,
            onTapDown: _enabled
                ? (details) => _press(details.localPosition, box)
                : null,
            onTapUp: _enabled ? (_) => _release() : null,
            onTapCancel: _enabled ? _tapCancelled : null,
            onHorizontalDragStart: vertical ? null : start,
            onHorizontalDragUpdate: vertical ? null : update,
            onHorizontalDragEnd: vertical ? null : end,
            onHorizontalDragCancel: vertical ? null : cancel,
            onVerticalDragStart: vertical ? start : null,
            onVerticalDragUpdate: vertical ? update : null,
            onVerticalDragEnd: vertical ? end : null,
            onVerticalDragCancel: vertical ? cancel : null,
            child: SizedBox.fromSize(
              size: box,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  along(
                    0,
                    length,
                    track,
                    bar(colors.borderNeutral, side: edge),
                  ),
                  along(rangeStart, rangeEnd - rangeStart, track, bar(fill)),
                  for (final (index, value) in values.indexed)
                    along(
                      center(value) - thumb / 2,
                      thumb,
                      thumb,
                      _Thumb(
                        node: _nodes[index],
                        enabled: _enabled,
                        extent: thumb,
                        lift: (cross - thumb) / 2,
                        pointerFocus: _pointerFocus,
                        hovering: _hovering && _enabled,
                        ring: invalid
                            ? colors.borderDangerStrong
                            : colors.borderPrimaryStrong,
                        dragging: _dragging == index,
                        vertical: vertical,
                        label: _label(value),
                        customLabel: widget.valueLabelBuilder == null
                            ? null
                            : Builder(
                                builder: (context) =>
                                    widget.valueLabelBuilder!(context, value) ??
                                    const SizedBox.shrink(),
                              ),
                        invalid: invalid,
                        spoken: _spoken(value),
                        semanticsLabel: _range
                            ? (index == 0
                                  ? widget.thumbSemanticLabels?.start ??
                                        messages.sliderStart
                                  : widget.thumbSemanticLabels?.end ??
                                        messages.sliderEnd)
                            : widget.semanticLabel,
                        readOnly: widget.readOnly,
                        onIncrease: nudge(index, value + widget.step),
                        onDecrease: nudge(index, value - widget.step),
                        increasedValue: _spoken(
                          _reach(index, value + widget.step, values),
                        ),
                        decreasedValue: _spoken(
                          _reach(index, value - widget.step, values),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );

    final marks = widget.marks;
    if (marks != null) {
      final marksStart = (cross + thumb) / 2 + ids.dimension(_marksGap);
      final scaler = MediaQuery.textScalerOf(context);
      final markText = IdsTypography.captionC2Regular;
      final markLine = ids.dimension(markText.fontSize!) * markText.height!;
      final marksExtent = vertical
          ? math.max(
              ids.dimension(_marksWidth),
              scaler.scale(ids.dimension(_marksWidth)),
            )
          : ids.dimension(_marksHeight) -
                markLine +
                math.max(markLine, scaler.scale(markLine));
      final beyond = marksStart + marksExtent - cross;
      slider = Padding(
        padding: EdgeInsetsDirectional.only(
          end: vertical ? beyond : 0,
          bottom: vertical ? 0 : beyond,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            PositionedDirectional(
              start: vertical ? marksStart : 0,
              end: vertical ? null : 0,
              top: vertical ? 0 : marksStart,
              bottom: vertical ? 0 : null,
              width: vertical ? marksExtent : null,
              height: vertical ? null : marksExtent,
              child: _SliderScope(slider: widget, label: _label, child: marks),
            ),
            slider,
          ],
        ),
      );
    }

    return Semantics(
      container: _range,
      label: _range ? widget.semanticLabel : null,
      child: Opacity(
        opacity: _enabled || (_field?.disabled ?? false) ? 1 : 0.5,
        child: Focus(
          focusNode: _root,
          autofocus: widget.autofocus,
          skipTraversal: true,
          onKeyEvent: _key,
          onFocusChange: (focused) {
            if (focused) {
              if (_root.hasPrimaryFocus) _nodes[0].requestFocus();
              return;
            }
            _endUnlessDragging();
            if (_pointerFocus) setState(() => _pointerFocus = false);
          },
          child: slider,
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.node,
    required this.enabled,
    required this.extent,
    required this.lift,
    required this.pointerFocus,
    required this.hovering,
    required this.ring,
    required this.dragging,
    required this.vertical,
    required this.label,
    required this.customLabel,
    required this.invalid,
    required this.spoken,
    required this.semanticsLabel,
    required this.readOnly,
    required this.onIncrease,
    required this.onDecrease,
    required this.increasedValue,
    required this.decreasedValue,
  });

  final FocusNode node;
  final bool enabled;
  final double extent;
  final double lift;
  final bool pointerFocus;
  final bool hovering;
  final Color ring;
  final bool dragging;
  final bool vertical;
  final String label;
  final Widget? customLabel;
  final bool invalid;
  final String spoken;
  final String? semanticsLabel;
  final bool readOnly;
  final VoidCallback? onIncrease;
  final VoidCallback? onDecrease;
  final String increasedValue;
  final String decreasedValue;

  static const _ringWidth = 3.0;
  static const _ringAlpha = 0.4;
  static const _labelGap = 8.0;
  static const _labelReach = 100.0;

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final duration = reduced ? Duration.zero : IdsMotion.fast;
    final gap = ids.dimension(_labelGap);

    return Semantics(
      slider: true,
      label: semanticsLabel,
      value: spoken,
      increasedValue: increasedValue,
      decreasedValue: decreasedValue,
      onIncrease: onIncrease,
      onDecrease: onDecrease,
      enabled: enabled,
      readOnly: readOnly,
      validationResult: invalid
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      child: Interactive(
        focusNode: node,
        disabled: !enabled,
        builder: (context, state) {
          final ringed = state.focusVisible && !pointerFocus;
          final showLabel = hovering || ringed || dragging;
          Widget bubble(Widget child) => IgnorePointer(
            child: ExcludeSemantics(
              child: AnimatedOpacity(
                opacity: showLabel ? 1 : 0,
                duration: duration,
                child: child,
              ),
            ),
          );
          return Stack(
            clipBehavior: Clip.none,
            fit: StackFit.expand,
            children: [
              AnimatedContainer(
                duration: duration,
                curve: Curves.fastOutSlowIn,
                decoration: ShapeDecoration(
                  color: ids.componentColors.bgSwitchThumb,
                  shape: CircleBorder(
                    side: BorderSide(color: ids.colors.borderNeutralStrong),
                  ),
                  shadows: [
                    if (ringed)
                      BoxShadow(
                        color: ring.withValues(alpha: ring.a * _ringAlpha),
                        spreadRadius: _ringWidth,
                      ),
                  ],
                ),
              ),
              if (vertical)
                PositionedDirectional(
                  start: extent + lift + gap,
                  top: -_labelReach,
                  bottom: -_labelReach,
                  child: bubble(
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: 1,
                      child: customLabel ?? _ValueLabel(label),
                    ),
                  ),
                )
              else
                Positioned(
                  left: -_labelReach,
                  right: -_labelReach,
                  bottom: extent + lift + gap,
                  child: bubble(
                    Center(
                      heightFactor: 1,
                      child: OverflowBox(
                        maxWidth: double.infinity,
                        fit: OverflowBoxFit.deferToChild,
                        child: customLabel ?? _ValueLabel(label),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ValueLabel extends StatelessWidget {
  const _ValueLabel(this.text);

  final String text;

  static const _paddingX = 6.0;
  static const _minWidth = 40.0;
  static const _height = 28.0;

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: ids.colors.bgNeutralSolid,
        shape: ids.shape(radius: ids.radius.indicator),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: ids.dimension(_minWidth),
          minHeight: ids.dimension(_height),
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: ids.dimension(_paddingX)),
            child: Text(
              text,
              maxLines: 1,
              softWrap: false,
              style: ids
                  .textStyle(
                    IdsTypography.captionC1Regular,
                    color: ids.colors.textOnNeutralSolid,
                  )
                  .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ),
        ),
      ),
    );
  }
}

class _SliderScope extends InheritedWidget {
  const _SliderScope({
    required this.slider,
    required this.label,
    required super.child,
  });

  final Slider slider;
  final String Function(double value) label;

  @override
  bool updateShouldNotify(_SliderScope old) => true;
}

class SliderMarks extends StatelessWidget {
  const SliderMarks({super.key, this.children});

  final List<SliderMark>? children;

  static const _epsilon = 1e-9;
  static const _mostTicksPerPixel = 2;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_SliderScope>();
    assert(scope != null, 'SliderMarks must be given to a Slider as marks.');
    final slider = scope!.slider;
    final vertical = slider.orientation == Axis.vertical;
    final rtl = !vertical && Directionality.of(context) == TextDirection.rtl;

    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final length = vertical
              ? constraints.maxHeight
              : constraints.maxWidth;
          double center(double value) =>
              (value - slider.min) / (slider.max - slider.min) * length;
          final steps = math.min(
            (slider.max - slider.min) / slider.step + _epsilon,
            double.maxFinite,
          );
          final stepsPerTick = math.max(
            1.0,
            (steps / (length * _mostTicksPerPixel)).ceilToDouble(),
          );
          final marks =
              children ??
              [
                for (var index = 0.0; index <= steps; index += stepsPerTick)
                  SliderMark.tick(value: slider.min + index * slider.step),
              ];
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (final mark in marks)
                vertical
                    ? PositionedDirectional(
                        bottom: center(mark.value),
                        start: 0,
                        child: FractionalTranslation(
                          translation: const Offset(0, 0.5),
                          child: mark,
                        ),
                      )
                    : Positioned(
                        left: rtl ? null : center(mark.value),
                        right: rtl ? center(mark.value) : null,
                        top: 0,
                        child: FractionalTranslation(
                          translation: Offset(rtl ? 0.5 : -0.5, 0),
                          child: mark,
                        ),
                      ),
            ],
          );
        },
      ),
    );
  }
}

class SliderMark extends StatelessWidget {
  const SliderMark({super.key, required this.value, this.child})
    : _tickOnly = false;

  const SliderMark.tick({super.key, required this.value})
    : child = null,
      _tickOnly = true;

  final double value;
  final Widget? child;
  final bool _tickOnly;

  static const _tickLength = 4.0;
  static const _gap = 4.0;

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final scope = context.dependOnInheritedWidgetOfExactType<_SliderScope>();
    assert(
      scope != null,
      'SliderMark must be inside the SliderMarks of a Slider.',
    );
    final vertical = scope!.slider.orientation == Axis.vertical;
    final tick = SizedBox(
      width: vertical ? ids.dimension(_tickLength) : 1,
      height: vertical ? 1 : ids.dimension(_tickLength),
      child: ColoredBox(color: ids.colors.borderNeutral),
    );
    final label = _tickOnly ? null : child ?? Text(scope.label(value));
    return DefaultTextStyle(
      style: ids.textStyle(
        IdsTypography.captionC2Regular,
        color: ids.colors.textNeutral,
      ),
      maxLines: 1,
      softWrap: false,
      child: Flex(
        direction: vertical ? Axis.horizontal : Axis.vertical,
        mainAxisSize: MainAxisSize.min,
        spacing: ids.dimension(_gap),
        children: [tick, ?label],
      ),
    );
  }
}
