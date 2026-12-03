// Issue #16. İlk açılışta 3 kartlık "Nasıl oynanır" ekranı.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_theme.dart';
import '../core/ball_skin.dart';
import '../core/models.dart';
import '../l10n/l10n.dart';
import '../levels/level_select_screen.dart';

/// İlk açılış ekranının tamamlandığını tutan SharedPreferences anahtarı.
const String onboardingDonePrefKey = 'onboarding_done';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.skin = const ColorSkin()});

  final BallSkin skin;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _finishing = false;

  static List<_OnboardingCardData> _buildCards(AppLocalizations l10n) => [
        _OnboardingCardData(
          title: l10n.onboardingCard1Title,
          subtitle: l10n.onboardingCard1Subtitle,
          step: 0,
        ),
        _OnboardingCardData(
          title: l10n.onboardingCard2Title,
          subtitle: l10n.onboardingCard2Subtitle,
          step: 1,
        ),
        _OnboardingCardData(
          title: l10n.onboardingCard3Title,
          subtitle: l10n.onboardingCard3Subtitle,
          step: 2,
        ),
      ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(onboardingDonePrefKey, true);
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LevelSelectScreen()),
    );
  }

  void _nextPage(bool disableAnimations, int totalCards) {
    final target = _currentPage + 1;
    if (target >= totalCards) return;
    if (disableAnimations) {
      _pageController.jumpToPage(target);
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final cards = _buildCards(l10n);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final isLastPage = _currentPage == cards.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Üst bar: her sayfada erişilebilir "Atla" düğmesi (≥ 48 dp).
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 12, 0),
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  key: const ValueKey('onboarding-skip'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(64, 48),
                    foregroundColor: scheme.onSurfaceVariant,
                  ),
                  onPressed: _finish,
                  child: Text(l10n.onboardingSkip),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: cards.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  final card = cards[index];
                  return _OnboardingPage(
                    data: card,
                    skin: card.step == 2
                        ? _PhotoPreviewSkin(scheme: scheme)
                        : widget.skin,
                  );
                },
              ),
            ),
            // Alt bar: sayfa noktaları ve İleri / Başla düğmesi.
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    label: l10n.onboardingPageIndicator(
                      _currentPage + 1,
                      cards.length,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < cards.length; i++)
                          AnimatedContainer(
                            key: ValueKey('onboarding-dot-$i'),
                            duration: disableAnimations
                                ? Duration.zero
                                : const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: i == _currentPage ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _currentPage
                                  ? scheme.primary
                                  : scheme.outlineVariant,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 360),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: ValueKey(
                          isLastPage ? 'onboarding-start' : 'onboarding-next',
                        ),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        onPressed: isLastPage
                            ? _finish
                            : () => _nextPage(disableAnimations, cards.length),
                        child: Text(
                          isLastPage ? l10n.onboardingStart : l10n.onboardingNext,
                        ),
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
  }
}

class _OnboardingCardData {
  const _OnboardingCardData({
    required this.title,
    required this.subtitle,
    required this.step,
  });

  final String title;
  final String subtitle;
  final int step;
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data, required this.skin});

  final _OnboardingCardData data;
  final BallSkin skin;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                flex: 3,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _TubesIllustration(step: data.step, skin: skin),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                data.title,
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                data.subtitle,
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 3. kart için görsel asset gerektirmeyen sembolik fotoğraf topu kaplaması.
class _PhotoPreviewSkin implements BallSkin {
  const _PhotoPreviewSkin({required this.scheme});

  final ColorScheme scheme;

  static const _icons = <IconData>[
    Icons.pets_outlined,
    Icons.local_cafe_outlined,
    Icons.local_florist_outlined,
  ];

  @override
  Widget buildBall(ColorId id, double size) {
    final accent = ColorSkin.palette[id % ColorSkin.palette.length];
    final icon = _icons[id % _icons.length];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        shape: BoxShape.circle,
        border: Border.all(color: accent, width: 2.2),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: size * 0.54, color: scheme.onSurface),
    );
  }
}

class _PlacedBall {
  const _PlacedBall({
    required this.tubeIndex,
    required this.slotIndex,
    required this.colorId,
    this.lifted = false,
  });

  final int tubeIndex;
  final int slotIndex;
  final ColorId colorId;
  final bool lifted;
}

/// CustomPainter ile tüpleri/okları çizen, topları BallSkin ile yerleştiren sahne.
class _TubesIllustration extends StatelessWidget {
  const _TubesIllustration({required this.step, required this.skin});

  final int step;
  final BallSkin skin;

  static const double _width = 240;
  static const double _height = 200;
  static const int _tubeCount = 3;
  static const int _capacity = 4;
  static const double _ballSize = 30;
  static const double _ballGap = 4;
  static const double _pad = 6;
  static const double _tubeSpacing = 28;
  static const double _tubeTop = 46;

  static double get _tubeWidth => _ballSize + _pad * 2;
  static double get _tubeHeight =>
      _capacity * (_ballSize + _ballGap) - _ballGap + _pad * 2;
  static double get _startX =>
      (_width - (_tubeCount * _tubeWidth + (_tubeCount - 1) * _tubeSpacing)) /
      2;

  static double _tubeLeft(int i) => _startX + i * (_tubeWidth + _tubeSpacing);

  static Offset _ballTopLeft(_PlacedBall b) {
    final left = _tubeLeft(b.tubeIndex) + _pad;
    final top = b.lifted
        ? _tubeTop - _ballSize - 8
        : _tubeTop +
            _tubeHeight -
            _pad -
            _ballSize -
            b.slotIndex * (_ballSize + _ballGap);
    return Offset(left, top);
  }

  List<_PlacedBall> _ballsForStep() => switch (step) {
        // Kart 1: İlk tüpe dokunuldu, üstteki kırmızı top havaya kalktı.
        0 => const [
            _PlacedBall(tubeIndex: 0, slotIndex: 0, colorId: 1),
            _PlacedBall(tubeIndex: 0, slotIndex: 1, colorId: 0),
            _PlacedBall(tubeIndex: 0, slotIndex: 2, colorId: 0, lifted: true),
            _PlacedBall(tubeIndex: 1, slotIndex: 0, colorId: 1),
            _PlacedBall(tubeIndex: 1, slotIndex: 1, colorId: 1),
            _PlacedBall(tubeIndex: 1, slotIndex: 2, colorId: 0),
          ],
        // Kart 2: Seçilen kırmızı top, ikinci tüpteki kırmızının üstüne bırakıldı.
        1 => const [
            _PlacedBall(tubeIndex: 0, slotIndex: 0, colorId: 1),
            _PlacedBall(tubeIndex: 0, slotIndex: 1, colorId: 0),
            _PlacedBall(tubeIndex: 1, slotIndex: 0, colorId: 1),
            _PlacedBall(tubeIndex: 1, slotIndex: 1, colorId: 1),
            _PlacedBall(tubeIndex: 1, slotIndex: 2, colorId: 0),
            _PlacedBall(tubeIndex: 1, slotIndex: 3, colorId: 0),
          ],
        // Kart 3: Fotoğraf toplarıyla dolu/sıralanan tüpler.
        _ => const [
            _PlacedBall(tubeIndex: 0, slotIndex: 0, colorId: 0),
            _PlacedBall(tubeIndex: 0, slotIndex: 1, colorId: 0),
            _PlacedBall(tubeIndex: 0, slotIndex: 2, colorId: 0),
            _PlacedBall(tubeIndex: 0, slotIndex: 3, colorId: 0),
            _PlacedBall(tubeIndex: 1, slotIndex: 0, colorId: 1),
            _PlacedBall(tubeIndex: 1, slotIndex: 1, colorId: 1),
            _PlacedBall(tubeIndex: 1, slotIndex: 2, colorId: 2),
            _PlacedBall(tubeIndex: 2, slotIndex: 0, colorId: 2),
            _PlacedBall(tubeIndex: 2, slotIndex: 1, colorId: 2),
            _PlacedBall(tubeIndex: 2, slotIndex: 2, colorId: 1),
          ],
      };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final balls = _ballsForStep();

    return SizedBox(
      width: _width,
      height: _height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CustomPaint(
            size: const Size(_width, _height),
            painter: _TubesScenePainter(
              step: step,
              tubeStroke: AppTheme.tubeStroke(context),
              tubeFill: AppTheme.tubeFill(context),
              accentColor: scheme.primary,
              tubeWidth: _tubeWidth,
              tubeHeight: _tubeHeight,
              tubeTop: _tubeTop,
              ballSize: _ballSize,
              startX: _startX,
              tubeSpacing: _tubeSpacing,
            ),
          ),
          for (final b in balls)
            Positioned(
              left: _ballTopLeft(b).dx,
              top: _ballTopLeft(b).dy,
              child: skin.buildBall(b.colorId, _ballSize),
            ),
        ],
      ),
    );
  }
}

class _TubesScenePainter extends CustomPainter {
  const _TubesScenePainter({
    required this.step,
    required this.tubeStroke,
    required this.tubeFill,
    required this.accentColor,
    required this.tubeWidth,
    required this.tubeHeight,
    required this.tubeTop,
    required this.ballSize,
    required this.startX,
    required this.tubeSpacing,
  });

  final int step;
  final Color tubeStroke;
  final Color tubeFill;
  final Color accentColor;
  final double tubeWidth;
  final double tubeHeight;
  final double tubeTop;
  final double ballSize;
  final double startX;
  final double tubeSpacing;

  double _tubeCenterX(int i) =>
      startX + i * (tubeWidth + tubeSpacing) + tubeWidth / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()
      ..color = tubeFill
      ..style = PaintingStyle.fill;

    for (var i = 0; i < 3; i++) {
      final left = startX + i * (tubeWidth + tubeSpacing);
      final rect = Rect.fromLTWH(left, tubeTop, tubeWidth, tubeHeight);
      final rrect = RRect.fromRectAndCorners(
        rect,
        topLeft: const Radius.circular(4),
        topRight: const Radius.circular(4),
        bottomLeft: Radius.circular(tubeWidth / 2),
        bottomRight: Radius.circular(tubeWidth / 2),
      );

      final isHighlighted = (step == 0 && i == 0) ||
          (step == 1 && i == 1) ||
          (step == 2 && i == 0);
      final isSecondaryTarget = step == 1 && i == 2;

      canvas.drawRRect(rrect, fillPaint);

      final borderPaint = Paint()
        ..color = isHighlighted
            ? accentColor
            : isSecondaryTarget
                ? accentColor.withValues(alpha: 0.55)
                : tubeStroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = isHighlighted ? 2.8 : 2.0;

      canvas.drawRRect(rrect, borderPaint);

      // Tüp ağzı kenarı.
      final rimPaint = Paint()
        ..color = borderPaint.color
        ..strokeCap = StrokeCap.round
        ..strokeWidth = borderPaint.strokeWidth;
      canvas.drawLine(
        Offset(left - 2, tubeTop),
        Offset(left + tubeWidth + 2, tubeTop),
        rimPaint,
      );
    }

    if (step == 0) {
      // Seçilen topun etrafında vurgu halkası.
      final liftedCenter = Offset(
        _tubeCenterX(0),
        tubeTop - ballSize / 2 - 8,
      );
      final haloPaint = Paint()
        ..color = accentColor.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2;
      canvas.drawCircle(liftedCenter, ballSize / 2 + 5, haloPaint);
    } else if (step == 1) {
      // Birinci tüpten ikinci tüpe (aynı renk üstüne) kavisli taşıma oku.
      _drawCurvedArrow(
        canvas,
        from: Offset(_tubeCenterX(0), tubeTop - 8),
        to: Offset(_tubeCenterX(1), tubeTop - 8),
        peakY: 8,
        color: accentColor,
        strokeWidth: 2.4,
      );
      // Üçüncü (boş) tüpe de taşınabileceğini gösteren hafif ikincil ok.
      _drawCurvedArrow(
        canvas,
        from: Offset(_tubeCenterX(1) + 10, tubeTop - 10),
        to: Offset(_tubeCenterX(2), tubeTop - 8),
        peakY: 16,
        color: accentColor.withValues(alpha: 0.45),
        strokeWidth: 1.8,
      );
    }
  }

  void _drawCurvedArrow(
    Canvas canvas, {
    required Offset from,
    required Offset to,
    required double peakY,
    required Color color,
    required double strokeWidth,
  }) {
    final control = Offset((from.dx + to.dx) / 2, peakY);
    final path = Path()
      ..moveTo(from.dx, from.dy)
      ..quadraticBezierTo(control.dx, control.dy, to.dx, to.dy);

    final arrowPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, arrowPaint);

    // Ok ucu açısını bitiş teğetinden hesapla.
    final angle = math.atan2(to.dy - control.dy, to.dx - control.dx);
    const headLen = 7.0;
    const headSpread = 0.55;
    final p1 = Offset(
      to.dx - headLen * math.cos(angle - headSpread),
      to.dy - headLen * math.sin(angle - headSpread),
    );
    final p2 = Offset(
      to.dx - headLen * math.cos(angle + headSpread),
      to.dy - headLen * math.sin(angle + headSpread),
    );
    final headPath = Path()
      ..moveTo(p1.dx, p1.dy)
      ..lineTo(to.dx, to.dy)
      ..lineTo(p2.dx, p2.dy);
    canvas.drawPath(headPath, arrowPaint..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(covariant _TubesScenePainter oldDelegate) {
    return oldDelegate.step != step ||
        oldDelegate.tubeStroke != tubeStroke ||
        oldDelegate.tubeFill != tubeFill ||
        oldDelegate.accentColor != accentColor;
  }
}
