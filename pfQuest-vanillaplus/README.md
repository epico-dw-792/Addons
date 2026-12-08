# pfQuest [Vanilla Plus DB]

pfQuest için **Vanilla Plus** (vanillaplus.org) veritabanı eklentisi.
Yazar: hawaiisa (katkı: Bennylavaa, Voronwion). Kaynak:
https://github.com/hawaiisa/pfQuest-vanillaplus

## Ne yapar?

- Vanilla Plus'a özel görevleri (ör. "Broken Key" zinciri, "The Lingering Mother",
  "Kodo Hunt", "Duty of the Light"), NPC'leri, nesneleri ve eşyaları pfQuest'in
  veritabanına ekler. Sunucuda yeri değişmiş NPC'lerin konumlarını düzeltir,
  kaldırılmış uçuş ustalarını pfQuest'ten siler.
- Bu verileri oyun yüklenirken pfQuest'in kendi tablolarına (`pfDB[...]["data"]`,
  `pfDB[...]["enUS"]`, `pfDB["meta"]`) birleştirir. Böylece pfQuest'in haritası,
  görev günlüğü, veritabanı tarayıcısı (`/db show`) ve pfQuest verisini okuyan
  diğer eklentiler (InnkeeperRumors) Vanilla Plus görevlerini de görür.
- **Eşya ile başlayan görevler**: düşen bir eşyayla başlayan görevler için,
  eşyayı en çok düşüren yaratığın bulunduğu bölgeye bir "görev var" işareti koyar;
  işaretin ipucunda eşyanın hangi yaratıklardan (seviye ve düşme oranıyla)
  düştüğünü listeler.
- Instance (zindan/savaş alanı) içindeyken, kıta numarası 3 ve üstü olan
  (sunucuya özel) haritalarda minimap işaretlerini kapatır.

Yalnızca İngilizce (enUS) oyun istemcisi desteklenir. **pfQuest gereklidir**
(`Dependencies: pfQuest`, pfQuest'ten sonra yüklenir).

## Kullanım

Kendi komutu, tuş ataması veya ayar penceresi yoktur; her şey pfQuest üzerinden
yönetilir (`/db`, `/pfquest`, `/shagu`, `/pfdb` ve minimap düğmesi).

- **Harita işaretleri**: Eşyayla başlayan görev işaretleri pfQuest'in görev veren
  ayarlarına uyar: "Display Available Quest Givers" kapalıysa hiç gösterilmez;
  "Display Low Level Quest Givers", "Display Level+3 Quest Givers" ve
  "Display Event & Daily Quests" seçenekleri de bu işaretlere uygulanır.
  Haritayı sade tutmak isteyen (RPG tarzı oynayan) oyuncu bu işaretleri pfQuest
  ayarlarından kapatabilir; bu eklentinin ayrıca kapatılması gerekmez.
- **`/db query`**: Sunucudan tamamlanmış görevlerin listesini ister ve pfQuest'in
  görev geçmişini (`pfQuest_history`) bu listeyle **değiştirir**. Bunun için lonca
  kanalına `.queststatus` sunucu komutunu gönderir. Sunucu bu komutu desteklemiyorsa
  ya da 3 saniye içinde cevap vermezse görev geçmişiniz artık **olduğu gibi kalır**
  (eskiden tamamen siliniyordu). Not: komutu tanımayan bir sunucuda bu metin
  lonca sohbetine düşebilir; Vanilla Plus'ın bu komutu desteklediği burada
  doğrulanamadı.
- **SavedVariables**: `pfQuest_vanillapluscount` – bilinen Vanilla Plus görev
  sayısı. Sayı değişirse (yeni sürüm) pfQuest'in görev önbelleği
  (`pfQuest_questcache`) bir kez sıfırlanır; görev geçmişine dokunulmaz.
- Grup/raid/lonca üyeleriyle sürüm bilgisi paylaşır; daha yeni bir sürüm görülürse
  sohbet penceresine bir kez haber verir.

## Bu kurulumdaki diğer eklentilerle ilişkisi

- **pfQuest**: Bu eklenti pfQuest'in şu fonksiyonlarını sarar (önceki fonksiyonu
  her zaman çağırır): `pfDatabase.SearchQuestID`, `pfDatabase.SearchQuests`,
  `pfDatabase.BuildQuestDescription`, `pfMap.NodeEnter`; `pfMap:HasMinimap` ve
  `pfDatabase:QueryServer` fonksiyonlarını değiştirir.
- **InnkeeperRumors**: pfQuest veritabanını okur; Vanilla Plus verisinin pfQuest
  tablolarına birleştirilmiş olup olmadığını kendisi algılar. Birleştirme şekli
  (tablolara aynı referansın yazılması) korunmuştur. Düzeltilen `meta` birleştirmesi
  sayesinde InnkeeperRumors artık tüm uçuş ustalarını tanır.
- Başka bir eklentiyle çakışan global adı yoktur (yalnızca `pfQuest_vanillapluscount`
  kayıtlı değişkeni).

## Bu kurulumda yapılan değişiklikler

Kullanıcının sürümü 1.0.0 idi; upstream'in 1.0.1 sürümündeki düzeltme alındı ve
sürüm numarası 1.0.1 yapıldı. Ek olarak:

- **patchtable.lua – meta birleştirmesi (upstream 1.0.1)**: Vanilla Plus'ın `meta`
  tablosu pfQuest'inkine alt tablo alt tablo kopyalanıyordu; bu yüzden pfQuest'in
  izleme listelerinden **uçuş ustaları (63 → 1)** ve **sandıklar (60 → 1)** siliniyordu.
  Artık kayıt kayıt birleştiriliyor (55 uçuş ustası, 61 sandık).
- **db/meta-vanillaplus.lua (upstream 1.0.1)**: Sunucudan kaldırılmış 9 uçuş ustası
  izleme listesinden çıkarıldı.
- **patchtable.lua – `/db query`**: Sunucu cevap vermezse görev geçmişi artık
  silinmiyor (önceden boş liste ile değiştiriliyordu).
- **patchtable.lua**: `pfDatabase:SearchQuestID(id)` ikinci argüman (meta) olmadan
  çağrıldığında Lua hatası veriyordu.
- **patchtable.lua**: Eşyayla başlayan görev işaretleri, pfQuest'in en son işlediği
  görevin rengini (kırmızı/mavi) rastgele devralabiliyordu; artık normal renkte.
- **patchtable.lua**: Eşyayla başlayan görev işaretleri pfQuest'in görev veren
  ayarlarına (düşük seviye, seviye+3, etkinlik görevleri) uyuyor.
- **patchtable.lua**: Görev sayısı kontrolü her yükleme ekranında değil, oturumda
  bir kez yapılıyor.
- **Veri düzeltmeleri** (upstream'de hâlâ hatalı):
  - `db/units-vanillaplus.lua`: Landro Longshot'ın Stormwind konumu
    `{54, 59, 7, 1519, 1800}` (yanlış bölge: 7) → `{54.0, 59.7, 1519, 1800}`.
  - `db/enUS/items-vanillaplus.lua`: 50002 numaralı eşyanın adı yoktu →
    "Tog's Letter" ("A Change of Heart" görevinin hedefi).
  - `db/enUS/quests-vanillaplus.lua`: 30000 "The Lingering Mother", 30002
    "Kodo Hunt" ve 30004 "Don't Lose (Part Of) Your Head" görev metinlerindeki
    bozuk karakterler (yanlış kodlanmış tırnak ve tire) düz `"` ve `-` ile
    değiştirildi.

Diğer veri dosyaları upstream 1.0.1 ile aynıdır.
