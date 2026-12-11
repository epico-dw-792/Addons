# Fizzwidget Hunter's Helper – Bu kurulumda yapılan değişiklikler

Orijinal açıklama `README.md` ve `readme.txt` dosyalarındadır. Ayarlar (`FHH_Config`, `FHH_AbilityInfo`,
`FHH_NewInfo`) aynı biçimde kalır.

## Hata düzeltmeleri (HuntersHelper.lua)
- Yeni bir evcil hayvan yeteneği öğrenilince ("You have learned a new spell: Bite (Rank 3)") öğrenilen
  yetenek listesi siliniyor ve okunamayan "Ad Rütbe" metinleriyle dolduruluyordu. Artık Beast Training
  taramasıyla aynı yapı (`[yetenek] = {rütbeler}`) kullanılıyor; eski biçimde kalmış metin girdileri temizleniyor.
- Beast Training taraması rütbeyi tek haneyle okuyordu ("Rank 10" → 1). Düzeltildi.
- `/hh findall <yetenek> <rütbe>` hiç çalışmıyordu (tanımsız genel `cmd` okunuyordu); artık tüm bölgeleri listeler.
- Beast Lore satırı çözülemediğinde hata mesajı tanımsız `critter` değişkeni yüzünden kendisi hata veriyordu.
- `PLAYER_ENTERING_WORLD` her yükleme ekranında yeniden işleniyordu; artık yalnızca ilkinde.

## Vanilla Plus evcil hayvan aileleri (11200.3)
Vanilla Plus'ta her ailenin kendine özgü bir yeteneği ve güçlü/zayıf yanları var. Bilgiler oyunun kendi verisinden
(Vanilla Plus'ın `patch-3.MPQ` dosyası: Spell.dbc ve SkillLineAbility.dbc) alındı: `HuntersHelper_Families.lua`.
Topluluk wikisindeki tablo her güçlü/zayıf yanda bir eksik yazıyor (örneğin Bear için oyunda +25% can, wikide +24%);
Bash ile Devour'un bekleme süreleri de oyunda daha kısa (45 sn ve 2 dk).

Her canavarın ipucuna bir şey eklenmez; bilgiler sadece istenince görünür:
- `/hh pet`: hedeflediğin canavarın (ya da kendi hayvanının) ailesi, aile yeteneği (etkisi, bekleme süresi, Focus,
  rütbelerin geldiği seviyeler), ailenin güçlü/zayıf yanları ve Hunter's Helper'ın bildiği öğretilebilir yetenekler
  (yeşil: sende yok, gri: biliyorsun). Hiçbir şey hedeflenmemişse tüm aileler ve yetenekleri listelenir.
- `/hh pet <aile>`: tek bir aile, örneğin `/hh pet bear`. Wikideki adlar da olur (crocodile, scorpion, tailstrider).
- Pencere, tıklanan bağlantıların açıldığı pencere (pfQuest ve ShaguTweaks'in görev bağlantıları da orada açılır):
  taşınabilir, kapatma düğmesi var. Aynı komut tekrar çalışınca kapanır; bir makroya koyup tuşa atanabilir.
- Beast Lore (24. seviye): ipucunun altına iki kısa satır eklenir (aile yeteneği ve bekleme süresi, güçlü/zayıf yanlar).
  "Cannot be Tamed" yazan canavarlarda eklenmez.
- Öğretilebilir yetenek satırını oluşturan kod `FHH_AbilitiesText` adlı fonksiyona alındı (ipucu ve `/hh pet` ortak
  kullanır); ipucunun davranışı aynı.

## Diğer eklentilerle uyum
- Canavar ipucuna satır eklendikten sonra `GameTooltip` boyutu elle (+14 piksel yükseklik/genişlik)
  ayarlanıyordu. Artık görünürse `GameTooltip:Show()` ile ipucu kendini ölçüyor (ShaguTweaks ve diğer
  ipucu yazı tipleri/görünümleriyle doğru boyut).
- Ortak kütüphane GFWTable, GFW_FeedOMatic'teki v6 ile aynı yapıldı (önceden v5; FeedOMatic önce yüklendiği
  için zaten v6 kullanılıyordu, şimdi iki kopya da aynı).

## Genel değişkenler
- Kaldırılan (sızıntı): `realClass`, `_`, `spellID` (AtlasLoot da `spellID` kullanıyor), `numSteps` (GFWZones).
- Eklenen (11200.3): `FHH_FAMILY_INFO`, `FHH_FAMILY_ALIASES`, `FHH_FAMILY_SKILL_LABEL`, `FHH_FAMILY_LABEL`,
  `FHH_DIET_PATTERN`, `FHH_FamilyKey`, `FHH_FamilyNames`, `FHH_AddFamilyLines`, `FHH_ShowPetInfo`, `FHH_AbilitiesText`.
  SavedVariables değişmedi.

## Değişmeyenler
- Varsayılan olarak canavar ipuçlarında yetenek bilgisi tüm sınıflarda gösterilir (orijinal davranış).
  Yalnızca avcıda göstermek için: `/hh onlyhunter`; tamamen kapatmak için: `/hh off`.
- Veri tabloları (canavarlar, bölgeler) orijinal 1.12 verisidir; Vanilla Plus'a özel canavarlar tablolarda yoksa
  ehlileştirildiklerinde eklenti bunları `FHH_NewInfo` içine kendisi kaydeder.

## 11 Aralık 2026 incelemesi
- **`/hh find` bilinmeyen bir bölgede (HuntersHelper.lua):** Bölge tablolarında olmayan bir yerdeyken (örneğin tablolarda olmayan bir zindan ya da Vanilla Plus'ın
  yeni bir bölgesi) arama, ırkının başlangıç bölgesinden başlamalıydı. Gece elfi için ırk adı "Night Elf" diye
  karşılaştırılıyordu; oyun ise "NightElf" veriyor. Bu yüzden gece elfi aramaları Teldrassil yerine Ironforge'un yanından
  (Dun Morogh'tan) başlıyordu. Artık iki yazım da tanınıyor; arama Teldrassil'in yanından (Darkshore'dan) başlıyor.
- Başka bir davranış değişmedi; sürüm numarası (üçüncü taraf) aynı.
