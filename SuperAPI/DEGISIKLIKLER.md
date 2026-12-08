# SuperAPI – Bu kurulumda yapılan değişiklikler

SuperAPI, SuperWoW (SuperWoWhook.dll) istemci modunun Lua tarafıdır: birim çerçevelerine
"mouseover" desteği, çantada eşya şarj sayısı, büyü kitabından shift+tık ile büyü linki,
savaş metninde (floating combat text) iyileştiren kişinin adı ve küçük harita simgesinden
ayarlar (otomatik toplama, cesetlerin içinden tıklama, görüş açısı vb.).
Asıl açıklama için `README.md` dosyasına bakın (değiştirilmedi).

## Düzeltilen hatalar

- **Çantada 999'dan fazla şarjlı eşya Lua hatası veriyordu** (`SuperAPI.lua`, SetItemButtonCount):
  sayı `"*"` metnine çevrildikten sonra eksiyle çarpılıyordu ("arithmetic on a string").
  Artık `*` hatasız gösteriliyor. İsimsiz/`Count` yazısı olmayan düğmelerde Blizzard'ın
  kendi fonksiyonuna düşülüyor. Şarjlı eşyada `button.count` da güncelleniyor (eski bir
  yığının sayısı kalıp shift+tık ile yanlış "yığını böl" penceresi açılmıyor).
- **Savaş metni: menzil dışındaki iyileştiricide Lua hatası** – `UnitName(GUID)` boş
  döndüğünde metin birleştirme hata veriyordu. Artık o durumda GUID sessizce siliniyor.
- **Savaş metni kancası Blizzard_CombatText yüklenmeden kuruluyordu.** Blizzard_CombatText
  isteğe bağlı yüklenen bir eklentidir: girişte "Floating Combat Text" kapalıysa
  `CombatText_AddMessage` yoktur. Eskiden boş bir "orijinal" ile kanca kuruluyor, seçenek
  sonradan açıldığında da kanca kayboluyordu. Artık fonksiyon varsa hemen, yoksa
  `ADDON_LOADED("Blizzard_CombatText")` anında kancalanıyor.
- **Kancalar yalnızca bir kez kuruluyor.** OnEnable ikinci kez çalışırsa (Ace2 bekleme
  modu) eski kod kendi kancasını "orijinal" sanıp sonsuz döngüye girerdi (SetItemRef,
  SetItemButtonCount ...).
- **SuperWoW fonksiyonları artık kontrol ediliyor** (`SpellInfo`, `SetMouseoverUnit`,
  `Clickthrough`); eski/eksik bir SuperWoW sürümünde hata yerine varsayılan davranış.
  Büyü kitabında kimliği okunamayan büyüde shift+tık Blizzard'ın normal davranışına düşüyor.
- `SetItemRef` kancası orijinalin dönüş değerlerini geri veriyor ve `nil` linkte hata vermiyor.
- `SuperAPIOptions.lua`: SuperWoW yoksa (`SuperAPI` tanımsız) dosya hatasız duruyor.
- Makro penceresi yüklenemezse OnEnable yarıda kesilmiyor (önce `MacroFrameText` kontrol ediliyor).

## Kütüphaneler (Ace2)

- `libs/AceConsole-2.0`: yanlışlıkla global yapılan `s` ve `desc` değişkenleri yerel yapıldı.
  (Bu kurulumda etkin AceConsole-2.0 kopyası SuperAPI'ninkidir; Lern2Spell'in eski kopyası çalışmaz.)
- `libs/Tablet-2.0`: global `num` sızıntısı yerel yapıldı.
- Sürüm kontrolü incelendi: AceLibrary her kütüphanenin yalnızca en yeni kopyasını etkin tutar
  (Dewdrop-2.0: SuperAPI r15987 > AtlasLoot r11598; AceEvent/AceLibrary: AtlasLoot ile aynı sürüm,
  AtlasLoot'unki etkin). WorldFrame OnMouseDown/OnMouseUp, CloseDropDownMenus, HideDropDownMenu,
  CloseWindows ve DropDownList1.Show kancaları zincirleniyor; yükseltmede ikinci kez kurulmuyor.

## Diğer eklentilerle ilişki

- `CombatText_AddMessage`: UnitXP_SP3_Addon da aynı fonksiyonu kancalıyor. Hangi sırayla
  yüklenirlerse yüklensinler (veya biri kapalı olsa da) zincir doğru: GUID → isim çevirisi
  bir kez yapılıyor, Blizzard'ın fonksiyonu bir kez çağrılıyor; UnitXP'nin "Anti-aliased
  Combat Text" seçeneği açıksa metni DLL çiziyor (bu, o seçeneğin amacıdır).
- `SetItemRef` (ShaguTweaks, pfQuest de kancalıyor) ve `SetItemButtonCount`
  (ImmersiveDialogUI kullanıyor) zincirleniyor.

## Yeni/silinen global

- Yeni global yok. Kaldırılan sızıntılar: `s`, `desc`, `num`.
- `SuperAPI` tablosuna iki alan eklendi: `SuperAPI.HookCombatText`, `SuperAPI.hooksInstalled`.
