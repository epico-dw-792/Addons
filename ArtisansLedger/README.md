# Artisan's Ledger (Zanaatkârın Defteri)

Mesleklerin, becerilerin (silah, zırh, dil) ve itibarın tek bir açık kitapta. Blizzard'ın meslek
penceresinin, karakter penceresindeki Skills ve Reputation sekmelerinin yerine geçer.

Görünüşü **Folio**'dan (Innkeeper Rumors ile aynı): koyu metal çerçeve, sol üstte altın halkada
sekmeye göre değişen resim (açık mesleğin resmi, sınıfının resmi, tarafının sancağı), metal başlık
çubuğunda sekmenin adı, kırmızı X, alttan sarkan sekmeler; içeride büyü kitabının iki sayfası,
ortada kurdele, üstte ahşap şerit (arama, filtre, sayılar, açık mesleğin rütbe çubuğu).

Kitabın altında üç sekme var: **Professions · Skills · Reputation**.

## Tuşlar
| Tuş | Ne açar |
|---|---|
| **K** | Skills sekmesi (karakter penceresinin Skills sekmesi de buraya gelir) |
| **U** | Reputation sekmesi (karakter penceresinin Reputation sekmesi de buraya gelir) |
| **Shift+K** | Professions sekmesi (tuş boşsa ve mesleklere kendin tuş vermediysen) |
| Bir mesleği açmak | Büyü kitabından Tailoring, Cooking, Enchanting... ya da kitaptan *Open* |
| Ctrl + fare tekerleği | Kitabı büyütür/küçültür (yeri ve boyu hatırlanır) |
| Esc | Kitabı kapatır |

Esc > Key Bindings > *Artisan's Ledger* altında üç sekmeye de istediğin tuşu verebilirsin.
Shift+K sadece o oturum için verilir; kayıtlı tuşlarına dokunulmaz. Kalıcı olsun istersen Key
Bindings'te kendin ata.

## Professions
- **Bir meslek açıkken:** solda tarifler, oyunun başlıklarıyla (Bags, Cloth...). Başlığa tıklayınca
  katlanır, katlı başlıklar hatırlanır. Tarifin rengi ne kadar beceri vereceğini söyler (turuncu: her
  seferinde, sarı: çoğu zaman, yeşil: arada bir, gri: artık vermez); kâğıtta okunsun diye renkler
  koyulaştırıldı. Yanındaki **[2]** elindeki malzemeyle kaç tane yapabileceğin.
- **Sağ sayfa:** tarifin ikonu (üstüne gelince eşyanın bilgisi, Shift+tık sohbete link), kaç tane
  çıktığı, bekleme süresi, gereken alet (yoksa kırmızı), açıklama, malzemeler. Her malzemede
  *"You have 1 of 2, 1 more needed"*; eksik olan kırmızı ve soluk ikonlu.
- **Düğmeler:** `-` `[1]` `+` kaç tane, *Create*, *Create All*, *Your Trades* (mesleği kapatıp
  listene döner). Enchanting'de *Enchant*.
- **Filter:** *I have the reagents* (yapabildiklerin) ve *It still teaches me* (gri olmayanlar).
  Hatırlanır.
- Arama kutusu tarif adlarında arar. Çanta değiştikçe sayılar kendiliğinden yenilenir.
- **Açık meslek yokken:** yeni arayüzün meslek kitabı gibi iki sayfaya yayılan şeritler. Solda iki
  mesleğin: amblemi (bakır halkada resmi), adı, rütbesi ("Journeyman Tailoring"), çubuğu ve onu açan
  büyüler (Tailoring; Enchanting'de Disenchant da; Mining'de Smelting ve Find Minerals). Sağda
  ikincil beceriler: Cooking (Basic Campfire ile), Fishing, First Aid; öğrenmediysen nereden
  öğreneceğin yazar. Amblem ya da büyü düğmesi o mesleği açar.
- Diğer sekmelere geçince açık meslek kapanmaz; geri dönünce yerinde durur. Kitabı kapatınca kapanır.
- Hunter'ın **Beast Training** penceresi Blizzard'ın kendi penceresi olarak kalır.

## Skills
Silah becerileri, sınıf becerileri, meslekler, ikincil meslekler, zırhlar, diller; her birinin
yanında küçük resmi (kılıç, yay, zırh...). Sağ sayfada resmi altın çerçevede. Yanında rütbe /
üst sınır ve ekipmandan gelen bonus (**40 / 45 +5**); tavana ulaşmış olanlar altın rengi. Sağ sayfada
bar, açıklama ve kısa bir not. Meslekler için *Open* ve *Unlearn* (oyunun kendi onay sorusuyla).

## Reputation
Her fraksiyonun yanında durumun (Friendly, Honored...) kendi renginde. Sağ sayfada bar, bir sonraki
seviyeye ne kadar kaldığı, açıklama. Düğmeler: *Watch* (deneyim barının altında izle; izlediğin `*` ile
işaretli), *At War / Make Peace* (savaşılabilen fraksiyonlarda), *Inactive / Active*.

## Komutlar
| Komut | Ne yapar |
|---|---|
| `/ledger` | Professions sekmesi |
| `/ledger skills`, `/ledger rep` | Diğer sekmeler |
| `/ledger classic` | Blizzard'ın kendi pencerelerine döner (meslek, K, U). Tekrar yazınca deftere döner. |
| `/ledger key` | Shift+K'yı mesleklere vermeyi açar/kapatır |
| `/ledger reset` | Yer, boyut ve katlanmış başlıklar sıfırlanır |

## Diğer addon'larla uyumu
- **Innkeeper Rumors:** aynı anda tek kitap açık durur; biri açılınca diğeri kapanır. İkisi de
  DIALOG katmanında, WIIIUI'nin sohbet pencerelerinin üstünde.
- Blizzard'ın meslek pencereleri yerine geçerken onların fonksiyonlarını zincirler, silmez.
  `/ledger classic` her şeyi eski haline getirir.
- K ve U için `ToggleCharacter` zincirlenir; karakter penceresinin diğer sekmeleri (Character, Pet,
  Honor) Blizzard'da kalır.
- Ayarlar karakter başına: `ArtisansLedgerDB`.

## Kurulum
Folio'yu da kur (zip'te var). Yeni addon ve yeni dokular olduğu için **oyunu tamamen kapatıp
açman gerekir**; `/reload` yetmez.

## Sürümler
**1.1.3** - Skills sekmesindeki *Unlearn* onayı kitabın arkasında kalmıyor (bkz. DEGISIKLIKLER.md).

**1.1.2** - Meslek şeritleri temizlendi (yuvarlak köşeler, kenar, gölge); amblemler ince altın
halkada. Bütün yuvarlak resimler aynı boyda. Tarif ve beceri sayfasındaki büyük ikon altın
çerçevenin içine tam oturuyor. Listelerdeki başlıklar (Class Skills, Weapon Skills, Bags...) ince
bir şeridin üstünde.

**1.1.1** - Halkadaki resim ile sayfa başlıklarındaki resim her sekmede aynı (Professions: deri
kitap, açık meslek: o mesleğin yuvarlak resmi, Skills: sınıfın resmi, Reputation: sancak). Şeritlerdeki
amblemler de mesleğin aynı yuvarlak resmi. Büyük ikonların altın çerçevesi ikona oturuyor. Ortadaki
kurdele düzgün (Folio 1.1).

**1.1** - Folio görünüşü (metal çerçeve, portre, sarkan sekmeler, büyü kitabı sayfaları, kırmızı
düğmeler, ince kaydırma çubukları). Meslek özeti şerit şerit, amblem ve büyü düğmeleriyle. Açık
mesleğin rütbe çubuğu ahşap şeritte. Becerilerde küçük resimler. Kitap 1000x560.

**1.0** - İlk sürüm: Professions, Skills ve Reputation tek kitapta.
