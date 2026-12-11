// Sahibi: Mehmet Ali. Diğer görevler buraya KENDİ widget dosyalarını yazar; yerleştirme tek satır olur.
// Yuvalar (her biri ayrı Issue): tema seçici #12, titreşim #17, ses anahtarı #10, hakkında/lisanslar #33.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/ball_skin.dart';
import '../settings/about_tile.dart';
import '../settings/haptics_switch.dart';
import '../settings/sound_switch.dart';
import '../settings/theme_picker.dart';
import 'photo_crop_screen.dart';
import 'photo_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, this.photoService});

  final PhotoService? photoService;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            _PhotoModeSection(photoService: photoService ?? PhotoService()),
            const Divider(height: 24),
            // #12
            const ThemePicker(),
            // #10
            const SoundSwitch(),
            // #17
            const HapticsSwitch(),
            // #33: gizlilik özeti + hakkında/lisanslar
            const AboutTile(),
          ],
        ),
      ),
    );
  }
}

class _PhotoModeSection extends StatefulWidget {
  const _PhotoModeSection({required this.photoService});

  final PhotoService photoService;

  @override
  State<_PhotoModeSection> createState() => _PhotoModeSectionState();
}

class _PhotoModeSectionState extends State<_PhotoModeSection> {
  bool _photoModeOn = false;
  List<String> _photos = const [];
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final on = await widget.photoService.isPhotoModeOn();
      final photos = await widget.photoService.savedPhotos();
      if (!mounted) return;
      setState(() {
        _photoModeOn = on;
        _photos = photos;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _togglePhotoMode(bool value) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _photoModeOn = value;
    });
    try {
      await widget.photoService.setPhotoMode(value);
    } catch (_) {
      if (!mounted) return;
      setState(() => _photoModeOn = !value);
      _showSnack('Fotoğraf modu ayarı kaydedilemedi.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickPhotos() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final before = _photos;
      if (before.length >= PhotoService.maxPool) {
        _showSnack('Galeri dolu (${PhotoService.maxPool}). Yer açmak için birkaçını sil.');
        return;
      }
      // Galeriye ekler; eskiler kalır. Yalnız yeni eklenenlerden yuvarlak top şablonu çıkart.
      var updated = await widget.photoService.addPhotos();
      final added = updated.where((p) => !before.contains(p)).toList();
      if (added.isNotEmpty && mounted) {
        updated = await _openCrop(added);
      }
      var modeOn = _photoModeOn;
      if (updated.isNotEmpty && !modeOn) {
        await widget.photoService.setPhotoMode(true);
        modeOn = true;
      }
      if (!mounted) return;
      setState(() {
        _photos = updated;
        _photoModeOn = modeOn;
      });
    } catch (_) {
      if (!mounted) return;
      _showSnack('Fotoğraflar seçilemedi.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Kırpma ekranını açar; geri tuşuyla çıkılsa da güncel listeyi döner.
  Future<List<String>> _openCrop(List<String> paths) async {
    final result = await Navigator.of(context).push<List<String>>(
      MaterialPageRoute(
        builder: (_) => PhotoCropScreen(
          paths: paths,
          photoService: widget.photoService,
        ),
      ),
    );
    return result ?? await widget.photoService.savedPhotos();
  }

  /// Seçili bir fotoğrafın top içindeki yerini yeniden ayarla.
  Future<void> _recrop(String path) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final updated = await _openCrop([path]);
      if (mounted) setState(() => _photos = updated);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _removePhoto(String path) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.photoService.removePhoto(path);
      final updated = await widget.photoService.savedPhotos();
      var modeOn = _photoModeOn;
      if (updated.isEmpty && modeOn) {
        await widget.photoService.setPhotoMode(false);
        modeOn = false;
      }
      if (!mounted) return;
      setState(() {
        _photos = updated;
        _photoModeOn = modeOn;
      });
    } catch (_) {
      if (!mounted) return;
      _showSnack('Fotoğraf silinemedi.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmClearAll() async {
    if (_busy || _photos.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tüm fotoğraflar silinsin mi?'),
        content: const Text(
          'Uygulama içindeki fotoğraf kopyaları kaldırılır; galerindeki özgün fotoğraflara dokunulmaz.',
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await widget.photoService.clearAll();
      await widget.photoService.setPhotoMode(false);
      if (!mounted) return;
      setState(() {
        _photos = const [];
        _photoModeOn = false;
      });
    } catch (_) {
      if (!mounted) return;
      _showSnack('Fotoğraflar silinemedi.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showPrivacyDialog() async {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final messenger = ScaffoldMessenger.maybeOf(context);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Row(
          children: [
            Icon(Icons.lock_outline, color: scheme.primary),
            const SizedBox(width: 10),
            const Expanded(child: Text('Fotoğraf gizliliği')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Seçtiğin fotoğraflar 512 px boyutuna küçültülerek yalnızca bu cihazdaki uygulama klasöründe saklanır.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '• Depolama veya kamera izni istenmez (sistem seçicisi kullanılır).\n'
              '• İnternete yüklenmez, paylaşılmaz, reklam veya analiz yoktur.\n'
              '• İstediğin an "Tümünü sil" ile temizleyebilirsin.',
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              PhotoService.privacyPolicyUrl,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.primary,
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: const Text('Bağlantıyı kopyala'),
            onPressed: () async {
              await Clipboard.setData(
                const ClipboardData(text: PhotoService.privacyPolicyUrl),
              );
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              messenger
                ?..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    content: Text('Gizlilik bağlantısı panoya kopyalandı.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
            },
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          title: const Text('Kendi fotoğraflarınla oyna'),
          subtitle: Text(
            _photos.isEmpty
                ? 'Topların yerine kendi fotoğraflarını kullan'
                : '${_photos.length} fotoğraf seçili',
          ),
          value: _photoModeOn,
          onChanged: _loading || _busy ? null : _togglePhotoMode,
        ),
        if (_photoModeOn && _photos.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              'Fotoğraf seçtiğinde foto modu aktif olur.',
              style: textTheme.bodySmall?.copyWith(color: scheme.primary),
            ),
          ),
        if (_photos.isNotEmpty)
          SizedBox(
            height: 76,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              scrollDirection: Axis.horizontal,
              itemCount: _photos.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final path = _photos[index];
                final ringColor =
                    ColorSkin.palette[index % ColorSkin.palette.length];
                return SizedBox(
                  width: 68,
                  height: 68,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Semantics(
                        button: true,
                        label: '${index + 1}. fotoğrafın yerini ayarla',
                        child: GestureDetector(
                        onTap: _busy ? null : () => _recrop(path),
                        child: Container(
                        width: 56,
                        height: 56,
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          color: ringColor,
                          shape: BoxShape.circle,
                        ),
                        child: ClipOval(
                          child: Image.file(
                            File(path),
                            width: 51,
                            height: 51,
                            fit: BoxFit.cover,
                            cacheWidth: 160,
                            cacheHeight: 160,
                            errorBuilder: (_, __, ___) => const ColorSkin()
                                .buildBall(index, 51),
                          ),
                        ),
                      ),
                        ),
                      ),
                      Positioned(
                        top: -6,
                        right: -6,
                        child: IconButton(
                          tooltip: '${index + 1}. fotoğrafı sil',
                          iconSize: 18,
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          style: IconButton.styleFrom(
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: _busy ? null : () => _removePhoto(path),
                          icon: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: scheme.outlineVariant,
                              ),
                            ),
                            child: Icon(
                              Icons.close,
                              size: 14,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        if (_photos.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Text(
              _photos.length < 12
                  ? 'Her seviye bu galeriden karışık fotoğraflarla gelir. ${12 - _photos.length} fotoğraf daha eklersen hiçbir top düz renk kalmaz. Fotoğrafa dokunup yerini ayarlayabilirsin.'
                  : 'Her seviye bu galeriden karışık fotoğraflarla gelir (en çok ${PhotoService.maxPool}). Fotoğrafa dokunup yerini ayarlayabilirsin.',
              style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: _busy ? null : _pickPhotos,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(
                  _photos.isEmpty ? 'Fotoğraf seç' : 'Fotoğraf ekle',
                ),
              ),
              if (_photos.isNotEmpty)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: _busy ? null : _confirmClearAll,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Tümünü sil'),
                ),
            ],
          ),
        ),
        ListTile(
          minTileHeight: 48,
          leading: const Icon(Icons.lock_outline),
          title: const Text('Fotoğraflar yalnızca cihazında saklanır'),
          subtitle: const Text('İnternete gönderilmez • Gizlilik özeti'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _showPrivacyDialog,
        ),
      ],
    );
  }
}
