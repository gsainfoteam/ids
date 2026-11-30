import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../theme/ids_provider.dart';
import '../../../tokens/ids_enums.dart';
import '../../../tokens/ids_motion.dart';

enum ScrollAreaVariant { auto, always, hover, none }

enum ScrollAreaOrientation { vertical, horizontal, both }

class ScrollArea extends StatefulWidget {
  const ScrollArea({
    super.key,
    this.variant = ScrollAreaVariant.hover,
    this.size = IdsSize.standard,
    this.orientation = ScrollAreaOrientation.vertical,
    this.fade = false,
    this.controller,
    required this.child,
  });

  final ScrollAreaVariant variant;
  final IdsSize size;
  final ScrollAreaOrientation orientation;
  final bool fade;
  final ScrollController? controller;
  final Widget child;

  @override
  State<ScrollArea> createState() => _ScrollAreaState();
}

class _ScrollAreaState extends State<ScrollArea> {
  static const _thicknesses = {IdsSize.standard: 8.0, IdsSize.tiny: 6.0};
  static const _fadeSizes = {IdsSize.standard: 24.0, IdsSize.tiny: 16.0};
  static const _gap = 2.0;
  static const _thumbAlpha = 0.6;
  static const _trackAlpha = 0.5;
  static const _timeToFade = Duration(milliseconds: 300);
  static const _clear = Color(0x00000000);
  static const _opaque = Color(0xFF000000);

  final _localVertical = ScrollController();
  final _localHorizontal = ScrollController();
  bool _hovering = false;
  final _scrollers = GlobalKey();
  final _hidden = <Axis, ({double start, double end})>{};

  bool get _onlyHorizontal =>
      widget.orientation == ScrollAreaOrientation.horizontal;

  ScrollController get _vertical =>
      _onlyHorizontal ? _localVertical : widget.controller ?? _localVertical;

  ScrollController get _horizontal => _onlyHorizontal
      ? widget.controller ?? _localHorizontal
      : _localHorizontal;

  int _depthOf(Axis axis) =>
      axis == Axis.horizontal &&
          widget.orientation == ScrollAreaOrientation.both
      ? 1
      : 0;

  @override
  void dispose() {
    _localVertical.dispose();
    _localHorizontal.dispose();
    super.dispose();
  }

  bool _track(ScrollMetrics metrics, int depth) {
    if (depth != _depthOf(metrics.axis)) return false;
    final hidden = (
      start: math.max(0.0, metrics.pixels - metrics.minScrollExtent),
      end: math.max(0.0, metrics.maxScrollExtent - metrics.pixels),
    );
    if (_hidden[metrics.axis] != hidden) {
      setState(() => _hidden[metrics.axis] = hidden);
    }
    return false;
  }

  Widget _faded(Axis axis, double size, Widget child) {
    final hidden = _hidden[axis] ?? (start: 0.0, end: 0.0);
    final direction = Directionality.of(context);
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) {
        final length = axis == Axis.vertical ? bounds.height : bounds.width;
        if (length <= 0) {
          return const LinearGradient(
            colors: [_opaque, _opaque],
          ).createShader(bounds);
        }
        final start = math.min(size, hidden.start) / length;
        final end = math.min(size, hidden.end) / length;
        return LinearGradient(
          begin: axis == Axis.vertical
              ? Alignment.topCenter
              : AlignmentDirectional.centerStart,
          end: axis == Axis.vertical
              ? Alignment.bottomCenter
              : AlignmentDirectional.centerEnd,
          colors: const [_clear, _opaque, _opaque, _clear],
          stops: [0, start, 1 - end, 1],
        ).createShader(bounds, textDirection: direction);
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final colors = ids.colors;
    final thickness = ids.dimension(_thicknesses[widget.size]!);
    final gap = ids.dimension(_gap);
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final variant = widget.variant;
    final orientation = widget.orientation;
    final scrollsVertically = orientation != ScrollAreaOrientation.horizontal;
    final scrollsHorizontally = orientation != ScrollAreaOrientation.vertical;

    Widget bar(Axis axis, ScrollController controller, Widget child) {
      if (variant == ScrollAreaVariant.none) return child;
      return RawScrollbar(
        controller: controller,
        thumbVisibility: variant != ScrollAreaVariant.hover || _hovering,
        trackVisibility: variant == ScrollAreaVariant.always,
        thickness: thickness,
        radius: Radius.circular(thickness / 2),
        trackRadius: Radius.circular(thickness / 2),
        thumbColor: colors.borderNeutralStrong.withValues(
          alpha: colors.borderNeutralStrong.a * _thumbAlpha,
        ),
        trackColor: colors.bgNeutralSoft.withValues(
          alpha: colors.bgNeutralSoft.a * _trackAlpha,
        ),
        trackBorderColor: _clear,
        crossAxisMargin: gap,
        mainAxisMargin: gap,
        fadeDuration: reduced ? Duration.zero : IdsMotion.fast,
        timeToFade: _timeToFade,
        interactive: true,
        padding: EdgeInsets.zero,
        notificationPredicate: (notification) =>
            notification.depth == _depthOf(axis) &&
            notification.metrics.axis == axis,
        child: child,
      );
    }

    Widget scroller(Axis axis, ScrollController controller, Widget child) =>
        SingleChildScrollView(
          controller: controller,
          scrollDirection: axis,
          physics: const ClampingScrollPhysics(),
          child: child,
        );

    Widget content = widget.child;
    if (scrollsHorizontally) {
      content = scroller(Axis.horizontal, _horizontal, content);
    }
    if (scrollsVertically) {
      content = scroller(Axis.vertical, _vertical, content);
    }
    content = ScrollConfiguration(
      key: _scrollers,
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: content,
    );
    if (widget.fade) {
      final fadeSize = ids.dimension(_fadeSizes[widget.size]!);
      if (scrollsHorizontally) {
        content = _faded(Axis.horizontal, fadeSize, content);
      }
      if (scrollsVertically) {
        content = _faded(Axis.vertical, fadeSize, content);
      }
      content = NotificationListener<ScrollMetricsNotification>(
        onNotification: (notification) =>
            _track(notification.metrics, notification.depth),
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) =>
              _track(notification.metrics, notification.depth),
          child: content,
        ),
      );
    }
    if (scrollsHorizontally) {
      content = bar(Axis.horizontal, _horizontal, content);
    }
    if (scrollsVertically) content = bar(Axis.vertical, _vertical, content);

    if (variant != ScrollAreaVariant.hover) return content;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: content,
    );
  }
}
