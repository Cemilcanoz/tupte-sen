// Sahibi: Cemil (entegrasyon). Diğer modüller buraya yalnız PR ile ekleme yapar.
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
