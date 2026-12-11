// Sahibi: Mehmet Ali.
// KURAL: Fotoğraflar yalnız image_picker (Android Photo Picker) ile seçilir, seçerken 512 px'e küçültülür,
// uygulama klasörüne kopyalanır, HİÇBİR YERE gönderilmez. READ_MEDIA_IMAGES / READ_EXTERNAL_STORAGE izni EKLENMEZ.
import 'dart:io';
import 'dart:math';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/ball_skin.dart';
import 'photo_skin.dart';

// image_picker notları: parametre adı `limit`; Android Photo Picker limit < 2 ile hata verir (max == 1 ise pickImage kullan).
// Eski Android'de sınır zorlanmayabilir → sonucu .take(max) ile kes.

class PhotoService {
  PhotoService({
    ImagePicker? picker,
    Future<Directory> Function()? documentsDirectoryProvider,
    Future<SharedPreferences> Function()? preferencesProvider,
  })  : _picker = picker,
        _documentsDirectoryProvider =
            documentsDirectoryProvider ?? getApplicationDocumentsDirectory,
        _preferencesProvider =
            preferencesProvider ?? SharedPreferences.getInstance;

  static const String prefKey = 'photo_mode';
  static const String privacyPolicyUrl =
      'https://cemilcanoz.github.io/tupte-sen/';
  static const String _photosFolder = 'photos';

  /// Galeri sınırı: kullanıcı ekledikçe birikir, her seviye buradan rastgele 12'ye kadar seçer.
  static const int maxPool = 40;

  ImagePicker? _picker;
  final Random _random = Random();
  final Future<Directory> Function() _documentsDirectoryProvider;
  final Future<SharedPreferences> Function() _preferencesProvider;

  ImagePicker get _imagePicker => _picker ??= ImagePicker();

  Future<Directory> _photosDir() async {
    final docs = await _documentsDirectoryProvider();
    return Directory('${docs.path}${Platform.pathSeparator}$_photosFolder');
  }

  /// En fazla [max] foto seçtirir (pickMultiImage maxWidth/maxHeight 512), uygulama klasörüne kaydeder, yolları döner.
  /// Eski fotoğrafların YERİNE geçer.
  Future<List<String>> pickPhotos({int max = 12}) => _pick(max: max, append: false);

  /// Galeriye fotoğraf EKLER (eskiler kalır), toplam [maxPool]'u aşmaz. Güncel listeyi döner.
  Future<List<String>> addPhotos() async {
    final current = await savedPhotos();
    return _pick(max: maxPool - current.length, append: true);
  }

  Future<List<String>> _pick({required int max, required bool append}) async {
    if (max <= 0) return savedPhotos();

    final List<XFile> picked;
    if (max == 1) {
      final single = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      picked = single == null ? const <XFile>[] : <XFile>[single];
    } else {
      picked = await _imagePicker.pickMultiImage(
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
        limit: max,
        requestFullMetadata: false,
      );
    }

    final bounded = picked.take(max).toList();
    if (bounded.isEmpty) return savedPhotos();

    final dir = await _photosDir();
    await dir.create(recursive: true);

    final oldFiles = await _listPhotoFiles(dir);
    final stamp = DateTime.now().millisecondsSinceEpoch;
    var writtenCount = 0;

    for (var i = 0; i < bounded.length; i++) {
      final source = bounded[i];
      final bytes = await source.readAsBytes();
      if (bytes.isEmpty) continue;

      final ext = _safeExtension(source.path);
      // Eklemede sıra numarası mevcutların arkasından devam eder (aynı milisaniyede çakışmasın).
      final idx = ((append ? oldFiles.length : 0) + writtenCount)
          .toString()
          .padLeft(2, '0');
      final dest = File(
        '${dir.path}${Platform.pathSeparator}p_${stamp}_$idx$ext',
      );
      await dest.writeAsBytes(bytes, flush: true);
      writtenCount++;
    }

    if (writtenCount > 0 && !append) {
      for (final old in oldFiles) {
        try {
          if (await old.exists()) await old.delete();
        } catch (_) {
          // Eski dosya silinemezse yeni dosyalar yine de geçerli kalır.
        }
      }
    }

    return savedPhotos();
  }

  Future<List<String>> savedPhotos() async {
    final dir = await _photosDir();
    final files = await _listPhotoFiles(dir);
    return files.map((f) => f.path).toList();
  }

  /// Kırpılmış (yuvarlak şablon için kare) PNG'yi eski fotoğrafın yerine koyar, yeni yolu döner.
  /// Dosya adı sırası korunur (p_<zaman>_<sıra>_c<ms>.png) ki top renk eşlemesi değişmesin;
  /// yeni ad, görüntü önbelleğinin eski fotoğrafı göstermesini de önler.
  Future<String> replaceWithCropped(String filePath, List<int> pngBytes) async {
    final dir = await _photosDir();
    final old = File(filePath);
    if (old.parent.absolute.path != dir.absolute.path) return filePath;
    final name = _fileName(filePath);
    final dot = name.lastIndexOf('.');
    var stem = dot > 0 ? name.substring(0, dot) : name;
    final c = stem.indexOf('_c');
    if (c > 0) stem = stem.substring(0, c);
    var stamp = DateTime.now().millisecondsSinceEpoch;
    var dest = File('${dir.path}${Platform.pathSeparator}${stem}_c$stamp.png');
    while (await dest.exists()) {
      stamp++;
      dest = File('${dir.path}${Platform.pathSeparator}${stem}_c$stamp.png');
    }
    await dest.writeAsBytes(pngBytes, flush: true);
    try {
      if (await old.exists()) await old.delete();
    } catch (_) {
      // Eski dosya silinemezse ikisi de listede kalır; bir sonraki seçimde temizlenir.
    }
    return dest.path;
  }

  Future<void> removePhoto(String filePath) async {
    final dir = await _photosDir();
    final target = File(filePath);
    if (target.parent.absolute.path != dir.absolute.path) return;
    if (await target.exists()) {
      await target.delete();
    }
  }

  Future<void> clearAll() async {
    final dir = await _photosDir();
    final files = await _listPhotoFiles(dir);
    for (final f in files) {
      if (await f.exists()) {
        await f.delete();
      }
    }
  }

  /// "Kendi fotoğraflarınla oyna" anahtarı (shared_preferences: photo_mode).
  Future<bool> isPhotoModeOn() async {
    final prefs = await _preferencesProvider();
    return prefs.getBool(prefKey) ?? false;
  }

  Future<void> setPhotoMode(bool on) async {
    final prefs = await _preferencesProvider();
    await prefs.setBool(prefKey, on);
  }

  /// SÖZLEŞME (Samet bunu çağırır): anahtar açık VE foto varsa PhotoSkin, değilse ColorSkin.
  Future<BallSkin> activeSkin() async {
    try {
      final on = await isPhotoModeOn();
      if (!on) return const ColorSkin();
      final paths = await savedPhotos();
      if (paths.isEmpty) return const ColorSkin();
      // Her seviye galeriden karışık fotoğraflarla gelsin (en çok 12 renk var).
      paths.shuffle(_random);
      return PhotoSkin(paths.take(12).toList());
    } catch (_) {
      return const ColorSkin();
    }
  }

  Future<List<File>> _listPhotoFiles(Directory dir) async {
    if (!await dir.exists()) return const <File>[];
    final entries = await dir.list(followLinks: false).toList();
    final files = <File>[];
    for (final entry in entries) {
      if (entry is File && await entry.length() > 0) {
        files.add(entry);
      }
    }
    files.sort((a, b) => _fileName(a.path).compareTo(_fileName(b.path)));
    return files;
  }

  String _fileName(String filePath) {
    final normalized = filePath.replaceAll('\\', '/');
    final idx = normalized.lastIndexOf('/');
    return idx == -1 ? normalized : normalized.substring(idx + 1);
  }

  String _safeExtension(String filePath) {
    final name = _fileName(filePath);
    final dot = name.lastIndexOf('.');
    if (dot <= 0 || dot == name.length - 1) return '.jpg';
    final ext = name.substring(dot).toLowerCase();
    const allowed = <String>{'.jpg', '.jpeg', '.png', '.webp', '.heic'};
    return allowed.contains(ext) ? ext : '.jpg';
  }
}
