// Issue #13. Seviye kazanıldığında gösterilen yıldızlı ve hafif konfetili katman.
// GameScreen bağlantısı Issue #40'ta yapılır.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/sounds.dart';
import '../l10n/l10n.dart';

class WinOverlay extends StatefulWidget {
  const WinOverlay({
    super.key,
    required this.stars,
    required this.onNext,
    required this.onReplay,
    this.moves,
  });

  /// Kazanılan yıldız sayısı (1–3).
  final int stars;
  final VoidCallback onNext;
  final VoidCallback onReplay;

  /// Varsa "N hamle" bilgisini gösterir.
  final int? moves;

  @override
  State<WinOverlay> createState() => _WinOverlayState();
}

class _WinOverlayState extends State<WinOverlay>
    with SingleTickerProviderStateMixin {
  static const _totalDuration = Duration(milliseconds: 1500);
  static const _cardDurationMs = 240;
  static const _starDurationMs = 240;
  static const _starStaggerMs = 120;
  static const _confettiCount = 48;

  late final AnimationController _controller;
  late final Animation<double> _cardFade;
  late final Animation<double> _cardScale;
  late final List<Animation<double>> _starFades;
  late final List<Animation<double>> _starScales;
  late final List<_ConfettiParticle> _particles;
  bool _animationStarted = false;

  @override
  void initState() {
    super.initState();
    final totalMs = _totalDuration.inMilliseconds;
    _controller = AnimationController(vsync: this, duration: _totalDuration);

    final cardEnd = _cardDurationMs / totalMs;
    _cardFade = CurvedAnimation(
      parent: _controller,
      curve: Interval(0, cardEnd, curve: Curves.easeOut),
    );
    _cardScale = Tween<double>(begin: 0.92, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0, cardEnd, curve: Curves.easeOutCubic),
      ),
    );

    // Dolu yıldızlar 120 ms arayla sırayla belirir.
    _starFades = List<Animation<double>>.generate(3, (i) {
      final start = (i * _starStaggerMs) / totalMs;
      final end = (i * _starStaggerMs + _starDurationMs) / totalMs;
      return CurvedAnimation(
        parent: _controller,
        curve: Interval(start, end, curve: Curves.easeOut),
      );
    });
    _starScales = List<Animation<double>>.generate(3, (i) {
      final start = (i * _starStaggerMs) / totalMs;
      final end = (i * _starStaggerMs + _starDurationMs) / totalMs;
      return Tween<double>(begin: 0.4, end: 1).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(start, end, curve: Curves.easeOutBack),
        ),
      );
    });

    _particles = _generateParticles();
    unawaited(_playWinSound());
  }

  Future<void> _playWinSound() async {
    try {
      await Sounds.instance.play(GameSound.kazan);
    } catch (_) {
      // Ses kapalıysa veya platform eklentisi yoksa sessizce geç.
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 1;
    } else if (!_animationStarted) {
      _animationStarted = true;
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static List<_ConfettiParticle> _generateParticles() {
    final rng = math.Random(13);
    return List<_ConfettiParticle>.generate(_confettiCount, (i) {
      return _ConfettiParticle(
        x: 0.06 + rng.nextDouble() * 0.88,
        startY: -0.18 + rng.nextDouble() * 0.30,
        fallDistance: 0.75 + rng.nextDouble() * 0.45,
        driftX: (rng.nextDouble() - 0.5) * 0.22,
        wobbleFreq: 4 + rng.nextDouble() * 6,
        wobblePhase: rng.nextDouble() * math.pi * 2,
        size: 6 + rng.nextDouble() * 4.5,
        initialAngle: rng.nextDouble() * math.pi * 2,
        spin: (rng.nextDouble() - 0.5) * 10,
        colorIndex: i,
        isCircle: i % 3 == 0,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final earnedStars = widget.stars.clamp(0, 3);

    final confettiColors = <Color>[
      scheme.primary,
      scheme.secondary,
      scheme.tertiary,
      scheme.error,
      scheme.inversePrimary,
    ];

    Widget card = Card(
      key: const ValueKey('win-card'),
      color: scheme.surfaceContainerHigh,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.winTitle,
              textAlign: TextAlign.center,
              style: textTheme.headlineMedium?.copyWith(
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 20),
            Semantics(
              label: l10n.winStarsSemantics(earnedStars),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 3; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: _buildStar(
                        index: i,
                        earned: i < earnedStars,
                        disableAnimations: disableAnimations,
                        scheme: scheme,
                      ),
                    ),
                ],
              ),
            ),
            if (widget.moves != null) ...[
              const SizedBox(height: 16),
              Text(
                l10n.winMoves(widget.moves!),
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  tapTargetSize: MaterialTapTargetSize.padded,
                ),
                onPressed: widget.onNext,
                child: Text(l10n.winNextLevel),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  tapTargetSize: MaterialTapTargetSize.padded,
                ),
                onPressed: widget.onReplay,
                child: Text(l10n.winReplay),
              ),
            ),
          ],
        ),
      ),
    );

    if (!disableAnimations) {
      card = FadeTransition(
        opacity: _cardFade,
        child: ScaleTransition(
          scale: _cardScale,
          child: card,
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: AbsorbPointer(
            child: ColoredBox(
              color: scheme.scrim.withValues(alpha: 0.55),
            ),
          ),
        ),
        if (!disableAnimations)
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: RepaintBoundary(
                  child: CustomPaint(
                    key: const ValueKey('win-confetti'),
                    painter: _ConfettiPainter(
                      animation: _controller,
                      particles: _particles,
                      colors: confettiColors,
                    ),
                  ),
                ),
              ),
            ),
          ),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 340),
                child: card,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStar({
    required int index,
    required bool earned,
    required bool disableAnimations,
    required ColorScheme scheme,
  }) {
    final size = index == 1 ? 48.0 : 40.0;
    if (!earned) {
      return Icon(
        Icons.star_border_rounded,
        key: ValueKey('win-star-$index-empty'),
        size: size,
        color: scheme.outline,
      );
    }

    final starIcon = Icon(
      Icons.star_rounded,
      key: ValueKey('win-star-$index-filled'),
      size: size,
      color: scheme.primary,
    );

    if (disableAnimations) {
      return starIcon;
    }

    return FadeTransition(
      opacity: _starFades[index],
      child: ScaleTransition(
        scale: _starScales[index],
        child: starIcon,
      ),
    );
  }
}

class _ConfettiParticle {
  const _ConfettiParticle({
    required this.x,
    required this.startY,
    required this.fallDistance,
    required this.driftX,
    required this.wobbleFreq,
    required this.wobblePhase,
    required this.size,
    required this.initialAngle,
    required this.spin,
    required this.colorIndex,
    required this.isCircle,
  });

  final double x;
  final double startY;
  final double fallDistance;
  final double driftX;
  final double wobbleFreq;
  final double wobblePhase;
  final double size;
  final double initialAngle;
  final double spin;
  final int colorIndex;
  final bool isCircle;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({
    required this.animation,
    required this.particles,
    required this.colors,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final List<_ConfettiParticle> particles;
  final List<Color> colors;
  final Paint _paint = Paint()..style = PaintingStyle.fill;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    if (t <= 0 || t >= 1 || colors.isEmpty) return;

    final easedT = Curves.easeOutQuad.transform(t);
    final fadeOut = t > 0.72 ? ((1 - t) / 0.28).clamp(0.0, 1.0) : 1.0;

    for (final p in particles) {
      final px = (p.x + p.driftX * easedT) * size.width +
          math.sin(t * p.wobbleFreq + p.wobblePhase) * 10;
      final py = (p.startY + p.fallDistance * easedT) * size.height;
      if (py < -20 || py > size.height + 20) continue;

      final baseColor = colors[p.colorIndex % colors.length];
      _paint.color = baseColor.withValues(alpha: fadeOut);

      if (p.isCircle) {
        canvas.drawCircle(Offset(px, py), p.size * 0.45, _paint);
      } else {
        canvas.save();
        canvas.translate(px, py);
        canvas.rotate(p.initialAngle + p.spin * t);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size,
              height: p.size * 0.55,
            ),
            const Radius.circular(2),
          ),
          _paint,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.colors != colors || oldDelegate.particles != particles;
  }
}
