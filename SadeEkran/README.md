# Sade Ekran (WIIIUI için)

Savaş dışındayken WIIIUI'nin alt konsolunu yavaşça gizler, dünyayı ekranda yalnız bırakır.
Neyin hep görünür kalacağını `/sade keep` ile sen seçersin. Hiçbir şey yerinden oynamaz, WIIIUI
neyi nereye koyduysa orada durur. Sohbet pencerelerine dokunmaz; onları ChatTimer yönetiyor.

## Ne kalır: `/sade keep`
| Seçim | Hep görünür kalan |
|---|---|
| `character` (varsayılan) | Minimap çerçevesi ve düğmeleriyle birlikte **portre paneli**: 3B portre, can ve mana, ad, seviye ve XP çubuğu, silah hasarları, zırh, mermi (ammo), dinlenme/saldırı/PvP simgeleri |
| `frame` | Minimap, çerçevesi, yanındaki düğmeler (hearthstone vb.) ve kenar simgeleri |
| `map` | Sadece kare minimap (içindeki pfQuest işaretleri ve varsa bölge adı) |

Değiştirince `/reload` gerekir. Sohbet, grup çerçeveleri ve büyü çubuğu her seçimde görünür kalır.

## Neler kaybolur
- Aksiyon ızgarası ve üstündeki sarmaşık şeridi ile siyah arka planı, envanter yuvaları ve sağ bölüm
  (portre paneli kalıyorsa köşesindeki yaprak ya da kafatası bütün kalır, aşağıya bak)
- Aksiyon çubukları (ana çubuk ve MultiBar'lar), duruş ve form çubuğu, evcil hayvan çubuğu ve çerçevesi
- Çanta düğmeleri ve mikro menü düğmeleri, WIIIUI'nin ayar çarkı
- Buff simgeleri ve hedef çerçevesi (ikisi de ayarlanabilir)
- `frame` ve `map` seçimlerinde portre paneli; `map` seçiminde ayrıca minimap çerçevesi, ağacı,
  yanındaki düğmeler, kenar simgeleri (iz sürme, posta, savaş alanı sırası), MinimapButtonFrame'in
  kırmızı düğmesi ve paneli, minimap'te kalan eklenti düğmeleri

### İnce ayar
Bir parça kalsın ya da gitsin istersen fareyle üstüne gel ve yaz:
- `/sade keep`: o parça hep görünür kalır (`/reload` sonrası)
- `/sade add`: o parça da kaybolur (hemen)
- `/sade remove <ad>`: listeden çıkarır (`/reload` sonrası)

## Arayüz ne zaman geri gelir
- Savaş başlayınca (evcil hayvanın savaşa girmesi de sayılır)
- Bir şey hedef alınca (varsayılan olarak her hedef; `/sade target hostile` ile sadece düşmanlar)
- Büyü yaparken
- Canın %50'nin altına düşünce
- **Alt** tuşunu basılı tutunca
- Fareyle kaybolmuş bir parçanın üstüne gelince: aksiyon düğmeleri, ızgara, envanter, çantalar; `map`
  seçiminde XP çubuğu ve silah simgeleri gibi WIIIUI parçaları da. Haritanın kendisinin ve hep görünür
  olan parçaların üstüne gelmek arayüzü açmaz.
- Çantalar ya da büyü kitabı açıkken, imleçte bir eşya varken (çubuklara sürükleyebilmen için).
  Bu üçü InnkeeperRumors'un görev takipçisini getirmez; o gizli kalır.

Bunların hepsi bittikten 3 saniye sonra (`/sade delay` ile değişir) arayüz 1,5 saniyede kaybolur.

### Akıllı gösterme (1.0.8)
Arayüzün geri kalanı gizliyken şu parçalar kendiliğinden görünür:
- **Pet çerçevesi**: petin ölüyken, canı %50'nin altındayken (`/sade pethealth`) ya da mutlu değilken.
  Mutluluk sınırı Pet Mood'un ayarıyla aynı (`/petmood red` ise yalnızca kırmızıyken).
- **Buff simgeleri**: üstüne yeni bir buff ya da debuff gelince 6 saniye.
- **Görev takipçisi** (InnkeeperRumors): bir görev ilerleyince ("Wolf Pelt: 3/10", "... (Complete)") 6 saniye.

`/sade why` arayüzün (ya da bu parçaların) şu an neden göründüğünü söyler. `/sade reveal off` bunları kapatır.

## Komutlar
| Komut | Ne yapar |
|---|---|
| `/sade` | Ayarları ve yardımı gösterir |
| `/sade on` / `off` | Aç / kapat (kapalıyken arayüz hep görünür) |
| `/sade show` | Arayüzü sen tekrar kapatana kadar göster |
| `/sade alpha 0-1` | Kaybolmuş arayüzün saydamlığı (0 = tamamen gizli, 0.3 = hafif görünür) |
| `/sade delay <saniye>` | Kaybolmadan önceki bekleme |
| `/sade target any\|hostile\|none` | Hangi hedef arayüzü geri getirir |
| `/sade health <0-100>` | Bu can yüzdesinin altında arayüzü göster (0 = hiç) |
| `/sade key alt\|ctrl\|shift\|none` | Basılı tutunca arayüzü gösteren tuş |
| `/sade buffs on\|off` | Buff simgeleri de kaybolsun mu (/reload gerekir) |
| `/sade targetframe on\|off` | Hedef çerçevesi de kaybolsun mu (/reload gerekir) |
| `/sade keep character\|frame\|map` | Neyin hep görünür kalacağı (yukarıdaki tablo, /reload gerekir) |
| `/sade keep` | Farenin altındaki parçayı hep görünür tutar (/reload gerekir) |
| `/sade add` / `/sade add <Ad>` | Farenin altındaki (ya da adı verilen) parça da kaybolur |
| `/sade remove <Ad>` | Parçayı listeden çıkarır (/reload ile etkili olur) |
| `/sade list` | Kaybolan parçaların listesi (bir sorun olursa bana bunu gönder) |
| `/sade why` | Arayüz ve akıllı gösterilen parçalar şu an neden görünüyor |
| `/sade reveal on\|off` | Akıllı gösterme (pet çerçevesi, yeni buff, görev ilerlemesi) |
| `/sade pethealth <0-100>` | Pet canı bu yüzdenin altındayken pet çerçevesini göster (0 = hiç) |

Tuş atamaları (*Key Bindings → Sade Ekran*): "arayüzü şimdi göster/gizle" ve "Sade Ekran'ı aç/kapat".

## Diğer addon'larla uyumu
- **WIIIUI:** hiçbir şeyi taşımaz, yeniden bağlamaz, boyutlandırmaz; sadece saydamlık uygular.
  WIIIUI ya da başka bir addon bir parçanın saydamlığını değiştirirse o değer hatırlanır ve
  arayüz geri geldiğinde aynen uygulanır. WIIIUI yerleşimini yenilediğinde (AlignUI) yeni
  parçalar kendiliğinden bulunur.
- **ImmersiveDialogUI ve CinematicTravel:** diyalogda ve uçuşta arayüzü zaten onlar gizliyor;
  Sade Ekran bunlarla çakışmaz.
- **ShaguTweaks:** aksiyon çubuklarına kendi saydamlığını uygulayan modülleri açıksa, iki ayar
  çarpılarak uygulanır; çakışma olmaz.
- 3B portre modeli saydamlığı her zaman dinlemeyebildiği için, `frame` ve `map` seçimlerinde arayüz
  tamamen kaybolunca model gizlenir ve geri gelince yüz kamerasıyla yeniden gösterilir.
  `character` seçiminde portreye hiç dokunulmaz.

## Bu kurulumda yapılan değişiklikler
- 1.0: İlk sürüm, bu kurulum için yazıldı.
- 1.0.3: Yeni `/sade keep character|frame|map`. Varsayılan `character`: minimap çerçevesiyle birlikte
  portre paneli (can, mana, XP, silah, zırh, mermi) hep görünür. Fare kontrolü artık farenin altındaki
  parçaya bakıyor; boyutu olmayan WIIIUI parçalarının (XP çubuğu, silah simgeleri) üstüne gelince de
  arayüz geri geliyor. `/sade keep` (fareyle) ile istediğin parçayı görünür tutabilirsin.
  Eski `mapframe` ayarı `keep` oldu, eski komut da çalışır.
- 1.0.2: Gizlenince sadece kare minimap kalıyor: çerçeve ve ağaç sanatı, yanındaki düğmeler,
  kenar simgeleri ve minimap'teki eklenti düğmeleri de kayboluyor. pfQuest işaretleri haritada kalır.
  Eski `minimapbuttons` ayarı `mapframe` oldu (eski komut da çalışır); 1.0.1 ayarların otomatik taşınır.
  Yeni `/sade add` / `/sade remove`: gözüne takılan başka bir parçayı da gizleyebilirsin.
- 1.0.1: Oyuna girerken sürekli tekrarlanan `UIParent.lua:1390: attempt to call method
  'GetEffectiveScale'` hatası düzeltildi. Dinlenme, saldırı ve PvP simgeleri 1.12'de çerçeve değil
  doku (texture) olduğu için fareyle üstüne gelme kontrolü onlarda çöküyordu. Artık fare kontrolü yalnızca
  gerçek çerçevelerde yapılıyor; simgeler eskisi gibi solup geri geliyor.
- 1.0.8: Akıllı gösterme ve `/sade why` (yukarıda). Pet çerçevesi, buff simgeleri ve görev takipçisi
  gerektiğinde kendi başına görünür; arayüzün geri kalanı gizli kalır. Feed-O-Matic'in/Pet Mood'un pet
  simgesi artık pet sana ihtiyaç duyduğunda görülebiliyor.
- 1.0.7: Evcil hayvanın düğmeleri artık diğerleri gibi gizleniyor. Hayvan oyuna girdikten biraz sonra
  gelince (ya da yeni bir hayvan evcilleştirince) WIIIUI on düğmeyi oyunun evcil hayvan çubuğundan çıkarıp
  ekranın kendisine taşıyor. Sade Ekran onlara daha önce, çubuğun içindeyken bakmıştı; çubuk gizlendiği için
  onları ona bırakmış, dışarı çıkınca da hiç gizlememişti. Artık WIIIUI bunu yaptıktan sonra yeniden bakıyor.
- 1.0.6: InnkeeperRumors'un görev takipçisi için ayrı bir pay: `SadeEkran_GetFactor("quests")`.
  Çantalar (B), büyü kitabı, yetenek penceresi ya da imleçteki bir eşya çubukları geri getirir ama
  takipçiyi getirmez. Diğer sebepler (savaş, hedef, büyü, Alt, fare) ikisini birlikte getirir.
  `SadeEkran_GetFactor()` eskisi gibi çalışır.
- 1.0.5: ModernSpellBook'un yetenek penceresi (`ModernTalentTreeFrame`) açıkken de arayüz görünür kalır
  (büyü kitabı zaten tanınıyordu).
- 1.0.4: Diğer addon'lar için `SadeEkran_GetFactor()`: arayüzün o anki görünürlüğü (0-1).
  InnkeeperRumors'un görev takipçisi bununla arayüzle birlikte solar.

## 11 Aralık 2026 incelemesi
- 1.0.9: Portre kamerası kontrolü her karede kaybolan bütün parçalara (80 kadar) tek tek bakıyordu.
  Artık yalnızca 3B portre yeniden gösterilip yüz kamerasını beklerken bakıyor (`frame` ve `map` seçimleri).
- 1.0.9: Yeni parçaları arayan zamanlayıcı her karede çalışıyordu. Artık yalnızca bir arama beklerken
  (girişte, WIIIUI yerleşimi yenilenince, evcil hayvan gelince) çalışıyor.
- Görünüş ve davranış aynı; ikisi de küçük performans düzeltmesi.

## 12 Aralık 2026
- 1.0.10: Portre panelinin sağ üst köşesi artık kesik kalmıyor: Night Elf temasında yaprak,
  Undead temasında kafatası. Bu parça aslında aksiyon ızgarasının üstündeki şeridin sol ucu; şerit
  kaybolunca altındaki portre resminin düz kesilmiş kenarı görünüyordu. Şerit solarken Sade Ekran aynı
  parçayı tek başına, tam aynı yere çiziyor (`art\leaf_nightelf.tga`, `art\skull_undead.tga`: şeridin
  resmi, yalnızca o parça kalmış). Parça yalnızca arayüz solarken ya da gizliyken görünür; arayüz gelince
  şeridin kendisi kalır. Şeridin yerine ve boyuna bağlı olduğu için WIIIUI ölçeği (240-270) ne olursa
  olsun yerinde durur. Orc ve Human temalarında köşe zaten bütün, bir şey eklenmez. Portre de
  kayboluyorsa (`/sade keep frame` ya da `map`) hiçbir şey eklenmez.
  Yeni resim dosyaları olduğu için oyunu bir kez tamamen kapatıp açmak gerekir (`/reload` yetmez).
