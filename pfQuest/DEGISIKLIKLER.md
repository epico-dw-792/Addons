# pfQuest – Bu kurulumda yapılan değişiklikler

Bu klasördeki pfQuest, resmî **7.0.1** sürümüyle (shagu/pfQuest, `7.0.1` etiketi) birebir
aynıydı: kodda yerel bir değişiklik yoktu, `db/` dosyaları da 7.0.1 sürüm paketinin
(sıkıştırılmış/minified) veritabanıydı. Upstream'in 7.0.1'den sonraki `master` dalında
12 commit daha var; bunlardan yalnızca hata düzeltmeleri alındı, görsel değişiklikler
(simge boyutları, solma mesafeleri, minimap okunun katmanı) alınmadı.

Varsayılan ayarlar ve kayıtlı verileriniz (`pfQuest_config`, `pfQuest_history`,
`pfQuest_track` …) değiştirilmedi. `db/` klasöründeki dosyalara dokunulmadı.

## Hata düzeltmeleri

- **database.lua** – `pfDatabase:SearchMetaRelation`: oyuncunun fraksiyonu henüz
  bilinmiyorken (`UnitFactionGroup` boş dönerken, örneğin girişte izlenen
  uçuş ustası/sandık listeleri geri yüklenirken) Lua hatası veriyordu.
  (upstream 3dd8cc5)
- **database.lua** – Başarısız (failed) görevler haritada "teslim edilebilir"
  (altın renkli ?) simgesiyle gösteriliyordu. Artık gri gösteriliyor. NPC'ye
  teslim için upstream düzeltmesi (104f356) alındı, aynısı nesneye teslim
  edilen görevlere de uygulandı.
- **map.lua / tracker.lua** – Aynı hata: başarısız görevler harita ipucunda `[?]`
  ve dünya haritasındaki görev listesinde %100 tamamlanmış görünüyordu.
- **config.lua** – "Enable Minimap Button" seçeneği kapatıldığında minimap düğmesi
  gizlenmiyordu: kod düğmeyi eski adıyla (`pfBrowserIcon`) arıyordu, düğmenin
  adı 7.0'dan beri `pfQuestIcon`.
- **quest.lua** – Veritabanında seviyesi olmayan (15 tane var) bir görevin sohbet
  bağlantısına tıklamak Lua hatası veriyordu.
- **route.lua** – Görev oku açıkken başlık ve açıklama metinleri her karede yeniden
  oluşturuluyordu (`lasttarget` hiç atanmıyordu). Artık yalnızca hedef
  değişince yenileniyor (kare başına gereksiz işlem ve bellek çöpü kalktı).

## Performans

- **map.lua** – `pfMap:GetMapIDByName` (bölge adından bölge kimliği) artık sonucu
  önbellekte tutuyor. Minimap yenilemesi hareket ederken saniyede 20 defaya kadar
  1081 kayıtlık bölge tablosunu baştan sona tarıyordu. Bölge tablosu değişirse
  önbellek kendiliğinden sıfırlanır; sonuçlar eskisiyle aynıdır.
- **map.lua** – Her ipucu (GameTooltip) açılışında yapılan bölge araması artık
  yalnızca ipucu pfQuest'in bildiği bir yaratığa/nesneye aitse yapılıyor.

## Diğer eklentilerle uyum ve global değişken sızıntıları

- **map.lua** – `r`, `g`, `b` globalleri yerel yapıldı. WIIIUI de aynı adlarla
  global değişken kullanıyor; artık birbirlerinin değerini ezmiyorlar.
- **route.lua** – Her karede yazılan `target` ve `cell` globalleri yerel yapıldı.
  (`modulo` global fonksiyonu olduğu gibi duruyor.)
- **database.lua** – `xmax` globali yerel yapıldı (yazım hatası: `ymax` iki kez
  tanımlanmıştı).
- **compat/pfUI.lua** – `_` ve `class` globalleri yerel yapıldı.
- **tracker.lua** – `tracker` globali yerel yapıldı. Çerçeveye hâlâ
  `pfQuest.tracker` ve `pfQuestMapTracker` adıyla erişilir.
- **quest.lua** – `AbandonQuest` ve `QuestLog_Update` kancaları artık aldıkları
  argümanları zincirdeki önceki fonksiyona aktarıyor ve dönüş değerini geri
  veriyor (AI_VoiceOver da bu iki fonksiyonu kancalıyor).
- **quest.lua** – "Quest log level" seçeneği açıkken pfQuest görev günlüğündeki
  başlıkları yeniden yazarken AI_VoiceOver'ın başlığın önüne bıraktığı boşluğu
  (oynat düğmesinin yeri) siliyordu; düğme `[seviye]` yazısının üstüne biniyordu.
  Artık bu boşluk korunuyor. Seçenek kapalıyken (varsayılan) hiçbir şey değişmez.

## Bu kurulumdaki diğer eklentilerle ilişkisi

- **pfQuest-vanillaplus**: Vanilla Plus görevlerini/NPC'lerini yüklenirken pfQuest
  veritabanına ekler ve bazı pfQuest fonksiyonlarını sarar.
- **InnkeeperRumors**: `pfDB`, `pfQuest.questlog`, `pfQuest_history`,
  `pfDatabase:SearchQuestID`, `pfDatabase:GetBestMap`, `pfMap:ShowMapID`,
  `pfMap:DeleteNode` kullanır; bunların hepsi aynen korunuyor.
- **ModernMapMarkers**: kendi açılır menüsünü pfQuest'in dünya haritası menüsüne
  (`pfQuestMapDropdown`) hizalar; `pfUI`/`pfUI_config` tablolarını okur
  (pfUI yoksa bunları pfQuest oluşturur).
- **MinimapButtonFrame**: pfQuest'in minimap düğmesini (`pfQuestIcon`) toplayabilir,
  harita işaretlerine (`pfMiniMapPin…`) dokunmaz.
- **ShaguTweaks**: pfQuest yüklüyse görev bağlantılarını pfQuest'e bırakır.
- **SuperAPI / ShaguTweaks**: `SetItemRef` kancaları zincirleniyor; görev dışı
  bağlantılar onlara iletilir.

## Öneri (uygulanmadı)

Bu pfQuest "full" paket: her girişte 9 dilin veritabanı (yaklaşık 28 MB fazladan
metin) belleğe yükleniyor. Oyun istemciniz İngilizce (enUS/enGB) ise pfQuest'in
yalnızca İngilizce olan "pfQuest-enUS" paketini kullanmak veya `pfQuest.toc`
içindeki `init\koKR.xml` … `init\ptBR.xml` satırlarını kaldırmak giriş süresini ve
bellek kullanımını belirgin şekilde azaltır. İstemci dili burada doğrulanamadığı
için bu değişiklik yapılmadı (Almanca vb. istemcide bölge adları bozulurdu).
