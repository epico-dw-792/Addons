# ImmersiveDialogUI – Bu kurulumda yapılan değişiklikler

Bu klasördeki kod, yukarıdaki README'de anlatılan ImmersiveDialogUI'nin (moiian) daha önce yerel olarak
1.12'ye uyarlanmış hâlidir. Bu turda aşağıdaki düzeltmeler yapıldı. Ayarların (`ImmersiveUIDB`) yapısı
değişmedi; yalnızca yeni bir anahtar (`KEY_VOICE`) eklendi ve ilk açılışta varsayılanla doldurulur.

## Diyalog kamerası varsayılan olarak açık (12 Aralık 2026)
- `IDUI_Defaults.IfCameraMode` 0'dan 1'e çekildi: boş bir WTF ile kurulan yeni bir bilgisayarda "Dialog Camera"
  kutusu açık başlıyor (bu bilgisayardaki ayar zaten açık, ona dokunulmadı). Diyalog ve varsayılan kameranın
  görüşleri (2 ve 5) yeni kurulumda RPG Camera 1.21 tarafından bir kez yazılıyor.

## Yeni: kayan sinema bantları (11 Aralık 2026)
- Diyalog bantları artık 0,25 saniyede kayarak gelip gidiyor. Yükseklik aynı kaldı (ekranın %18'i);
  Cinematic Travel'ın uçuş bantları ve ZoneIntro da artık aynı yükseklikte.
- `ShowBlackBars`/`HideBlackBars` iki dosyada (gossip ve quest) aynı gövdeyle tanımlı; durum
  `IDUI_BlackBarSlide` tablosunda (yeni global). Bantlar HIGH katmanında (önceden de etkin olan buydu).

## Yeni: diyalogda seslendirmeyi atlama tuşu (AI_VoiceOver ile)
- Gossip ya da görev diyaloğu açıkken **V** tuşu, AI_VoiceOver'ın o an okuduğu satırı atlar
  (sıradaki satır varsa o çalmaya başlar). Diyalog açıkken klavye diyaloğa ait olduğu ve VoiceOver
  penceresi saydam tutulduğu için seslendirmeyi kontrol etmenin başka yolu yoktu.
- Tuş `/idui` → HUD sekmesinde **"Skip Voice"** düğmesinden değiştirilebilir; "Reset" onu da V'ye döndürür.
- Çalan bir ses yoksa ya da AI_VoiceOver yüklü değilse tuş eskisi gibi davranır.

## Diğer eklentileri / Blizzard arayüzünü bozan şeyler düzeltildi
- `money.frame.lua` (.toc ile yükleniyordu) Blizzard'ın `MoneyTypeInfo` tablosunu ve
  `MoneyFrame_OnLoad`, `SmallMoneyFrame_OnLoad`, `MoneyFrame_OnEvent`, `MoneyFrame_SetType`,
  `SetMoneyFrameColor` fonksiyonlarını oyundaki tüm para çerçeveleri (çanta, satıcı, posta, ticaret,
  müzayede) için eziyordu. Artık yalnızca oyunda yoksa tanımlanıyor; eklentinin kendi
  `DMoneyFrame_UpdateMoney` / `DMoneyFrame_Update` fonksiyonları aynen duruyor.
- `ui.panel.template.lua` Blizzard'ın kaydırma yardımcılarını eziyordu. Özellikle
  `ScrollingEdit_OnTextChanged` boş bir taslaktı: posta gövdesi, makro düzenleyici gibi kaydırmalı yazı
  kutularında yazarken imlece kaydırma çalışmıyordu. Artık yalnızca eksiklerse tanımlanıyor.
- `fonts.xml` içinde yazı tipi yanlışlıkla `GameFontDisable` adıyla tanımlıydı: Blizzard'ın aynı adlı
  yazı tipini (pfQuest tarayıcısı da kullanıyor) eziyor, düğme şablonunun aradığı `DGameFontDisable` ise
  hiç bulunamıyordu. Adı `DGameFontDisable` yapıldı; pasif "Devam" düğmesi artık gri görünür.
- `gossip.frame.xml` ve `quest.frame.xml` içindeki `<Script file="src\...">` satırları XML'in kendi
  klasörüne göre çözüldüğü için hiçbir dosyaya ulaşmıyordu (FrameXML.log hatası). Lua dosyaları zaten
  .toc'tan yüklendiği için bu satırlar kaldırıldı; çift yükleme yok.

## Diyalog geçişleri (gossip ↔ görev)
- **Görev teslim edilince NPC devam ederse sahne artık kapanıp yeniden açılmıyor.** Ödül alındıktan,
  "Continue"ya basıldıktan ya da görev kabul edildikten sonra sunucunun cevabı (devam görevi, ödül sayfası,
  NPC menüsü) 150 ms'den geç gelebiliyordu (ping + sunucu). O arada pencere kapanıyor, kara bantlar
  kalkıyor, kamera çıkıp hemen geri giriyordu. Artık bu adımlarda sayfanın yazısı hemen kayboluyor, kara
  bantlar ve kamera cevap için en fazla 1 sn bekliyor; cevap gelirse diyalog aynı sahnede sürüyor,
  gelmezse sahne kapanıyor. `QUEST_FINISHED` bu beklemeyi artık 150 ms'ye kısaltmıyor.
- Aynısı gossip'te: listeden bir görev seçilip sunucu gossip'i görev penceresinden önce kapatırsa en fazla
  1 sn bekleniyor. Oyuncu kapatırsa (R, Escape, Goodbye) ya da satıcı/eğitmen/uçuş gibi bir seçenek
  seçerse beklenmiyor, eskisi gibi hemen kapanıyor.
- Beklerken sadece Escape / R çalışıyor ve sahneyi hemen bitiriyor; başka tuşlar bir şey yapmıyor
  (görev iki kez teslim edilemez).
- Gossip'ten görev penceresine geçerken ya da görev ödülünden sonra NPC menüsü 150 ms'lik gecikmeli
  kapanma içinde yeniden açılınca, kapanan pencere tüm arayüzü diyaloğun ortasında geri açıyor, kara
  bantları kaldırıyor ve kamerayı dışarı alıyordu. Artık diğer diyalog penceresi açık kaldığı sürece
  arayüz gizli kalıyor; geri getirme son pencere kapanınca yapılıyor.
- Bu geçişlerde VoiceOver penceresinin "asıl saydamlığı" 0 olarak kaydedilip geri yükleniyor ve
  VoiceOver penceresi /reload'a kadar görünmez kalabiliyordu. Asıl değer artık çerçevenin üzerinde
  (`iduiSavedAlpha` alanı) bir kez saklanıyor.
- Görev penceresi kapanırken gossip diyaloğu hâlâ açıksa Blizzard'ın gossip penceresi görünür
  yapılmıyor (ekranda iki gossip penceresi çıkıyordu).
- Diyalog bitince bazı çerçeveler artık körlemesine geri gösterilmiyor: eski NPC ipucu (GameTooltip)
  ekranda asılı kalıyordu; hedef yoksa boş hedef çerçevesi, açık kalmış açılır menüler (DropDownList)
  geri geliyordu.
- Gossip penceresi GOSSIP_CLOSED gelmeden gizlenirse klavye yakalayıcı (`DGossipKeyFrame`) kapatılıyor;
  tuşların yutulması önleniyor.

## Diğer küçük düzeltmeler
- XP çubuğu (GW2 tarzı): diyalog ya da uçuş (CinematicTravel) arayüzü gizlerken görev ödülünün XP'si
  gelince çubuk kara bantların üstünde beliriyordu. Çubuğu artık yalnızca ayar değişikliği /
  VARIABLES_LOADED gösteriyor; gizlenen çubuk diyalog/uçuş bitince geri geliyor.
- `SetFontColor` (InnkeeperRumors da kullanıyor): nil nesnede / bilinmeyen renk anahtarında hata
  vermiyor; boyut verilmezse `/idui` yazı boyutu kullanılıyor (önceden ilk görev penceresi açılana kadar
  gossip seçenekleri hep 19 punto kalıyordu).
- Gossip seçeneği simgeleri: "inn" artık tam kelime aranıyor ("beginning", "dinner" gibi sözcükler
  hancı simgesi almıyor). Eksik olan `gossipGossipIcon.tga` eklendi (konuşma balonu; InnkeeperRumors'un
  "söylenti" seçeneği de bu dosyayı kullanıyor). `vendorGossipIcon.tga` 33x34 boyutundaydı (1.12 2'nin
  kuvveti olmayan dokuları yükleyemez); 32x32 yapıldı, satıcı simgesi artık görünüyor.

## Değişmeyenler (diğer eklentilerin dayandığı arayüz)
`DGossipFrameUpdate`, `DGossipTitleButton_OnClick_Direct` (her zaman global adıyla çağrılıyor),
`DGossipFrame.buttonIndex`, `DGossipTitleButton1..32` (+ `...GossipIcon` dokuları), `NUMGOSSIPBUTTONS`,
`SetFontColor(button, "TitleBrown")`, `DGossipFrame_CloseUI()`, ödülde global `GetQuestReward(choice)`,
`/idui`, `/iduicheck`, `ImmersiveUIDB`, `DGossipKeyFrame`, tüm `D*` çerçeve adları.

## Diğer eklentilerle ilişki
- **InnkeeperRumors**: gossip listesine "söylenti" seçeneği ekler (yukarıdaki arayüzü kullanır).
- **AI_VoiceOver**: diyalog sırasında VoiceOver penceresi saydam tutulur, sesler çalmaya devam eder;
  V tuşu satır atlar.
- **CinematicTravel**: uçuşta aynı yöntemle arayüzü gizler; `DGossipKeyFrame` adını kullanır.
- **WIIIUI**: alt çubuklar WIIIUI'ye aittir. GW2 tarzı XP çubuğu ekranın en altına ek bir çubuk koyar;
  WIIIUI ile çakışıyorsa `/idui` → "XP bar looks like GuildWars 2" kutusundan kapatılabilir.

## 11 Aralık 2026 incelemesi
- VoiceOver penceresi yalnızca diyalog açılırken saydamlaştırılıyordu. Diyalog sürerken ilk kez görünürse
  (ör. "Continue"dan sonra teslim sesi başlayınca: ilerleme sayfasının sesi yok, pencere o ana kadar gizliydi;
  ya da sesi olmayan bir gossip sayfasından sonra) kara bantların üstünde tam görünür kalıyordu. Artık her
  diyalog sayfasından bir kare sonra (VoiceOver da aynı olayı işlemiş olur) görünüyorsa saydamlaştırılıyor;
  diyalog bitince eski saydamlığına dönüyor (`IDUI_DimVoiceOverLater`, gossip.frame.lua; quest.frame.lua da
  çağırıyor).
- Arayüz gizliyken (Alt+Z) bir NPC ile konuşulunca gossip'te kara bantlar açık kalıyor, arayüz geri gelince
  ekranda takılı kalıyordu; görev diyaloğunda pencere "açık ama görünmez" kalıyor, arayüz geri gelince eski
  sayfa bantlarla bir an açılıp kapanıyor, kamera 2. ve 5. görünüme atlıyordu. Artık bu durumda bantlar
  kapatılıyor, görev penceresi hemen gizleniyor (kamera görünümlerine dokunulmuyor).
- `/idui` tuş atama: tuş beklenirken yakalayıcının faresi kapalıydı, "tıklayınca vazgeç" hiç çalışmıyordu.
  Panel "Close" ile kapatılsa bile yakalayıcı açık kalıyor, sonra basılan ilk tuş (ör. yürümek için W) fark
  edilmeden Accept / Decline / Skip Voice tuşu oluyordu. Artık bir tıklama atamayı iptal ediyor.

## 12 Aralık 2026: konuşma bitince geri gelenler
- **Onay pencereleri konuşmada gizlenmiyor.** Grup daveti, diriltme, "bu hanı evin yap" gibi pencereler
  (`StaticPopup1-4`) cevap bekler. Konuşma başlarken açıksalar gizleniyorlardı; gizliyken zaman aşımları da
  durduğu için konuşmadan sonra eskimiş bir davet geri geliyordu. Artık açık kalıyorlar (Cinematic Travel de
  uçuşta onları açık bırakır).
- **Boş evcil hayvan çerçevesi geri gelmiyor.** Konuşma sırasında evcil hayvan gittiyse (ahıra kondu, öldü,
  gönderildi) konuşma bitince evcil hayvan çerçevesi boş haliyle geri açılıyordu. Artık açılmıyor; hedef
  çerçevesi için zaten aynısı yapılıyordu.
