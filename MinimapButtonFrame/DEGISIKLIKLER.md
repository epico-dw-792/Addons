# MinimapButtonFrame – Bu kurulumda yapılan değişiklikler

Orijinal açıklama `Readme.txt` dosyasındadır (İngilizce). Bu dosya sadece bu kurulum için
yapılan düzeltmeleri ve önerilen ayarları anlatır.

## Değişiklikler

1. **ShaguTweaks kutuları artık toplanmıyor** (`MinimapButtonFrame.lua`, `UserUIProtected` listesi):
   ShaguTweaks'in varsayılan olarak açık olan "MiniMap Clock" saati (`Clock` adlı çerçeve) ve
   ShaguTweaks-mods "MiniMap Framerate & Latency" kutuları (`FPS`, `MS`) minimap'in çocuğu olduğu için
   MBF onları da düğme sanıp kendi çerçevesine çekiyor ve büyütüyordu. Artık korumalı listede.
2. **Yok sayılan düğmeler artık yeniden ölçeklenmiyor** (`scaleButtons`): `/mbf remove` ile minimap'e
   geri gönderilen düğmelerin boyutu her saniye MBF ölçeğine çekiliyordu. Düğmesini minimap merkezine
   göre konumlayan eklentilerde (Innkeeper Rumors, LibDBIcon kullanan AI_VoiceOver ve UnitXP_SP3,
   ComfyAtmosphere, BagSorter ...) bu, düğmeyi küçültüp minimap kenarından içeri kaydırıyordu.
   Artık her düğme kendi eklentisinin verdiği boyut ve yerde kalır.
3. **"Autohide" (otomatik gizle) ayarı artık kaydediliyor**: `updateMBFVars` bu değeri
   `MBF_Vars` tablosuna yazmıyordu, her girişte kapanıyordu. Eski kayıtlar sorunsuz okunur
   (eksik değer = kapalı).
4. **Sızan global değişkenler yerelleştirildi**: `button` (AtlasLoot da aynı genel adı kullanıyor),
   `startpos`, `endpos`, `found`. Hiçbir eklenti bunları okumuyor.
5. **LibDBIcon düğmeleri** (AI_VoiceOver, UnitXP_SP3 – UnitXP'nin düğmesinin adı boşluklu:
   `LibDBIcon10_UnitXP SP3 icon`): kütüphane kendi `Refresh` / `Unlock` çağrılarında düğmeye sürükleme
   işlevini geri veriyor ve düğmeyi minimap kenarına yeniden bağlıyordu; MBF içindeyken sürüklenebilir hale
   geliyordu. Artık her taramada (saniyede bir) sürükleme başlangıcı yeniden kapatılıyor (devam eden bir
   sürükleme bitebilsin diye bitiş işlevine dokunulmuyor) ve düğme MBF ızgarasına geri konuyor.
   `/mbf remove` her iki işlevi de geri verir. Bu yüzden "Aktif tarama" seçeneğini açık bırakın (varsayılan).
6. **Performans**: aktif tarama her saniye minimap'in bütün çocuklarını (pfQuest iğneleri dahil)
   isim listeleriyle karşılaştırırken her seferinde yeni küçük harf dizgileri üretiyordu (testte saniyede
   binlerce). Küçük harf sonuçları artık önbellekte; davranış aynı.
7. **Hata düzeltmeleri**:
   - `/mbf add`, `/mbf remove`, `/mbf info` ve ilgili tuş atamaları, fare altında çerçeve yokken,
     isimsiz bir çerçevedeyken ya da ebeveyni olmayan bir çerçevedeyken Lua hatası veriyordu.
   - İsimsiz alt çerçevesi olan bir düğme toplanırken "table index is nil" hatası (şu anki
     kurulumda tetiklenmiyor, ileride eklenecek eklentiler için).
   - Minimap düğmesini sürüklerken bilinmeyen bir minimap şekli ya da eksik `pfUI_config` alanı
     hataya yol açabiliyordu (pfQuest'in sahte `pfUI` tablosu şu an doğru, sadece koruma eklendi).

Genel adlar, çerçeve adları, slash komutları (`/mbf`, `/minimapbuttonframe`), tuş atamaları ve
SavedVariables (`MBF_Vars`, `MBF_Ignore`, `MBF_Include`, `MBF_FrameLocation`) değişmedi.
ShaguTweaks-mods'un kullandığı `MBFC_Visible`, `MBFButton`, `MBFButtonIcon`, `MinimapButtonFrame` aynen duruyor.

## Bu kurulumda MBF neyi toplar?

MBF her saniye `Minimap` ve `MinimapBackdrop` çerçevelerinin **görünen ve adı olan** çocuklarına bakar.
Şunları atlar: Blizzard arayüz parçaları (adı `Minimap...`, `ActionButton...` vb. ile başlayanlar),
korumalı liste, harita iğneleri (`pfMiniMapPin...`, `...Note...`), `MBF_Ignore` listesindekiler.
`MBF_Include` listesindekiler her zaman toplanır.

Bu kurulumda toplananlar: Innkeeper Rumors, BagSorter (`TBS_MinimapButton`), pfQuest (`pfQuestIcon`),
Atlas, AtlasLoot (açıksa), ComfyAtmosphere, AI_VoiceOver ve UnitXP_SP3 (LibDBIcon düğmeleri),
SuperAPI (minimap düğmesi varsa).

Toplanmayanlar: WIIIUI'nin minimap yanındaki eylem düğmeleri (UIParent'e bağlı), WIIIUI'nin minimap'e
taşıdığı bölge yazısı (`MinimapZoneTextButton`), ShaguTweaks saati / FPS / MS kutuları, pfQuest iğneleri.
WIIIUI `MinimapCluster` ve `MinimapBackdrop`'u gizlediği için Blizzard'ın posta / takip / zoom düğmeleri
görünmez; "Blizzard düğmelerini topla" seçeneğini kapalı bırakın.

**WIIIUI ile çakışma yok**: MBF `Minimap`'i ya da `MinimapCluster`'ı taşımaz, ebeveynini değiştirmez.
Sadece minimap'in çocuğu olan eklenti düğmelerini kendi çerçevesine alır.

## Önerilen kurulum

- Toplanan düğmeler MBF çerçevesinde **tıklanabilir**, ama kendi sürükleme işlevleri MBF içindeyken
  kapalıdır (düğme çerçeveden dışarı kaçmasın diye). Düğme MBF'den çıkarılınca sürükleme geri gelir.
- **Innkeeper Rumors düğmesini minimap kenarında tutmak (sürükleyerek gezdirmek) istiyorsanız**:
  fareyle düğmenin üstüne gelin ve `/mbf remove` yazın. Düğme eski yerine döner, sürüklenebilir olur
  ve `MBF_Ignore` listesine yazılır (bir daha toplanmaz). Geri almak için üstüne gelip `/mbf add`.
  Aynısı diğer düğmeler için de geçerli.
- MBF çerçevesi LOW katmanındadır; WIIIUI sohbet pencerelerini DIALOG katmanına koyar. MBF
  çerçevesini sohbetin üstüne yerleştirmeyin, yoksa sohbet onu örter.
- ShaguTweaks-mods "Grylls Restyle" modülü açıksa MBF minimap düğmesini minimap'in sol alt köşesine
  kilitler ve fare üstüne gelince gösterir; bu beklenen bir davranıştır.

## Kontrol

- Lua 5.0 tarayıcı (`lua50_scan.py`) ve 5.0 sınır kontrolü (`lua50_limits.py`) temiz
  (`SetClampedToScreen` uyarısı yanlış alarm: 1.12'de var).
- Bu kuruluma benzeyen bir test ortamında (WIIIUI düzeni, ShaguTweaks kutuları, 40 pfQuest iğnesi,
  tüm eklenti düğmeleri) toplama, `/mbf remove`, ölçek, autohide kaydı ve hata durumları denendi.
  Oyun içinde test edilmedi.

## 12 Aralık 2026: konuşma, uçuş ve Alt+Z
- **Sorun:** "Active scanning" açık (bu kurulumda açık) olunca MBF saniyede bir topladığı düğmelere bakıyor ve
  görünmeyeni minimap'e geri veriyor. ImmersiveDialogUI konuşmada, Cinematic Travel uçuşta ve Alt+Z arayüzü
  gizleyince MBF'nin paneli de gizleniyor; bütün düğmeler "görünmüyor" sayılıp minimap'e geri veriliyordu. Geri
  verirken MBF düğmenin eski sahibini (minimap'i) `Show()` ile açtığı için minimap konuşmanın ya da uçuşun
  ortasında beliriyordu. Sahne bitince düğmeler bir an minimap'in çevresine dağılıyor, sonra yeniden toplanıyordu.
- **Düzeltme:** Düğmenin "hâlâ orada" olup olmadığına kendi gösterim durumuyla (`IsShown`) bakılıyor, panelin
  gizli olup olmamasıyla değil. Kendi eklentisinin gizlediği bir düğme yine eskisi gibi bırakılıyor.
