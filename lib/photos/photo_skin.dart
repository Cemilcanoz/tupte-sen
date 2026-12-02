// Sahibi: Mehmet Ali. ColorId → foto eşlemesi; foto yetmezse ColorSkin'e düşer.
import 'package:flutter/material.dart';
import '../core/ball_skin.dart';
import '../core/models.dart';

class PhotoSkin implements BallSkin {
  PhotoSkin(this.photoPaths);

  final List<String> photoPaths;
  final _fallback = const ColorSkin();

  @override
  Widget buildBall(ColorId id, double size) {
    // TODO(Mehmet Ali): ClipOval(Image.file(...)) + ince renkli çerçeve (renk körleri için ipucu).
    return _fallback.buildBall(id, size);
  }
}
