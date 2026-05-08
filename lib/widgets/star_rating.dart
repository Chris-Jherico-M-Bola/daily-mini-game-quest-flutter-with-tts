import 'dart:math' as math;

import 'package:daily_mini_game_quest/theme/app_theme.dart';
import 'package:flutter/material.dart';

class StarRating extends StatefulWidget {
  const StarRating({super.key, required this.rating});

  final int rating;

  @override
  State<StarRating> createState() => _StarRatingState();
}

class _StarRatingState extends State<StarRating>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final filled = index < widget.rating;
            final phase = (_controller.value * math.pi * 2) + index * 0.85;
            final scale = filled ? 1 + math.max(0, math.sin(phase)) * 0.18 : 1.0;
            final rotation = filled ? math.sin(phase) * 0.14 : 0.0;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Transform.rotate(
                angle: rotation,
                child: Transform.scale(
                  scale: scale,
                  child: Icon(
                    Icons.star_rounded,
                    size: 18,
                    color: filled ? AppTheme.yellow : AppTheme.slate300,
                    shadows: filled
                        ? const [
                            Shadow(
                              color: Color(0x99FACC15),
                              blurRadius: 8,
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
