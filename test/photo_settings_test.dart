import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tupte_sen/core/app_theme.dart';
import 'package:tupte_sen/photos/photo_service.dart';
import 'package:tupte_sen/photos/settings_screen.dart';

const _tinyPngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC';

class _FakePhotoService extends PhotoService {
  _FakePhotoService(this._samplePaths);

  final List<String> _samplePaths;
  List<String> _saved = [];
  bool _modeOn = false;

  @override
  Future<List<String>> pickPhotos({int max = 12}) async {
    _saved = _samplePaths.take(max).toList();
    return List<String>.from(_saved);
  }

  @override
  Future<List<String>> addPhotos() async {
    for (final p in _samplePaths) {
      if (!_saved.contains(p)) _saved.add(p);
    }
    return List<String>.from(_saved);
  }

  @override
  Future<List<String>> savedPhotos() async => List<String>.from(_saved);

  @override
  Future<void> removePhoto(String filePath) async {
    _saved.remove(filePath);
  }

  @override
  Future<void> clearAll() async {
    _saved.clear();
  }

  @override
  Future<bool> isPhotoModeOn() async => _modeOn;

  @override
  Future<void> setPhotoMode(bool on) async {
    _modeOn = on;
  }
}

void main() {
  late Directory tempDir;
  late List<String> samplePaths;
  late _FakePhotoService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    tempDir = Directory.systemTemp.createTempSync('tupte_photo_ui_');
    final bytes = base64Decode(_tinyPngBase64);
    samplePaths = [
      '${tempDir.path}${Platform.pathSeparator}kedi.png',
      '${tempDir.path}${Platform.pathSeparator}kahve.png',
    ];
    for (final p in samplePaths) {
      File(p).writeAsBytesSync(bytes, flush: true);
    }
    service = _FakePhotoService(samplePaths);
  });

  tearDown(() {
    PaintingBinding.instance.imageCache.clear();
    if (tempDir.existsSync()) {
      try {
        tempDir.deleteSync(recursive: true);
      } catch (_) {}
    }
  });

  Widget buildScreen({ThemeMode mode = ThemeMode.light, double textScale = 1.0}) {
    return MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
      home: SettingsScreen(photoService: service),
    );
  }

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('foto modu seçimi, silme ve tümünü temizleme çalışır (${mode.name})',
        (tester) async {
      await tester.pumpWidget(buildScreen(mode: mode, textScale: 1.3));
      await tester.pumpAndSettle();

      expect(find.text('Kendi fotoğraflarınla oyna'), findsOneWidget);
      expect(find.text('Fotoğraf seç'), findsOneWidget);
      expect(find.text('Tümünü sil'), findsNothing);

      // Fotoğraf seçince otomatik aktif olur ve küçük resimler görünür.
      await tester.tap(find.text('Fotoğraf seç'));
      await tester.pumpAndSettle();

      // Yeni seçimde her fotoğraf için yuvarlak top şablonu ekranı açılır.
      expect(find.text('Topu yerleştir (1/2)'), findsOneWidget);
      await tester.tap(find.text('Ortadan kırp'));
      await tester.pumpAndSettle();
      expect(find.text('Topu yerleştir (2/2)'), findsOneWidget);
      await tester.tap(find.text('Ortadan kırp'));
      await tester.pumpAndSettle();

      expect(find.text('2 fotoğraf seçili'), findsOneWidget);
      expect(find.text('Fotoğraf ekle'), findsOneWidget);
      expect(find.text('Tümünü sil'), findsOneWidget);
      expect(await service.isPhotoModeOn(), isTrue);

      // Tek foto silme
      await tester.tap(find.byTooltip('1. fotoğrafı sil'));
      await tester.pumpAndSettle();
      expect(find.text('1 fotoğraf seçili'), findsOneWidget);

      // Tümünü sil onayı
      await tester.tap(find.text('Tümünü sil'));
      await tester.pumpAndSettle();
      expect(find.text('Tüm fotoğraflar silinsin mi?'), findsOneWidget);

      await tester.tap(find.text('Sil'));
      await tester.pumpAndSettle();

      expect(await service.savedPhotos(), isEmpty);
      expect(await service.isPhotoModeOn(), isFalse);
      expect(find.text('Fotoğraf seç'), findsOneWidget);
    });
  }

  testWidgets('fotoğraf gizliliği diyaloğu ve bağlantı kopyalama çalışır',
      (tester) async {
    String? copiedText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copiedText = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Fotoğraflar yalnızca cihazında saklanır'));
    await tester.pumpAndSettle();

    expect(find.text('Fotoğraf gizliliği'), findsOneWidget);
    expect(find.text(PhotoService.privacyPolicyUrl), findsOneWidget);

    await tester.tap(find.text('Bağlantıyı kopyala'));
    await tester.pumpAndSettle();

    expect(copiedText, PhotoService.privacyPolicyUrl);
    expect(find.text('Gizlilik bağlantısı panoya kopyalandı.'), findsOneWidget);
  });
}
