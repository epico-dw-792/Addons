local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_REGEN_ENABLED") -- Sadece savaştan çıkınca tetiklenir

local waitTime = 0

local function PerformSheath()
    -- Savaştan yeni çıktığımız için silah büyük ihtimalle çekilidir; ToggleSheath takar.
    ToggleSheath()
    frame:SetScript("OnUpdate", nil) -- İşlem bitince OnUpdate'i durdur
end

frame:SetScript("OnEvent", function()
    -- Animasyonların oturması için yarım saniye bekle
    waitTime = 0.5
    
    if not frame:GetScript("OnUpdate") then
        frame:SetScript("OnUpdate", function(self, elapsed)
            -- 1.12'de elapsed bazen arg1 olarak gelir, bazen gelmez.
            local delta = elapsed or arg1 or 0
            waitTime = waitTime - delta
            if waitTime <= 0 then
                PerformSheath()
            end
        end)
    end
end)