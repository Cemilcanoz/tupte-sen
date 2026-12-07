# Tüpte Sen — Claude için ortak kurallar

Bu repoda 4 kişi, her biri kendi Claude'uyla çalışıyor. Önce bu dosyayı, sonra **kendi modülünün** `CLAUDE.md`'sini oku.

## ⚠️ KURAL 0 — Her yeni göreve başlamadan kod güncel mi bak
Ekip paralel çalışıyor; main sürekli değişiyor. Eski kodda çalışmak çakışma ve boşa iş demek.
1. `git fetch origin` → `git status -sb` ile bulunduğun dalın `origin/main`'in kaç commit gerisinde olduğuna bak.
2. **Yeni görev:** `git switch main && git pull --ff-only && git switch -c gorev/<no>-kisa-ad` — dalı her zaman en güncel main'den aç.
3. **Süren görev:** `git rebase origin/main` (çakışma çıkarsa kendi değişikliğini koruyarak çöz; başkasının kodunu silme, emin değilsen dur ve kullanıcıya sor).
4. Sonra `flutter pub get`; değişen ortak sözleşmeleri (`lib/core/`) yeniden oku.
5. **PR açmadan hemen önce** 1–3'ü tekrarla, ardından `flutter analyze` + `flutter test`.
6. Bağımlı olduğun PR henüz birleşmediyse onun dalının üstüne kurma; ya bekle ya da sözleşmeye (arayüze) göre yaz.
Oturum açılınca `.claude/settings.json` hook'u otomatik `git fetch` yapıp kaç commit geride olduğunu sana söyler; geride isen önce güncelle.

## Uygulama
Çevrimdışı tüp sıralama bulmacası (Flutter, yalnız Android). Toplar renk ya da kullanıcının seçtiği fotoğraf olabilir. Aynı renk/fotoğrafı aynı tüpe topla.

## Kimin neresi (sahiplik)
| Kişi | Rol / modül | Klasörler | Dal |
|---|---|---|---|
| **Cemil** | **Orkestratör**: görev dağıtımı, PR inceleme ve birleştirme, telefonda test, karar | `ORKESTRA.md`, `TASKS.md` | `main` (yalnız merge) |
| **SAHİPSİZ** | Oyun motoru + oyun tahtası (Issue #1) — ilk boşa çıkan üstlenir | `lib/core/game_engine.dart`, `lib/game/`, `test/game_engine_test.dart` | `feat/motor` |
| Samet Tanay | Seviye üretici + seviye seçme + ilerleme | `lib/levels/`, `test/level_*` | `feat/seviyeler` |
| Mehmet Ali Uçak | Foto modu + ayarlar | `lib/photos/`, `test/photo_*` | `feat/foto` |
| **SAHİPSİZ** | Diğer kod ve medya görevleri — Issues'ta `sahipsiz` etiketi | Issue'da yazan dosyalar | `gorev/<no>-ad` |
| Serdar Korkmaz | Play Console + gizlilik + imza + testçiler | `docs/`, `release/`, `android/` imza ayarları | `feat/yayin` |

**Ortak dosyalar** (`lib/main.dart`, `lib/app.dart`, `pubspec.yaml`, `pubspec.lock`, `lib/core/models.dart`, `lib/core/ball_skin.dart`, `lib/core/app_theme.dart`, `lib/core/sounds.dart`): herkes PR ile değiştirebilir, ama önce ekip grubuna yaz. Birleştirmeyi Cemil yapar.

**Sahipsiz görevi üstlenme kuralı:** GitHub'da Issue #1'e "ben alıyorum" yaz ve kendini assignee yap. Assignee'si olan göreve başkası dokunmaz. Motor tek kişiye fazlaysa iki parçaya bölünür: `GameEngine` + test (saf Dart) ve `GameScreen` (çizim) — ikinci parça Issue #2.

**Başkasının klasörüne dokunma.** İhtiyacın varsa PR açıklamasına yaz ya da sahibine söyle.

## Tasarım (serbest, kural değil)
- Katı bir stil yok. Başlangıç: sade **açık (beyaz)** ve **koyu** tema, kullanıcı Ayarlar'dan *Açık / Koyu / Sistem* seçer (`lib/core/app_theme.dart`).
- Tek şart: yaptığın ekran **iki temada da okunur** olsun; renkleri elle yazma, `Theme.of(context).colorScheme` ve `AppTheme` kullan.
- Yeni görünüm fikri (tema paketi, top kaplaması, animasyon) = yeni Issue; beğenilirse isteğe bağlı seçenek olarak eklenir.

## Paralel ajan kuralları (sahipsiz görevler)
- Görevler GitHub Issues'ta. Etiketler: `sahipsiz` = kimse almadı · `medya` = görsel/ses/video/metin üretimi · `sonra` = kapalı test sırasında.
- Bir görevi almak: Issue'ya yorum + kendini assignee yap. **Bir ajan = bir Issue = bir dal**: `gorev/<no>-kisa-ad`.
- `SettingsScreen` ve `GameScreen`'e başka görevler **kendi widget dosyalarını** yazar; ekrana yerleştirme tek satırlık ekleme olur (ayarlarda hazır yuvalar var).
- `pubspec.lock`: yalnız ekibin ortak Flutter sürümüyle (**3.50.2**, README › Flutter sürümü) üretilir; farklı sürümle oluşan lock değişikliğini PR'a koyma.
- Ajan yalnız Issue'da yazan dosyalara dokunur; mümkünse **yeni dosya** açar. Ortak dosyaya (app.dart, pubspec.yaml, models.dart) eklemeyi en küçük haliyle yapar ve PR açıklamasında belirtir.
- Bir kişi aynı anda birkaç ajan çalıştırabilir — dosyaları çakışmayan Issue'ları seç (Issue'daki "Dosyalar" satırına bak).
- Medya görevlerinde ücretli üretim (Higgsfield vb.) öncesi Cemil'e maliyeti söyle, onay al. Kaynak + lisans ilgili README'ye yazılır.

## PR notu ve dürüst puan (hook ile zorunlu)
PR açarken `.github/pull_request_template.md` doldurulur. `.claude/hooks/pr-check.sh` şunlar yoksa PR açmayı **engeller**: `## Nasıl denendi`, `## Bilinen eksikler`, `PUAN: N/10`, puana uyan `KONTROL:` satırı.

**Puanı dürüst ver.** Düşük puan ceza değil, "buraya iyi bak" demek. Yüksek çıkıp yanlış olan puan ekibin güvenini bozar; orkestratör yüksek puanlı PR'ları da rastgele derin kontrol eder.
Başlangıç 10, kesintiler:
| Durum | Puan en fazla / kesinti |
|---|---|
| `flutter test` çalıştırılmadı ya da kırmızı | en fazla 5 |
| `flutter analyze` çalıştırılmadı ya da hata var | en fazla 6 |
| Yeni mantık için test yazılmadı | −2 |
| UI değişti ama açık+koyu ekran görüntüsü yok / gerçek cihazda/emülatörde açılmadı | −2 |
| Issue dışı dosyaya dokunuldu (ortak dosya dahil) | −1 her biri, en fazla −3 |
| "Bilinen eksikler"de çözülmemiş madde var | −1 her biri |
| Play politikasına dokunan değişiklik (izin, paket, ağ, veri) | en fazla 6 (Serdar'ın `play-policy-insights` kontrolü şart) |
| Emin olmadığın/tahmin ettiğin bir davranış var | −1 ve gerekçede yaz |

**Puan → kontrol seviyesi** (`KONTROL:` satırına aynen yaz):
| PUAN | KONTROL | Ne olur |
|---|---|---|
| 9–10 | `hafif` | Bir kişi okur, CI/test yeşilse birleşir |
| 7–8 | `normal` | Bir kişi + `/code-review` (Claude) ya da Carbon incelemesi |
| 5–6 | `derin` | İki kişi + Carbon + birleştiren kişi telefonda dener |
| 0–4 | `derin` + **taslak PR** (`--draft`) | Birleştirilmez; sahibi eksikleri kapatıp puanı yeniler |

## Akış
0. **Serdar'ın `flutter create .` PR'ı `main`'e birleşmeden kimse dal açmaz** (`pubspec.lock` ve `android/` çakışmasın). Birleşince `git pull`, sonra:
1. `git switch -c <dalın>` → küçük commit'ler → `git push` → `main`'e PR.
2. PR açıklamasında: ne yapıldı, nasıl denendi, kalan ne. Cemil (kendi Claude'uyla) inceler ve birleştirir. `main`'e doğrudan push yok.
3. Her PR'dan önce: `flutter analyze` ve `flutter test` temiz olmalı.
4. Takıldıysan 20 dakikadan fazla bekleme: ekip grubuna yaz, Cemil yeniden dağıtır.

## Skill'ler (`.claude/skills/`, resmi Flutter + Google Android)
Claude Code bunları görev uyunca kendisi kullanır; adını yazarak da çağırabilirsin (ör. "play-policy-insights skill'ini çalıştır"). Kaynaklar: `.claude/skills/KAYNAKLAR.md`. Dart MCP sunucusu `.mcp.json`'da (Dart 3.9+ gerekir; Claude Code ilk açılışta onay ister).

| Kim | Ne zaman | Skill |
|---|---|---|
| Herkes | PR'dan önce | `dart-run-static-analysis` |
| Herkes | `pub get` patlarsa | `dart-resolve-package-conflicts` |
| Herkes | Uygulama çalışırken hata | `dart-fix-runtime-errors`, `flutter-fix-layout-issues` |
| Motor (#1) + Samet | Saf Dart mantığı | `dart-add-unit-test` |
| Tahta (#2) + Samet + Mehmet Ali | Ekranlar | `flutter-add-widget-test`, `flutter-build-responsive-layout` |
| Cemil | PR incelerken yapı kontrolü | `flutter-apply-architecture-best-practices` |
| Cemil / Serdar | Uçtan uca deneme | `flutter-add-integration-test` |
| Serdar | AAB'den önce ve her sürümde | `play-policy-insights`, `android-permissions-security` |

| UI yapan herkes | Ekran/bileşen tasarlarken | `ui-ux-pro-max` (`--stack flutter`), `flutter-material-theming`, `flutter-animations` |
| UI yapan herkes | Görsel yön ararken / "AI gibi görünmesin" | `frontend-design` (web odaklı; ilkeleri Flutter'a uyarla) |
| Herkes | Ekran bitince | `flutter-accessibility` + `ui-ux-pro-max` › `references/pro-rules.md` teslim kontrol listesi |
| #34 sahibi | TR/EN | `flutter-internationalization` |

### Tasarımı uçurmak için akış (her UI görevinde)
1. `ui-ux-pro-max` ile ara: `python .claude/skills/ui-ux-pro-max/scripts/search.py "puzzle game tactile calm" --stack flutter` (+ gerekirse `--domain ux`).
2. Renk/yazı/boşluk **yalnız** `AppTheme` / `Theme.of(context)` üzerinden (`flutter-material-theming`); ham hex yazma.
3. Hareket anlam taşısın, 150–350 ms, `MediaQuery.disableAnimations` (azaltılmış hareket) saygı (`flutter-animations`).
4. Dokunma alanı ≥48 dp, kontrast 4.5:1, iki temada ekran görüntüsü al ve PR'a ekle.
5. Medya/marka yönü için `design/MEDYA-REHBERI.md`.

Not: `flutter-apply-architecture-best-practices` büyük projeler için katmanlı yapı önerir; bu gece mevcut klasör düzenini **bozma**, yalnız kontrol listesi olarak kullan.

## Play politikası — kesin kurallar (ihlal = red)
- **İnternet yok:** release manifest'e `INTERNET` izni ekleme. Ağ kütüphanesi, analitik, Firebase, crash raporlama ekleme.
- **Reklam yok** (v1). AdMob sonra.
- **Fotoğraf izni yok:** yalnız `image_picker` (sistem Photo Picker). `READ_MEDIA_IMAGES`, `READ_EXTERNAL_STORAGE`, kamera izni ekleme. Fotoğraflar cihazdan çıkmaz, paylaşma özelliği yok.
- **Giriş/hesap yok.**
- Marka, dizi, oyun karakteri, telifli müzik/görsel/font yok. Font ve ses yalnız açık lisanslı (OFL, CC0) olsun, kaynak `store/LICENSES.md`'ye yazılsın.
- Hedef kitle 13+; çocuklara yönelik dil/görsel kullanma (Aile politikası).
- `applicationId`: `io.github.cemilcanoz.tupte_sen` (`flutter create` bunu üretir) — **değiştirme**, yayından sonra değiştirilemez.
- Telefondaki ad `android:label="Tüpte Sen"`; launcher ikonu kendi ikonumuz (Flutter logosu yayına gitmez).
- `targetSdk`: Play Console'un o anki zorunlu seviyesi (Serdar kontrol eder).
