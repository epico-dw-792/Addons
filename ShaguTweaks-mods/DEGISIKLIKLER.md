# ShaguTweaks-mods – Bu kurulumda yapılan değişiklikler

Kaynak: https://github.com/GryllsAddons/ShaguTweaks-mods (bu oturumdan erişilemedi; karşılaştırma yapılamadı).
Modül varsayılanları ve ayar anahtarları değiştirilmedi.

## .toc

- `mods\actionbar-macros.lua` dosyası yoktu; satır yorum yapıldı. Klasördeki `actionbar-macro-icons.lua`
  bilerek eklenmedi: ShaguTweaks-extras'taki "Macro Icons" ile aynı adı taşıyor ve onu ezerdi.

## Hata düzeltmeleri

- **skip-gossip** ("Skip Gossip Text", varsayılan kapalı):
  - `"\*...\*"` dizgesi `"*...*"` yapıldı (Lua 5.0 aynı değeri üretiyordu, yeni ayrıştırıcılar hata veriyordu).
  - NPC görev veriyor ya da teslim alıyorsa gossip asla atlanmaz (eskiden satıcı/eğitmen seçeneği seçilip
    görevler görünmeden geçiliyordu).
  - InnkeeperRumors yüklüyse hancı ve uçuş ustalarının ("binder"/"taxi" seçeneği ya da pfQuest verisindeki
    hancı/uçuş ustası adı) gossip'i asla atlanmaz; "söylentiler" seçeneği hem GossipFrame'de hem
    ImmersiveDialogUI'de görünür kalır.
  - En fazla bir seçenek seçilir (eskiden aynı anda birkaç `SelectGossipOption` çağrılabiliyordu).
  - Kalıp ifadeler her seçeneğin kendi başlığıyla karşılaştırılır (eskiden hep ilk seçenek); Latin olmayan
    (Rusça) başlıklar boş dizgeye inip her şeyle eşleşmez.
  - NPC adı `UnitName("npc")` ile okunur (ImmersiveDialogUI açıkken Blizzard GossipFrame güncellenmez).
  - ImmersiveDialogUI ile: atlanacak bir NPC'de diyalog penceresi bir an açılıp kapanabilir; iki eklenti
    aynı seçeneği iki kez seçmez.
- **mouseover** ("Mouseover Cast"): `PlaySound` geçici olarak susturulurken bir hata olursa (fare odağı boş
  ya da başka eklentinin çerçevesinde `label` alanı tablo) global `PlaySound` susturulmuş kalıyordu; artık
  arama korumalı (`pcall`) yapılır ve `PlaySound` her durumda geri yüklenir. /stcasthelp ve /stcastharm
  birim bulunamazsa hata vermez.
- **move-unitframes-extended** ("Movable Unit Frames Extended"): Minimap başka bir arayüz tarafından
  UIParent'e taşındığında (WIIIUI) Ctrl+Shift sürükleme tüm UIParent'i, yani bütün arayüzü kaydırıyor ve
  konumunu kaydediyordu. Mini harita artık yalnızca varsayılan MinimapCluster üzerinden taşınır.
  `ShaguTweaks_config` tablosu değiştirilmez, yalnızca kendi anahtarı eklenir.
- **unitframes-target-buffs** ("Target Buffs Extended"): `TargetDebuffButton_Update` fonksiyonunu zincirsiz
  değiştiriyordu; modüllerin açılma sırasına göre ShaguTweaks "Debuff Timer" ve "Grylls Restyle" kancaları
  kayboluyordu. Artık zincirli. Global `debuffApplications` sızıntısı (yazım hatası) giderildi.
- **unitframes-energy-tick**: tanımsız global `width` okunuyordu (WIIIUI'nin değerini alabiliyordu); kıvılcım
  artık mana çubuğunun gerçek genişliğini kullanır.
- **item-colors-glow** ("Item Rarity Border Glow"):
  - Eşya adına göre bağlantı arama (25818 eşya kimliğini tarar) önbelleğe alındı; zanaat ve geri alım
    pencerelerindeki takılmalar giderildi.
  - Ganimet zamanlayıcısı 1.12'de olmayan `(self, elapsed)` parametrelerini kullanıyordu: hiç durmayan bir
    OnUpdate oluyordu. Ganimet olay işleyicisi `event` parametresi yüzünden LOOT_CLOSED'u hiç görmüyordu.
  - Posta eki kalitesi görünür GameTooltip yerine gizli tarayıcı ipucuyla okunur.
  - Açıkken ShaguTweaks "Item Rarity Borders" aynı kenarlıkları ikinci kez boyamaz; gizli çantalar taranmaz.
  - Zanaat penceresinde henüz bir tarif seçili değilken (pencere bir başlıkta açıldığında ya da beceri
    artınca liste yenilendiğinde) `GetTradeSkillItemLink(nil)` çağrılıyor ve "Usage: GetTradeSkillItemLink"
    hatası veriyordu (satır 849). Artık oyunun kendi seçimine bakılır; seçim yoksa ya da liste dışındaysa
    hiçbir şey boyanmaz.
- **item-colors-extended**: aynı ad önbelleği; tanımsız global `color` okuması kaldırıldı (görünüm aynı).
  Zanaat penceresindeki aynı `GetTradeSkillItemLink(nil)` hatası burada da düzeltildi.
- **improved-castbar** ("Improved Castbar"): uzun büyü adları ("Recipe: Brilliant Smallfish") sağdaki geri
  sayımın altına giriyordu. Ad sığdığı sürece barın ortasında durur; sığmazsa soldan başlar ve geri sayımdan
  önce "..." ile kesilir. Tek satır.
- **actionbar-range-color** ("Range Color"):
  - Menzile geri giren bir düğme, oyun onu o an kullanılamaz saydığında (yetmeyen mana, ölü hedef ...)
    kırmızı kalıyordu; kırmızıyı yalnızca "kullanılabilir" durumu kaldırıyordu. Artık menzile giren düğme
    her zaman oyunun kendi rengini alır (beyaz, az manada mavi, kullanılamazsa gri). Ölü hedef için
    kırmızı boyanmaz.
  - Modül oyunun menzil sayacını her karede sıfırlıyordu: oyunun kendi kırmızı tuş yazısı hiç çalışmıyordu
    ve kontrol her karede yapılıyordu. Artık kendi sayacıyla saniyede 10 kez, oyunun güncellemesinden sonra
    çalışır; tuş yazısı da menzil dışında yine kırmızı olur.
  - Oyun bir olayda düğmeyi yeniden boyadığında (mana, hedef, bekleme süresi) menzil dışındaki düğme bir an
    beyaza dönüp yanıp sönmez.
- **worldmap-reveal** ("WorldMap Reveal", varsayılan açık): ShaguTweaks-extras "Reveal World Map" açıkken
  (varsayılan) kendini kapatır; iki modül haritayı iki kez boyuyor ve iki takım keşif işareti gösteriyordu.
  pfUI'ye ait global ad `pfMapOverlayData` artık yerel.
- **restyle-grylls** ("Grylls Restyle"): Debuff Timer ayarı açıkken hedef debuff süre yazısı düzeltmesi
  her zaman kurulur (eskiden ilk girişte neredeyse hiç kurulmuyordu); nil düğme koruması.
- **actionbar-improved-expbar**: çerçeve adı `"exp"` Lua'nın global `exp()` matematik fonksiyonunu eziyordu;
  çerçeve adsız yapıldı.
- **auction-search-timer**: global `RemainingTimer` sızıntısı giderildi.
- **hide-world-chat**: WORLD_MAP_UPDATE çok sık geldiği için "world" kanalına her seferinde yeniden
  katılıyordu; artık yalnızca zindan içi/dışı durumu değişince ayrılır/katılır.
- **hide-unit-frames**: OnEnter/OnLeave betiği olmayan çerçevelerde hata önlendi.
- **nameplate-lowhealth**: `== ("A" or "B")` mantık hatası düzeltildi (dost oyuncular da mavi renk alır).
- **central-windows**: Blizzard pencere fonksiyonu kancaları ek argümanları da aktarır.

## WIIIUI ile çakışmalar (WIIIUI yüklüyse atlanan kısımlar)

- **central-ui**: oyuncu çerçevesi, mini harita (MinimapCluster) ve buff konumları atlanır; hedef, grup ve
  sohbet yerleşimi sürer.
- **restyle-grylls**: mini harita düzeni (bölge yazısı, posta/izleme/savaş alanı simgeleri), sohbet
  pencerelerinin konumlandırılıp kilitlenmesi ve küçültülmüş aksiyon çubuğu düzeni (cast bar kilidi dâhil) atlanır.
- **move-unitframes-extended**: mini harita ve buff/silah buff'ı taşıma atlanır (WIIIUI yerleştirir);
  grup çerçeveleri taşınabilir kalır.
- **minimap-framerate-latency**: savaş alanı simgesini taşımaz (WIIIUI yerleştirir). Global
  `GetColorGradient` ve çerçeve adları `FPS`/`MS` korunmuştur (MinimapButtonFrame bu adlara bakar).
- **bags-reduced-actionbar / microbuttons-reduced-actionbar**: çanta ve mikro düğmeleri WIIIUI'ye bırakılır.
- **actionbar-mouseover-bar-bottomleft / -bottomright**: fareyle gösterme sürer; pet/duruş çubuğu ve cast bar
  konumlandırması WIIIUI'ye bırakılır.
- **lowhealth** ("Unit Frame Low Health"): oyuncu can çubuğu WIIIUI'nin renklendirmesine bırakılır; hedef sürer.
- **hide-unit-frames**: oyuncu çubukları WIIIUI HUD'u olduğu için modül atlanır.

## Zararsız bırakılan örtüşmeler (bilgi)

- "Unit Frame White Mana" ile ShaguTweaks "Unit Frame Health Colors" aynı fonksiyonu zincirli kancalar;
  ikisi açıksa mana yazısı rengi açılma sırasına göre biraz farklı olabilir.
- "Chat Timestamps" ShaguTweaks-extras'takini ayar listesinde ezer (tek sürüm çalışır).
- "Item Rarity Borders Extended" ile "Item Rarity Border Glow" ikisi açıksa aynı kenarlıkları boyar (hata yok).
- "Modifier Actions" görev ödülünü global `GetQuestReward` ile alır (InnkeeperRumors kancası çalışır).

## Doğrulama

Lua 5.0 tarayıcısı, 5.0 sınır kontrolü, sözdizimi kontrolü ve sahte 1.12 ortamında testler. Oyun içinde
test edilmedi.

## 11 Aralık 2026 incelemesi

- **item-colors-glow** ("Item Rarity Border Glow", açık) ve **item-colors-extended** ("Item Rarity Borders
  Extended", açık) – Zanaat (Craft) penceresi boşken ya da seçili bir satır yokken (örneğin avcının "Beast
  Training" penceresi, henüz öğretilecek bir evcil hayvan yeteneği yokken; ya da seçim kısalan listenin dışında
  kaldığında) seçili olmayan satırın malzemeleri soruluyordu: `GetCraftNumReagents` bir sayı döndürmezse
  "'for' limit must be a number" hatası çıkıyordu. Oyunun kendisi bu durumda hiçbir şey sormuyor; artık bu
  modüller de geçerli bir seçim yoksa boyamayı atlıyor (zanaat penceresi için daha önce yapılan tradeskill
  düzeltmesinin aynısı). Geçerli bir seçimde her şey eskisi gibi.

Doğrulama: Lua 5.0 derleme, tarayıcı ve sınır kontrolü; sahte 1.12 ortamında Lua 5.0 testi (eski kodda hata,
yeni kodda hatasız). Oyun içinde test edilmedi.
