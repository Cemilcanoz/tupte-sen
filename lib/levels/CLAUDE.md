# Modül: Seviyeler — Sahibi: Samet Tanay (dal: `feat/seviyeler`)
Klasör: `lib/levels/` (+ `test/level_*`). Başka klasöre dokunma; `models.dart`'tan yalnız `Level`, `ColorId` kullan.

- `generate(n)`: `Random(n)` ile deterministik. Her renkten tam `tubeCapacity` top, karıştır, +2 boş tüp.
- `isSolvable`: durum aramasıyla (BFS/DFS + ziyaret edilen durum kümesi) doğrula; çözülemezse sonraki seed'i dene.
- Hedef: generate tek seviye için telefonda < 200 ms. Zor seviyelerde arama sınırı koy.
- `LevelProgress`: shared_preferences, anahtar `highest_unlocked`.
- `LevelSelectScreen`: uygulamanın ana ekranı. Seviyeye dokununca:
  ```dart
  final skin = await PhotoService().activeSkin();
  final won = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => GameScreen(level: lvl, skin: skin)));
  if (won == true) { await LevelProgress().markCompleted(n); /* sonraki seviyeyi aç */ }
  ```
- Ekranın üstünde **"📸 Kendi fotoğraflarınla oyna"** kartı → `SettingsScreen`. Uygulamanın farkı ilk ekranda görünmeli.
- Çözücü motorun kuralıyla birebir aynı olmalı (`game_engine.dart` başındaki kurallar: aynı renkli üst toplar, hedefte yer olduğu kadar birlikte taşınır). Durumu tüp sırasından bağımsız anahtarla (sıralı tüpler) tut, boş tüpten boş tüpe hamleyi buda. 9–12 renkte düz BFS patlar; gerekirse çözülmüş durumdan ters karıştırma.
- Bitti tanımı: ilk 200 seviyenin çözülebildiğini doğrulayan test geçiyor.
