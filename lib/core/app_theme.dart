// Ortak dosya. Tema: açık / koyu / sistem — kullanıcı Ayarlar'dan seçer.
// Tasarım serbest: renkleri ve yazıyı değiştirmek için bu dosyayı PR'la. Tek şart: hem açıkta hem koyuda okunur olsun.
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppTheme {
  AppTheme._();

  static const _prefKey = 'theme_mode'; // değerler: 'system' | 'light' | 'dark'

  /// Uygulama genelindeki tema seçimi. Ayarlar ekranı [save] ile değiştirir, app.dart dinler.
  static final mode = ValueNotifier<ThemeMode>(ThemeMode.system);

  /// main.dart'ta runApp'ten önce çağrılır.
  static Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    mode.value = switch (p.getString(_prefKey)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static Future<void> save(ThemeMode m) async {
    mode.value = m;
    final p = await SharedPreferences.getInstance();
    await p.setString(_prefKey, m.name); // ThemeMode.name: system/light/dark
  }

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
