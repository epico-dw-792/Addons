# ElegantSubZones

Oyunun ekranın ortasında çıkan yeşil/sarı bölge yazısını tamamen kapatır ve yerine ekranın üst
kısmında altın renkli, Morpheus yazı tipiyle, yavaşça belirip kaybolan şık bir yazı gösterir.

## Ne gösterir

- **Yeni bir bölgeye girince:** büyük yazıyla bölge adı (ör. "Elwynn Forest"), altında küçük
  yazıyla bulunduğunuz alt bölge (ör. "Goldshire") ve bölgenin PvP durumu ("(Alliance Territory)",
  "(Contested Territory)"; renkleri oyunun kendi yazısındakiyle aynı).
- **Bölge içinde yer değiştirince** (alt bölgeler, bina ve mağara içleri): alt bölgenin adı;
  alt bölgeden çıkıp açık araziye geçince bölgenin adı. Aynı ad üst üste tekrar edilmez.
- "Free-For-All PvP Zone" uyarısı (ör. Gurubashi Arena) oyunun kendi alt bölge çerçevesinden
  gelmeye devam eder.

Ayarı veya komutu yoktur. Yazı fare tıklamalarını engellemez.

## ZoneIntro ile birlikte (kim neyi gösterir)

Bu iki eklenti aynı işi iki kez yapmasın diye sıraya konuldu:

- **ZoneIntro** bir bölgeye **ilk kez** girdiğinizde (ve o bölge için metni varsa) siyah bantlı,
  bölgenin hikâyesini anlatan sinematik bir giriş gösterir. Bu giriş beklerken ve ekrandayken
  ElegantSubZones kendi yazısını bekletir. Giriş bitince sadece bulunduğunuz **alt bölgenin** adını
  gösterir (bölge adı zaten girişte göründü).
- Bölgeye sonraki girişlerinizde ve bölge içindeki bütün değişimlerde yazıyı **ElegantSubZones**
  gösterir.
- Savaştayken ZoneIntro girişi bekletir (savaş bitince gösterir); bu durumda ElegantSubZones bölge
  adını beklemeden gösterir.
- Teknik sözleşme: ZoneIntro, giriş beklerken/gösterirken `ZoneIntroFrame.busy = true` yapar;
  ElegantSubZones buna bakar (en fazla 30 saniye bekler). ZoneIntro yoksa ElegantSubZones tek
  başına her şeyi gösterir.

## Diğer eklentilerle uyum

- Oyunun `ZoneTextFrame` çerçevesinin `Show`/`SetAlpha` fonksiyonları ve `ZoneTextString`/
  `SubZoneTextString` yazıları boşaltılır. Bu kurulumda başka hiçbir eklenti bu çerçevelere dokunmaz.
  WIIIUI'nin "Move/Hide Zone text" seçeneği yalnızca minimap üstündeki bölge yazısını
  (`MinimapZoneTextButton`) etkiler; ikisi çakışmaz.
- **Cinematic Travel:** uçarken arayüz gizlense de bu yazı görünür kalır; uçuş boyunca geçtiğiniz
  bölgelerin adları sinematik olarak çıkar.
- NewLevelFrame'in seviye atlama penceresi de ekranın üstündedir; seviye atlama ile bölge değişimi
  aynı anda olursa yazılar kısa bir süre üst üste gelebilir.

## Bu kurulumda yapılan değişiklikler

- Her karede çalışan "bekçi" kaldırıldı: `SetText` zaten boşaltıldığı için hiçbir şey yapmıyordu,
  sadece her karede boşuna çalışıyordu.
- Oyunun yazısı artık arayüz yüklenirken kapatılıyor (girişte bir an görünmüyor); kapatma bir kez
  yapılıyor.
- Yeni bölgeye girişte bölge adı + alt bölge + PvP durumu gösteriliyor (önceden sadece alt bölge
  adı çıkıyordu, bölge adı hiç görünmüyordu). Bina/mağara içleri (`ZONE_CHANGED_INDOORS`) eklendi.
- ZoneIntro ile sıralama eklendi (yukarıda).
- Animasyon fonksiyonu her gösterimde yeniden yaratılmıyor.
