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

## Diğer addon'larla uyum
- WIIIUI bazı geçici değişkenleri yanlışlıkla genel (global) yapıyordu: `r, g, b, a`, `width`, `size`,
  `spacing`, `children`, `editbox`, `top`, `__` ve birkaç yerleşim değişkeni. Aynı adları başka
  addon'lar da kullanıyor (pfQuest, ShaguTweaks, GFW_FeedOMatic), birbirlerinin değerlerini
  okuyabiliyorlardı. Bunlar artık fonksiyonların içinde yerel.
- Yeni genel ad: `WIIIUI_QueueWeaponFrame` (silah simgesi yenileme kuyruğu).

## Bilerek dokunulmayanlar
- Sohbet pencereleri DIALOG katmanında kalıyor (WIIIUI'nin tasarımı). InnkeeperRumors panosu da
  DIALOG'a taşındı, sohbetin altında kalmasın diye.
- "Server is V+" seçeneği büyü gücüne INT×0,33 ekliyor. Bu Vanilla Plus'a özel bir hesap; değişmedi.
- Zırh simgesindeki azaltma yüzdesi Blizzard'ın karakter penceresiyle aynı formülü kullanıyor,
  ipucundaki değer ise 60. seviye saldırgana göre. İkisi bilerek farklı bırakıldı.
- UnitXP_SP3 DLL'i `UnitXP` fonksiyonunu genişletiyor, ama yalnızca en az iki parametreli SP3
  komutlarında devreye giriyor. WIIIUI'nin XP çubuğu `UnitXP("player")` kullanıyor; bu çağrı oyunun
  kendi fonksiyonuna gidiyor. Değişiklik gerekmedi.
