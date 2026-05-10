import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:daily_mini_game_quest/models/mini_game.dart';
import 'package:daily_mini_game_quest/services/app_speech.dart';
import 'package:daily_mini_game_quest/screens/game_overlay_screen.dart';
import 'package:daily_mini_game_quest/theme/app_theme.dart';
import 'package:daily_mini_game_quest/widgets/game_card.dart';
import 'package:daily_mini_game_quest/widgets/liquid_progress_path.dart';
import 'package:flutter/material.dart';

class QuestScreen extends StatefulWidget {
  const QuestScreen({super.key});

  @override
  State<QuestScreen> createState() => _QuestScreenState();
}

class _QuestScreenState extends State<QuestScreen> with TickerProviderStateMixin {
  final ScrollController _railController = ScrollController();
  late final AnimationController _backgroundController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  )..repeat();
  late final AnimationController _breatheController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..repeat(reverse: true);
  late final AnimationController _headerController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  List<MiniGame> _games = MiniGame.initialGames();
  int? _expandedGameId;
  int? _celebratingId;
  int? _shakingId;
  int _shakeToken = 0;
  Timer? _shakeTimer;
  Timer? _confettiTimer;
  bool _hasWelcomed = false;

  @override
  void initState() {
    super.initState();
    AppSpeech.instance.initialize();
    unawaited(
      AppSpeech.instance.primePhrases([
        'Welcome stage select',
        ..._games.map((game) => game.title),
      ]),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speakWelcome();
    });
  }

  @override
  void dispose() {
    _shakeTimer?.cancel();
    _confettiTimer?.cancel();
    _railController.dispose();
    _backgroundController.dispose();
    _breatheController.dispose();
    _headerController.dispose();
    AppSpeech.instance.stop();
    super.dispose();
  }

  Future<void> _speakWelcome() async {
    if (!mounted || _hasWelcomed) {
      return;
    }

    _hasWelcomed = true;
    await AppSpeech.instance.speak('Welcome stage select');
  }

  Future<void> _openGame(MiniGame game) async {
    unawaited(AppSpeech.instance.speak(game.title));
    setState(() => _expandedGameId = game.id);
    await Navigator.of(context).push(
      PageRouteBuilder<bool>(
        opaque: false,
        pageBuilder: (context, animation, secondaryAnimation) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: GameOverlayScreen(game: game),
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _expandedGameId = null;
      if (game.id == 3 && _games[2].status == GameStatus.active) {
        _games = List<MiniGame>.from(_games)
          ..[2] = _games[2].copyWith(status: GameStatus.played, rating: 3)
          ..[3] = _games[3].copyWith(status: GameStatus.active);
        _celebratingId = 3;
      }
    });

    if (_celebratingId == 3) {
      _confettiTimer?.cancel();
      _confettiTimer = Timer(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() => _celebratingId = null);
        }
      });
    }
  }

  void _handleLockedTap(int id) {
    final game = _games.firstWhere((entry) => entry.id == id);
    unawaited(AppSpeech.instance.speak(game.title));
    _shakeTimer?.cancel();
    setState(() {
      _shakingId = id;
      _shakeToken += 1;
    });
    _shakeTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() => _shakingId = null);
      }
    });
  }

  void _snapToNearest(double cardExtent) {
    if (!_railController.hasClients) {
      return;
    }
    final current = _railController.offset;
    final max = _railController.position.maxScrollExtent;
    final nearest = (current / cardExtent).roundToDouble() * cardExtent;
    final target = nearest.clamp(0.0, max);
    _railController.animateTo(
      target,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isMobile = size.width < 700;
    final horizontalPadding = isMobile ? 20.0 : 40.0;
    final cardWidth = size.width < 500
        ? size.width * 0.68
        : size.width < 900
            ? 264.0
            : 288.0;
    final cardGap = size.width < 700 ? 28.0 : 48.0;
    final railPadding = math.max(horizontalPadding, (size.width - cardWidth) / 2);
    final cardExtent = cardWidth + cardGap;
    final railContentWidth =
        (railPadding * 2) + (_games.length * cardWidth) + ((_games.length - 1) * cardGap);
    final completedCount = _games.where((g) => g.status == GameStatus.played).length;
    final progress = completedCount / _games.length;
    final railHeight = isMobile ? 410.0 : 430.0;

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(color: AppTheme.background),
            ),
          ),
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _backgroundController,
              builder: (context, _) {
                final t = _backgroundController.value * math.pi * 2;
                return Stack(
                  children: [
                    _BackgroundBlob(
                      color: const Color(0x664DB5FF),
                      size: 600,
                      blur: 100,
                      top: -140,
                      left: -140,
                      dx: math.sin(t) * 12,
                      dy: math.cos(t) * 8,
                      scale: 1 + (math.sin(t) * 0.05),
                    ),
                    _BackgroundBlob(
                      color: const Color(0x66E9D5FF),
                      size: 500,
                      blur: 100,
                      top: size.height * 0.26,
                      right: -120,
                      dx: math.sin(t * 0.8) * 8,
                      dy: math.cos(t * 0.8) * 10,
                      scale: 1 + (math.sin(t * 0.8) * 0.1),
                    ),
                    _BackgroundBlob(
                      color: const Color(0x66FBCFE8),
                      size: 400,
                      blur: 80,
                      bottom: -140,
                      left: size.width * 0.25,
                      dx: math.sin(t * 1.3) * 24,
                      dy: 0,
                      scale: 1,
                    ),
                  ],
                );
              },
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(horizontalPadding, 18, horizontalPadding, 8),
                  child: _Header(controller: _headerController),
                ),
                Expanded(
                  child: Center(
                    child: AnimatedBuilder(
                      animation: _breatheController,
                      builder: (context, child) {
                        final offset = math.sin(_breatheController.value * math.pi) * -15;
                        return Transform.translate(
                          offset: Offset(0, offset),
                          child: child,
                        );
                      },
                      child: NotificationListener<ScrollEndNotification>(
                        onNotification: (_) {
                          _snapToNearest(cardExtent);
                          return false;
                        },
                        child: ScrollConfiguration(
                          behavior: const _NoScrollbarBehavior(),
                          child: SingleChildScrollView(
                            controller: _railController,
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            child: SizedBox(
                              width: railContentWidth,
                              height: railHeight,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    top: railHeight * 0.43,
                                    child: LiquidProgressPath(
                                      progress: progress,
                                      width: railContentWidth,
                                      padding: railPadding,
                                      cardWidth: cardWidth,
                                      gap: cardGap,
                                      count: _games.length,
                                    ),
                                  ),
                                  Positioned.fill(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(horizontal: railPadding),
                                      child: Row(
                                        children: [
                                          for (int index = 0; index < _games.length; index++) ...[
                                            _AnimatedRailCard(
                                              delay: Duration(milliseconds: 120 * (index + 1)),
                                              child: Hero(
                                                tag: 'card-${_games[index].id}',
                                                child: Material(
                                                  color: Colors.transparent,
                                                  child: GameCard(
                                                    game: _games[index],
                                                    width: cardWidth,
                                                    onPlay: () => _openGame(_games[index]),
                                                    onLockedTap: () => _handleLockedTap(_games[index].id),
                                                    celebrate: _celebratingId == _games[index].id,
                                                    shakeToken: _shakingId == _games[index].id
                                                        ? _shakeToken
                                                        : 0,
                                                    isExpanded: _expandedGameId == _games[index].id,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            if (index != _games.length - 1)
                                              SizedBox(width: cardGap),
                                          ],
                                        ],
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
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 430;
        final titleStyle = Theme.of(context).textTheme.headlineLarge?.copyWith(
              color: AppTheme.slate800,
              fontWeight: FontWeight.w900,
              fontSize: compact ? 32 : null,
              height: compact ? 1.05 : null,
            );

        final leading = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeTransition(
              opacity: CurvedAnimation(
                parent: controller,
                curve: const Interval(0, 0.6, curve: Curves.easeOut),
              ),
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(-0.04, 0),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: controller,
                    curve: const Interval(0, 0.6, curve: Curves.easeOutCubic),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x12000000),
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.backpack_rounded,
                        size: 20,
                        color: Colors.redAccent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Daily Quest',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: AppTheme.slate400,
                            fontSize: 10,
                            letterSpacing: 2.2,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            FadeTransition(
              opacity: CurvedAnimation(
                parent: controller,
                curve: const Interval(0.1, 0.75, curve: Curves.easeOut),
              ),
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.1),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: controller,
                    curve: const Interval(0.1, 0.75, curve: Curves.easeOutCubic),
                  ),
                ),
                child: Text.rich(
                  TextSpan(
                    children: const [
                      TextSpan(text: 'Mission '),
                      TextSpan(
                        text: '02',
                        style: TextStyle(color: AppTheme.blue),
                      ),
                      TextSpan(text: ' Progress'),
                    ],
                  ),
                  style: titleStyle,
                ),
              ),
            ),
          ],
        );

        final trailing = FadeTransition(
          opacity: CurvedAnimation(
            parent: controller,
            curve: const Interval(0.2, 1, curve: Curves.easeOut),
          ),
          child: ScaleTransition(
            scale: CurvedAnimation(
              parent: controller,
              curve: const Interval(0.2, 1, curve: Curves.easeOutBack),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 16 : 20,
                    vertical: compact ? 10 : 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppTheme.slate100),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x12000000),
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 22,
                        color: AppTheme.yellow,
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '1,420',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: AppTheme.slate800,
                                  fontWeight: FontWeight.w900,
                                  fontSize: compact ? 16 : null,
                                ),
                          ),
                          Text(
                            'Points',
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: AppTheme.slate400,
                                  fontSize: 10,
                                  letterSpacing: 1.8,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: compact ? 12 : 16),
                Container(
                  width: compact ? 56 : 64,
                  height: compact ? 56 : 64,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 16,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      'https://api.dicebear.com/9.x/adventurer/png?seed=Buddy&backgroundColor=b6e3f4&size=128',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const DecoratedBox(
                          decoration: BoxDecoration(color: Color(0xFFB6E3F4)),
                          child: Icon(
                            Icons.face_rounded,
                            color: Colors.white,
                            size: 32,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              leading,
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: trailing,
              ),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: leading),
            const SizedBox(width: 16),
            trailing,
          ],
        );
      },
    );
  }
}

class _AnimatedRailCard extends StatefulWidget {
  const _AnimatedRailCard({
    required this.child,
    required this.delay,
  });

  final Widget child;
  final Duration delay;

  @override
  State<_AnimatedRailCard> createState() => _AnimatedRailCardState();
}

class _AnimatedRailCardState extends State<_AnimatedRailCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(widget.delay, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = Curves.easeOutBack.transform(_controller.value);
        final opacity = Curves.easeOut.transform(_controller.value);
        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset((1 - t) * 50, 0),
            child: Transform.scale(
              scale: lerpDouble(0.8, 1, t) ?? 1,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

class _BackgroundBlob extends StatelessWidget {
  const _BackgroundBlob({
    required this.color,
    required this.size,
    required this.blur,
    this.top,
    this.left,
    this.right,
    this.bottom,
    required this.dx,
    required this.dy,
    required this.scale,
  });

  final Color color;
  final double size;
  final double blur;
  final double? top;
  final double? left;
  final double? right;
  final double? bottom;
  final double dx;
  final double dy;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Transform.translate(
        offset: Offset(dx, dy),
        child: Transform.scale(
          scale: scale,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: blur / 4, sigmaY: blur / 4),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NoScrollbarBehavior extends ScrollBehavior {
  const _NoScrollbarBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}
