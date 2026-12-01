import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/src/layout/spaced_wrap.dart';

void main() {
  testWidgets('a content-sized wrap counts its spacing in both axes', (
    tester,
  ) async {
    const box = SizedBox.square(dimension: 10);
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IntrinsicWidth(
                child: SpacedWrap(spacing: 6, children: [box, box, box]),
              ),
              IntrinsicHeight(
                child: SpacedWrap(
                  direction: Axis.vertical,
                  spacing: 6,
                  children: [box, box, box],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final wraps = find.byType(SpacedWrap);
    expect(tester.getSize(wraps.first), const Size(42, 10));
    expect(tester.getSize(wraps.last), const Size(10, 42));
  });
}
