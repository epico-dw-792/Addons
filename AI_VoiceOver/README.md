# VoiceOver (AI_VoiceOver) – NPC seslendirmesi

Görev veren ve konuşulan NPC'lere yapay zekâ ile üretilmiş seslendirme ekler (upstream:
mrthinger/wow-voiceover, sürüm 1.4.5; bu klasör 1.12 desteği olan birleşik sürümdür). Sesler ayrı veri
paketlerinden gelir: bu kurulumda **AI_VoiceOverData_Vanilla** ve **AI_VoiceOverData_VanillaExtra**.

## Ne yapar
- Görev kabul (QUEST_DETAIL), görev teslim (QUEST_COMPLETE), görev selamlaması (QUEST_GREETING) ve
  gossip (GOSSIP_SHOW) metinlerini tanır, veri paketinde karşılığı varsa sesi çalar.
- Sesler bir kuyruğa girer. Ekranda (varsayılan: alt orta) NPC'nin 3B portresi, adı ve kuyruktaki
  satırlar görünür; portreye tıklamak duraklatır/devam ettirir, satıra tıklamak onu kuyruktan siler,
  ad yanındaki düğme gossip satırını atlar.
- Görev defterinde (QuestLogFrame) seslendirmesi olan görevlerin yanına ▶ düğmesi koyar; tıklayınca
  görevin kabul metnini yeniden dinletir.
- Veri paketleri "LoadOnDemand"dır; VoiceOver açılışta onları kendisi yükler (eklenti listesinde
  "out of date" görünmeleri normaldir, aşağıya bakın).

## Kullanım
- `/vo options` – ayarlar penceresi (Esc ile kapanır). Ayrıca `/vo play`, `/vo pause`, `/vo skip`
  (çalan satırı atla), `/vo clear` (kuyruğu temizle).
- Minimap düğmesi: sol tık ayarlar, orta tık oynat/duraklat, sağ tık kuyruğu temizle (ayarlardan
  değiştirilebilir, düğme gizlenebilir/kilitlenebilir).
- Önemli ayarlar: gossip sıklığı (her NPC'de bir kez / görevli NPC'lerde bir kez / her zaman / asla),
  "Stop audio on disengage" (pencere kapanınca sesi kes), pencere ölçeği, katmanı, portreyi gizleme.
- 1.12'de bir sesi durdurmanın tek yolu tüm ses efektlerini kapatıp açmaktır (MasterSoundEffects).
  Bu yüzden duraklatma/atlama o an çalan diğer efektleri de keser; "Auto toggle dialog" açıkken NPC ile
  konuşulduğu an başlayan satırda NPC'nin kendi selam sesi de bu yolla kesilir (sıradaki satırlarda değil).

## Diğer eklentilerle birlikte
- **ImmersiveDialogUI**: Blizzard gossip/görev pencerelerinin yerine sinematik diyalog açar. Sesler
  olaylara bağlı olduğu için aynen çalar; diyalog süresince VoiceOver penceresi saydam tutulur.
  Diyalog açıkken **V** tuşu (ImmersiveDialogUI ayarı "Skip Voice") çalan satırı atlar. Diyalog
  kapanınca pencere geri görünür.
- **CinematicTravel**: uçuşta "VoiceOver" adlı çerçeveleri aynı şekilde saydamlaştırır; çerçeve adı
  `VoiceOverFrame` değiştirilmemelidir.
- **pfQuest**: görev defterine seviye yazdırma seçeneği açıksa VoiceOver ▶ düğmesinin yerini pfQuest'in
  değişikliğinden sonra yeniden ayarlar (bu kurulumda eklendi).
- **UnitXP_SP3_Addon**: ikisi de LibDBIcon-1.0 (minor 44) taşır; önce yüklenen VoiceOver'ın 1.12 kopyası
  ikisinin minimap düğmesini de çizer, ipucu çerçevesi (`LibDBIconTooltip`) tek kez oluşturulur.
- Uyumluluk katmanı (`Compatibility.lua`) `select`, `strsplit`, `hooksecurefunc`, `CreateFrame` gibi
  yardımcıları yalnızca VoiceOver'ın kendi ortamında (setfenv) tanımlar; artık `string.match`,
  `string.gmatch`, `string.trim` ve `table.wipe` de yalnızca orada, diğer eklentiler görmez.

## Bu kurulumda yapılan değişiklikler
- `Compatibility.lua`: 1.12 için eklenen `string.gmatch/match/trim` ve `table.wipe` artık ortak
  `string`/`table` tablolarına yazılmıyor; VoiceOver'a özel tablolarda duruyor (diğer eklentiler bu
  adlara bakarak Lua 5.0 mı 5.1 mi olduğuna karar veriyordu). `string.match` taklidi, yakalama
  içermeyen desenlerde hiçbir şey döndürmüyordu; artık Lua 5.1 gibi eşleşmenin tamamını döndürüyor ve
  3. parametreyi (başlangıç) dikkate alıyor.
- `Compatibility.lua`: eşyadan başlayan görevlerde `UnitName("npc")` boş olabildiği için `GetQuestID`
  hata verebiliyordu; artık boş değerlerle güvenle 0 döner (o görev sessiz kalır).
- `Compatibility.lua`: pfQuest'in "görev defterinde seviye" seçeneği açıkken ▶ düğmesi "[seviye]"
  yazısının üstüne biniyordu; pfQuest'ten sonra düzen yeniden yapılıyor.
- `SoundQueue.lua`: 1.12'de bir satır kendiliğinden bitince de "sesi durdur" çağrılıyor, bu da
  MasterSoundEffects'i kapatıp açarak o an çalan bütün efektleri (savaş, ortam, diğer eklentiler)
  kesiyordu. Kendiliğinden biten satırda artık yapılmıyor (atlama/duraklatma eskisi gibi).
- `1.12/Libs/AceCore-3.0/AceCore-3.0.lua`: `strsplit` içindeki `beg` değişkeni global'e sızıyordu
  (`beg = beg or 1`); yerel yapıldı. Bu kopya UnitXP_SP3_Addon için de çalışan kopyadır.
- Veri paketleri ve ses yolları değiştirilmedi.

## 11 Aralık 2026 incelemesi
- `VoiceOver.lua`: 1.12'de NPC'lerin GUID'i olmadığı için "bu NPC'nin selamını duydum" kaydı bütün
  NPC'ler için tek bir `unknown` anahtarına yazılıyordu. Varsayılan "Play Once for Quest NPCs" ayarıyla ilk
  selamdan sonra hiçbir görev veren NPC'nin selamı bir daha çalmıyordu ("Play Once for All NPCs" ayarında
  hiçbir NPC'ninki). Artık anahtar NPC'nin adı: her NPC'nin selamı ayara göre bir kez çalar. Eski
  `unknown` kaydı zararsız olarak kalır.
- `SoundQueue.lua`, `Compatibility.lua`: "Mute Vocal NPCs Greetings" açıkken (varsayılan) 1.12'de her satır
  başlarken "Enable All Sound" kapatılıp açılıyordu; bu müzik, ortam sesi ve savaş efektleri dahil bütün
  sesleri yeniden başlatır. Kuyrukta sıradaki satır başlarken ve duraklatmadan devam ederken de oluyordu.
  Artık yalnızca NPC ile konuşulduğu an başlayan satırda yapılıyor (NPC'nin kendi selamını kesmek için);
  atlama ve duraklatma eskisi gibi sesi durdurur.
- `Compatibility.lua`: 1.12'de düğme dokusu ayarlayan yardımcılar (`SetNormalTexture` vb.) her çağrıda yeni
  bir doku nesnesi yaratıyordu ve bunlar hiç silinmez. Gossip atlama düğmesi her kuyruk güncellemesinde 3,
  görev defterindeki ▶ düğmeleri her görev defteri yenilemesinde birer doku ekliyordu (oturum boyunca büyüyen
  bellek); düğmenin yarı saydam vurgu/basılı görünümü de ilk güncellemede kayboluyordu. Artık ilk yaratılan
  doku yeniden kullanılıyor (yeni istemciler de böyle yapar).
