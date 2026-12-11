# Cinematic Travel

Uçuş yollarında (gryphon/wyvern/hippogryph) bütün arayüzü gizler, ekranın üstüne ve altına
sinematik siyah bantlar koyar; iniş yapınca arayüzü geri getirir. Ayrıca bir kamp ateşinin
(**Cozy Fire** etkisi) yanında oturunca "huzur modu" açılır: arayüz gizlenir, siyah bantlar gelir
ve InnkeeperRumors'un söylenti kitabı (notice board) açılır.

## Kullanım

- **Uçuş:** Hiçbir şey yapmanıza gerek yok. Uçuş başlayınca (`UnitOnTaxi`) mod kendiliğinden açılır,
  inince kapanır. Uçuşun başında hedef temizlenir.
- **Kamp ateşi:** Cozy Fire etkisi üzerinizdeyken `/sit` yazın ya da otur/kalk tuşuna (varsayılan **X**)
  basın. Kitap açılır; bu bölgede hanciden söylenti dinlediyseniz "Rumors", dinlemediyseniz "Taken"
  sekmesiyle açılır.
  Mod şu durumlarda biter: kitabı kapatınca (Esc), `/stand` ya da X ile kalkınca, ateşten
  uzaklaşınca (etki gidince), savaşa girince veya ölünce.
- **Esc** (1.1): mod sürerken arayüzü geri getirir. Uçuşta o uçuş için (sonraki uçuş yine sinematik),
  kamp ateşinde modu bitirir. Oyun menüsü açılmaz; ikinci Esc menüyü açar. Yalnızca gerçek Esc
  (ya da menü düğmesi) sayılır: uçarken haritayı ya da bir pencereyi açmak, Alt+Z modu bitirmez.
- **Ateşin başına otur düğmesi** (1.1): Cozy Fire etkisi varken ayaktaysan ekranın ortasının biraz
  altında bir kamp ateşi simgesi çıkar; tıklayınca oturursun ve huzur modu başlar.
  `/ctravel sitbutton off` gizler, `/ctravel sitbutton on` geri getirir.
- **`/ctravel`** (ya da `/cinematictravel`): acil durum düğmesi. Uçuş sırasında arayüzü o uçuş için
  geri getirir, tekrar yazınca yeniden gizler. Kamp ateşi modundaysa modu bitirir. Hiçbir mod
  açık değilken yazılırsa arayüzün görünür olduğunu söyler (gizli kalmış bir şey varsa geri açar).

## Neler gizlenir, neler gizlenmez

- `UIParent`'in görünen bütün alt çerçeveleri (WIIIUI'nin çerçeveleri, eylem çubukları, minimap,
  sohbet pencereleri, birim çerçeveleri, çantalar...) ve WIIIUI'nin UIParent'e taşıdığı simgeler
  (dinlenme/savaş/PvP/lider simgeleri) gizlenir.
- **Hiç gizlenmeyenler:** 3B dünya, hata yazıları, GameTooltip, onay pencereleri (StaticPopup:
  grup daveti, diriltme, çağırma...), ImmersiveDialogUI'nin klavye dinleyicisi (`DGossipKeyFrame`),
  söylenti kitabı (`InnkeeperRumorBoard`), bölge yazıları (ElegantSubZones, ZoneIntro ve oyunun
  kendi yazısı - uçarken bölge adları sinematik olarak görünmeye devam eder), oyunun ara sahneleri,
  ve hiçbir şey çizmeyen zamanlayıcı çerçeveleri (ör. WIIIUI'nin düşük can uyarısı; gizlenirse
  zamanlayıcıları dururdu).
- **AI_VoiceOver** çerçeveleri gizlenmez, sadece görünmez yapılır (alpha 0); böylece seslendirme
  ve müzik sesi kaydırması çalışmaya devam eder. İnişte, AI_VoiceOver bu arada kendi saydamlığını
  değiştirmediyse eski hali geri verilir.
- Siyah bantlar (1.1) ekran yüksekliğinin **%18**'i: ImmersiveDialogUI'nin diyalog bantları ve ZoneIntro ile
  aynı. 0,4 saniyede kayarak gelir ve gider.
- Siyah bantlar **HIGH** katmanındadır: söylenti kitabı (DIALOG) ve ZoneIntro sahnesi (FULLSCREEN)
  bantların üstünde görünür. WIIIUI sohbet pencerelerini DIALOG katmanına koyar; mod sürerken
  sohbet pencereleri gizli olduğu için bantların üstüne taşmaz. Uçuşta Enter'a basıp yazarsanız
  yazı kutusu görünür.

## Geri getirme kuralları

- Sadece modun gizlediği çerçeveler geri açılır. Uçuştan önce kapalı olan (sizin ya da başka bir
  eklentinin kapattığı) çerçeve kapalı kalır.
- Mod sürerken sahibi tarafından kapatılan çerçeve (ör. gruptan biri ayrıldı, parti çerçevesi
  kapandı) inişte açılmaz.
- Mod sürerken açılan çerçeve (ör. uçarken açtığınız çanta veya karakter penceresi) görünür kalır,
  inişte kaybolmaz.
- NPC ile konuşma pencereleri (Gossip, Quest, Merchant, Taxi, Bank, Mail, Trainer, Auction...,
  ImmersiveDialogUI'nin D* pencereleri) geri açılmaz: gizlendiklerinde oyun konuşmayı kapatır,
  geri açılsalar boş kalırlardı. Hedefiniz yoksa hedef çerçevesi de açılmaz.
- Çıkışta, `/reload`'da ya da bağlantı koparken (PLAYER_LOGOUT) mod açıksa arayüz önce geri
  getirilir. Böylece görünürlüğünü kayıtlı ayarına yazan eklentiler (ör. pfQuest takip penceresi)
  "gizli" diye kaydetmez; bir sonraki girişte arayüz eksik kalmaz.
- Her 0,5 saniyede bir emniyet kontrolü yapılır: hiçbir mod açık değilse arayüz gizli kalamaz.
  Bir çerçevenin `OnShow` hatası diğerlerinin geri açılmasını engellemez.

## Kamera

Cinematic Travel kameraya hiç dokunmaz: arayüzü gizler ve bantları koyar. Uçuşta kamerayı RPG Camera yönetir
(1.17): kamerayı ortalar, kalkışta yavaşça uzaklaştırıp geniş çekim yapar, inince kalkıştaki kamerayı arkana
dönük geri getirir. İki eklenti aynı kamerayı aynı anda oynatırsa ayarlar bozulabileceği için kamera tek yerde.
ImmersiveDialogUI'nin kayıtlı kameralarına (görünüm 2 ve 5) iki eklenti de dokunmaz. RPG Camera kapalıysa ya da
`/rpgcam flight off` yazılırsa uçuşta kamera olduğu gibi kalır.

## Diğer eklentilerle uyum

- **InnkeeperRumors** (dokunulmadı): şu sözleşme kullanılır: `InnkeeperRumors:ShowBoard(zone, silent, fromNpc)`,
  `InnkeeperRumorBoard.tab` (1 Rumors, 2 Taken, 3 Journal, 4 Hidden), `InnkeeperRumors_DB.heard[zone]`.
  InnkeeperRumors yüklü değilse kamp ateşi modu hiç açılmaz (arayüz boşuna gizlenmez).
- **ShaguTweaks** (auto-dismount): "ayakta olmalısınız" hatasında `SitOrStand()` çağırıp sizi kaldırır.
  Cinematic Travel bu hatayı görüp oturduğunuzu anlar; o kalkış kamp ateşi modunu başlatmaz.
  `SitOrStand` ve `DoEmote` kancaları zincirlidir: önceki fonksiyon bütün argümanlarla çağrılır,
  dönüş değerleri aynen geri verilir.
- **ZoneIntro / ElegantSubZones:** uçarken yeni bir bölgeye girerseniz giriş sahnesi ve bölge adı
  siyah bantların üstünde görünür.
- **WIIIUI:** WIIIUI'nin kendi gizle/göster zincirleri (ör. `WIIIUI_dummyFrame`) korunur; inişte
  portre ve çubuk yazıları geri gelir.

## Bu kurulumda yapılan değişiklikler

- Uçuş ve kamp ateşi modu üst üste gelince (kamp ateşindeyken uçuşa binmek) gizlenen çerçevelerin
  listesi sıfırlanıyordu; o çerçeveler bir daha açılmıyordu (görünmez arayüz). Artık tek bir liste
  ve tek karar noktası var; iki mod da bitince her şey geri gelir.
- Gizlenen her çerçeve kaydedilir: mod sürerken sahibi kapatırsa kapalı kalır, sahibi/kullanıcı
  açarsa görünür kalır (yukarıdaki kurallar). Başka eklentilerin çerçeveye yazdığı `Show`/`Hide`
  değiştirmeleri korunur.
- Onay pencereleri, bölge yazıları ve zamanlayıcı çerçeveleri artık gizlenmiyor; NPC pencereleri
  listesi genişletildi.
- Çıkış/`/reload` sırasında arayüz geri getiriliyor; ölüm ve savaşa giriş kamp ateşi modunu
  hemen bitiriyor; geri açarken bir hatanın diğerlerini durdurmaması sağlandı.
- Kitap kapandıktan sonra X ile kalkınca mod yeniden başlıyordu (SitOrStand aç/kapa düğmesidir);
  artık oturma durumu takip ediliyor (yürüyünce, `/stand` ile ya da "ayakta olmalısınız" hatasıyla
  güncellenir).
- InnkeeperRumors yokken ya da kitap açılamazken arayüz yarım saniyeliğine gizlenip geri geliyordu;
  artık hiç gizlenmiyor. Mod sadece kendi açtığı kitabı kapatır.
- Siyah bantlar ekranın iki kenarına bağlandı (UI ölçeği/çözünürlük değişse de tam genişlik).
- Buff tarayıcı tooltip her taramada yeniden bağlanıyor (sahibini kaybedince boş dönüyordu).
- `SitOrStand`/`DoEmote` kancaları tam zincirli hale getirildi.
- Yeni: `/ctravel`, `/cinematictravel` (yeni global: `SLASH_CINEMATICTRAVEL1/2`, `SlashCmdList.CINEMATICTRAVEL`).
