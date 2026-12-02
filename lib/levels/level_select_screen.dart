// Sahibi: Samet. Ana ekran: seviye ızgarası, kilitli/açık durumları, ayarlar düğmesi.
import 'package:flutter/material.dart';

class LevelSelectScreen extends StatelessWidget {
  const LevelSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO(Samet): seviye ızgarası → GameScreen(level: LevelGenerator().generate(n), skin: ...)
    return const Scaffold(body: Center(child: Text('Tüpte Sen')));
  }
}
