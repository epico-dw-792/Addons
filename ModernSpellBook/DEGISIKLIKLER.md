# ModernSpellBook – Vanilla+ sürümü (1.5.5-VP)

Kaynak: https://github.com/vegeta1k95/ModernSpellBook (1.5.4-TW, Turtle WoW için). Modern, iki
sayfalı büyü kitabı ve üç ağacı yan yana gösteren modern yetenek penceresi.

## Neden çoğu kendiliğinden çalışıyor
- Yetenek ağaçları ezberden değil, oyunun kendisinden okunuyor (`GetTalentInfo`). Vanilla+ istemcisi
  (patch-3.MPQ) yeni ağaçları oyuna veriyor; V+ ağaçları da 7 sıra × 4 sütun, addon'un ızgarası buna
  uygun.
- Öğrenilmemiş büyüler eğitmenin listesinden okunuyor, yani V+'nın büyü listesi de kendiliğinden gelir
  (bir kez sınıf eğitmenine uğra).
- Turtle WoW'a özgü Mounts / Companions / Toys sekmeleri V+'da yok; addon bu sekmeler yokken onları
  zaten atlıyor.

## Bu kurulumda yapılan değişiklikler
- **Uzmanlık tanıtım metinleri V+'ya göre yeniden yazıldı** (`Talents/MSB_TalentTree.lua`,
  `SPEC_DESCRIPTIONS`, 27 uzmanlık). Örnekler: Survival artık yakın dövüş, Protection Paladin raid
  tankı (Second Wind), Retribution'da her Crusader Strike bir sonrakini hızlandırır, Enhancement DPS
  ya da tank, Disc/Holy Smite ile hasar verebilir, Prayer of Healing bütün gruba, Arcane'in Brilliance
  Aura'sı, Drain Soul kısa bir bitirici, Demonology'de petler tank olabilir, Moonkin Form daha erken,
  Cloak of Shadows 21 puanda, Adrenaline Rush korkuya bağışıklık, Blade Flurry 30 saniyede bir.
- **Pencere katmanı:** WIIIUI sohbet pencerelerini DIALOG katmanına koyuyor; büyü kitabı (HIGH) ve
  yetenek penceresi (HIGH) sohbetin altında kalabiliyordu. İkisi de DIALOG'a alındı (Innkeeper
  Rumors'un kitabı gibi). Blizzard'ın kapatma düğmesi kitabın üstünde kalsın diye seviyesi yükseltildi.
- `ModernSpellBook.toc`: sürüm `1.5.4-VP`.

## 1.5.5-VP
- **Eksik yetenekler:** Addon, oyunun verdiği her yeteneği çiziyor. Oyun bir yeteneğin yerini bilip
  adını veremiyorsa (yetenek tablosu büyü verisinden yeni), o yeteneği ne bu pencere ne de
  Blizzard'ınki gösterebilir. Pencere artık bunu altta yazıyor ("N talents are missing from your
  game's data"); `/msb check` her ağaç için ayrıntıyı veriyor. Çözüm oyunun dosyalarında: güncel
  `patch-3.MPQ` (vanillaplus.org) ve Data klasöründe onun üstüne yüklenen başka patch dosyası olmaması.
- **Oklar:** Yalnızca gerçek ön koşul okları çiziliyor; çıktığı yetenek ağaçta yoksa ok çizilmiyor
  (boşluktan başlayan oklar bitti). Yetenekler arasındaki süs çizgileri varsayılan olarak kapalı
  (ok sanılıyordu); ayarlardan (*Grid lines*) açılabilir.
- **Okunabilirlik:** Yetenek simgeleri büyüdü (30 → 38, önemli olanlar 34 → 42). Rütbe sayıları 9'dan
  12'ye çıktı, kenar çizgili; renkleri Blizzard'ınki gibi: puan verilebilir yeşil, dolu altın, kilitli
  gri. Birden çok rütbeli önemli yeteneklerde de sayı görünüyor. Ağaç başlıkları 17, kenar çizgili.
- **Boyut:** Büyü kitabı ve yetenek penceresi **Ctrl + fare tekerleği** ile büyüyüp küçülüyor (0.5–1.5,
  yeri ve boyu kaydediliyor). Sağ alt köşedeki boyutlandırma tutamacı artık görünüyor (eskiden
  görünmezdi) ve 1.2 yerine 1.5'e kadar büyütüyor. Tekerlek tek başına kitapta yine sayfa çeviriyor.

## Diğer addon'larla
- **SadeEkran 1.0.5:** Büyü kitabı zaten tanınıyordu (ModernSpellBook, Blizzard'ın `SpellBookFrame`'i
  içinde açılıyor); yeni yetenek penceresi (`ModernTalentTreeFrame`) de eklendi. İkisi açıkken
  arayüz solmaz, büyüleri eylem çubuklarına sürükleyebilirsin.
- **WIIIUI:** Kitap ve yetenek düğmeleri Blizzard'ın `ToggleSpellBook` / `ToggleTalentFrame`
  işlevlerini çağırıyor; ModernSpellBook bunları devraldığı için düğmeler ve P / N tuşları yeni
  pencereleri açar.
- **SuperAPI:** Blizzard büyü kitabındaki büyü numarası bilgisi yeni kitapta görünmez (küçük eksik).
- `/msb` komutunu başka bir addon kullanmıyor.

## Komutlar
- `/msb` – modern büyü kitabı ↔ Blizzard'ın eski kitabı.
- `/msb talents` – modern yetenek penceresi ↔ Blizzard'ın eski penceresi.
- `/msb rescan` – eğitmenden okunan büyü listesini siler (bir sonraki eğitmen ziyaretinde yeniden okunur).
- `/msb reset` – ayarları sıfırlar.
- `/msb check` – oyunun her yetenek ağacı için bildiği: gösterilen, adı olmayan, ön koşulu eksik yetenekler.
- Kitaptaki dişli simgesi: öğrenilmemiş büyüler, vurgular, yazı boyutu, açık/koyu yazı.
