import 'dart:math' as math;

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../theme/ids_provider.dart';

enum ResizeDimension { width, height }

class ResizeAxis {
  const ResizeAxis({
    required this.dimension,
    required this.size,
    required this.min,
    required this.max,
    required this.resize,
    required this.reset,
  });

  final ResizeDimension dimension;
  final double size;
  final double min;
  final double max;
  final ValueChanged<double> resize;
  final VoidCallback reset;

  bool get vertical => dimension == ResizeDimension.height;

  double clamp(double value) => value.clamp(min, max);
}

const resizeStep = 16.0;
const resizeLargeStep = 64.0;
const _lineLength = 32.0;
const _lineThickness = 4.0;
// shortcut: Flutter cannot hit-test outside a parent's bounds, so the press
// band sits inside the edge instead of reaching 22px beyond it like in React.
const _band = 12.0;

double? _stepOf(ResizeAxis axis, LogicalKeyboardKey key, bool rtl) {
  final amount = HardwareKeyboard.instance.isShiftPressed
      ? resizeLargeStep
      : resizeStep;
  if (axis.vertical) {
    if (key == LogicalKeyboardKey.arrowDown) return amount;
    if (key == LogicalKeyboardKey.arrowUp) return -amount;
  } else {
    final toward = rtl
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    final away = rtl
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    if (key == toward) return amount;
    if (key == away) return -amount;
  }
  return null;
}

KeyEventResult resizeOnKey(ResizeAxis axis, KeyEvent event, bool rtl) {
  if (event is KeyUpEvent) return KeyEventResult.ignored;
  final key = event.logicalKey;
  if (key == LogicalKeyboardKey.enter) {
    axis.reset();
    return KeyEventResult.handled;
  }
  if (key == LogicalKeyboardKey.home) {
    axis.resize(axis.min);
    return KeyEventResult.handled;
  }
  if (key == LogicalKeyboardKey.end && axis.max.isFinite) {
    axis.resize(axis.max);
    return KeyEventResult.handled;
  }
  final step = _stepOf(axis, key, rtl);
  if (step == null) return KeyEventResult.ignored;
  axis.resize(axis.clamp(axis.size + step));
  return KeyEventResult.handled;
}

mixin _ResizeDrag<T extends StatefulWidget> on State<T> {
  bool dragging = false;
  bool hovered = false;
  bool focusVisible = false;
  double _start = 0;
  double _moved = 0;

  ResizeAxis get dragAxis;
  bool get dragDisabled;
  ValueChanged<bool>? get onDraggingChange;

  bool _onEscape(KeyEvent event) {
    if (!dragging ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return false;
    }
    dragAxis.resize(_start);
    _end();
    return true;
  }

  void startDrag(DragStartDetails _) {
    if (dragDisabled) return;
    _start = dragAxis.size;
    _moved = 0;
    HardwareKeyboard.instance.addHandler(_onEscape);
    setState(() => dragging = true);
    onDraggingChange?.call(true);
  }

  void updateDrag(double delta) {
    if (!dragging) return;
    _moved += delta;
    dragAxis.resize(dragAxis.clamp(_start + _moved));
  }

  void endDrag() {
    if (dragging) _end();
  }

  void _end() {
    HardwareKeyboard.instance.removeHandler(_onEscape);
    setState(() => dragging = false);
    onDraggingChange?.call(false);
  }

  void disposeDrag() => HardwareKeyboard.instance.removeHandler(_onEscape);
}

Color _ink(BuildContext context, {required bool active}) {
  final colors = IdsProvider.of(context).colors;
  return active ? colors.textNeutral : colors.borderNeutralStrong;
}

class ResizeEdge extends StatefulWidget {
  const ResizeEdge({
    super.key,
    required this.axis,
    this.disabled = false,
    this.onDraggingChange,
  });

  final ResizeAxis axis;
  final bool disabled;
  final ValueChanged<bool>? onDraggingChange;

  @override
  State<ResizeEdge> createState() => _ResizeEdgeState();
}

class _ResizeEdgeState extends State<ResizeEdge> with _ResizeDrag<ResizeEdge> {
  @override
  ResizeAxis get dragAxis => widget.axis;
  @override
  bool get dragDisabled => widget.disabled;
  @override
  ValueChanged<bool>? get onDraggingChange => widget.onDraggingChange;

  @override
  void dispose() {
    disposeDrag();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final theme = ids.resolved;
    final axis = widget.axis;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final band = theme.dimension(_band);
    final length = theme.dimension(_lineLength);
    final thick = theme.dimension(_lineThickness);
    final ink = _ink(context, active: hovered || dragging);
    final ring = ids.colors.borderPrimaryStrong.withValues(
      alpha: focusVisible ? .4 : 0,
    );

    final handle = Opacity(
      opacity: widget.disabled ? .5 : 1,
      child: MouseRegion(
        cursor: widget.disabled
            ? MouseCursor.defer
            : axis.vertical
            ? SystemMouseCursors.resizeRow
            : SystemMouseCursors.resizeColumn,
        onEnter: (_) => setState(() => hovered = true),
        onExit: (_) => setState(() => hovered = false),
        child: Semantics(
          container: true,
          label: ids.messages.commonResize,
          value: '${axis.size.round()}px',
          increasedValue: '${axis.clamp(axis.size + resizeStep).round()}px',
          decreasedValue: '${axis.clamp(axis.size - resizeStep).round()}px',
          onIncrease: widget.disabled
              ? null
              : () => axis.resize(axis.clamp(axis.size + resizeStep)),
          onDecrease: widget.disabled
              ? null
              : () => axis.resize(axis.clamp(axis.size - resizeStep)),
          child: Focus(
            canRequestFocus: !widget.disabled,
            onFocusChange: (focused) => setState(
              () => focusVisible =
                  focused &&
                  FocusManager.instance.highlightMode ==
                      FocusHighlightMode.traditional,
            ),
            onKeyEvent: (_, event) => widget.disabled
                ? KeyEventResult.ignored
                : resizeOnKey(axis, event, rtl),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              dragStartBehavior: DragStartBehavior.down,
              onDoubleTap: widget.disabled ? null : axis.reset,
              onHorizontalDragStart: axis.vertical ? null : startDrag,
              onHorizontalDragUpdate: axis.vertical
                  ? null
                  : (details) =>
                        updateDrag(rtl ? -details.delta.dx : details.delta.dx),
              onHorizontalDragEnd: axis.vertical ? null : (_) => endDrag(),
              onHorizontalDragCancel: axis.vertical ? null : endDrag,
              onVerticalDragStart: axis.vertical ? startDrag : null,
              onVerticalDragUpdate: axis.vertical
                  ? (details) => updateDrag(details.delta.dy)
                  : null,
              onVerticalDragEnd: axis.vertical ? (_) => endDrag() : null,
              onVerticalDragCancel: axis.vertical ? endDrag : null,
              child: CustomPaint(
                painter: _EdgePainter(
                  color: ink,
                  ring: ring,
                  vertical: axis.vertical,
                  length: length,
                  thick: thick,
                  rtl: rtl,
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    );

    return axis.vertical
        ? Positioned.directional(
            textDirection: Directionality.of(context),
            start: 0,
            end: 0,
            bottom: 0,
            height: band,
            child: handle,
          )
        : Positioned.directional(
            textDirection: Directionality.of(context),
            top: 0,
            bottom: 0,
            end: 0,
            width: band,
            child: handle,
          );
  }
}

class _EdgePainter extends CustomPainter {
  const _EdgePainter({
    required this.color,
    required this.ring,
    required this.vertical,
    required this.length,
    required this.thick,
    required this.rtl,
  });

  final Color color;
  final Color ring;
  final bool vertical;
  final double length;
  final double thick;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final center = vertical
        ? Offset(size.width / 2, size.height)
        : Offset(rtl ? 0 : size.width, size.height / 2);
    final pill = Rect.fromCenter(
      center: center,
      width: vertical ? length : thick,
      height: vertical ? thick : length,
    );
    if (ring.a != 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(pill.inflate(3), Radius.circular(thick)),
        Paint()..color = ring,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(pill, Radius.circular(thick)),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_EdgePainter old) =>
      color != old.color ||
      ring != old.ring ||
      vertical != old.vertical ||
      length != old.length ||
      thick != old.thick ||
      rtl != old.rtl;
}

class ResizeGrip extends StatefulWidget {
  const ResizeGrip({
    super.key,
    required this.width,
    required this.height,
    required this.cornerRadius,
    this.disabled = false,
    this.onDraggingChange,
  });

  final ResizeAxis width;
  final ResizeAxis height;
  final double cornerRadius;
  final bool disabled;
  final ValueChanged<bool>? onDraggingChange;

  @override
  State<ResizeGrip> createState() => _ResizeGripState();
}

class _ResizeGripState extends State<ResizeGrip> {
  bool _dragging = false;
  bool _hovered = false;
  bool _focusVisible = false;
  Offset _start = Offset.zero;
  Offset _moved = Offset.zero;

  bool _onEscape(KeyEvent event) {
    if (!_dragging ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return false;
    }
    widget.width.resize(_start.dx);
    widget.height.resize(_start.dy);
    _end();
    return true;
  }

  void _begin(DragStartDetails _) {
    if (widget.disabled) return;
    _start = Offset(widget.width.size, widget.height.size);
    _moved = Offset.zero;
    HardwareKeyboard.instance.addHandler(_onEscape);
    setState(() => _dragging = true);
    widget.onDraggingChange?.call(true);
  }

  void _drag(DragUpdateDetails details, bool rtl) {
    if (!_dragging) return;
    _moved += Offset(
      rtl ? -details.delta.dx : details.delta.dx,
      details.delta.dy,
    );
    widget.width.resize(widget.width.clamp(_start.dx + _moved.dx));
    widget.height.resize(widget.height.clamp(_start.dy + _moved.dy));
  }

  void _finish() {
    if (_dragging) _end();
  }

  void _end() {
    HardwareKeyboard.instance.removeHandler(_onEscape);
    setState(() => _dragging = false);
    widget.onDraggingChange?.call(false);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onEscape);
    super.dispose();
  }

  KeyEventResult _onKey(KeyEvent event, bool rtl) {
    if (widget.disabled) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter && event is! KeyUpEvent) {
      widget.width.reset();
      widget.height.reset();
      return KeyEventResult.handled;
    }
    final byWidth = resizeOnKey(widget.width, event, rtl);
    if (byWidth == KeyEventResult.handled) return byWidth;
    return resizeOnKey(widget.height, event, rtl);
  }

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final theme = ids.resolved;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final radius = math.max(2.0, widget.cornerRadius);
    final line = theme.dimension(_lineLength);
    final arc = radius * math.pi / 2;
    final straight = math.max(_lineThickness, (line - arc) / 2);
    final box = radius + straight;
    final ink = _ink(context, active: _hovered || _dragging);
    final ring = ids.colors.borderPrimaryStrong;
    final hit = box + _lineThickness;

    return Positioned.directional(
      textDirection: Directionality.of(context),
      end: 0,
      bottom: 0,
      width: hit,
      height: hit,
      child: Opacity(
        opacity: widget.disabled ? .5 : 1,
        child: MouseRegion(
          cursor: widget.disabled
              ? MouseCursor.defer
              : rtl
              ? SystemMouseCursors.resizeUpRightDownLeft
              : SystemMouseCursors.resizeUpLeftDownRight,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: ids.messages.commonResize,
            child: Focus(
              canRequestFocus: !widget.disabled,
              onFocusChange: (focused) => setState(
                () => _focusVisible =
                    focused &&
                    FocusManager.instance.highlightMode ==
                        FocusHighlightMode.traditional,
              ),
              onKeyEvent: (_, event) => _onKey(event, rtl),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                dragStartBehavior: DragStartBehavior.down,
                onDoubleTap: widget.disabled
                    ? null
                    : () {
                        widget.width.reset();
                        widget.height.reset();
                      },
                onPanStart: _begin,
                onPanUpdate: (details) => _drag(details, rtl),
                onPanEnd: (_) => _finish(),
                onPanCancel: _finish,
                child: CustomPaint(
                  painter: _GripPainter(
                    color: ink,
                    ring: ring.withValues(alpha: .4),
                    focusColor: ring,
                    focused: _focusVisible,
                    radius: radius,
                    straight: straight,
                    rtl: rtl,
                    inset: 0,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GripPainter extends CustomPainter {
  const _GripPainter({
    required this.color,
    required this.ring,
    required this.focusColor,
    required this.focused,
    required this.radius,
    required this.straight,
    required this.rtl,
    required this.inset,
  });

  final Color color;
  final Color ring;
  final Color focusColor;
  final bool focused;
  final double radius;
  final double straight;
  final bool rtl;
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final box = radius + straight;
    final corner = Offset(size.width - inset, size.height - inset);
    final path = Path()
      ..moveTo(corner.dx - box, corner.dy)
      ..lineTo(corner.dx - radius, corner.dy)
      ..arcToPoint(
        Offset(corner.dx, corner.dy - radius),
        radius: Radius.circular(radius),
        clockwise: false,
      )
      ..lineTo(corner.dx, corner.dy - box);
    canvas.save();
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    if (focused) {
      canvas.drawPath(
        path,
        Paint()
          ..color = ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = focused ? focusColor : color
        ..style = PaintingStyle.stroke
        ..strokeWidth = _lineThickness
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GripPainter old) =>
      color != old.color ||
      ring != old.ring ||
      focused != old.focused ||
      radius != old.radius ||
      straight != old.straight ||
      rtl != old.rtl ||
      inset != old.inset;
}
