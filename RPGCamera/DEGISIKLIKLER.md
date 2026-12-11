# RPG Camera – Değişiklikler

Sürüm geçmişinin tamamı `README.md` içinde, "Sürümler" başlığında.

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
