import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ids_flutter/ids.dart';
import 'package:ids_flutter/src/components/group/group.dart';

import 'test_theme.dart';

Future<void> pump(WidgetTester tester, Widget group) => tester.pumpWidget(
  Directionality(
    textDirection: TextDirection.ltr,
    child: IdsProvider(
      theme: testTheme,
      child: Align(alignment: Alignment.topLeft, child: group),
    ),
  ),
);

const a = SizedBox(key: Key('a'), width: 40, height: 20);
const b = SizedBox(key: Key('b'), width: 30, height: 36);

Rect rectOf(WidgetTester tester, String key) =>
    tester.getRect(find.byKey(Key(key)));

Widget _sizeText(BuildContext context) => Text(Group.sizeOf(context)!.name);

void main() {
  testWidgets('attached children touch and share the tallest height', (
    tester,
  ) async {
    await pump(tester, const Group(children: [a, b]));
    expect(rectOf(tester, 'a'), const Rect.fromLTWH(0, 0, 40, 36));
    expect(rectOf(tester, 'b'), const Rect.fromLTWH(40, 0, 30, 36));
  });

  testWidgets('separated children keep 8px apart', (tester) async {
    await pump(
      tester,
      const Group(
        children: [
          Wrap(spacing: 8, children: [a, b]),
        ],
      ),
    );
    expect(rectOf(tester, 'b').left, 48);
  });

  testWidgets('vertical stacks and shares the widest width', (tester) async {
    await pump(
      tester,
      const Group(orientation: Axis.vertical, children: [a, b]),
    );
    expect(rectOf(tester, 'a'), const Rect.fromLTWH(0, 0, 40, 20));
    expect(rectOf(tester, 'b'), const Rect.fromLTWH(0, 20, 40, 36));
  });

  testWidgets('separator crosses an attached group', (tester) async {
    await pump(tester, const Group(children: [a, GroupSeparator(), b]));
    expect(tester.getSize(find.byType(Divider)), const Size(1, 36));
    expect(rectOf(tester, 'b').left, 41);

    await pump(
      tester,
      const Group(
        orientation: Axis.vertical,
        children: [a, GroupSeparator(), b],
      ),
    );
    expect(tester.getSize(find.byType(Divider)), const Size(40, 1));
  });

  testWidgets('a wrapped separator defaults to the group control height', (
    tester,
  ) async {
    await pump(
      tester,
      const Group(
        size: IdsSize.tiny,
        children: [
          Wrap(spacing: 8, children: [a, GroupSeparator(), b]),
        ],
      ),
    );
    final line = tester.getRect(find.byType(Divider));
    expect(line.size, const Size(1, 32));
    expect(line.left, 48);
    expect(rectOf(tester, 'b').left, 57);
  });

  testWidgets('a nested group takes the outer size', (tester) async {
    await pump(
      tester,
      const Group(
        size: IdsSize.tiny,
        children: [
          Group(children: [Builder(builder: _sizeText)]),
        ],
      ),
    );
    expect(find.text('tiny'), findsOneWidget);
  });

  testWidgets('separator outside a group fails', (tester) async {
    await pump(tester, const GroupSeparator());
    expect(tester.takeException(), isAssertionError);
  });

  testWidgets('semanticLabel names the group', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      const Group(semanticLabel: '글자 모양', children: [Text('굵게'), Text('기울임')]),
    );
    expect(find.semantics.byLabel('글자 모양'), findsOne);
    expect(find.semantics.byLabel('굵게'), findsOne);
    semantics.dispose();
  });
}
