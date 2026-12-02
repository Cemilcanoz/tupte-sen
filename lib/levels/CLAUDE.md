# Modül: Seviyeler — Sahibi: Samet Tanay (dal: `feat/seviyeler`)
Klasör: `lib/levels/` (+ `test/level_*`). Başka klasöre dokunma; `models.dart`'tan yalnız `Level`, `ColorId` kullan.

- `generate(n)`: `Random(n)` ile deterministik. Her renkten tam `tubeCapacity` top, karıştır, +2 boş tüp.
- `isSolvable`: durum aramasıyla (BFS/DFS + ziyaret edilen durum kümesi) doğrula; çözülemezse sonraki seed'i dene.
- Hedef: generate tek seviye için telefonda < 200 ms. Zor seviyelerde arama sınırı koy.
- `LevelProgress`: shared_preferences, anahtar `highest_unlocked`.
- `LevelSelectScreen`: uygulamanın ana ekranı; seviyeye dokununca `GameScreen(level: ..., skin: ...)` aç. Skin seçimi için Mehmet Ali'nin `PhotoService.savedPhotos()` sonucunu kullan (boşsa `ColorSkin`).
- Bitti tanımı: ilk 200 seviyenin çözülebildiğini doğrulayan test geçiyor.
