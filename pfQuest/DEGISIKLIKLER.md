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

## Yalnızca İngilizce veritabanı (11 Aralık 2026)

`pfQuest.toc` artık yalnızca `init\data.xml`, `init\enUS.xml` ve `init\addon.xml`
yüklüyor; `init\koKR.xml` … `init\ptBR.xml` satırları kaldırıldı. Bu, pfQuest'in resmî
"pfQuest-enUS" paketiyle aynı düzen: her girişte okunmayan 8 dilin veritabanı (yaklaşık
27 MB metin) artık belleğe yüklenmiyor, giriş ve `/reload` kısalıyor.

- Neden güvenli: istemci dili enUS (`Config.wtf`: `PreferedLocale "enUS"`), pfQuest'in
  "Translate" ayarı kullanılmıyor (Naisra'da "Reset Language"). pfQuest-vanillaplus yalnızca
  `enUS-vanillaplus` yüklüyor ve öteki dillere `if pfDB[db][loc]` ile bakıyor.
- Yan etkisi: görev penceresindeki "Translate" menüsünde artık öteki diller listelenmiyor
  (pfQuest yüklü olmayan dilleri `database.lua` içinde listeden kendisi çıkarıyor).
- `db/` altındaki dil klasörleri yerinde duruyor; geri almak için 8 satırı `init\enUS.xml`
  satırının altına geri eklemek yeter.

## 11 Aralık 2026 incelemesi

- **quest.lua – kapalı (daraltılmış) başlıklar**: Görev günlüğünde bir bölge başlığı
  kapatılınca oyun o başlığın altındaki görevleri listeden gizler. pfQuest bu görevleri
  "günlükten çıktı" sanıp **tamamlanmış** olarak `pfQuest_history`'e yazıyor ve haritadaki
  işaretlerini siliyordu (pfQuest günlüğünde ve InnkeeperRumors'ın günlüğünde yapılmamış görevler
  "bitti" görünüyordu). Artık başlık kapalıyken bu görevler günlükte sayılıyor, tamamlandı diye
  yazılmıyor. Gerçekten teslim edilen görev yine kaydediliyor (başlık kapalıyken teslim edildiyse
  başlık açılınca ya da kaybolunca).
- **tracker.lua – kapalı başlığın altındaki görev**: Bu görevlerin günlükte bir sıra numarası
  olmadığı için izleyicide sağ tıklama artık hiçbir şey yapmıyor (boş numarayla
  `SelectQuestLogEntry` çağrılmıyor).
- **quest.lua – "Enable Quest Log Buttons"**: Ayar penceresinde bu seçenek oyun içinde açılınca,
  arayüz yeniden yüklenene kadar her görev günlüğü güncellemesinde Lua hatası çıkıyordu (düğmeler
  yalnızca girişte oluşturuluyor). Artık hata yok; düğmeler "Save & Close" (yeniden yükleme)
  sonrası görünüyor.
- **tracker.lua – gizli izleyici**: pfQuest'in görev izleyicisi kapalıyken bile (Naisra'da kapalı)
  her `QUEST_LOG_UPDATE` / `QUEST_WATCH_UPDATE` / `QUEST_FINISHED` olayında her satırı yeniden
  hesaplıyor, bütün satırları sıralayıp yeniden diziyordu. Artık izleyici gizliyken bu iş
  yapılmıyor; izleyici açıldığında bütün satırlar bir kez yenileniyor. Görünüm aynı.
- **map.lua – dünya haritası işaretleri**: Harita yalnızca bölge sıra numarasına bakarak
  yenileniyordu; öteki kıtada aynı sıra numaralı bir bölgeye geçince (ör. hearthstone ya da
  gemiyle kıta değiştirince) önceki bölgenin işaretleri yeni haritada, bir sonraki işaret
  değişikliğine kadar yanlış yerlerde kalıyordu. Artık kıta da karşılaştırılıyor.
- **map.lua – yaratık ipuçları**: Bir eklentinin bütün işaretleri silindiğinde (`/db clean`,
  "Reset", dünya haritası menüsünde "All Quests / Tracked / Hide Quests" değişimi, izleme
  listesinin kapatılması) yaratık ve nesne ipuçlarındaki görev satırları silinmiyordu; silinmiş
  görevlerin bilgisi ipuçlarında kalıyordu. Ayrıca bir başlık silinince (InnkeeperRumors'ın
  "Show on Map" temizliği) aynı görevin günlükteki ilerleme satırları da ipuçlarından gidiyordu.
  Artık yalnızca silinen eklentinin ipucu kayıtları siliniyor.
- **map.lua – Shift-tıklama**: Eklenti adı olmadan eklenmiş bir harita işaretine (ör. pfQuest
  günlüğünde bir göreve tıklanarak gösterilen) Shift ile tıklamak haritadaki **bütün** işaretleri
  (görevler, hancı izleme, aramalar) siliyordu. Artık yalnızca o işaret siliniyor.
- Ayarlarınız ve kayıtlı verileriniz değiştirilmedi. Testler: `a_pfquest/tests/` (Lua 5.0).
