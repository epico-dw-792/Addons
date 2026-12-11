# Bhaldie Recommended Level (BMRecLevel) 2.9.1

## Ne yapar?
- Ekranda taşınabilir küçük bir çerçevede **bulunduğun bölgenin seviye aralığını** gösterir. Renk senin
  seviyene göre değişir: kırmızı = bölge senin için çok yüksek, sarı = biraz yüksek, yeşil = tam sana göre,
  gri = senin için kolay. Şehirlerde "City" yazar.
- Çerçevenin üzerine gelince ipucunda: bulunduğun bölge, **seviyene uygun önerilen bölgeler**, istersen bu
  bölgelerin kıtası/tarafı/zindanları, ayrıca önerilen zindanlar ve savaş alanları listelenir.
- Dünya haritasında bir bölgenin üzerine gelince bölge adının altında o bölgenin seviye aralığını ve
  içindeki zindanları yazar.

Veriler klasik 1.12 bölge/zindan seviye aralıklarıdır (İngilizce isimler). Vanilla Plus'ın pfQuest verisinde
yeni bölge yok; sunucuya özel içerik varsa bu eklentinin tablosunda yer almaz (o bölgelerde çerçeve boş
aralık gösterir, ipucu yine öneri listesini verir).

## Kullanım
- `/brlconfig` – ayar penceresini açar:
  - Zone Info Bar Show/Hide – ekrandaki çerçeveyi göster/gizle
  - Tooltip Show/Hide – ipucunu aç/kapat
  - Map Text Show/Hide – dünya haritası yazısını aç/kapat
  - Offset Left/Right, Offset Bottom/Top – ipucunun çerçeveye göre konumu
  - Show Faction / Instances / Continent in Tooltip – ipucunda taraf / zindan / kıta bilgisi
  - Show Zone in Frame – çerçevede bölge adını da yaz
  - Show Recommended Instances / Battlegrounds – önerilen zindan / savaş alanı listeleri
  - Alpha Shade on Border – çerçeve saydamlığı
  - Reset All – tüm ayarları sıfırlar (çerçeveyi ekran ortasına taşır)
- Çerçeveyi farenin sol tuşuyla sürükleyerek taşıyabilirsin (ilk kurulumda ekranın ortasındadır).
- Ayarlar karakter başına `BRL_CONFIG` içinde saklanır.
- Titan Panel ve BhaldieInfoBar eklentileri bu kurulumda yok; eklentinin onlara ait parçaları devre dışı kalır.

## Bu kurulumdaki diğer eklentilerle ilişkisi
- Bölge adı / bölge girişi yazıları ZoneIntro, ElegantSubZones ve WIIIUI (minimap bölge yazısı) tarafından
  gösterilir; BMRecLevel yalnızca seviye aralığı ekler, onlara dokunmaz.
- Zindan seviyelerini Atlas da gösterir; ikisi çakışmaz.
- Dünya haritasında ShaguTweaks (harita penceresi), pfQuest ve ModernMapMarkers da çalışır; BMRecLevel
  sadece bölge adı etiketinin altına bir yazı ekler, haritanın konumunu/boyutunu değiştirmez.
- Çerçeve `FULLSCREEN` katmanındadır (orijinal ayar): diyalog pencerelerinin ve haritanın üstünde
  görünebilir. Sürükleyerek kenara alabilir ya da RPG deneyimi için `/brlconfig` → "Zone Info Bar Show/Hide"
  ile gizleyip yalnızca harita yazısını bırakabilirsin.

## Bu kurulumda yapılan değişiklikler
- `BMRecLevel.toc`: `## Interface: 10900` → `11200` (artık "güncel olmayan eklentileri yükle" seçeneğine
  gerek yok).
- `localization.lua`: yazarın hata ayıklama satırları kapatıldı. Bu satırlar Blizzard'ın Lua hata penceresini
  (ScriptErrors) tüm eklentiler için yeniden boyutlandırıp ekranın altına taşıyordu; o pencere yoksa
  dosyanın tamamı yüklenemiyordu.
- `localization.DE.lua`: `"Der Un'\Goro Krater"` gibi geçersiz kaçış dizileri (`\G`, `\s`, `\Q`, `\F`)
  temizlendi. Lua 5.0 bunları zaten harf olarak okuduğu için oyunda değer aynıdır (karşılaştırarak doğrulandı);
  yalnızca statik araçlar dosyayı artık okuyabiliyor.
- İngilizce veride yazım hataları: "Zul'Grub" → "Zul'Gurub", "Scarlet Monastary" → "Scarlet Monastery".
- `BMRecLevel.lua`:
  - Seviye atlayınca (`PLAYER_LEVEL_UP`) eski seviye kullanılıyordu; artık yeni seviye (arg1).
  - `PLAYER_ENTERING_WORLD` kayıtlıydı ama işlenmiyordu; çerçeve girişte hemen doluyor.
  - Hiç kullanılmayan `UNIT_NAME_UPDATE` kaydı kaldırıldı (her birim adı değişiminde boşuna çağrılıyordu).
  - Yükleme ekranında boş bölge adı her bölgeyle eşleşiyordu; bölge adları artık desen (pattern) değil düz
    metin olarak aranıyor.
  - Tabloda olmayan bölgelerde (zindan, savaş alanı) ipucu önceki bölgede kalıyordu; artık yenileniyor.
  - Dünya haritası yazısı her karede (harita açıkken saniyede onlarca kez) baştan hesaplanıyordu; artık yalnızca
    fareyle gösterilen bölge, etiket veya seviye değişince.
  - Harita etiketinin metni boşken ve `BMRecLevelWorldMapText` yazı nesnesi yoksa oluşan hatalar önlendi.
  - İpucu metni henüz oluşmamışken `AddLine(nil)` çağrısı önlendi.
- `BRL_UI_Panel.lua`: kaydırıcı ayar penceresi hazırlanmadan değer bildirirse hata vermiyor; başka bir
  ipucunun metnini artık değiştirmiyor.
- `BIB/BIB_BMRecLevel.lua`: `savedVariables` adlı genel değişken yerelleştirildi.
- Genel değişkenler: kaldırılan `savedVariables`; eklenen yok. Komut `/brlconfig`, `BRL_CONFIG` ve tüm genel
  fonksiyonlar aynı.
- Değiştirilmeyenler: `ZONE_TABLE`, `INSTANCE_TABLE`, `BM_RECOMMEND`, `RECOMMEND_TEXT_*`, `REC_WORLDMAP_TEXT*`,
  `Common_Variables`, `PLUGIN_POSITION`, `ITEM_QUALITY6_TOOLTIP_COLOR` gibi önekleri genel adlar eklentinin
  kendi dosyaları arasında paylaşıldığı için yeniden adlandırılmadı (bu kurulumda başka eklenti kullanmıyor).
  Girişteki "loaded" sohbet/ekran mesajı ve çerçeve katmanı (`FULLSCREEN`) orijinal haliyle bırakıldı.

## 11 Aralık 2026 incelemesi
- **İsteğe bağlı: çubuğu pencerelerin altına almak** (`/brlconfig strata`). Bölge çubuğu `FULLSCREEN`
  katmanında olduğu için diyalogların, ImmersiveDialogUI'nin sinematik siyah bantlarının, büyü
  kitabının ve yetenek penceresinin üstünde çiziliyor. Bu komutla çubuk ve yazısı `MEDIUM` katmanına
  iner (hepsinin altında kalır); komut tekrar yazılınca eski haline döner. Karakter başına
  `BRL_CONFIG` içinde (`low_strata`) saklanır; "Reset All" de eski haline döndürür.
  **Varsayılan değişmedi** (`FULLSCREEN`).
