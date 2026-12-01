part of 'tabs.dart';

class TabsList extends StatelessWidget {
  const TabsList({super.key, this.semanticLabel, required this.children});

  final String? semanticLabel;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final state = _TabsScope.of(context).state;
    final theme = IdsProvider.of(context).resolved;
    final horizontal = state.orientation == Axis.horizontal;
    final variant = state.variant;
    final segmented = variant == TabsVariant.segmented;
    final border = BorderSide(color: theme.colors.borderNeutral);
    final layout = Flex(
      direction: state.orientation,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: horizontal
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.stretch,
      spacing: theme.dimension(switch (variant) {
        TabsVariant.pill => 4,
        TabsVariant.segmented => 2,
        _ => 0,
      }),
      children: children,
    );
    final list = horizontal ? layout : IntrinsicWidth(child: layout);
    final padding = theme.dimension(4);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.tabBar,
      label: semanticLabel,
      child: segmented
          ? Align(
              alignment: AlignmentDirectional.topStart,
              widthFactor: 1,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: theme.colors.bgNeutralSoft,
                  shape: theme.shape(
                    radius: (theme.radius.standard + padding).clamp(
                      0.0,
                      theme.radius.container,
                    ),
                  ),
                ),
                child: Padding(padding: EdgeInsets.all(padding), child: list),
              ),
            )
          : DecoratedBox(
              decoration: BoxDecoration(
                border: variant == TabsVariant.pill
                    ? null
                    : horizontal
                    ? Border(bottom: border)
                    : BorderDirectional(end: border),
              ),
              child: list,
            ),
    );
  }
}
