import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../../theme/ids_provider.dart';
import '../../../tokens/ids_enums.dart';
import '../../../tokens/ids_motion.dart';
import '../../../tokens/ids_typography.dart';

enum ProgressColorScheme {
  primary,
  secondary,
  tertiary,
  neutral,
  info,
  success,
  warning,
  danger,
}

const _floatSlack = 1e-9;

double _percentOf(double value, double max) {
  final scaled = value * 100;
  return scaled.isFinite ? scaled / max : value / max * 100;
}

class ProgressState {
  const ProgressState._({
    required this.value,
    required this.max,
    required this.valueLabel,
    required this.size,
    required this.colorScheme,
  });

  final double? value;
  final double max;
  final String? valueLabel;
  final IdsSize size;
  final ProgressColorScheme colorScheme;

  double? get percent => value == null ? null : _percentOf(value!, max);

  bool get indeterminate => value == null;

  bool get complete => value != null && value! >= max;
}

class Progress extends StatefulWidget {
  const Progress({
    super.key,
    this.value,
    this.max = 100,
    this.size = IdsSize.standard,
    this.colorScheme = ProgressColorScheme.primary,
    this.getValueLabel,
    this.semanticLabel,
    this.children = const [],
  });

  final double? value;
  final double max;
  final IdsSize size;
  final ProgressColorScheme colorScheme;
  final String Function(double value, double max)? getValueLabel;
  final String? semanticLabel;
  final List<Widget> children;

  static const _defaultMax = 100.0;

  static ProgressState _of(BuildContext context, String part) {
    final state = context
        .dependOnInheritedWidgetOfExactType<_ProgressScope>()
        ?.state;
    assert(state != null, '$part must be rendered inside a Progress.');
    return state!;
  }

  ProgressState _resolve() {
    final validMax = max.isFinite && max > 0;
    final safeMax = validMax ? max : _defaultMax;
    final given = value;
    final clamped = given == null || !validMax || !given.isFinite
        ? null
        : given.clamp(0, safeMax).toDouble();
    return ProgressState._(
      value: clamped,
      max: safeMax,
      valueLabel: clamped == null
          ? null
          : getValueLabel?.call(clamped, safeMax) ??
                '${(_percentOf(clamped, safeMax) + _floatSlack).floor()}%',
      size: size,
      colorScheme: colorScheme,
    );
  }

  String? _problem() {
    if (!max.isFinite || max <= 0) {
      return 'max must be a positive number, got $max. It renders as indeterminate.';
    }
    final given = value;
    if (given == null) return null;
    if (!given.isFinite) return 'value must be a finite number, got $given.';
    if (given < 0 || given > max) {
      return 'value $given is outside 0..$max and is clamped.';
    }
    return null;
  }

  bool get _named =>
      semanticLabel != null || children.any((child) => child is ProgressLabel);

  @override
  State<Progress> createState() => _ProgressRoot();
}

class _ProgressRoot extends State<Progress> {
  static const _gap = 8.0;

  @override
  void initState() {
    super.initState();
    _warn(null);
  }

  @override
  void didUpdateWidget(Progress oldWidget) {
    super.didUpdateWidget(oldWidget);
    _warn(oldWidget);
  }

  void _warn(Progress? old) {
    if (!kDebugMode) return;
    final changed =
        old == null || old.value != widget.value || old.max != widget.max;
    final problem = changed ? widget._problem() : null;
    if (problem != null) debugPrint('[IDS] Progress: $problem');
    if (!widget._named && (old == null || old._named)) {
      debugPrint(
        '[IDS] Progress: add a ProgressLabel or a semanticLabel so it has a name.',
      );
    }
  }

  Widget _header(List<Widget> row, double gap) {
    final labelled = row.any((child) => child is ProgressLabel);
    return _Header(
      spacing: gap,
      children: [
        for (final child in row) ...[
          if (!labelled && child is ProgressValue) const Spacer(),
          switch (child) {
            ProgressLabel() => Expanded(child: child),
            ProgressValue() => child,
            _ => Flexible(child: child),
          },
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ids = IdsProvider.of(context);
    final state = widget._resolve();
    final children = widget.children;
    final trackIndex = children.indexWhere((child) => child is ProgressTrack);
    final leading = trackIndex == -1
        ? children
        : children.sublist(0, trackIndex);
    final trailing = trackIndex == -1
        ? const <Widget>[]
        : [
            ...children
                .skip(trackIndex + 1)
                .where((child) => child is! ProgressTrack),
          ];
    final gap = ids.dimension(_gap);

    return _ProgressScope(
      state: state,
      child: MergeSemantics(
        child: Semantics(
          label: widget.semanticLabel,
          value: state.valueLabel,
          child: ExcludeSemantics(
            excluding: widget.semanticLabel != null,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: [
                if (leading.isNotEmpty) _header(leading, gap),
                trackIndex == -1 ? const ProgressTrack() : children[trackIndex],
                if (trailing.isNotEmpty) _header(trailing, gap),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends Row {
  const _Header({required super.spacing, required super.children})
    : super(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
      );

  @override
  RenderFlex createRenderObject(BuildContext context) => _RenderHeader(
    textDirection: getEffectiveTextDirection(context),
    spacing: spacing,
  );
}

class _RenderHeader extends RenderFlex {
  _RenderHeader({super.textDirection, super.spacing})
    : super(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
      );

  static FlexParentData _slot(RenderBox child) =>
      child.parentData! as FlexParentData;

  static int _flex(RenderBox child) => _slot(child).flex ?? 0;

  @override
  void performLayout() {
    if (!constraints.hasBoundedWidth) return super.performLayout();
    final children = getChildrenAsList();
    final width = constraints.maxWidth;
    final tallest = constraints.maxHeight;
    var free = width - spacing * (children.length - 1);
    for (final child in children.where((child) => _flex(child) == 0)) {
      child.layout(
        BoxConstraints(maxWidth: math.max(0, free), maxHeight: tallest),
        parentUsesSize: true,
      );
      free -= child.size.width;
    }
    final flexible = children.where((child) => _flex(child) > 0);
    final shares = flexible.fold(0, (sum, child) => sum + _flex(child));
    for (final child in flexible) {
      final share = math.max(0, free) * _flex(child) / shares;
      child.layout(
        BoxConstraints(
          minWidth: _slot(child).fit == FlexFit.tight ? share : 0,
          maxWidth: share,
          maxHeight: tallest,
        ),
        parentUsesSize: true,
      );
    }

    double? baseline(RenderBox child) =>
        child.getDistanceToBaseline(TextBaseline.alphabetic, onlyReal: true);
    final ascent = children.fold(
      0.0,
      (most, child) => math.max(most, baseline(child) ?? 0),
    );
    double top(RenderBox child) => switch (baseline(child)) {
      final baseline? => ascent - baseline,
      null => 0,
    };
    size = constraints.constrain(
      Size(
        width,
        children.fold(
          0,
          (most, child) => math.max(most, top(child) + child.size.height),
        ),
      ),
    );
    var start = 0.0;
    for (final child in children) {
      _slot(child).offset = Offset(
        textDirection == TextDirection.rtl
            ? width - start - child.size.width
            : start,
        top(child),
      );
      start += child.size.width + spacing;
    }
  }
}

class ProgressLabel extends StatelessWidget {
  const ProgressLabel({super.key, required this.child});

  final Widget child;

  static const _styles = {
    IdsSize.standard: IdsTypography.bodyB3Medium,
    IdsSize.tiny: IdsTypography.captionC1Medium,
  };

  @override
  Widget build(BuildContext context) {
    final state = Progress._of(context, 'ProgressLabel');
    final ids = IdsProvider.of(context);
    return DefaultTextStyle(
      style: ids.textStyle(
        _styles[state.size]!,
        color: ids.colors.textNeutralStrong,
      ),
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      child: child,
    );
  }
}

class ProgressValue extends StatelessWidget {
  const ProgressValue({super.key, this.child}) : builder = null;

  const ProgressValue.builder({
    super.key,
    required Widget Function(ProgressState state) this.builder,
  }) : child = null;

  final Widget? child;
  final Widget Function(ProgressState state)? builder;

  static const _styles = {
    IdsSize.standard: IdsTypography.bodyB3Regular,
    IdsSize.tiny: IdsTypography.captionC1Regular,
  };

  @override
  Widget build(BuildContext context) {
    final state = Progress._of(context, 'ProgressValue');
    final ids = IdsProvider.of(context);
    return ExcludeSemantics(
      child: DefaultTextStyle(
        style: ids
            .textStyle(_styles[state.size]!, color: ids.colors.textNeutral)
            .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        child: builder?.call(state) ?? child ?? Text(state.valueLabel ?? ''),
      ),
    );
  }
}

class ProgressTrack extends StatefulWidget {
  const ProgressTrack({super.key});

  @override
  State<ProgressTrack> createState() => _ProgressTrackState();
}

class _ProgressTrackState extends State<ProgressTrack>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _heights = {IdsSize.standard: 8.0, IdsSize.tiny: 4.0};
  static const _slide = Duration(milliseconds: 1400);
  static const _slideWidth = 0.25;
  static const _slideFrom = -1.0;
  static const _slideTo = 4.0;
  static const _restingOpacity = 0.4;
  static const _easeOut = Cubic(0, 0, 0.2, 1);

  late final _controller = AnimationController(vsync: this, duration: _slide);
  bool _reducedMotion = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didChangeAccessibilityFeatures() => setState(_syncMotion);

  void _syncMotion() {
    _reducedMotion =
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
    final sliding =
        Progress._of(context, 'ProgressTrack').indeterminate && !_reducedMotion;
    if (!sliding) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = Progress._of(context, 'ProgressTrack');
    final ids = IdsProvider.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final bar = DecoratedBox(
      decoration: ShapeDecoration(
        color: ids.colors['bg-${state.colorScheme.name}-solid'],
        shape: const StadiumBorder(),
      ),
    );

    final Widget indicator;
    if (state.percent case final percent?) {
      indicator = TweenAnimationBuilder<double>(
        tween: Tween(end: percent / 100),
        duration: _reducedMotion ? Duration.zero : IdsMotion.normal,
        curve: _easeOut,
        builder: (context, ratio, child) => FractionalTranslation(
          translation: Offset(rtl ? 1 - ratio : ratio - 1, 0),
          child: child,
        ),
        child: bar,
      );
    } else if (_reducedMotion) {
      indicator = Opacity(opacity: _restingOpacity, child: bar);
    } else {
      final slide = Tween(
        begin: _slideFrom,
        end: _slideTo,
      ).chain(CurveTween(curve: Curves.easeInOut));
      indicator = Align(
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: _slideWidth,
          heightFactor: 1,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) => FractionalTranslation(
              translation: Offset(
                (rtl ? -1 : 1) * slide.evaluate(_controller),
                0,
              ),
              child: child,
            ),
            child: bar,
          ),
        ),
      );
    }

    return SizedBox(
      height: ids.dimension(_heights[state.size]!),
      child: ClipPath(
        clipper: const ShapeBorderClipper(shape: StadiumBorder()),
        child: ColoredBox(
          color: ids.colors.bgNeutralSoft,
          child: SizedBox.expand(child: indicator),
        ),
      ),
    );
  }
}

class _ProgressScope extends InheritedWidget {
  const _ProgressScope({required this.state, required super.child});

  final ProgressState state;

  @override
  bool updateShouldNotify(_ProgressScope old) =>
      old.state.value != state.value ||
      old.state.max != state.max ||
      old.state.valueLabel != state.valueLabel ||
      old.state.size != state.size ||
      old.state.colorScheme != state.colorScheme;
}
