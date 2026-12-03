# Lisanslar ve kaynaklar

Uygulamada ve mağaza sayfasında kullanılan her font, ses ve görselin kaynağı.

## Görseller

| Dosya | Kaynak | Model / araç | Tarih | Not |
|---|---|---|---|---|
| `store/icon-512.png` | Higgsfield (Cemil'in hesabı), AI üretim | GPT Image 2.6 (`gpt_image_2_6`, medium) | 3 Aralık 2026 | "Mürekkep ve suluboya" yönü (A). Kenar, kırpım ve katmanlar elle (Python/Pillow) çıkarıldı |
| `assets/brand/icon-foreground.png` | Aynı görsel | Aynı + Pillow ile zemin ayırma | 3 Aralık 2026 | 1024×1024, şeffaf; konu 66% güvenli daire içinde (600 px boy) |
| `assets/brand/icon-background.png` | Üretilmiş düz kağıt dokusu | Pillow (gürültü + #F6F1E7) | 3 Aralık 2026 | AI içermez |
| `assets/brand/splash.png`, `splash-dark.png` | İkon ön planı | Pillow | 3 Aralık 2026 | Koyu sürümde konu kağıt renkli diskin üstünde (mürekkep kontur koyu zeminde kaybolmasın) |
| `store/feature-1024x500.png` | Antigravity AI görsel üretimi (ekip içi) | Gemini Image (`image-generator`) + Pillow | 3 Aralık 2026 | 1024×500 PNG; ikonun suluboya/mürekkep stiliyle uyumlu, renkli toptan fotoğrafa geçiş, metin/yüz/logo yok |

Ticari kullanım: Higgsfield ücretli plan çıktısı; yayın öncesi planın ticari kullanım koşulu Cemil tarafından teyit edilecek.

## Sesler

`assets/sounds/*.ogg`: kodla sentezlendi (ffmpeg `aevalsrc`, 2 Aralık 2026), dış kaynak yok. Lisans: CC0 / ekip malı. Ayrıntı: `assets/sounds/README.md`.
