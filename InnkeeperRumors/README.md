# Innkeeper Rumors (RPG İlan Panosu)

Hanların ve uçuş ustalarının sana bölgedeki işleri "söylenti" olarak anlattığı bir görev panosu.
Görev verisini **pfQuest**'ten alır ama haritaya canavar/NPC işareti basmaz. Amaç, görevleri bir
RPG oyunundaki gibi "kulaktan dolma" öğrenmek.

Sürüm: 2.2.2 · Gereken: pfQuest · İsteğe bağlı: pfQuest-vanillaplus, ImmersiveDialogUI, WIIIUI

## Nasıl kullanılır
- Bir **hancıyla** ya da **uçuş ustasıyla** konuş. Konuşma penceresinde
  "I am an adventurer looking for work..." seçeneği çıkar. Seçince o bölgenin panosu açılır.
  - ImmersiveDialogUI açıksa seçenek onun diyalog listesine eklenir; kapalıysa Blizzard'ın
    konuşma penceresine bir düğme gelir.
  - Uçuş haritası (TaxiFrame) açıkken alttaki düğmeyle de sorabilirsin.
- Pano yalnızca **yerel** görevleri gösterir: o bölgede başlayan ve işi o bölgede geçen görevler.
  Uzak bölgelerin görevleri ve PvP/savaş alanı görevleri gizlidir.
- **Minimap düğmesi** panoyu açar. Sürükleyerek minimap'in kenarında istediğin yere koyabilirsin;
  yeri kaydedilir.
- Tuş ataması: *Key Bindings → Innkeeper Rumors* altında panoyu aç/kapat.

## Sekmeler
- **Rumors:** hancının anlattığı, alabileceğin görevler. Seviye, mesafe ve yön bilgisiyle gelir.
  - *Low level*: seviyesi düşük kalmış görevleri de göster.
  - *Far away*: başka bölgede işi geçen görevleri de göster.
  - Sol tık: pfQuest haritasında görev vereni gösterir. Sağ tık: söylentiyi gizler.
    Shift+sol tık: sohbete görev linki atar.
  - ✔ düğmesi (ya da Ctrl+sol tık): addon yokken bitirdiğin eski bir görevi "yapıldı" olarak
    işaretler. Yanlışlıkla işaretlersen Journal'da sağ tıkla geri alabilirsin.
- **Taken:** şu an görev günlüğündeki görevler. Sol tık görev günlüğünde o görevi açar.
- **Journal:** bitirdiğin görevler ve onları kimden aldığın. Sağ tık kaydı siler. pfQuest'in kendi
  geçmişindeki görevler de burada görünür; onları pfQuest'in kendi günlüğünden silebilirsin.
- **Hidden:** panodan gizlediğin söylentiler. Sağ tıkla geri getirebilirsin.

## Komutlar
| Komut | Ne yapar |
|---|---|
| `/rumors` | Panoyu aç/kapat |
| `/rumors sort level\|distance\|name` | Sıralama |
| `/rumors radius <10-100>` | Söylentilerin ne kadar uzağa ulaşacağı |
| `/rumors scale <0.5-1.2>` | Pencere boyutu |
| `/rumors minimap` | Minimap düğmesini göster/gizle |
| `/rumors unhide` | Gizlenen bütün söylentileri geri getir |
| `/rumors clearjournal` | Günlüğü boşalt |
| `/rumors forget` | Hancıların anlattığı her şeyi unut |

`/rumours` da çalışır.

## Bu kurulumdaki diğer addon'larla uyumu
- **pfQuest / pfQuest-vanillaplus:** görev, NPC ve bölge verisi buradan gelir. Vanilla Plus'ın özel
  görevleri de dahil.
- **ImmersiveDialogUI:** "söylenti" seçeneği onun diyalog listesine eklenir.
- **CinematicTravel:** kamp ateşi dinlenmesinde bu panoyu açar.
- **WIIIUI:** sohbet pencerelerini DIALOG katmanına taşır. Pano da DIALOG katmanında açılır, böylece
  sohbetin altında kalmaz.
- **MinimapButtonFrame:** minimap düğmesini toplayabilir. Toplarsa düğmeyi sürükleyerek konumlamak
  yerine MBF'nin kutusundan açarsın.
- Görev teslimini kaydetmek için `GetQuestReward` fonksiyonuna zincirli bir kanca takar; diğer
  addon'ların teslim düğmeleri de çalışmaya devam eder.

## Kayıtlı veriler
`InnkeeperRumors_DB` ve `InnkeeperRumors_LastZone` (karakter başına). 1.x sürümünden kalan veriler ilk
açılışta otomatik taşınır.

## Bu kurulumda yapılan değişiklikler
- 2.0–2.2: baştan yazıldı. Yerel görev filtresi, PvP filtresi, "yapıldı" işaretleme, gizlenenler
  sekmesi, pfQuest geçmişinin günlükte görünmesi, Vanilla Plus verisi, hız iyileştirmeleri eklendi.
- 2.2.1: pano DIALOG katmanına alındı. WIIIUI'nin sohbet pencereleri artık panonun üstüne binmiyor.
- 2.2.2: ImmersiveDialogUI açıkken ekranın solunda çıkan fazladan "Ask about rumors" düğmesi
  kaldırıldı; söylenti seçeneği yalnızca diyalog listesinde. Başkentteki görev verenlerin yeri artık
  boş kalmıyor (örnek: Dolanaar'dan bakınca Sister Aquinne için "Darnassus" yazıyor).
