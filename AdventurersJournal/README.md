# Adventurer's Journal (Maceracı Günlüğü)

Sen oynarken kendini kendisi yazan bir günlük. Gün sonunda açıp okuduğunda kuru bir kayıt listesi
değil, karakterinin ağzından kısa bir hikâye görürsün. Dil İngilizce ve bilerek basit tutuldu.

Örnek bir sayfa:

> *This is where it all started: Teldrassil. I was young, and the world was wide. I came upon
> Aldrassil, a place I did not know. Conservator Ilthalaine gave me a task: "The Balance of Nature".*
>
> *Now I can fly to Astranaar. From Auberdine I took to the air. I landed in Rut'theran Village.*

## Günlüğe neler yazılır
- **Gün:** her takvim günü tek bir gün sayfasıdır. O gün kaç kez girip çıkarsan çık, yazılanlar aynı
  günün altında devam eder; uzun bir aradan sonra dönünce sayfaya *"Later that day I took up the road
  again in Darkshore."* gibi bir satır düşer ve yeni paragraf başlar. Gece yarısını geçince yeni gün
  başlar. Gün, saatine göre sabah, öğle, akşam ya da gece cümlesiyle açılır. Inner Voice da kuruluysa
  sayfa, karakterinin o sabahki uyanma düşüncesiyle başlar.
- **Yolculuk:** yeni bölgeye ilk giriş, eski bir bölgeye dönüş, keşfedilen yerler, zindanlar.
  45 kadar vanilla bölgesi ve 24 zindan için ayrı bir tasvir cümlesi var.
- **Görevler:** kimden ne aldın, neyi teslim ettin, neyi bıraktın.
- **Savaş:** ölümün (seni kim, ya da düşmek, boğulmak, ateş öldürdüyse ona göre), dirilişin,
  nadir (rare), elit ve world boss düşmanlar (her biri ilk kez öldürülünce).
- **Ganimet:** mavi ve üstü eşyalar, rengiyle birlikte.
- **İlerleme:** seviye (10, 20, 30, 40, 50, 60 için özel cümleler), yeni uçuş noktaları ve uçuşlar,
  itibar seviyesi değişimleri, yeni ev hanı, yeni öğrenilen büyüler, meslekte 75/150/225/300,
  ilk 1, 10, 50, 100, 250, 500, 1000 ve 5000 altın.
- **Yoldaş (1.7):** avcının petleri. Kurulumda zaten olan pete bir kez "geriye dönük" bir sayfa satırı,
  yeni evcilleştirilen her pete (adı, türü, bölge) bir satır, petin her düşüşüne (yeriyle) bir satır.
- **Senin notların:** kitaptaki *Add note* düğmesiyle ya da `/journal note ...` ile kendi satırını yazarsın.

Paragraflar bölge değişince, dört cümleden sonra ve ölümden önce bölünür; böylece sayfa
blok metin gibi değil, kısa hikâye paragrafları gibi okunur.

## Kitap
- **Innkeeper Rumors 2.9 kuruluysa günlük onun kitabının 4. sekmesidir** (*Adventurer's Journal*):
  solda günler (en yenisi üstte, yanında o günün bölgesi), sağda o günün sayfası. Shift+L, `/journal`
  ve Rumors'un *Read the Day* düğmesi o sekmeyi açar. Arama kutusu sayfaların içini de okur. Altta
  *Today · Add Note · Older · Newer*. Bu addon'un kendi penceresini istersen: `/journal window`.
- Innkeeper Rumors yoksa (ya da `/journal window` ile) kendi penceresi açılır: Folio'nun metal
  çerçevesi, koyu taşın üstünde yırtık kenarlı bir parşömen. Sayfalar arasında üstteki iki okla
  gezersin, aralarında *Page 3 of 7* gibi sayfa sayacı durur; *Today* düğmesi bugüne döner.
- Kâğıdın üstünde: gün başlığı (Morpheus), altında küçük bir seviye/bölge satırı, ince bir çizgi,
  sonra hikâye (düz, koyu mürekkep; gölgesiz).
- Sürükleyerek taşıyabilirsin, yeri hatırlanır. ESC ile kapanır.
- Tuş ataması: *Key Bindings → Adventurer's Journal → Günlüğü aç/kapat*.

## Komutlar
| Komut | Ne yapar |
|---|---|
| `/journal` ya da `/aj` | Kitabı açar/kapatır |
| `/journal note <metin>` | Bugünün sayfasına kendi satırını ekler |
| `/journal day <sayı>` | O günün sayfasını açar |
| `/journal scale <0.6-1.4>` | Kitabın boyutu |
| `/journal window` | Kendi penceresi ↔ Innkeeper Rumors kitabının sekmesi |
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
**1.7** - Yoldaş
- Petin günlüğe giriyor (yukarıda "Yoldaş"). Kayıtlı ayarlara `pets` ve `petsSeen` eklendi.

**1.6** - Kendi penceresi Folio görünüşünde
- Günlüğün kendi penceresi (Innkeeper Rumors yokken ya da `/journal window` ile) artık metal
  çerçeveli: halkada deri günlük resmi, kırmızı X; koyu taşın üstünde yırtık kenarlı bir parşömen,
  üstte sayfa sayacı iki ok düğmesinin arasında, altta kırmızı *Today* ve *Add note* düğmeleri.
- Folio gerekiyor (zip'te var).

**1.5** - Aynı tarih, aynı gün
- Artık her oturum değil, her takvim günü bir gün sayfası. Aynı gün içinde tekrar girdiğinde yazılanlar
  aynı günün altında devam ediyor. 20 dakikadan uzun bir aradan sonra "Later that day..." türünden bir
  dönüş satırı ve yeni paragraf geliyor. Gece yarısını geçerek oynarsan yeni tarih yeni gün oluyor.
- Eski günlükler bir kereliğine düzeltiliyor: aynı tarihli günler ilkinin altında birleşiyor, araya dönüş
  satırı giriyor. İçinde hiçbir şey olmayan (sadece uyanma düşüncesi olan) fazladan günler siliniyor.
  Kayıtlarından hiçbir satır kaybolmuyor.

**1.4** - Innkeeper Rumors kitabının 4. sekmesi
- Innkeeper Rumors 2.9 kuruluysa günlük kendi penceresi yerine o kitabın *Adventurer's Journal*
  sekmesinde açılıyor (Shift+L, `/journal`, *Read the Day*). Kayıtlar aynı yerde, aynı biçimde.
- Kitap için okuma işlevleri: `AdventurersJournal_NumDays`, `_DayInfo`, `_DayText`, `_DayAt`.
  Yeni bir satır yazılınca kitap hemen güncellenir.
- `/journal window`: istersen yine kendi penceresi.

**1.3** - Okunabilirlik (Innkeeper Rumors 2.8 ile aynı yazı düzeni)
- Hikâye artık süslü Morpheus yerine düz Friz 13 ile, koyu mürekkep renginde ve gölgesiz yazılıyor.
- Gün başlığı kâğıdın üstüne taşındı (Morpheus 18, koyu kahve); soluk kalan "Level 8 - Teldrassil"
  satırı kendi satırına geçti (Friz 12, daha koyu) ve altına ince bir ayraç çizgisi geldi.
- Koyu zemin için yapılmış açık renkler kâğıtta koyulaştırılıyor: beyaz eşya adları mürekkep rengine,
  yeşil eşyalar koyu yeşile döner. Mavi ve mor eşyalar kendi rengini korur. Kayıtlar değişmez,
  sadece sayfada böyle görünür.
- Başlığın eski yerinde (koyu bant) artık *Page 3 of 7* sayacı var.

**1.2** - Innkeeper Rumors ile bağlantı
- **Shift+L** artık bu günlüğü açar (Innkeeper Rumors 2.6, L tuşu görev kaydına geçince Shift+L'yi
  bir kereliğine buraya verir; tuş boşsa ya da Rumors'a aitse).
- Hancıya iş sorduğunda günlüğe yazılır: *"Over a drink, Innkeeper Keldamyr shared the talk of
  Teldrassil. 5 tasks, by the sound of it."*
- Bir hancının anlattığı görevi aldığında kimden duyduğun da yazılır: *"It was Innkeeper Keldamyr
  who had put me onto it."*
- Görev teslim edince aldığın ödül yazılır: *"For my trouble I was given [Gnarled Staff] and
  15 silver."* (Bu kısım Innkeeper Rumors olmadan da çalışır.)
- Innkeeper Rumors'un Journal sekmesindeki **Read the Day** düğmesi bu günlüğü görevin bittiği
  günün sayfasında açar.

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

## 11 Aralık 2026 incelemesi
- **Oyunun işlevi her zaman çağrılıyor:** görev alma, teslim, bırakma ve uçuş kancaları günlüğe yazmayı
  korumasız yapıyordu; günlükte bir hata çıksaydı oyunun kendi işlevi (görevi almak, teslim etmek,
  bırakmak, uçmak) hiç çağrılmazdı. Artık günlüğün işi `pcall` içinde, oyunun işlevi her zaman çağrılıyor.
- **"[]" yok:** teslimde oyun bir ödül eşyasını henüz yüklememişse adı boş geliyor ve sayfaya "[]"
  yazılıyordu ("paid me with [], 2 [Healing Potion]..."). Artık adı gelmeyen eşya yazılmıyor
  (Innkeeper Rumors 3.0.3'teki düzeltmenin aynısı).
- **"an owl":** pet satırlarında türün adı sesli harfle başlayınca "a owl" yazıyordu (Teldrassil'de
  bir avcının ilk evcilleştirdiği hayvan çoğu zaman Strigid Owl). Artık "an owl" / "An owl". Kayıtlar
  değişmedi; eski satırlar da doğru okunuyor.
