import 'package:flutter/material.dart' show Icons;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../theme/ids_provider.dart';
import '../../../tokens/ids_color_roles.dart';
import '../../../tokens/ids_enums.dart';
import '../../../tokens/ids_motion.dart';
import '../../../tokens/ids_typography.dart';
import '../../interaction/control_surface.dart';
import '../../interaction/interactive.dart';

typedef AlertState = ({
  IdsColorScheme colorScheme,
  IdsVariant variant,
  bool open,
  bool dismissible,
  bool ending,
});

class Alert extends StatefulWidget {
  const Alert({
    super.key,
    this.colorScheme = IdsColorScheme.info,
    this.variant = IdsVariant.soft,
    this.open,
    this.defaultOpen = true,
    this.onOpenChange,
    this.semanticLabel,
    this.children = const [],
  }) : assert(open == null || defaultOpen == true),
       assert(
         variant == IdsVariant.solid ||
             variant == IdsVariant.soft ||
             variant == IdsVariant.outline ||
             variant == IdsVariant.ghost,
       );

  final IdsColorScheme colorScheme;
  final IdsVariant variant;
  final bool? open;
  final bool defaultOpen;
  final ValueChanged<bool>? onOpenChange;
  final String? semanticLabel;
  final List<Widget> children;

  @override
  State<Alert> createState() => _AlertState();
}

class _AlertState extends State<Alert> {
  late bool _open = widget.open ?? widget.defaultOpen;
  late bool _mounted = _open;

  bool get _isOpen => widget.open ?? _open;

  @override
  void didUpdateWidget(Alert oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isOpen && !_mounted) _mounted = true;
  }

  void _close() {
    if (!_isOpen) return;
    if (widget.open == null) setState(() => _open = false);
    widget.onOpenChange?.call(false);
  }

  void _unmountOnceHidden() {
    if (!_isOpen && mounted) setState(() => _mounted = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_mounted) return const SizedBox.shrink();
    final scope = IdsProvider.of(context);
    final theme = scope.resolved;
    final colors = theme.colors;
    final scheme = widget.colorScheme;
    final variant = widget.variant;
    final family = scheme.name;
    final dismissible = widget.children.any((child) => child is AlertClose);
    final icon = widget.children.whereType<AlertIcon>().firstOrNull;
    final close = widget.children.whereType<AlertClose>().firstOrNull;
    final body = widget.children.where(
      (child) => child is! AlertIcon && child is! AlertClose,
    );
    final showIcon = icon == null
        ? scheme != IdsColorScheme.neutral
        : !icon.hidden;
    final reducedMotion =
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
    final duration = reducedMotion ? Duration.zero : IdsMotion.fast;
    final ending = !_isOpen;
    if (ending && reducedMotion) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _unmountOnceHidden());
    }

    final solid = variant == IdsVariant.solid;
    final soft = variant == IdsVariant.soft;
    final text = scheme == IdsColorScheme.neutral
        ? colors.textNeutralStrong
        : colors['text-$family'];
    final background = switch (variant) {
      IdsVariant.solid => colors['bg-$family-solid'],
      IdsVariant.soft => colors['bg-$family-soft'],
      IdsVariant.outline => colors.bgSurface,
      _ => const Color(0x00000000),
    };
    final foreground = switch (variant) {
      IdsVariant.solid => colors['text-on-$family-solid'],
      IdsVariant.soft => colors['text-on-$family-soft'],
      _ => colors.textNeutralStrong,
    };
    final accent = solid || soft ? foreground : text;
    final muted = solid || soft ? foreground : colors.textNeutral;
    final radius = theme.radius.container;
    final state = (
      colorScheme: scheme,
      variant: variant,
      open: _isOpen,
      dismissible: dismissible,
      ending: ending,
    );

    return _AlertScope(
      state: state,
      accent: accent,
      muted: muted,
      foreground: foreground,
      close: _close,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (_, event) {
          if (!dismissible ||
              event is! KeyDownEvent ||
              event.logicalKey != LogicalKeyboardKey.escape) {
            return KeyEventResult.ignored;
          }
          _close();
          return KeyEventResult.handled;
        },
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          liveRegion: true,
          label: widget.semanticLabel,
          child: AnimatedSlide(
            offset: ending ? const Offset(0, -.25) : Offset.zero,
            duration: duration,
            curve: Curves.easeOut,
            child: AnimatedOpacity(
              opacity: ending ? 0 : 1,
              duration: duration,
              onEnd: _unmountOnceHidden,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: background,
                  shape: theme.shape(radius: radius),
                ),
                position: DecorationPosition.background,
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: variant == IdsVariant.outline
                      ? ShapeDecoration(
                          shape: theme.shape(
                            radius: radius,
                            side: BorderSide(color: colors.borderNeutral),
                          ),
                        )
                      : const BoxDecoration(),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: theme.dimension(16),
                      vertical: theme.dimension(12),
                    ),
                    child: DefaultTextStyle(
                      style: theme.textStyle(
                        IdsTypography.bodyB3Regular,
                        color: foreground,
                      ),
                      child: IconTheme(
                        data: IconThemeData(
                          size: theme.dimension(16),
                          color: accent,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: theme.dimension(12),
                          children: [
                            if (showIcon) icon ?? const AlertIcon(),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: theme.dimension(2),
                                children: body.toList(),
                              ),
                            ),
                            ?close,
                          ],
                        ),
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

class AlertIcon extends StatelessWidget {
  const AlertIcon({super.key, this.child, this.hidden = false});

  final Widget? child;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final scope = _AlertScope.of(context, 'AlertIcon');
    final theme = IdsProvider.of(context).resolved;
    return ExcludeSemantics(
      child: SizedBox(
        height: theme.dimension(21),
        child: Center(
          child:
              child ??
              Icon(switch (scope.state.colorScheme) {
                IdsColorScheme.success => Icons.check_circle_outline,
                IdsColorScheme.warning => Icons.warning_amber_outlined,
                IdsColorScheme.danger => Icons.cancel_outlined,
                _ => Icons.info_outline,
              }),
        ),
      ),
    );
  }
}

class AlertTitle extends StatelessWidget {
  const AlertTitle({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = _AlertScope.of(context, 'AlertTitle');
    final theme = IdsProvider.of(context).resolved;
    return DefaultTextStyle(
      style: theme.textStyle(IdsTypography.bodyB3Semibold, color: scope.accent),
      child: child,
    );
  }
}

class AlertDescription extends StatelessWidget {
  const AlertDescription({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = _AlertScope.of(context, 'AlertDescription');
    return DefaultTextStyle.merge(
      style: TextStyle(color: scope.muted),
      child: child,
    );
  }
}

class AlertActions extends StatelessWidget {
  const AlertActions({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = IdsProvider.of(context).resolved;
    return Padding(
      padding: EdgeInsets.only(top: theme.dimension(6)),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: theme.dimension(8),
        runSpacing: theme.dimension(8),
        children: children,
      ),
    );
  }
}

class AlertClose extends StatelessWidget {
  const AlertClose({super.key, this.icon, this.semanticLabel});

  final Widget? icon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scope = _AlertScope.of(context, 'AlertClose');
    final ids = IdsProvider.of(context);
    final theme = ids.resolved;
    final colors = theme.colors;
    final size = theme.dimension(24);
    final ring = scope.state.variant == IdsVariant.solid
        ? scope.foreground
        : colors.borderPrimaryStrong;
    return Transform.translate(
      offset: Offset(
        theme.dimension(6) *
            (Directionality.of(context) == TextDirection.rtl ? -1 : 1),
        0,
      ),
      child: Semantics(
        button: true,
        label: semanticLabel ?? ids.messages.commonClose,
        excludeSemantics: true,
        onTap: scope.close,
        child: Interactive(
          onPressed: scope.close,
          builder: (context, state) {
            final layer = state.active
                ? IdsStateOpacity.press
                : state.hovered
                ? IdsStateOpacity.hover
                : 0.0;
            final shape = const CircleBorder();
            return CustomPaint(
              foregroundPainter: ControlFocusRing(
                shape,
                ring.withValues(alpha: state.focusVisible ? .4 : 0),
              ),
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: scope.foreground.withValues(alpha: layer),
                  shape: shape,
                ),
                child: SizedBox.square(
                  dimension: size,
                  child: IconTheme(
                    data: IconThemeData(
                      size: theme.dimension(16),
                      color:
                          scope.state.variant == IdsVariant.solid ||
                              scope.state.variant == IdsVariant.soft
                          ? scope.foreground
                          : colors.textNeutral,
                    ),
                    child: Center(child: icon ?? const Icon(Icons.close)),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AlertScope extends InheritedWidget {
  const _AlertScope({
    required this.state,
    required this.accent,
    required this.muted,
    required this.foreground,
    required this.close,
    required super.child,
  });

  final AlertState state;
  final Color accent;
  final Color muted;
  final Color foreground;
  final VoidCallback close;

  static _AlertScope of(BuildContext context, String part) {
    final scope = context.dependOnInheritedWidgetOfExactType<_AlertScope>();
    assert(scope != null, '$part must be rendered inside an Alert.');
    return scope!;
  }

  @override
  bool updateShouldNotify(_AlertScope old) =>
      state != old.state ||
      accent != old.accent ||
      muted != old.muted ||
      foreground != old.foreground;
}
