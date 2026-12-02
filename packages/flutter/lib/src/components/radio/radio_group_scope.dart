import 'package:flutter/widgets.dart';

import '../../../tokens/ids_enums.dart';
import 'radio.dart';

class RadioGroupScope<T> extends InheritedWidget {
  const RadioGroupScope({
    super.key,
    required this.size,
    required this.variant,
    required this.disabled,
    required this.invalid,
    required this.radios,
    required super.child,
  });

  final IdsSize? size;
  final RadioVariant? variant;
  final bool disabled;
  final bool invalid;
  final Map<FocusNode, T> radios;

  static RadioGroupScope<T>? maybeOf<T>(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RadioGroupScope<T>>();

  @override
  bool updateShouldNotify(RadioGroupScope<T> oldWidget) =>
      size != oldWidget.size ||
      variant != oldWidget.variant ||
      disabled != oldWidget.disabled ||
      invalid != oldWidget.invalid;
}
