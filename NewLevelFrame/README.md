# NewLevelFrame

Seviye atladığınızda ekranın üst ortasında süslü bir pencere içinde "You've Reached / Level N"
yazısı gösterir (dil istemcinin diline göre: İngilizce, Rusça, Almanca, Fransızca, İspanyolca,
Korece, Çince). 2 saniyede belirir, 5 saniye kalır, 2 saniyede kaybolur.

## Kullanım

- Kendiliğinden çalışır (`PLAYER_LEVEL_UP`).
- `/lvltest`: pencereyi şu anki seviyenizle dener.

## Diğer eklentilerle uyum

- Pencere en alttaki BACKGROUND katmanındadır; diğer pencerelerin altında kalır, fareyi engellemez.
- ElegantSubZones'un bölge yazısı da ekranın üstündedir; seviye atlama ve bölge değişimi aynı anda
  olursa kısa bir süre üst üste gelebilir.
- Eklenti global `print` fonksiyonunu tanımlar (mesajı sohbet penceresine yazar). Bu kurulumda
  başka eklentiler de `print` kullandığı için olduğu gibi bırakıldı.

## Bu kurulumda yapılan değişiklikler
- 1.3 (11 Aralık 2026): Cinematic Travel'ın ya da ImmersiveDialogUI'nin siyah bantları ekrandayken
  (en sık: diyalogda görev teslim edip seviye atlamak) pencere bantların üstünde (DIALOG) çizilir;
  önceden "You've Reached" başlığı bandın arkasında kalıyordu. Bant yokken eskisi gibi BACKGROUND.

- `NewLevelFrame.toc` ve `main.lua` dosyalarının başındaki UTF-8 BOM kaldırıldı. BOM yüzünden
  istemci ilk satırı (`## Interface: 11200`) okuyamıyor, onu yüklenecek bir dosya adı sanıyordu
  (`.toc` "çözülemeyen dosya" sorunu buydu); eklenti "güncel değil" sayılabiliyordu ve `main.lua`
  Lua tarafından hatalı bulunabiliyordu. Listelenen iki dosya (`localization.lua`, `main.lua`) mevcut.
- Seviye sayısı `%d` biçimine sayı olarak veriliyor (`tonumber`).
- Pencere kaybolduktan sonra gizleniyor (önceden saydam halde açık kalıyordu).

Not (bakımcı için): bu klasördeki `.gitignore` `*.md` dosyalarını yok sayar; bu README'yi git'e
eklemek için `git add -f NewLevelFrame/README.md` gerekir.
