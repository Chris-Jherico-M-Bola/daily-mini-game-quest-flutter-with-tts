import 'dart:math' as math;

import 'package:daily_mini_game_quest/models/mini_game.dart';
import 'package:daily_mini_game_quest/theme/app_theme.dart';
import 'package:daily_mini_game_quest/widgets/confetti_overlay.dart';
import 'package:daily_mini_game_quest/widgets/star_rating.dart';
import 'package:flutter/material.dart';

class GameCard extends StatefulWidget {
  const GameCard({
    super.key,
    required this.game,
    required this.width,
    required this.onPlay,
    required this.onLockedTap,
    required this.celebrate,
    required this.shakeToken,
    this.isExpanded = false,
  });

  final MiniGame game;
  final double width;
  final VoidCallback onPlay;
  final VoidCallback onLockedTap;
  final bool celebrate;
  final int shakeToken;
  final bool isExpanded;

  @override
  State<GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<GameCard> with TickerProviderStateMixin {
  late final AnimationController _breatheController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat(reverse: true);
  late final AnimationController _activeIconController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();
  late final AnimationController _ribbonController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(reverse: true);
  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2500),
  )..repeat();
  late final AnimationController _shimmerController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();
  late final AnimationController _shakeController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  bool _hovered = false;
  bool _pressed = false;

  bool get _isPlayed => widget.game.status == GameStatus.played;
  bool get _isActive => widget.game.status == GameStatus.active;
  bool get _isLocked => widget.game.status == GameStatus.locked;

  @override
  void didUpdateWidget(covariant GameCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shakeToken != oldWidget.shakeToken && widget.shakeToken != 0) {
      _shakeController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _breatheController.dispose();
    _activeIconController.dispose();
    _ribbonController.dispose();
    _pulseController.dispose();
    _shimmerController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  IconData _iconForSkill(String skillType) {
    switch (skillType) {
      case 'logic':
        return Icons.psychology_rounded;
      case 'language':
        return Icons.menu_book_rounded;
      case 'math':
        return Icons.calculate_rounded;
      case 'art':
        return Icons.palette_rounded;
      case 'music':
        return Icons.music_note_rounded;
      default:
        return Icons.extension_rounded;
    }
  }

  void _handleTap() {
    if (_isLocked) {
      widget.onLockedTap();
    } else {
      widget.onPlay();
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = widget.width < 250;
    final cardHeight = compact ? 336.0 : 320.0;
    final outerPadding = compact ? 20.0 : 24.0;
    final iconBoxSize = compact ? 96.0 : 112.0;
    final iconSize = compact ? 48.0 : 56.0;

    final boxShadow = _isActive
        ? [
            const BoxShadow(
              color: Color(0x26000000),
              blurRadius: 40,
              offset: Offset(0, 20),
              spreadRadius: -15,
            ),
            const BoxShadow(
              color: Color(0x08000000),
              blurRadius: 2,
              spreadRadius: 4,
            ),
          ]
        : const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 16,
              offset: Offset(0, 8),
              spreadRadius: -4,
            ),
          ];

    return AnimatedBuilder(
      animation: Listenable.merge([
        _breatheController,
        _activeIconController,
        _ribbonController,
        _pulseController,
        _shimmerController,
        _shakeController,
      ]),
      builder: (context, _) {
        final breatheScale = 1 + (_breatheController.value * 0.1);
        final activeScale = _isActive
            ? 1 + math.sin(_activeIconController.value * math.pi * 2) * 0.075
            : 1.0;
        final activeRotation = _isActive
            ? math.sin(_activeIconController.value * math.pi * 2) * 0.14
            : 0.0;
        final ribbonY = _isActive ? math.sin(_ribbonController.value * math.pi) * -4 : 0.0;
        final hoverLift = _hovered && !_isLocked && !widget.isExpanded ? -12.0 : 0.0;
        final hoverScale = _hovered && !_isLocked && !widget.isExpanded ? 1.02 : 1.0;
        final pressScale = _pressed ? 0.98 : 1.0;
        final shake = math.sin(_shakeController.value * math.pi * 8) *
            (1 - _shakeController.value) *
            8;

        Widget card = Container(
          width: widget.width,
          height: cardHeight,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(40),
            boxShadow: boxShadow,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(40),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Transform.scale(
                    scale: breatheScale,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: widget.game.color.withValues(alpha: 0.03),
                      ),
                    ),
                  ),
                ),
                if (_isPlayed)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Transform.translate(
                        offset: Offset(
                          (_shimmerController.value * (widget.width * 2.5)) -
                              (widget.width * 1.2),
                          0,
                        ),
                        child: Transform(
                          transform: Matrix4.skewX(0.24),
                          alignment: Alignment.center,
                          child: Container(
                            width: widget.width * 0.5,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  Color(0x66FFFFFF),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ConfettiOverlay(active: widget.celebrate),
                if (_isActive && widget.game.id > 1)
                  Positioned(
                    top: 16 + ribbonY,
                    right: -6,
                    child: Transform.rotate(
                      angle: 0.2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppTheme.blue,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x22000000),
                              blurRadius: 16,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Text(
                          'NEW!',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: Colors.white,
                                fontSize: 10,
                                letterSpacing: 0.5,
                              ),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.all(outerPadding),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Text(
                                  '0${widget.game.id}',
                                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                        color: AppTheme.slate100,
                                        fontWeight: FontWeight.w900,
                                      ),
                                ),
                                const SizedBox(width: 8),
                                if (_isPlayed)
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 20,
                                    color: Color(0xFF4ADE80),
                                  ),
                                if (_isLocked)
                                  const Icon(
                                    Icons.lock_rounded,
                                    size: 18,
                                    color: AppTheme.slate300,
                                  ),
                              ],
                            ),
                          ),
                          _ProgressRing(
                            color: widget.game.color,
                            progress: _isPlayed
                                ? 1
                                : _isActive
                                    ? 0.4
                                    : 0,
                            label: _isPlayed
                                ? '100%'
                                : _isActive
                                    ? '40%'
                                    : '0%',
                          ),
                        ],
                      ),
                      SizedBox(height: compact ? 10 : 14),
                      Transform.rotate(
                        angle: activeRotation,
                        child: Transform.scale(
                          scale: activeScale,
                          child: Container(
                            width: iconBoxSize,
                            height: iconBoxSize,
                            decoration: BoxDecoration(
                              color: widget.game.color.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(32),
                            ),
                            child: Icon(
                              _iconForSkill(widget.game.skillType),
                              size: iconSize,
                              color: widget.game.color,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        widget.game.title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: AppTheme.slate700,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.2,
                              fontSize: compact ? 18 : null,
                              height: compact ? 1.05 : null,
                            ),
                      ),
                      SizedBox(height: compact ? 4 : 6),
                      if (_isPlayed)
                        StarRating(rating: widget.game.rating ?? 0)
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            widget.game.description,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppTheme.slate400,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.8,
                                  height: 1.3,
                                ),
                          ),
                        ),
                      SizedBox(height: compact ? 12 : 18),
                      SizedBox(
                        height: compact ? 56 : 64,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: _buildFooterAction(context, compact),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );

        if (_isLocked) {
          card = ColorFiltered(
            colorFilter: const ColorFilter.matrix([
              0.7, 0.15, 0.15, 0, 0,
              0.15, 0.7, 0.15, 0, 0,
              0.15, 0.15, 0.7, 0, 0,
              0, 0, 0, 1, 0,
            ]),
            child: Opacity(opacity: 0.6, child: card),
          );
        }

        return MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() {
            _hovered = false;
            _pressed = false;
          }),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _handleTap,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapCancel: () => setState(() => _pressed = false),
            onTapUp: (_) => setState(() => _pressed = false),
            child: Transform.translate(
              offset: Offset(shake, hoverLift),
              child: Transform.scale(
                scale: hoverScale * pressScale,
                child: card,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFooterAction(BuildContext context, bool compact) {
    if (_isActive) {
      return _PlayButton(
        pulseValue: _pulseController.value,
        onTap: widget.onPlay,
        compact: compact,
      );
    }

    if (_isLocked) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.lock_rounded,
            size: compact ? 18 : 20,
            color: AppTheme.slate400,
          ),
          const SizedBox(height: 4),
          Text(
            'Locked',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppTheme.slate500,
                  fontSize: 10,
                  letterSpacing: 2,
                ),
          ),
        ],
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 18 : 24,
        vertical: compact ? 10 : 12,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.slate100, width: 2),
      ),
      child: Text(
        'Replay Mission',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppTheme.slate400,
              fontSize: 10,
              letterSpacing: 1.8,
            ),
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({
    required this.color,
    required this.progress,
    required this.label,
  });

  final Color color;
  final double progress;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: progress),
        duration: const Duration(milliseconds: 1500),
        curve: Curves.easeOutCirc,
        builder: (context, value, _) {
          return CustomPaint(
            painter: _ProgressRingPainter(
              color: color,
              progress: value,
            ),
            child: Center(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppTheme.slate400,
                      fontWeight: FontWeight.w900,
                      fontSize: 10,
                    ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({
    required this.color,
    required this.progress,
  });

  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 4.0;
    final center = size.center(Offset.zero);
    final radius = (size.width / 2) - stroke - 2;
    final basePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppTheme.slate100;
    final activePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..color = color;

    canvas.drawCircle(center, radius, basePaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

class _PlayButton extends StatefulWidget {
  const _PlayButton({
    required this.pulseValue,
    required this.onTap,
    required this.compact,
  });

  final double pulseValue;
  final VoidCallback onTap;
  final bool compact;

  @override
  State<_PlayButton> createState() => _PlayButtonState();
}

class _PlayButtonState extends State<_PlayButton> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final pulseScale = 1 + widget.pulseValue * 0.6;
    final pulseOpacity = 0.6 - (widget.pulseValue * 0.6);
    final buttonSize = widget.compact ? 68.0 : 76.0;
    final innerSize = widget.compact ? 54.0 : 60.0;
    final scale = _pressed
        ? 0.92
        : _hovered
            ? 1.1
            : 1.0;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        child: Transform.scale(
          scale: scale,
          child: SizedBox(
            width: buttonSize,
            height: buttonSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.scale(
                  scale: pulseScale,
                  child: Opacity(
                    opacity: pulseOpacity.clamp(0.0, 1.0),
                    child: Container(
                      width: innerSize,
                      height: innerSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.slate800, width: 4),
                      ),
                    ),
                  ),
                ),
                for (final entry in [0, 1, 2, 3].indexed)
                  _OrbitParticle(index: entry.$1, value: widget.pulseValue),
                Container(
                  width: innerSize,
                  height: innerSize,
                  decoration: const BoxDecoration(
                    color: AppTheme.slate800,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x4DD5E0F1),
                        blurRadius: 24,
                        offset: Offset(0, 12),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    size: 28,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrbitParticle extends StatelessWidget {
  const _OrbitParticle({
    required this.index,
    required this.value,
  });

  final int index;
  final double value;

  @override
  Widget build(BuildContext context) {
    final angle = (value * math.pi * 2) + (index * math.pi / 2);
    final radius = 18.0 + index * 4;
    return Transform.translate(
      offset: Offset(math.cos(angle) * radius, math.sin(angle) * radius),
      child: Container(
        width: 6,
        height: 6,
        decoration: const BoxDecoration(
          color: Color(0xFFFDE047),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0xAAFFFFFF),
              blurRadius: 8,
            ),
          ],
        ),
      ),
    );
  }
}
