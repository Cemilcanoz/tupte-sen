# Tema Paketi: Buz Mavisi Baskı (`icePrint`)

Serigrafi / riso baskı hissi veren serin buz mavisi zemin, derin lacivert mürekkep ve sıcak vermilyon vurgu.

## Yüzey ve Arayüz Renkleri

| Rol | Açık Tema | Koyu Tema | Not |
|---|---|---|---|
| `surface` (zemin) | `#E6EEF4` | `#0F1724` | Buz mavisi kâğıt / gece laciverti |
| `onSurface` (mürekkep) | `#14284B` | `#E6EEF4` | Kontrast ≥ 11:1 |
| `primary` (vurgu) | `#D83A2E` | `#FF6B5E` | Sıcak baskı kırmızısı |
| `onPrimary` | `#FFFFFF` | `#1B0B09` | ≥ 4.8:1 |
| `tubeStroke` | `#14284B` (%58 alfa) | `#E6EEF4` (%52 alfa) | Keskin baskı çizgisi |
| `tubeFill` | `#14284B` (%4 alfa) | `#E6EEF4` (%5 alfa) | Hafif mürekkep izi |

## 8 Top Rengi (Gri Ton Ayrışmalı)

| # | Ad | Hex | Göreli Parlaklık (yaklaşık L) | Açık / Koyu Zeminde Not |
|---|---|---|---|---|
| 0 | Vermilyon Kırmızı | `#D83A2E` | 0.17 (koyu-orta) | Tema vurgusuyla uyumlu |
| 1 | İndigo Lacivert | `#1E3F8A` | 0.06 (çok koyu) | En koyu soğuk ton |
| 2 | Deniz Yeşili | `#1B7F6E` | 0.18 (orta-koyu) | Soğuk yeşil |
| 3 | Limon Sarı | `#E8C52A` | 0.56 (çok açık) | Yüksek parlaklık |
| 4 | Erik Moru | `#7B3B96` | 0.11 (koyu) | Koyu mor |
| 5 | Mandalina | `#EC7A24` | 0.30 (orta-açık) | Sıcak parlak turuncu |
| 6 | Buz Turkuaz | `#49A6D8` | 0.36 (açık-orta) | Lacivertten net parlaklık farkı |
| 7 | Mercan Pembe | `#E66E8C` | 0.29 (orta) | Açık pembe |

## Renk Körü / Gri Ton Kontrolü
İndigo (`0.06`) < Erik (`0.11`) < Vermilyon (`0.17`) < Deniz Yeşili (`0.18`) < Mercan (`0.29`) < Mandalina (`0.30`) < Buz Turkuaz (`0.36`) < Limon Sarı (`0.56`). Koyu temada `#0F1724` üzerinde koyu tonların etrafına ince aydınlık tüp kenarlığı düşer.
