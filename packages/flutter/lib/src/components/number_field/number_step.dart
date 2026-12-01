import 'package:decimal/decimal.dart';

Decimal _decimal(double value) => Decimal.parse(value.toString());

double addDecimal(double left, double right) =>
    (_decimal(left) + _decimal(right)).toDouble();

double shiftDecimal(double value, int places) =>
    _decimal(value).shift(places).toDouble();

bool isOnStep(double value, double step, double base) =>
    (_decimal(value) - _decimal(base)) % _decimal(step) == Decimal.zero;

enum SnapMode { nearest, up, down }

double snapToStep(double value, double step, double base, SnapMode mode) {
  final unit = _decimal(step);
  final offset = _decimal(value) - _decimal(base);
  final remainder = offset % unit;
  final onGrid = remainder == Decimal.zero;
  final below = offset - remainder;
  final snapped = switch (mode) {
    SnapMode.nearest =>
      remainder * Decimal.fromInt(2) >= unit ? below + unit : below,
    SnapMode.up => onGrid ? offset + unit : below + unit,
    SnapMode.down => onGrid ? offset - unit : below,
  };
  return (snapped + _decimal(base)).toDouble();
}

double _gridValueAtOrBelow(double bound, double step, double base) {
  final nearest = snapToStep(bound, step, base, SnapMode.nearest);
  return nearest > bound
      ? snapToStep(bound, step, base, SnapMode.down)
      : nearest;
}

double _gridValueAtOrAbove(double bound, double step, double base) {
  final nearest = snapToStep(bound, step, base, SnapMode.nearest);
  return nearest < bound ? snapToStep(bound, step, base, SnapMode.up) : nearest;
}

double clampToStep(
  double value,
  double step,
  double base, {
  double? min,
  double? max,
}) {
  var next = snapToStep(value, step, base, SnapMode.nearest);
  if (max != null && next > max) next = _gridValueAtOrBelow(max, step, base);
  if (min != null && next < min) next = _gridValueAtOrAbove(min, step, base);
  return next.clamp(min ?? double.negativeInfinity, max ?? double.infinity);
}
