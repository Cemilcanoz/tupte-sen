// Issue #12. Ayarlar'daki "Tema" yuvası: Açık / Koyu / Sistem.
// Seçim AppTheme.save ile kaydedilir; app.dart AppTheme.mode'u dinlediği için anında uygulanır.
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../l10n/l10n.dart';

class ThemePicker extends StatelessWidget {
  const ThemePicker({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppTheme.mode,
      builder: (context, mode, _) => ListTile(
        title: Text(l10n.themeTitle),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ThemeMode.light,
                icon: const Icon(Icons.light_mode),
                label: Text(l10n.themeLight),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: const Icon(Icons.dark_mode),
                label: Text(l10n.themeDark),
              ),
              ButtonSegment(
                value: ThemeMode.system,
                icon: const Icon(Icons.brightness_auto),
                label: Text(l10n.themeSystem),
              ),
            ],
            selected: {mode},
            onSelectionChanged: (s) => AppTheme.save(s.first),
          ),
        ),
      ),
    );
  }
}
