# ComfyAtmosphere (addon) – Bu kurulumda yapılan değişiklik

Kaynak: https://github.com/aloofbit/comfyatmosphere, sürüm v0.17.1-alpha (`addon/ComfyAtmosphere`). Lisans GPL-3.0.
Tek bir değişiklik var, `ComfyAtmosphere.lua` içinde:

- **Minimap düğmesi tıklamaya cevap vermiyordu.** Düğmenin sağ tık menüsü `UIDropDownMenu_CreateInfo` ile
  kuruluyor; bu işlev 2.x'te geldi, 1.12'de yok. 1.12'nin `UIDropDownMenu_Initialize`'ı menüyü hemen kurduğu için
  hata girişte çıkıyor ve düğme daha tıklama işlevini ve minimapteki yerini almadan yarıda kalıyordu. Artık
  `MenuInfo()` bu işlev yoksa düz bir tablo veriyor (1.12'de menü satırları zaten düz tablo). Sol tık ayarlar
  penceresini, sağ tık menüyü açıyor.

Ayarların kendisine, `/atmos` komutuna ve DLL ile konuşan kısma dokunulmadı.

## 11 Aralık 2026 incelemesi
Hepsi `ComfyAtmosphere.lua` içinde; ayarların kendisine, varsayılanlara ve görünüşe dokunulmadı.
- **DLL yokken boşuna yoklama:** Bildirim çerçevesi (comfyNotice) DLL yüklü değilken de oturum boyunca saniyede iki kez
  olmayan bir CVar'ı soruyordu (her seferinde pcall ile yakalanan bir hata). Artık girişte DLL yoksa çerçeve durur. DLL
  varken bildirimler eskisi gibi gelir.
- **"Ayar sayfası yok" mesajı her girişte:** Düz 1.12 istemcide (`GameOptions` tablosu yok) seçenekler penceresinde Atmosphere sayfası
  olamıyor; "this client's options panel has no page..." satırı her girişte ve her `/reload`'da sohbete yazılıyordu.
  Artık bir kez yazılır (`ComfyAtmosphereDB.noPanelNoticeShown`). Ayarlar yine `/atmos` ve minimap düğmesiyle açılır.
- **Eksik CVar korumaları:** DLL'in başka bir sürümünde olmayabilecek CVar'lar artık okunmadan önce yoklanıyor:
  gölge eşitleme (`comfyVolume`, saniyede iki kez çalışıyordu: eksikse her seferinde hata verirdi), ayar penceresindeki
  bağımlılıklar (eksikse o ayar gri kalır), hata ayıklama panelindeki görünüm (`comfyDebugView`; eksikse 0 sayılır, ">"
  ve "<" kısa bir mesaj yazar). `GetCVarDefault` olmayan istemcide yuvarlak gölge oyunun varsayılanı olan 1'e döner.
- Bu sürümle (v0.17.1) eşleşen DLL'de bütün bu CVar'lar var; o durumda davranış aynı.
