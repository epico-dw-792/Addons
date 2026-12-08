# Bag Sorter

Çantalardaki eşyaları türüne göre belirli çantalara taşıyan küçük bir eklenti.

## Ne yapar?

Sıralama başlatıldığında eşyalar şu kurala göre yerleştirilir:

| Eşya | Hedef |
|---|---|
| Görev eşyası (ipucunda "Quest Item" yazan) | 2. çanta |
| Gri (değersiz) eşya | Sırt çantası (0) |
| Zırh ve silah | 1. çanta |
| Ticaret malzemesi (Trade Goods) | 3. çanta |
| Diğer her şey | Olduğu yerde kalır |

- Sadece sırt çantası ve 1–3. çantalar sıralanır. **4. çanta (en soldaki) ve anahtarlık sıralamaya
  katılmaz**, serbest çanta olarak kalır.
- Ok kılıfı, mermi kesesi, ruh / bitki / büyü çantası gibi **özel çantalar atlanır**: içlerindeki eşyalara
  dokunulmaz, içlerine de eşya taşınmaz. Örneğin 3. çanta bir ok kılıfıysa ticaret malzemeleri yerinde kalır.
- Eşyalar 0,25 saniyede bir taşınır; bitince sohbete "Bag sorting complete!" yazar.
- Eşya türleri İngilizce istemci adlarıyla tanınır (enUS istemci).

## Kullanım

- **Minimap düğmesi** (çanta simgesi): sol tık = sırala. Sağ tuşla basılı tutup sürükleyerek taşınır
  (MinimapButtonFrame düğmeyi topladıysa sürükleme MBF içinde kapalıdır).
- **Tuş ataması**: Tuş Atamaları menüsünde "Bag Sorter → Sort Bags".
- Savaş sırasında başlatılırsa (ya da sıralama sürerken savaşa girilirse) savaş bitene kadar bekler.
- Elinizde (imleçte) bir eşya tutuyorsanız bırakmanızı bekler, eşyanızı geri atmaz.

## Diğer eklentilerle birlikte

- **WIIIUI** çanta pencerelerinin yerini değiştirir; Bag Sorter pencerelere dokunmaz, sadece eşyaları
  taşır ve bitince açık çanta pencerelerini yeniler. Çakışma yok.
- **ShaguTweaks / ShaguTweaks-extras / ShaguTweaks-mods** çanta modülleri (arama, boş yuva sayacı,
  eşya renkleri) sadece görünümü etkiler; birlikte çalışır.
- **SimpleLoot** her çanta değişiminde simge araması yapar (sadece bekleyen mesaj varsa); sorun değil.
- **MinimapButtonFrame** minimap düğmesini (`TBS_MinimapButton`) kendi çerçevesine toplar.
  Minimap'te kalsın istiyorsanız üstüne gelip `/mbf remove` yazın.

## Bu kurulumda yapılan değişiklikler

- **Tuş ataması çalışmıyordu**: `Bindings.xml` var olmayan `TBS_StartSorting()` fonksiyonunu
  çağırıyordu (her basışta Lua hatası). Fonksiyon eklendi; tuş atamaları menüsü için
  `BINDING_HEADER_BAGSORTER` / `BINDING_NAME_BAGSORTER_SORT` adları tanımlandı.
- **Sonsuz döngü düzeltildi**: hedef çanta özel bir çanta olduğunda (ör. 3. çanta ok kılıfı) eşya
  oraya giremiyor, sıralama aynı taşımayı 0,25 sn'de bir sonsuza dek deniyor ve hiç bitmiyordu.
  Artık özel çantalar atlanıyor; ayrıca reddedilen bir taşıma en fazla 3 kez denenir ve bir sıralama
  en fazla 200 adım sürer. Kilitli (sunucu onayı bekleyen) eşyalar için en fazla ~5 sn beklenir.
- **Görev eşyası tanıma düzeltildi**: gizli ipucu tarayıcısının sahibi ilk gizlenmeden sonra
  kayboluyordu, sonraki taramalar boş dönüyordu. Artık her taramadan önce sahibi atanıyor;
  "Quest Item" metni oyunun kendi `ITEM_BIND_QUEST` metninden alınıyor.
- **Performans**: her adımda her eşya için ipucu taranıyordu; artık her eşya türü sıralama başına
  bir kez taranıyor. Sıralama yapılmıyorken arka plan motoru tamamen duruyor.
- Savaşta sıralama duraklar; imleçte eşya tutarken eşyanız geri atılmaz.
