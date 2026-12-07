# Tüpte Sen

Kendi fotoğraflarınla oynanan, çevrimdışı tüp sıralama bulmacası. Flutter · Android · reklamsız · veri toplamaz.

## Kurulum (her ekip üyesi)
```bash
git clone https://github.com/Cemilcanoz/tupte-sen.git
cd tupte-sen
# Android klasörü bir kez üretilir (Serdar yapıp PR açar; sonra herkes pull eder):
flutter create . --org io.github.cemilcanoz --project-name tupte_sen --platforms android
flutter pub get
flutter test
flutter run
```
`flutter create .` mevcut `lib/` dosyalarının üstüne yazmaz, eksik Android dosyalarını ekler. Ortaya çıkan örnek `test/widget_test.dart` silinir.

## Flutter sürümü (herkes aynı)
Ekip **Flutter 3.50.2 (stable, Dart 3.14.2)** kullanır; CI ve APK da bu sürümle derlenir (Cemil'in kararı, 7 Aralık, #29).
- Kontrol: `flutter --version`. Farklıysa: `flutter downgrade` / `flutter upgrade` yerine en kolayı [fvm](https://fvm.app): `fvm use` (sürüm `.fvmrc`'de).
- `pubspec.lock` repoda ve bu sürümle üretildi. `flutter pub get` lock'u değiştirdiyse o değişikliği PR'a koyma; paket eklemek gerekiyorsa önce ekip grubuna yaz.

## Kim ne yapıyor
[`CLAUDE.md`](CLAUDE.md) (sahiplik tablosu) · [`ORKESTRA.md`](ORKESTRA.md) (Cemil: koordinasyon) · [`TASKS.md`](TASKS.md) (bu geceki plan) · her modül klasöründe ayrı `CLAUDE.md`.

## Claude ile çalışma
Repoyu açıp Claude'a şunu yaz:
> CLAUDE.md'yi ve benim modülümün CLAUDE.md'sini oku. Ben <adın>. TASKS.md'deki sıradaki görevimi yap.

## Gizlilik
https://cemilcanoz.github.io/tupte-sen/
