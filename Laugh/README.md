# Laugh

Kritik vuruş yaptığınızda kısa bir ses (gülme / "bam") çalar.

## Ne yapar?

- Kendi kritik vuruşlarınızı savaş kaydından yakalar:
  yakın dövüş "You crit ..." ve büyü / yetenek "Your ... crits ..." (Almanca istemci için de kalıp var).
- Eklenti klasöründeki `bam1.ogg` ... `bam5.ogg` dosyalarından rastgele birini çalar.
- Alan hasarında ses yağmuru olmasın diye bir ses çaldıktan sonra 1 saniye yeni ses çalmaz.
- Ayar ya da slash komutu yoktur.

## Gerekli dosyalar

Ses dosyaları (`bam1.ogg` – `bam5.ogg`) `Interface\AddOns\Laugh\` klasöründe olmalıdır.
Git deposunda yoklar, çünkü deponun `.gitignore` dosyası bütün `*.ogg`, `*.mp3` ve `*.wav` dosyalarını
dışarıda bırakıyor (AI_VoiceOver'ın sesleri de bu yüzden depoda yok). Yani depodaki kopyada olmamaları,
oyundaki klasörde de olmadıkları anlamına gelmez. Oyundaki `Laugh` klasöründe olduklarından emin olun;
yoksa eklenti hata vermez, sadece kritik vuruşta ses çıkmaz.

## Diğer eklentilerle birlikte

- Sadece savaş kaydını okur ve `PlaySoundFile` kullanır; hiçbir çerçeveye dokunmaz.
- **AI_VoiceOver** NPC seslendirmesi de ses dosyası çalar; ikisi üst üste gelebilir ama birbirini kesmez.

## Bu kurulumda yapılan değişiklikler

Değişiklik yok (kod incelendi; 1.12 ile uyumlu ve hafif).

## 11 Aralık 2026 incelemesi

- Ses dosyalarının neden depoda olmadığı yukarıya yazıldı (`.gitignore` `*.ogg` dosyalarını dışarıda bırakıyor).
  Kod incelendi, değişmedi: sesler yoksa `PlaySoundFile` sessizce bir şey çalmaz, hata vermez. Yerine
  uydurma ses dosyası eklenmedi.
