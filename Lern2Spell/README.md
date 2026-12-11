# Lern2Spell (Ace2)

## Ne yapar?
Bir büyünün/yeteneğin yeni bir rütbesini öğrendiğinde (eğitmenden ya da yetenek ağacından), eylem
çubuklarındaki aynı büyünün eski rütbelerini **otomatik olarak yeni rütbeyle değiştirir**. Böylece her
seviye atlayışta büyüleri tek tek çubuklara yeniden sürüklemen gerekmez. Değişiklik sohbet penceresinde
"Upgrading button #5 to Heal (Rank 3)" gibi bir satırla bildirilir.

## Kullanım
Kurulduktan sonra kendiliğinden çalışır; ayar gerektirmez.
- `/l2s` veya `/lern2spell` – Ace2 standart seçenekleri:
  - `/l2s standby` – eklentiyi geçici olarak durdur / yeniden başlat
  - `/l2s debug` – hata ayıklama mesajları
  - `/l2s profile` – Ace2 profil seçimi (`Lern2SpellDB`)
  - `/l2s about` – eklenti bilgisi

Dikkat: Bilerek düşük rütbede tuttuğun bir büyü (ör. "downrank" iyileştirme) çubukta duruyorsa, yeni rütbe
öğrenildiğinde o da yükseltilir. Düşük rütbeyi korumak için makro kullan (`/cast Heal(Rank 1)`); makrolara
dokunulmaz.

## Bu kurulumdaki diğer eklentilerle ilişkisi
- Eylem çubuklarının yerleşimi/görünümü WIIIUI ve ShaguTweaks'e aittir; Lern2Spell yalnızca düğmelerin
  içindeki büyüyü değiştirir, çubukları taşımaz. WIIIUI kendi düğmeleri için 109–117 numaralı eylem
  yuvalarını kullanır; oralarda eski rütbeli bir büyü varsa o da diğer çubuklar gibi yükseltilir.
- Ace2 kütüphaneleri (AceLibrary, AceOO, AceEvent, AceAddon, AceDB, AceLocale, AceConsole, AceDebug) Atlas,
  AtlasLoot ve SuperAPI'de de var. AceLibrary her kütüphanenin en yeni sürümünü kullanır: oyunda Lern2Spell'in
  eski kopyaları devreye girmez (AceConsole ve AceDebug, SuperAPI yüklenince onun daha yeni sürümüyle
  değiştirilir). Gratuity, Compost, Deformat ve SpecialEvents-LearnSpell yalnızca bu eklentide var.
- Renk seçici (ColorPickerOkayButton) kancası Lern2Spell'in AceConsole kopyasında yalnızca renk türünde
  bir ayar konsoldan değiştirilirse kurulur; Lern2Spell'in böyle bir ayarı yoktur, ayrıca kanca önceki
  OnClick'i zincirleyerek çağırır.

## Bu kurulumda yapılan değişiklikler
- `Lern2Spell.lua`:
  - İmleçte bir şey tutarken (eşya, sürüklenen büyü) değişiklik yapılmıyor; önceden tutulan şey bırakılıp
    çubuğa konabiliyordu.
  - Değiştirme sonrası imleç tek bir `ClearCursor()` ile boşaltılıyor. Önceki "imleç boşalana kadar
    PickupSpell(1)" döngüsü imleçte büyü dışında bir şey kalırsa sonsuza dek dönebiliyordu (eski yol, ClearCursor
    yoksa en fazla 4 denemeyle korundu).
  - Yalnızca öğrenilen büyünün simgesini taşıyan düğmeler ipucu ile taranıyor (önceden her öğrenmede 120
    yuvanın hepsi taranıyordu).
  - Sohbet mesajındaki "(Rank Rank 3)" tekrarı düzeltildi → "(Rank 3)".
- `Libs/SpecialEvents-LearnSpell-2.0`:
  - Eklenti yüklenirken büyü kitabı henüz boşsa, ilk `SPELLS_CHANGED` olayı bilinen her büyüyü "yeni öğrenildi"
    sayıyor ve girişte tüm düşük rütbeli düğmeleri değiştirebiliyordu. Artık yalnızca önceki bir anlık görüntü
    varken değişiklik bildiriliyor.
  - `activate` adlı genel fonksiyon sızıntısı yerelleştirildi.
- `Libs/AceConsole-2.0`: kullanım çıktısındaki `s` ve `desc` genel değişken sızıntıları yerelleştirildi
  (aynı hata SuperAPI'deki daha yeni kopyada da var; oyunda etkin olan o kopyadır).
- Genel değişkenler: kaldırılan `activate`, `s`, `desc`; eklenen yok. `Lern2Spell`, `Lern2SpellDB` ve komutlar aynı.

## 11 Aralık 2026 incelemesi
- `Lern2Spell.lua`: Rütbesine göre simgesi değişen büyüler (ör. Conjure Water / Conjure Food) artık
  yine yükseltiliyor. Önceki hızlandırma yalnızca yeni rütbenin simgesini taşıyan düğmelere
  bakıyordu; eski rütbenin simgesi farklı olunca düğme atlanıyordu. Artık büyünün kitaptaki bütün
  rütbelerinin simgeleri sayılıyor (tarama yine yalnızca bu düğmelerle sınırlı).
