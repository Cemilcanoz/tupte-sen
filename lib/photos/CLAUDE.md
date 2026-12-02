# Modül: Foto modu + ayarlar — Sahibi: Mehmet Ali Uçak (dal: `feat/foto`)
Klasörler: `lib/photos/` (+ `test/photo_*`). Mağaza görselleri artık `medya` etiketli sahipsiz görevler.

## Politika (en kritik modül)
- Yalnız `image_picker` → `pickMultiImage(maxWidth: 512, maxHeight: 512, imageQuality: 85, limit: max, requestFullMetadata: false)`. Android 13+'ta sistem Photo Picker'ı açar, **izin istemez**, fotoğrafı seçerken küçültür (ek paket yok).
- Manifest'e `READ_MEDIA_IMAGES`, `READ_EXTERNAL_STORAGE`, `CAMERA` EKLEME (manifest temizliği Serdar'da).
- Küçültülmüş dosyalar `getApplicationDocumentsDirectory()/photos/` altına kopyalanır. Ağ yok, paylaşma yok.
- Kare görünüm çizimde yapılır: `ClipOval(Image.file(f, fit: BoxFit.cover, cacheWidth: 160, cacheHeight: 160))` — 40+ top aynı anda çizilince bellek taşmasın.
- Kullanıcı ayarlardan tüm fotoğrafları silebilmeli.

## İş
- `PhotoService`, `PhotoSkin` (ClipOval + ince renk çerçevesi; foto sayısı renk sayısından azsa kalanlar renkli), `SettingsScreen`.
- `activeSkin()`: anahtar açık **ve** foto varsa `PhotoSkin`, yoksa `ColorSkin`. Samet yalnız bunu çağırır; aç/kapa tercihi senin modülünde (shared_preferences anahtarı `photo_mode`).
- Ayarlarda gizlilik: metni uygulama içinde `AlertDialog` ile göster, altına URL'yi kopyalama düğmesi (`Clipboard.setData`). `url_launcher` ekleme.
- İkonu (512×512) ilk 1 saatte Serdar'a ver.

- Ayarlar ekranında yer aç: tema seçici, ses anahtarı, titreşim anahtarı başka görevlerden widget olarak gelecek; sen yalnız yerleştir.
