// Ortak dosya. Tema: açık / koyu / sistem — kullanıcı Ayarlar'dan seçer (shared_preferences: theme_mode).
// Tasarım serbest: renkleri ve yazıyı değiştirmek için bu dosyayı PR'la. Tek şart: hem açıkta hem koyuda okunur olsun.
import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  /// Uygulama genelindeki tema seçimi. Ayarlar ekranı bunu değiştirir, app.dart dinler.
  static final mode = ValueNotifier<ThemeMode>(ThemeMode.system);

  // Başlangıç tonları — nötr ve sade. Değiştirmek serbest.
  static const _lightBg = Color(0xFFFFFFFF);
  static const _lightInk = Color(0xFF1B1B1F);
  static const _darkBg = Color(0xFF121214);
  static const _darkInk = Color(0xFFF2F2F5);
  static const _accent = Color(0xFF2F6FED);

  static ThemeData light() => _build(Brightness.light, _lightBg, _lightInk);
  static ThemeData dark() => _build(Brightness.dark, _darkBg, _darkInk);

  static ThemeData _build(Brightness b, Color bg, Color ink) {
    final scheme = ColorScheme.fromSeed(seedColor: _accent, brightness: b).copyWith(
      surface: bg,
      onSurface: ink,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      appBarTheme: AppBarTheme(backgroundColor: bg, foregroundColor: ink, elevation: 0),
    );
  }

  /// Tüp çizgisi ve boş tüp zemini (GameScreen kullanır).
  static Color tubeStroke(BuildContext c) => Theme.of(c).colorScheme.onSurface.withValues(alpha: 0.55);
  static Color tubeFill(BuildContext c) => Theme.of(c).colorScheme.onSurface.withValues(alpha: 0.04);
}
