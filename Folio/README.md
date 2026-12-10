# Folio

Innkeeper Rumors, Adventurer's Journal ve Artisan's Ledger'ın ortak görünüşü. Tek başına bir şey
göstermez; bu üç addon onu kullanır (üçünün de `Dependencies` satırında Folio var, onsuz açılmazlar).

## Ne var
- **Pencere:** koyu metal çerçeve, sol üstte altın halka içinde resim (portre), metal başlık
  çubuğunda altın yazıyla pencere adı, sağ üstte kırmızı kapatma düğmesi.
- **Sekmeler:** pencerenin altından sarkan sekmeler; açık olan biraz daha uzun ve beyaz yazılı.
- **Kitap:** başlık çubuğunun altında ahşap bir şerit (arama, filtre, sayılar burada durur),
  iki parşömen sayfa ve ortadaki kıvrımda mavi-yeşil kurdele.
- **Sayfadaki parçalar:** kıvrık uçlu çizgiyle başlık, kırmızı düğmeler, koyu kare ok düğmeleri,
  arama kutusu (büyüteç ve silme düğmesiyle), ince kaydırma çubukları, altın çerçeveli ikonlar,
  meslek çubuğu (bakır çerçeve, yeşil ya da istenen renkte dolgu).
- **Görev takipçisi parçaları:** altın başlık çubuğu, grup çubukları, görev işaretleri
  (devam eden görevde noktalar, hazır görevde "?").

## Resimler nereden
Resimler [ModernUIClassic](https://github.com/vegeta1k95/ModernUIClassic) (vegeta1k95, GPL-3)
addon'undan; o da onları Blizzard'ın yeni arayüzünden almış. Burada 1.12 istemcisinin
açabileceği boyutlara (en fazla 1024 piksel, ikinin kuvveti) kesildi ve TGA olarak kaydedildi.
Sınıf resimleri ModernSpellBook'tan.

## Kurulum
Yeni bir addon ve yeni resim dosyaları olduğu için **oyunu tamamen kapatıp açman gerekir**;
`/reload` yetmez.

## Sürümler
**1.2.4** - Çubuğun arkasındaki koyu zemin de uçlarda yuvarlak. Zemin düz bir dikdörtgendi;
köşeleri yuvarlak uçların içinden görünüyordu. Dolgunun ortası da uçlarla aynı resimden
çiziliyor; uçlar ile orta satır satır aynı, aralarında yarım piksellik kayma kalmadı.

**1.2.3** - İlerleme çubuğunun dolgusu uçlarda yuvanın kıvrımını izliyor. Dolgu üç parça: iki
yuvarlak uç (yeni `bar-ends` resmi) ve aradaki orta; üçü de ilerlemenin bittiği yerde kesiliyor.

**1.2.2** - İlerleme çubuklarının iki ucu artık koyu değil. Çubuğun yuvarlak uçları dolgunun
üstünde çiziliyordu ve iki ucu karartıyordu; artık dolgunun altındalar. (Ama dolgunun uçları
köşeliydi, 1.2.3'te yuvarlandı.)

**1.2.1** - Altın çerçevedeki ikon tam ortada. Çerçevenin içi bir piksel kaydırılmış ölçülmüştü; bu
yüzden ikonun solunda siyah çizgi daha kalın, sağında daha inceydi. Artık her yanda aynı.

**1.2** - Bütün yuvarlak resimler aynı ölçüde: koyu bir diskin üstünde, diskin beşte dördü kadar
(Adventurer's Journal'ın deri kitabı gibi). Oyunun kendi ikonlarından kesilenler de, mesleklerin ve
sınıfların resimleri de böyle. Altın çerçevenin içi yeniden ölçüldü: ikon, iç taraftaki siyah
çizgi her yanda eşit kalacak şekilde oturuyor. Meslek şeritleri temizlendi: yuvarlak köşeler, koyu
bir kenar, içte ince açık bir çizgi ve hafif bir gölge. Listelerdeki başlıklar için ince bir şerit.

**1.1** - Ortadaki kurdele artık sayfaların resminin içinde (ayrı çizilen uzun kurdele dokusu
oyunda bozuk görünüyordu). Sayfa başlığının yanındaki resim her zaman pencerenin halkasındaki
resimle aynı. Mesleklerin yuvarlak resimleri eklendi. Büyük ikonların altın çerçevesi ikonun
tam üstüne oturuyor.

**1.0** - İlk sürüm.
