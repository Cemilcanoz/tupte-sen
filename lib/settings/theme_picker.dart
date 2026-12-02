// Issue #12. Ayarlar'daki "Tema" yuvası: Açık / Koyu / Sistem.
// Seçim AppTheme.save ile kaydedilir; app.dart AppTheme.mode'u dinlediği için anında uygulanır.
import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class ThemePicker extends StatelessWidget {
  const ThemePicker({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppTheme.mode,
      builder: (context, mode, _) => ListTile(
        title: const Text('Tema'),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode), label: Text('Açık')),
              ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode), label: Text('Koyu')),
              ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto), label: Text('Sistem')),
            ],
            selected: {mode},
            onSelectionChanged: (s) => AppTheme.save(s.first),
          ),
        ),
      ),
    );
  }
}
