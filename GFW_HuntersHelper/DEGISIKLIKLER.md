# Fizzwidget Hunter's Helper – Bu kurulumda yapılan değişiklikler

Orijinal açıklama `README.md` ve `readme.txt` dosyalarındadır. Ayarlar (`FHH_Config`, `FHH_AbilityInfo`,
`FHH_NewInfo`) aynı biçimde kalır.

## Hata düzeltmeleri (HuntersHelper.lua)
- Yeni bir evcil hayvan yeteneği öğrenilince ("You have learned a new spell: Bite (Rank 3)") öğrenilen
  yetenek listesi siliniyor ve okunamayan "Ad Rütbe" metinleriyle dolduruluyordu. Artık Beast Training
  taramasıyla aynı yapı (`[yetenek] = {rütbeler}`) kullanılıyor; eski biçimde kalmış metin girdileri temizleniyor.
- Beast Training taraması rütbeyi tek haneyle okuyordu ("Rank 10" → 1). Düzeltildi.
- `/hh findall <yetenek> <rütbe>` hiç çalışmıyordu (tanımsız genel `cmd` okunuyordu); artık tüm bölgeleri listeler.
- Beast Lore satırı çözülemediğinde hata mesajı tanımsız `critter` değişkeni yüzünden kendisi hata veriyordu.
- `PLAYER_ENTERING_WORLD` her yükleme ekranında yeniden işleniyordu; artık yalnızca ilkinde.

## Diğer eklentilerle uyum
- Canavar ipucuna satır eklendikten sonra `GameTooltip` boyutu elle (+14 piksel yükseklik/genişlik)
  ayarlanıyordu. Artık görünürse `GameTooltip:Show()` ile ipucu kendini ölçüyor (ShaguTweaks ve diğer
  ipucu yazı tipleri/görünümleriyle doğru boyut).
- Ortak kütüphane GFWTable, GFW_FeedOMatic'teki v6 ile aynı yapıldı (önceden v5; FeedOMatic önce yüklendiği
  için zaten v6 kullanılıyordu, şimdi iki kopya da aynı).

## Genel değişkenler
- Kaldırılan (sızıntı): `realClass`, `_`, `spellID` (AtlasLoot da `spellID` kullanıyor), `numSteps` (GFWZones).
- Eklenen: yok. `/hh` ve `/huntershelper` komutları, genel fonksiyonlar ve SavedVariables değişmedi.

## Değişmeyenler
- Varsayılan olarak canavar ipuçlarında yetenek bilgisi tüm sınıflarda gösterilir (orijinal davranış).
  Yalnızca avcıda göstermek için: `/hh onlyhunter`; tamamen kapatmak için: `/hh off`.
- Veri tabloları (canavarlar, bölgeler) orijinal 1.12 verisidir; Vanilla Plus'a özel canavarlar tablolarda yoksa
  ehlileştirildiklerinde eklenti bunları `FHH_NewInfo` içine kendisi kaydeder.
