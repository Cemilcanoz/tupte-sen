# İsteğe Bağlı Tema Paketleri (Issue #26)

`AppTheme` (`lib/core/app_theme.dart`) başlangıç olarak sade açık/koyu temayı kullanır. Bu klasör, kapalı test veya v1.1 sürecinde Ayarlar'daki tema seçiciye isteğe bağlı seçenek olarak eklenebilecek 4 görsel tema paletini içerir.

## Paketler
1. **[Adaçayı Kâğıt](adacayi-kagit.md)** — sakin kağıt dokusu hissi, yüksek enerjili vurgu.
2. **[Buz Mavisi Baskı](buz-mavisi-baski.md)** — riso/baskı estetiği, soğuk zemin + sıcak kırmızı vurgu.
3. **[Laboratuvar](laboratuvar.md)** — sıcak krem zemin, temiz cam tüp kontrastı.
4. **[Retro 70'ler](retro-70ler.md)** — hardal, kiremit ve zeytin tonlarıyla sıcak palet.

## Tasarım ve Erişilebilirlik Kuralları
- Her paket hem **Açık** hem **Koyu** karşılık tanımlar.
- Metinler (`onSurface` / `surface`) WCAG AA (≥ 4.5:1) kontrast sağlar.
- 8 top rengi yalnızca renk tonuna göre değil, **parlaklık (gri ton / L\*) basamaklarıyla da** ayrışır (renk körü modu `#8` yokken bile yan yana ayırt edilebilsin).
- Kod değişikliği bu görevde yoktur; beğenilen paletler `AppTheme` içine eklenebilir.
