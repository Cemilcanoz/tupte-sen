// Ortak sözleşme. Uygulama: Issue #10 sahibi. Sesler: assets/sounds/README.md
// Ayarlardaki ses aç/kapa (shared_preferences: sound_on, varsayılan true) burada okunur.
enum GameSound {
  secim('secim'),
  birak('birak'),
  hata('hata'),
  geriAl('geri_al'),
  tupTamam('tup_tamam'),
  kazan('kazan');

  const GameSound(this.file);
  final String file;

  /// audioplayers AssetSource/AudioPool yola kendisi 'assets/' ekler → 'sounds/x.ogg' ver, 'assets/sounds/...' DEĞİL.
  String get assetPath => 'sounds/$file.ogg';
}

class Sounds {
  Sounds._();
  static final instance = Sounds._();

  /// Ses kapalıysa hiçbir şey yapmaz. GameScreen yalnız bunu çağırır.
  Future<void> play(GameSound s) async {
    // TODO(#10): audioplayers AudioPool ile s.assetPath'i önceden yükle ve çal.
  }

  Future<bool> isOn() async => true; // TODO(#10)
  Future<void> setOn(bool on) async {} // TODO(#10)
}
