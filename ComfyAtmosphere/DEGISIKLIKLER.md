# ComfyAtmosphere (addon) – Bu kurulumda yapılan değişiklik

Kaynak: https://github.com/aloofbit/comfyatmosphere, sürüm v0.17.1-alpha (`addon/ComfyAtmosphere`). Lisans GPL-3.0.
Tek bir değişiklik var, `ComfyAtmosphere.lua` içinde:

- **Minimap düğmesi tıklamaya cevap vermiyordu.** Düğmenin sağ tık menüsü `UIDropDownMenu_CreateInfo` ile
  kuruluyor; bu işlev 2.x'te geldi, 1.12'de yok. 1.12'nin `UIDropDownMenu_Initialize`'ı menüyü hemen kurduğu için
  hata girişte çıkıyor ve düğme daha tıklama işlevini ve minimapteki yerini almadan yarıda kalıyordu. Artık
  `MenuInfo()` bu işlev yoksa düz bir tablo veriyor (1.12'de menü satırları zaten düz tablo). Sol tık ayarlar
  penceresini, sağ tık menüyü açıyor.

Ayarların kendisine, `/atmos` komutuna ve DLL ile konuşan kısma dokunulmadı.
