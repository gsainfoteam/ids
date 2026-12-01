import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/src/components/number_field/number_step.dart';

void main() {
  test('adds decimals without floating point drift', () {
    expect(addDecimal(0.1, 0.2), 0.3);
    expect(addDecimal(0.3, -0.1), 0.2);
  });

  test('shifts the decimal point', () {
    expect(shiftDecimal(0.1, 1), 1);
    expect(shiftDecimal(1, -1), 0.1);
    expect(shiftDecimal(25, -2), 0.25);
  });

  test('knows whether a value is on the step grid', () {
    expect(isOnStep(0.3, 0.1, 0), isTrue);
    expect(isOnStep(0.35, 0.1, 0), isFalse);
    expect(isOnStep(7, 5, 2), isTrue);
  });

  test('snaps to the nearest, next and previous grid value', () {
    expect(snapToStep(0.34, 0.1, 0, SnapMode.nearest), 0.3);
    expect(snapToStep(0.35, 0.1, 0, SnapMode.nearest), 0.4);
    expect(snapToStep(0.31, 0.1, 0, SnapMode.up), 0.4);
    expect(snapToStep(0.3, 0.1, 0, SnapMode.up), 0.4);
    expect(snapToStep(0.39, 0.1, 0, SnapMode.down), 0.3);
    expect(snapToStep(0.3, 0.1, 0, SnapMode.down), 0.2);
    expect(snapToStep(8, 5, 2, SnapMode.nearest), 7);
  });

  test('keeps steps finer than a billionth and very large values exact', () {
    expect(addDecimal(1e-10, 2e-10), 3e-10);
    expect(isOnStep(3e-10, 1e-10, 0), isTrue);
    expect(snapToStep(2.4e-10, 1e-10, 0, SnapMode.nearest), 2e-10);
    expect(addDecimal(1e15, 0.5), 1000000000000000.5);
  });

  test('a negative offset snaps up and down on the same grid', () {
    expect(snapToStep(-0.34, 0.1, 0, SnapMode.nearest), -0.3);
    expect(snapToStep(-0.35, 0.1, 0, SnapMode.nearest), -0.3);
    expect(snapToStep(-0.31, 0.1, 0, SnapMode.up), -0.3);
    expect(snapToStep(-0.3, 0.1, 0, SnapMode.down), -0.4);
  });

  test('clamps to a grid value inside the bounds', () {
    expect(clampToStep(12, 5, 0, min: 0, max: 11), 10);
    expect(clampToStep(-3, 5, 2, min: 2, max: 12), 2);
    expect(clampToStep(4.4, 1, 0, min: 0, max: 100), 4);
  });
}
