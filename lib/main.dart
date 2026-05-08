import 'package:daily_mini_game_quest/screens/quest_screen.dart';
import 'package:daily_mini_game_quest/theme/app_theme.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const DailyMiniGameQuestApp());
}

class DailyMiniGameQuestApp extends StatelessWidget {
  const DailyMiniGameQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daily Mini-Game Quest',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const QuestScreen(),
    );
  }
}
