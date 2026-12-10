# Fizzwidget Feed-O-Matic – Bu kurulumda yapılan değişiklikler

Orijinal açıklama `readme.txt` dosyasındadır. Aşağıdaki düzeltmeler bu kurulum (WoW 1.12.1, Vanilla Plus,
34 eklenti birlikte) için yapıldı. Ayarlar (`FOM_Config` ve diğer SavedVariables) aynı biçimde kalır.

## Diğer eklentileri etkileyen düzeltmeler (GFWTooltip.lua)
- `GameTooltip:SetOwner` kancası x/y kaydırma değerlerini atıyordu. pfQuest tarayıcısının ve AtlasLoot
  ganimet düğmelerinin ipuçları bu yüzden yanlış yere açılıyordu. Artık tüm argümanlar aynen aktarılıyor.
- Tüm kancalar (SetHyperlink, SetLootItem, SetQuestItem, SetQuestLogItem, SetInventoryItem, SetMerchantItem,
  SetCraftItem, SetTradeSkillItem, SetAuctionSellItem, ContainerFrameItemButton_OnEnter, ContainerFrame_Update,
  GameTooltip_OnHide, SetItemRef, AuctionFrame_LoadUI) artık bütün argümanları geçiriyor ve orijinal fonksiyonun
  dönüş değerlerini geri veriyor. `ContainerFrameItemButton_OnEnter(button)` açıkça düğme verilerek
  çağrılırsa o düğme kullanılıyor (önceden `this` kullanılıyordu).
- İstemcide bulunmayan bir fonksiyon artık "nil çağıran" bir kancayla değiştirilmiyor.
- Sızan genel değişkenler yerelleştirildi: `size` (WIIIUI de `size` adlı genel değişken kullanıyor),
  `lSuppressInfoAdd`, `tooltip`, `tooltipName`.

## Hata düzeltmeleri (FeedOMatic.lua)
- `/fom level off` hata veriyordu (`FOM_Status` yazım hatası, doğrusu `FOM_State`).
- `/fom savequest off` ve `/fom savebonus off` seçeneği kapatmıyordu (değer `true` yazılıyordu).
- `AvoidUsefulFood` ana anahtarı seçenekler penceresinde güncellenmiyordu; artık görev/bonus/yemek pişirme
  seçeneklerinden otomatik hesaplanıyor (`Avoid9` yazım hatası da bu sayede kalktı).
- `/fom reset` varsayılan tablonun kendisini veriyordu; ikinci sıfırlamada değişmiş "varsayılanlar" geliyordu.
- `/fom saveforcook gray` (ve "gri" tarifler) 1 değerini alıyordu (yeşil ile aynı); seçenekler penceresindeki
  gibi artık 0 = "yemek pişirmede kullanılan tüm yiyecekler".
- Yemek pişirme penceresi taraması bir tarifin gördüğü en yüksek rengi sonsuza dek saklıyordu; artık her
  taramada güncel renkler kullanılıyor (beceri arttıkça turuncu → gri).
- Görev hedefi olan yiyecekler hiç tanınmıyordu (yiyecek listesi eşya kimliği, görev hedefi isim tutuyor).
  Artık görev günlüğündeki eşya hedefleri isimle hatırlanıyor; görev için toplanan yiyecek beslemede atlanıyor.
- Görev günlüğü her yiyecek yığını için yeniden okunuyordu; artık arama başına bir kez.
- Elle besleme mesajı yığının son parçası için geldiğinde (`GetContainerItemLink(nil)`) hata veriyordu.
- Evcil hayvan adı henüz bilinmiyorken (giriş/çağırma anı) ipucu, mutluluk mesajı, hata mesajı,
  PetRename/PetAbandon yolları hata verebiliyordu; korundu.
- `PetRename`/`PetAbandon` kancaları artık tüm argümanları geçirip orijinalin dönüş değerini veriyor ve
  kendi kayıt işleri başarısız olsa bile orijinali çağırıyor.
- Seçenekler penceresinden "ipucu" açılınca ipucu geri çağırımı da kaydediliyor (önceden yeniden yükleme
  gerekiyordu).
- Gizli tarama ipucu (`FOMTooltip`) her taramadan önce yeniden sahipleniyor (sahipsiz ipucu boş kalır).
- Eski kayıtlı ayarlarda `KeepOpenSlots` / `SaveForCookingLevel` eksikse sayı karşılaştırması hata
  vermesin diye varsayılan değer yazılıyor.
- Yerel olmayan istemcilerde aile adı `nil` iken `FOM_LocaleInfo[nil]` hatası önlendi.

## Performans
- `FOM_OnUpdate` her karede `UnitClass("player")` çağırıyordu. Sınıf artık önbellekte; avcı olmayan
  karakterlerde `OnUpdate` betiği tamamen kaldırılıyor.

## Genel değişkenler
- Kaldırılan (sızıntı): `realClass`, `_`, `name`, `amount`, `powerType`, `foodName`, `petName`, `level`,
  `newNum`, `diets`, `foodQuality`, `itemName`, `aUseful`, `bUseful`, `size`, `lSuppressInfoAdd`,
  `tooltip`, `tooltipName`.
- Eklenen: yok. Genel fonksiyonlar, eğik çizgi komutları (`/fom`, `/feed`, `/feedomatic`, `/petfeed`, `/pf`),
  tuş ataması ve SavedVariables değişmedi.

## Değişmeyenler
- Ortak kütüphaneler (GFWUtils v8, GFWTable v6) GFW_HuntersHelper ile uyumlu; hangisi önce yüklenirse
  yüklensin en yeni sürüm kullanılır.
- Varsayılan davranış (besleme sırasında "/emote" ile duyuru, uyarı seviyeleri) aynı kaldı.

## Artisan's Ledger ile uyum
- Yemek yapma tarifleri (hangi yiyeceğin Cooking'de işe yaradığı) yalnızca Blizzard'ın meslek
  penceresi açıkken okunuyordu. Artisan's Ledger o pencerenin yerine geçtiği için hiç okunmuyordu;
  artık meslek sayfaları defterde açıkken de okunuyor.
