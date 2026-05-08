import 'package:flutter/material.dart';

enum GameStatus { played, active, locked }

@immutable
class MiniGame {
  const MiniGame({
    required this.id,
    required this.title,
    required this.skillType,
    required this.status,
    required this.description,
    required this.color,
    this.rating,
  });

  final int id;
  final String title;
  final String skillType;
  final GameStatus status;
  final int? rating;
  final String description;
  final Color color;

  MiniGame copyWith({
    int? id,
    String? title,
    String? skillType,
    GameStatus? status,
    int? rating,
    bool clearRating = false,
    String? description,
    Color? color,
  }) {
    return MiniGame(
      id: id ?? this.id,
      title: title ?? this.title,
      skillType: skillType ?? this.skillType,
      status: status ?? this.status,
      rating: clearRating ? null : (rating ?? this.rating),
      description: description ?? this.description,
      color: color ?? this.color,
    );
  }

  static List<MiniGame> initialGames() {
    return const [
      MiniGame(
        id: 1,
        title: 'Number Dash',
        skillType: 'math',
        status: GameStatus.played,
        rating: 3,
        description: 'Fast subtraction challenges!',
        color: Color(0xFFFF6B6B),
      ),
      MiniGame(
        id: 2,
        title: 'Word Weaver',
        skillType: 'language',
        status: GameStatus.played,
        rating: 2,
        description: 'Connect letters for words.',
        color: Color(0xFF4ECDC4),
      ),
      MiniGame(
        id: 3,
        title: 'Pattern Match',
        skillType: 'logic',
        status: GameStatus.active,
        description: 'Find the missing block!',
        color: Color(0xFFFFE66D),
      ),
      MiniGame(
        id: 4,
        title: 'Doodle Path',
        skillType: 'art',
        status: GameStatus.locked,
        description: 'Draw the way home.',
        color: Color(0xFFFF9FF3),
      ),
      MiniGame(
        id: 5,
        title: 'Rhythm Tap',
        skillType: 'music',
        status: GameStatus.locked,
        description: 'Follow the beat!',
        color: Color(0xFF48DBFB),
      ),
    ];
  }
}
