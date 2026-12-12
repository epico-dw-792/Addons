# RPG Camera (RPG Kamerası)

Tek oyunculu RPG'lerdeki (Skyrim gibi) kamera, WoW 1.12'de:

- **Hiçbir şey seçili değilken** kamera sağ omzunun üstünde ve alçakta durur; karakter ekranın
  solunda, önün ve sağın açık.
- **Bir şey seçince** (bir düşman, bir NPC, konuştuğun biri ya da okuduğun bir görev panosu) ya da
  **savaş başlayınca** kamera yarım saniyede kayarak arkana, ortaya gelir, biraz yükselir ve fare
  tekerleğinin iki tıkı kadar geri çekilir. Bitince **tıklamadan önceki
  kamerana** döner: açısı ve uzaklığı tam olarak (görüş 4'te saklanır). Tavşan, sincap gibi küçük
  hayvanları seçmek kamerayı oynatmaz.
- **Kamera yalnızca arkandayken saklanır** (1.20): yüzüne bakarken ya da kamera dönerken bir şey seçersen,
  hana girersen ya da uçuşa binersen o açı saklanmaz; böylece kamera sonradan kendi kendine önüne dönmez.
- **Savaştan sonra** kamera 5 saniye daha savaş görünümünde kalır (yağmalarken ya da hemen ardından
  ikinci düşmanı çekerken gidip gelmesin diye). Bir NPC'den ayrılınca yine 1 saniye bekler.
- **Handa ya da şehirde** (dinlenme alanında) kamera iki buçuk tık yaklaşır ve biraz alçalır; 4 yardadan
  yakına hiç gelmez. Girerken kameran saklanır, çıkınca **tam o uzaklığa** döner ve kamera arkana gelir
  (kapıda dönmekte olan açı geri gelmez; tıklayarak yürürken de kamera önüne geçmez).
  İçeride bir hedef seçince kamera yükselir ama geri çekilmez; handaki kameran kıpırdamaz.
- **Konuşurken** kamera tamamen ImmersiveDialogUI'nindir: diyalog kamerası tam kaydettiğin gibi açılır,
  konuşma bitince varsayılan kameran gelir ve konuştuğun kişiden ayrılana kadar RPG Camera uzaklığa
  dokunmaz.
- **Seçim kalkıp savaş bitince** bir saniye bekler (Tab ile bir düşmandan ötekine geçerken sağa sola
  sallanmasın diye), sonra omzunun üstüne geri süzülür. Ölüp yerde kalan, yağmalamak için seçili
  tuttuğun düşman kamerayı ortada tutmaz.
- **Binekteyken** (binek hızında bir süre gidince) kamera ortaya yaklaşır, biraz yükselir ve üç tık
  geri çekilir. İnince o tıklar geri alınır, açı senin bıraktığın gibi kalır.
- **Uçuş yolunda** ortada ve sabit kalır (Cinematic Travel'ın siyah bantlarıyla birlikte sinematik).
- **Ölünce** omuz üstüne döner.

## Seninle birlikte hareket (The Witcher, Skyrim gibi)
- **Yürürken ve koşarken** kamera adımlarınla sallanır: her adımda hafifçe yukarı-aşağı, her iki
  adımda bir sağa-sola, başı da adımla azıcık eğilir. Hızlandıkça ritim de genişlik de artar;
  yürürken daha yumuşaktır. Başlarken ve dururken sallanma yavaşça girer ve söner.
- **Binekte** dörtnalın daha ağır ritmi.
- **Dururken** (savaş ve hedef yokken) çok yavaş bir nefes alıp verme.
- **Sert bir darbe** (canının en az %6'sı; kritik ve ezici vuruşlar daha çok) kamerayı bir an sarsar.
- **Yüksekten düşünce** (ya da zıplayınca, daha az) inişte kamera hafifçe çöker ve yaylanarak
  yerine oturur.
- Bunların hepsi **çok hafif** tutuldu ve kare hızından bağımsız. Fazla gelirse azalt, az gelirse
  artır: `/rpgcam sway 0.5` ya da `/rpgcam sway 1.5`. Hiç istemezsen `/rpgcam calm`.
- Hızın ve düşüşlerin ölçülmesi için **SuperWoW** (`UnitPosition`) kullanılır. SuperWoW yoksa
  yürüme tuşlarına bakılır (iki fare tuşuyla yürüme ve düşüşler o zaman algılanmaz).

**Gerekenler:** UnitXP SP3 istemci modu (`UnitXP_SP3.dll`). Kamerayı yana, yukarı ve açıya o
kaydırıyor. Mod yoksa addon hiçbir şey yapmaz ve hata vermez.

## Ayarlamak
Kameranın üç duruşu var ve hepsini **UnitXP'nin kendi düğmeleriyle** ayarlarsın (`/unitxp`
penceresindeki *Left Player / Right Player, Raise / Lower Camera, CamPitch Up / Down* ya da
Tuş Atamaları'ndaki UnitXP kamera tuşları):

- **Hiçbir şey seçili değilken** düğmelere basarsan **omuz kamerasını** ayarlamış olursun.
- **Bir şey seçiliyken** basarsan **hedef kamerasını** ayarlamış olursun.
- **Binekte giderken** basarsan **binek kamerasını** ayarlamış olursun.
- UnitXP'nin **Reset Camera** düğmesi o anki kamerayı **RPG Camera'nın ilk ayarına** döndürür
  (omuz üstü, hedef ya da binek kamerası; seçtiğin omuz korunur). Kamerayı ortaya almak istersen
  Left/Right Player ile ortala.

Ayarlar karakter başına kaydedilir (gnome ile tauren'in omzu aynı yerde değil). İlk açılışta (1.21'den
beri Naisra'da ayarlanan değerler) omuz kaydırması 0.88 (UnitXP'nin "Left Player" düğmesine 8 basış),
hedef kamerası ortada ve 0.33 daha yüksek, binek kamerası 0.308 yanda ve omuz hizasında, han kamerası
0.12 daha alçaktır; hedefte 3 tık geri çekilir ve yalnızca saldırabileceğin bir şey seçince ortalar.
Yükseklik ve açı UnitXP'de daha önce ayarladığın değerlerden başlar. Oyunda kendine göre ayarlayabilirsin.

**Yeni bilgisayar (1.21):** Yalnızca AddOns klasörünü ve DLL'leri taşıyıp WTF'yi boş başlatırsan,
ilk girişte RPG Camera ayarlanmış kamerayı bir kez yazar: görüş alanı (FoV 2.1, SuperWoW), diyalog
kamerası (görüş 2: 2.6 uzaklık, 2 eğim, 335 açı), varsayılan kamera (görüş 5: 8.5 uzaklık, 11 eğim)
ve kamera hızları/sınırları. Oyun kayıtlı görüşleri yalnızca açılırken okuduğu için oyunu bir kez
kapatıp açman gerekir (sohbette yazar). Kamerası zaten ayarlı bir kurulumda (RPG Camera ayarı olan bir
karakter ya da UnitXP'de omuzu kaydırılmış bir hesap) hiçbir şeye dokunmaz; her kurulumda yalnızca bir kez
çalışır (`RPGCameraSetup`).

## Komutlar
| Komut | Ne yapar |
|---|---|
| `/rpgcam` | Ayarları ve yardımı yazar |
| `/rpgcam on` · `off` | Aç / kapat (kapalıyken kamera omuz üstünde kalır) |
| `/rpgcam swap` | Omuz değiştir: sağ ↔ sol (Tuş Atamaları'nda da var: *RPG Camera → Swap shoulder*) |
| `/rpgcam enemy` | Yalnızca saldırabileceğin bir şey seçince ortala (1.21'den beri varsayılan) |
| `/rpgcam all` | Ne seçersen seç ortala |
| `/rpgcam speed <0.2-3>` | Ortaya gelme süresi (saniye; geri dönüş bunun 1.6 katı) |
| `/rpgcam wait <0-5>` | Seçim kalkınca omuza dönmeden önce beklenen süre (varsayılan 1) |
| `/rpgcam sway <0-2>` | Adımlarla sallanmanın gücü (varsayılan 1; 0 kapalı) |
| `/rpgcam breathe on` · `off` | Dururken nefes |
| `/rpgcam shake on` · `off` | Darbe sarsıntısı ve iniş çökmesi |
| `/rpgcam zoom <0-5>` | Hedefe bakarken kaç tekerlek tıkı geri çekileceği (varsayılan 3, 0 kapalı) |
| `/rpgcam ridezoom <0-8>` | Binekte kaç tık geri çekileceği (varsayılan 3) |
| `/rpgcam restzoom <0-3>` | Handa ve şehirde kaç tık yaklaşacağı (varsayılan 2.5) |
| `/rpgcam inn on` · `off` | Han ve şehir kamerası (yakın ve alçak) |
| `/rpgcam hold <0-15>` | Savaştan sonra kaç saniye beklenecek (varsayılan 5) |
| `/rpgcam calm` | Hiç hareket yok: yalnızca omuz ve orta |
| `/rpgcam panic` | Kamera bir yerde takılı kaldıysa: hemen varsayılan görünümüne (ImmersiveDialogUI'nin "Set Default Camera"sı) döner, RPG Camera'nın sonradan geri vereceği her şey unutulur. Tuş Atamaları'nda: *Camera back to default (panic)* |
| `/rpgcam routes` | Süresi öğrenilmiş uçuş rotaları |
| `/rpgcam reset` | İlk ayarlara dön |

## Diğer addon'larla uyumu
- **UnitXP_SP3_Addon:** Onun düğmeleri ve tuşları kancalanır; bastığında o anki duruş kaydedilir.
  Kameranın şu anki değerleri onun ayar tablosuna da yazılır, böylece düğmeleri hep doğru yerden
  başlar. Girişte kendi kayıtlı kamerasını geri koyar; RPG Camera yarım saniye sonra devralır. Her
  yükleme ekranından sonra kamera yeniden yerine konur.
- **ImmersiveDialogUI:** "Set Dialog Camera" görüş 2'ye, "Set Default Camera" görüş 5'e kaydeder.
  RPG Camera bu ikisine hiç dokunmaz: yalnızca kendi görüşünde (3) yakınlaşıp uzaklaşır; adım atmadan
  önce kamerayı olduğu gibi görüş 3'e kopyalar ve ona geçer (kamera kıpırdamaz). Böylece oyun açık
  olan görüşü kameranın hareketiyle güncelliyor olsa bile senin iki ayarın değişmez. Tıklamadan
  önceki kamera görüş 4'te saklanır (Home ve End tuşları görüşler arasında gezerken 3 ve 4'te
  RPG Camera'nınkileri görürsün). Konuşmada ve ImmersiveDialogUI'nin (ya da Home/End'in) bir görüşe
  geçmesinden sonra, hedefin kamerası bitene kadar RPG Camera uzaklığa karışmaz. Geri çekilmişken
  "Set Default Camera"ya basma: o uzaklığı varsayılan diye kaydeder.
- **CinematicTravel:** Uçuşta kamera ortada kalır, bantlar ve gizlenen arayüz onda.
- 1.12'de yapılamayanlar: görüş açısı (FOV), duvara göre omuz değiştirme, hedefe kendiliğinden dönen
  kamera.

## Sürümler
- 1.21: Yeni bilgisayara yalnızca addon'lar ve DLL'ler taşındığında kamera ayarları da gelir. Varsayılanlar
  artık Naisra'da ayarlanan değerler (omuz 0.88, binek omuz hizasında, hedefte 3 tık, yalnızca düşmanda
  ortala) ve boş bir WTF ile ilk girişte görüş alanı, diyalog/varsayılan kamera ve kamera hızları bir kez
  yazılır (yukarıda "Yeni bilgisayar"). Bu bilgisayardaki karakterlerin ayarlarına ve `Config.wtf`'e
  dokunulmaz.
- 1.20: Kamera artık kendi kendine karakterin önüne dönmüyor (WASD ile yürürken de). Neden: RPG Camera
  kameranı saklarken (hedef seçince, savaş başlayınca, hana girerken, uçuşa binerken) o anki açıyı da
  saklıyordu. Kamera o an yüzüne bakıyorsa ya da dönmekteyse, bu açı sonra geri geliyordu ve oyunun takip
  kamerası ("smart") yürüdükçe kamerayı o açıya, yani önüne çeviriyordu. 1.16 bunu, geçmeden önce
  açının ayarını (CVar) sıfırlayarak çözmeye çalıştı; ama oyun saklanan görüşleri kendi içinde tutuyor,
  o ayar yalnızca bir sonraki oturum için yazılan kopya. Artık RPG Camera, kaydettiği açıyı hemen geri
  okuyor ve kamera arkandan 15 dereceden fazla dönükse saklamıyor: hedefte geri çekilme adımlarla geri
  alınır, handa ve uçuşta kamera arkana gelince saklanır. Uzaklıklar, süreler ve hareketler aynı.
- 1.19: Handa ya da şehirde biri seçiliyken `/reload` yapınca (ya da bir yükleme ekranından sonra), seçim kalkınca kamera
  artık kapıda saklanan dış kameraya atlamıyor; handaki yakın kamera kalıyor. `/rpgcam reset`ten sonraki ilk girişte kamera
  artık bir kereliğine varsayılan görünüme (görüş 5) geçmiyor. Uzaklıklar, süreler ve hareketler aynı.
- 1.18: `/rpgcam panic` (ve tuşu): kamera hemen varsayılan görünümüne döner, borç kalmaz; uçuştaysan o uçuşun
  kalanında geniş çekim tekrar yapılmaz. Uçuş haritasından seçtiğin bir rota bir kez uçulunca süresi öğreniliyor
  (15 saniyeden kısa uçuşlar hariç); aynı rotada kamera inişten yaklaşık 5 saniye önce yavaşça geri yaklaşır,
  inince yine kalkıştaki kameran tam olarak geri gelir. Güvenlik ağı: anlamsız bir adım sayısı (sayı değil ya da
  çok uzak) unutulur, 10 saniyeden uzun kalmış bir zoom hızı ayarı geri alınır.
- 1.17: Uçuşta geniş çekim. Kalkınca kamera 4 saniyede yavaşça 8 tekerlek adımı uzaklaşıyor (oyunun en uzak
  noktasında durur). Kalkıştaki kameran RPG Camera'nın açık olmayan görünümünde saklanıyor; inince olduğu gibi,
  arkana dönük geri geliyor. İniş yerindeki duvar ve ağaçlar mesafeyi değiştirmiyor. Şehirden şehre uçarken önce
  şehrin kamerası geri veriliyor, inince yine şehrin yakın kamerası geliyor. IDUI'nin görünümlerine (2 ve 5)
  dokunulmaz. `/rpgcam flight <0-15>` uzaklığı ayarlar, `/rpgcam flight off` kapatır. Uçuşta /reload yapılırsa
  yeniden uzaklaşmaz, inince yine kameran gelir.
- 1.16: Kamera artık kendi kendine yana ya da yüzüne dönmüyor. Oyunun Smart takibi, tıklayarak
  yürürken kamerayı hep arkana değil, açık olan kamera görünümünde saklı açıya döndürüyor. RPG Camera
  kameranı saklayıp geri koyarken o anki açıyı da saklıyordu (handa birine bakarken, kapıda kamera
  dönerken). Bu açı geri gelince kamera her tıklamada oraya dönüyordu; WASD ile yürüyüp sonra hedef
  seçince kamera arkanda saklandığı için düzeliyordu. Artık RPG Camera'nın geçtiği her görünüm önce
  "arkanda" yapılıyor; uzaklık ve yükseklik aynı kalıyor. Hedef bitince kamera arkana dönüyor.
  IDUI'nin görünümlerine dokunulmaz. (1.15'teki ek adım kaldırıldı; yanlış tahmindi.)
- 1.15 (yerine 1.16): takibin durduğunu sanıp kamerayı yeniden görünüme alıyordu.
- 1.14 (sebep 1.16'da bulundu): Hana tıklayarak girince kamera artık takibi bırakmıyor. Oyunun kamera takibi (smart,
  tıklayarak yürüme) o an açık olan kamera görünümü kaydedilince duruyor ve başka bir görünüme
  geçilene kadar durmuş kalıyor. 1.10-1.13 handa ne kadar yaklaşılabileceğini ölçmek için açık olan
  görünümü kaydediyordu; karakter dönünce kamera arkasına gelmiyor, yüzüne bakıyordun. Artık uzaklık,
  kapıda zaten saklanan (açık olmayan) görünümden okunuyor. Uzaklıklar ve yaklaşma aynı.
- 1.13: Handan her çıkışta kamera biraz daha uzaklaşmıyor. 1.12 çıkarken uzaklığı ölçüp farkı
  kapatıyordu, ama dışarı çıkarken arkandaki kamera bir an hâlâ içeride; duvarlar o ölçümü kısaltıyor ve
  her ziyaret kamerayı biraz daha uzağa atıyordu. 1.13 girişteki kamerayı (1.11 gibi) saklar ve
  çıkarken tam onu geri koyar; ama önce onun açısını "arkanda" yapar, böylece kapıda dönmekte olan açı
  geri gelip kamerayı önüne koymaz. Kapıda biten bir savaş ve savaşırken dışarı çıkma da girişteki
  (dışarıdaki) kamerayı kullanır.
- 1.12 (yerine 1.13): çıkarken uzaklığı ölçüp farkı kapatmayı denedi.
- 1.12: Handan çıkınca kamera artık önüne dönmüyor. 1.11 girişteki kamerayı açısıyla birlikte geri
  koyuyordu; tıklayarak yürürken kapıda kamera daha arkana dönüyor olduğundan o yarım açı geri geliyor
  ve kamera karakterin önüne geçiyordu. Artık sadece uzaklık not edilip geri getirilir (oyunun sakladığı
  uzaklık okunur, aradaki fark kadar zoom yapılır); hiçbir görüşe geçilmez, açın ve oyunun kamera
  takibi olduğu gibi kalır. Oyun uzaklığı söylemezse aynı tık sayısıyla geri çıkılır. `/rpgcam`
  durum satırında uzaklığın okunup okunmadığı görünür.
- 1.11: Handan çıkınca kamera girdiğin andaki kamerana tam olarak döner. Önceden aynı sayıda tıkla
  geri çıkılıyordu, ama içeride duvarlar kamerayı içeri itiyor ve oyunun zoom'u oradan çalışıyor:
  dönüş her seferinde başka yere düşüyordu. Artık girerken kameran RPG Camera'nın boştaki görüşünde
  saklanır, çıkarken o görüş geri konur. İçeride hedef seçmek kamerayı yükseltir ama geri çekmez
  (handaki kamera kaymasın diye). Savaşın tam kapıda bitmesi, içeride konuşma, savaşırken dışarı
  çıkma ve /reload da tam dönüşle çalışır.
- 1.10: Geri çekilme ve yaklaşma artık yükselme/alçalmayla aynı anda başlar, gecikip sert gelmez, handan
  çıkınca kamera girmeden önceki yerine döner (önceden ötesine gidiyordu). Sebep: 1.7'den beri her
  adımdan hemen önce kamera RPG Camera'nın görüşüne geçiriliyordu; oyun bir görüşe geçerken kısa bir
  geçiş yapıyor ve o sırada verilen zoom gecikiyor ya da kayboluyordu. Artık bu geçiş sessiz bir anda
  yapılır (konuşmadan ya da girişten bir saniye sonra), hedef kamerası senin kameranı 3 ve 4'ten boşta
  olanında saklar; adım başlarken hiçbir görüşe geçilmez. RPG Camera'nın kendi geçişinden hemen sonra
  bir adım gerekirse geçiş bitene kadar bekler. Dost hedeflerdeki yarım saniyelik bekleme kaldırıldı.
- 1.9: 1.8 geri alındı; uzaklık yine 1.7'deki gibi. 1.8 yumuşaklık için zoom'u her karede küçük
  parçalarla yapıyordu, ama oyun her çağrıyı en az bir tam adım saydı: kamera hedefte en uzağa, handa
  karakterin içine gidiyordu. 1.9 ilk girişte bir kereliğine kamerayı varsayılan görüşüne (görüş 5)
  koyar ve 1.8'in bıraktığı yanlış bilgiyi siler.
- 1.8 (geri alındı): zoom'u her karede küçük adımlarla yapmayı denedi.
- 1.7: ImmersiveDialogUI'nin iki kamerası (diyalog ve varsayılan) artık hiç değişmez. 1.6 konuşmada,
  konuşmadan sonra ve handa onların görüşü açıkken yakınlaşıp uzaklaşıyordu; oyun açık görüşü
  kameranın hareketiyle güncellerse bu, kaydettiğin uzaklıkları kaydırıyordu (çıkışta da öyle
  kaydediliyordu). Artık RPG Camera yalnızca kendi görüşünde (3) adım atar, konuşmada ve ondan sonra
  hedefin kamerası bitene kadar karışmaz; tıklamadan önceki kamera görüş 4'te saklanır.
- 1.6: Han ve şehir kamerası iki buçuk tık yaklaşır (1.5'in bir tıkı belli olmuyordu), yine 4
  yardadan yakına gelmez. Konuşmada diyalog kamerası da iki tık geri çekilir; önce seçip konuşmak ile
  doğrudan sağ tıklamak artık aynı görünür (dost bir hedefte geri çekilme yarım saniye bekler, diyalog
  kamerasının üstüne denk gelsin diye). 1.5'in bir tık ayarı bir kereliğine 2.5'e çekilir.
- 1.5: Hedefe bakarken iki tık geri çekilir ve bitince tıklamadan önceki kameraya döner (açı da;
  1.4 açıyı ImmersiveDialogUI'nin varsayılan görüşünden alıyordu, dar yerlerde çirkin duruyordu).
  Savaştan sonra 5 saniye bekleme, küçük hayvanlar yok sayılır, geri çekilme yükselmeyle aynı sürede
  (oyunun zoom hızı o an için ayarlanıp geri konur). Binekte üç tık geri, handa ve şehirde bir tık
  yakın ve biraz alçak. 1.4'ün bir tık ayarı bir kereliğine ikiye çekilir.
- 1.4: Geri çekilme fare tekerleğinin bir tıkına indi (1.3'te 2,5'ti, fazlaydı). Seçim bitince kamera
  aynı miktarda yakınlaşmak yerine varsayılan görüşüne (görüş 5) döner; 1.3'te dönüş her seferinde biraz
  kayıyordu. 1.3'ün 2,5 ayarı bir kereliğine 1'e çekilir.
- 1.3: Hedefe bakarken (bir şey seçince ya da savaşta) kamera biraz yükselmenin yanında biraz da geri
  çekilir; seçim kalkınca bıraktığın uzaklığa döner. 1.12 kameranın uzaklığını okuyamadığı için ne kadar
  geri çekildiği kaydedilir (/reload ve çıkış-girişte de doğru döner). `/rpgcam zoom` ile ayarlanır.
- 1.2: Sallanma yarıdan da aza indi (adımlar, nefes, darbe ve iniş daha hafif). UnitXP'nin Reset
  Camera düğmesi artık kamerayı ortaya değil, RPG Camera'nın ilk ayarına döndürüyor; 1.1'de bu
  düğmeyle ortaya alınmış omuz kamerası bir kereliğine geri konuyor.
- 1.1: Adımlarla sallanma, binekte dörtnal ritmi, dururken nefes, sert darbede sarsıntı, düşüşte
  yaylanan iniş; binek kamerası. Hareketin hepsi `/rpgcam sway | breathe | shake | calm` ile
  ayarlanır.
- 1.0: İlk sürüm.
