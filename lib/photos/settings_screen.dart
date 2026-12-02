// Sahibi: Mehmet Ali. Diğer görevler buraya KENDİ widget dosyalarını yazar; yerleştirme tek satır olur.
// Yuvalar (her biri ayrı Issue): tema seçici #12, titreşim #17, ses anahtarı #10, hakkında/lisanslar.
import 'package:flutter/material.dart';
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
          // #10 → SoundSwitch()
          _Slot('Ses'),
          // #17 → HapticsSwitch()
          _Slot('Titreşim'),
          // Gizlilik metni (AlertDialog) + hakkında/lisanslar
          _Slot('Gizlilik ve hakkında'),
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
