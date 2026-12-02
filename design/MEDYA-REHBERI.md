# Medya rehberi — Tüpte Sen

Bu dosya kural değil, **niyet**. Medya görevlerini (`medya` etiketi) alan kişi ya da ajan buradan başlar. Daha iyi bir fikrin varsa uygula, PR'da gerekçesini yaz.

## 1. Niyet (tek cümle)
**"Sakin, dokunsal bir sıralama oyunu; toplar senin fotoğrafların olabilir."**
İnsan ekrana bakınca iki şeyi 2 saniyede anlamalı: *tüplerde top sıralanıyor* ve *toplar kişisel fotoğraflara dönüşebiliyor*.

## 2. Görsel dil
| Öğe | Öneri | Neden |
|---|---|---|
| Biçim | Dik tüpler, tam yuvarlak toplar, bol boşluk | Oyunun kendisi en güçlü görsel |
| Zemin | Açık: saf beyaz `#FFFFFF` · Koyu: `#121214` | Uygulamanın kendi temaları (`lib/core/app_theme.dart`) |
| Vurgu | Mavi `#2F6FED`, tek vurgu rengi | Mağazada mor/pembe gradyan kalabalığından ayrışır |
| Top renkleri | `lib/core/ball_skin.dart` paleti (kırmızı, mavi, yeşil, sarı, mor, turuncu…) | Uygulamayla birebir aynı görünsün |
| Işık | Yumuşak, tek yönden, hafif gölge; toplarda küçük parlama | "Dokunsal" his; 3D ama oyuncak gibi değil |
| Yazı | Kalın, sade grotesk (ör. Inter / Space Grotesk / Manrope — OFL lisanslı) | Okunur, çağdaş |
| Fotoğraf topları | Daire içinde kırpılmış kedi, kahve, çiçek, bisiklet, deniz | Kişisel ama **yüz yok** |

**Yapma:** mor-pembe gradyan, cam (glassmorphism) efekti, neon parıltı, "AI slop" süslemesi (gereksiz yıldız/kıvılcım), yazılı ikon, insan yüzü, marka/logo, çocuksu karikatür, gerçek dışı vaat ("#1 oyun").

## 3. Ölçüler ve kontrol listesi
| Varlık | Ölçü | Format | Kontrol |
|---|---|---|---|
| Mağaza ikonu (#19) | 512×512 | PNG 32-bit | Kenara kadar dolu kare, köşe yuvarlamayı Play yapar; 48 px'te de okunur |
| Adaptive ikon (#19) | 1024×1024 ön + arka katman | PNG | Önemli her şey ortadaki **%66** dairede (maske kırpar) |
| Öne çıkan görsel (#20) | 1024×500 | PNG/JPG, alfa yok | Kenarlardan 15% içeride çalış; ortada metin olmasın (Play üstüne düğme koyabilir) |
| Ekran görüntüsü (#23) | 1080×1920 (9:16) | PNG | 4–8 adet; ilk 3'ü en güçlüler |
| Splash (#24) | ikon ön katmanı, 288 dp daire içine sığar | PNG | Android 12+ splash ikon gösterir |
| Promo video (#25) | 15–30 sn, 1080p | YouTube (liste dışı da olur) | İlk 3 sn'de oyun görünsün, ses olmadan anlaşılsın |

## 4. Üretim yolları
1. **Ücretsiz:** Figma/Canva/Inkscape ile vektör çizim (ikon ve öne çıkan görsel için en temizi), kendi telefonla çekilmiş fotoğraflar, uygulamanın kendi ekran kaydı.
2. **AI görsel (Higgsfield vb.):** Aşağıdaki promptlar. **Ücretli üretimden önce Cemil'e kaç kredi tutacağını söyle, onay al** (CLAUDE.md). Çıktıyı mutlaka elle düzelt (yazı, kenar, renk); kaynak + model + tarih `store/LICENSES.md`'ye yazılır.

## 5. Varlık bazında brief ve promptlar

### #19 Uygulama ikonu
**Niyet:** Tek bakışta "tüp + sıralanmış top". İçlerinden biri fotoğraf → kişisellik.
**Kompozisyon önerisi:** Hafif eğik duran tek cam tüp, içinde üst üste 3 top (mavi, mavi, en üstte daire içinde küçük bir kedi fotoğrafı ya da bir renk daha). Düz renk zemin (vurgu mavisi ya da beyaz).
```text
App icon, flat-shaded 3D, a single clear glass test tube standing slightly tilted, three glossy spheres stacked inside: two royal blue (#2F6FED) and one on top showing a tiny circular photo of a cat, soft single light from top-left, subtle shadow, solid off-white background, centered with generous padding, no text, no letters, no gradient background, clean minimal mobile game icon, 1:1
```
Varyasyon (koyu zemin): `...solid near-black background (#121214)...`
**Kabul:** 48×48'e küçültünce hâlâ "tüp ve top" okunuyor; açık ve koyu telefon arka planında seçiliyor.

### #20 Öne çıkan görsel (1024×500)
**Niyet:** Önce → sonra: soldaki tüplerde renkli toplar, sağdakilerde aynı toplar kişisel fotoğraflara dönüşmüş. Ortada ok yok, geçiş akıcı.
```text
Wide banner 1024x500, minimal product illustration, a row of six glass test tubes on a clean white surface, the left tubes hold glossy colored balls (red, blue, green, yellow), the balls gradually turn into circular personal photos (cat, coffee cup, flowers, bicycle, sea) toward the right, soft studio light, calm and tactile, lots of negative space at the top for a title, no text, no people, no faces, no logos
```
Başlığı (Tüpte Sen) görselin içine AI ile yazdırma; Figma/Canva'da sonradan ekle.

### #23 Ekran görüntüleri (1080×1920)
**Niyet:** Her kare tek bir fikir söyler. Gerçek uygulama görüntüsü + üstte kısa başlık bandı.
| Sıra | Görüntü | Başlık TR | Başlık EN |
|---|---|---|---|
| 1 | Foto modunda oyun (demo fotoğraflarıyla) | Toplar senin fotoğrafların | Sort your own photos |
| 2 | Normal renkli oyun, yarı çözülmüş | Dokun, taşı, sırala | Tap, move, sort |
| 3 | Kazanma ekranı (yıldızlar) | Rahatla, her seviye kısa | Short, calming levels |
| 4 | Koyu tema | Gece için koyu tema | Dark mode included |
| 5 | Seviye ekranı | Yüzlerce seviye | Hundreds of levels |
| 6 | Ayarlar/gizlilik | İnternetsiz, reklamsız, veri toplamaz | Offline, no ads, no data collected |
Başlık bandı: zemin rengi, kalın grotesk, en fazla 5 kelime. Sahte özellik gösterme (olmayan bir şeyi yazma).

### #22 Demo fotoğraf seti
**Niyet:** Ekran görüntülerinde foto modunu göstermek. 8–12 kare fotoğraf, 512 px.
Çekim listesi: kedi/köpek (yüz değil, patisi ya da sırtı olabilir), kahve fincanı yukarıdan, çiçek, bisiklet tekerleği, deniz, kitap yığını, meyve, ayakkabı, gün batımı, yaprak. **Kendi çektiğiniz** fotoğraflar; insan yüzü, plaka, marka logosu yok. Renkleri birbirinden ayrışsın (oyunda ayırt edilebilmeli).

### #24 Splash / açılış
**Niyet:** İkonun sadeleşmiş hali; uygulama açılırken 0,5 sn görünür. Ayrı bir illüstrasyon değil.
İkonun ön katmanını kullan (zeminsiz), açık temada beyaz, koyu temada `#121214` zemin.

### #25 Tanıtım videosu (isteğe bağlı)
**Niyet:** Sessiz izlendiğinde bile anlaşılan 20 saniye.
| Saniye | Görüntü | Yazı |
|---|---|---|
| 0–3 | Ekran kaydı: top seçilip başka tüpe bırakılıyor | Sırala. |
| 3–8 | Hızlı çözülen seviye, tüp tamam efekti | Rahatla. |
| 8–14 | Ayarlarda foto seçme → toplar fotoğrafa dönüşüyor | Toplar senin fotoğrafların. |
| 14–18 | Koyu tema geçişi | Gece de güzel. |
| 18–20 | İkon + ad | Tüpte Sen · İnternetsiz · Reklamsız |
Ses: `assets/sounds/` efektleri; müzik eklenecekse yalnız kendi üretimi ya da CC0.

### #21 Mağaza metinleri
**Niyet:** Sade, dürüst, faydayı ilk cümlede söyleyen.
- Kısa açıklama formülü: *[ne yapıyorsun] + [fark] + [güven]* → "Toplar yerine kendi fotoğrafların! İnternetsiz, reklamsız sıralama bulmacası."
- Uzun açıklama sırası: 1 cümle kanca → Nasıl oynanır (3 madde) → Foto modu (fotoğraflar telefondan çıkmaz) → Özellikler (koyu tema, ses/titreşim ayarı, yüzlerce seviye) → Gizlilik cümlesi.
- Anahtar kelimeler doğal geçsin: tüp sıralama, renk sıralama, top sıralama, bulmaca, internetsiz oyun. Kelime yığını yapma.

### #26 İsteğe bağlı tema paketleri
Her paket: `design/themes/<ad>.md` → açık + koyu için zemin, mürekkep, vurgu, 8 top rengi; tüp çizgi rengi. Başlangıç fikirleri:
- **Adaçayı kâğıt:** zemin `#DDE3D3`, mürekkep `#1F2A22`, vurgu `#E8FF3A`
- **Buz mavisi baskı:** zemin `#E6EEF4`, mürekkep `#14284B`, vurgu `#D83A2E`
- **Laboratuvar:** zemin `#F5EEDC`, mürekkep `#3B2F2A`, vurgu `#2F9E6E`
- **Retro 70'ler:** zemin `#F3E6CC`, hardal `#D9A21B`, kiremit `#C4552D`, zeytin `#6B7A3A`
Top renkleri her temada birbirinden ve zeminden net ayrışmalı (renk körü testi: grayscale'de de ayırt edilebilir mi?).

### #28 Testçi davet metni + anket
Bkz. Issue #28.
