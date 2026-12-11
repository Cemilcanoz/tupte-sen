// Sahibi: Mehmet Ali. ColorId → foto eşlemesi; foto yetmezse ColorSkin'e düşer.
import 'dart:io';

import 'package:flutter/material.dart';

import '../core/ball_skin.dart';
import '../core/models.dart';

class PhotoSkin implements BallSkin {
  PhotoSkin(this.photoPaths);

  final List<String> photoPaths;
  final _fallback = const ColorSkin();

  @override
  Widget buildBall(ColorId id, double size) {
    if (id < 0 || id >= photoPaths.length) {
      return _fallback.buildBall(id, size);
    }

    final ringColor = ColorSkin.palette[id % ColorSkin.palette.length];
    final borderWidth = (size * 0.08).clamp(2.0, 4.0);
    final innerSize = (size - borderWidth * 2).clamp(1.0, size);

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(borderWidth),
      decoration: BoxDecoration(
        color: ringColor,
        shape: BoxShape.circle,
      ),
      // Cam bilye ışığı fotoğrafın üstünde de olsun (ball_skin.dart › ballGloss).
      foregroundDecoration: ballGloss,
      child: ClipOval(
        child: Image.file(
          File(photoPaths[id]),
          width: innerSize,
          height: innerSize,
          fit: BoxFit.cover,
          cacheWidth: 160,
          cacheHeight: 160,
          filterQuality: FilterQuality.medium,
          errorBuilder: (_, __, ___) => _fallback.buildBall(id, innerSize),
        ),
      ),
    );
  }
}
