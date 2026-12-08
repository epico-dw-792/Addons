# HideErrorFrame

Ekranın üst ortasındaki kırmızı/sarı hata ve bilgi yazılarını ("Not enough rage", "Out of range",
"Spell is not ready yet" ...) tamamen gizler.

## Ne yapar?

- Oyun açılırken (`VARIABLES_LOADED`) Blizzard'ın `UIErrorsFrame` çerçevesini gizler.
- Ayar ya da slash komutu yoktur.
- Dikkat: aynı çerçeve görev ilerlemesi ("Wolf Pelt: 3/10"), keşif ve bazı eklenti mesajlarını
  (pfQuest, BMRecLevel, GFW_FeedOMatic) da gösterir; onlar da gizlenir. Görev ilerlemesi görev
  günlüğünde ve pfQuest izleyicisinde görünmeye devam eder.
- Geçici olarak geri açmak için: `/script UIErrorsFrame:Show()`

## Diğer eklentilerle birlikte

- **ShaguTweaks "Hide Errors"** modülü farklı bir şeydir: Lua (eklenti) hata pencerelerini gizler,
  bu eklenti ise oyun içi hata yazılarını. İkisi birbirini etkilemez.
- **ShaguTweaks-mods "Smaller Error Frame"** (varsayılan kapalı) bu çerçeveyi küçültür; çerçeve zaten
  gizli olduğu için açmanın bir anlamı yok.
- **ShaguTweaks-mods "Loot Monitor"** penceresini bu çerçevenin altına bağlar; gizli çerçeveye bağlamak
  sorun değildir, konum aynı kalır.

## Bu kurulumda yapılan değişiklikler

- Eski kod, `/script UIErrorsFrame:Hide()` yazısını `DEFAULT_CHAT_FRAME.editBox` kutusuna yazıp sohbet
  üzerinden gönderiyordu. `editBox` alanı sonraki istemci sürümlerine aittir (1.12'de tek bir
  `ChatFrameEditBox` vardır); bu yüzden 1.12'de büyük olasılıkla Lua hatası verip hiçbir şey
  gizlemiyordu. Ayrıca `function(self, event, ...)` biçimi 1.12'ye uymuyordu.
  Artık çerçeve doğrudan `UIErrorsFrame:Hide()` ile gizleniyor. Görünür davranış amaçlandığı gibi.
