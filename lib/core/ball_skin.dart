// Ortak sözleşme (arayüz + ColorSkin). PhotoSkin: Mehmet Ali, lib/photos/photo_skin.dart.
import 'package:flutter/material.dart';
import 'models.dart';

/// Topun görünümü. Oyun tahtası yalnız bu arayüzü bilir; renk mi foto mu umursamaz.
abstract class BallSkin {
  Widget buildBall(ColorId id, double size);
}

class ColorSkin implements BallSkin {
  const ColorSkin();

  static const palette = <Color>[
    Color(0xFFE53935), Color(0xFF1E88E5), Color(0xFF43A047), Color(0xFFFDD835),
    Color(0xFF8E24AA), Color(0xFFFB8C00), Color(0xFF00ACC1), Color(0xFFD81B60),
    Color(0xFF6D4C41), Color(0xFF546E7A), Color(0xFF7CB342), Color(0xFF3949AB),
  ];

  @override
  Widget buildBall(ColorId id, double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: palette[id % palette.length], shape: BoxShape.circle),
      );
}
