import 'dart:math' as math;

import 'package:flutter/material.dart' show Icons;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../../theme/ids_provider.dart';
import '../../../tokens/ids_enums.dart';
import '../icon_toggle/icon_toggle.dart';

enum MarqueeDirection { start, end, up, down }

enum MarqueeVariant { fade, plain }

enum MarqueeSpeed { slow, normal, fast }

const _pixelsPerSecond = {
  MarqueeSpeed.slow: 25.0,
  MarqueeSpeed.normal: 50.0,
  MarqueeSpeed.fast: 100.0,
};

class Marquee extends StatefulWidget {
  const Marquee({
    super.key,
    required this.semanticLabel,
    this.direction = MarqueeDirection.start,
    this.speed = MarqueeSpeed.normal,
    this.pixelsPerSecond,
    this.playing,
    this.defaultPlaying = true,
    this.onPlayingChange,
    this.variant = MarqueeVariant.fade,
    this.size = IdsSize.standard,
    this.children = const [],
  }) : assert(playing == null || defaultPlaying == true),
       assert(pixelsPerSecond == null || pixelsPerSecond > 0);

  final String semanticLabel;
  final MarqueeDirection direction;
  final MarqueeSpeed speed;
  final double? pixelsPerSecond;
  final bool? playing;
  final bool defaultPlaying;
  final ValueChanged<bool>? onPlayingChange;
  final MarqueeVariant variant;
  final IdsSize size;
  final List<Widget> children;

  @override
  State<Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<Marquee> with SingleTickerProviderStateMixin {
  static const _gap = 32.0;
  static const _maxFade = 80.0;

  final _scroll = ScrollController();
  late final Ticker _ticker = createTicker(_tick);
  late bool _playing = widget.playing ?? widget.defaultPlaying;
  bool _hovered = false;
  bool _focused = false;
  Duration _last = Duration.zero;
  double _distance = 0;

  bool get _isPlaying => widget.playing ?? _playing;
  bool get _vertical =>
      widget.direction == MarqueeDirection.up ||
      widget.direction == MarqueeDirection.down;
  bool get _backward =>
      widget.direction == MarqueeDirection.end ||
      widget.direction == MarqueeDirection.down;
  double get _speed =>
      widget.pixelsPerSecond ?? _pixelsPerSecond[widget.speed]!;

  @override
  void dispose() {
    _ticker.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _setPlaying(bool playing) {
    if (playing == _isPlaying) return;
    if (widget.playing == null) setState(() => _playing = playing);
    widget.onPlayingChange?.call(playing);
  }

  double? _loopLength() {
    if (!_scroll.hasClients) return null;
    final position = _scroll.position;
    if (!position.hasContentDimensions) return null;
    final viewport = position.viewportDimension;
    final content = (position.maxScrollExtent + viewport - _gap) / 2;
    return content + _gap;
  }

  void _tick(Duration elapsed) {
    final delta =
        (elapsed - _last).inMicroseconds / Duration.microsecondsPerSecond;
    _last = elapsed;
    final loop = _loopLength();
    if (loop == null || loop <= 0) return;
    _distance = (_distance + delta * _speed) % loop;
    _scroll.jumpTo(_backward ? loop - _distance : _distance);
  }

  void _sync(bool moving) {
    final shouldRun = moving && _isPlaying && !_hovered && !_focused;
    if (shouldRun && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!shouldRun && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final theme = ids.resolved;
    final reduced =
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
    final pause = reduced
        ? null
        : widget.children.whereType<MarqueePause>().lastOrNull;
    final items = widget.children.whereType<MarqueePause>().isEmpty
        ? widget.children
        : [
            for (final child in widget.children)
              if (child is! MarqueePause) child,
          ];
    final gap = theme.dimension(_gap);
    final axis = _vertical ? Axis.vertical : Axis.horizontal;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sync(!reduced);
    });

    final Widget viewport;
    if (reduced) {
      viewport = Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: gap,
        runSpacing: gap,
        children: [for (final item in items) _Item(child: item)],
      );
    } else {
      viewport = LayoutBuilder(
        builder: (context, constraints) {
          final extent = _vertical
              ? constraints.maxHeight
              : constraints.maxWidth;
          assert(extent.isFinite, 'A vertical Marquee needs a bounded height.');
          Widget copy() => ConstrainedBox(
            constraints: _vertical
                ? BoxConstraints(minHeight: extent)
                : BoxConstraints(minWidth: extent),
            child: _Spread(
              vertical: _vertical,
              gap: gap,
              children: [for (final item in items) _Item(child: item)],
            ),
          );
          final scroller = SingleChildScrollView(
            controller: _scroll,
            scrollDirection: axis,
            physics: const NeverScrollableScrollPhysics(),
            child: _vertical
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: gap,
                    children: [
                      copy(),
                      ExcludeSemantics(child: copy()),
                    ],
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: gap,
                    children: [
                      copy(),
                      ExcludeSemantics(child: copy()),
                    ],
                  ),
          );
          return widget.variant == MarqueeVariant.fade
              ? ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (bounds) {
                    final fade = math.min(
                      (_vertical ? bounds.height : bounds.width) * .15,
                      theme.dimension(_maxFade),
                    );
                    final total = _vertical ? bounds.height : bounds.width;
                    final stop = total == 0 ? 0.0 : fade / total;
                    return LinearGradient(
                      begin: _vertical
                          ? Alignment.topCenter
                          : Alignment.centerLeft,
                      end: _vertical
                          ? Alignment.bottomCenter
                          : Alignment.centerRight,
                      colors: const [
                        Color(0x00000000),
                        Color(0xff000000),
                        Color(0xff000000),
                        Color(0x00000000),
                      ],
                      stops: [0, stop, 1 - stop, 1],
                    ).createShader(bounds);
                  },
                  child: scroller,
                )
              : scroller;
        },
      );
    }

    return _MarqueeScope(
      size: widget.size,
      playing: _isPlaying,
      setPlaying: _setPlaying,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: widget.semanticLabel,
        child: MouseRegion(
          onEnter: (_) {
            _hovered = true;
            _sync(!reduced);
          },
          onExit: (_) {
            _hovered = false;
            _sync(!reduced);
          },
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onFocusChange: (focused) {
              _focused = focused;
              _sync(!reduced);
            },
            child: Row(
              spacing: theme.dimension(8),
              children: [
                Expanded(child: ClipRect(child: viewport)),
                ?pause,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Spread extends StatelessWidget {
  const _Spread({
    required this.vertical,
    required this.gap,
    required this.children,
  });

  final bool vertical;
  final double gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => vertical
      ? Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          spacing: gap,
          children: children,
        )
      : Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: gap,
          children: children,
        );
}

class _Item extends StatelessWidget {
  const _Item({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      child is MarqueeItem ? child : MarqueeItem(child: child);
}

class MarqueeItem extends StatelessWidget {
  const MarqueeItem({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      DefaultTextStyle.merge(softWrap: false, maxLines: 1, child: child);
}

class MarqueePause extends StatelessWidget {
  const MarqueePause({super.key, this.icon, this.semanticLabel});

  final Widget Function(BuildContext context, bool playing)? icon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_MarqueeScope>();
    assert(scope != null, 'MarqueePause must be rendered inside a Marquee.');
    final ids = IdsProvider.of(context);
    return IconToggle(
      variant: IdsVariant.ghost,
      size: scope!.size,
      pressed: !scope.playing,
      onPressedChange: (paused) => scope.setPlaying(!paused),
      icon:
          icon?.call(context, scope.playing) ??
          Icon(scope.playing ? Icons.pause : Icons.play_arrow),
      semanticLabel: semanticLabel ?? ids.messages.commonPause,
    );
  }
}

class _MarqueeScope extends InheritedWidget {
  const _MarqueeScope({
    required this.size,
    required this.playing,
    required this.setPlaying,
    required super.child,
  });

  final IdsSize size;
  final bool playing;
  final ValueChanged<bool> setPlaying;

  @override
  bool updateShouldNotify(_MarqueeScope old) =>
      size != old.size || playing != old.playing;
}
