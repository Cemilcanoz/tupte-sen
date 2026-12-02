// Sahibi: Mehmet Ali.
// KURAL: Fotoğraflar yalnız image_picker (Android Photo Picker) ile seçilir, uygulama klasörüne
// kopyalanır, HİÇBİR YERE gönderilmez. READ_MEDIA_IMAGES / READ_EXTERNAL_STORAGE izni EKLENMEZ.
class PhotoService {
  /// En fazla [max] foto seçtirir, kare kırpıp uygulama klasörüne kaydeder, yerel yolları döner.
  Future<List<String>> pickPhotos({int max = 12}) async => throw UnimplementedError('Mehmet Ali');

  Future<List<String>> savedPhotos() async => throw UnimplementedError('Mehmet Ali');

  Future<void> clearAll() async => throw UnimplementedError('Mehmet Ali');
}
