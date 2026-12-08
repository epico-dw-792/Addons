# VoiceOver Data – Vanilla (AI_VoiceOverData_Vanilla)

**AI_VoiceOver** için ses/veri paketidir (sürüm 0.1, 1.12 dönemi paketi). Klasik (Vanilla) görev ve
gossip seslendirmelerinin eşleme tablolarını ve `generated\sounds\...` altındaki ses dosyalarını içerir.
Tek başına bir şey yapmaz; kendi komutu ya da ayarı yoktur.

## Nasıl çalışır
- `LoadOnDemand` paketidir. AI_VoiceOver açılışta `X-VoiceOver-DataModule-*` satırlarından onu tanır ve
  kendisi yükler; paket `VoiceOver.DataModules:Register` ile kaydolur.
- `.toc` içindeki `## Interface: 100000` bilerek yüksek tutulmuştur: VoiceOver yüklerken "eski
  eklentileri yükle" ayarını geçici olarak açıp kapatır. Eklenti listesinde "out of date" görünmesi
  normaldir; paketi ayrıca etkinleştirmeye gerek yoktur.
- `OptionalDeps: AI_VoiceOver_112, AI_VoiceOver` – `AI_VoiceOver_112` 1.12 sürümünün eski adıdır,
  bulunmaması sorun değildir (VoiceOver eski klasör varsa onu kapatıp uyarı gösterir).
- VoiceOver yüklü değilse tüm dosyalar ilk satırdaki kontrol sayesinde hiçbir şey yapmadan çıkar.
- Aynı içerikte daha yüksek öncelikli paket (VanillaExtra, öncelik 101) varsa önce o kullanılır.

## Diğer eklentilerle ilişki
Yalnızca AI_VoiceOver ile konuşur; global olarak sadece `AI_VoiceOverData_Vanilla` tablosunu tanımlar.

## Bu kurulumda yapılan değişiklikler
Değişiklik yok (veri ve ses yolları olduğu gibi bırakıldı).
