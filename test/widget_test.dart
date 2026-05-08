import 'package:daily_mini_game_quest/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app renders quest header', (tester) async {
    await tester.pumpWidget(const DailyMiniGameQuestApp());
    await tester.pump();

    expect(find.text('Daily Quest'), findsOneWidget);
    expect(find.textContaining('Mission'), findsOneWidget);
  });
}
