# Modern Map Markers (1.12.1 sürümü)

Dünya haritasına zindan, raid, dünya boss'u ve ulaşım (gemi, zeplin, Deeprun Tram, portal)
**işaretleri** ekler. İşaretin üzerine gelince adı, seviye aralığı veya taraf (Alliance/Horde) görünür.

- **Zindan / raid işaretine tıklama**: Atlas'ta o yerin haritasını açar.
- **Dünya boss'u işaretine tıklama**: Atlas'ta boss haritasını açar ve AtlasLoot ile boss'un ganimetini
  gösterir (Emerald Dragon işaretlerinde dört ejderhadan biri rastgele seçilir).
- **Ulaşım işaretine tıklama**: Harita varış bölgesine geçer ve oradaki dönüş noktasını kısa süre
  parlatır. İki yöne giden zeplin kulelerinde sol tık birinci, sağ tık ikinci varış yeridir.

## Kullanım

- Dünya haritasının sağ üstünde iki menü vardır:
  - **Filter Markers**: tüm işaretleri, zindanları, raidleri, dünya boss'larını, gemileri, zeplinleri,
    tramvayı ve portalları ayrı ayrı açıp kapatır; ulaşım ve portallar için taraf seçimi
    (Tümü / Alliance / Horde). Portallar varsayılan olarak kapalıdır.
  - **Find Marker**: kıtaya ve türe göre liste; bir satıra tıklayınca harita o bölgeye gider ve işaret
    parlatılır.
- `/mmm` : Bu iki menüyü gizler / gösterir.
- `/mmm hints` : Çift yönlü ulaşım işaretlerindeki "sol tık / sağ tık" ipucunu açar / kapatır.
- Ayarlar karakter başına `ModernMapMarkersDB` içinde saklanır.

RPG tarzı oynarken haritayı sade tutmak isterseniz Filter Markers menüsünden istemediğiniz işaret
türlerini kapatabilirsiniz (ör. sadece ulaşım noktaları kalsın).

## Bu kurulumdaki diğer eklentilerle ilişkisi

- **Atlas / AtlasLoot**: İşarete tıklanınca Atlas açılır; dünya boss'larında AtlasLoot gerekir (yoksa
  sohbet penceresine "Atlas or AtlasLoot not loaded." yazılır). Atlas penceresi dünya haritasının
  üstünde görünsün diye geçici olarak üst katmana (FULLSCREEN) alınır ve kapanınca eski katmanına döner.
  Eklenti, Atlas'ın `Atlas_Toggle`, `AtlasFrameDropDown_OnClick` ve `AtlasFrameDropDownType_OnClick`
  fonksiyonlarını zincirleme (önceki fonksiyonu da çağırarak) sarar; böylece Atlas'ı tekrar açtığınızda
  işaretten açılan harita korunur.
- **pfQuest**: Menüler pfQuest'in dünya haritası menüsünün hemen altına yerleşir.
- **ShaguTweaks (WorldMap Window)** ve pfUI: Harita pencere hâlindeyken menülerin yeri buna göre
  ayarlanır. Tam ekran haritada bir işarete tıklanınca harita kapanır ve Atlas açılır; pencere
  hâlindeki haritada harita açık kalır.
- Dünya haritasının `OnHide` betiği zincirleme kullanılır (önceki betik de çalışır).

## Bu kurulumda yapılan değişiklikler

- **Yanlış harita / Lua hatası düzeltildi**: İşaretlerdeki harita numaraları Atlas-CFM'in listesine
  göreydi. Bu kurulumdaki Atlas'ta Doğu Krallıkları'nda Uldaman, Upper Blackrock Spire ve Zul'Gurub
  işaretleri Lua hatası veriyor; Stratholme, Shadowfang Keep, The Stockade, Sunken Temple, Scholomance
  ve Scarlet Monastery işaretleri başka bir haritayı açıyordu; Lord Kazzak işareti "Lady Hederine"
  haritasını açıyordu. Haritalar artık Atlas'ın kendi harita anahtarlarıyla bulunuyor (dört Scarlet
  Monastery işareti bu Atlas'taki tek Scarlet Monastery haritasını açar).
- Atlas penceresinin FULLSCREEN katmanı artık pencere kapanınca geri alınıyor (önceden oturum boyunca
  açılır pencerelerin ve diyalogların üstünde kalıyordu).
- Her yükleme ekranından sonra Atlas'ın seçili haritası "1/7" haritasına çevriliyordu; bu ön hazırlık
  artık oturumda bir kez yapılıyor ve sizin seçtiğiniz harita geri yükleniyor. Her yükleme ekranında
  yeni bir çerçeve de oluşturulmuyor.
- Dünya boss'u tıklamasında ve taraf seçiminde her tıklamada yeni bir çerçeve oluşturulması yerine
  tek bir çerçeve yeniden kullanılıyor.
- Atlas açılır menü sarmalayıcıları artık argümanları ve dönüş değerlerini aktarıyor ve özgün fonksiyon
  yoksa sarmalamıyor.
- `ModernMapMarkers_UI.lua`: `isCartographer` gibi uyumluluk değişkenleri, işaret etiketini oluşturan
  fonksiyondan önce tanımlandı (önceden fonksiyon aynı adlı global değişkeni okuyordu).

## 11 Aralık 2026 incelemesi

- `ModernMapMarkers.lua`: Bir harita değişikliği, önceki çizimden 0,1 saniye içinde gelirse atlanıyordu ve o
  haritada işaret çıkmıyordu (ör. pfQuest veya Innkeeper Rumors "haritada göster": harita önce bulunduğunuz
  bölgede açılıp hemen başka bölgeye geçiyor). Artık bu değişiklik kısa bir an sonra çiziliyor.
- `ModernMapMarkers.lua`: Atlas penceresi zaten açıkken (ShaguTweaks "WorldMap Window" ile harita pencere
  hâlinde) bir işarete tıklanınca harita değişiyor ama Atlas'ın iki açılır menüsü eski haritanın adını
  gösteriyordu. Artık menüler de güncelleniyor.
- `ModernMapMarkers_UI.lua`: Filtre menüsünü kuran `InitFilterDropdown` genel (global) bir isimdi; yerel
  yapıldı (başka bir eklentinin aynı adlı fonksiyonuyla çakışmasın diye). Menü aynı.
