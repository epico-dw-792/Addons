# ComfyAtmosphere

**comfyatmos.dll**'nin (istemciye VanillaFixes ile yüklenen motor parçası) ayar arayüzüdür:
volumetrik ışık ve sis, güneş gölgeleri, lambalar ve deniz fenerleri, su (köpük, dalga, yansıma),
bulutlar, renk, çimen rüzgârı ve günün saati. Asıl işi DLL yapar; eklenti DLL'in CVar'larını
(`comfy...` ayarları) okur ve yazar. Ayarları istemci kendisi `Config.wtf`'e kaydeder (yalnız
varsayılandan farklı olanları); eklentinin kendi kaydı (`ComfyAtmosphereDB`) sadece minimap
düğmesinin yerini ve bir kerelik bildirimi tutar.

DLL yüklü değilse eklenti hiçbir şey söylemez, sayfa ve düğme eklemez.

## Kullanım

- **Ayarlar penceresi:** `/atmos` (ya da `/atmos options`) veya minimap düğmesine sol tık.
  Üstte "Atmosphere Effects" (hepsi birden aç/kapa), altında bölümler: Light, Fog, Lamps, Shadows,
  Sky, Clouds, Color, Grass, Water, Time. Kaydırıcılar oynarken değer hemen dünyaya yansır;
  pencereyi kapatmak değerleri saklar. "Defaults" düğmesi comfyatmos.ini'deki değerlere döner.
  Bağımlı ayarlar (ör. "Volumetric Light Strength") ana kutusu kapalıyken gri görünür.
- **Video > Atmosphere sayfası:** İstemcinin seçenek paneli veri tabanlıysa (GameOptions tablosu)
  aynı ayarlar Video altında "Atmosphere" sayfası olarak da eklenir. Panel yoksa bir kez
  "/atmos yazın" denir (her girişte tekrarlanmaz).
- **Time bölümü:** Sunucu saati, bilgisayar saati ya da sabit saat. Sabit saatte kaydırıcı ve
  `<` `>` düğmeleri saati değiştirir, "Day/Night" gündüz/gece arasında atlar. Bu yalnızca sizin
  ekranınızı etkiler.
- **Minimap düğmesi:** sol tık ayarlar; sağ tık menü (Options, Debug, Stats, Probe); sürükleyerek
  minimap kenarında taşınır.
- **Diğer komutlar:** `/atmos stats` (DLL'in ölçümleri ekranda), `/atmos debug` (hata ayıklama
  paneli: probe, stats, benchmark, trace, debug görünümleri, geliştirici tuşları), `/atmos help`.
  Başka her metin DLL'e gider ve cevabı sohbete yazılır (ör. `/atmos reload`, `/atmos rays`,
  `/atmos volume`, `/atmos bench`, ya da comfyatmos.ini değerleri).
- **Tuş atamaları** (Key Bindings > ComfyAtmosphere, başlangıçta boş): Probe, Stats, Debug paneli,
  ini'yi yeniden oku, güneş ışınları aç/kapa, volumetrik ışık aç/kapa, benchmark, günün saati
  ileri/geri (basılı tutunca tekrar eder), gündüz/gece.
- Güneş gölgeleri çizilirken oyunun karakterlerin altına koyduğu yuvarlak gölge kapatılır
  (`shadowLOD` 0); çıkışta oyunun varsayılanına döner, böylece DLL kaldırılırsa gölge geri gelir.

## Diğer eklentilerle uyum

- **UnitXP_SP3_Addon / yağmur:** UnitXP_SP3_Addon her ayar yüklemesinde DLL'e "disableRain"
  gönderiyordu; ayar ne olursa olsun yağmur kapanıyordu. Bu kurulumda o hata düzeltildi: yağmur,
  UnitXP ayarlarında "Disable Rain" işaretli değilse açık kalır. ComfyAtmosphere'in "Rain Darkness"
  ve "Rain on Water" ayarları yağmur açıkken görünür.
- **ShaguTweaks:** "Darkened UI" açıksa ayarlar penceresi de karartılır (ShaguTweaks.DarkenFrame).
- **Cinematic Travel:** uçuşta ve kamp ateşi modunda ayar/istatistik/debug pencereleri diğer
  arayüzle birlikte gizlenir, inişte açık olanlar geri gelir. Atmosfer zamanlayıcıları ana arayüze
  bağlı olmadığı için uçarken de çalışmaya devam eder.
- **Minimap:** Düğme minimap merkezinden 80 birim uzağa konur (InnkeeperRumors'un düğmesi de 80).
  WIIIUI minimap'in boyutunu değiştirdiği için düğme kenardan biraz içeride/dışarıda durabilir;
  sürükleyerek yerini değiştirebilir ya da MinimapButtonFrame'e toplatabilirsiniz.
- Etkiler grafik kartına yük bindirir: en pahalısı "Volumetric Light"tır (dünyayı güneşten ikinci
  kez çizer). FPS düşerse önce onun kalitesini düşürün.

## Bu kurulumda yapılan değişiklikler

- Minimap düğmesine sağ tıklayınca Lua hatası: `UIDropDownMenu_CreateInfo` 1.12'de yok. Artık
  varsa o, yoksa düz bir tablo kullanılıyor.
- DLL'in sağlamadığı CVar'lar artık her yerde kontrol ediliyor: eski bir DLL'de `comfyVolume` ya da
  `comfyDebugView` yoksa gölge eşitleme (yarım saniyede bir) ve debug paneli hata vermez; ayarlar
  penceresinde bağımlılığı olmayan kontrol gri görünür.
- `GetCVarDefault` olmayan bir istemcide çıkışta hata verilmesin diye yuvarlak gölgenin varsayılanı
  için "1" yedeği eklendi.
- DLL yokken yarım saniyede bir hata üreten bildirim yoklaması artık durduruluyor.
- "Seçenek panelinde sayfa yok" mesajı her girişte değil, bir kez gösteriliyor
  (`ComfyAtmosphereDB.noPanelNoticeShown`).
- 171 global yazımı incelendi: hiçbiri sızan yerel değişken değil. 151 `COMFYATMOSPHERE_*` metni
  seçenek paneli tarafından `_G[option.name]` ile okunur, 11 `BINDING_*` tuş atama ekranı için,
  `ComfyAtmosphere_*` fonksiyonları Bindings.xml ve test aracı içindir; hepsi yerinde bırakıldı.
