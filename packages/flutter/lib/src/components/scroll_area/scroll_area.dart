import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../theme/ids_provider.dart';
import '../../../theme/ids_theme.dart';
import '../../../tokens/ids_color_roles.dart';
import '../../../tokens/ids_enums.dart';
import '../../../tokens/ids_motion.dart';
import '../../interaction/interactive.dart';
import '../../interaction/pressable_surface.dart';
import 'scroll_area_edges.dart';

enum ScrollAreaVariant { auto, always, hover, none }

enum ScrollAreaOrientation { vertical, horizontal, both }

enum ScrollAreaFade { x, y, both }

void _warn(String message) {
  if (kDebugMode) debugPrint('[IDS] ScrollArea: $message');
}

class ScrollAreaScrollbar extends StatelessWidget {
  const ScrollAreaScrollbar({super.key, this.orientation = Axis.vertical});

  final Axis orientation;

  @override
  Widget build(BuildContext context) {
    _warnOnce(
      context,
      'ScrollAreaScrollbar draws only as one of ScrollArea.children.',
    );
    return const SizedBox.shrink();
  }
}

class ScrollAreaCorner extends StatelessWidget {
  const ScrollAreaCorner({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    _warnOnce(
      context,
      'ScrollAreaCorner draws only as one of ScrollArea.children.',
    );
    return const SizedBox.shrink();
  }
}

class ScrollAreaViewport extends StatelessWidget {
  const ScrollAreaViewport({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    assert(
      false,
      'ScrollAreaViewport works only as one of ScrollArea.children.',
    );
    return child;
  }
}

class ScrollArea extends StatefulWidget {
  const ScrollArea({
    super.key,
    this.variant = ScrollAreaVariant.hover,
    this.size = IdsSize.standard,
    this.orientation,
    this.fade,
    this.controller,
    this.semanticLabel,
    this.child,
    this.children,
  }) : assert(
         (child == null) != (children == null),
         'Give a ScrollArea either a child or children.',
       );

  final ScrollAreaVariant variant;
  final IdsSize size;
  final ScrollAreaOrientation? orientation;
  final ScrollAreaFade? fade;
  final ScrollController? controller;
  final String? semanticLabel;
  final Widget? child;
  final List<Widget>? children;

  @override
  State<ScrollArea> createState() => _ScrollAreaState();
}

enum _Side { start, end }

const _overflowThreshold = 1.0;

abstract final class _LastInput {
  static int _listeners = 0;
  static bool keyboard = false;

  static bool _key(KeyEvent event) {
    if (event is KeyDownEvent) keyboard = true;
    return false;
  }

  static void _pointer(PointerEvent event) {
    if (event is PointerDownEvent) keyboard = false;
  }

  static void listen() {
    if (_listeners++ > 0) return;
    HardwareKeyboard.instance.addHandler(_key);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_pointer);
  }

  static void stop() {
    if (--_listeners > 0) return;
    HardwareKeyboard.instance.removeHandler(_key);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_pointer);
  }
}

final _warnedParts = Expando<bool>();

void _warnOnce(BuildContext context, String message) {
  if (_warnedParts[context] ?? false) return;
  _warnedParts[context] = true;
  _warn(message);
}

const _clear = Color(0x00000000);
const _pageFraction = 0.875;

class _Parts {
  _Parts(List<Widget> children) {
    var contentSeen = false;
    for (final part in children) {
      switch (part) {
        case ScrollAreaScrollbar(:final orientation):
          if (sides.containsKey(orientation)) repeated.add(orientation);
          sides[orientation] = contentSeen ? _Side.end : _Side.start;
        case ScrollAreaCorner():
          corner = part;
        case ScrollAreaViewport(:final child):
          assert(!contentSeen, 'A ScrollArea takes one content widget.');
          content = child;
          ownScroller = false;
          contentSeen = true;
        default:
          assert(!contentSeen, 'A ScrollArea takes one content widget.');
          content = part;
          contentSeen = true;
      }
    }
    assert(contentSeen, 'A ScrollArea needs a content widget.');
  }

  Widget content = const SizedBox.shrink();
  bool ownScroller = true;
  final sides = <Axis, _Side>{};
  final repeated = <Axis>{};
  ScrollAreaCorner? corner;

  ScrollAreaOrientation? get declared =>
      switch ((sides[Axis.vertical], sides[Axis.horizontal])) {
        (null, null) => null,
        (_, null) => ScrollAreaOrientation.vertical,
        (null, _) => ScrollAreaOrientation.horizontal,
        _ => ScrollAreaOrientation.both,
      };
}

class _AxisTrack extends ChangeNotifier {
  ScrollPosition? position;
  int? depth;
  ScrollMetrics? metrics;

  bool get overflows {
    final metrics = this.metrics;
    return metrics != null &&
        metrics.maxScrollExtent - metrics.minScrollExtent > _overflowThreshold;
  }

  double get hiddenStart =>
      overflows ? math.max(0, metrics!.pixels - metrics!.minScrollExtent) : 0;

  double get hiddenEnd =>
      overflows ? math.max(0, metrics!.maxScrollExtent - metrics!.pixels) : 0;

  void update(ScrollMetrics next, ScrollPosition? source) {
    metrics = next;
    if (source != null) position = source;
    notifyListeners();
  }

  bool get fromFar => switch (metrics?.axisDirection) {
    AxisDirection.up || AxisDirection.left => true,
    _ => false,
  };

  bool get stale =>
      position != null && position!.context.notificationContext == null;

  void forget() {
    position = null;
    depth = null;
    metrics = null;
  }

  void drop() {
    forget();
    notifyListeners();
  }

  void moveTo(double Function(ScrollMetrics metrics) target) {
    final position = this.position;
    if (position == null || stale || !position.hasPixels) return;
    final next = clampDouble(
      target(position),
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (next.isFinite && next != position.pixels) position.jumpTo(next);
  }
}

class _Activity extends ChangeNotifier {
  bool _disposed = false;
  bool _hovering = false;
  bool _scrolling = false;
  Axis? _dragging;

  bool get hovering => _hovering;
  bool get scrolling => _scrolling;
  Axis? get dragging => _dragging;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _set(bool same, VoidCallback write) {
    if (_disposed || same) return;
    write();
    notifyListeners();
  }

  set hovering(bool value) => _set(value == _hovering, () => _hovering = value);

  set scrolling(bool value) =>
      _set(value == _scrolling, () => _scrolling = value);

  set dragging(Axis? value) =>
      _set(value == _dragging, () => _dragging = value);
}

class _ScrollAreaState extends State<ScrollArea> {
  static const _settleDelay = Duration(milliseconds: 500);
  static const _lineStep = 50.0;
  static const _fadeSizes = {IdsSize.standard: 24.0, IdsSize.tiny: 16.0};
  static const _opaque = Color(0xFF000000);

  final _localVertical = ScrollController();
  final _localHorizontal = ScrollController();
  final _tracks = {Axis.vertical: _AxisTrack(), Axis.horizontal: _AxisTrack()};
  final _activity = _Activity();
  final _pinned = ScrollAreaPinnedExtents();
  final _stop = FocusNode(debugLabel: 'ScrollArea');
  final _scrollers = GlobalKey();
  Timer? _settle;
  bool _tabStop = false;
  bool _ringed = false;
  bool _overflows = false;
  bool _ownScroller = true;
  bool _focused = false;
  final _warned = <String>{};
  final _corner = FocusNode(
    debugLabel: 'ScrollArea corner',
    skipTraversal: true,
    canRequestFocus: false,
  );
  ScrollAreaOrientation _orientation = ScrollAreaOrientation.vertical;
  double _fadeSize = 0;

  @override
  void initState() {
    super.initState();
    for (final track in _tracks.values) {
      track.addListener(_overflowMaybeChanged);
    }
    _stop.addListener(_focusChanged);
    FocusManager.instance.addListener(_focusMoved);
    _LastInput.listen();
    _checkAfterEachFrame();
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_focusMoved);
    _LastInput.stop();
    _settle?.cancel();
    _stop.dispose();
    _corner.dispose();
    _localVertical.dispose();
    _localHorizontal.dispose();
    for (final track in _tracks.values) {
      track.dispose();
    }
    _activity.dispose();
    _pinned.dispose();
    super.dispose();
  }

  void _warnHere(String message) {
    if (_warned.add(message)) _warn(message);
  }

  bool _scrolls(Axis axis) => switch (_orientation) {
    ScrollAreaOrientation.both => true,
    ScrollAreaOrientation.vertical => axis == Axis.vertical,
    ScrollAreaOrientation.horizontal => axis == Axis.horizontal,
  };

  bool _fades(Axis axis) =>
      _scrolls(axis) &&
      switch (widget.fade) {
        null => false,
        ScrollAreaFade.both => true,
        ScrollAreaFade.x => axis == Axis.horizontal,
        ScrollAreaFade.y => axis == Axis.vertical,
      };

  int _ownDepth(Axis axis) =>
      axis == Axis.horizontal && _orientation == ScrollAreaOrientation.both
      ? 1
      : 0;

  bool get _anyOverflow =>
      Axis.values.any((axis) => _scrolls(axis) && _tracks[axis]!.overflows);

  void _overflowMaybeChanged() {
    final overflows = _anyOverflow;
    if (overflows == _overflows) return;
    setState(() => _overflows = overflows);
  }

  bool get _tabStopNeeded =>
      _overflows &&
      !_stop.traversalDescendants.any(
        (node) => !node.ancestors.contains(_corner),
      );

  void _checkAfterEachFrame() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _checkAfterEachFrame();
      for (final track in _tracks.values) {
        if (track.stale) track.drop();
      }
      final needed = _tabStopNeeded;
      if (needed == _tabStop) return;
      if (!needed && _stop.hasPrimaryFocus) _stop.unfocus();
      setState(() => _tabStop = needed);
    });
  }

  bool _onNotification(Notification notification) {
    final (
      ScrollMetrics? metrics,
      BuildContext? source,
    ) = switch (notification) {
      ScrollMetricsNotification(:final metrics, :final context) => (
        metrics,
        context,
      ),
      ScrollNotification(:final metrics, :final context) => (metrics, context),
      _ => (null, null),
    };
    if (metrics == null || source == null) return false;
    final depth = (notification as ViewportNotificationMixin).depth;
    final moved =
        notification is ScrollUpdateNotification &&
        (notification.scrollDelta ?? 0) != 0;
    if (!metrics.hasContentDimensions) return false;
    final axis = metrics.axis;
    final track = _tracks[axis]!;
    if (_ownScroller) {
      if (!_scrolls(axis) || depth != _ownDepth(axis)) return false;
    } else {
      if (!_scrolls(axis)) {
        if (depth == 0) {
          _warnHere(
            'the ScrollAreaViewport scrolls the ${axis.name} axis, which the '
            'ScrollArea orientation leaves out.',
          );
        }
        return false;
      }
      final known = track.depth;
      if (known != null && depth > known) return false;
      track.depth = depth;
    }
    track.update(
      metrics,
      source.findAncestorStateOfType<ScrollableState>()?.position,
    );
    if (moved) _scrolled();
    return false;
  }

  void _scrolled() {
    _activity.scrolling = true;
    _settle?.cancel();
    _settle = Timer(_settleDelay, () => _activity.scrolling = false);
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final flip =
        event.kind == PointerDeviceKind.mouse &&
        HardwareKeyboard.instance.isShiftPressed;
    bool reaches(Axis axis) {
      if (!_scrolls(axis) || !_tracks[axis]!.overflows) return false;
      final read = flip ? flipAxis(axis) : axis;
      final delta = read == Axis.horizontal
          ? event.scrollDelta.dx
          : event.scrollDelta.dy;
      return delta != 0;
    }

    if (Axis.values.any(reaches)) {
      GestureBinding.instance.pointerSignalResolver.register(event, (_) {});
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!node.hasPrimaryFocus || event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    double toward(Axis axis) => _tracks[axis]!.fromFar ? -1 : 1;
    final main = _scrolls(Axis.vertical) ? Axis.vertical : Axis.horizontal;
    final page =
        (_tracks[main]!.metrics?.viewportDimension ?? 0) * _pageFraction;
    final back = HardwareKeyboard.instance.isShiftPressed ? -1.0 : 1.0;
    final vertical = toward(Axis.vertical) * _lineStep;
    final horizontal = toward(Axis.horizontal) * _lineStep;
    final track = _tracks[main]!;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.home when _scrolls(main):
        track.moveTo((metrics) => metrics.minScrollExtent);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.end when _scrolls(main):
        track.moveTo((metrics) => metrics.maxScrollExtent);
        return KeyEventResult.handled;
    }
    final (Axis, double)? step = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => (Axis.vertical, -vertical),
      LogicalKeyboardKey.arrowDown => (Axis.vertical, vertical),
      LogicalKeyboardKey.arrowLeft => (Axis.horizontal, -horizontal),
      LogicalKeyboardKey.arrowRight => (Axis.horizontal, horizontal),
      LogicalKeyboardKey.pageUp => (main, -page),
      LogicalKeyboardKey.pageDown => (main, page),
      LogicalKeyboardKey.space => (main, back * page),
      _ => null,
    };
    if (step == null || !_scrolls(step.$1)) return KeyEventResult.ignored;
    _tracks[step.$1]!.moveTo((metrics) => metrics.pixels + step.$2);
    return KeyEventResult.handled;
  }

  void _focusChanged() {
    final focused = _stop.hasPrimaryFocus;
    if (focused && !_tabStopNeeded) {
      setState(() => _tabStop = false);
      _stop.nextFocus();
      return;
    }
    final ringed = focused && _LastInput.keyboard;
    if (ringed != _ringed || focused != _focused) {
      setState(() {
        _ringed = ringed;
        _focused = focused;
      });
    }
  }

  void _focusMoved() {
    if (_ringed) return;
    final focused = FocusManager.instance.primaryFocus;
    if (focused == null ||
        focused == _stop ||
        !focused.ancestors.contains(_stop) ||
        !_LastInput.keyboard) {
      return;
    }
    var context = focused.context;
    final target = context?.findRenderObject();
    if (context == null || target == null || !target.attached) return;
    RenderObject object = target;
    var scrollable = Scrollable.maybeOf(context);
    while (scrollable != null) {
      final position = scrollable.position;
      final axis = position.axis;
      if (_tracks[axis]!.position == position) {
        _clearOfTheEdges(position, object, target);
      }
      final outer = scrollable.context.findRenderObject();
      if (outer == null) return;
      object = outer;
      context = scrollable.context;
      scrollable = Scrollable.maybeOf(context);
    }
  }

  void _clearOfTheEdges(
    ScrollPosition position,
    RenderObject object,
    RenderObject target,
  ) {
    final band = _fades(position.axis) ? _fadeSize : 0.0;
    final edge = position.axis == Axis.vertical
        ? ScrollAreaPinnedEdge.top
        : ScrollAreaPinnedEdge.start;
    final covered = _pinned.holds(edge, target) ? 0.0 : _pinned[edge];
    final near = math.max(band, covered);
    final viewport = RenderAbstractViewport.maybeOf(object);
    if (near == 0 || viewport == null || !position.hasPixels) return;
    final rect = MatrixUtils.transformRect(
      target.getTransformTo(object),
      target.paintBounds,
    );
    final leading = viewport.getOffsetToReveal(object, 0, rect: rect).offset;
    final trailing = viewport.getOffsetToReveal(object, 1, rect: rect).offset;
    if (leading - trailing < near + band) return;
    final pixels = position.pixels;
    final double next;
    if (leading - pixels < near) {
      next = leading - near;
    } else if (pixels - trailing < band) {
      next = trailing + band;
    } else {
      return;
    }
    _tracks[position.axis]!.moveTo((_) => next);
  }

  Widget _faded(Axis axis, Widget child) {
    final track = _tracks[axis]!;
    final size = _fadeSize;
    final hiddenStart = _ringed ? 0.0 : track.hiddenStart;
    final hiddenEnd = _ringed ? 0.0 : track.hiddenEnd;
    final (leading, trailing) = switch (track.metrics?.axisDirection) {
      AxisDirection.up => (Alignment.bottomCenter, Alignment.topCenter),
      AxisDirection.left => (Alignment.centerRight, Alignment.centerLeft),
      AxisDirection.right => (Alignment.centerLeft, Alignment.centerRight),
      _ => (Alignment.topCenter, Alignment.bottomCenter),
    };
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) {
        final length = axis == Axis.vertical ? bounds.height : bounds.width;
        if (length <= 0) {
          return const LinearGradient(
            colors: [_opaque, _opaque],
          ).createShader(bounds);
        }
        final start = math.min(size, hiddenStart);
        final end = math.min(size, hiddenEnd);
        final room = math.max(length, start + end);
        return LinearGradient(
          begin: leading,
          end: trailing,
          colors: const [_clear, _opaque, _opaque, _clear],
          stops: [0, start / room, 1 - end / room, 1],
        ).createShader(bounds);
      },
      child: child,
    );
  }

  Widget _scroller(Axis axis, ScrollController controller, Widget child) =>
      SingleChildScrollView(
        controller: controller,
        scrollDirection: axis,
        physics: const ClampingScrollPhysics(),
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final colors = ids.colors;
    final parts = _Parts(widget.children ?? [widget.child!]);
    assert(
      parts.ownScroller || widget.controller == null,
      'A ScrollArea with a ScrollAreaViewport scrolls the app scroll view, '
      'so give the controller to that scroll view.',
    );
    for (final axis in parts.repeated) {
      _warnHere(
        'two ScrollAreaScrollbars scroll the ${axis.name} axis; '
        'the last one is placed.',
      );
    }
    final orientation =
        widget.orientation ?? parts.declared ?? ScrollAreaOrientation.vertical;
    if (orientation != _orientation || parts.ownScroller != _ownScroller) {
      final modeChanged = parts.ownScroller != _ownScroller;
      _orientation = orientation;
      _ownScroller = parts.ownScroller;
      for (final axis in Axis.values) {
        if (modeChanged || !_scrolls(axis)) _tracks[axis]!.forget();
      }
      _overflows = _anyOverflow;
    }
    for (final axis in parts.sides.keys.where((axis) => !_scrolls(axis))) {
      _warnHere(
        'a ScrollAreaScrollbar scrolls the ${axis.name} axis, which the '
        'ScrollArea orientation leaves out.',
      );
    }
    _fadeSize = ids.dimension(_fadeSizes[widget.size]!);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final corners = ScrollAreaContainerCorners.maybeOf(context);
    final border = corners?.border ?? 0;
    final topRadius = math.max(0.0, (corners?.top ?? 0) - border);
    final bottomRadius = math.max(0.0, (corners?.bottom ?? 0) - border);
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    Widget content = ScrollAreaContainerCorners(
      top: 0,
      bottom: 0,
      border: 0,
      child: parts.content,
    );
    if (_ownScroller) {
      final onlyHorizontal = orientation == ScrollAreaOrientation.horizontal;
      if (_scrolls(Axis.horizontal)) {
        content = _scroller(
          Axis.horizontal,
          onlyHorizontal
              ? widget.controller ?? _localHorizontal
              : _localHorizontal,
          content,
        );
      }
      if (_scrolls(Axis.vertical)) {
        content = _scroller(
          Axis.vertical,
          widget.controller ?? _localVertical,
          content,
        );
      }
    }
    content = ScrollConfiguration(
      key: _scrollers,
      behavior: ScrollConfiguration.of(
        context,
      ).copyWith(scrollbars: false, overscroll: false),
      child: content,
    );

    final faded = [
      for (final axis in const [Axis.horizontal, Axis.vertical])
        if (_fades(axis)) axis,
    ];
    if (faded.isNotEmpty) {
      content = ListenableBuilder(
        listenable: Listenable.merge([for (final axis in faded) _tracks[axis]]),
        builder: (context, child) {
          var masked = child!;
          for (final axis in faded) {
            masked = _faded(axis, masked);
          }
          return masked;
        },
        child: content,
      );
    }

    content = NotificationListener<Notification>(
      onNotification: _onNotification,
      child: content,
    );

    Widget area = Stack(
      fit: StackFit.passthrough,
      children: [
        content,
        Positioned.fill(
          child: _Bars(
            variant: widget.variant,
            size: widget.size,
            axes: {
              for (final axis in Axis.values)
                if (_scrolls(axis)) axis,
            },
            sides: {
              for (final axis in Axis.values)
                axis: parts.sides[axis] ?? _Side.end,
            },
            corner: parts.corner,
            cornerFocus: _corner,
            tracks: _tracks,
            activity: _activity,
            pinned: _pinned,
            topRadius: topRadius,
            bottomRadius: bottomRadius,
            rtl: rtl,
            reduced: reduced,
          ),
        ),
      ],
    );

    area = MouseRegion(
      onEnter: (_) => _activity.hovering = true,
      onExit: (_) => _activity.hovering = false,
      child: area,
    );
    area = Listener(onPointerSignal: _onPointerSignal, child: area);

    final ringShape = ids.shape(
      radius: topRadius,
      side: _ringed
          ? BorderSide(color: colors.borderPrimaryStrong)
          : BorderSide.none,
    );
    area = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(shape: ringShape),
      child: area,
    );
    area = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(
        shape: ids.shape(
          radius: topRadius,
          side: FocusRing.around(
            colors,
            InteractiveState(focusVisible: _ringed),
          ),
        ),
      ),
      child: area,
    );

    area = Focus(
      focusNode: _stop,
      canRequestFocus: _tabStop,
      skipTraversal: !_tabStop,
      includeSemantics: false,
      onKeyEvent: _onKey,
      child: area,
    );
    area = ScrollAreaPinnedScope(extents: _pinned, child: area);

    final label = widget.semanticLabel;
    return Semantics(
      container: label != null || _tabStop,
      role: label == null ? null : SemanticsRole.region,
      label: label,
      focusable: _tabStop ? true : null,
      focused: _tabStop ? _focused : null,
      explicitChildNodes: true,
      child: area,
    );
  }
}

class _Bars extends StatefulWidget {
  const _Bars({
    required this.variant,
    required this.size,
    required this.axes,
    required this.sides,
    required this.corner,
    required this.cornerFocus,
    required this.tracks,
    required this.activity,
    required this.pinned,
    required this.topRadius,
    required this.bottomRadius,
    required this.rtl,
    required this.reduced,
  });

  final ScrollAreaVariant variant;
  final IdsSize size;
  final Set<Axis> axes;
  final Map<Axis, _Side> sides;
  final ScrollAreaCorner? corner;
  final FocusNode cornerFocus;
  final Map<Axis, _AxisTrack> tracks;
  final _Activity activity;
  final ScrollAreaPinnedExtents pinned;
  final double topRadius;
  final double bottomRadius;
  final bool rtl;
  final bool reduced;

  @override
  State<_Bars> createState() => _BarsState();
}

class _BarsState extends State<_Bars> {
  static const _thicknesses = {IdsSize.standard: 8.0, IdsSize.tiny: 6.0};
  static const _gap = 2.0;
  static const _grow = 2.0;
  static const _minThumb = 20.0;
  static const _hideDelay = Duration(milliseconds: 300);
  static const _roundExponent = 2.0;
  static const _squircleExponent = 4.0;

  final _shown = <Axis, bool>{};
  final _hideTimers = <Axis, Timer>{};
  Size? _cornerSize;

  late final Listenable _sources = Listenable.merge([
    ...widget.tracks.values,
    widget.activity,
    widget.pinned,
  ]);

  @override
  void initState() {
    super.initState();
    _sources.addListener(_changed);
    for (final axis in Axis.values) {
      _shown[axis] = _wanted(axis);
    }
  }

  @override
  void didUpdateWidget(_Bars oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _sources.removeListener(_changed);
    for (final timer in _hideTimers.values) {
      timer.cancel();
    }
    super.dispose();
  }

  bool _wanted(Axis axis) {
    if (widget.variant == ScrollAreaVariant.none ||
        !widget.axes.contains(axis)) {
      return false;
    }
    if (widget.variant == ScrollAreaVariant.always) return true;
    final overflows = widget.tracks[axis]!.overflows;
    if (widget.variant == ScrollAreaVariant.auto) return overflows;
    final activity = widget.activity;
    return overflows &&
        (activity.hovering || activity.scrolling || activity.dragging != null);
  }

  void _sync() {
    for (final axis in Axis.values) {
      if (_wanted(axis)) {
        _hideTimers.remove(axis)?.cancel();
        _shown[axis] = true;
      } else if (_shown[axis]! && !_hideTimers.containsKey(axis)) {
        if (widget.reduced) {
          _shown[axis] = false;
        } else {
          _hideTimers[axis] = Timer(_hideDelay, () {
            _hideTimers.remove(axis);
            if (mounted) setState(() => _shown[axis] = false);
          });
        }
      }
    }
  }

  void _changed() {
    if (mounted) setState(_sync);
  }

  void _cornerResized(Size size) {
    if (mounted && size != _cornerSize) setState(() => _cornerSize = size);
  }

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final colors = ids.colors;
    final gap = ids.dimension(_gap);
    final thickness = ids.dimension(_thicknesses[widget.size]!);
    final exponent = ids.cornerShape == IdsCornerShape.squircle
        ? _squircleExponent
        : _roundExponent;
    final minThumb = ids.dimension(_minThumb);

    double clearOfCurve(double radius) {
      if (radius <= gap) return gap;
      final along =
          radius *
          math.pow(
            1 - math.pow((radius - gap) / radius, exponent),
            1 / exponent,
          );
      return gap + radius - along;
    }

    bool cornerSquareFits(double radius) =>
        radius * (1 - math.pow(2, -1 / exponent)) <= gap;

    double radiusAt(_Side horizontalSide) =>
        horizontalSide == _Side.start ? widget.topRadius : widget.bottomRadius;

    return LayoutBuilder(
      builder: (context, constraints) {
        final box = constraints.biggest;
        final children = <Widget>[];
        final drawn = widget.variant != ScrollAreaVariant.none;
        final sides = widget.sides;

        for (final axis in const [Axis.horizontal, Axis.vertical]) {
          if (!drawn || !widget.axes.contains(axis)) continue;
          final track = widget.tracks[axis]!;
          final cross = flipAxis(axis);
          final crossShows =
              widget.axes.contains(cross) && widget.tracks[cross]!.overflows;
          final side = sides[axis]!;

          double takenAt(_Side end) {
            if (sides[cross] != end) return 0;
            final cornerSize = _cornerSize;
            final cornerLength =
                widget.corner?.child == null || cornerSize == null
                ? 0.0
                : (axis == Axis.vertical
                          ? cornerSize.height
                          : cornerSize.width) +
                      gap;
            return math.max(crossShows ? gap + thickness : 0.0, cornerLength);
          }

          final (startRadius, endRadius) = axis == Axis.vertical
              ? (widget.topRadius, widget.bottomRadius)
              : (radiusAt(side), radiusAt(side));
          final pinned =
              widget.pinned[axis == Axis.vertical
                  ? ScrollAreaPinnedEdge.top
                  : ScrollAreaPinnedEdge.start];
          final start = [
            clearOfCurve(startRadius),
            takenAt(_Side.start),
            if (pinned > 0) pinned + gap,
          ].reduce(math.max);
          final end = math.max(clearOfCurve(endRadius), takenAt(_Side.end));
          final length =
              (axis == Axis.vertical ? box.height : box.width) - start - end;
          if (length <= 0) continue;

          var thumb = _Thumb.none;
          final metrics = track.metrics;
          if (metrics != null &&
              track.overflows &&
              (metrics.maxScrollExtent - metrics.minScrollExtent).isFinite) {
            final range = metrics.maxScrollExtent - metrics.minScrollExtent;
            final client = metrics.viewportDimension - pinned;
            final content = client + range;
            final size = clampDouble(
              length * client / content,
              math.min(minThumb, length),
              length,
            );
            final travel = length - size;
            thumb = _Thumb(
              size: size,
              offset:
                  travel *
                  clampDouble(
                    (metrics.pixels - metrics.minScrollExtent) / range,
                    0,
                    1,
                  ),
              scrollPerPixel: travel > 0 ? range / travel : 0,
            );
          }

          children.add(
            _Bar(
              key: ValueKey(axis),
              box: box,
              axis: axis,
              side: side,
              start: start,
              end: end,
              gap: gap,
              thickness: thickness,
              grown: thickness + ids.dimension(_grow),
              thumb: thumb,
              shown: _shown[axis]!,
              live: _wanted(axis),
              variant: widget.variant,
              colors: colors,
              rtl: widget.rtl,
              reduced: widget.reduced,
              track: track,
              activity: widget.activity,
            ),
          );
        }

        final occupied = widget.corner?.child;
        final verticalEnd = (sides[Axis.vertical] == _Side.end) != widget.rtl;
        final bottom = sides[Axis.horizontal] == _Side.end;
        Widget corner(double inset, Widget child, {double? size}) => Positioned(
          left: verticalEnd ? null : inset,
          right: verticalEnd ? inset : null,
          top: bottom ? null : inset,
          bottom: bottom ? inset : null,
          width: size,
          height: size,
          child: child,
        );
        if (occupied != null) {
          children.add(
            corner(
              0,
              _SizeReporter(
                onSize: _cornerResized,
                child: Focus(
                  focusNode: widget.cornerFocus,
                  includeSemantics: false,
                  child: Semantics(container: true, child: occupied),
                ),
              ),
            ),
          );
        } else if (widget.variant == ScrollAreaVariant.always &&
            widget.axes.length == 2 &&
            widget.tracks.values.every((track) => track.overflows) &&
            cornerSquareFits(radiusAt(sides[Axis.horizontal]!))) {
          children.add(
            corner(
              gap,
              size: thickness,
              ExcludeSemantics(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: _trackColor(colors),
                    shape: const CircleBorder(),
                  ),
                ),
              ),
            ),
          );
        }

        return Stack(children: children);
      },
    );
  }
}

Color _trackColor(IdsColors colors) {
  const trackAlpha = 0.5;
  return colors.bgNeutralSoft.withValues(
    alpha: colors.bgNeutralSoft.a * trackAlpha,
  );
}

@immutable
class _Thumb {
  const _Thumb({
    required this.size,
    required this.offset,
    required this.scrollPerPixel,
  });

  static const none = _Thumb(size: 0, offset: 0, scrollPerPixel: 0);

  final double size;
  final double offset;
  final double scrollPerPixel;

  bool get drawn => size > 0;
}

class _Bar extends StatefulWidget {
  const _Bar({
    super.key,
    required this.box,
    required this.axis,
    required this.side,
    required this.start,
    required this.end,
    required this.gap,
    required this.thickness,
    required this.grown,
    required this.thumb,
    required this.shown,
    required this.live,
    required this.variant,
    required this.colors,
    required this.rtl,
    required this.reduced,
    required this.track,
    required this.activity,
  });

  final Size box;
  final Axis axis;
  final _Side side;
  final double start;
  final double end;
  final double gap;
  final double thickness;
  final double grown;
  final _Thumb thumb;
  final bool shown;
  final bool live;
  final ScrollAreaVariant variant;
  final IdsColors colors;
  final bool rtl;
  final bool reduced;
  final _AxisTrack track;
  final _Activity activity;

  @override
  State<_Bar> createState() => _BarState();
}

class _BarState extends State<_Bar> {
  static const _thumbAlpha = 0.6;
  static const _touchGrip = 48.0;
  static const _touchHold = Duration(milliseconds: 100);
  static const _gripPointer = -1;

  bool _hovered = false;
  bool _thumbHovered = false;
  int? _pointer;
  ScrollPosition? _grabbed;
  double _from = 0;
  double _scrollFrom = 0;
  double _ratio = 0;

  bool get _vertical => widget.axis == Axis.vertical;
  bool get _dragging => widget.activity.dragging == widget.axis;

  bool get _fromFar => widget.track.fromFar;

  double _alongGlobal(Offset position) {
    final along = _vertical ? position.dy : position.dx;
    return _fromFar ? -along : along;
  }

  double _alongLocal(Offset position, Size size) {
    final along = _vertical ? position.dy : position.dx;
    final length = _vertical ? size.height : size.width;
    return _fromFar ? length - along : along;
  }

  void _start(int pointer, double along) {
    final position = widget.track.position;
    if (position == null || !position.hasPixels) return;
    _pointer = pointer;
    _grabbed = position;
    _from = along;
    _scrollFrom = position.pixels;
    _ratio = widget.thumb.scrollPerPixel;
    widget.activity.dragging = widget.axis;
  }

  void _move(int pointer, double along) {
    if (_pointer != pointer || widget.track.position != _grabbed) return;
    widget.track.moveTo((_) => _scrollFrom + (along - _from) * _ratio);
  }

  void _end(int pointer) {
    if (_pointer != pointer) return;
    _pointer = null;
    _grabbed = null;
    widget.activity.dragging = null;
  }

  void _pressed(PointerDownEvent event, Size size) {
    final thumb = widget.thumb;
    if (!thumb.drawn ||
        event.kind != PointerDeviceKind.mouse ||
        event.buttons != kPrimaryMouseButton) {
      return;
    }
    final along = _alongLocal(event.localPosition, size);
    if (along < thumb.offset || along > thumb.offset + thumb.size) {
      final direction = along < thumb.offset ? -1.0 : 1.0;
      widget.track.moveTo(
        (metrics) =>
            metrics.pixels +
            direction * metrics.viewportDimension * _pageFraction,
      );
      return;
    }
    _start(event.pointer, _alongGlobal(event.position));
  }

  @override
  void dispose() {
    if (_pointer != null) widget.activity.dragging = null;
    super.dispose();
  }

  @override
  void didUpdateWidget(_Bar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.thumb.drawn) _thumbHovered = false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final duration = widget.reduced ? Duration.zero : IdsMotion.fast;
    final active = _hovered || _dragging;
    final trackColor =
        widget.variant == ScrollAreaVariant.always ||
            (active && widget.thumb.drawn)
        ? _trackColor(colors)
        : _clear;
    final thumbColor = _dragging
        ? colors.textNeutral
        : _thumbHovered
        ? colors.borderNeutralStrong
        : colors.borderNeutralStrong.withValues(
            alpha: colors.borderNeutralStrong.a * _thumbAlpha,
          );
    final thumb = widget.thumb;
    final atEnd = widget.side == _Side.end;
    final physicalEnd = atEnd != widget.rtl;

    final bar = TweenAnimationBuilder<double>(
      tween: Tween(end: active ? widget.grown : widget.thickness),
      duration: duration,
      curve: Curves.easeOut,
      builder: (context, thickness, child) => _vertical
          ? Positioned(
              top: widget.start,
              bottom: widget.end,
              left: physicalEnd ? null : widget.gap,
              right: physicalEnd ? widget.gap : null,
              width: thickness,
              child: child!,
            )
          : Positioned(
              left: widget.rtl ? widget.end : widget.start,
              right: widget.rtl ? widget.start : widget.end,
              top: atEnd ? null : widget.gap,
              bottom: atEnd ? widget.gap : null,
              height: thickness,
              child: child!,
            ),
      child: ExcludeSemantics(
        child: IgnorePointer(
          ignoring: !widget.live,
          child: AnimatedOpacity(
            opacity: widget.shown ? 1 : 0,
            duration: duration,
            curve: Curves.easeOut,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = constraints.biggest;
                return Listener(
                  behavior: HitTestBehavior.translucent,
                  onPointerDown: (event) => _pressed(event, size),
                  onPointerMove: (event) =>
                      _move(event.pointer, _alongGlobal(event.position)),
                  onPointerUp: (event) => _end(event.pointer),
                  onPointerCancel: (event) => _end(event.pointer),
                  child: RawGestureDetector(
                    excludeFromSemantics: true,
                    behavior: HitTestBehavior.translucent,
                    gestures: {
                      EagerGestureRecognizer:
                          GestureRecognizerFactoryWithHandlers<
                            EagerGestureRecognizer
                          >(
                            () => EagerGestureRecognizer(
                              supportedDevices: const {PointerDeviceKind.mouse},
                            ),
                            (_) {},
                          ),
                    },
                    child: MouseRegion(
                      opaque: false,
                      onEnter: (_) => setState(() => _hovered = true),
                      onExit: (_) => setState(() => _hovered = false),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: AnimatedContainer(
                              duration: duration,
                              curve: Curves.easeOut,
                              decoration: ShapeDecoration(
                                color: trackColor,
                                shape: const StadiumBorder(),
                              ),
                            ),
                          ),
                          if (thumb.drawn)
                            _vertical
                                ? Positioned(
                                    top: _fromFar ? null : thumb.offset,
                                    bottom: _fromFar ? thumb.offset : null,
                                    height: thumb.size,
                                    left: 0,
                                    right: 0,
                                    child: _thumbBox(thumbColor, duration),
                                  )
                                : Positioned(
                                    left: _fromFar ? null : thumb.offset,
                                    right: _fromFar ? thumb.offset : null,
                                    width: thumb.size,
                                    top: 0,
                                    bottom: 0,
                                    child: _thumbBox(thumbColor, duration),
                                  ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    return Positioned.fill(
      child: Stack(
        children: [bar, if (widget.live && thumb.drawn) _touchArea()],
      ),
    );
  }

  Widget _thumbBox(Color color, Duration duration) => MouseRegion(
    onEnter: (_) => setState(() => _thumbHovered = true),
    onExit: (_) => setState(() => _thumbHovered = false),
    child: AnimatedContainer(
      duration: duration,
      curve: Curves.easeOut,
      decoration: ShapeDecoration(color: color, shape: const StadiumBorder()),
    ),
  );

  Rect _gripOnTheArea() {
    final thumb = widget.thumb;
    final box = widget.box;
    final thickness = widget.thickness;
    final length =
        (_vertical ? box.height : box.width) - widget.start - widget.end;
    final near = _fromFar ? length - thumb.offset - thumb.size : thumb.offset;
    final atEnd = widget.side == _Side.end;
    final Rect rect;
    if (_vertical) {
      rect = Rect.fromLTWH(
        atEnd != widget.rtl ? box.width - widget.gap - thickness : widget.gap,
        widget.start + near,
        thickness,
        thumb.size,
      );
    } else {
      rect = Rect.fromLTWH(
        (widget.rtl ? widget.end : widget.start) + near,
        atEnd ? box.height - widget.gap - thickness : widget.gap,
        thumb.size,
        thickness,
      );
    }
    return Rect.fromCenter(
      center: rect.center,
      width: math.max(rect.width, _touchGrip),
      height: math.max(rect.height, _touchGrip),
    );
  }

  Widget _touchArea() => Positioned.fromRect(
    rect: _gripOnTheArea(),
    child: RawGestureDetector(
      excludeFromSemantics: true,
      behavior: HitTestBehavior.translucent,
      gestures: {
        LongPressGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
              () => LongPressGestureRecognizer(
                duration: _touchHold,
                supportedDevices: const {
                  PointerDeviceKind.touch,
                  PointerDeviceKind.stylus,
                  PointerDeviceKind.invertedStylus,
                },
              ),
              (recognizer) => recognizer
                ..onLongPressStart = ((details) =>
                    _start(_gripPointer, _alongGlobal(details.globalPosition)))
                ..onLongPressMoveUpdate = ((details) =>
                    _move(_gripPointer, _alongGlobal(details.globalPosition)))
                ..onLongPressEnd = ((_) => _end(_gripPointer))
                ..onLongPressCancel = (() => _end(_gripPointer)),
            ),
      },
    ),
  );
}

class _SizeReporter extends SingleChildRenderObjectWidget {
  const _SizeReporter({required this.onSize, super.child});

  final ValueChanged<Size> onSize;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSizeReporter(onSize);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSizeReporter renderObject,
  ) {
    renderObject.onSize = onSize;
  }
}

class _RenderSizeReporter extends RenderProxyBox {
  _RenderSizeReporter(this.onSize);

  ValueChanged<Size> onSize;
  Size? _reported;

  @override
  void performLayout() {
    super.performLayout();
    if (size == _reported) return;
    final reported = _reported = size;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (attached && _reported == reported) onSize(reported);
    });
  }
}
