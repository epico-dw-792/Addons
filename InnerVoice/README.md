# Inner Voice (İç Ses)

Karakterinin aklından geçenleri **sadece senin** sohbet pencerene yazar. Hiçbir şey kanala, gruba ya da
başka bir oyuncuya gitmez; bu satırları yalnızca sen görürsün.

```
Elaria thinks: I dreamed of owls in the branches of Teldrassil, calling softly to the moon.
```

Cümleler basit İngilizce ama fantastik havada. Her ırkın kendi ağzı ve kendi lore'u var: insan Işık'a
dua eder ve Lordaeron'un düşüşünü rüyasında görür; cüce Thunderbrew'u özler; gnome Gnomeregan'ın
radyasyonunu unutamaz; gece elfi Elune'a ve ay ışığına bağlıdır; ork esir kamplarını hatırlar;
trol "mon" diye konuşur; tauren An'she ve Mu'sha der; Forsaken ise **hiç uyumaz**. Toplamda 580'e yakın
cümle var. Bir cümle, o havuzdaki bütün cümleler bir kez söylenmeden tekrar gelmez ve bu sıra
oturumlar arasında da hatırlanır.

## Ne zaman konuşur
| Ne oldu | Ne düşünür |
|---|---|
| **Oyuna girince** (en az 20 dakika ara verdiysen) | Handa ya da şehirde çıktıysan iyi uyumuşsundur. Dışarıda çıktıysan uyku tutmamış, kâbus görmüşsündür. Zindanda karanlık, hayaletken soğuk ve gri bir uyanış olur. |
| Oyuna girince (2–20 dakika ara) | Kısa bir mola cümlesi. `/reload` ise hiçbir şey demez. |
| İlk kez oyuna giren 1. seviye karakter | Irkının başlangıç bölgesine göre bir "ilk adım" cümlesi |
| Tek seviye atlama | Güçleniyorum cümlesi |
| Çift seviye atlama | Sınıfına göre "eğitmenime gitmeliyim" cümlesi (10'dan önce şehir adı geçmez, çünkü o zaman eğitmen köyündedir) |
| Eğitmen bekliyorken ırkının başkentine girmek | "Buradayken eğitmenime uğramalıyım" hatırlatması. Sınıf eğitmeni penceresini açınca hatırlatma biter; meslek eğitmenleri saymaz. |
| 10. ve 60. seviye | Özel dönüm noktası cümleleri |
| 40. ve 60. seviye | Binek düşüncesi, bir kez. Irkına göre yer adı verir; paladin ve warlock kendi çağrılan bineğini düşünür. |
| Savaşta canın %25'in altına inince | Çaresiz bir düşünce (90 saniyede en çok bir kez) |
| Zırh sarıya/kırmızıya dönünce | "Bir demirciye gitmeliyim" |
| Kafatası seviyeli bir düşmanı hedef alınca | "Ondan uzak durmalıyım" (zindanlarda susar) |
| Uçuştan inince | Bacaklarım tutulmuş gibi cümleler |
| Şafak (06:00) ve alacakaranlık (20:00) | Gökyüzünün saatine göre, zindan dışındayken: ComfyAtmosphere bilgisayar saatini ya da sabit bir saati gösteriyorsa onun saati, yoksa sunucu saati |
| Ölüm ve diriliş | Son düşünce, sonra rahatlama. Sadece hayalet olunca "dirildim" demez. |
| **Yoldaş (1.1)**: yeni bir pet ilk kez gelince | Yeni dostla ilgili bir cümle (kurulumda zaten olan pet için söylenmez) |
| Petin canı savaşta %30'un altına inince | "Dayan, {pet}!" gibi (2 dakikada bir) |
| Pet ölünce / Revive Pet ile kalkınca | Üzüntü, sonra rahatlama |
| Pet mutsuz (kırmızı) olunca | "Ona bir öğün borçluyum" gibi (10 dakikada bir) |
| Avcının mühimmatı 100'ün altına inince / bitince | Birer kez; yeniden dolana kadar tekrar söylenmez |

Seviye, eğitmen, zırh, uçuş ve gökyüzü düşünceleri savaş bitene kadar bekler. Uçuş sırasında da
beklerler, çünkü CinematicTravel uçuşta sohbeti gizliyor. İki düşünce arasında en az 2,5 saniye olur.

## Maceracı Günlüğü ile birlikte
Uyanma düşüncesi o günün günlük sayfasının ilk cümlesi olur. Günlük kurulu değilse Inner Voice
tek başına çalışır.

## Komutlar
| Komut | Ne yapar |
|---|---|
| `/iv` ya da `/innervoice` | Ayarlar ve yardım |
| `/iv on` / `off` | Bütün düşünceleri aç/kapat |
| `/iv name` | Başta "Elaria thinks:" yazsın mı |
| `/iv screen` | Düşünce ayrıca ekranın ortasının altında altyazı gibi görünsün (varsayılan kapalı) |
| `/iv level`, `trainer`, `lowhp`, `armor`, `skull`, `flight`, `sky`, `death` | O tür düşünceyi aç/kapat (sonuna `on`/`off` da yazabilirsin) |
| `/iv again` | Bugünkü uyanma düşüncesini tekrar yazar |
| `/iv test [tür]` | Örnek bir düşünce. Türler: wakeRested, wakeRough, nap, trainer, skull, landing, dawn… |
| `/iv reset` | Cümle sırasını yeniden karıştırır |

Ayarlar ve cümle sırası karakter başına tutulur (`InnerVoiceDB`).

## Diğer addon'larla uyumu
- **ChatTimer:** sohbet satırları 15 saniyede solduğu için düşünceler de 15 saniye görünür kalır, sonra
  kaybolur; fare tekerleğiyle yukarı kaydırınca geri gelir.
- **HideErrorFrame:** ekrandaki kırmızı hata çerçevesini gizliyor. Bu yüzden `/iv screen` o çerçeveyi
  kullanmaz, kendi küçük yazı çerçevesini (InnerVoiceScreen) kullanır. ZoneIntro (ekran ortası),
  ElegantSubZones ve NewLevelFrame (üst taraf) ile üst üste binmemesi için ortanın 200 piksel altına konur.
- **CinematicTravel:** iniş düşüncesi, CinematicTravel arayüzü geri getirdikten sonra yazılır.
- **NewLevelFrame, ZoneIntro:** onların gösterisi bitsin diye seviye ve şehir düşünceleri birkaç saniye
  sonra gelir.
- **ComfyAtmosphere:** şafak ve alacakaranlık için DLL'in `comfyTimeShown` değeri okunur (yalnızca okunur; 1.2).
- Hiçbir oyun işlevini sarmaz ya da değiştirmez, sadece olayları dinler.

## Bu kurulumda yapılan değişiklikler
- 1.1: Yoldaş düşünceleri (yukarıdaki tablo). `{pet}` petin adıyla doldurulur; gece elfi için Elune'lu birkaç satır var.
  Kapatmak için `/iv companion off`. Denemek için `/iv test petHungry` gibi.
- İlk sürüm (1.0), bu kurulum için yazıldı.

## 11 Aralık 2026 incelemesi
- **Şafak ve alacakaranlık gökyüzüyle aynı saatte (1.2):** Bu düşünceler hep sunucu saatine bakıyordu. ComfyAtmosphere
  (comfyatmos.dll) gökyüzünü bilgisayarın saatine ya da sabit bir saate göre gösterebiliyor; 10 Aralık kayıtlarına göre senin ayarında bilgisayar
  saati açık. O zaman "güneş doğuyor" düşüncesi gökyüzü gece iken gelebiliyordu. Artık Inner Voice, DLL'in yazdığı
  `comfyTimeShown` değerini okur: bilgisayar saatinde o saat, sabit saatte o sabit saat (gökyüzü kıpırdamadığı için şafak
  ve alacakaranlık düşüncesi gelmez), sunucu saatinde ya da DLL yoksa eskisi gibi sunucu saati kullanılır. Değer sadece
  okunur, hiçbir şey değiştirilmez; DLL yoksa bir kez sorulur, sonra hiç sorulmaz.

## 12 Aralık 2026 (1.3)
- Ortam düşünceleri (iniş, şafak, alacakaranlık ...) artık bir NPC ile konuşurken de bekliyor. ImmersiveDialogUI
  konuşma boyunca sohbet penceresini gizliyor; o sırada yazılan düşünce görülmüyordu. Savaşta ve uçuşta zaten
  bekliyordu; konuşma bitince düşünce gelir.
