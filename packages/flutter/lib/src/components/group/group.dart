import 'package:flutter/widgets.dart';

import '../../../theme/ids_provider.dart';
import '../../../tokens/ids_enums.dart';
import '../../../tokens/ids_sizes.dart';
import '../divider/divider.dart';

@immutable
class GroupData {
  const GroupData({
    required this.orientation,
    this.size,
    this.decorativeSeparator = false,
  });

  final Axis orientation;
  final IdsSize? size;
  final bool decorativeSeparator;

  @override
  bool operator ==(Object other) =>
      other is GroupData &&
      other.orientation == orientation &&
      other.size == size &&
      other.decorativeSeparator == decorativeSeparator;

  @override
  int get hashCode => Object.hash(orientation, size, decorativeSeparator);
}

abstract interface class IdsGroupedControl {}

class Group extends StatelessWidget {
  const Group({
    super.key,
    this.orientation = Axis.horizontal,
    this.semanticLabel,
    this.size,
    this.variant,
    this.decorativeSeparator = false,
    required this.children,
  });

  final Axis orientation;
  final String? semanticLabel;
  final IdsSize? size;
  final IdsVariant? variant;
  final bool decorativeSeparator;
  final List<Widget> children;

  static const _gap = 8.0;

  static Widget reset({required Widget child}) => _GroupScope(
    group: null,
    size: null,
    variant: null,
    child: GroupItem(
      orientation: Axis.horizontal,
      joined: false,
      roundStart: true,
      roundEnd: true,
      child: child,
    ),
  );

  static GroupData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GroupScope>()?.group;

  static IdsSize? sizeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GroupScope>()?.size;

  static IdsVariant? variantOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GroupScope>()?.variant;

  @override
  Widget build(BuildContext context) {
    final nested = children.any((child) => child is Group);
    final inheritedVariant = variant ?? variantOf(context);
    final inheritedSize = size ?? sizeOf(context);
    final theme = IdsProvider.of(context);
    final horizontal = orientation == Axis.horizontal;
    bool joins(Widget child) =>
        !nested && (child is IdsGroupedControl || child is GroupSeparator);
    final flex = Flex(
      direction: orientation,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: nested ? theme.dimension(_gap) : 0,
      children: [
        for (final (index, child) in children.indexed)
          if (child is IdsGroupedControl)
            GroupItem(
              key: child.key == null ? null : ValueKey(child.key),
              orientation: orientation,
              joined: !nested,
              roundStart: index == 0 || !joins(children[index - 1]),
              roundEnd:
                  index == children.length - 1 || !joins(children[index + 1]),
              child: horizontal
                  ? Align(
                      alignment: AlignmentDirectional.topStart,
                      widthFactor: 1,
                      heightFactor: 1,
                      child: child,
                    )
                  : child,
            )
          else if (horizontal && child is! GroupSeparator && child is! Flexible)
            Flexible(
              key: child.key == null ? null : ValueKey(child.key),
              child: child,
            )
          else
            child,
      ],
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: _GroupScope(
        group: GroupData(
          orientation: orientation,
          size: inheritedSize,
          decorativeSeparator: decorativeSeparator,
        ),
        size: inheritedSize,
        variant: inheritedVariant,
        child: orientation == Axis.horizontal
            ? IntrinsicHeight(child: flex)
            : IntrinsicWidth(child: flex),
      ),
    );
  }
}

class GroupSeparator extends StatelessWidget {
  const GroupSeparator({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final group = Group.maybeOf(context);
    assert(group != null, 'GroupSeparator must be rendered inside a Group.');
    final vertical = group!.orientation == Axis.horizontal;
    final divider = Divider(
      orientation: vertical ? Axis.vertical : Axis.horizontal,
      decorative: group.decorativeSeparator,
      child: child,
    );
    if (child != null) return divider;
    final extent = IdsProvider.of(context).dimension(
      group.size == IdsSize.tiny
          ? IdsSizes.controlTiny
          : IdsSizes.controlStandard,
    );
    return LimitedBox(
      maxHeight: vertical ? extent : double.infinity,
      maxWidth: vertical ? double.infinity : extent,
      child: divider,
    );
  }
}

class GroupItem extends InheritedWidget {
  const GroupItem({
    super.key,
    required this.orientation,
    required this.joined,
    required this.roundStart,
    required this.roundEnd,
    required super.child,
  });

  final Axis orientation;
  final bool joined;
  final bool roundStart;
  final bool roundEnd;

  static GroupItem? of(BuildContext context) {
    final item = context.dependOnInheritedWidgetOfExactType<GroupItem>();
    return item?.joined == true ? item : null;
  }

  BorderRadiusGeometry corners(double radius) {
    final start = Radius.circular(roundStart ? radius : 0);
    final end = Radius.circular(roundEnd ? radius : 0);
    return orientation == Axis.horizontal
        ? BorderRadiusDirectional.only(
            topStart: start,
            bottomStart: start,
            topEnd: end,
            bottomEnd: end,
          )
        : BorderRadius.only(
            topLeft: start,
            topRight: start,
            bottomLeft: end,
            bottomRight: end,
          );
  }

  @override
  bool updateShouldNotify(GroupItem old) =>
      orientation != old.orientation ||
      joined != old.joined ||
      roundStart != old.roundStart ||
      roundEnd != old.roundEnd;
}

class _GroupScope extends InheritedWidget {
  const _GroupScope({
    required this.group,
    required this.size,
    required this.variant,
    required super.child,
  });

  final GroupData? group;
  final IdsSize? size;
  final IdsVariant? variant;

  @override
  bool updateShouldNotify(_GroupScope old) =>
      old.group?.orientation != group?.orientation ||
      old.group?.decorativeSeparator != group?.decorativeSeparator ||
      old.size != size ||
      old.variant != variant;
}
