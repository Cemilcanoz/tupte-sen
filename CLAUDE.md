# Tüpte Sen — Claude için ortak kurallar

Bu repoda 4 kişi, her biri kendi Claude'uyla çalışıyor. Önce bu dosyayı, sonra **kendi modülünün** `CLAUDE.md`'sini oku.

## Uygulama
Çevrimdışı tüp sıralama bulmacası (Flutter, yalnız Android). Toplar renk ya da kullanıcının seçtiği fotoğraf olabilir. Aynı renk/fotoğrafı aynı tüpe topla.

## Kimin neresi (sahiplik)
| Kişi | Modül | Klasörler | Dal |
|---|---|---|---|
| Cemil | Oyun motoru + tahta + entegrasyon | `lib/core/`, `lib/game/`, `lib/main.dart`, `lib/app.dart`, `pubspec.yaml`, `test/game_engine_test.dart` | `feat/motor` |
| Samet Tanay | Seviye üretici + seviye seçme + ilerleme | `lib/levels/`, `test/level_*` | `feat/seviyeler` |
| Mehmet Ali Uçak | Foto modu + ayarlar + mağaza görselleri | `lib/photos/`, `store/`, `test/photo_*` | `feat/foto` |
| Serdar Korkmaz | Play Console + gizlilik + imza + testçiler | `docs/`, `release/`, `android/` imza ayarları | `feat/yayin` |

**Başkasının klasörüne dokunma.** İhtiyacın varsa PR açıklamasına yaz ya da sahibine söyle. `lib/core/models.dart` ve `lib/core/ball_skin.dart` ortak sözleşmedir; değişiklik Cemil'in onayıyla olur.

## Akış
1. `git switch -c <dalın>` → küçük commit'ler → `git push` → `main`'e PR.
2. PR'ları Cemil birleştirir. `main`'e doğrudan push yok.
3. Her PR'dan önce: `flutter analyze` ve `flutter test` temiz olmalı.

## Play politikası — kesin kurallar (ihlal = red)
- **İnternet yok:** release manifest'e `INTERNET` izni ekleme. Ağ kütüphanesi, analitik, Firebase, crash raporlama ekleme.
- **Reklam yok** (v1). AdMob sonra.
- **Fotoğraf izni yok:** yalnız `image_picker` (sistem Photo Picker). `READ_MEDIA_IMAGES`, `READ_EXTERNAL_STORAGE`, kamera izni ekleme. Fotoğraflar cihazdan çıkmaz, paylaşma özelliği yok.
- **Giriş/hesap yok.**
- Marka, dizi, oyun karakteri, telifli müzik/görsel/font yok. Font ve ses yalnız açık lisanslı (OFL, CC0) olsun, kaynak `store/LICENSES.md`'ye yazılsın.
- Hedef kitle 13+; çocuklara yönelik dil/görsel kullanma (Aile politikası).
- `applicationId`: `io.github.cemilcanoz.tuptesen` — **değiştirme**, yayından sonra değiştirilemez.
- `targetSdk`: Play Console'un o anki zorunlu seviyesi (Serdar kontrol eder).
