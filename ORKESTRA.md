# Orkestratör rehberi — Cemil

Kod yazmak senin işin değil. Senin işin: **herkes bir şey üzerinde çalışıyor mu, takılan var mı, birleşen şey çalışıyor mu.**

## Claude'una vereceğin cümleler
- Durum: "GitHub'daki açık PR'ları, Issue'ları ve dalları listele; kim neyi bitirdi, ne açıkta, kısaca söyle." (`gh pr list`, `gh issue list`)
- İnceleme: "PR #N'i incele: CLAUDE.md'deki Play politikası kurallarını ihlal ediyor mu, başkasının klasörüne dokunmuş mu, `flutter analyze` ve `flutter test` geçiyor mu?" → sorun yoksa "birleştir".
- Yeniden dağıtım: "Issue #1'in assignee'sini X yap ve yorum yaz."
- Telefonda deneme: "main'i çek, `flutter run` ile bağlı telefonda çalıştır." (Flutter senin bilgisayarında yoksa Serdar'dan APK iste.)

## PR kontrol seviyeleri (ajan öz puanına göre)
Her PR'ın sonunda `PUAN: N/10` ve `KONTROL:` satırı var (hook zorunlu kılıyor). Claude'una: "Açık PR'ların PUAN ve KONTROL satırlarını listele, her birine uygun `kontrol-*` etiketini ekle."
| KONTROL | Sen ne yaparsın |
|---|---|
| `hafif` (9–10) | Hızlı oku, test yeşilse birleştir. **Her 3 hafif PR'dan birini rastgele derin kontrol et** — puan şişiriliyor mu? |
| `normal` (7–8) | Claude'a `/code-review` ya da Carbon'a incelet; bulgu yoksa birleştir |
| `derin` (5–6) | İki kişi okur + Carbon + main'e çekip telefonda dene |
| taslak (0–4) | Birleştirme; sahibine eksik listesini geri ver |
Puan şişirildiği anlaşılırsa (ör. "test geçti" yazıp test yok): PR'ı geri çevir, ajanın sahibine söyle, o kişinin sonraki PR'ları bir seviye derin incelenir.

## Durum turu (her 1–1,5 saat, ekip grubunda)
Herkes üç satır yazar: **bitti / şu an / takıldım mı**. 20 dakikadan uzun takılan varsa:
1. Görevi küçült (ör. animasyonu sonraya bırak).
2. Boşta biri varsa yardıma ver ya da görevi ona devret.

## Karar kuralları (tartışma uzarsa)
- Bu gece: **çalışan basit oyun > güzel ama yarım oyun.** Animasyon, ses, efekt en sona.
- Politika şüphesi varsa: o özelliği çıkar (`CLAUDE.md` › Play politikası).
- Ortak dosya çakışması: önce birleşen kazanır, ikinci kişi rebase eder.

## Gecenin bitiş kontrolü
- [ ] main'de oyun telefonda açılıyor, 10 seviye oynanıyor, foto modu çalışıyor
- [ ] Serdar AAB'yi kapalı teste yükledi, incelemeye gönderdi
- [ ] 12+ testçi Google Grubunda
- [ ] Mağaza sayfası (görseller + metinler) dolu
