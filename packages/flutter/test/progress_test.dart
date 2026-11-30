import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';

import 'test_theme.dart';

const _width = 200.0;

Future<void> pump(
  WidgetTester tester,
  Widget progress, {
  TextDirection direction = TextDirection.ltr,
  bool reducedMotion = false,
}) => tester.pumpWidget(
  MediaQuery(
    data: MediaQueryData(disableAnimations: reducedMotion),
    child: Directionality(
      textDirection: direction,
      child: IdsProvider(
        theme: testTheme,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: _width, child: progress),
        ),
      ),
    ),
  ),
);

Rect fill(WidgetTester tester) => tester.getRect(
  find
      .descendant(
        of: find.byType(ProgressTrack),
        matching: find.byType(DecoratedBox),
      )
      .last,
);

Finder track() => find.byType(ProgressTrack);

void main() {
  testWidgets('names the bar and reads its value as a percent', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      const Progress(
        value: 65,
        children: [
          ProgressLabel(child: Text('사진 올리는 중')),
          ProgressValue(),
        ],
      ),
    );
    expect(find.text('65%'), findsOne);
    expect(
      tester.getSemantics(find.byType(Progress)),
      matchesSemantics(label: '사진 올리는 중', value: '65%'),
    );
    semantics.dispose();
  });

  testWidgets('a semantic label replaces the visible label in the name', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      const Progress(
        value: 30,
        semanticLabel: '프로필',
        children: [ProgressLabel(child: Text('프로필 완성도'))],
      ),
    );
    expect(
      tester.getSemantics(find.byType(Progress)),
      matchesSemantics(label: '프로필', value: '30%'),
    );
    semantics.dispose();
  });

  testWidgets('getValueLabel writes the value for the screen and readers', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      Progress(
        value: 2,
        max: 8,
        getValueLabel: (value, max) => '$value / $max MB',
        children: const [
          ProgressLabel(child: Text('보고서.pdf')),
          ProgressValue(),
        ],
      ),
    );
    expect(find.text('2.0 / 8.0 MB'), findsOne);
    expect(
      tester.getSemantics(find.byType(Progress)),
      matchesSemantics(label: '보고서.pdf', value: '2.0 / 8.0 MB'),
    );
    semantics.dispose();
  });

  testWidgets('clamps out of range values and floors the percent', (
    tester,
  ) async {
    Future<String> shown(double value, {double max = 100}) async {
      await pump(
        tester,
        Progress(
          value: value,
          max: max,
          semanticLabel: 'bar',
          children: const [ProgressValue()],
        ),
      );
      return tester.widget<Text>(find.byType(Text)).data!;
    }

    expect(await shown(150), '100%');
    expect(await shown(-5), '0%');
    expect(await shown(99.6), '99%');
    expect(await shown(29), '29%');
    expect(await shown(0.29, max: 1), '29%');
    expect(await shown(0.57, max: 1), '57%');
    expect(await shown(8400000, max: 8388608), '100%');
  });

  testWidgets('without a value it has no value and keeps sliding', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, const Progress(semanticLabel: '처리 중'));
    expect(
      tester.getSemantics(find.byType(Progress)),
      matchesSemantics(label: '처리 중'),
    );
    final start = fill(tester);
    await tester.pump(const Duration(milliseconds: 700));
    expect(fill(tester), isNot(start));
    expect(fill(tester).width, _width / 4);
    semantics.dispose();
  });

  testWidgets('reduced motion rests a faded bar across the track', (
    tester,
  ) async {
    await pump(
      tester,
      const Progress(semanticLabel: 'bar'),
      reducedMotion: true,
    );
    expect(tester.hasRunningAnimations, isFalse);
    expect(fill(tester).width, _width);
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.4);
  });

  testWidgets('fills from the start edge and slides to a new value', (
    tester,
  ) async {
    await pump(tester, const Progress(value: 30, semanticLabel: 'bar'));
    expect(fill(tester).right, _width * 0.3);

    await pump(tester, const Progress(value: 80, semanticLabel: 'bar'));
    await tester.pump(IdsMotion.normal ~/ 2);
    expect(fill(tester).right, inExclusiveRange(_width * 0.3, _width * 0.8));
    await tester.pumpAndSettle();
    expect(fill(tester).right, _width * 0.8);

    await pump(
      tester,
      const Progress(value: 30, semanticLabel: 'bar'),
      direction: TextDirection.rtl,
    );
    await tester.pumpAndSettle();
    expect(fill(tester).left, closeTo(_width * 0.7, 0.001));
  });

  testWidgets('track height follows the size', (tester) async {
    await pump(tester, const Progress(value: 50, semanticLabel: 'bar'));
    expect(tester.getSize(track()).height, 8);

    await pump(
      tester,
      const Progress(value: 50, size: IdsSize.tiny, semanticLabel: 'bar'),
    );
    expect(tester.getSize(track()).height, 4);
  });

  testWidgets('parts before the track sit above it, parts after below', (
    tester,
  ) async {
    await pump(
      tester,
      Progress(
        value: 30,
        children: [
          const ProgressLabel(child: Text('프로필 완성도')),
          const ProgressTrack(),
          ProgressValue.builder(
            builder: (state) => Text('${state.value} / ${state.max}'),
          ),
        ],
      ),
    );
    final bar = tester.getRect(track());
    expect(tester.getRect(find.text('프로필 완성도')).bottom, lessThan(bar.top));
    expect(
      tester.getRect(find.text('30.0 / 100.0')).top,
      greaterThan(bar.bottom),
    );
  });

  testWidgets('slides only while it has no value', (tester) async {
    await pump(tester, const Progress(semanticLabel: 'bar'));
    expect(tester.hasRunningAnimations, isTrue);

    await pump(tester, const Progress(value: 40, semanticLabel: 'bar'));
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);

    await pump(tester, const Progress(semanticLabel: 'bar'));
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('a second ProgressTrack is left out', (tester) async {
    await pump(
      tester,
      const Progress(
        value: 40,
        semanticLabel: 'bar',
        children: [ProgressTrack(), ProgressValue(), ProgressTrack()],
      ),
    );
    expect(tester.takeException(), isNull);
    expect(track(), findsOne);
  });

  testWidgets('a value alone sits at the end', (tester) async {
    await pump(
      tester,
      const Progress(
        value: 40,
        semanticLabel: 'bar',
        children: [ProgressValue()],
      ),
    );
    expect(tester.getRect(find.text('40%')).right, _width);
  });

  testWidgets('warns about a missing name and values out of range', (
    tester,
  ) async {
    final printed = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) => printed.add(message!);
    try {
      await pump(tester, const Progress(value: -5));
      await pump(
        tester,
        const Progress(value: 50, max: 0, semanticLabel: 'bar'),
      );
    } finally {
      debugPrint = original;
    }
    expect(printed, [
      '[IDS] Progress: value -5.0 is outside 0..100.0 and is clamped.',
      '[IDS] Progress: add a ProgressLabel or a semanticLabel so it has a name.',
      '[IDS] Progress: max must be a positive number, got 0.0. It renders as indeterminate.',
    ]);
  });
}
