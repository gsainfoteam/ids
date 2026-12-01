import 'dart:math' as math;

import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';

import '../../../theme/ids_provider.dart';
import '../../../tokens/ids_color_roles.dart';
import '../../../tokens/ids_enums.dart';
import '../../../tokens/ids_motion.dart';
import '../../../tokens/ids_typography.dart';
import '../../interaction/control_surface.dart';
import '../../interaction/interactive.dart';

class Breadcrumb extends StatelessWidget {
  const Breadcrumb({
    super.key,
    required this.semanticLabel,
    this.size,
    this.maxItems,
    this.children = const [],
  }) : assert(maxItems == null || maxItems >= 2);

  final String semanticLabel;
  final IdsSize? size;
  final int? maxItems;
  final List<Widget> children;

  static List<Widget> _collapseMiddle(List<Widget> nodes, int maxItems) {
    final items = nodes.whereType<BreadcrumbItem>().toList();
    final keptAtTheEnd = math.max(1, maxItems - 1);
    final hidden = items.length <= 1
        ? <BreadcrumbItem>[]
        : items.sublist(1, math.max(1, items.length - keptAtTheEnd));
    if (items.length <= maxItems || hidden.isEmpty) return nodes;
    final hiddenSet = hidden.toSet();
    final dropped = {
      for (var i = 0; i < nodes.length - 1; i++)
        if (hiddenSet.contains(nodes[i + 1]) && nodes[i] is BreadcrumbSeparator)
          nodes[i],
    }..remove(nodes[nodes.indexOf(hidden.first) - 1]);
    return [
      for (final node in nodes)
        if (node == hidden.first)
          BreadcrumbEllipsis(children: hidden)
        else if (!hiddenSet.contains(node) && !dropped.contains(node))
          node,
    ];
  }

  static List<Widget> _separate(List<Widget> nodes) {
    final separated = <Widget>[];
    var seenCrumb = false;
    for (final node in nodes) {
      final crumb = node is BreadcrumbItem || node is BreadcrumbEllipsis;
      if (crumb && seenCrumb) separated.add(const BreadcrumbSeparator());
      if (crumb) seenCrumb = true;
      separated.add(node);
    }
    return separated;
  }

  @override
  Widget build(BuildContext context) {
    final theme = IdsProvider.of(context).resolved;
    final tiny = (size ?? IdsSize.standard) == IdsSize.tiny;
    final hasSeparators = children.any((node) => node is BreadcrumbSeparator);
    final collapses =
        maxItems != null && !children.any((node) => node is BreadcrumbEllipsis);
    final collapsed = collapses
        ? _collapseMiddle(children, maxItems!)
        : children;
    final nodes = hasSeparators ? collapsed : _separate(collapsed);
    return _BreadcrumbScope(
      tiny: tiny,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: semanticLabel,
        child: DefaultTextStyle(
          style: theme.textStyle(
            tiny ? IdsTypography.captionC1Regular : IdsTypography.bodyB3Regular,
            color: theme.colors.textNeutral,
          ),
          child: IconTheme(
            data: IconThemeData(
              size: theme.dimension(tiny ? 14 : 16),
              color: theme.colors.textNeutral,
            ),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: theme.dimension(tiny ? 4 : 6),
              runSpacing: theme.dimension(tiny ? 4 : 6),
              children: nodes,
            ),
          ),
        ),
      ),
    );
  }
}

class BreadcrumbItem extends StatelessWidget {
  const BreadcrumbItem({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    _BreadcrumbScope.of(context, 'BreadcrumbItem');
    return child;
  }
}

class BreadcrumbLink extends StatelessWidget {
  const BreadcrumbLink({
    super.key,
    required this.onPressed,
    this.focusNode,
    required this.child,
  });

  final VoidCallback? onPressed;
  final FocusNode? focusNode;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = _BreadcrumbScope.of(context, 'BreadcrumbLink');
    final theme = IdsProvider.of(context).resolved;
    final colors = theme.colors;
    final reducedMotion =
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(theme.radius.indicator),
    );
    return Interactive(
      focusNode: focusNode,
      disabled: onPressed == null,
      onPressed: onPressed,
      builder: (context, state) {
        final color = state.hovered || state.active
            ? colors.textNeutralStrong
            : colors.textNeutral;
        return Semantics(
          link: true,
          enabled: onPressed != null,
          onTap: onPressed,
          child: MouseRegion(
            cursor: onPressed == null
                ? SystemMouseCursors.basic
                : SystemMouseCursors.click,
            child: CustomPaint(
              foregroundPainter: ControlFocusRing(
                shape,
                colors.borderPrimaryStrong.withValues(
                  alpha: state.focusVisible ? .4 : 0,
                ),
                direction: Directionality.of(context),
              ),
              child: AnimatedDefaultTextStyle(
                duration: reducedMotion ? Duration.zero : IdsMotion.fast,
                style: DefaultTextStyle.of(
                  context,
                ).style.copyWith(color: color),
                child: IconTheme.merge(
                  data: IconThemeData(color: color),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: theme.dimension(scope.tiny ? 4 : 6),
                    children: [Flexible(child: child)],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class BreadcrumbPage extends StatelessWidget {
  const BreadcrumbPage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = _BreadcrumbScope.of(context, 'BreadcrumbPage');
    final theme = IdsProvider.of(context).resolved;
    final color = theme.colors.textNeutralStrong;
    return Semantics(
      selected: true,
      child: DefaultTextStyle(
        style: theme.textStyle(
          scope.tiny
              ? IdsTypography.captionC1Medium
              : IdsTypography.bodyB3Medium,
          color: color,
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: color),
          child: child,
        ),
      ),
    );
  }
}

class BreadcrumbSeparator extends StatelessWidget {
  const BreadcrumbSeparator({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final scope = _BreadcrumbScope.of(context, 'BreadcrumbSeparator');
    final theme = IdsProvider.of(context).resolved;
    return ExcludeSemantics(
      child: IconTheme.merge(
        data: IconThemeData(size: theme.dimension(scope.tiny ? 12 : 14)),
        child: child ?? const Icon(Icons.chevron_right),
      ),
    );
  }
}

class BreadcrumbEllipsis extends StatefulWidget {
  const BreadcrumbEllipsis({super.key, this.children = const []});

  final List<Widget> children;

  @override
  State<BreadcrumbEllipsis> createState() => _BreadcrumbEllipsisState();
}

class _BreadcrumbEllipsisState extends State<BreadcrumbEllipsis> {
  // shortcut: there is no Menu yet, so the hidden crumbs open in place.
  // Move them into a Menu popup when the Menu component lands.
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final scope = _BreadcrumbScope.of(context, 'BreadcrumbEllipsis');
    final ids = IdsProvider.of(context);
    final theme = ids.resolved;
    final colors = theme.colors;
    if (_expanded) {
      return Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: theme.dimension(scope.tiny ? 4 : 6),
        children: [
          for (final (index, child) in widget.children.indexed) ...[
            if (index > 0) const BreadcrumbSeparator(),
            child,
          ],
        ],
      );
    }
    final size = theme.dimension(scope.tiny ? 24 : 28);
    return Semantics(
      container: true,
      button: true,
      label: ids.messages.breadcrumbMore,
      excludeSemantics: true,
      onTap: () => setState(() => _expanded = true),
      child: Interactive(
        onPressed: () => setState(() => _expanded = true),
        builder: (context, state) {
          final layer = state.active
              ? IdsStateOpacity.press
              : state.hovered
              ? IdsStateOpacity.hover
              : 0.0;
          final shape = theme.shape();
          return CustomPaint(
            foregroundPainter: ControlFocusRing(
              shape,
              colors.borderPrimaryStrong.withValues(
                alpha: state.focusVisible ? .4 : 0,
              ),
              direction: Directionality.of(context),
            ),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.textNeutral.withValues(alpha: layer),
                shape: shape,
              ),
              child: SizedBox.square(
                dimension: size,
                child: Center(
                  child: Icon(
                    Icons.more_horiz,
                    size: theme.dimension(scope.tiny ? 14 : 16),
                    color: state.hovered
                        ? colors.textNeutralStrong
                        : colors.textNeutral,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BreadcrumbScope extends InheritedWidget {
  const _BreadcrumbScope({required this.tiny, required super.child});

  final bool tiny;

  static _BreadcrumbScope of(BuildContext context, String part) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_BreadcrumbScope>();
    assert(scope != null, '$part must be rendered inside a Breadcrumb.');
    return scope!;
  }

  @override
  bool updateShouldNotify(_BreadcrumbScope old) => tiny != old.tiny;
}
