local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_REGEN_ENABLED") -- Sadece savaştan çıkınca tetiklenir
frame:RegisterEvent("PLAYER_REGEN_DISABLED") -- Bekleme sırasında yeni savaş başlarsa iptal
frame:RegisterEvent("PLAYER_ENTER_COMBAT") -- Yakın dövüş otomatik saldırısı başladı: silah çekildi
frame:RegisterEvent("START_AUTOREPEAT_SPELL") -- Auto Shot / asa (wand): uzak silah çekildi

local waitTime = 0
-- Bu savaşta silah gerçekten çekildi mi? 1.12'de silahın çekili olup olmadığını soran bir API yok.
-- Sadece büyü yapan (otomatik saldırı açmayan) karakterde silah kında kalır; o zaman ToggleSheath
-- silahı kından ÇIKARIRDI. Artık sadece otomatik saldırı/atış olduysa kına sokulur.
local weaponDrawn = false

local function PerformSheath()
    frame:SetScript("OnUpdate", nil) -- İşlem bitince OnUpdate'i durdur
    -- Bu arada yeni bir savaşa girildiyse dokunma (bir sonraki savaş sonunda tekrar denenir)
    if UnitAffectingCombat("player") then return end
    weaponDrawn = false
    -- Ölü/hayaletken silah durumu sıfırlanır, dokunma
    if UnitIsDeadOrGhost("player") then return end
    -- Savaştan yeni çıktığımız için silah büyük ihtimalle çekilidir; ToggleSheath takar.
    ToggleSheath()
end

frame:SetScript("OnEvent", function()
    if event == "PLAYER_ENTER_COMBAT" or event == "START_AUTOREPEAT_SPELL" then
        weaponDrawn = true
        return
    end

    if event == "PLAYER_REGEN_DISABLED" then
        -- Yarım saniyelik bekleme sürerken yeniden savaşa girildi: kına sokma
        frame:SetScript("OnUpdate", nil)
        return
    end

    -- PLAYER_REGEN_ENABLED
    if not weaponDrawn then return end

    -- Animasyonların oturması için yarım saniye bekle
    waitTime = 0.5
    
    if not frame:GetScript("OnUpdate") then
        frame:SetScript("OnUpdate", function()
            -- 1.12'de OnUpdate argüman almaz; geçen süre arg1'dedir.
            local delta = arg1 or 0
            waitTime = waitTime - delta
            if waitTime <= 0 then
                PerformSheath()
            end
        end)
    end
end)
