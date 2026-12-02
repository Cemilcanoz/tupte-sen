# Modül: Oyun motoru + tahta — AÇIK GÖREV (Issue #1, dal: `feat/motor`)
Sahibi: Issue #1'in assignee'si. Henüz yoksa önce Issue'yu üstlen, sonra başla.
Klasörler: `lib/core/game_engine.dart`, `lib/game/`, `test/game_engine_test.dart`.

Flutter/oyun bilmesen de olur — Claude'a şunu söyle:
> lib/core/CLAUDE.md'yi oku, test/game_engine_test.dart'ı geçecek şekilde GameEngine'i yaz, sonra GameScreen'i yap.

- `GameEngine` saf Dart; Flutter import etme. Kurallar dosya başındaki yorumda. Önce `flutter test` yeşil olsun.
- `GameScreen` tüpleri `BallSkin` üzerinden çizer; renk/foto ayrımını bilmez.
- `models.dart` ve `ball_skin.dart` ortak sözleşme: değiştirmeden önce ekip grubuna yaz.
- Bitti tanımı: 1–20. seviyeler oynanıyor, geri al çalışıyor, kazanınca sonraki seviyeye geçiyor.
- İki kişi paylaşırsa: biri `GameEngine` + test (#1), diğeri `GameScreen` (#2).
