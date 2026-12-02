# Veri güvenliği formu cevapları

- Uygulamanız gerekli kullanıcı verisi türlerinden herhangi birini topluyor veya paylaşıyor mu? → **Hayır**

Gerekçe (kendi kontrolümüz için):
- Uygulamada ağ erişimi yok (release'te INTERNET izni yok).
- Kullanıcının seçtiği fotoğraflar yalnız cihazda, uygulama klasöründe işlenir; geliştiriciye veya üçüncü tarafa iletilmez. Google tanımına göre cihazdan çıkmayan veri "toplanan veri" sayılmaz.
- Analitik, reklam, crash SDK'sı yok.

⚠️ Bu cevaplar yalnız yukarıdakiler doğru kaldıkça geçerli. Yeni paket eklenirse (özellikle Firebase/AdMob) form güncellenmeli.
