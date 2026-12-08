local Laugh = CreateFrame("Frame")
Laugh:RegisterEvent("CHAT_MSG_SPELL_SELF_DAMAGE")
Laugh:RegisterEvent("CHAT_MSG_COMBAT_SELF_HITS")
Laugh:RegisterEvent("PLAYER_ENTERING_WORLD")

-- Ses dosyalarının listesi
local soundFiles = {
  "Interface\\AddOns\\Laugh\\bam1.ogg",
  "Interface\\AddOns\\Laugh\\bam2.ogg",
  "Interface\\AddOns\\Laugh\\bam3.ogg",
  "Interface\\AddOns\\Laugh\\bam4.ogg",
  "Interface\\AddOns\\Laugh\\bam5.ogg"
}

-- FIX: Değişkenleri en başta tanımla (nil hatasını önler)
local isGerman = GetLocale() == "deDE"
local spellPattern = isGerman and "(.+) trifft (.+) kritisch" or "Your (.+) crits (.+)"
local weaponPattern = isGerman and "Ihr trefft (.+) kritisch" or "You crit (.+)"

-- FIX: Seslerin üst üste binmesini engellemek için değişken
local lastPlayTime = 0
local soundCooldown = 1.0 -- 1 saniye boyunca yeni kritik gelirse ses çalma

Laugh:SetScript("OnEvent", function ()
  -- Arayüz yüklendiğinde lokalizasyonu ayarla (Opsiyonel ama güvenli)
  if event == "PLAYER_ENTERING_WORLD" then
    isGerman = GetLocale() == "deDE"
    spellPattern = isGerman and "(.+) trifft (.+) kritisch" or "Your (.+) crits (.+)"
    weaponPattern = isGerman and "Ihr trefft (.+) kritisch" or "You crit (.+)"
    return
  end

  -- Gelen mesajı kontrol et
  if arg1 and (string.find(arg1, spellPattern) or string.find(arg1, weaponPattern)) then
    -- FIX: Eğer son sesten bu yana yeterince zaman geçmediyse sesi çalma (AoE Spam koruması)
    local currentTime = GetTime()
    if currentTime - lastPlayTime < soundCooldown then
        return
    end
    
    lastPlayTime = currentTime
    
    -- Listeden rastgele bir indeks seç ve o sesi çal
    local randomIndex = math.random(1, table.getn(soundFiles))
    PlaySoundFile(soundFiles[randomIndex])
  end
end)