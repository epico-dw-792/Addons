# RPG Camera – Değişiklikler

Sürüm geçmişinin tamamı `README.md` içinde, "Sürümler" başlığında.

## 12 Aralık 2026 – 1.21: kamera ayarları addon'larla taşınsın
- **İstek:** Yeni bir bilgisayara yalnızca addon'lar ve DLL'ler taşındığında kamera ayarları da gelsin
  (WTF klasörü taşınmıyor).
- **Varsayılanlar:** Yeni bir karakterin RPG Camera ayarları artık Naisra'da ayarlananlar: omuz 0.88
  (1.20: 0.66), binek kamerası omuz hizasında (1.20: 0.2 yukarıda), hedefte 3 tık (1.20: 2), yalnızca
  düşmanda ortala (1.20: her seçimde). Kalanı zaten aynıydı (han 0.12 alçak, binekte 3, handa 2.5,
  uçuşta 8 tık, savaştan sonra 5 sn, sallanma 1).
- **Boş WTF:** İlk girişte, kurulumda kamera henüz ayarlı değilse (bu karakterin RPG Camera ayarı yok ve
  UnitXP'de omuz kaydırılmamış), `Config.wtf`'teki kamera ayarları bir kez yazılır: `FoV` 2.1, görüş 2
  (diyalog) 2.6/2/335, görüş 3-5 8.5/11/0, `cameraView` 5, `cameraDistanceMax` 50,
  `cameraDistanceMaxFactor` 2, `cameraYawMoveSpeed` 180, `cameraYawSmoothSpeed` 190,
  `cameraCustomViewSmoothing` 1, `cameraSmoothTrackingStyle` 0, `cameraBobbing` 1,
  `cameraWaterCollision` 0. Oyun kayıtlı görüşleri yalnızca açılışta okuduğu için oyunu bir kez kapatıp
  açmak gerekiyor; sohbette yazıyor. Her kurulumda bir kez (`RPGCameraSetup`, hesap çapında).
- 1.5'in eski geçişi (1.4'ün tek tıkı) yine 2 tık yapıyor, yeni varsayılan 3'e çevirmiyor.
- Bu bilgisayardaki karakterlere ve ayarlara dokunulmuyor: Naisra'nın ayarları var, UnitXP'de omuz 0.88.
- ImmersiveDialogUI'nin "Dialog Camera" kutusu yeni kurulumda artık açık başlıyor (orada değişiklik).
- Test: yeni bilgisayar, ikinci karakter, bu bilgisayar, SuperWoW'suz kurulum ve eski geçiş için yeni test;
  eski testlerde varsayılan değerleri kontrol eden satırlar yeni değerlere çekildi.

## 12 Aralık 2026 – 1.20: kamera kendi kendine önüne dönmesin
- **Sorun:** Kamera bazen, WASD ile yürürken bile, kendi kendine dönüp karakterin önüne geçiyordu.
- **Neden:** RPG Camera kameranı saklarken (hedef seçince, savaş başlayınca, hana girerken, uçuşa binerken
  ve sessiz bir anda kendi görüşüne alırken) o anki açıyı da saklıyordu. O an kamera yüzüne bakıyor ya da
  dönmekteyse, o açı geri geliyordu ve oyunun "smart" takip kamerası yürüdükçe kamerayı o açıya çeviriyordu.
  1.16'nın düzeltmesi (geçmeden önce `cameraYawB/C` ayarını 0 yapmak) işe yaramıyordu: oyun saklanan
  görüşü kendi içinde tutuyor, o ayar yalnızca bir sonraki oturum için yazılan kopya.
- **Düzeltme:** `SaveView`'dan hemen sonra oyunun yazdığı açı (`cameraYawB/C`) okunuyor. Kamera arkandan
  15 dereceden fazla dönükse o görüş kullanılmıyor: kendi görüşüne alma ve han/uçuş kaydı bir sonraki
  bakışa (kamera arkana gelince) kalıyor; hedefin geri çekilmesi görüşle değil adımlarla geri alınıyor.
  Açı okunamazsa davranış eskisi gibi.
- 1.10'un eski kayıt geçişi artık yalnızca bir kez çalışıyor (yeni "adımlarla geri al" durumunu bozmasın diye).
- Uzaklıklara, sürelere, sallanmaya, han ve uçuş kamerasına dokunulmadı. ImmersiveDialogUI'nin görüşleri
  (2 ve 5) yine hiç değişmiyor.
- Test: oyunun gerçek davranışıyla (ayar görüşü değiştirmiyor) yazılan yeni test 1.19'da hatayı aynen
  gösteriyor (hedeften sonra yürürken kamera 150°'ye, yani önüne dönüyor), 1.20'de geçiyor.
- Sürüm 1.20.

## 11 Aralık 2026 incelemesi
- **Handa hedef seçiliyken `/reload`:** Handa ya da şehirde biri (örneğin hancı) seçiliyken `/reload` yapınca ya da bir
  yükleme ekranından geçince, girişteki eski bir 1.10 geçiş satırı hedef kamerası için "görüş 4" yazıyordu. Handa hedef
  kamerası bilerek hiçbir görüş saklamaz (handın görüşü senin kameranı tutar). Seçim kalkınca kamera görüş 4'e, yani
  kapıda saklanan dış kameraya atlıyordu ve handaki yakın kamera kayboluyordu. Artık o geçiş satırı handa çalışmıyor;
  seçim kalkınca handaki yakın kamera kalıyor. Eski (1.7–1.9) kayıtlar için geçiş aynen çalışıyor.
- **`/rpgcam reset`:** Ayarlar sıfırlanırken yeni tablo, 1.9'un "bir kereliğine görüş 5'e geç" işaretini de taşıyordu.
  Sonraki `/reload` ya da girişte kamera bir kez varsayılan görünüme atlıyordu, oysa sıfırlama kameranın o anki durumunu
  bilerek koruyor. Artık o işaret silinir; kamera olduğu yerde kalır.
- Uzaklıklara, sürelere, sallanmaya ve uçuş kamerasına dokunulmadı. Oyunun "smart" takip kamerasıyla ilgili kendi
  kendine dönme konusuna da dokunulmadı.
- Sürüm 1.19.
