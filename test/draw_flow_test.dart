import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:star_tarot/data/session.dart';
import 'package:star_tarot/screens/draw_screen.dart';
import 'package:star_tarot/widgets/tarot_card_face.dart';

void main() {
  testWidgets('picking 3 fan cards navigates to reveal with 3 slots',
      (tester) async {
    tester.view.physicalSize = const Size(430, 880);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    const session = ReadingSession(
      question: '',
      topicKey: 'love',
      spread: SpreadType.three,
    );
    await tester.pumpWidget(
        const MaterialApp(home: DrawScreen(session: session)));
    await tester.pump(const Duration(milliseconds: 100));

    final backs = find.byType(TarotCardBack);
    expect(backs, findsNWidgets(22));

    // 點三張不同的牌（用 warnIfMissed:false，扇形牌部分在畫面外）
    await tester.tap(backs.at(8), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('已選 1 / 3'), findsOneWidget);

    await tester.tap(backs.at(11), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('已選 2 / 3'), findsOneWidget);

    await tester.tap(backs.at(14), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('已選 3 / 3'), findsOneWidget);

    // 等待導航（950ms delay + 500ms 轉場）
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('過 去'), findsOneWidget);
    expect(find.text('現 在'), findsOneWidget);
    expect(find.text('未 來'), findsOneWidget);
  });
}
