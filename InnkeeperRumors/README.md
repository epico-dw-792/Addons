# Innkeeper Rumors (RPG İlan Panosu)

Hanların ve uçuş ustalarının sana bölgedeki işleri "söylenti" olarak anlattığı bir görev panosu.
Görev verisini **pfQuest**'ten alır ama haritaya canavar/NPC işareti basmaz. Amaç, görevleri bir
RPG oyunundaki gibi "kulaktan dolma" öğrenmek.

Sürüm: 3.0.5 · Gereken: pfQuest, Folio · İsteğe bağlı: pfQuest-vanillaplus, ImmersiveDialogUI, WIIIUI, SadeEkran, AI_VoiceOver, AdventurersJournal

## Söylentiler nasıl duyulur
- Bir **hancıyla** ya da **uçuş ustasıyla** konuş. Konuşma penceresinde
  "I am an adventurer looking for work..." seçeneği çıkar. Seçince pencere Rumors sekmesinde açılır.
  - ImmersiveDialogUI açıksa seçenek onun diyalog listesine eklenir; kapalıysa Blizzard'ın
    konuşma penceresine bir düğme gelir.
  - Uçuş haritası (TaxiFrame) açıkken alttaki düğmeyle de sorabilirsin.
- Söylentiler yalnızca **yerel** görevlerdir: o bölgede başlayan ve işi o bölgede geçen görevler.
  Uzak bölgelerin görevleri ve PvP/savaş alanı görevleri gizlidir (Filter menüsünden açılabilir).
- **Shift+L** Adventurer's Journal'ı açar (L görev kaydını açtığı için). Bu tuş bir kereliğine,
  boşsa ya da eskiden bu addon'a aitse ona verilir; başka bir şeye bağladıysan dokunulmaz.

## Pencere
Her şey ekranın ortasında açılan **tek bir açık kitapta**. 3.0'dan beri görünüşü **Folio**'dan
geliyor (Artisan's Ledger ile aynı): koyu metal çerçeve, sol üstte altın halka içinde sekmenin resmi
(Quests: mavi görev kitabı, Rumors: bira kupası, Journal: kitap, Adventurer's Journal: deri günlük),
metal başlık çubuğunda sekmenin adı, sağ üstte kırmızı X. İçeride yeni arayüzün büyü kitabı:
üstte ahşap bir şerit, iki parşömen sayfa, ortadaki kıvrımda kurdele.
- **Ahşap şerit:** solda arama kutusu ve *Filter*, sol sayfanın ucunda sayılar ("Quests: 12/20"),
  sağ sayfanın üstünde kısa bir bilgi satırı; VoiceOver düğmesi şeridin sağ ucunda.
- **Sol sayfa:** ikonlu bir başlık, altında kıvrık uçlu çizgi, sonra liste. Fareyle üstüne gelinen
  satırın altına yumuşak bir ışık düşer; seçili satırın altında ince altın bir çizgi var. Katlanan
  başlıklarda altın + / −.
- **Sağ sayfa:** seçtiğin şeyin metni; başlığının altında yine kıvrık çizgi. Altta kırmızı düğmeler.
- İnce kaydırma çubukları. Sekmeler pencerenin altından sarkar; açık olan uzun ve beyaz yazılı.
- Bütün yazılar oyunun kendi yazı tiplerinde, gölgesiz koyu mürekkeple: başlıklar Morpheus,
  metin Friz Quadrata 13. Sekmeler: **Quests · Rumors · Journal · Adventurer's Journal** (sonuncusu
  Adventurer's Journal kuruluysa).
Kitabı sürükleyerek taşıyabilirsin; yeri kaydedilir. ESC ya da sağ üst köşedeki X kapatır.

- **Ctrl + fare tekerleği** kitabın üstündeyken onu büyütür/küçültür (0.6–1.5); yeri ve boyu
  kaydedilir. `/rumors reset window` ikisini de sıfırlar.
- Folio yeni bir addon olduğu için oyunu bir kez **tamamen kapatıp açmak** gerekir; `/reload` yetmez.

- **L** (ve menüdeki görev kaydı düğmesi) bu pencereyi **Quests** sekmesinde açar/kapatır.
- Minimap düğmesi, `/rumors` ve hancıya sormak **Rumors** sekmesinde açar.
- Takipçide bir göreve tıklamak pencereyi o görevde açar.
- Başka bir addon Blizzard'ın görev kaydını açmaya çalışırsa onun yerine bu pencere, aynı görevde açılır.

### Quests: Blizzard'ın görev kaydının yerine
Blizzard'ın penceresinde olan her şey:
- Bölge başlıkları altında görevler (başlığa tıkla: katla/aç), seviye renkleri, *Complete / Failed /
  Elite* etiketleri, grupta o görevde olanların sayısı (satırın üstüne gelince isimleri).
- Seçili görevin hedef metni, ilerleme sayıları, süreli görevlerde kalan süre, gereken para,
  açıklaması ve **ödülleri**: seçmeli ve verilen eşyalar Blizzard'ın kendi ödül düğmeleriyle
  (üstüne gel: eşya bilgisi, Shift+tık: sohbete link, Ctrl+tık: deneme kabini), para ve öğretilen büyü.
- Düğmeler: **Show on Map** (pfQuest haritası), **Pin / Unpin** (takipçinin en üstüne sabitle),
  **Share** (grupta), **Abandon** (Blizzard'ın onay penceresiyle; görev eşyalarını da söyler).
- Fazlası: görev metninin altında **sıradaki adımın yeri**, karakterin döndükçe ve yürüdükçe güncellenir
  (`Next: ~290 yd ahead, right - Melenas`, hazır görevde `Turn in: ...`). Görevi bir hancıdan
  duyduysan *"You first heard of it from Innkeeper Keldamyr"*. Ödülü olmayan görevde bunu açıkça
  yazar. AI_VoiceOver'da sesi olan görevlerde oynatma düğmesi. Arama kutusu. Görevde sağ tık:
  sabitle/çöz. Shift+tık: sohbete link.
- Oyunun kendi görev kaydında kapatılmış başlıklar otomatik açılır; böylece takipçiden ve bu
  listeden hiçbir görev saklanmaz.

### Rumors
Hancının anlattıkları. Satırda seviye, başlık ve sana olan canlı mesafe.
- Tıklayınca parşömende, bir söylenti gibi: hancının ağzından bir cümle (*"Word is that Moon
  Priestess Amara in Dolanaar is looking for someone to slay 6 Gnarlpine Ambushers."*), kimin
  anlattığı, **ne ödediği**, kimi nerede bulacağın, **senden canlı yön** (`From here: ~300 yd
  ahead, right`), iş bitince kime gidileceği, hangi görevin devamı olduğu, görevi verenin kendi
  sözleri (*In their own words*) ve yapılacak iş.
- **Ödül:** pfQuest'in verisinde ödül yok. Bu yüzden ödülü, bir görevi senin karakterlerinden biri
  bir NPC'nin penceresinde görünce (teklif ya da teslim) ya da görev kaydında görev açıkken öğrenir
  ve bütün karakterlerin için hatırlar. O zamana kadar *"What it pays, nobody could say"* yazar.
- VoiceOver yok: henüz tanışmadığın birinin sesini duymak olmaz. Ses yalnızca Quests sekmesinde,
  görevi aldıktan sonra.
- Düğmeler: **Show on Map**, **Hide Rumor / Restore**, **Mark as Done** (addon yokken bitirdiğin görev).
- Satırda: Shift+tık link, Ctrl+tık "zaten yaptım", sağ tık gizle.
- **Filter** menüsü: uzak işler, düşük seviye söylentiler, gizlenenler (ayrı başlık altında),
  sıralama (seviye / mesafe / isim).
- Hiç hancıya sormadıysan kimden sorman gerektiğini söyler.

### Journal
Bitirdiğin görevler, aldığın bölgenin başlığı altında (en son bölge üstte).
- Parşömende bir günlük gibi anlatılır: *"Innkeeper Keldamyr had told me someone needed help. I went
  to Moon Priestess Amara in Dolanaar, who needed someone to slay 6 Gnarlpine Ambushers. When it
  was done I went to Moon Priestess Amara in Dolanaar. For my trouble I was given [Shimmering
  Boots] and 15 silver."* Ardından onun son sözleri, görevin başlangıcı ve yapılan iş.
  (Ödül ve "kim anlattı" bilgisi 2.6'dan sonra teslim edilen görevlerde var.)
- **Read the Day:** Adventurer's Journal'ı görevin bittiği günün sayfasında açar.
- **Forget** kaydı siler (pfQuest'in kaydettiği eski görevler pfQuest'ten silinir).

## Blizzard'ın görev kaydı
Penceresine dokunulmuyor. `/rumors classic` ile bir kereliğine, `/rumors questlog` ile kalıcı olarak
L tuşuna geri verilebilir. Açıkken görev metninin altında yine sıradaki adımın yeri yazar ve
"Track Quest" yazısı "Pin to tracker" olur.

## Görev takipçisi
Ekranın **sağ kenarına sabit**, üstünde taşıdığın **bütün** görevler. 3.0: yeni arayüzün
takipçisi gibi, "Quests" altın bir çubuğun üstünde (ucunda katlama düğmesi), "Pinned" / bölge adı /
"Elsewhere" koyu çubuklarda, her görevin önünde yuvarlak bir işaret: üzerinde çalıştığın görevde
noktalar, teslime hazır görevde altın "?". Başlığından sürükleyince
yalnızca yukarı-aşağı gider, ekrandan çıkmaz. **Kısa düzen**: görev başlığı, altında yalnızca kalan
işler, sığdıkça yan yana (`Raven Claw Talisman 0/1,  Black Feather Quill 0/1`); uzun metinler
kesilmez, alt satıra geçer. Biten hedefler yazılmaz, diğer bölgeler kapalı gelir. Yön ve mesafe
takipçide yok, görev kaydında. Eski uzun düzen: `/rumors tracker full` (geri: `compact`).
- En üstte **sabitlediklerin** ("Pinned"), sonra bulunduğun bölgenin görevleri, hedefleri ve
  ilerleme sayılarıyla. Teslime hazır görevler en başta ve kime teslim edileceği yazıyor.
- Diğer bölgelerin görevleri "Elsewhere" altında tek satır. Tıklayınca açılır/kapanır.
- Göreve tıkla: pencerede açılır. Shift+tık: sohbete link. **Sağ tık: en üste sabitle / çöz.**
- Başlığa tıkla: katla. Başlığı sürükle: yukarı-aşağı taşı; bıraktığın anda yerinde kalır.
  Tutarken solmaz; bir şekilde fareden ayrılmazsa ekranda herhangi bir yere bir kez tıklamak onu
  bırakır (20 saniyeden uzun tutulursa kendiliğinden de bırakır). **Başlıkta fare tekerleği: yazı boyutu**
  (9–16, varsayılan 11). Başlığa sağ tık: görev kaydı.
- SadeEkran kuruluysa arayüzle birlikte solar. Bir görev ilerleyince 6 saniye görünür, fare
  üstüne gelince ve görev kaydı (L) açıkken geri gelir. Çantalar (B), büyü kitabı ya da imleçteki
  bir eşya çubukları geri getirir ama takipçiyi getirmez. Solukken tıklamalar altındaki dünyaya geçer.
- Blizzard'ın kendi takipçisi bu açıkken gizlenir. pfQuest'in takipçisi zaten kapalı.

## Komutlar
| Komut | Ne yapar |
|---|---|
| `/rumors` | Pencereyi Rumors sekmesinde aç/kapat |
| `/rumors quests` · `/rumors journal` | Pencereyi o sekmede aç |
| `/rumors classic` | Blizzard'ın görev kaydını bir kereliğine aç |
| `/rumors questlog` | L tuşu: bu pencere ↔ Blizzard'ın görev kaydı |
| `/rumors scale <0.5-1.6>` | Pencere boyutu (Ctrl + fare tekerleği de olur) |
| `/rumors reset window` | Kitabı ekranın ortasına ve varsayılan boyuna geri koy |
| `/rumors board` | Eski ayrı pano ↔ yeni pencere |
| `/rumors sort level\|distance\|name` | Söylenti sıralaması |
| `/rumors radius <10-100>` | Söylentilerin ne kadar uzağa ulaşacağı |
| `/rumors tracker` | Görev takipçisini aç/kapat |
| `/rumors tracker size <9-16>` | Takipçinin yazı boyutu (başlıkta fare tekerleği de olur) |
| `/rumors tracker compass` | Görev kaydındaki yönler karaktere göre (ahead/left) ya da pusulaya göre (N/E) |
| `/rumors tracker full` · `compact` | Her hedef ayrı satırda / görev başına iki satır |
| `/rumors tracker unpin` | Bütün sabitlemeleri kaldır |
| `/rumors tracker reset` | Takipçiyi yerine, boyutuna ve yazı boyutuna döndür |
| `/rumors tracker scale <0.6-1.8>` | Takipçinin bütün boyutu |
| `/rumors minimap` | Minimap düğmesini göster/gizle |
| `/rumors unhide` | Gizlenen bütün söylentileri geri getir |
| `/rumors clearjournal` | Günlüğü boşalt |
| `/rumors forget` | Hancıların anlattığı her şeyi unut |

`/rumours` da çalışır.

## Bu kurulumdaki diğer addon'larla uyumu
- **pfQuest / pfQuest-vanillaplus:** görev, NPC ve bölge verisi buradan gelir. Vanilla Plus'ın özel
  görevleri de dahil.
- **ImmersiveDialogUI:** "söylenti" seçeneği onun diyalog listesine eklenir.
- **CinematicTravel:** kamp ateşi dinlenmesinde kitabı açar (eski pano adıyla, `InnkeeperRumorBoard`;
  3.0.5'ten beri pano, yeni pencere açıkken onun yerine cevap verir).
- **WIIIUI:** sohbet pencerelerini DIALOG katmanına taşır. Eski pano da DIALOG katmanında açılır.
  Takipçi ve görev kaydı oyuncunun yerini dünya haritasını oynatmadan okur; haritanın her
  değişiminde WIIIUI aksiyon çubuklarını yeniden dizdiği için bu önemli.
- **AI_VoiceOver:** Quests sekmesinde sesi olan görevlerin önünde ve sağ sayfanın başında oynatma
  düğmesi (VoiceOver'ın kendi ses kuyruğu ve NPC portresiyle). Blizzard'ın görev kaydındaki düğmeleri de durur.
- **pfQuest:** haritası "Show on Map" ile açılır. Blizzard'ın görev kaydındaki düğmeleri ve çeviri
  özelliği bozulmaz; çeviri açıksa o pencerede görev metnine yön satırı eklenmez.
- **MinimapButtonFrame:** minimap düğmesini toplayabilir. Toplarsa düğmeyi sürükleyerek konumlamak
  yerine MBF'nin kutusundan açarsın.
- Görev teslimini kaydetmek için `GetQuestReward` fonksiyonuna zincirli bir kanca takar; diğer
  addon'ların teslim düğmeleri de çalışmaya devam eder.

## Adventurer's Journal ile bağlantı
İkisi de kuruluysa:
- Günlük kitabın **4. sekmesi**: *Adventurer's Journal*. Solda günler (en yenisi üstte, yanında o
  günün bölgesi), sağda o günün sayfası paragraf paragraf. Arama kutusu sayfaların içini de arar.
  Altta **Today** (en yeni gün), **Add Note** (kendi satırını yaz: Enter yazar, Esc vazgeçer),
  **Older / Newer**.
- **Shift+L** ve `/rumors adventure` kitabı bu sekmede açar; açıkken Shift+L kapatır.
- Günlüğün kendi penceresini istersen: `/journal window` (geri almak için tekrar).
- Hancıya iş sorduğunda günlüğe yazılır: *"Over a drink, Innkeeper Keldamyr shared the talk of
  Teldrassil. 5 tasks, by the sound of it."*
- Bir hancının anlattığı görevi aldığında günlük kimden duyduğunu yazar: *"It was Innkeeper
  Keldamyr who had put me onto it."*
- Teslimde günlük aldığın ödülü yazar: *"For my trouble I was given [Shimmering Boots]."*
- Journal sekmesindeki **Read the Day** 4. sekmeye o günün sayfasında geçer.

## Kayıtlı veriler
`InnkeeperRumors_DB` ve `InnkeeperRumors_LastZone` (karakter başına), `InnkeeperRumors_Lore`
(hesap geneli: görevlerin ödülleri, bütün karakterlerin için). 1.x sürümünden kalan veriler ilk
açılışta otomatik taşınır.

## Bu kurulumda yapılan değişiklikler
- 2.0–2.2: baştan yazıldı. Yerel görev filtresi, PvP filtresi, "yapıldı" işaretleme, gizlenenler
  sekmesi, pfQuest geçmişinin günlükte görünmesi, Vanilla Plus verisi, hız iyileştirmeleri eklendi.
- 2.2.1: pano DIALOG katmanına alındı. WIIIUI'nin sohbet pencereleri artık panonun üstüne binmiyor.
- 2.2.2: ImmersiveDialogUI açıkken ekranın solunda çıkan fazladan "Ask about rumors" düğmesi
  kaldırıldı; söylenti seçeneği yalnızca diyalog listesinde. Başkentteki görev verenlerin yeri artık
  boş kalmıyor (örnek: Dolanaar'dan bakınca Sister Aquinne için "Darnassus" yazıyor).
- 2.3.0: Ekran görev takipçisi (`Tracker.lua`). Görev kaydı listesi 6 yerine 16 satır (`QuestLog.lua`). Pano daha büyük: yazılar 2 punto büyüdü, satırlar
  genişledi, varsayılan boyut 1.1 (`/rumors scale` ile 1.6'ya kadar). Shift+L kısayolu.
- 2.4.0: Söylentiler ve günlük görev kaydının (L) içinde: Quests / Rumors / Journal sekmeleri, aynı
  sanatla. Hancının ağzından söylenti metni, canlı mesafe ve yön. AI_VoiceOver düğmeleri Rumors ve
  Journal'da. Günlük teslim anını hatırlıyor (kime, nerede, son sözleri). Quests sekmesinde görev
  metninin altında sıradaki adımın yeri; "Track Quest" → "Pin to tracker". Takipçi: yazı bir boy
  küçüldü ve ayarlanabilir, sabitleme, karaktere göre dönen canlı yön. Takipçi artık dünya haritasını
  1,5 saniyede bir yeniden ayarlamıyor (her ayar WORLD_MAP_UPDATE tetikleyebiliyor, WIIIUI de bu olayda
  aksiyon çubuklarını yeniden diziyor). Eski pano `/rumors board` ile duruyor.
- 2.4.1: Geri adım. Pano yine ekranın ortasında açılıyor (Shift+L, minimap, hancı). Blizzard'ın görev
  kaydına dokunulmuyor: sekmeler ve uzatılmış liste varsayılan olarak kapalı. Takipçi, günlükteki
  teslim hatırası ve görev metnindeki yön satırı kaldı.
- 2.5.0: Tek pencere. Söylentiler, görev kaydı ve günlük ekranın ortasında aynı pencerede; sağda
  Blizzard'ın görev kaydı parşömeni. L tuşu bu pencerenin Quests sekmesini açıyor ve Blizzard'ın
  görev kaydının yaptığı her şeyi yapıyor (ödüller, süre, grup, Share, Abandon). 2.4'teki
  görev kaydı sekmeleri ve uzatılmış liste kaldırıldı.
- 2.6.0: Quests sekmesi ilk sırada. Parşömenin üstündeki örümcek ağlı koyu kısım kesildi, metin
  sayfanın içinde ve cildin sağında başlıyor; pencere biraz büyüdü. VoiceOver düğmeleri boş satırlarda
  kalmıyor ve söylentilerde yok. Ödülsüz görevde bunu yazıyor. Söylentiler ve günlük hikâye gibi
  yazılıyor; ödüller öğreniliyor ve hatırlanıyor; görevi kimden duyduğun görev kaydına ve günlüğe
  taşınıyor. Takipçi kısa düzende. Shift+L Adventurer's Journal'a geçti, iki addon birbirine bağlandı.
- 2.7.0: Pencere baştan çizildi: yan yana iki kitap sayfası, Blizzard'ın kitap/mektup sanatı kendi
  boyutunda, şeffaf yer yok; liste de metin de parşömen üstünde koyu mürekkeple. VoiceOver yalnızca
  Quests'te. Takipçi ekranın sağ kenarına sabit (yukarı-aşağı taşınır), uzun metinleri alt satıra
  geçiriyor, yön ve mesafe artık yalnızca görev kaydında. Oyunun yazı tipinde olmayan "·" işareti
  kaldırıldı.
- 2.8.0: Pencere tek bir açık kitap: deri cilt, sol ve sağ yaprak, ortada cilt yeri; resmi addon'un
  kendi çizimi, bulanıklaşmadan. Çift portre ve çift başlık kalktı. Bütün yazılar gölgesiz koyu
  mürekkeple, kalın ya da silik yazı yok (Adventurer's Journal 1.3'te de aynısı). Ctrl + fare
  tekerleği kitabı büyütüp küçültüyor; kitap öncekinden büyük. Takipçiyi sürüklerken bazen fareye
  yapışıp bırakınca da peşinden gelmesi düzeltildi.
- 2.9.0: Adventurer's Journal kitabın 4. sekmesi oldu (Shift+L oraya açar, Read the Day oraya geçer,
  Add Note ile kendi satırını yazarsın). Takipçinin fareye yapışmasının asıl sebebi bulundu:
  sürüklerken imleç takipçiden kayınca SadeEkran onu soldururdu, solan takipçi fareyi dinlemeyi
  bırakır ve tuşun bırakıldığını hiç duymazdı. Artık tutulurken solmuyor, fareyi dinlemeyi
  bırakmıyor; yine de takılırsa bir tık bırakıyor.
- 3.0.0: Yeni görünüş, **Folio** ile (yeni ortak addon; Artisan's Ledger ve Adventurer's Journal da
  aynısını giyiyor): metal çerçeve, portre halkası ve sekmeye göre değişen resmi, kırmızı kapatma
  düğmesi, alttan sarkan sekmeler, büyü kitabının sayfaları ve kurdelesi, ahşap şeritte arama ve
  filtre, kıvrık çizgili başlıklar, kırmızı düğmeler, ince kaydırma çubukları. Takipçide altın başlık
  çubuğu, grup çubukları ve görev işaretleri. Eski ayrı pano da metal çerçevede. Pencere 1000x560.
  `/rumors tabs` artık gerekmiyor.
- 3.0.4: Çantaları açınca (B) SadeEkran çubukları geri getiriyordu, sağdaki görev takipçisi de onlarla
  geliyordu. Artık takipçi gizli kalıyor; fareyle üstüne gelince ya da görev kaydı (L) açıkken görünüyor.
  Savaş, hedef, büyü yapma ve Alt tuşu onu eskisi gibi getirir. SadeEkran 1.0.6 gerekir (eskisiyle eski davranış).
- 3.0.3: Oyun bir ödül eşyasını henüz yüklememişken adı boş geliyordu ve "[]" olarak kaydediliyordu; söylenti de
  "They say it pays [] or [], your pick" diyordu. Artık adı gelmeyen eşya kaydedilmiyor; eksik bir kayıt,
  adlarıyla kaydedilmiş eskisinin üstüne yazılmıyor. Eski sürümlerden kalan adsız kayıtlar "your pick of two things"
  diye anlatılıyor, eşyalar görüldüğünde adları geliyor.
- 3.0.2: Halkadaki resimler aynı boyda (Rumors'un kupası ve Journal'ın resmi artık büyük durmuyor).
  Journal'ın resmi bir parşömen rulosu, Adventurer's Journal'ın deri kitabından ayrı. Listede bölge
  başlıkları ince bir şeridin üstünde.
- 3.0.1: Ortadaki kurdele düzgün (Folio 1.1). Sol sayfanın başlığındaki resim her sekmede halkadaki
  resimle aynı: Quests mavi görev kitabı, Rumors kupa, Journal kitap, Adventurer's Journal deri günlük.

## 11 Aralık 2026 incelemesi
- **Kamp ateşi (CinematicTravel):** CinematicTravel kitabı hâlâ eski panonun adıyla açıp kapatıyor ve
  "pano açık mı" diye bakıyor. 2.5'ten beri söylentiler yeni pencerede açıldığı için pano hep kapalı
  görünüyordu: ateşin başına oturunca arayüz bir an gizlenip hemen geri geliyor, huzur modu hiç
  başlamıyordu. Artık yeni pencere açıkken pano "açık" diyor, CinematicTravel'ın kapatma isteği
  pencereyi kapatıyor; söylenti duyulmamış bir bölgede kitap Quests sekmesinde açılıyor. Eski pano
  (`/rumors board`) kullanılıyorsa davranış aynı.
- **Görev alma:** bir görevi aldığında "bunu hangi hancı anlatmıştı" araması korumasızdı; orada bir
  hata çıksaydı görev hiç alınamazdı. Artık arama `pcall` içinde, oyunun `AcceptQuest`'i her zaman çağrılıyor.
- **Reddedilen teslim:** görevi kimden duyduğun bilgisi teslim düğmesine basıldığı anda siliniyordu.
  Oyun teslimi kabul etmezse (çanta dolu) bu bilgi kayboluyordu: görev kaydındaki "You first heard of it
  from ..." satırı ve günlükteki "... had told me" cümlesi gidiyordu. Artık görev gerçekten görev
  kaydından çıkınca siliniyor.
- **Sürüm:** `/rumors` yardımı sürümü "v2.9.0" yazıyordu; artık .toc ile aynı (3.0.5).

## 12 Aralık 2026 (3.0.6)
- Görev penceresi açıkken bir NPC ile konuşunca ImmersiveDialogUI pencereyi gizliyor. O sırada alınan ya da teslim
  edilen görev için pencere yenilenmiyordu; konuşma bitince eski listeyle geri geliyordu (yeni görev yok, teslim
  edilen hâlâ listede) ve bir sonraki görev değişikliğine kadar öyle kalıyordu. Uçuş ve Alt+Z için de aynısı.
  Artık pencere gizliyken gelen değişiklik not ediliyor, pencere geri gelince bir kez yenileniyor.

## 12 Aralık 2026 (3.1.0): görev takipçisi sağa yaslı
- Takipçideki bütün yazılar sağa yaslı; ekranın sağ kenarına dayanıyorlar. Görev işaretleri ve başlıktaki katlama
  düğmesi sağda tek bir sütunda. Başlık çubuğu aynalandı, süslemesi boş tarafta kalıyor.
- Takipçi artık en uzun satırı kadar geniş: kısa görevlerde daralıyor (en az 150), uzun bir satırda genişliyor ama
  en çok 300'e kadar; daha uzun satırlar eskisi gibi alt satıra geçiyor. Sağ kenara bağlı olduğu için hep sola
  doğru büyüyüp küçülüyor; yeri değişmiyor.
- `/rumors tracker width <200-420>`: uzun satırlar için en çok ne kadar genişleyeceği (varsayılan 300).
  `/rumors tracker reset` bunu da varsayılana döndürür.

