import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:landolt_puzzle/main.dart';

void main() {
  test('Daily puzzle rolls over at midnight in Japan', () {
    expect(dailyDate(DateTime.utc(2026, 12, 16, 14, 59)), '2026-12-16');
    expect(dailyDate(DateTime.utc(2026, 12, 16, 15)), '2026-12-17');
  });

  testWidgets('Practice starts from the menu and clears in one move', (
    tester,
  ) async {
    await tester.pumpWidget(const LandoltPuzzleApp());
    expect(find.text('フリープレイ'), findsOneWidget);
    expect(find.text('今日の1問'), findsOneWidget);
    await tester.tap(find.text('1手で練習'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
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
    expect(find.text('4×4で遊ぶ'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Daily board can be restarted and its hint has two stages', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LandoltPuzzlePage(
          difficulty: Difficulty.two,
          daily: '2026-12-16',
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    List<int> positions() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((widget) => widget.painter)
        .whereType<LandoltPainter>()
        .map((painter) => painter.direction)
        .toList();
    final before = positions();
    expect(before, hasLength(25));
    expect(find.byTooltip('新しい盤面'), findsNothing);
    expect(find.textContaining('シャッフル:'), findsNothing);
    await tester.tap(find.byTooltip('ヒント（残り 3）'));
    await tester.pump();
    expect(find.textContaining('色のついた範囲に注目'), findsOneWidget);
    await tester.tap(find.byTooltip('押すマスを表示'));
    await tester.pump();
    expect(find.text('光ったマスを1回押してください。'), findsOneWidget);
    final tiles = find.descendant(
      of: find.byType(GridView),
      matching: find.byType(InkWell),
    );
    await tester.tap(tiles.first);
    await tester.pump();
    expect(positions(), isNot(before));
    await tester.tap(find.byTooltip('リセット'));
    await tester.pump();
    expect(positions(), before);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      const MaterialApp(
        home: LandoltPuzzlePage(
          difficulty: Difficulty.two,
          daily: '2026-12-16',
        ),
      ),
    );
    await tester.pump();
    expect(positions(), before);
    await tester.pumpWidget(const SizedBox());
  });
}
