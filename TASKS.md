# Bu gece planı (2 Aralık 2026)

Hedef: **Sabaha oyun çalışır + mağaza sayfası dolu + kapalı test 12 kişiyle başlamış.**
Kişisel geliştirici hesabı → 14 gün kesintisiz kapalı test zorunlu → üretime başvuru ~16 Aralık, yayın ~17–20 Aralık.

Görevi bitirince kutuyu işaretle (kendi dalında, PR ile).

## ŞU AN (ilk 30 dakika)
- [ ] Herkes GitHub davetini kabul eder: https://github.com/Cemilcanoz/tupte-sen/invitations
- [ ] Herkes Flutter + Android Studio kurar, `flutter doctor` ekran görüntüsünü gruba atar
- [ ] Herkes kendi Issue'suna yorum yazar: "başladım" (#3 Samet, #4 Mehmet Ali, #5 Serdar)
- [ ] Serdar: Play Console hesabı açık mı, doğrulama bitmiş mi? Bitmediyse **ilk iş** bu (günler sürebilir)
- [ ] Cemil: 12+ testçi listesine başla (Gmail + Android telefonu olan, 14 gün silmeyecek kişiler), seslere karar ver (`assets/sounds/dinle.html`)

## Saat 0–1 · Başlangıç (herkes)
- [ ] Herkes Flutter kurar (`flutter doctor` temiz) ve repoyu klonlar. **Dal açmayı bekler.**
- [ ] Serdar: `flutter create .` ile Android klasörünü üretir, `android:label="Tüpte Sen"` yapar, PR açar; Cemil birleştirir.
- [ ] Herkes `git pull` → ancak şimdi kendi dalını açar. Her yeni görevde: CLAUDE.md › KURAL 0 (güncel main).
- [ ] Cemil: Saat 0'da modül sözleşmelerini (aşağıdaki "Ortak sözleşme") ekip grubuna duyurur.
- [ ] Cemil: GitHub Issues'ı kontrol eder, motor görevine (Issue #1) sahip bulunana kadar takip eder.
- [ ] Serdar: Play Console'da uygulamayı oluşturur ("Tüpte Sen", oyun, ücretsiz). Testçi listesini toplamaya başlar.

## Cemil · Orkestratör
- [ ] Ekip grubunu kur, herkese repo linki + README'deki Claude cümlesini gönder
- [ ] Her 1–1,5 saatte kısa durum turu: kim ne bitirdi, kim takıldı (bkz. `ORKESTRA.md`)
- [ ] Gelen PR'ları Claude'la incele (`/code-review`), temizse birleştir
- [ ] Birleşen her sürümü telefonda dene (Serdar'ın APK'sı ya da `flutter run`)
- [ ] Testçi listesine 12+ kişi bulmada Serdar'a destek

## SAHİPSİZ · Motor + tahta (Issue #1 / #2) — ilk boşa çıkan alır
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

## Mehmet Ali · Foto modu + ayarlar
- [ ] `PhotoService`: seçerken 512 px'e küçült, uygulama klasörüne kopyala, sil; aç/kapa tercihi; `activeSkin()`
- [ ] `PhotoSkin` (`BoxFit.cover` + `cacheWidth`) + `SettingsScreen` (anahtar, foto seç/sil, uygulama içi gizlilik metni)

## Serdar · Yayın
- [ ] `docs/index.html`: Play Console'daki **geliştirici adını** ve **iletişim e-postasını** (TR + EN) doldur → Pages'te kontrol et
- [ ] Launcher ikonu: Mehmet Ali'nin ikonuyla `mipmap-*` değiştir (ör. `flutter_launcher_icons`)
- [ ] Manifest: `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, `READ_EXTERNAL_STORAGE`, `CAMERA` için `tools:node="remove"` (INTERNET'e dokunma; debug'da gerekli, release'te kontrol et)
- [ ] Upload key oluştur (`keytool`), `android/key.properties` (commit YOK), Play App Signing aç
- [ ] `flutter build appbundle --release` → AAB → Play Console › App Bundle Explorer: izinler listesinde INTERNET/medya/kamera yok mu, 16 KB sayfa boyutu uyarısı var mı
- [ ] Mağaza girişi: kısa/uzun açıklama, görseller, kategori: Oyun › Bulmaca, iletişim e-postası
- [ ] Uygulama içeriği: gizlilik URL'si, reklam yok, erişim (giriş yok), içerik derecelendirme, hedef kitle 13+, Veri güvenliği (`release/data-safety.md`)
- [ ] Kapalı test kanalı → AAB yükle → 12+ testçi (Google Grubu önerilir) → incelemeye gönder
- [ ] Testçilere katılım linkini dağıt; 14 gün boyunca silmemelerini iste

## SAHİPSİZ GÖREVLER (paralel ajanlarla) — https://github.com/Cemilcanoz/tupte-sen/issues?q=is:open+label:sahipsiz
Kod ve medya işlerinin listesi GitHub'da. Medya olanlar `medya` etiketli: https://github.com/Cemilcanoz/tupte-sen/issues?q=is:open+label:medya
Kural: `CLAUDE.md` › Paralel ajan kuralları. Medya görevleri için niyet + promptlar: `design/MEDYA-REHBERI.md`. Operasyon işleri (`operasyon` etiketi): #29 Flutter sürümü, #30 ekip e-postası, #31 testçi grubu. Bu gece öncelik sırası:
1. PR #11 + #27 düzeltilip birleşsin (toplu inceleme: `reviews/`)
2. Medya: ikon #19 (launcher bekliyor) · Kod: seviyeler #3, foto #4
3. #38 dikey kilit + kenar boşlukları · #36 sıkıştın uyarısı · #12 tema seçici · #13 kazanma ekranı
4. #40 entegrasyon (hepsini tek akışa bağla) → #41 uçtan uca test → Serdar AAB yükler
Sonraya kalabilir: #37 ipucu, #39 devam/geri tuşu, #42 performans, #14 uçuş animasyonu, #16 onboarding, #17 titreşim.

## SAHİPSİZ · Ses entegrasyonu (Issue #10)
- [ ] `lib/core/sounds.dart` → audioplayers ile `play()`; GameScreen'de secim/birak/hata/geri_al/tup_tamam/kazan
- [ ] Ayarlara "Ses" anahtarı (Mehmet Ali'nin ekranında, `Sounds.instance.setOn`)

## Sonraki 14 gün (kapalı test) — Issue #6
Kural: testçiler 14 gün boyunca **farklı günlerde** oynamalı; biz de en az 2–3 güncelleme çıkarmalıyız. Her şey `release/test-log.md`'ye yazılır (üretim başvurusunda kanıt).

| Gün | Kim | İş |
|---|---|---|
| 1 (3 Ara) | Serdar | Kapalı test onayı geldi mi? Katılım linkini gruba at; herkes **Play'den** indirsin (APK yok) |
| 1 | Cemil | Testçi listesini 18–20'ye çıkar (düşen olursa 12'nin altına inmesin) |
| 2–3 | Herkes | Pre-launch report (Play Console) hatalarını düzelt |
| 3 | Cemil | Testçilere kısa anket: en sevdiğin/sinir eden şey, takıldığın seviye |
| 4–5 | Ekip | **Sürüm 1.0.1**: anket + çökme düzeltmeleri |
| 6–7 | Samet | Zorluk eğrisini testçi verisine göre ayarla |
| 8–9 | Ekip | **Sürüm 1.0.2**: v1.1 listesinden 1–2 özellik |
| 10 | Cemil | Testçilere hatırlatma: "bugün 2 seviye oyna" |
| 11–12 | Mehmet Ali | Ekran görüntülerini son sürümle yenile, mağaza metnini cilala |
| 13 | Serdar | Son kontroller: `play-policy-insights`, Veri güvenliği, hedef kitle |
| 14–15 (~16 Ara) | Serdar + Cemil | Üretime erişim başvurusu: test-log'dan somut cevaplar |
| ~17–20 Ara | Serdar | Üretim sürümü → incelemeye gönder → yayın |

## v1.1 fikir listesi (kapalı test sırasında, öncelik sırasıyla)
- [ ] **+1 Ekstra tüp** (seviye başına 1 kez, reklamsız) — Issue #7
- [ ] **Renk körü modu**: toplarda şekil işareti (●▲■★) — erişilebilirlik, iyi yorum getirir — Issue #8
- [ ] **Günün bulmacası**: tarihten seed, ana ekranda kart — geri dönme sebebi — Issue #9
- [ ] Başarımlar/yıldız (hamle sayısına göre 1–3 yıldız)
- [ ] Tema: koyu mod, tüp kaplamaları

## Yayından sonra (karar: yayın + ilk 100 indirme sonrası)
- [ ] Reklam (AdMob) **yalnız** üretimden sonra; eklenirse Veri güvenliği + gizlilik sayfası + içerik derecelendirmesi güncellenir
- [ ] Mağaza A/B testi (Play Console › Store listing experiments): ikon ve ilk ekran görüntüsü
- [ ] Yorumlara 48 saat içinde cevap
