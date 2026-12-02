// Sahibi: AÇIK GÖREV (motor) — Issue #2. Tüpleri çizer, dokunmayla seç-bırak, geri al.
// SÖZLEŞME: kazanınca Navigator.pop(context, true) döner. lib/levels/ import ETME — ilerlemeyi LevelSelectScreen kaydeder.
import 'package:flutter/material.dart';
import '../core/ball_skin.dart';
import '../core/models.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key, required this.level, this.skin = const ColorSkin()});

  final Level level;
  final BallSkin skin;

  @override
  Widget build(BuildContext context) {
    // TODO(motor): tahta, seçim animasyonu, geri al, kazanma diyaloğu.
    return Scaffold(
      appBar: AppBar(title: Text('Seviye ${level.number}')),
      body: const Center(child: Text('Oyun tahtası burada olacak')),
    );
  }
}
