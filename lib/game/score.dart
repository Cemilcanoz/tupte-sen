// Issue #15: Hamle ve renk sayısına göre hedef hamle (par) ve 1–3 yıldız hesabı.
// Saf Dart modülüdür; Flutter bağımlılığı yoktur.
//
// Not (kalıcı kayıt): Yıldızların saklanması bu PR kapsamında değildir.
// Seviyeler modülü (PR #46) birleştiğinde `LevelProgress` sınıfına
// `bestStars(n)` ve `saveStars(n, stars)` eklenecektir (`SharedPreferences`
// anahtarı: `stars_<n>`, yalnız önceki skordan daha yüksek yıldız yazılır).
// `GameScreen` entegrasyonu (`GameEngine.history.length`) Issue #40'ta bağlanır.

/// Verilen [colorCount] için 3 yıldız hedef hamle sayısını (par) döner.
///
/// 4 toplu tüplerde taban topu yerinde kalsa bile üstteki ~3 topun taşınması
/// ve 2 boş tüp üzerinden ara aktarmalar yapılması gerekir. Renk başına
/// ortalama 4 hamle, son rengin ek ara hamle gerektirmemesi nedeniyle `- 1`
/// alınır: `colorCount * 4 - 1`.
///
/// [colorCount] en az 1 olmalıdır; aksi halde [ArgumentError] fırlatır.
int parFor(int colorCount) {
  if (colorCount <= 0) {
    throw ArgumentError.value(
      colorCount,
      'colorCount',
      'Renk sayısı en az 1 olmalı.',
    );
  }
  return colorCount * 4 - 1;
}

/// Kazanılmış bir seviyede [moves] hamle ve [colorCount] renk için 1–3 yıldız döner.
///
/// - `moves <= par` → 3 yıldız
/// - `moves <= (par * 1.5).ceil()` → 2 yıldız
/// - Daha fazla hamle → 1 yıldız
///
/// Kazanılmış seviyede en az 1 hamle yapılmış olmalıdır; `moves <= 0` veya
/// `colorCount <= 0` durumunda [ArgumentError] fırlatır.
int starsFor(int moves, int colorCount) {
  if (moves <= 0) {
    throw ArgumentError.value(
      moves,
      'moves',
      'Kazanılmış seviyede hamle sayısı en az 1 olmalı.',
    );
  }
  final par = parFor(colorCount);
  if (moves <= par) return 3;
  final twoStarLimit = (par * 1.5).ceil();
  if (moves <= twoStarLimit) return 2;
  return 1;
}
