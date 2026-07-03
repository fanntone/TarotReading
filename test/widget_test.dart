import 'package:flutter_test/flutter_test.dart';

import 'package:star_tarot/main.dart';

void main() {
  testWidgets('home screen renders question flow entry', (tester) async {
    await tester.pumpWidget(const StarTarotApp());
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('今晚，想問什麼呢？'), findsOneWidget);
    expect(find.text('開 始 抽 牌 ✦'), findsOneWidget);
    expect(find.text('愛情'), findsOneWidget);
    expect(find.text('三張牌陣'), findsOneWidget);
  });
}
