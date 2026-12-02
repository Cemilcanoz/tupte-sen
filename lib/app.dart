// Ortak dosya. Herkes PR ile ekleme yapabilir; birleştirmeyi orkestratör (Cemil) yapar.
import 'package:flutter/material.dart';
import 'levels/level_select_screen.dart';

class TupteSenApp extends StatelessWidget {
  const TupteSenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tüpte Sen',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF6C4CF1), useMaterial3: true),
      home: const LevelSelectScreen(),
    );
  }
}
