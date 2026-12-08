# VoiceOver Data – Vanilla Extra (AI_VoiceOverData_VanillaExtra)

**AI_VoiceOver** için ek ses/veri paketidir (sürüm 1.6). Vanilla paketinde olmayan ya da yenilenmiş
görev/gossip seslendirmelerini, eşyalardan ve nesnelerden (ör. ilan panoları) başlayan görevlerin
eşlemelerini içerir. Tek başına bir şey yapmaz; kendi komutu ya da ayarı yoktur.

## Nasıl çalışır
- `LoadOnDemand` paketidir; AI_VoiceOver açılışta onu kendisi yükler ve `VoiceOver.DataModules:Register`
  ile kaydeder. Önceliği (101) Vanilla paketinden (100) yüksektir, yani aynı satır iki pakette varsa
  bu paketteki kullanılır.
- `## Interface: 30300,100000` bilerek böyledir; eklenti listesinde "out of date" görünmesi normaldir.
- VoiceOver yüklü değilse dosyalar ilk satırdaki kontrol sayesinde hiçbir şey yapmadan çıkar.
- `multi_speaker_*.lua` tabloları bu VoiceOver sürümünde kullanılmıyor (zararsız, yalnızca bellek).

## Diğer eklentilerle ilişki
Yalnızca AI_VoiceOver ile konuşur; global olarak sadece `AI_VoiceOverData_VanillaExtra` tablosunu
tanımlar.

## Bu kurulumda yapılan değişiklikler
Değişiklik yok (veri ve ses yolları olduğu gibi bırakıldı).
