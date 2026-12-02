# Bu gece planı (2 Aralık 2026)

Hedef: **Sabaha oyun çalışır + mağaza sayfası dolu + kapalı test 12 kişiyle başlamış.**
Kişisel geliştirici hesabı → 14 gün kesintisiz kapalı test zorunlu → üretime başvuru ~16 Aralık, yayın ~17–20 Aralık.

Görevi bitirince kutuyu işaretle (kendi dalında, PR ile).

## Saat 0–1 · Başlangıç (herkes)
- [ ] Herkes Flutter kurar (`flutter doctor` temiz), repoyu klonlar, kendi dalını açar.
- [ ] Serdar: `flutter create .` ile Android klasörünü üretip PR açar; Cemil birleştirir, herkes pull eder.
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
- [ ] Kazanınca diyalog → `LevelProgress.markCompleted` → sonraki seviye

## Samet · Seviyeler
- [ ] `LevelGenerator.generate(n)`: seed'li, deterministik; zorluk eğrisi
- [ ] `isSolvable` çözücü + test (ilk 200 seviye çözülebilir mi)
- [ ] `LevelProgress` (shared_preferences)
- [ ] `LevelSelectScreen`: ızgara, kilitli seviyeler, ayarlar düğmesi

## Mehmet Ali · Foto modu + mağaza görselleri
- [ ] `PhotoService`: image_picker ile çoklu seçim, kare kırp, uygulama klasörüne kopyala, sil
- [ ] `PhotoSkin` + `SettingsScreen` ("Kendi fotoğraflarınla oyna" anahtarı)
- [ ] `store/`: 512×512 ikon, 1024×500 öne çıkan görsel, 4+ ekran görüntüsü (telefon), TR/EN açıklamalar
- [ ] Ekran görüntülerinde yalnız izin veren ekip üyelerinin fotoğraflarını ya da kendi çizimlerinizi kullanın (ünlü/stok foto yok)

## Serdar · Yayın
- [ ] `docs/index.html` gizlilik politikası → GitHub Pages'te açık mı kontrol et
- [ ] Upload key oluştur (`keytool`), `android/key.properties` (commit YOK), Play App Signing aç
- [ ] `flutter build appbundle --release` → AAB
- [ ] Mağaza girişi: kısa/uzun açıklama, görseller, kategori: Oyun › Bulmaca, iletişim e-postası
- [ ] Uygulama içeriği: gizlilik URL'si, reklam yok, erişim (giriş yok), içerik derecelendirme, hedef kitle 13+, Veri güvenliği (`release/data-safety.md`)
- [ ] Kapalı test kanalı → AAB yükle → 12+ testçi (Google Grubu önerilir) → incelemeye gönder
- [ ] Testçilere katılım linkini dağıt; 14 gün boyunca silmemelerini iste

## Sonraki 14 gün
- [ ] Testçi geri bildirimleri → küçük güncellemeler (Play aktif geliştirme görmek ister)
- [ ] ~16 Aralık: üretime erişim başvurusu (Play'in test soruları dürüstçe cevaplanır)
