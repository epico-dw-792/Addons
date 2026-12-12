# WIIIUI — bu kurulumda yapılan değişiklikler

Orijinal: Fiur'un WIIIUI'si (GitHub master, 2026-11-05). Görünüm ve ayarlar değişmedi.

## Eklenenler

- **Sınıf barı (WIIIUI_ClassBar.lua):** Oyunun duruş barı sadece duruşları, formları ve gizlenmeyi
  tutar; savaşçı, druid ve rogue onu kendileri doldurur. Avcının aspect'leri, paladinin auraları,
  şamanın Ghost Wolf'u ve rahibin Shadowform'u 1.12'de sıradan büyüdür; bu sınıflarda WIIIUI'nin
  "Shapeshift/Aura" barı boş kalıyordu. Artık o bar bu büyülerle doluyor:
  - Aynı yerde (varsayılan olarak minimap'in üstünde) durur, WIIIUI ayarlarındaki aynı
    "Shapeshift/Aura Pos." düğmesiyle yeri değişir (5. konum gizler), oyunun kendi duruş düğmesi
    görünümündedir.
  - Tıklayınca büyüyü (bildiğin en yüksek rütbe) kullanır; sürükleyince aksiyon barına koyabilirsin.
  - Açık olan aspect ya da aura parlak görünür; bekleme süreleri gösterilir.
  - Tuş Atamaları'ndaki "Shapeshift button 1-10" tuşları da bu barı kullanır.
  - Oyunun o karakter için kendi duruşları varsa bu bar hiç görünmez.
  - Minimap'in ve portrenin üstünde (1. ve 2. konum) oyunun duruş barından 16 birim yukarıda ve
    çerçevenin yapraklarının önünde durur. `/classbar up <sayı>` ile yukarı ya da aşağı alınır
    (-20 ile 80 arası, karakter başına kaydedilir); `/classbar up reset` varsayılana döndürür.
  - Büyü adları İngilizce istemciye göre (WIIIUI'nin geri kalanı gibi).

## Hata düzeltmeleri

- **"Shapeshift/Aura Pos." 3. ve 4. konum, duruşu olmayan sınıflarda** (avcı, büyücü, rahip, warlock):
  WIIIUI son duruş düğmesinin genişliğini ölçmeye çalışıyordu, düğme olmayınca
  `WIIIUI.lua:3376` / `3382: attempt to index field '?'` hatası veriyordu. Hata WIIIUI'nin geri kalan
  yerleşimini durduruyordu: simgeler yerinden kayıyor, aksiyon çubukları gelmiyor, hata her karede
  tekrarlanıyordu. Artık düğme yoksa genişlik 0 sayılır ve yerleşim tamamlanır.
- **Shapeshift/Aspect barı yerinden kayıyordu:** Blizzard'ın kendi arayüzü (UIParent_ManageFramePositions,
  ShapeshiftBar_UpdatePosition), görev takipçisi güncellendiğinde, pet barı açılıp kapandığında, izlenen
  itibar ya da alt aksiyon barları değiştiğinde bu barı ana menü barına geri bağlıyordu. Bar, WIIIUI
  ayarlarında seçilen yerden (Shapeshift Aura Position) kayıp bir sonraki büyü değişimine kadar ortadan
  kayboluyordu. WIIIUI barı yerleştirdiği sürece (1-4. seçenekler) bu geri bağlamalar artık yok sayılıyor.
  1. ve 2. seçenekler ayrıca önceki bağlantıları temizliyor; seçenekler arasında geçince bar artık
  iki noktaya birden bağlı kalmıyor.
- **Sol el silah hızı:** silah simgesinin ipucunda sol el (offhand) saldırı hızı hep `0` görünüyordu,
  sol elin DPS'i de sağ elin hızıyla hesaplanıyordu. Artık iki elin hızı ve DPS'i ayrı ayrı doğru
  gösteriliyor. Değişiklik WIIIUI.xml'deki üç silah simgesinde yapıldı.
- **Yetenek (Talent) düğmesi:** 10. seviyenin altındaki karakterlerde, 2 saniye sonra durması gereken
  bir döngü hiç durmuyordu ve her karede düğmeyi gizleyip gösteriyordu. Artık 2 saniye sonra duruyor.
- **Düşük can uyarısı:** ölüp dirildikten sonra portredeki kırmızı nabız efekti bir daha
  başlamayabiliyordu. Artık ölümde sıfırlanıyor.
- **Geçici silah büyüsü (TempEnchant) simgeleri:** WIIIUI bunların gösterilme/gizlenme betiklerini,
  önceden kurulmuş betiği silerek değiştiriyordu. Artık önceki betiği de çağırıyor ve yalnızca bir kez
  kuruluyor.

## Performans
- Silah/büyü gücü simgeleri, her buff/debuff değişiminde (UNIT_AURA) ve saldırı gücü değişiminde
  üç simgenin bütün yerleşimini baştan kuruyordu. "Spell power" ve "Heal" simgelerinde bu, her
  seferinde bütün ekipman ve yetenekleri tarayan bir ipucu taramasıydı. Savaşta saniyede onlarca kez
  oluyordu. Artık aynı anda gelen olaylar birleştiriliyor ve her simge en fazla 0,2 saniyede bir
  yenileniyor. Mermi (ammo) sayacı yine 2 saniye sonra ikinci kez güncelleniyor.
- Olay kayıtları ve olay fonksiyonu her yenilemede yeniden oluşturuluyordu. Artık simge başına bir
  kez kuruluyor.

## Evcil hayvan çerçevesi ve çubuğu (WIIIUI_PetBar.lua)
WIIIUI evcil hayvan çerçevesini portrenin üstüne, on düğmesini de altına koyuyor (`AlignPetFrames`).
Bu dosya onun ardından çalışıyor:
- Evcil hayvan çerçevesi %130 büyüklükte. Sol alt köşesi WIIIUI'nin koyduğu yerde kalıyor, yukarı ve sağa
  doğru büyüyor.
- Düğmeler %75 büyüklükte ve birbirine daha yakın: on düğme 345 yerine 265 genişlikte. Yapraklara
  çarpmasın diye 20 sağa, 10 yukarı alındı.
- Çerçevenin yanında hayvanın buff'ları (üst sıra, en çok 8) ve debuff'ları (alt sıra, en çok 8, türünün
  renginde çerçeveyle). Üstüne gelince ipucu çıkıyor. Oyun orada sadece 4 buff gösteriyordu, debuff hiç
  göstermiyordu; o 4 simge artık gizli.
- Süresi oyun verisinde (Vanilla Plus patch-3, Spell.dbc) olan buff'larda kalan saniye yazıyor: Feed Pet
  Effect 20 sn, Mend Pet 10, Bestial Wrath 30, Frenzy 15, Dash/Dive 15, Furious Howl 10, Pack Tactics 10,
  Battle Squawk 2 dk, Eyes of the Beast 3 dk. Oyun bir addona evcil hayvanın buff'ının ne kadar kaldığını
  söylemiyor; süre buff'ın geldiği andan sayılıyor. Yeniden yedirince savaş kaydındaki "... gains Feed Pet
  Effect." satırıyla baştan başlıyor. /reload öncesinden kalan bir buff'ta, yeniden gelene kadar süre yazmaz.
- Hepsi evcil hayvan çerçevesinin çocuğu: çerçeveyle gelip gidiyor, Sade Ekran'la birlikte soluyor.
- Ayarlar (karakter başına, `wc3UI_Options`): `/petbar frame <80-200>` çerçevenin büyüklüğü,
  `/petbar size <50-120>` düğmelerin büyüklüğü, `/petbar right <-40..150>`, `/petbar up <-40..80>`,
  `/petbar reset`. `/petbar` tek başına şu anki değerleri yazar.

## Diğer addon'larla uyum
- WIIIUI bazı geçici değişkenleri yanlışlıkla genel (global) yapıyordu: `r, g, b, a`, `width`, `size`,
  `spacing`, `children`, `editbox`, `top`, `__` ve birkaç yerleşim değişkeni. Aynı adları başka
  addon'lar da kullanıyor (pfQuest, ShaguTweaks, GFW_FeedOMatic), birbirlerinin değerlerini
  okuyabiliyorlardı. Bunlar artık fonksiyonların içinde yerel.
- Yeni genel ad: `WIIIUI_QueueWeaponFrame` (silah simgesi yenileme kuyruğu).
- Evcil hayvan için yeni genel adlar: `WIIIUI_PetHidden`, `WIIIUI_PetAuraTip`, `WIIIUI_PetAuras`,
  `WIIIUI_PetBuff1-8`, `WIIIUI_PetDebuff1-8`, `WIIIUI_PetBarEvents`, `/petbar`. `AlignPetFrames` sarmalanıyor.

## Bilerek dokunulmayanlar
- Sohbet pencereleri DIALOG katmanında kalıyor (WIIIUI'nin tasarımı). InnkeeperRumors panosu da
  DIALOG'a taşındı, sohbetin altında kalmasın diye.
- "Server is V+" seçeneği büyü gücüne INT×0,33 ekliyor. Bu Vanilla Plus'a özel bir hesap; değişmedi.
- Zırh simgesindeki azaltma yüzdesi Blizzard'ın karakter penceresiyle aynı formülü kullanıyor,
  ipucundaki değer ise 60. seviye saldırgana göre. İkisi bilerek farklı bırakıldı.
- UnitXP_SP3 DLL'i `UnitXP` fonksiyonunu genişletiyor, ama yalnızca en az iki parametreli SP3
  komutlarında devreye giriyor. WIIIUI'nin XP çubuğu `UnitXP("player")` kullanıyor; bu çağrı oyunun
  kendi fonksiyonuna gidiyor. Değişiklik gerekmedi.

## 11 Aralık 2026 incelemesi

- **WIIIUI.lua iki kez yükleniyordu:** hem `.toc` dosyası hem `WIIIUI.xml` (`<Script file="WIIIUI.lua"/>`)
  aynı dosyayı yüklüyordu. 190 KB'lık dosya her girişte ve /reload'da iki kez okunuyor, ilk kopya boşa
  gidiyordu. Artık `.toc`'ta yalnızca `WIIIUI.xml` var; dosya bir kez, XML'in içinden yükleniyor. Çalışan
  kod aynı (oyun zaten ikinci kopyayı kullanıyordu).
- **Düşük can nabzı:** can eşiğin altındayken gelen her can değişimi (`UNIT_HEALTH`) nabzı yeniden
  "kırmızıya doğru" çeviriyordu. Savaşta portrenin arkası siyahtan kırmızıya atmak yerine hep kırmızıya
  yakın titriyordu. Artık yön yalnızca nabız başlarken ayarlanıyor; savaşta da tam siyah-kırmızı atıyor.
- **Dinlenmiş (rested) XP kısmı:** XP çubuğundaki rested kısmı yalnızca dinlenme değeri değişince
  (`UPDATE_EXHAUSTION`) yeniden çiziliyordu. Görev teslim edince ya da seviye atlayınca XP değişiyor ama
  rested kısmı eski yerinde kalıyor, XP'nin altında kayboluyordu. Artık oyunun kendi çubuğu gibi her XP
  değişiminde ve seviye atlayınca da yeniden çiziliyor.
- **Ayar kutuları boş bırakılınca:** WIIIUI ayarlarında "Align Castbar", "HP Warning Threshold %",
  "Black bg chat width" ya da portre X/Y kutusu silinip Enter'a (ya da Apply'a) basılınca değer boş
  (`nil`) kaydediliyordu. Sonuç Lua hatasıydı; cast bar kutusunda hata her karede tekrarlanıyor,
  yerleşim yarıda kalıyor ve sonraki girişlerde de bozuluyordu. Artık kutu boşsa kayıtlı değer
  korunuyor ve kutuya geri yazılıyor. Sayı yazınca eskisi gibi çalışıyor.
- **"Center UI, no chat area" ile Apply:** bu orta yerleşim oturum başına bir kez kuruluyor. Apply (ya da
  tema değişimi) sağ bölümü yeniden kurunca orta yerleşim bozuluyor ve /reload'a kadar öyle kalıyordu.
  Bu değişmedi (düzeltmek yerleşimi baştan kurmayı gerektiriyor), ama artık sohbette
  "PLEASE RELOAD UI TO APPLY CHANGE" uyarısı çıkıyor.

## 12 Aralık 2026: aspect/duruş barı sola kaymasın
- **Sorun:** Nadiren, örneğin bir NPC ile konuşurken görev teslim edip seviye atlayınca, aspect barı
  (duruş barı) ekranın en soluna kayıyordu; bir süre sonra kendi kendine yerine dönüyordu.
- **Neden:** ImmersiveDialogUI konuşma sırasında arayüzün tamamını gizliyor (minimap ve portre dahil).
  Cinematic Travel uçuşta ve Alt+Z de aynısını yapıyor. Bu sırada büyüler, harita ya da aksiyon barı
  değişirse (seviye atlamak, görev teslim etmek) WIIIUI barı yeniden yerleştiriyor. Minimap o an
  görünmediği için WIIIUI barı "minimap yok" yerine koyuyordu: ekranın en solu. Bir sonraki
  yerleştirmede (örneğin bir harita güncellemesi) doğru yerine dönüyordu.
- **Düzeltme:** 1. konumda (minimap'in üstü) bar her zaman minimap'e, 2. konumda (portrenin üstü) her
  zaman portreye bağlanıyor; o an geçici olarak gizli olsalar da. WIIIUI ikisini de kendisi hiç gizlemiyor,
  arayüz geri geldiği anda bar doğru yerde. 3, 4 ve 5. konumlar değişmedi.
- Test: arayüz gizliyken yerleştirme eski kodda barı ekranın soluna koyuyor, yenisinde minimap'in üstünde
  tutuyor.

## 12 Aralık 2026: konuşma, uçuş ve Alt+Z sırasında hiçbir şey açılmıyor
- **Sorun:** WIIIUI bazı parçalarını sıradan olaylarda yeniden yerleştiriyor: büyüler değişince, harita
  güncellenince, aksiyon barı ya da evcil hayvan değişince. Bunu yaparken parçayı `Show()` ile açıyor. Konuşma
  (ImmersiveDialogUI), uçuş (Cinematic Travel) ya da Alt+Z sırasında bu olaylar gelince mikro düğmeler, aspect
  barı ve evcil hayvan çerçevesi sahnenin ortasında beliriyordu. Mikro düğmeler o an gizli olduğu için sohbete
  yanlışlıkla "PLEASE RELOAD UI TO DISPLAY MICROBUTTONS AGAIN" yazılıyordu.
- **Düzeltme:** `WIIIUI_SceneUp()` sahnenin sürüp sürmediğini söylüyor (konuşma penceresi, uçuş, Alt+Z). Sahne
  sürerken bu üç yerleştirme (mikro düğmeler, evcil hayvan çerçevesi, aspect/duruş barı) bekletiliyor ve sahne
  bitince bir kez yapılıyor. ImmersiveDialogUI konuşma bitince zaten `WIIIUI_FlushPendingShows`'u çağırıyordu,
  ama WIIIUI'de böyle bir fonksiyon yoktu; artık var. Uçuş ve Alt+Z için küçük bir bekçi çerçeve sahnenin
  bitişini fark ediyor. Sınıf barı (aspect'ler) da sahne sırasında kendini açmıyor.

## 12 Aralık 2026: "Center UI, no chat area" sol altta
- Sohbet alanı olmayan iki yerleşim ("Center UI, no chat area" ve "... and no extra inventory") artık ekranın
  **sol altında** duruyor: minimap en solda (MOBA oyunlarındaki gibi), ekranın ortası boş. Bu, WIIIUI'nin bütün
  arayüzü zaten kurduğu yer: arayüz her UI ölçeğinde sol kenardan kuruluyor, bu yerleşimlerde sonradan ortaya
  kaydırılıyordu. Artık o kaydırma yapılmıyor; hiçbir parçanın yeri yeniden hesaplanmadı.
- Evcil hayvan çerçevesi, aspect barı, mikro düğmeler, envanter ve XP çubuğu arayüze bağlı olduğu için onunla
  birlikte gidiyor. Büyü çubuğu (cast bar) ekranın ortasında kalıyor.
- `/wc3ui center` eski ortalı yerleşime, `/wc3ui left` sol alta alır (ardından `/reload`). Ultra geniş ekran
  yerleşimi her zaman ortalı.
