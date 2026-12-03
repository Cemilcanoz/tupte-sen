// Sahibi: Mehmet Ali. Diğer görevler buraya KENDİ widget dosyalarını yazar; yerleştirme tek satır olur.
// Yuvalar (her biri ayrı Issue): tema seçici #12, titreşim #17, ses anahtarı #10, hakkında/lisanslar.
import 'package:flutter/material.dart';
import '../settings/about_tile.dart';
import '../settings/haptics_switch.dart';
import '../settings/sound_switch.dart';
import '../settings/theme_picker.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        children: const [
          // Mehmet Ali: "Kendi fotoğraflarınla oyna" anahtarı + foto seç/sil
          _Slot('Foto modu'),
          // #12
          ThemePicker(),
          // #10
          SoundSwitch(),
          // #17
          HapticsSwitch(),
          // #33: gizlilik özeti + hakkında/lisanslar
          AboutTile(),
        ],
      ),
    );
  }
}

/// Geçici yer tutucu; ilgili görev kendi widget'ıyla değiştirir.
class _Slot extends StatelessWidget {
  const _Slot(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => ListTile(title: Text(title), subtitle: const Text('yakında'));
}
