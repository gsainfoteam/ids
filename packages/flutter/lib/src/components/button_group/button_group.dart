import 'package:flutter/widgets.dart';

import '../group/group.dart';

class ButtonGroup extends Group {
  const ButtonGroup({
    super.key,
    super.orientation,
    super.size,
    super.variant,
    super.semanticLabel,
    super.decorativeSeparator,
    required super.children,
  });

  static Widget separator({Key? key, Widget? child}) =>
      GroupSeparator(key: key, child: child);
}
