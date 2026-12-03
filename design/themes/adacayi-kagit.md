# Tema Paketi: Adaçayı Kâğıt (`sagePaper`)

Sakin, kağıt dokulu adaçayı yeşili zemin üzerinde canlı vurgu ve toprak-mineral top tonları.

## Yüzey ve Arayüz Renkleri

| Rol | Açık Tema | Koyu Tema | Not |
|---|---|---|---|
| `surface` (zemin) | `#DDE3D3` | `#161B17` | Sıcak adaçayı / koyu yosun |
| `onSurface` (mürekkep) | `#1F2A22` | `#E8EDE4` | Kontrast ≥ 10:1 |
| `primary` (vurgu) | `#3D6B48` (koyu metin için) / `#E8FF3A` (rozet/seçim halkası) | `#C8E64A` | Açıkta fosforlu sarıyı doğrudan metin/ikon rengi yapma, koyu zeminle eşle |
| `onPrimary` | `#FFFFFF` (veya `#1F2A22` fosforlu üzerinde) | `#161B17` | ≥ 7:1 |
| `tubeStroke` | `#1F2A22` (%55 alfa) | `#E8EDE4` (%50 alfa) | Tüp cam kenarlığı |
| `tubeFill` | `#1F2A22` (%4 alfa) | `#E8EDE4` (%5 alfa) | Boş tüp zemini |

## 8 Top Rengi (Gri Ton Ayrışmalı)

| # | Ad | Hex | Göreli Parlaklık (yaklaşık L) | Açık / Koyu Zeminde Not |
|---|---|---|---|---|
| 0 | Kiremit Kırmızısı | `#C64332` | 0.16 (koyu-orta) | Sıcak, net kenarlı |
| 1 | Kobalt Mavi | `#2459A8` | 0.11 (koyu) | Kırmızıdan ton + parlaklıkça ayrı |
| 2 | Orman Yeşili | `#2E6F40` | 0.14 (koyu-orta) | Zeminden koyu, net ayrışır |
| 3 | Güneş Sarısı | `#E2B714` | 0.50 (açık) | En parlak top; koyu halkayla net |
| 4 | Mürdüm Moru | `#6A327D` | 0.08 (çok koyu) | En koyu ton basamağı |
| 5 | Yanık Turuncu | `#E06D22` | 0.27 (orta-açık) | Sarı ve kırmızı arasında parlaklık |
| 6 | Gökyüzü Camgöbeği | `#3399B5` | 0.30 (orta-açık) | Soğuk parlak ton |
| 7 | Gül Pembe | `#D46A92` | 0.25 (orta) | Sıcak pembe, kırmızıdan daha açık |

## Renk Körü / Gri Ton Kontrolü
Koyu-orta-açık parlaklık sıralaması: Mürdüm (`0.08`) < Kobalt (`0.11`) < Orman (`0.14`) < Kiremit (`0.16`) < Gül (`0.25`) < Turuncu (`0.27`) < Camgöbeği (`0.30`) < Sarı (`0.50`). Koyu temada tüp içi yarı saydam dolgu sayesinde tüm toplar zeminden ayrılır.
