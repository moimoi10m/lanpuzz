import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:landolt_puzzle/main.dart';

Future<void> finishTransition(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 800));
  await tester.pump();
}

void main() {
  testWidgets('First-time players complete one practice move then start 4×4', (
    tester,
  ) async {
    await tester.pumpWidget(const LandoltPuzzleApp());
    expect(find.text('今日の1問'), findsNothing);
    await tester.tap(find.text('初めての方'));
    await finishTransition(tester);
    final tiles = find.descendant(
      of: find.byType(GridView),
      matching: find.byType(InkWell),
    );
    expect(tiles, findsNWidgets(16));
    await tester.tap(tiles.at(5));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('CLEAR!'), findsOneWidget);
    expect(find.text('手数: 1'), findsNWidgets(2));
    await tester.tap(find.text('4×4で遊ぶ'));
    await finishTransition(tester);
    expect(find.text('難易度1（4×4）'), findsOneWidget);
    expect(find.text('1手で練習'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Returning players choose difficulty and can use five hints', (
    tester,
  ) async {
    await tester.pumpWidget(const LandoltPuzzleApp());
    await tester.tap(find.text('遊んだことがある方'));
    await finishTransition(tester);
    expect(find.text('難易度を選択'), findsOneWidget);
    await tester.tap(find.text('難易度1（4×4）'));
    await finishTransition(tester);
    expect(find.text('1手で練習'), findsNothing);
    for (var remaining = 5; remaining > 0; remaining--) {
      await tester.tap(find.byTooltip('ヒント（残り $remaining）'));
      await tester.pump();
      expect(find.textContaining('色のついた範囲に注目'), findsOneWidget);
      await tester.tap(find.byTooltip('押すマスを表示'));
      await tester.pump();
      expect(find.text('光ったマスを1回押してください。'), findsOneWidget);
    }
    final exhausted = find.widgetWithIcon(IconButton, Icons.lightbulb_outline);
    expect(tester.widget<IconButton>(exhausted).onPressed, isNull);
    await tester.tap(find.byTooltip('リセット'));
    await tester.pump();
    expect(find.byTooltip('ヒント（残り 5）'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
