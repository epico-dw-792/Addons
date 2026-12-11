# HideErrorFrame

Ekranın üst ortasındaki kırmızı hata yazılarını ("Not enough rage", "Out of range",
"Spell is not ready yet" ...) gizler. 1.1'den beri görev ilerlemesi ("Wolf Pelt: 3/10", "... (Complete)",
"... completed.") ve keşfedilen yerler ("Discovered ...") oyunun kendi sarı satırında görünmeye devam eder.

- `/hideerrors` ne yaptığını yazar
- `/hideerrors all` her şeyi gizler (eski davranış)
- `/hideerrors progress` görev ilerlemesi ve keşifler görünür (varsayılan)

## Ne yapar?

- Oyun açılırken (`VARIABLES_LOADED`) oyunun kendi hata, bilgi ve sistem yazılarını `UIErrorsFrame`
  çerçevesinden çıkarır: kırmızı hata yazıları ekrana gelmez.
- Görev ilerlemesi ve keşif yazıları ("Wolf Pelt: 3/10", "... (Complete)", "Discovered: Goldshire"),
  oyunun kendi kalıplarına uyuyorsa, aynı yerde sarı renkte görünür (varsayılan: `/hideerrors progress`).
- Başka eklentilerin bu çerçeveye yazdıkları (pfQuest, BMRecLevel, GFW_FeedOMatic ...) eskisi gibi gizli kalır.
- `/hideerrors all` çerçeveyi bütünüyle gizler (1.0'daki davranış). Seçim `HideErrorFrameDB` içinde saklanır.

## Diğer eklentilerle birlikte

- **ShaguTweaks "Hide Errors"** modülü farklı bir şeydir: Lua (eklenti) hata pencerelerini gizler,
  bu eklenti ise oyun içi hata yazılarını. İkisi birbirini etkilemez.
- **ShaguTweaks-mods "Smaller Error Frame"** (kapalı) bu çerçevenin yüksekliğini üçte bire indirir;
  açılırsa görev ilerlemesi yazıları da daha az satıra sığar.
- **ShaguTweaks-mods "Loot Monitor"** penceresini bu çerçevenin altına bağlar; gizli çerçeveye bağlamak
  sorun değildir, konum aynı kalır.

## Bu kurulumda yapılan değişiklikler

- 1.1 (11 Aralık 2026): Çerçeve artık bütünüyle gizlenmiyor. Oyunun kendisi oraya hata, bilgi ve sistem
  yazısı yazmıyor (`UI_ERROR_MESSAGE`, `UI_INFO_MESSAGE`, `SYSMSG` olayları çerçeveden çıkarıldı); başka
  eklentilerin yazdıkları da eskisi gibi gizli kalıyor. Yalnızca görev ilerlemesi ve keşif yazıları,
  oyunun kendi kalıplarına (GlobalStrings) uyuyorsa, sarı renkte gösteriliyor. Kayıtlı ayar: `HideErrorFrameDB`.

- Eski kod, `/script UIErrorsFrame:Hide()` yazısını `DEFAULT_CHAT_FRAME.editBox` kutusuna yazıp sohbet
  üzerinden gönderiyordu. `editBox` alanı sonraki istemci sürümlerine aittir (1.12'de tek bir
  `ChatFrameEditBox` vardır); bu yüzden 1.12'de büyük olasılıkla Lua hatası verip hiçbir şey
  gizlemiyordu. Ayrıca `function(self, event, ...)` biçimi 1.12'ye uymuyordu.
  Artık çerçeve doğrudan `UIErrorsFrame:Hide()` ile gizleniyor. Görünür davranış amaçlandığı gibi.

## 11 Aralık 2026 incelemesi

- README'nin "Ne yapar?" bölümü hâlâ 1.0'ı anlatıyordu (çerçeve bütünüyle gizlenir, komut yok).
  1.1'e göre düzeltildi. Kod incelendi, değişmedi.
