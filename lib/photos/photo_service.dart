// Sahibi: Mehmet Ali.
// KURAL: Fotoğraflar yalnız image_picker (Android Photo Picker) ile seçilir, seçerken 512 px'e küçültülür,
// uygulama klasörüne kopyalanır, HİÇBİR YERE gönderilmez. READ_MEDIA_IMAGES / READ_EXTERNAL_STORAGE izni EKLENMEZ.
import '../core/ball_skin.dart';

// image_picker notları: parametre adı `limit`; Android Photo Picker limit < 2 ile hata verir (max == 1 ise pickImage kullan).
// Eski Android'de sınır zorlanmayabilir → sonucu .take(max) ile kes.

class PhotoService {
  /// En fazla [max] foto seçtirir (pickMultiImage maxWidth/maxHeight 512), uygulama klasörüne kaydeder, yolları döner.
  Future<List<String>> pickPhotos({int max = 12}) async => throw UnimplementedError('Mehmet Ali');

  Future<List<String>> savedPhotos() async => throw UnimplementedError('Mehmet Ali');

  Future<void> clearAll() async => throw UnimplementedError('Mehmet Ali');

  /// "Kendi fotoğraflarınla oyna" anahtarı (shared_preferences: photo_mode).
  Future<bool> isPhotoModeOn() async => throw UnimplementedError('Mehmet Ali');
  Future<void> setPhotoMode(bool on) async => throw UnimplementedError('Mehmet Ali');

  /// SÖZLEŞME (Samet bunu çağırır): anahtar açık VE foto varsa PhotoSkin, değilse ColorSkin.
  /// Uygulanana kadar güvenli varsayılan döner — Samet'in ekranı bu yüzden çökmez.
  Future<BallSkin> activeSkin() async => const ColorSkin(); // TODO(Mehmet Ali): foto modu
}
