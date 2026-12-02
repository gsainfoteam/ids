import 'package:flutter/rendering.dart';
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
    expect(await shown(1e308, max: 1e308), '100%');
    expect(await shown(5e307, max: 1e308), '50%');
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

  testWidgets('the fill takes the color scheme solid on a soft neutral track', (
    tester,
  ) async {
    for (final scheme in ProgressColorScheme.values) {
      await pump(
        tester,
        Progress(value: 50, colorScheme: scheme, semanticLabel: 'bar'),
      );
      final colors = IdsProvider.of(tester.element(track())).colors;
      final expected = switch (scheme) {
        ProgressColorScheme.primary => colors.bgPrimarySolid,
        ProgressColorScheme.secondary => colors.bgSecondarySolid,
        ProgressColorScheme.tertiary => colors.bgTertiarySolid,
        ProgressColorScheme.neutral => colors.bgNeutralSolid,
        ProgressColorScheme.info => colors.bgInfoSolid,
        ProgressColorScheme.success => colors.bgSuccessSolid,
        ProgressColorScheme.warning => colors.bgWarningSolid,
        ProgressColorScheme.danger => colors.bgDangerSolid,
      };
      final bar = tester.widget<DecoratedBox>(
        find.descendant(of: track(), matching: find.byType(DecoratedBox)).last,
      );
      expect((bar.decoration as ShapeDecoration).color, expected);
      expect(
        tester
            .widget<ColoredBox>(
              find.descendant(of: track(), matching: find.byType(ColoredBox)),
            )
            .color,
        colors.bgNeutralSoft,
      );
    }
  });

  testWidgets('label and value text follow the size', (tester) async {
    Future<(TextStyle, TextStyle)> styles(IdsSize size) async {
      await pump(
        tester,
        Progress(
          value: 40,
          size: size,
          children: const [
            ProgressLabel(child: Text('업로드')),
            ProgressValue(),
          ],
        ),
      );
      return (
        DefaultTextStyle.of(tester.element(find.text('업로드'))).style,
        DefaultTextStyle.of(tester.element(find.text('40%'))).style,
      );
    }

    final (standardLabel, standardValue) = await styles(IdsSize.standard);
    final ids = IdsProvider.of(tester.element(track()));
    TextStyle value(TextStyle base) => ids
        .textStyle(base, color: ids.colors.textNeutral)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

    expect(
      standardLabel,
      ids.textStyle(
        IdsTypography.bodyB3Medium,
        color: ids.colors.textNeutralStrong,
      ),
    );
    expect(standardValue, value(IdsTypography.bodyB3Regular));

    final (tinyLabel, tinyValue) = await styles(IdsSize.tiny);
    expect(
      tinyLabel,
      ids.textStyle(
        IdsTypography.captionC1Medium,
        color: ids.colors.textNeutralStrong,
      ),
    );
    expect(tinyValue, value(IdsTypography.captionC1Regular));
  });

  testWidgets('a long label stays on one line and ends in an ellipsis', (
    tester,
  ) async {
    const long = '아주 긴 파일 이름을 올리는 중이라 한 줄에 다 들어가지 않습니다';
    await pump(
      tester,
      const Progress(
        value: 40,
        children: [
          ProgressLabel(child: Text(long)),
          ProgressValue(),
        ],
      ),
    );
    final paragraph = tester.renderObject<RenderParagraph>(find.text(long));
    expect(paragraph.maxLines, 1);
    expect(paragraph.overflow, TextOverflow.ellipsis);
    expect(paragraph.didExceedMaxLines, isTrue);
    expect(
      tester.getRect(find.text(long)).right,
      lessThan(tester.getRect(find.text('40%')).left),
    );
    expect(tester.getRect(find.text('40%')).right, _width);
  });

  testWidgets('a value longer than the bar stays inside it and ends in an '
      'ellipsis', (tester) async {
    const long = '123456789 bytes of 987654321 bytes';
    await pump(
      tester,
      Progress(
        value: 40,
        getValueLabel: (value, max) => long,
        children: const [
          ProgressLabel(child: Text('label')),
          ProgressValue(),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
    final value = tester.getRect(find.text(long));
    expect(value.left, greaterThanOrEqualTo(0));
    expect(value.right, _width);
    final paragraph = tester.renderObject<RenderParagraph>(find.text(long));
    expect(paragraph.overflow, TextOverflow.ellipsis);
    expect(paragraph.didExceedMaxLines, isTrue);
  });

  testWidgets('without a value it slides from the right in right to left', (
    tester,
  ) async {
    await pump(
      tester,
      const Progress(semanticLabel: 'bar'),
      direction: TextDirection.rtl,
    );
    final start = fill(tester);
    expect(start.left, _width);
    expect(start.width, _width / 4);
    await tester.pump(const Duration(milliseconds: 350));
    final later = fill(tester);
    expect(later.left, lessThan(start.left));
    await tester.pump(const Duration(milliseconds: 700));
    expect(fill(tester).left, lessThan(later.left));
  });

  testWidgets('reduced motion jumps straight to a new value', (tester) async {
    await pump(
      tester,
      const Progress(value: 30, semanticLabel: 'bar'),
      reducedMotion: true,
    );
    await pump(
      tester,
      const Progress(value: 80, semanticLabel: 'bar'),
      reducedMotion: true,
    );
    expect(tester.hasRunningAnimations, isFalse);
    expect(fill(tester).right, _width * 0.8);
  });

  testWidgets('a part outside a Progress is a mistake', (tester) async {
    for (final (part, name) in [
      (const ProgressLabel(child: Text('업로드')), 'ProgressLabel'),
      (const ProgressValue(), 'ProgressValue'),
      (const ProgressTrack(), 'ProgressTrack'),
    ]) {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: IdsProvider(theme: testTheme, child: part),
        ),
      );
      expect(
        tester.takeException(),
        isA<AssertionError>().having(
          (error) => error.message,
          'message',
          '$name must be rendered inside a Progress.',
        ),
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a value that is not finite reads as indeterminate and warns', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final printed = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) => printed.add(message!);
    try {
      await pump(
        tester,
        const Progress(
          value: double.infinity,
          semanticLabel: 'bar',
          children: [ProgressValue()],
        ),
      );
      await pump(
        tester,
        const Progress(
          value: double.nan,
          semanticLabel: 'bar',
          children: [ProgressValue()],
        ),
      );
    } finally {
      debugPrint = original;
    }
    expect(printed, [
      '[IDS] Progress: value must be a finite number, got Infinity.',
      '[IDS] Progress: value must be a finite number, got NaN.',
    ]);
    expect(
      tester.getSemantics(find.byType(Progress)),
      matchesSemantics(label: 'bar'),
    );
    expect(tester.widget<Text>(find.byType(Text)).data, '');
    expect(tester.hasRunningAnimations, isTrue);
    expect(fill(tester).width, _width / 4);
    semantics.dispose();
  });

  testWidgets('a value builder gets the resolved state', (tester) async {
    late ProgressState state;
    Future<void> build({
      double? value,
      double max = 100,
      IdsSize size = IdsSize.standard,
      ProgressColorScheme colorScheme = ProgressColorScheme.primary,
    }) => pump(
      tester,
      Progress(
        value: value,
        max: max,
        size: size,
        colorScheme: colorScheme,
        semanticLabel: 'bar',
        getValueLabel: (value, max) => '$value of $max',
        children: [
          ProgressValue.builder(
            builder: (given) {
              state = given;
              return const SizedBox();
            },
          ),
        ],
      ),
    );

    await build(
      value: 150,
      max: 200,
      size: IdsSize.tiny,
      colorScheme: ProgressColorScheme.success,
    );
    expect(state.value, 150);
    expect(state.max, 200);
    expect(state.percent, 75);
    expect(state.valueLabel, '150.0 of 200.0');
    expect(state.size, IdsSize.tiny);
    expect(state.colorScheme, ProgressColorScheme.success);
    expect(state.indeterminate, isFalse);
    expect(state.complete, isFalse);

    await build(value: 250, max: 200);
    expect(state.value, 200);
    expect(state.percent, 100);
    expect(state.complete, isTrue);

    await build();
    expect(state.value, isNull);
    expect(state.percent, isNull);
    expect(state.valueLabel, isNull);
    expect(state.indeterminate, isTrue);
    expect(state.complete, isFalse);

    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) {};
    try {
      await build(value: 50, max: 0);
    } finally {
      debugPrint = original;
    }
    expect(state.max, 100);
    expect(state.value, isNull);
    expect(state.indeterminate, isTrue);
  });
}
