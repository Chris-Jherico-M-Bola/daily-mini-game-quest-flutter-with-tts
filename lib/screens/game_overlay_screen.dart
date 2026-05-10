import 'dart:math' as math;

import 'package:daily_mini_game_quest/models/mini_game.dart';
import 'package:daily_mini_game_quest/theme/app_theme.dart';
import 'package:flutter/material.dart';

class GameOverlayScreen extends StatefulWidget {
  const GameOverlayScreen({
    super.key,
    required this.game,
  });

  final MiniGame game;

  @override
  State<GameOverlayScreen> createState() => _GameOverlayScreenState();
}

class _GameOverlayScreenState extends State<GameOverlayScreen>
    with TickerProviderStateMixin {
  late final AnimationController _panelController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  )..forward();
  late final AnimationController _floatController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  )..repeat();
  late final AnimationController _waveController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();
  late final AnimationController _rocketController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..repeat();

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

  @override
  void dispose() {
    _panelController.dispose();
    _floatController.dispose();
    _waveController.dispose();
    _rocketController.dispose();
    super.dispose();
  }

  void _close() {
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isCompact = size.width < 800;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Hero(
              tag: 'card-${widget.game.id}',
              child: Material(
                color: Colors.white,
                child: Container(color: Colors.white),
              ),
            ),
            Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    isCompact ? 20 : 48,
                    isCompact ? 16 : 24,
                    isCompact ? 20 : 48,
                    16,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: AnimatedBuilder(
                          animation: _panelController,
                          builder: (context, child) {
                            final opacity = Curves.easeOut.transform(_panelController.value);
                            final dx = (1 - opacity) * -20;
                            return Opacity(
                              opacity: opacity,
                              child: Transform.translate(
                                offset: Offset(dx, 0),
                                child: child,
                              ),
                            );
                          },
                          child: Row(
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: widget.game.color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x15000000),
                                      blurRadius: 20,
                                      offset: Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  _iconForSkill(widget.game.skillType),
                                  color: widget.game.color,
                                  size: 32,
                                ),
                              ),
                              const SizedBox(width: 24),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      widget.game.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                            color: AppTheme.slate800,
                                            fontWeight: FontWeight.w900,
                                          ),
                                    ),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppTheme.slate100,
                                            borderRadius: BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            'Lvl 12',
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge
                                                ?.copyWith(
                                                  color: AppTheme.slate500,
                                                  fontSize: 10,
                                                  letterSpacing: 1.6,
                                                ),
                                          ),
                                        ),
                                        Text(
                                          '${widget.game.skillType} Training',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: AppTheme.slate400,
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      ScaleTransition(
                        scale: CurvedAnimation(
                          parent: _panelController,
                          curve: const Interval(0.45, 1, curve: Curves.elasticOut),
                        ),
                        child: GestureDetector(
                          onTap: _close,
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: AppTheme.slate100,
                              shape: BoxShape.circle,
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x12000000),
                                  blurRadius: 12,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              color: AppTheme.slate700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      isCompact ? 16 : 48,
                      8,
                      isCompact ? 16 : 48,
                      16,
                    ),
                    child: FadeTransition(
                      opacity: CurvedAnimation(
                        parent: _panelController,
                        curve: const Interval(0.2, 1),
                      ),
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.04),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: _panelController,
                            curve: Curves.easeOutCubic,
                          ),
                        ),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(64),
                            border: Border.all(
                              color: AppTheme.slate100,
                              width: 12,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x17000000),
                                blurRadius: 40,
                                offset: Offset(0, 20),
                              ),
                            ],
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                top: -100,
                                left: -100,
                                child: RotationTransition(
                                  turns: Tween(begin: 0.0, end: 1.0).animate(
                                    CurvedAnimation(
                                      parent: _floatController,
                                      curve: Curves.linear,
                                    ),
                                  ),
                                  child: Container(
                                    width: 320,
                                    height: 320,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppTheme.slate200,
                                        width: 4,
                                        style: BorderStyle.solid,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: size.height * 0.26,
                                right: -20,
                                child: Container(
                                  width: 88,
                                  height: 88,
                                  decoration: const BoxDecoration(
                                    color: Color(0x665DB0FF),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: -12,
                                left: size.width * 0.25,
                                child: Container(
                                  width: 140,
                                  height: 140,
                                  decoration: const BoxDecoration(
                                    color: Color(0x55FCE7F3),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              Center(
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 32,
                                  ),
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(maxWidth: 760),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        AnimatedBuilder(
                                          animation: Listenable.merge([
                                            _floatController,
                                            _waveController,
                                          ]),
                                          builder: (context, _) {
                                            final floatY =
                                                math.sin(_floatController.value * math.pi * 2) *
                                                    25;
                                            final floatRotate =
                                                math.sin(_floatController.value * math.pi * 2) *
                                                    0.05;
                                            final waveScale =
                                                1 + math.sin(_waveController.value * math.pi * 2) *
                                                    0.1;
                                            return Transform.translate(
                                              offset: Offset(0, floatY),
                                              child: Transform.rotate(
                                                angle: floatRotate,
                                                child: Stack(
                                                  clipBehavior: Clip.none,
                                                  children: [
                                                    Image.network(
                                                      'https://api.dicebear.com/9.x/bottts/png?seed=Game${widget.game.id}&mouth=smile&baseColor=4444ff&size=256',
                                                      width: isCompact ? 220 : 260,
                                                      height: isCompact ? 220 : 260,
                                                      errorBuilder: (context, error, stackTrace) {
                                                        return _FallbackBot(
                                                          color: widget.game.color,
                                                          compact: isCompact,
                                                        );
                                                      },
                                                    ),
                                                    Positioned(
                                                      top: -10,
                                                      right: -10,
                                                      child: Transform.scale(
                                                        scale: waveScale,
                                                        child: Container(
                                                          width: 48,
                                                          height: 48,
                                                          decoration: BoxDecoration(
                                                            color: AppTheme.yellow,
                                                            shape: BoxShape.circle,
                                                            border: Border.all(
                                                              color: Colors.white,
                                                              width: 4,
                                                            ),
                                                            boxShadow: const [
                                                              BoxShadow(
                                                                color: Color(0x22000000),
                                                                blurRadius: 16,
                                                                offset: Offset(0, 8),
                                                              ),
                                                            ],
                                                          ),
                                                          alignment: Alignment.center,
                                                          child: const Text(
                                                            '👋',
                                                            style: TextStyle(fontSize: 22),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        const SizedBox(height: 32),
                                        Text(
                                          'Prepare for\nTakeoff!',
                                          textAlign: TextAlign.center,
                                          style: Theme.of(context)
                                              .textTheme
                                              .displaySmall
                                              ?.copyWith(
                                                color: AppTheme.slate800,
                                                fontWeight: FontWeight.w900,
                                                height: 1.0,
                                              ),
                                        ),
                                        const SizedBox(height: 16),
                                        Text.rich(
                                          TextSpan(
                                            children: [
                                              const TextSpan(
                                                text: 'Help BitBot solve the puzzles in ',
                                              ),
                                              TextSpan(
                                                text: widget.game.title,
                                                style: const TextStyle(
                                                  color: AppTheme.slate800,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                              const TextSpan(text: '. You\'ll earn up to '),
                                              const TextSpan(
                                                text: '50 Bonus Stars',
                                                style: TextStyle(
                                                  color: Color(0xFFEAB308),
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                              const TextSpan(text: '!'),
                                            ],
                                          ),
                                          textAlign: TextAlign.center,
                                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                color: AppTheme.slate500,
                                                height: 1.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        const SizedBox(height: 40),
                                        _PlayNowButton(
                                          compact: isCompact,
                                          rocketController: _rocketController,
                                          onTap: _close,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    isCompact ? 20 : 48,
                    8,
                    isCompact ? 20 : 48,
                    24,
                  ),
                  child: isCompact
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: _buildConnectionBars(),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Waiting for connection...',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: AppTheme.slate400,
                                    letterSpacing: 1.2,
                                    fontWeight: FontWeight.w900,
                                  ),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            ..._buildConnectionBars(),
                            const Spacer(),
                            Flexible(
                              child: Text(
                                'Waiting for connection...',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.right,
                                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                      color: AppTheme.slate400,
                                      letterSpacing: 1.4,
                                      fontWeight: FontWeight.w900,
                                    ),
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayNowButton extends StatefulWidget {
  const _PlayNowButton({
    required this.compact,
    required this.rocketController,
    required this.onTap,
  });

  final bool compact;
  final AnimationController rocketController;
  final VoidCallback onTap;

  @override
  State<_PlayNowButton> createState() => _PlayNowButtonState();
}

class _PlayNowButtonState extends State<_PlayNowButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final scale = _pressed
        ? 0.95
        : _hovered
            ? 1.05
            : 1.0;
    final lift = _hovered ? -4.0 : 0.0;
    final horizontalPadding = widget.compact ? 22.0 : 32.0;
    final verticalPadding = widget.compact ? 18.0 : 24.0;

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
        child: Transform.translate(
          offset: Offset(0, lift),
          child: Transform.scale(
            scale: scale,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              decoration: BoxDecoration(
                color: AppTheme.green,
                borderRadius: BorderRadius.circular(40),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x664ADE80),
                    blurRadius: 28,
                    offset: Offset(0, 14),
                  ),
                ],
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.play_arrow_rounded,
                      size: widget.compact ? 30 : 34,
                      color: Colors.white,
                    ),
                    SizedBox(width: widget.compact ? 8 : 10),
                    Text(
                      'PLAY NOW!',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: widget.compact ? 18 : null,
                          ),
                    ),
                    SizedBox(width: widget.compact ? 8 : 12),
                    AnimatedBuilder(
                      animation: widget.rocketController,
                      builder: (context, _) {
                        final dx = math.sin(widget.rocketController.value * math.pi * 2) * 5;
                        return Transform.translate(
                          offset: Offset(dx, 0),
                          child: Icon(
                            Icons.rocket_launch_rounded,
                            size: widget.compact ? 24 : 28,
                            color: Colors.white,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

List<Widget> _buildConnectionBars() {
  return List.generate(3, (index) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: SizedBox(
        width: 48,
        height: 12,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 1500 + (index * 200)),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            return DecoratedBox(
              decoration: BoxDecoration(
                color: AppTheme.slate100,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: value,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFF93C5FD),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  });
}

class _FallbackBot extends StatelessWidget {
  const _FallbackBot({
    required this.color,
    required this.compact,
  });

  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 220.0 : 260.0;
    return CustomPaint(
      size: Size.square(size),
      painter: _BotPainter(color),
    );
  }
}

class _BotPainter extends CustomPainter {
  const _BotPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final bodyPaint = Paint()..color = const Color(0xFFEFF6FF);
    final accentPaint = Paint()..color = color;
    final eyePaint = Paint()..color = AppTheme.slate800;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: size.width * 0.56, height: size.height * 0.44),
        Radius.circular(size.width * 0.14),
      ),
      bodyPaint,
    );
    canvas.drawCircle(
      Offset(center.dx, center.dy - size.height * 0.2),
      size.width * 0.16,
      bodyPaint,
    );
    canvas.drawCircle(
      Offset(center.dx - size.width * 0.06, center.dy - size.height * 0.22),
      size.width * 0.018,
      eyePaint,
    );
    canvas.drawCircle(
      Offset(center.dx + size.width * 0.06, center.dy - size.height * 0.22),
      size.width * 0.018,
      eyePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx, center.dy - size.height * 0.13),
          width: size.width * 0.12,
          height: size.height * 0.03,
        ),
        Radius.circular(size.width * 0.03),
      ),
      accentPaint,
    );
    canvas.drawCircle(
      Offset(center.dx, center.dy - size.height * 0.34),
      size.width * 0.028,
      accentPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - size.height * 0.31),
      Offset(center.dx, center.dy - size.height * 0.26),
      Paint()
        ..color = accentPaint.color
        ..strokeWidth = size.width * 0.018
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _BotPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
