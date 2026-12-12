# Interact (etkileşim tuşu)

Dragonflight'taki etkileşim tuşunun 1.12'ye taşınmış hali. Tek tuşla önündekiyle etkileşirsin: NPC ile
konuşmak, cesedi yağmalamak, yüzmek (skinning), ot toplamak, maden kazmak, sandık, kapı, posta kutusu,
oltadaki balık.

- Kaynak: [aloofbit/InteractNew](https://github.com/aloofbit/InteractNew) v0.1.1-alpha
  (luskanek'in Interact'inin çatalı, MIT lisansı). `Interact.dll` yazarın derlediği dosyanın aynısı.
- Neyi seçer: 5 yard içinde, önündeki 145 derecelik konide en yakın canlı NPC, yağmalanabilir ya da
  yüzülebilir ceset ya da nesne. Arkandaki ve yanındaki seçilmez. Kendi olta şamandıran 30 yarda kadar
  her şeyden önce gelir.
- Oyuncuları ve oyuncuların petlerini (seninki dahil) seçmez.

## Kurulum
1. Oyunu kapat.
2. `Interact.dll` dosyasını oyunun ana klasörüne (WoW.exe'nin yanına) koy.
3. Aynı klasördeki `dlls.txt` dosyasını aç, en alta yeni bir satıra `Interact.dll` yaz, kaydet.
4. `Interface\AddOns\Interact` klasörünü `AddOns` içine koy.
5. Oyunu her zamanki gibi başlat. Eklenti listesinde "Interact" görünmeli.
   UnitXP_SP3 kurulu olmalı: DLL kendi fonksiyonunu UnitXP'nin hemen arkasına ekliyor.

## "ç" tuşunu atamak
- Sohbete `/interact key` yaz ve **ç**'ye bas. Oyun tuşun adını yazar ve onu Interact'e atar.
  `/interact key loot` aynı şeyi "Interact (auto-loot)" için yapar. Esc vazgeçer.
- İstersen Esc → Key Bindings → en altta "Interact" satırından da atayabilirsin.
- Oyun tuşu tanımıyorsa ("UNKNOWN" der) o tuş oyunda atanamaz: başka bir tuş seç ya da tuşu
  oyun dışında başka bir tuşa çevir.

## Bilmen gerekenler
- Önünde 5 yard içinde bir düşman varsa tuş ona saldırır (sağ tık gibi). Tavşan gibi
  küçük hayvanlar da canlı NPC sayılır.
- Nesneler arasında ayrım yapmaz: yanında bir kamp ateşi, mangal ya da tabela gibi süs nesnesi varsa
  ve NPC'den daha yakınsa onu seçer, hiçbir şey olmaz. O zaman NPC'ye biraz dön.
- ImmersiveDialogUI'nin diyaloğu açıkken klavye diyaloğun olduğu için tuş çalışmaz.
- `/interact` ve `/interact loot` makroda da çalışır.

## Bu kurulumda yapılan değişiklik (12 Aralık 2026)
- `Interact.lua`: `/interact key` ve `/interact key loot` eklendi. Bir sonraki tuşu adı ne olursa
  olsun bağlar ve Key Bindings penceresinin yaptığı gibi kaydeder (karakter ya da hesap ayarı,
  hangisi seçiliyse). Eski bir işlevin yerine geçtiyse onu da söyler.
- DLL'e dokunulmadı.
