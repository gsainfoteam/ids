import 'package:flutter/material.dart' hide IconButton, TextField;

import '../../theme/ids_provider.dart';
import '../../tokens/ids_enums.dart';
import '../../tokens/ids_motion.dart';
import '../components/group/group.dart';
import 'control_surface.dart';
import 'control_tokens.dart';

class TextControlShell extends StatelessWidget {
  const TextControlShell({
    super.key,
    required this.focus,
    required this.variant,
    required this.disabled,
    required this.invalid,
    required this.onTap,
    required this.child,
    this.minHeight = 0,
  });

  final FocusNode focus;
  final IdsVariant variant;
  final bool disabled;
  final bool invalid;
  final VoidCallback? onTap;
  final Widget child;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final theme = IdsProvider.of(context).resolved;
    final colors = theme.colors;
    final groupItem = GroupItem.of(context);
    final direction = Directionality.of(context);
    final ring = invalid
        ? colors.borderDangerStrong
        : colors.borderPrimaryStrong;
    final background = switch (variant) {
      IdsVariant.outline => theme.componentColors.bgFieldOutline,
      IdsVariant.soft => colors.bgNeutralSoft,
      _ => const Color(0x00000000),
    };
    final reducedMotion =
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;

    return ListenableBuilder(
      listenable: focus,
      builder: (context, _) {
        final focused = focus.hasPrimaryFocus && !disabled;
        final border = focused || invalid
            ? ring
            : variant == IdsVariant.outline
            ? theme.componentColors.borderFieldOutline
            : const Color(0x00000000);
        final shape = theme.shape(
          side: BorderSide(color: border),
          corners: groupItem?.corners(theme.radius.standard),
        );
        return CustomPaint(
          foregroundPainter: ControlFocusRing(
            shape,
            ring.withValues(alpha: focused ? .4 : 0),
            direction: direction,
          ),
          child: AnimatedContainer(
            duration: reducedMotion ? Duration.zero : IdsMotion.fast,
            constraints: BoxConstraints(minHeight: minHeight),
            decoration: ControlShapeDecoration(
              ShapeDecoration(
                color: background,
                shape: shape,
                shadows: variant == IdsVariant.outline
                    ? controlShadowXs
                    : const [],
              ),
            ),
            child: Group.reset(
              child: TextFieldTapRegion(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  excludeFromSemantics: true,
                  onTap: disabled ? null : onTap,
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
