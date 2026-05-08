import 'package:daily_mini_game_quest/theme/app_theme.dart';
import 'package:flutter/material.dart';

class LiquidProgressPath extends StatefulWidget {
  const LiquidProgressPath({
    super.key,
    required this.progress,
    required this.width,
    required this.padding,
    required this.cardWidth,
    required this.gap,
    required this.count,
  });

  final double progress;
  final double width;
  final double padding;
  final double cardWidth;
  final double gap;
  final int count;

  @override
  State<LiquidProgressPath> createState() => _LiquidProgressPathState();
}

class _LiquidProgressPathState extends State<LiquidProgressPath>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bubbleController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat();

  @override
  void dispose() {
    _bubbleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: 44,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: widget.progress),
        duration: const Duration(milliseconds: 2500),
        curve: const Cubic(0.34, 1.56, 0.64, 1),
        builder: (context, animatedProgress, _) {
          final startX = widget.padding + (widget.cardWidth / 2);
          final endX = widget.padding +
              ((widget.count - 1) * (widget.cardWidth + widget.gap)) +
              (widget.cardWidth / 2);
          final fillX = startX + (endX - startX) * animatedProgress;

          return Stack(
            alignment: Alignment.centerLeft,
            children: [
              CustomPaint(
                size: Size(widget.width, 44),
                painter: _LiquidPathPainter(
                  startX: startX,
                  endX: endX,
                  fillX: fillX,
                ),
              ),
              AnimatedBuilder(
                animation: _bubbleController,
                builder: (context, _) {
                  final pulse = 1 + (_bubbleController.value * 0.25);
                  return Positioned(
                    left: fillX - 12,
                    top: 10,
                    child: Transform.scale(
                      scale: pulse,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(
                            color: const Color(0xFF4ADE80),
                            width: 4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Color.lerp(
                                    const Color(0x1A000000),
                                    const Color(0x664ADE80),
                                    _bubbleController.value,
                                  ) ??
                                  const Color(0x1A000000),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LiquidPathPainter extends CustomPainter {
  const _LiquidPathPainter({
    required this.startX,
    required this.endX,
    required this.fillX,
  });

  final double startX;
  final double endX;
  final double fillX;

  @override
  void paint(Canvas canvas, Size size) {
    const trackHeight = 12.0;
    final trackRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(startX, (size.height - trackHeight) / 2, endX - startX, trackHeight),
      const Radius.circular(999),
    );
    final trackPaint = Paint()..color = AppTheme.slate100;
    canvas.drawRRect(trackRect, trackPaint);

    final fillRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        startX,
        (size.height - trackHeight) / 2,
        (fillX - startX).clamp(0.0, endX - startX),
        trackHeight,
      ),
      const Radius.circular(999),
    );
    final fillPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF60A5FA),
          Color(0xFF34D399),
          Color(0xFF4ADE80),
        ],
      ).createShader(Rect.fromLTWH(startX, 0, endX - startX, size.height));
    canvas.drawRRect(fillRect, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _LiquidPathPainter oldDelegate) {
    return oldDelegate.fillX != fillX ||
        oldDelegate.startX != startX ||
        oldDelegate.endX != endX;
  }
}
