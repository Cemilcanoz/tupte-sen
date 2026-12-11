// Ortak sözleşme (arayüz + ColorSkin). PhotoSkin: Mehmet Ali, lib/photos/photo_skin.dart.
import 'package:flutter/material.dart';
import 'models.dart';

/// Topun görünümü. Oyun tahtası yalnız bu arayüzü bilir; renk mi foto mu umursamaz.
abstract class BallSkin {
  Widget buildBall(ColorId id, double size);
}

/// Topa üç boyut veren ortak ışık: sol üstte parlama lekesi + sağ altta hafif koyulaşma.
/// Hem ColorSkin hem PhotoSkin `foregroundDecoration` olarak kullanır (cam tüp tasarımı, 11 Aralık 2026).
const BoxDecoration ballGloss = BoxDecoration(
  shape: BoxShape.circle,
  gradient: RadialGradient(
    center: Alignment(-0.38, -0.45),
    radius: 0.9,
    colors: [Color(0xCCFFFFFF), Color(0x00FFFFFF), Color(0x00000000), Color(0x40000000)],
    stops: [0, 0.32, 0.7, 1],
  ),
);

class ColorSkin implements BallSkin {
  const ColorSkin();

  // Sıra (adlar GameScreen'de): kırmızı, mavi, yeşil, sarı, mor, turuncu, camgöbeği, pembe,
  // kahverengi, gri, açık yeşil, lacivert. Cam tüpte daha canlı ve uyumlu tonlar.
  static const palette = <Color>[
    Color(0xFFFF5A6E), Color(0xFF4D8DFF), Color(0xFF2FD08A), Color(0xFFFFC94A),
    Color(0xFFA66BFF), Color(0xFFFF8A3D), Color(0xFF22C7D6), Color(0xFFFF6FB5),
    Color(0xFFB07A52), Color(0xFF7C8BA1), Color(0xFF9BD44A), Color(0xFF5B5BE6),
  ];

  @override
  Widget buildBall(ColorId id, double size) {
    final base = palette[id % palette.length];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: base,
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.3, -0.35),
          radius: 0.95,
          colors: [
            Color.lerp(base, Colors.white, 0.45)!,
            base,
            Color.lerp(base, const Color(0xFF0A0F25), 0.5)!,
          ],
          stops: const [0, 0.5, 1],
        ),
      ),
      foregroundDecoration: ballGloss,
    );
  }
}
