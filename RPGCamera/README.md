# RPG Camera (RPG Kamerası)

Tek oyunculu RPG'lerdeki (Skyrim gibi) kamera, WoW 1.12'de:

- **Hiçbir şey seçili değilken** kamera sağ omzunun üstünde ve alçakta durur; karakter ekranın
  solunda, önün ve sağın açık.
- **Bir şey seçince** (bir düşman, bir NPC, konuştuğun biri ya da okuduğun bir görev panosu) ya da
  **savaş başlayınca** kamera yarım saniyede kayarak arkana, ortaya gelir ve biraz yükselir.
- **Seçim kalkıp savaş bitince** bir saniye bekler (Tab ile bir düşmandan ötekine geçerken sağa sola
  sallanmasın diye), sonra omzunun üstüne geri süzülür. Ölüp yerde kalan, yağmalamak için seçili
  tuttuğun düşman kamerayı ortada tutmaz.
- **Binekteyken** (binek hızında bir süre gidince) kamera ortaya yaklaşır ve biraz yükselir.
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
| `/rpgcam calm` | Hiç hareket yok: yalnızca omuz ve orta |
| `/rpgcam reset` | İlk ayarlara dön |

## Diğer addon'larla uyumu
- **UnitXP_SP3_Addon:** Onun düğmeleri ve tuşları kancalanır; bastığında o anki duruş kaydedilir.
  Kameranın şu anki değerleri onun ayar tablosuna da yazılır, böylece düğmeleri hep doğru yerden
  başlar. Girişte kendi kayıtlı kamerasını geri koyar; RPG Camera yarım saniye sonra devralır. Her
  yükleme ekranından sonra kamera yeniden yerine konur.
- **ImmersiveDialogUI:** Diyalog kamerası (SetView 2/5) yakınlığı ve açıyı değiştirir, RPG Camera
  yana ve yukarı kaydırmayı; ikisi birlikte çalışır.
- **CinematicTravel:** Uçuşta kamera ortada kalır, bantlar ve gizlenen arayüz onda.
- 1.12'de yapılamayanlar: görüş açısı (FOV), duvara göre omuz değiştirme, hedefe kendiliğinden dönen
  kamera.

## Sürümler
- 1.2: Sallanma yarıdan da aza indi (adımlar, nefes, darbe ve iniş daha hafif). UnitXP'nin Reset
  Camera düğmesi artık kamerayı ortaya değil, RPG Camera'nın ilk ayarına döndürüyor; 1.1'de bu
  düğmeyle ortaya alınmış omuz kamerası bir kereliğine geri konuyor.
- 1.1: Adımlarla sallanma, binekte dörtnal ritmi, dururken nefes, sert darbede sarsıntı, düşüşte
  yaylanan iniş; binek kamerası. Hareketin hepsi `/rpgcam sway | breathe | shake | calm` ile
  ayarlanır.
- 1.0: İlk sürüm.
