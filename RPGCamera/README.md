# RPG Camera (RPG Kamerası)

Tek oyunculu RPG'lerdeki (Skyrim gibi) kamera, WoW 1.12'de:

- **Hiçbir şey seçili değilken** kamera sağ omzunun üstünde ve alçakta durur; karakter ekranın
  solunda, önün ve sağın açık.
- **Bir şey seçince** (bir düşman, bir NPC, konuştuğun biri ya da okuduğun bir görev panosu) ya da
  **savaş başlayınca** kamera yarım saniyede kayarak arkana, ortaya gelir, biraz yükselir ve fare
  tekerleğinin iki tıkı kadar geri çekilir; yükselme ve geri çekilme tek bir hareket gibi, aynı
  eğriyle aynı anda başlayıp biter. Bitince **tıklamadan önceki
  kamerana** döner: açısı ve uzaklığı tam olarak (görüş 4'te saklanır). Tavşan, sincap gibi küçük
  hayvanları seçmek kamerayı oynatmaz.
- **Savaştan sonra** kamera 5 saniye daha savaş görünümünde kalır (yağmalarken ya da hemen ardından
  ikinci düşmanı çekerken gidip gelmesin diye). Bir NPC'den ayrılınca yine 1 saniye bekler.
- **Handa ya da şehirde** (dinlenme alanında) kamera iki buçuk tık yaklaşır ve biraz alçalır; 4 yardadan
  yakına hiç gelmez. Çıkınca o tıklar geri alınır, açı senin bıraktığın gibi kalır.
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

Ayarlar karakter başına kaydedilir (gnome ile tauren'in omzu aynı yerde değil). İlk açılışta omuz
kaydırması 0.66 (UnitXP'nin "Left Player" düğmesine 6 basış), hedef kamerası ortada ve 0.33 daha
yüksektir; yükseklik ve açı UnitXP'de daha önce ayarladığın değerlerden başlar. Bunlar ilk tahmin:
oyunda kendine göre ayarla.

## Komutlar
| Komut | Ne yapar |
|---|---|
| `/rpgcam` | Ayarları ve yardımı yazar |
| `/rpgcam on` · `off` | Aç / kapat (kapalıyken kamera omuz üstünde kalır) |
| `/rpgcam swap` | Omuz değiştir: sağ ↔ sol (Tuş Atamaları'nda da var: *RPG Camera → Swap shoulder*) |
| `/rpgcam enemy` | Yalnızca saldırabileceğin bir şey seçince ortala |
| `/rpgcam all` | Ne seçersen seç ortala (varsayılan) |
| `/rpgcam speed <0.2-3>` | Ortaya gelme süresi (saniye; geri dönüş bunun 1.6 katı) |
| `/rpgcam wait <0-5>` | Seçim kalkınca omuza dönmeden önce beklenen süre (varsayılan 1) |
| `/rpgcam sway <0-2>` | Adımlarla sallanmanın gücü (varsayılan 1; 0 kapalı) |
| `/rpgcam breathe on` · `off` | Dururken nefes |
| `/rpgcam shake on` · `off` | Darbe sarsıntısı ve iniş çökmesi |
| `/rpgcam zoom <0-5>` | Hedefe bakarken kaç tekerlek tıkı geri çekileceği (varsayılan 2, 0 kapalı) |
| `/rpgcam ridezoom <0-8>` | Binekte kaç tık geri çekileceği (varsayılan 3) |
| `/rpgcam restzoom <0-3>` | Handa ve şehirde kaç tık yaklaşacağı (varsayılan 2.5) |
| `/rpgcam inn on` · `off` | Han ve şehir kamerası (yakın ve alçak) |
| `/rpgcam hold <0-15>` | Savaştan sonra kaç saniye beklenecek (varsayılan 5) |
| `/rpgcam calm` | Hiç hareket yok: yalnızca omuz ve orta |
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
- 1.8: Yükselme ve geri çekilme (hana girip çıkarken alçalma ve yaklaşma da) artık tek, yumuşak bir
  hareket. Geri çekilme önceden oyunun kendi zoom'una tek seferde bırakılıyordu, kayma ile aynı anda
  bitmiyordu; şimdi her karede küçük adımlarla, kaymayla aynı eğride (başta ve sonda yavaş) ve aynı
  sürede yapılır. Oyunun zoom hızı ayarına artık hiç dokunulmaz.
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
