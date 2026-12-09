# ChatTimer

Sohbet pencerelerindeki yazıların ekranda kalma süresini ayarlar.

## Ne yapar?

- Girişte ChatFrame1–7 için yazıların görünür kalma süresini ayarlar. Varsayılan **15 saniye**
  (Blizzard'ın varsayılanı 120 saniye). Süre dolunca eski satırlar solar; fare tekerleğiyle yukarı
  kaydırınca geri gelir.
- Süreyi oyun içinden değiştirebilirsin; ayar kaydedilir ve bütün karakterlerinde geçerli olur.
- İsmine rağmen sohbete **zaman damgası eklemez**.

## Komutlar

| Komut | Ne yapar |
|---|---|
| `/chattime` ya da `/chattimer` | Şu anki süreyi ve yardımı gösterir |
| `/chattime delay <saniye>` | Satırların kaç saniye sonra solacağı (1–3600). Örnek: `/chattime delay 10` |
| `/chattime <saniye>` | Kısa yazım, aynı iş: `/chattime 10` |
| `/chattime reset` | 15 saniyeye döner |

Değişiklik hemen bütün sohbet pencerelerine uygulanır, `/reload` gerekmez.

## Diğer eklentilerle birlikte

- **WIIIUI** sohbet pencerelerini yerleştirir, katmanını DIALOG yapar ve fare tekerleğiyle kaydırmayı
  ayarlar; ChatTimer sadece solma süresini değiştirir, çakışma yok.
- **ShaguTweaks-extras / ShaguTweaks-mods "Chat Timestamps"** ve **"Chat History"** modülleri zaman
  damgası ve geçmiş ekler; ChatTimer'la aynı işi yapmazlar, birlikte kullanılabilir.
- **Inner Voice:** düşünceler de sohbet satırı olduğu için burada seçtiğin süre kadar görünür kalır.
- Başka hiçbir eklenti sohbetin solma süresini değiştirmiyor; `/chattime` komutunu ve `ChatTimerDB`
  adını kullanan başka eklenti yok.

## Bu kurulumda yapılan değişiklikler

- 1.1: `/chattime delay <saniye>` komutu eklendi; süre `ChatTimerDB` içinde kaydediliyor.
  Bozuk ya da aralık dışı bir kayıt 15 saniyeye döner. Pencere sayısı sabit 7 yerine oyunun
  `NUM_CHAT_WINDOWS` değerinden alınıyor (1.12'de o da 7).
