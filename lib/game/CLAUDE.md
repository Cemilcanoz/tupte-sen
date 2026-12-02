# Modül: Motor + tahta — Sahibi: Cemil (dal: `feat/motor`)
Klasörler: `lib/core/`, `lib/game/`, `lib/main.dart`, `lib/app.dart`, `pubspec.yaml`.

- `GameEngine` saf Dart; Flutter import etme. Kurallar dosya başındaki yorumda. Önce `test/game_engine_test.dart` yeşil olsun.
- `GameScreen` tüpleri `BallSkin` üzerinden çizer; renk/foto ayrımını bilmez.
- `models.dart` ve `ball_skin.dart` ortak sözleşme: değiştirirsen ekibe haber ver.
- Entegrasyon sorumlusu sensin: PR'ları gözden geçir, `flutter analyze && flutter test` temizse birleştir.
- Bitti tanımı: 1–20. seviyeler oynanıyor, geri al çalışıyor, kazanınca sonraki seviyeye geçiyor.
