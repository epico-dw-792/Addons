# SimpleFPS

Ekranın sağ alt köşesinde küçük, arka plansız bir FPS (kare/saniye) göstergesi.

## Ne yapar?

- "FPS: 60" yazısını ZoneIntro ile aynı yazı tipi (Morpheus) ve altın renkte gösterir.
- Saniyede 2 kez güncellenir; çok hafiftir (gizliyken hiç çalışmaz).
- Tıklanamaz, oyunu engellemez.

## Komutlar

- `/sfps` veya `/simplefps` – göster / gizle
- `/sfps show` – göster
- `/sfps hide` – gizle

Gizle / göster tercihi artık kaydedilir (`SimpleFPSDB`), /reload ve yeniden girişte korunur.

## Diğer eklentilerle birlikte

- **ShaguTweaks-mods "MiniMap Framerate & Latency"** (varsayılan kapalı) minimap altına FPS ve gecikme
  kutuları ekler. İkisini birden açarsanız FPS iki yerde görünür; birini seçin.
  (MinimapButtonFrame bu kutuları artık toplamıyor.)
- **WIIIUI** alt çubuğu ekranın altını kaplar; gösterge WIIIUI'nin sağ alt kısmıyla üst üste gelirse
  `/sfps hide` ile gizleyebilirsiniz (konumu `SimpleFPS.lua` içindeki `SetPoint` satırındadır).

## Bu kurulumda yapılan değişiklikler

- `/sfps hide` ile gizleme artık kalıcı (eskiden her /reload'da gösterge geri geliyordu).
  Yeni kayıtlı değişken: `SimpleFPSDB` (`## SavedVariables` satırı .toc dosyasına eklendi).
- Değer değişmediyse yazı yeniden kurulmuyor (küçük bir performans iyileştirmesi).
