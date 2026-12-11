# Atlas (Vanilla+ sürümü, Ace2)

Atlas, oyun içinde zindan ve raid haritalarını gösteren bir **harita tarayıcısıdır**. Her harita için
boss'ları, önemli NPC'leri, girişleri ve seviye aralığını listeler. Vanilla Plus için hazırlanmış bu
sürümde zindan/raid haritalarının yanında giriş haritaları, dünya boss'ları (V+ boss'ları dahil),
savaş alanları, zindan konumları, uçuş noktaları ve seviye rehberi haritaları da vardır.

## Kullanım

- `/atlas` : Atlas penceresini açar / kapatır.
- `/atlas options` (veya `/atlas opt`) : Seçenekler penceresini açar.
- **Minimap düğmesi**: sol tık aç/kapa, orta tık seçenekler, sağ tıkla basılı tutup sürükleyerek
  düğmeyi minimap çevresinde taşırsınız.
- **Tuş atamaları** (Ana Menü > Tuş Ayarları > "Atlas Bindings"): Atlas'ı aç/kapa, Seçenekler,
  Otomatik seçim (bulunduğunuz bölgenin haritasını açar).
- Pencerede üstteki iki açılır menüden kategori ve harita seçilir; sağdaki listede arama yapılabilir.
  Bir zindanın hem iç hem giriş haritası varsa "Giriş / Zindan" düğmesiyle aralarında geçilir.

### Seçenekler

Minimap düğmesini göster, otomatik harita seçimi (Atlas açıldığında bulunduğunuz zindanın haritası),
sağ tık ile dünya haritasına geç, kısaltmaları göster (ör. [BRD]), pencereyi ekran içinde tut,
haritaları sıralama biçimi (kıta / grup boyutu / tür / tümü / seviye rehberi), şeffaflık, ölçek,
minimap düğmesinin konumu ve yarıçapı. Ayarlar `AtlasOptions` içinde saklanır.

Not: Atlas'ın sürüm numarası değiştiğinde ayarlar varsayılana döner (eklentinin özgün davranışı).

## Bu kurulumdaki diğer eklentilerle ilişkisi

- **AtlasLoot**: Atlas penceresine ganimet (loot) listelerini ekler. Bunun için Atlas'ın
  `Atlas_Refresh`, `Atlas_OnShow` ve `AtlasScrollBar_Update` fonksiyonlarını kendi sürümleriyle
  değiştirir (bilinçli ve beklenen bir durum). Yanında çanta simgesi olan boss satırına tıklayınca o
  boss'un ganimeti açılır.
- **ModernMapMarkers**: Dünya haritasındaki zindan/raid/dünya boss'u işaretine tıklayınca Atlas'ta
  doğru haritayı açar. Pencere o sırada dünya haritasının üstünde görünsün diye geçici olarak üst
  katmana (FULLSCREEN) alınır; Atlas kapanınca eski katmanına döner.
- **MinimapButtonFrame / WIIIUI**: Atlas'ın minimap düğmesi minimap düğmesi toplayan eklentilerce
  toplanabilir; minimap ve alt çubukların yerleşimi WIIIUI'ye aittir.
- Atlas yüklenirken (özgün davranış) `MultiBarBottomLeft/Right`, `MultiBarLeft/Right` ve
  `MainMenuBarOverlayFrame` çerçevelerinin katmanını MEDIUM yapar ki eylem çubukları Atlas
  penceresinin üstüne çıkmasın. Bu, oturumun en başında olur; daha sonra yüklenen WIIIUI veya
  ShaguTweaks bu çubuklar için kendi ayarını yaparsa onların ayarı geçerli olur.

## Bu kurulumda yapılan değişiklikler

- Kullanılan Lua dosyalarının başındaki UTF-8 BOM işareti kaldırıldı (AceAddon-2.0, Babble-Boss-2.2,
  Babble-Zone-2.2 ve deDE/frFR/zhCN/zhTW/ruRU dil dosyaları). İçerik değişmedi.
- `Atlas.lua`: `AtlasFrameDropDown_OnClick` içinde yanlışlıkla global olan `i` değişkeni yerel yapıldı
  (başka eklentilerin `i` değişkenini ezmesin diye).
- `Atlas.lua`: `Atlas_Refresh` artık geçersiz/eskimiş bir harita seçimiyle (ör. başka bir eklentinin
  ayarladığı olmayan bir sıra numarası) çağrılırsa hata vermek yerine ilk haritaya döner.
- `AtlasOptions.lua` ve `AtlasTitan.lua`: global `info` değişkeni yerel yapıldı.

## 11 Aralık 2026 incelemesi

- `Atlas.lua`: Atlas penceresindeki arama kutusu listeyi süzdüğünde, AtlasLoot boss satırlarının ganimetini
  satırın ekrandaki sırasına göre buluyordu; bu yüzden aramadan sonra yanlış satırda çanta simgesi çıkıyor,
  tıklayınca başka bir boss'un ganimeti açılıyordu. Artık her satırın asıl listedeki sırası da tutuluyor
  (`ATLAS_SCROLL_INDEX`) ve AtlasLoot bunu kullanıyor. Arama ve görünüm aynı.
