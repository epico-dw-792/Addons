# Pet Mood 1.0

Feed-O-Matic'in yerine geçen sade eklenti. **Peti hiç beslemez**, besleme senin işin.

## Ne yapar
- Pet çerçevesindeki mutluluk simgesi oyunun kendi simgesi: yeşil mutlu, sarı idare eder (content), kırmızı mutsuz.
  Üstüne gelince oyunun kendi ipucu çıkar (mutluluk, hasar yüzdesi, sadakat kazanıyor/kaybediyor).
- Pet Mood yalnızca bu simgeyi **yavaşça yanıp söndürür**, şu üç koşulun hepsi varken:
  1. pet mutlu değil (sarı ya da kırmızı; `/petmood red` ile yalnızca kırmızı),
  2. savaşta değilsin (savaşta besleyemezsin),
  3. pet zaten yemiyor (Feed Pet Effect yokken).
- Beslediğin anda durur; yemek bitince pet hâlâ yeşil değilse yeniden başlar.

## Komutlar
- `/petmood` ne durumda olduğunu yazar
- `/petmood on` / `off` yanıp sönme açık / kapalı
- `/petmood yellow` sarı ya da kırmızıyken (varsayılan)
- `/petmood red` yalnızca kırmızıyken
- `/petmood test` simge birkaç saniye yanıp söner (görmek için)

## Kurulum
1. `GFW_FeedOMatic` klasörünü sil (Pet Mood onun yerine geçiyor).
2. `PetMood` klasörünü `Interface\AddOns` içine koy.

## Not
- Sade Ekran savaş dışında pet çerçevesini gizliyor; simge o sırada ancak arayüz görünürken (Alt vb.) görülür.
  "Pet mutsuzken pet çerçevesini göster" Sade Ekran'ın akıllı gösterme işinde.
- Feed-O-Matic'in yemek ipucu satırları ("pet bunu yer") ve simgeye tıklayınca besleme artık yok.
- Genel adlar: `PetMood_Config`, `PetMoodFrame`, `PetMoodTip`, `/petmood`. Yalnızca `PetFrameHappiness`'in
  saydamlığını değiştirir; durunca 1'e döndürür.
