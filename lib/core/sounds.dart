// Ortak sözleşme. Uygulama: Issue "Ses entegrasyonu" sahibi. Sesler: assets/sounds/README.md
// Ayarlardaki ses aç/kapa (shared_preferences: sound_on, varsayılan true) burada okunur.
enum GameSound { secim, birak, hata, geriAl, tupTamam, kazan }

class Sounds {
  Sounds._();
  static final instance = Sounds._();

  /// Ses kapalıysa hiçbir şey yapmaz. GameScreen yalnız bunu çağırır.
  Future<void> play(GameSound s) async {
    // TODO(ses): audioplayers AudioPool ile önceden yükle; dosya adı: secim, birak, hata, geri_al, tup_tamam, kazan (.ogg)
  }

  Future<bool> isOn() async => true; // TODO(ses)
  Future<void> setOn(bool on) async {} // TODO(ses)
}
