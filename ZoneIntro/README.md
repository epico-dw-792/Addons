# ZoneIntro

Bir bölgeye **ilk kez** girdiğinizde ekranın üstüne ve altına siyah bantlar çeker, ortada büyük
harflerle bölgenin adını ve altında o bölgenin hikâyesini anlatan kısa bir metin (İngilizce)
gösterir. Yaklaşık 1,5 saniye bekler, yavaşça belirir, 7 saniye kalır ve kaybolur.
Her bölge için bir kez gösterilir; hangi bölgelerin gösterildiği `ZoneIntroDB`'de (hesap geneli)
saklanır.

Metni olan bölgeler: Doğu Krallıkları'nın ve Kalimdor'un bütün açık bölgeleri ve altı başkent
(Stormwind City, Ironforge, Undercity, Orgrimmar, Thunder Bluff, Darnassus). Zindanlar ve savaş
alanları için giriş yoktur.

## Kullanım

- `/zi test` (ya da `/zoneintro test`): bulunduğunuz bölgenin girişini gösterir (görüldü sayılmaz).
- `/zi reset`: hafızayı siler; bütün bölgelerin girişi yeniden gösterilir.
- `/zi`: komutları listeler.

Giriş şu durumlarda gösterilmez/erken kapanır:

- Savaştayken ya da ölüyken (hayalet) gösterilmez; savaş bitince gösterilir (en fazla 2 dakika
  beklenir). Giriş sürerken savaşa girerseniz hemen kaybolur.
- Gecikme sırasında bölgeden çıkarsanız gösterilmez ve görüldü sayılmaz; bir dahaki girişte çıkar.

## Diğer eklentilerle uyum

- **ElegantSubZones:** ZoneIntro bölgenin ilk girişini, ElegantSubZones bütün diğer bölge/alt bölge
  yazılarını gösterir. ZoneIntro giriş beklerken ve gösterirken `ZoneIntroFrame.busy = true` yapar;
  ElegantSubZones bu sürede bekler ve giriş bitince sadece alt bölgenin adını gösterir. Ayrıntı
  ElegantSubZones'un README'sinde.
- **Cinematic Travel:** uçarken ilk kez bir bölgenin üstünden geçerseniz giriş uçuş sırasında
  gösterilir (Cinematic Travel bu çerçeveyi gizlemez; giriş FULLSCREEN katmanında, uçuş bantları
  HIGH katmanındadır).
- Giriş fareyi engellemez; tıklamalar dünyaya geçer.

## Bu kurulumda yapılan değişiklikler

- Sadece 5 bölgenin metni vardı; bütün vanilla bölgeleri ve başkentler için metin eklendi
  (ilk 5 metin aynen korundu).
- Hata: metni olmayan her bölge de "görüldü" diye kaydediliyordu. Artık bölge ancak giriş gerçekten
  gösterilince kaydedilir. Eski kayıtlar ilk yüklemede taşınır: önceden metni olan 5 bölge görüldü
  kalır, diğerleri (girişi hiç gösterilmemiş olanlar) silinir, böylece bir kez gösterilirler
  (`ZoneIntroDB._version = 2`).
- 1.12'de olmayan `PLAYER_STARTED_MOVING` olayı kaldırıldı (hiç çalışmıyordu).
- Savaşta/ölüyken bekletme eklendi; kayboluş anlık saydamlıktan başlıyor.
- Her yeni bölgede yeni bir çerçeve yaratılıyordu; artık tek bir bekleme çerçevesi var.
- Siyah bantların yüksekliği her gösterimde ekran boyuna göre yeniden hesaplanıyor.
- ElegantSubZones ile sıralama için `ZoneIntroFrame.busy` ve `ZoneIntroFrame.zone` alanları eklendi
  (yeni global yok).
- 11 Aralık 2026: bantlar ekranın %18'i (önceden %22): Cinematic Travel ve ImmersiveDialogUI ile aynı.
  Uçuş ya da diyalog bantları zaten ekrandaysa ikinci bir çift çizilmez. Bir NPC ile konuşurken
  (ImmersiveDialogUI penceresi açıkken) giriş bekler, pencere kapanınca gelir.
