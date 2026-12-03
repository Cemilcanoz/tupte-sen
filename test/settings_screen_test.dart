// #40: Ayarlar yuvaları gerçek widget'larla dolu.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tupte_sen/core/app_theme.dart';
import 'package:tupte_sen/photos/settings_screen.dart';
import 'package:tupte_sen/settings/about_tile.dart';
import 'package:tupte_sen/settings/haptics_switch.dart';
import 'package:tupte_sen/settings/sound_switch.dart';
import 'package:tupte_sen/settings/theme_picker.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('tema, ses, titreşim ve hakkında yuvaları bağlı (${mode.name})', (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: mode,
        home: const SettingsScreen(),
      ));
      await tester.pumpAndSettle();

      expect(find.byType(ThemePicker), findsOneWidget);
      expect(find.byType(SoundSwitch), findsOneWidget);
      expect(find.byType(HapticsSwitch), findsOneWidget);
      expect(find.byType(AboutTile), findsOneWidget);
      expect(find.text('Kendi fotoğraflarınla oyna'), findsOneWidget);
      expect(find.text('yakında'), findsNothing);
    });
  }
}
