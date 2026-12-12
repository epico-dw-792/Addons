# Ortala 1.0

Açılır pencereler ekranın ortasında açılır, ölçekleri ne olursa olsun. Pencere kendi ortasından ekranın
ortasına bağlanır; Ctrl + fare tekerleğiyle, bir ayarla ya da arayüz ölçeğiyle büyüyüp küçülse de ortada kalır.

## Nasıl çalışır
- Diğer eklentilere dokunmaz. Listedeki pencereleri izler; biri açıldığı anda ortalar, sonraki iki karede
  bir kez daha ortalar (bazı eklentiler pencereyi açtıktan hemen sonra kayıtlı yerine koyuyor).
- Açıkken pencereyi sürükleyebilirsin; bir sonraki açılışta yine ortadadır. Eklentilerin kaydettiği yerler
  silinmez: `/ortala off` dersen her şey eskisi gibi olur.
- Sonradan yaratılan pencereler (ör. Comfy Atmosphere ilk açılışta yaratılıyor) bulunur bulunmaz izlenir.

## Liste
| Pencere | Ne |
|---|---|
| InnkeeperRumorsWindow | Görev günlüğü ve söylentiler |
| InnkeeperRumorBoard | Eski söylenti panosu (`/rumors board`) |
| AdventurersJournalFrame | Adventurer's Journal |
| ArtisansLedgerWindow | Meslekler (Artisan's Ledger) |
| ModernSpellBookFrame | Büyü kitabı |
| ModernTalentTreeFrame | Yetenekler (talentler) |
| ItemTextFrame | Kitaplar, mektuplar, levhalar |
| AtlasFrame, AtlasLootDefaultFrame | Atlas, AtlasLoot |
| pfQuestBrowser, pfQuestJournal | pfQuest veritabanı ve günlüğü |
| pfQuestConfig, AtlasOptionsFrame, AtlasLootOptionsFrame, ComfyAtmosphereWindow, AdvancedSettingsGUI (ShaguTweaks), WIIIUI_menu, MBFC (Minimap Button Frame), BMRecLevelOptions, xpsp3Frame (UnitXP SP3) | Ayar pencereleri |

ImmersiveDialogUI'nin diyalogları, izleyiciler (tracker), harita, mini harita, ipuçları ve oyunun kendi
karakter, çanta, satıcı, posta pencereleri listede yok.

## Komutlar
- `/ortala` liste ve durum
- `/ortala on` / `off` ortalama açık / kapalı (kapalıyken pencereler eklentilerinin koyduğu yerde açılır)
- `/ortala <pencere adı> on|off` tek bir pencere, ör. `/ortala AtlasFrame off`
- `/ortala add` farenin altındaki pencereyi listeye ekler
- `/center` aynı komut

## Bilmen gerekenler
- İki pencereyi aynı anda açarsan ikisi de ortada, üst üste açılır. Birini kenara sürükleyebilirsin.
- Genel adlar: `Ortala_DB`, `OrtalaFrame`, `/ortala`, `/center`.

## Sürümler
- 1.1 (12 Aralık 2026): Konuşma (ImmersiveDialogUI), uçuş (Cinematic Travel) ve Alt+Z arayüzü gizleyip geri
  getirince açık pencere yeni açılmış sanılıp ortaya çekiliyordu; kenara sürüklediğin pencere her konuşmadan
  sonra ortaya zıplıyordu. Artık Alt+Z hiçbir şeyi değiştirmiyor, sahnenin gizleyip geri verdiği pencere olduğu
  yerde kalıyor. Konuşma sırasında açtığın bir pencere yine ortada açılıyor.
- 1.0: İlk sürüm.
