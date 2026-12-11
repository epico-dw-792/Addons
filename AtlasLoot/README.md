# AtlasLoot Enhanced for Vanilla+

AtlasLoot, zindan ve raid boss'larının, dünya boss'larının, setlerin, meslek tariflerinin, PvP ve itibar
ödüllerinin, dünya etkinliklerinin ve Vanilla Plus'a özel eşyaların **olası ganimetlerini** gösteren bir
ganimet tarayıcısıdır. Atlas yüklüyse Atlas penceresinin içinde çalışır; Atlas olmadan da kendi
penceresiyle tek başına kullanılabilir. Vanilla Plus'ta yeni (V+ simgesi) veya değiştirilmiş (dişli
simgesi) eşyalar ayrıca işaretlenir.

## Kullanım

- `/al` veya `/atlasloot` : Ganimet tarayıcısını açar.
- `/al options` : Seçenekler penceresi.
- `/al reset` : Minimap düğmesinin konumunu sıfırlar.
- `/al default` : Varsayılan ayarlara döner. **Dikkat:** QuickLook atamalarını ve dilek listesini
  (WishList) de temizler.
- `/newitem <eşya bağlantısı veya ID>;...` : Geliştirici aracı; verilen eşyalar için AtlasLoot tablo
  satırı üretip sohbet penceresine yazar.
- **Minimap düğmesi**: sol tık aç/kapa, orta tık seçenekler, sağ tıkla basılı tutup sürükleyerek taşıma.
- **Atlas içinde**: yanında çanta simgesi olan boss satırına tıklayınca o boss'un ganimeti haritanın
  üzerinde açılır; tekrar tıklayınca veya kapat düğmesiyle harita geri gelir. Alttaki panelde arama,
  dilek listesi ve QuickLook düğmeleri bulunur.
- **Eşyaya tıklama**: Shift+tık sohbete bağlantı (önbellekte olmayan eşyalar "SafeLinks" açıksa düz
  metin olarak), Ctrl+tık giyinme kabini, Alt+tık dilek listesine ekle/çıkar, sağ tık sunucudan eşya
  bilgisini sorgular (önbellekte olmayan eşyalarda 1.12 istemcisinde bağlantı kopması riski vardır;
  kırmızı çerçeve bunu gösterir).
- **Arama**: eşya adının bir kısmını yazın (Seçenekler > "Partial matching" ile tam eşleşme de
  seçilebilir). Aranan metin düz metin olarak aranır; parantez gibi karakterler sorun çıkarmaz.

Ayarlar karakter başına `AtlasLootCharDB` içinde, `/newitem` çıktısı `AtlasLootNewItemResults`
içinde saklanır.

## Bu kurulumdaki diğer eklentilerle ilişkisi

- **Atlas**: AtlasLoot, Atlas'ın `Atlas_Refresh`, `Atlas_OnShow` ve `AtlasScrollBar_Update`
  fonksiyonlarını kendi sürümleriyle değiştirir (bilinçli). Bu değişiklik artık yalnızca Atlas gerçekten
  yüklüyse yapılır; Atlas kapalıysa bu isimler tanımsız kalır ve diğer eklentiler Atlas'ı yüklü sanmaz.
- **ModernMapMarkers**: Dünya haritasındaki dünya boss'u işaretine tıklanınca Atlas'ta haritayı açar ve
  `AtlasLoot_ShowBossLoot` ile boss'un ganimetini gösterir.
- **SuperAPI / Lern2Spell**: Aynı Ace2 kütüphanelerini (AceLibrary, AceEvent-2.0, Dewdrop-2.0) taşırlar.
  AceLibrary sürüm denetimi sayesinde her kütüphanenin tek bir kopyası etkin olur (AceEvent20Frame
  bir kez oluşur). SuperAPI'nin daha yeni Dewdrop'u AtlasLoot'unkini yerinde günceller; dünya
  tıklaması, ESC ve Blizzard açılır menüleri açılınca AtlasLoot menüleri kapanır.
- **MinimapButtonFrame / WIIIUI**: Minimap düğmesi düğme toplayan eklentilerce toplanabilir; minimap
  yerleşimi WIIIUI'ye aittir.

## Bu kurulumda yapılan değişiklikler

- `AtlasLoot.toc`: Başındaki UTF-8 BOM kaldırıldı (önceden `## Interface: 11200` satırı okunmuyordu ve
  eklenti "güncel değil" sayılabiliyordu); var olmayan `Bossnames\BossNames.xml` satırı çıkarıldı.
- Kullanılan Lua dosyalarının başındaki BOM işareti kaldırıldı (Ace/Babble kütüphaneleri, dil
  dosyaları, ButtonRegistry, instances, loottables). İçerik değişmedi.
- Atlas fonksiyonlarının değiştirilmesi yalnızca Atlas yüklüyse yapılıyor (yukarıya bakın).
- Atlas'ta geçersiz bir harita seçimi artık Lua hatası vermiyor (ilk haritaya dönülüyor). Bu, örneğin
  ModernMapMarkers ile Uldaman/Upper Blackrock Spire/Zul'Gurub işaretine tıklayınca oluyordu.
- Atlas penceresi başka bir eklenti tarafından üst katmana alınmışsa yeni boss satırları da aynı
  katmanda oluşturuluyor (önceden sabit MEDIUM idi ve satırlar pencerenin altında kalabiliyordu).
- Global `strsplit`/`strtrim` artık zaten varsa ezilmiyor; AtlasLoot kendi `AtlasLoot_StrSplit` ve
  `AtlasLoot_StrTrim` fonksiyonlarını kullanıyor. Eski `strsplit`, ayraç yoksa metin yerine tablo
  döndürüyordu.
- Arama: `(`, `[`, `%` gibi karakterler içeren aramalar Lua hatası veriyordu; arama düz metinle yapılıyor.
- Arama seçenekleri menüsü 1.12'de olmayan `string.gmatch`'e bağlıydı; artık `string.gfind` yedeği var.
- Dilek listesi / arama sonuçları: üst tablosu kayıtlı olmayan tablolar (ör. Scarlet Monastery trash)
  kategorinin atlanmasına, başka kategorinin iki kez eklenmesine ve bazen Lua hatasına yol açıyordu.
  Artık tablo başlığı (yoksa "Unknown") kullanılıyor; "Parent not found" uyarısı her tablo için oturumda
  bir kez yazılıyor.
- Sohbete büyü/tarif bağlantısı gönderirken tanımsız `channel` değişkeni yüzünden ileti hep /say'e
  gidiyordu; artık diğer AtlasLoot bağlantıları gibi son kullanılan sohbet kanalına gidiyor.
- Önbellekte olmayan eşyalar için sohbet bağlantısı oluşturmak Lua hatası veriyordu; artık
  `[eşya adı]` / `[item:ID]` düz metni kullanılıyor.
- Dewdrop-2.0: Blizzard menüsü açılınca AtlasLoot menüsünü kapatan kancalar, SuperAPI'nin yeni Dewdrop
  sürümü yüklendikten sonra çalışmıyordu; artık güncel kütüphaneye soruluyor.
- Yanlışlıkla global olan değişkenler yerel yapıldı: `i`, `j`, `_`, `button`, `spellID`, `queryitem`,
  `chatnumber`, `curline`, `increment`, `itemID`, `P`, `temp`, `check`, `prefix1/2`, `FilterStatus`,
  `ClassSubPatterns`, `Atlastextbase`, `dataSource_backup`, `quantityFrame`, `itemModified`,
  `itemRequiredLevel`, `pricetext1-5`, `priceicon1-5`.
- `Core\AtlasLoot.xml`: `Vplus.lua` dosya adı gerçek adıyla (`VPlus.Lua`) yazıldı.

## 11 Aralık 2026 incelemesi

- `Core\AtlasLoot.lua` (boss listesi): Atlas'ın arama kutusuyla liste süzülünce çanta simgeleri ve tıklama
  yanlış boss'a gidiyordu (ör. Ragefire Chasm'da "a" araması: Bazzalan satırı Taragaman'ın ganimetini
  açıyordu, "Jergosh" aramasında Jergosh'un simgesi yoktu). Artık satırın asıl listedeki sırası kullanılıyor.
- `Core\AtlasLoot.lua` (tarif bağlantısı): sohbet satırı açıkken bir tarife Shift+tık, yapılan eşya
  istemci önbelleğinde yoksa Lua hatası veriyordu. Artık o durumda tarifin adı yazılıyor (önbellekteyse
  eskisi gibi eşya bağlantısı).
