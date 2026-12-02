# Bu gece planı (2 Aralık 2026)

Hedef: **Sabaha oyun çalışır + mağaza sayfası dolu + kapalı test 12 kişiyle başlamış.**
Kişisel geliştirici hesabı → 14 gün kesintisiz kapalı test zorunlu → üretime başvuru ~16 Aralık, yayın ~17–20 Aralık.

Görevi bitirince kutuyu işaretle (kendi dalında, PR ile).

## Saat 0–1 · Başlangıç (herkes)
- [ ] Herkes Flutter kurar (`flutter doctor` temiz) ve repoyu klonlar. **Dal açmayı bekler.**
- [x] Serdar: `flutter create .` ile Android klasörünü üretir, `android:label="Tüpte Sen"` yapar, PR açar; Cemil birleştirir.
- [ ] Herkes `git pull` → ancak şimdi kendi dalını açar.
- [ ] Cemil: Saat 0'da modül sözleşmelerini (aşağıdaki "Ortak sözleşme") ekip grubuna duyurur.
- [ ] Cemil: GitHub Issues'ı kontrol eder, motor görevine (Issue #1) sahip bulunana kadar takip eder.
- [ ] Serdar: Play Console'da uygulamayı oluşturur ("Tüpte Sen", oyun, ücretsiz). Testçi listesini toplamaya başlar.

## Cemil · Orkestratör
- [ ] Ekip grubunu kur, herkese repo linki + README'deki Claude cümlesini gönder
- [ ] Her 1–1,5 saatte kısa durum turu: kim ne bitirdi, kim takıldı (bkz. `ORKESTRA.md`)
- [ ] Gelen PR'ları Claude'la incele (`/code-review`), temizse birleştir
- [ ] Birleşen her sürümü telefonda dene (Serdar'ın APK'sı ya da `flutter run`)
- [ ] Testçi listesine 12+ kişi bulmada Serdar'a destek

## AÇIK GÖREV · Motor + tahta (Issue #1 / #2) — ilk boşa çıkan alır
- [ ] `GameEngine`: canMove, move, undo, isSolved → `flutter test` yeşil
- [ ] `GameScreen`: tüpleri çiz, dokun-seç-bırak, taşıma animasyonu, geri al, yeniden başlat
- [ ] Kazanınca diyalog → `Navigator.pop(context, true)` (ilerlemeyi `lib/levels/` kaydeder; motor `lib/levels/` import etmez)

## Samet · Seviyeler
- [ ] `LevelGenerator.generate(n)`: seed'li, deterministik; zorluk eğrisi
- [ ] `isSolvable` çözücü + test (ilk 200 seviye çözülebilir mi)
- [ ] `LevelProgress` (shared_preferences)
- [ ] `LevelSelectScreen`: ızgara, kilitli seviyeler, ayarlar düğmesi
- [ ] Ana ekranın üstünde **"📸 Kendi fotoğraflarınla oyna"** kartı → `SettingsScreen`'i açar (uygulamanın farkı ilk ekranda görünsün)
- [ ] `GameScreen`'den `true` dönerse `markCompleted` + sonraki seviyeyi aç; görünüm için `PhotoService().activeSkin()`

## Mehmet Ali · Foto modu + mağaza görselleri
- [ ] `PhotoService`: seçerken 512 px'e küçült, uygulama klasörüne kopyala, sil; aç/kapa tercihi; `activeSkin()`
- [ ] `PhotoSkin` (`BoxFit.cover` + `cacheWidth`) + `SettingsScreen` (anahtar, foto seç/sil, uygulama içi gizlilik metni)
- [ ] **İlk 1 saatte** 512×512 ikonu Serdar'a ver (launcher ikonu için)
- [ ] `store/`: 512×512 ikon, 1024×500 öne çıkan görsel, 4+ ekran görüntüsü (telefon), TR/EN açıklamalar
- [ ] Ekran görüntülerinde yalnız izin veren ekip üyelerinin fotoğraflarını ya da kendi çizimlerinizi kullanın (ünlü/stok foto yok)

## Serdar · Yayın
- [ ] `docs/index.html`: Play Console'daki **geliştirici adını** ve **iletişim e-postasını** (TR + EN) doldur → Pages'te kontrol et
- [ ] Launcher ikonu: Mehmet Ali'nin ikonuyla `mipmap-*` değiştir (ör. `flutter_launcher_icons`)
- [x] Manifest: `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, `READ_EXTERNAL_STORAGE`, `CAMERA` için `tools:node="remove"` (INTERNET'e dokunma; debug'da gerekli, release'te kontrol et)
- [ ] Upload key oluştur (`keytool`), `android/key.properties` (commit YOK), Play App Signing aç
- [ ] `flutter build appbundle --release` → AAB → Play Console › App Bundle Explorer: izinler listesinde INTERNET/medya/kamera yok mu, 16 KB sayfa boyutu uyarısı var mı
- [ ] Mağaza girişi: kısa/uzun açıklama, görseller, kategori: Oyun › Bulmaca, iletişim e-postası
- [ ] Uygulama içeriği: gizlilik URL'si, reklam yok, erişim (giriş yok), içerik derecelendirme, hedef kitle 13+, Veri güvenliği (`release/data-safety.md`)
- [ ] Kapalı test kanalı → AAB yükle → 12+ testçi (Google Grubu önerilir) → incelemeye gönder
- [ ] Testçilere katılım linkini dağıt; 14 gün boyunca silmemelerini iste

## Sonraki 14 gün
- [ ] Testçi geri bildirimleri → küçük güncellemeler (Play aktif geliştirme görmek ister)
- [ ] ~16 Aralık: üretime erişim başvurusu (Play'in test soruları dürüstçe cevaplanır)
