# UnitXP_SP3_Addon – Bu kurulumda yapılan değişiklikler

UnitXP_SP3_Addon, UnitXP_SP3.dll istemci modunun ayar penceresidir (`/unitxp` veya küçük
harita simgesi): kamera konumu, isim plakaları, FPS sınırı, arka planda bildirim
(fısıltı, takas, savaşa girme ...), "Anti-aliased Combat Text", "Disable Rain" ve
hedefleme tuş atamaları. Asıl açıklama için `README.md` dosyasına bakın (değiştirilmedi).

## Düzeltilen hatalar

- **"Disable Rain" kapalıyken bile yağmur hep kapatılıyordu** (`UnitXP_SP3_Addon.lua`,
  `UnitXP_SP3_setWeatherAlwaysClear`): fonksiyona `"enable"`/`"disable"` metni geliyor,
  ikisi de Lua'da "doğru" sayıldığı için DLL'e her zaman `disableRain` gidiyordu. Artık
  seçenek kapalıyken `enableRain` gönderiliyor; yağmur (ve ComfyAtmosphere ile birlikte
  hava atmosferi) geri geliyor. Seçeneği işaretleyen kullanıcı için davranış aynı.
- **Savaş metni: menzil dışındaki iyileştiricide Lua hatası** (SuperWoW GUID → isim
  çevirisi, `UnitName` boş dönünce). Artık GUID sessizce siliniyor.
- **Savaş metni kancası Blizzard_CombatText yüklenmeden kuruluyordu.** Girişte
  "Floating Combat Text" kapalıysa kanca artık bekliyor ve `ADDON_LOADED("Blizzard_CombatText")`
  anında kuruluyor (eskiden seçenek sonradan açılınca SP3 savaş metni /reload'a kadar çalışmazdı).
  SuperAPI ile hangi sırada kurulursa kurulsun zincir doğru.
- **Tuş atamaları DLL yokken Lua hatası verebiliyordu** (`Bindings.xml`): hedefleme
  atamaları artık `pcall(UnitXP, "target", ...)` ile çağrılıyor.
- `libs/AceCore-3.0.lua`: `strsplit` global `beg` değişkenini okuyup yazıyordu (başka bir
  eklentinin `beg` değeri aramayı bozardı); yerel yapıldı. Not: AI_VoiceOver aynı sürümü
  önce yüklediği için oyunda etkin kopya AI_VoiceOver'ınkidir (bkz. rapor).

## İyileştirmeler

- Ayar penceresi artık ESC ile kapanıyor (`UISpecialFrames`) ve açıkken klavyeyi
  kilitlemiyor (`enableKeyboard="false"`); yazı kutularında ESC odaktan çıkarıyor.
- Küçük harita simgesi MinimapButtonFrame gibi bir toplayıcıya alınmışsa "Show Minimap
  Button" kutusu simgeyi yalnızca gizleyip gösteriyor; eskiden LibDBIcon `Refresh` onu
  toplayıcıdan çekip haritanın kenarına geri bağlıyordu.

## Diğer eklentilerle ilişki

- **WIIIUI / ImmersiveDialogUI / ShaguTweaks-mods `UnitXP("player")`**: SP3 yerel
  `UnitXP` fonksiyonunu DLL içinde kancalar; tek parametreli çağrı (ya da tanınmayan
  komut) doğrudan oyunun orijinal fonksiyonuna gider ve oyuncunun XP'sini döndürür.
  `UnitXPMax` hiç değiştirilmez. Bu eklentilerde değişiklik gerekmez.
  SP3'ün varlığını anlamak için `if UnitXP then` KULLANILMAMALI (UnitXP her zaman vardır);
  doğru kontrol `pcall(UnitXP, "nop", "nop")`.
- LibDBIcon-1.0: AI_VoiceOver ile aynı alt sürüm (44); önce yüklenen AI_VoiceOver'ın kopyası
  etkin, UnitXP'nin kopyası atlanıyor. `LibDBIconTooltip` tek kez oluşturuluyor.

## Yeni/silinen global

- Yeni global yok. Kaldırılan sızıntı: `beg` (yalnızca bu klasördeki kopyada).
