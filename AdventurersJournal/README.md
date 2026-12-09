# Adventurer's Journal (Maceracı Günlüğü)

Sen oynarken kendini kendisi yazan bir günlük. Gün sonunda açıp okuduğunda kuru bir kayıt listesi
değil, karakterinin ağzından kısa bir hikâye görürsün. Dil İngilizce ve bilerek basit tutuldu.

Örnek bir sayfa:

> *This is where it all started: Teldrassil. I was young, and the world was wide. I came upon
> Aldrassil, a place I did not know. Conservator Ilthalaine gave me a task: "The Balance of Nature".*
>
> *Now I can fly to Astranaar. From Auberdine I took to the air. I landed in Rut'theran Village.*

## Günlüğe neler yazılır
- **Gün:** her oturum yeni bir gün sayfasıdır. 20 dakikadan uzun ara verdiysen yeni gün başlar;
  `/reload` ya da kısa bir mola aynı günde devam eder. Gün, saatine göre sabah, öğle, akşam ya da
  gece cümlesiyle açılır. Inner Voice da kuruluysa sayfa, karakterinin o sabahki uyanma düşüncesiyle başlar.
- **Yolculuk:** yeni bölgeye ilk giriş, eski bir bölgeye dönüş, keşfedilen yerler, zindanlar.
  45 kadar vanilla bölgesi ve 24 zindan için ayrı bir tasvir cümlesi var.
- **Görevler:** kimden ne aldın, neyi teslim ettin, neyi bıraktın.
- **Savaş:** ölümün (seni kim, ya da düşmek, boğulmak, ateş öldürdüyse ona göre), dirilişin,
  nadir (rare), elit ve world boss düşmanlar (her biri ilk kez öldürülünce).
- **Ganimet:** mavi ve üstü eşyalar, rengiyle birlikte.
- **İlerleme:** seviye (10, 20, 30, 40, 50, 60 için özel cümleler), yeni uçuş noktaları ve uçuşlar,
  itibar seviyesi değişimleri, yeni ev hanı, yeni öğrenilen büyüler, meslekte 75/150/225/300,
  ilk 1, 10, 50, 100, 250, 500, 1000 ve 5000 altın.
- **Senin notların:** kitaptaki *Add note* düğmesiyle ya da `/journal note ...` ile kendi satırını yazarsın.

Paragraflar bölge değişince, dört cümleden sonra ve ölümden önce bölünür; böylece sayfa
blok metin gibi değil, kısa hikâye paragrafları gibi okunur.

## Kitap
- Eşya okuma (ItemText) parşömeniyle aynı görünüm. Sayfalar arasında oklarla gezersin,
  *Today* düğmesi bugüne döner.
- Sürükleyerek taşıyabilirsin, yeri hatırlanır. ESC ile kapanır.
- Tuş ataması: *Key Bindings → Adventurer's Journal → Günlüğü aç/kapat*.

## Komutlar
| Komut | Ne yapar |
|---|---|
| `/journal` ya da `/aj` | Kitabı açar/kapatır |
| `/journal note <metin>` | Bugünün sayfasına kendi satırını ekler |
| `/journal day <sayı>` | O günün sayfasını açar |
| `/journal scale <0.6-1.4>` | Kitabın boyutu |
| `/journal clear confirm` | Bütün sayfaları siler (geri alınamaz) |

Kayıtlar karakter başına tutulur (`AdventurersJournalDB`).

## Diğer addon'larla uyumu
- **Inner Voice:** uyanma düşüncesini `AdventurersJournal_SetWakeLine` ile günlüğe verir. Biri
  kurulu değilse öteki tek başına sorunsuz çalışır.
- **ImmersiveDialogUI:** görev kabul ve teslim işlevleri zincirleme sarıldı; Immersive'in kendi
  düğmeleri de aynı işlevleri çağırdığı için görevler iki yoldan da günlüğe düşer, oyunun asıl işlevi
  her zaman çağrılır.
- **InnkeeperRumors, pfQuest, CinematicTravel:** ortak global ya da çerçeve adı yok; uçuşu
  CinematicTravel'dan bağımsız olarak `TakeTaxiNode` üzerinden izler.
- **pfQuest, AI_VoiceOver, InnkeeperRumors:** onlar da `AbandonQuest` / `GetQuestReward` işlevlerini
  sarıyor. Günlük kendi sarmalayıcısını oyun yüklendikten sonra (VARIABLES_LOADED) en dışa koyar ve
  hep bir öncekini çağırır; zincir kopmaz.
- Sohbete sadece kendi kısa "Journal:" bilgilerini yazar (ör. "written down."), başkasına hiçbir şey göndermez.

## Bu kurulumda yapılan değişiklikler
**1.1**
- Oyuna girişte bölge adı bir an boş geldiği için gün boş bölgeyle başlıyordu. Bu yüzden başlık
  "Level 7 - , Teldrassil" gibi görünüyor, uyandığın yer de "I traveled back to Teldrassil." diye
  yolculuk gibi yazılıyordu. Artık gün, bölge adı gelince sessizce tamamlanıyor.
- İçine hiçbir şey yazılmamış bir gün (sadece uyanma düşüncesi), sonraki girişte yenisini açmak
  yerine yeniden kullanılıyor. Kısa girip çıkmalar boş gün biriktirmiyor.
- "Yeni karakter mi?" kararı, seviyenin henüz 0 okunabildiği yükleme anında değil, oyuna girişte
  veriliyor. Önceden addon sonradan kurulan her karakteri yeni sanıp ilk gidilen bölgeleri
  "ilk kez" diye yazıyordu.
- Kayıtlı günlük ilk açılışta kendiliğinden onarılır: boş bölgeler doldurulur, hatalı "döndüm"
  satırları ve boş günler silinir (en son gün kalır). Görev, keşif gibi gerçek kayıtlara dokunulmaz.

**1.0** - İlk sürüm, bu kurulum için yazıldı.
