import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tupte_sen/core/ball_skin.dart';
import 'package:tupte_sen/photos/photo_service.dart';
import 'package:tupte_sen/photos/photo_skin.dart';

class _FakeImagePicker extends ImagePicker {
  XFile? singleResult;
  List<XFile> multiResult = const [];

  int pickImageCalls = 0;
  int pickMultiImageCalls = 0;
  double? lastMaxWidth;
  double? lastMaxHeight;
  int? lastImageQuality;
  int? lastLimit;
  bool? lastRequestFullMetadata;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    pickImageCalls++;
    lastMaxWidth = maxWidth;
    lastMaxHeight = maxHeight;
    lastImageQuality = imageQuality;
    lastRequestFullMetadata = requestFullMetadata;
    return singleResult;
  }

  @override
  Future<List<XFile>> pickMultiImage({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? limit,
    bool requestFullMetadata = true,
  }) async {
    pickMultiImageCalls++;
    lastMaxWidth = maxWidth;
    lastMaxHeight = maxHeight;
    lastImageQuality = imageQuality;
    lastLimit = limit;
    lastRequestFullMetadata = requestFullMetadata;
    return multiResult;
  }
}

void main() {
  late Directory tempDir;
  late _FakeImagePicker picker;
  late PhotoService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tempDir = await Directory.systemTemp.createTemp('tupte_photo_srv_');
    picker = _FakeImagePicker();
    service = PhotoService(
      picker: picker,
      documentsDirectoryProvider: () async => tempDir,
      preferencesProvider: SharedPreferences.getInstance,
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  XFile fakeXFile(String name, [List<int> bytes = const [1, 2, 3, 4]]) {
    return XFile.fromData(
      Uint8List.fromList(bytes),
      name: name,
      path: '/tmp/$name',
    );
  }

  test('varsayılan tercih kapalı ve kayıtlı fotoğraf boş', () async {
    expect(await service.isPhotoModeOn(), isFalse);
    expect(await service.savedPhotos(), isEmpty);
    expect(await service.activeSkin(), isA<ColorSkin>());
  });

  test('pickPhotos max=1 olduğunda pickImage kullanır ve 512px sınırlar', () async {
    picker.singleResult = fakeXFile('tek.png');

    final paths = await service.pickPhotos(max: 1);

    expect(picker.pickImageCalls, 1);
    expect(picker.pickMultiImageCalls, 0);
    expect(picker.lastMaxWidth, 512);
    expect(picker.lastMaxHeight, 512);
    expect(picker.lastImageQuality, 85);
    expect(picker.lastRequestFullMetadata, isFalse);
    expect(paths, hasLength(1));
    expect(File(paths.first).existsSync(), isTrue);
  });

  test('pickPhotos max>=2 olduğunda pickMultiImage kullanır ve .take(max) uygular', () async {
    picker.multiResult = [
      fakeXFile('a.jpg', [1, 2, 3]),
      fakeXFile('b.png', [4, 5, 6]),
      fakeXFile('c.webp', [7, 8, 9]),
      fakeXFile('d.jpg', [10, 11, 12]),
    ];

    final paths = await service.pickPhotos(max: 3);

    expect(picker.pickMultiImageCalls, 1);
    expect(picker.lastLimit, 3);
    expect(picker.lastMaxWidth, 512);
    expect(picker.lastMaxHeight, 512);
    expect(picker.lastRequestFullMetadata, isFalse);
    expect(paths, hasLength(3));
    expect(paths[0], endsWith('.jpg'));
    expect(paths[1], endsWith('.png'));
    expect(paths[2], endsWith('.webp'));
  });

  test('iptal edilince (boş liste) mevcut fotoğraflar korunur', () async {
    picker.multiResult = [fakeXFile('ilk.jpg'), fakeXFile('iki.jpg')];
    final first = await service.pickPhotos(max: 12);
    expect(first, hasLength(2));

    picker.multiResult = const [];
    final afterCancel = await service.pickPhotos(max: 12);
    expect(afterCancel, equals(first));
  });

  test('yeni seçim yapılınca eski dosyalar temizlenir', () async {
    picker.multiResult = [fakeXFile('a.jpg'), fakeXFile('b.jpg')];
    final first = await service.pickPhotos(max: 12);
    await Future<void>.delayed(const Duration(milliseconds: 5));

    picker.multiResult = [fakeXFile('yeni.png')];
    final second = await service.pickPhotos(max: 12);

    expect(second, hasLength(1));
    for (final oldPath in first) {
      expect(File(oldPath).existsSync(), isFalse);
    }
    expect(File(second.first).existsSync(), isTrue);
  });

  test('removePhoto yalnız photos klasöründeki dosyayı siler, clearAll tümünü temizler', () async {
    final outside = File('${tempDir.path}${Platform.pathSeparator}dis.txt');
    await outside.writeAsString('koru');

    picker.multiResult = [fakeXFile('a.jpg'), fakeXFile('b.jpg')];
    final paths = await service.pickPhotos(max: 12);

    await service.removePhoto(outside.path);
    expect(outside.existsSync(), isTrue);

    await service.removePhoto(paths.first);
    expect(await service.savedPhotos(), hasLength(1));

    await service.clearAll();
    expect(await service.savedPhotos(), isEmpty);
  });

  test('activeSkin anahtar açık ve foto varsa PhotoSkin, değilse ColorSkin döner', () async {
    await service.setPhotoMode(true);
    expect(await service.activeSkin(), isA<ColorSkin>());

    picker.multiResult = [fakeXFile('a.png'), fakeXFile('b.png')];
    await service.pickPhotos(max: 12);

    final skinOn = await service.activeSkin();
    expect(skinOn, isA<PhotoSkin>());
    expect((skinOn as PhotoSkin).photoPaths, hasLength(2));

    await service.setPhotoMode(false);
    expect(await service.activeSkin(), isA<ColorSkin>());
  });

  test('replaceWithCropped sırayı koruyarak eski fotoğrafın yerine PNG koyar', () async {
    picker.multiResult = [fakeXFile('a.png'), fakeXFile('b.png'), fakeXFile('c.png')];
    final before = await service.pickPhotos(max: 12);
    expect(before, hasLength(3));

    final newPath = await service.replaceWithCropped(before[1], [1, 2, 3]);
    final after = await service.savedPhotos();

    expect(after, hasLength(3));
    expect(after[0], before[0]);
    expect(after[1], newPath);
    expect(after[2], before[2]);
    expect(newPath, endsWith('.png'));
    expect(File(before[1]).existsSync(), isFalse);
    expect(File(newPath).readAsBytesSync(), [1, 2, 3]);

    // İkinci kırpma da aynı sırada kalır.
    final again = await service.replaceWithCropped(newPath, [4]);
    expect((await service.savedPhotos())[1], again);
  });

  test('addPhotos eskileri silmeden galeriye ekler ve maxPool ile sınırlar', () async {
    picker.multiResult = [fakeXFile('a.png'), fakeXFile('b.png')];
    await service.pickPhotos(max: 12);
    picker.multiResult = [fakeXFile('c.png'), fakeXFile('d.png'), fakeXFile('e.png')];
    final after = await service.addPhotos();
    expect(after, hasLength(5));
  });

  test('activeSkin galeriden en çok 12 fotoğraf seçer', () async {
    await service.setPhotoMode(true);
    picker.multiResult = [for (var i = 0; i < 20; i++) fakeXFile('f$i.png')];
    await service.pickPhotos(max: 20);
    final skin = await service.activeSkin();
    expect((skin as PhotoSkin).photoPaths, hasLength(12));
    expect((await service.savedPhotos()).toSet().containsAll(skin.photoPaths), isTrue);
  });
}
