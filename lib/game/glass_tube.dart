// Cam tüp görünümü: koyu temada "Gece camı" (A), açık temada "Pastel gün batımı" (B).
// Cemil'in seçimi, 11 Aralık 2026. Yalnız çizim; tüp ölçüleri ve top konumları GameScreen'de aynı kalır.
import 'package:flutter/material.dart';

/// Tema parlaklığına göre tahta arka planı ve cam renkleri.
class TubeLook {
  const TubeLook({
    required this.background,
    required this.ink,
    required this.glass,
    required this.glassAlphas,
    required this.innerTint,
    required this.edge,
    required this.highlight,
    required this.mouthFill,
    required this.shadow,
    required this.selected,
    required this.complete,
  });

  final Gradient background;
  final Color ink;
  final Color glass;
  final List<double> glassAlphas;
  final Color? innerTint;
  final Color edge;
  final double highlight;
  final Color mouthFill;
  final Color shadow;
  final Color selected;
  final Color complete;

  /// A · Gece camı (koyu tema).
  static const night = TubeLook(
    background: RadialGradient(
      center: Alignment(0, -0.35),
      radius: 1.25,
      colors: [Color(0xFF22345E), Color(0xFF121C38), Color(0xFF070B18)],
      stops: [0, 0.6, 1],
    ),
    ink: Color(0xFFEAF0FF),
    glass: Color(0xFFCFE0FF),
    glassAlphas: [0.22, 0.06, 0.04, 0.16],
    innerTint: Color(0x400A1228),
    edge: Color(0x8CDFE9FF),
    highlight: 0.45,
    mouthFill: Color(0x1ACFE0FF),
    shadow: Color(0x99000000),
    selected: Color(0xFF8FB3FF),
    complete: Color(0xFFFFD166),
  );

  /// B · Pastel gün batımı (açık tema).
  static const sunset = TubeLook(
    background: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFFFE3D3), Color(0xFFF3D2E6), Color(0xFFD9D2F5)],
      stops: [0, 0.55, 1],
    ),
    ink: Color(0xFF5A3D5C),
    glass: Color(0xFFFFFFFF),
    glassAlphas: [0.65, 0.32, 0.28, 0.55],
    innerTint: null,
    edge: Color(0xF2FFFFFF),
    highlight: 0.8,
    mouthFill: Color(0x8CFFFFFF),
    shadow: Color(0x598A5A9A),
    selected: Color(0xFF8A5AD6),
    complete: Color(0xFFE39B2D),
  );

  static TubeLook of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? night : sunset;
}

/// Tüpün gövde yolu: düz üst, yuvarlak dip (yarıçap = genişlik / 2).
Path _bodyPath(Size s) {
  final r = s.width / 2;
  return Path()
    ..moveTo(0, 0)
    ..lineTo(0, s.height - r)
    ..arcToPoint(Offset(s.width, s.height - r),
        radius: Radius.circular(r), clockwise: false)
    ..lineTo(s.width, 0)
    ..close();
}

/// Topların ARKASINDA kalan katman: yer gölgesi + cam dolgusu.
class GlassTubeBackPainter extends CustomPainter {
  const GlassTubeBackPainter(this.look);

  final TubeLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w / 2, size.height + 7), width: w * 1.25, height: 12),
      Paint()
        ..color = look.shadow
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    final body = _bodyPath(size);
    final a = look.glassAlphas;
    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          colors: [
            look.glass.withValues(alpha: a[0]),
            look.glass.withValues(alpha: a[1]),
            look.glass.withValues(alpha: a[2]),
            look.glass.withValues(alpha: a[3]),
          ],
          stops: const [0, 0.18, 0.75, 1],
        ).createShader(Offset.zero & size),
    );
    final tint = look.innerTint;
    if (tint != null) canvas.drawPath(body, Paint()..color = tint);
  }

  @override
  bool shouldRepaint(GlassTubeBackPainter old) => old.look != look;
}

/// Topların ÖNÜNDE kalan katman: kenar, ışık yansımaları, ağız halkası.
class GlassTubeFrontPainter extends CustomPainter {
  const GlassTubeFrontPainter({
    required this.look,
    required this.selected,
    required this.complete,
  });

  final TubeLook look;
  final bool selected;
  final bool complete;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = w / 2;
    final body = _bodyPath(size);
    const white = Color(0xFFFFFFFF);

    final state = complete ? look.complete : (selected ? look.selected : null);
    if (state != null) {
      canvas.drawPath(
        body,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..color = state.withValues(alpha: 0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = state == null ? 1.4 : 2.2
        ..color = state ?? look.edge,
    );

    // Sol kalın, sağ ince ışık yansıması + dipte kavisli parlama.
    final hl = look.highlight;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.1, h * 0.06, w * 0.1, h * 0.72),
        Radius.circular(w * 0.05),
      ),
      Paint()
        ..color = white.withValues(alpha: hl)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.82, h * 0.1, 1.6, h * 0.55),
        const Radius.circular(1),
      ),
      Paint()..color = white.withValues(alpha: hl * 0.7),
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(r, h - r), radius: r - w * 0.16),
      2.0,
      1.1,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = white.withValues(alpha: hl * 0.8)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1),
    );

    // Ağız: gövdeden biraz geniş oval cam dudak.
    final mouth = Rect.fromCenter(center: Offset(r, 0), width: w + 6, height: 10);
    canvas.drawOval(mouth, Paint()..color = look.mouthFill);
    canvas.drawOval(
      mouth,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = (state ?? look.edge),
    );
  }

  @override
  bool shouldRepaint(GlassTubeFrontPainter old) =>
      old.look != look || old.selected != selected || old.complete != complete;
}
