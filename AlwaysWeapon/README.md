# AlwaysWeapon

Savaş bittikten sonra karakterin silahını kendiliğinden kınına / sırtına geri koyar.

## Ne yapar?

- Savaştan çıkınca (`PLAYER_REGEN_ENABLED`) yarım saniye bekler ve oyunun "silahı çek / kınına koy"
  komutunu (`ToggleSheath`, varsayılan tuş **Z**) bir kez çalıştırır. Silah çekili olduğu için
  karakter silahını yerine koyar.
- Ayar, slash komutu ya da kayıtlı veri yoktur. Hafiftir: sadece savaş sonundaki yarım saniye
  boyunca küçük bir zamanlayıcı çalışır.

## Diğer eklentilerle birlikte

Başka hiçbir eklenti silah durumuna dokunmaz; çakışma yok. WIIIUI'nin silah simgeleri sadece
gösterimdir.

## Bu kurulumda yapılan değişiklikler

- **Sadece silah gerçekten çekildiyse** çalışır: 1.12'de silahın çekili olup olmadığını soran bir
  fonksiyon yok ve `ToggleSheath` durumu tersine çevirir. Eskiden sadece büyü yapan (otomatik saldırı
  açmayan) bir karakterde silah zaten kındayken, savaş sonunda silah **çekiliyordu**. Artık yalnızca
  savaşta otomatik yakın dövüş saldırısı ya da otomatik atış / asa (Auto Shot, wand) kullanıldıysa
  silah kına sokulur.
- **Art arda savaşlar**: yarım saniyelik bekleme sırasında yeni bir savaş başlarsa işlem iptal edilir
  (eskiden yeni savaşın başında silah kınına giriyordu). O savaş bitince tekrar denenir.
- Ölüyken / hayaletken bir şey yapılmaz.
- 1.12'ye uymayan `function(self, elapsed)` biçimi kaldırıldı (1.12'de geçen süre `arg1`'dedir).

Not: Savaş sırasında Z ile silahı elle kınına koyduysanız savaş sonunda silah tekrar çekilebilir;
oyun bu durumu eklentiye bildirmez.
