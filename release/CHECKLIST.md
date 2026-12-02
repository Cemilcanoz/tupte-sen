# Play Console kontrol listesi — Serdar

## Hesap
- [ ] Kişisel hesap doğrulaması tamam (kimlik + telefon). Gerekirse cihaz doğrulaması (Play Console uygulaması).

## Uygulama oluştur
- [ ] Ad: Tüpte Sen · Dil: Türkçe · Oyun · Ücretsiz · beyanlar ✓

## Uygulama içeriği (Policy › App content)
- [ ] Gizlilik politikası URL'si: https://cemilcanoz.github.io/tupte-sen/ (geliştirici adı + e-posta doldurulmuş olmalı)
- [ ] Reklamlar: **Hayır**
- [ ] Uygulama erişimi: tüm işlevler kısıtlama olmadan erişilebilir
- [ ] İçerik derecelendirmesi (IARC): şiddet/kumar/kullanıcı etkileşimi yok → muhtemelen 3+ / PEGI 3
- [ ] Hedef kitle: **13–15, 16–17, 18+** (13 altını seçme → Aile politikası devreye girer)
- [ ] Veri güvenliği: `data-safety.md`
- [ ] Devlet uygulaması: Hayır · Finans: Yok · Sağlık: Yok

## Mağaza girişi
- [ ] Metinler `store/listing-*.md` · görseller `store/`
- [ ] Kategori: Oyun › Bulmaca · etiketler · iletişim e-postası (ortak ekip e-postası önerilir)

## Sürüm
- [ ] `applicationId` = `io.github.cemilcanoz.tupte_sen`, `android:label="Tüpte Sen"`, launcher ikonu bizim ikon
- [ ] `targetSdk` = Play'in güncel zorunluluğu (`android/app/build.gradle(.kts)`)
- [ ] `versionCode` her yüklemede +1 (`pubspec.yaml` version: 1.0.0+N)
- [ ] Upload key: `keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
- [ ] `flutter build appbundle --release` → `build/app/outputs/bundle/release/app-release.aab`
- [ ] Manifest kontrol: release AAB'de `INTERNET`, `READ_MEDIA_*`, `CAMERA` **yok** (App Bundle Explorer › izinler). Debug'da INTERNET olması normal.
- [ ] App Bundle Explorer'da 16 KB bellek sayfası uyarısı yok
- [ ] Claude'a: "play-policy-insights skill'iyle bu uygulamayı denetle" → raporu (`.scratch/.../compliance_report.md`) oku, bulguları kapat

## Kapalı test
- [ ] Test › Kapalı test › kanal oluştur → AAB yükle
- [ ] Testçiler: Google Grubu (12+ üye, öneri 15–20; düşen olursa sayı 12'nin altına inmesin)
- [ ] Ülkeler: Türkiye (+ istenirse diğerleri) → incelemeye gönder
- [ ] Onay gelince katılım linkini dağıt; herkes "test kullanıcısı ol" + Play'den indir
- [ ] 14 gün sayacı: Play Console Kontrol Paneli'nde takip

## Üretime erişim (~16 Aralık)
- [ ] Başvuru formu: test süreci, alınan geri bildirim, yapılan değişiklikler — dürüst ve somut
