import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

class ScrollAreaContainerCorners extends InheritedWidget {
  const ScrollAreaContainerCorners({
    super.key,
    required this.top,
    required this.bottom,
    required this.border,
    required super.child,
  });

  final double top;
  final double bottom;
  final double border;

  static ScrollAreaContainerCorners? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ScrollAreaContainerCorners>();

  @override
  bool updateShouldNotify(ScrollAreaContainerCorners oldWidget) =>
      oldWidget.top != top ||
      oldWidget.bottom != bottom ||
      oldWidget.border != border;
}

enum ScrollAreaPinnedEdge { top, start }

abstract interface class ScrollAreaPinner {
  bool pins(RenderObject target);
}

class ScrollAreaPinnedExtents extends ChangeNotifier {
  final _extents = {
    for (final edge in ScrollAreaPinnedEdge.values) edge: <Object, double>{},
  };

  double operator [](ScrollAreaPinnedEdge edge) =>
      _extents[edge]!.values.fold(0.0, math.max);

  bool holds(ScrollAreaPinnedEdge edge, RenderObject target) => _extents[edge]!
      .keys
      .any((owner) => owner is ScrollAreaPinner && owner.pins(target));

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void report(ScrollAreaPinnedEdge edge, Object owner, double? extent) {
    if (_disposed) return;
    final extents = _extents[edge]!;
    if (extents[owner] == extent) return;
    if (extent == null) {
      extents.remove(owner);
    } else {
      extents[owner] = extent;
    }
    notifyListeners();
  }
}

class ScrollAreaPinnedScope extends InheritedWidget {
  const ScrollAreaPinnedScope({
    super.key,
    required this.extents,
    required super.child,
  });

  final ScrollAreaPinnedExtents extents;

  static ScrollAreaPinnedExtents? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ScrollAreaPinnedScope>()
      ?.extents;

  @override
  bool updateShouldNotify(ScrollAreaPinnedScope oldWidget) =>
      oldWidget.extents != extents;
}

class ScrollAreaPinned extends SingleChildRenderObjectWidget {
  const ScrollAreaPinned({super.key, required this.edge, super.child});

  final ScrollAreaPinnedEdge edge;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPinned(edge, ScrollAreaPinnedScope.maybeOf(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderPinned).retarget(
      edge,
      ScrollAreaPinnedScope.maybeOf(context),
    );
  }
}

class _RenderPinned extends RenderProxyBox {
  _RenderPinned(this._edge, this._extents);

  ScrollAreaPinnedEdge _edge;
  ScrollAreaPinnedExtents? _extents;
  double? _reported;

  void retarget(ScrollAreaPinnedEdge edge, ScrollAreaPinnedExtents? extents) {
    if (edge == _edge && extents == _extents) return;
    _withdraw();
    _edge = edge;
    _extents = extents;
    markNeedsLayout();
  }

  void _withdraw() {
    final extents = _extents;
    if (extents == null || _reported == null) return;
    final edge = _edge;
    _reported = null;
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => extents.report(edge, this, null),
    );
  }

  @override
  void performLayout() {
    super.performLayout();
    final extents = _extents;
    final extent = _edge == ScrollAreaPinnedEdge.top ? size.height : size.width;
    if (extents == null || extent == _reported) return;
    _reported = extent;
    final edge = _edge;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (attached && _reported == extent && _extents == extents) {
        extents.report(edge, this, extent);
      }
    });
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    markNeedsLayout();
  }

  @override
  void detach() {
    _withdraw();
    super.detach();
  }
}
