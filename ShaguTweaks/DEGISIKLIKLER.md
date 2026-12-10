# ShaguTweaks – Bu kurulumda yapılan değişiklikler

Kaynak: https://github.com/shagu/ShaguTweaks (yerel kopya, 15.08.2025 tarihli upstream `master` ile birebir aynıydı).
Modül varsayılanları ve ayar anahtarları (`ShaguTweaks_config`) değiştirilmedi; kayıtlı ayarların aynen çalışır.

## mods/worldmap-window.lua ("WorldMap Window") – boyut ve yer hatırlanıyor
- Harita her açılışta 0.85 ölçeğe ve ekranın ortasına sıfırlanıyordu; Ctrl + fare tekerleğiyle değiştirilen
  boyut kapanınca kayboluyordu. Artık boyut, yer ve saydamlık karaktere özel `ShaguTweaks_cache.worldmap`
  içinde saklanıyor; harita kapatılıp açılınca ve oyuna yeniden girince aynı kalıyor.
- **Ctrl + tekerlek:** 0.05'lik adımlarla büyütür/küçültür (0.4 – 1.5), pencerenin ortası yerinde kalır
  (eskiden 0.1'lik adımlarla sol üst köşeye göre büyüyüp ekrandan taşabiliyordu).
- **Shift + tekerlek:** saydamlık (0.2 – 1). **Sürükleme:** bırakılan yer saklanıyor.

## Hata düzeltmeleri

- **main.lua** – ShaguTweaks, Lua'nın kendi `error` fonksiyonunu "sohbete yaz ve devam et" fonksiyonuyla
  değiştiriyordu. Bu, `error()` ile işi durdurmaya güvenen bütün eklentileri (Ace kütüphaneleri: AtlasLoot,
  Atlas, SuperAPI, Lern2Spell, AI_VoiceOver, UnitXP_SP3_Addon …) etkiliyordu: hata sonrası kod hatalı verilerle
  çalışmaya devam ediyordu. Artık global `error` değiştirilmiyor; yalnızca hata işleyici (`seterrorhandler`)
  özel bir fonksiyon. Görünen davranış aynı: Lua hataları açılır pencere yerine sohbete kırmızı satır olarak düşer.
- **mods/hide-errors.lua** ("Hide Errors") – aynı sorun, daha ağır hâli: `error()` tamamen etkisiz hâle
  getiriliyordu. Artık sadece hata işleyici susturuluyor.
- **helpers.lua** – `ShaguTweaks.rgbhex` geçici değerleri `_r/_g/_b/_a` global değişkenlerine yazıyordu
  (sızıntı; hatalı girişte bir önceki rengi döndürüyordu). Artık yerel.
- **libs/libtipscan.lua** – tarayıcının `FontString()` ve `Color()` yöntemleri tanımsız global
  `rgbhex`/`round` okuyordu (çağrılsalar hata verirdi). ShaguTweaks'in kendi fonksiyonları yerel olarak bağlandı.
- **libs/libnameplate.lua** – global `regions` sızıntısı giderildi (yerel değişken).
- **mods/target-debufftimer.lua** – global `parent` sızıntısı giderildi; üst çerçeve yoksa güvenli çıkış.
- **mods/vendor-values.lua** – Sohbetteki eşya bağlantısına tıklayınca satış fiyatı, tıklanan bağlantı yerine
  o an fareyle üzerinde durulan eşyadan (genelde boş) okunuyordu; fiyat ya hiç ya da yanlış eşyanınki çıkıyordu.
  Artık tıklanan bağlantıdan okunuyor ve yalnızca ItemRefTooltip açıksa ekleniyor. `SetItemRef` kancası
  (SuperAPI ve pfQuest de kancalar) tüm argümanları ve dönüş değerlerini zincire aktarır.
- **mods/item-colors.lua** ("Item Rarity Borders") – banka kenarlıkları tanımsız global `color` okuyordu
  (görünüm aynı kaldı, açıkça `nil` verildi). Çanta yenilemesi artık gizli çanta çerçevelerini taramıyor
  (her BAG_UPDATE'te 12×36 düğme yerine yalnızca açık çantalar). ShaguTweaks-mods "Item Rarity Border Glow"
  açıksa bu modül aynı kenarlıkları ikinci kez boyamıyor (çift iş ve titreme yok).
- **mods/health-color.lua, mods/health-numbers.lua** – adı olmayan durum çubuklarında `GetName()` nil
  döndüğünde oluşabilecek hata önlendi.

## WIIIUI ile çakışmalar (WIIIUI yüklüyse ShaguTweaks yalnızca çakışan kısmı atlar)

WIIIUI, ShaguTweaks'ten sonra yüklenir; kontrol modüllerin açıldığı anda (VARIABLES_LOADED, tüm eklentiler
yüklendikten sonra) `IsAddOnLoaded("WIIIUI")` ile yapılır. WIIIUI yoksa her şey eskisi gibi çalışır.

- **minimap-tweaks** ("MiniMap Tweaks", varsayılan açık): mini harita fare tekerleği (WIIIUI'nin kendi zoom'u var)
  ve bölge adı yazısının konumu WIIIUI'ye bırakıldı. Gün/gece simgesi ve zoom düğmelerini gizleme sürüyor.
- **minimap-square** ("MiniMap Square"): WIIIUI kendi maske dokusunu ve yerleşimini kullandığı için modül atlanır.
- **chat-tweaks** ("Chat Tweaks", varsayılan açık): sohbet penceresi fare tekerleği WIIIUI'ye bırakıldı
  (yapışkan kanallar ve ok tuşu tekrarı sürüyor).
- **reduced-actionbar** ("Reduced Actionbar Size"): WIIIUI alt çubukları, çanta/mikro düğmeleri, pet/duruş
  çubuğunu ve cast bar konumunu yönettiği için bu yerleşim atlanır; yalnızca çanta portresine tıklayarak çanta
  değiştirme kalır.
- **unitframes-bighealth** ("Unit Frame Big Health"): oyuncu can çubuğu WIIIUI'nin HUD çubuğu olduğundan
  oyuncu kısmı (doku, boyut, renk fonksiyonunu kilitleme) atlanır; WIIIUI'nin cana göre renklendirmesi bozulmaz.
  Hedef çerçevesi kısmı sürüyor.

## Zararsız bırakılan örtüşmeler (bilgi)

- "MiniMap Clock": saat Minimap'e bağlı ama MinimapCluster'a göre konumlanıyor; WIIIUI MinimapCluster'ı
  gizlediği için saat ekranın sağ üstünde (varsayılan mini harita yerinin altında) görünür. Çakışma yok.
  Çerçeve adı `Clock` değiştirilmedi (MinimapButtonFrame bu adla korur).
- "Hide Gryphons", "Darkened UI", "Movable Unit Frames", "Unit Frame Class Colors": WIIIUI ile aynı şeyi yapar
  ya da WIIIUI'nin gizlediği çerçevelere dokunur; sonuç değişmez.
- Global `message` ve `print` ShaguTweaks tarafından tanımlanmaya devam eder (diğer eklentilerin `message()`
  açılır pencereleri sohbete düşer – upstream davranışı).

## Doğrulama

Lua 5.0 tarayıcısı, 5.0 sınır kontrolü (upvalue/local), sözdizimi kontrolü ve sahte (mock) 1.12 ortamında
değişen kod yollarının testleri. Oyun içinde test edilmedi.
