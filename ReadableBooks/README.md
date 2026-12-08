# ReadableBooks

Oyundaki kitapların, yerden okunan notların, plaketlerin (`ItemTextFrame`) ve posta kutusundaki
mektupların yazı tipini daha okunaklı hale getirir. Oyunun varsayılanı süslü Morpheus yazı
tipidir; bu eklenti `ItemTextFontNormal` ve `MailTextFontNormal` yazı tiplerini 15 punto, gölgesiz
`Fonts\FRIZQT__.TTF` (oyunun normal arayüz yazı tipi) yapar. Yazının rengi değişmez: parşömen,
taş, mermer gibi malzemelerin kendi renkleri kullanılmaya devam eder.

## Kullanım

Ayarı veya komutu yoktur; eklenti açıkken kendiliğinden uygulanır. Yazı tipini ya da boyutu
değiştirmek isterseniz `core.lua`'nın ilk iki satırındaki `fontPath` ve `fontSize` değerlerini
düzenleyin.

## Diğer eklentilerle uyum

- Bu kurulumda başka hiçbir eklenti bu iki yazı tipine dokunmaz.
- **ShaguTweaks** "Darkened UI" açıksa kitap penceresinin arkasına okunaklı bir zemin koyar; yazı
  tipi değişikliğiyle çakışmaz.
- **Cinematic Travel:** kamp ateşi modundayken açtığınız kitap görünür kalır. Mod başlarken açık
  olan kitap kapanır (oyun okuma etkileşimini kapattığı için geri açılmaz).
- ImmersiveDialogUI görev ve konuşma metinlerini kendisi gösterir; bu eklenti onlara karışmaz.

## Bu kurulumda yapılan değişiklikler

Değişiklik yok (kod incelendi; hata bulunmadı).
