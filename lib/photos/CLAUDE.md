# Modül: Foto modu + ayarlar — Sahibi: Mehmet Ali Uçak (dal: `feat/foto`)
Klasörler: `lib/photos/`, `store/` (+ `test/photo_*`).

## Politika (en kritik modül)
- Yalnız `image_picker` → `pickMultiImage(requestFullMetadata: false)`. Bu, Android 13+'ta sistem Photo Picker'ı açar ve **izin istemez**.
- Manifest'e `READ_MEDIA_IMAGES`, `READ_EXTERNAL_STORAGE`, `CAMERA` EKLEME. Ekleyen paket varsa `tools:node="remove"` ile kaldır.
- Fotoğraflar `getApplicationDocumentsDirectory()/photos/` altına küçültülmüş (ör. 256 px kare) kopyalanır. Ağ yok, paylaşma yok.
- Kullanıcı ayarlardan tüm fotoğrafları silebilmeli.

## İş
- `PhotoService`, `PhotoSkin` (ClipOval + ince renk çerçevesi; foto sayısı renk sayısından azsa kalanlar renkli), `SettingsScreen`.
- Ayarlarda gizlilik politikası linki: https://cemilcanoz.github.io/tupte-sen/

## store/
Bkz. `store/README.md`. Görsellerde marka/karakter/telifli içerik yok.
