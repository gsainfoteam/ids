import 'dart:math' as math;

// shortcut: values are held as whole units of 1e-9, so a step finer than a
// billionth rounds off. Move to a decimal package if a field needs more.
const _unitsPerOne = 1e9;

int _units(double value) => (value * _unitsPerOne).round();

double _fromUnits(int units) => units / _unitsPerOne;

double addDecimal(double left, double right) =>
    _fromUnits(_units(left) + _units(right));

double shiftDecimal(double value, int places) =>
    _fromUnits((_units(value) * math.pow(10, places)).round());

bool isOnStep(double value, double step, double base) =>
    (_units(value) - _units(base)) % _units(step) == 0;

enum SnapMode { nearest, up, down }

double snapToStep(double value, double step, double base, SnapMode mode) {
  final unit = _units(step);
  final offset = _units(value) - _units(base);
  final onGrid = offset % unit == 0;
  final snapped = switch (mode) {
    SnapMode.nearest => (offset / unit).round() * unit,
    SnapMode.up => onGrid ? offset + unit : (offset / unit).ceil() * unit,
    SnapMode.down => onGrid ? offset - unit : (offset / unit).floor() * unit,
  };
  return _fromUnits(snapped + _units(base));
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
