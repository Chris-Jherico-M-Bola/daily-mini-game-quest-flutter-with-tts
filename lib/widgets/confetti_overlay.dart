import 'dart:math' as math;

import 'package:flutter/material.dart';

class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({
    super.key,
    required this.active,
    this.colors = const [
      Color(0xFFFFFF00),
      Color(0xFFFF00FF),
      Color(0xFF00FFFF),
      Color(0xFFFF4D4D),
      Color(0xFF32D74B),
    ],
  });

  final bool active;
  final List<Color> colors;

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  late List<_ConfettiPiece> _pieces;

  @override
  void initState() {
    super.initState();
    _pieces = _buildPieces();
    if (widget.active) {
      _controller.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(covariant ConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      _pieces = _buildPieces();
      _controller.forward(from: 0);
    }
  }

  List<_ConfettiPiece> _buildPieces() {
    final random = math.Random();
    return List.generate(20, (index) {
      final angle = random.nextDouble() * math.pi * 2;
      final distance = 55 + random.nextDouble() * 85;
      return _ConfettiPiece(
        color: widget.colors[index % widget.colors.length],
        angle: angle,
        distance: distance,
        size: 5 + random.nextDouble() * 5,
        spin: random.nextDouble() * math.pi * 4,
        delay: random.nextDouble() * 0.18,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (!widget.active && _controller.isDismissed) {
            return const SizedBox.shrink();
          }
          return ClipRRect(
            borderRadius: BorderRadius.circular(36),
            child: Stack(
              fit: StackFit.expand,
              children: _pieces.map((piece) {
                final t = ((_controller.value - piece.delay) / (1 - piece.delay))
                    .clamp(0.0, 1.0);
                final eased = Curves.easeOutCubic.transform(t);
                final dx = math.cos(piece.angle) * piece.distance * eased;
                final dy = math.sin(piece.angle) * piece.distance * eased;
                final opacity = (1 - t).clamp(0.0, 1.0);
                return Positioned(
                  left: null,
                  right: null,
                  top: null,
                  bottom: null,
                  child: Align(
                    child: Transform.translate(
                      offset: Offset(dx, dy),
                      child: Transform.rotate(
                        angle: piece.spin * eased,
                        child: Opacity(
                          opacity: opacity,
                          child: Container(
                            width: piece.size,
                            height: piece.size,
                            decoration: BoxDecoration(
                              color: piece.color,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }
}

class _ConfettiPiece {
  const _ConfettiPiece({
    required this.color,
    required this.angle,
    required this.distance,
    required this.size,
    required this.spin,
    required this.delay,
  });

  final Color color;
  final double angle;
  final double distance;
  final double size;
  final double spin;
  final double delay;
}
