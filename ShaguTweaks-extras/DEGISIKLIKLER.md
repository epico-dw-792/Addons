# ShaguTweaks-extras – Bu kurulumda yapılan değişiklikler

Kaynak: https://github.com/shagu/ShaguTweaks-extras (yerel kopya upstream `master` ile birebir aynıydı).
Modül varsayılanları ve ayar anahtarları değiştirilmedi.

## Hata düzeltmeleri

- **mods/raid.lua** ("Enable Raid Frames", varsayılan açık) – can çubuğu rengi tanımsız global `a` ile
  veriliyordu. Bu kurulumda WIIIUI aynı adlı global değişken bıraktığı için baskın frame çubuklarının
  saydamlığı WIIIUI'nin değerine bağlıydı. Artık yerel `a = 1`.
- **mods/raid-aggro-indicator.lua** – global `unitstrings` sızıntısı giderildi (yerel tablo).
- **mods/worldmap-reveal.lua** ("Reveal World Map", varsayılan açık) – bölge verisi `this` çerçevesinin
  alanına yazılıyordu; `this` başka bir eklentinin çerçevesi ya da boş olabildiği için yerel değişkene taşındı.
  ShaguTweaks-mods'taki "WorldMap Reveal" artık bu modül açıkken kendini kapatır (aynı işi iki kez yapıp
  iki takım keşif işareti çiziyorlardı).
  Keşfedilmiş bölgeler artık oyunun kendisine bırakılıyor: oyun onları kendi verisiyle, kendi sırasıyla çiziyor,
  modül hiç yokmuş gibi. Modül sadece keşfedilmemiş bölgeleri kendi dokularıyla, karartılmış olarak, keşfedilmiş
  bölgelerin altına (BORDER katmanı) çiziyor. Eskiden bütün bölgeleri kendi tablosunun sırasıyla yeniden çiziyordu;
  üst üste binen parçaları aynı ismin tam hizalı olmayan kopyalarını taşıyan HD haritada, bir bölgenin parçası
  komşusunun ismini kesiyordu (Teldrassil'de "Starbreeze Village" iki yarım halinde görünüyordu).
- **mods/unitframe-energytick.lua** ("Show Energy Ticks") – kıvılcım konumu sabit 120 piksel yerine gerçek
  mana çubuğu genişliğine göre hesaplanır (WIIIUI çubuğu yeniden boyutlandırıyor).

## WIIIUI ile çakışmalar (WIIIUI yüklüyse atlanan kısımlar)

- **chat-input-center** ("Center Text Input Box"): sohbet yazı kutusunun yerini WIIIUI belirlediği için atlanır.
- **reduced-actionbar-bags / reduced-actionbar-micromenu** ("Show Bags", "Show Micro Menu"): çanta ve mikro
  menü düğmelerini WIIIUI yerleştirdiği için atlanır.

## Zararsız bırakılan örtüşmeler (bilgi)

- "Chat Timestamps" adı ShaguTweaks-mods'ta da var; mods sonra yüklendiği için ayar listesinde yalnızca onun
  sürümü görünür ve çalışır (çift zaman damgası olmaz).
- "Macro Icons" adı ShaguTweaks-mods'ta da vardı; mods'un .toc dosyasında olmayan bir dosyaya işaret
  ediyordu, o satır yorum yapıldı, burada değişiklik yok.
- "Floating Actionbar", "Center Vertical Actionbar", "Dragonflight Gryphons" (varsayılan kapalı): WIIIUI'nin
  gizlediği/yerleştirdiği parçalara dokunur, WIIIUI sonra çalışıp kendi düzenini uygular; çakışma görünmez.
- UIParent_ManageFramePositions kancası (chat-input-center) ShaguTweaks "Reduced Actionbar Size" ile zincirli.

## Doğrulama

Lua 5.0 tarayıcısı, 5.0 sınır kontrolü, sözdizimi kontrolü ve sahte 1.12 ortamında testler. Oyun içinde
test edilmedi.
