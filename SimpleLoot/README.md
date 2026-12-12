# SimpleLoot

Hafif, animasyonlu loot / para / tecrübe bildirimi ve tek başınayken otomatik loot.

## Ne yapar?

- **Bildirimler**: aldığınız eşyalar (simge + adet), para ve kazandığınız tecrübe ekranın sağ-ortasında
  sırayla sağdan kayarak belirir, 4 saniye sonra kaybolur (aynı anda en fazla 10 bildirim).
- **Tek başınayken otomatik loot**: grupta / raidde değilseniz ve çantada boş yer varsa loot penceresi
  açıldığında her şey otomatik alınır ve loot penceresi görünmez açılır.
- Grupta ya da çanta doluyken loot penceresi normal çalışır. Çanta tamamen doluysa
  "Inventory is Full!" bildirimi çıkar.
- Ayar ya da slash komutu yoktur.

## Diğer eklentilerle birlikte

- **SuperAPI / SuperWoW otomatik loot**: SuperAPI'nin "Autoloot" ayarı (varsayılan: Shift ile aç)
  istemcinin kendi otomatik loot'unu yönetir. SimpleLoot tek başınayken zaten her şeyi alır; ikisi
  birlikte sorun çıkarmaz. Grupta otomatik loot isterseniz SuperAPI ayarını kullanın.
- **ShaguTweaks-mods "Loot Monitor"** (varsayılan kapalı) loot'u ayrı bir kayan pencerede gösterir;
  ikisini birden açarsanız aynı loot iki yerde görünür. Birini seçin.
- **ShaguTweaks-mods "Loot Cursor"** (varsayılan kapalı) loot penceresini imlecin altına taşır;
  SimpleLoot ile çalışır.
- **BagSorter** ile aynı anda çalışabilir (SimpleLoot sadece okur, eşya taşımaz).

## Bu kurulumda yapılan değişiklikler

- **Lua 5.0 uyumu**: dosya WoW 1.12'de olmayan `string.match` fonksiyonunu kullanıyordu; oyunda sadece
  AI_VoiceOver'ın eklediği bir yama sayesinde çalışıyordu (AI_VoiceOver kapatılınca her loot / tecrübe
  mesajında hata verirdi). Artık `string.find` kullanılıyor.
- **Grupta başkalarının loot'u gösterilmiyor**: her `CHAT_MSG_LOOT` mesajı gösteriliyordu; grupta
  "X receives loot", zar ("Greed Roll ...") ve "You have selected Greed" mesajları da sizin
  loot'unuz gibi ekrana geliyordu. Artık sadece kendi mesajlarınız ("You receive loot / item",
  "You create") gösteriliyor.
- **Adet ve simge düzeltildi**: sohbet mesajından gelen eşyalarda adet ("x5") hiç okunamıyordu ve
  1.12'de `GetItemInfo` tam link ya da isim kabul etmediği için simge çantada aranana kadar
  boş kalıyordu. Artık eşya numarasıyla soruluyor.
- **Görünmez loot penceresi**: otomatik loot sırasında alınamayan bir şey kalırsa (çanta doldu, BoP onayı,
  eşsiz eşya) loot penceresi görünmez ama açık kalıyordu. Artık 1 saniye sonra hâlâ alınmamış bir şey
  varsa pencere görünür hale geliyor.
- Global `_` değişkeni sızıntısı giderildi.
- Bildirimler beklerken her karede yeniden konumlandırılmıyor (gereksiz iş kaldırıldı).

## 11 Aralık 2026 incelemesi
- **Boş yer sayımı:** Ok kılıfı, mermi kesesi ve ruh/bitki/büyü çantalarındaki boş yuvalar da "boş yer"
  sayılıyordu. Avcının normal çantaları doluyken bile otomatik loot deneniyor, alınamayan eşyalar için
  bildirim çıkıyor, "Inventory is Full!" görünmüyor ve loot penceresi ancak 1 sn sonra açılıyordu.
  Artık yalnızca sırt çantası ve sıradan çantalar ("Bag") sayılıyor. Çanta bilgisi okunamazsa eskisi
  gibi sayılır.
- `SimpleLoot.toc`: sürüm 1.0.1.

## 12 Aralık 2026 (1.0.2)
- Alt+Z ile arayüz gizliyken gelen ganimet, ekrandaki bildirimleri "boşta" sanıp onların üstüne yazıyordu
  (bildirim kayboluyor, sıra karışıyordu). Artık bir bildirimin boşta olup olmadığına kendi gösterim
  durumuyla bakılıyor.
