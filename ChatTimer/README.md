# ChatTimer

Sohbet pencerelerindeki yazıların ekranda kalma süresini kısaltır.

## Ne yapar?

- Girişte (`PLAYER_LOGIN`) ChatFrame1–7 için yazıların görünür kalma süresini **15 saniye** yapar
  (Blizzard varsayılanı 120 saniye). Süre dolunca eski satırlar solar; fare tekerleğiyle yukarı
  kaydırınca geri gelir.
- Ayar ya da slash komutu yoktur. Süreyi değiştirmek için `core.lua` içindeki `15` sayısını değiştirin.
- İsmine rağmen sohbete **zaman damgası eklemez**.

## Diğer eklentilerle birlikte

- **WIIIUI** sohbet pencerelerini yerleştirir, katmanını DIALOG yapar ve fare tekerleğiyle kaydırmayı
  ayarlar; ChatTimer sadece solma süresini değiştirir, çakışma yok.
- **ShaguTweaks-extras / ShaguTweaks-mods "Chat Timestamps"** ve **"Chat History"** modülleri zaman
  damgası ve geçmiş ekler; ChatTimer'la aynı işi yapmazlar, birlikte kullanılabilir.
- Başka hiçbir eklenti sohbetin solma süresini değiştirmiyor.

## Bu kurulumda yapılan değişiklikler

Değişiklik yok (kod incelendi; doğru ve hafif).
