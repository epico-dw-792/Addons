--[[
	ElegantSubZones - 1.12.1 (Font Destroyer)
	- Motorun Hide/Alpha müdahalelerini ezmesini engellemek için, yazının FontString'i tamamen hacklendi.
	- 'SetText' ve 'Show' fonksiyonları kalıcı olarak boşaltıldı.
--]]

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("ZONE_CHANGED")
frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")

local lastZone = ""

-- Bizim Şık Arayüzümüz
local SubZoneFrame = CreateFrame("Frame", "ElegantSubZoneFrame", UIParent)
SubZoneFrame:SetWidth(800)
SubZoneFrame:SetHeight(50)
SubZoneFrame:SetPoint("TOP", UIParent, "TOP", 0, -150)
SubZoneFrame:SetAlpha(0)
SubZoneFrame:Hide()

SubZoneFrame.text = SubZoneFrame:CreateFontString(nil, "OVERLAY")
SubZoneFrame.text:SetFont("Fonts\\MORPHEUS.TTF", 32)
SubZoneFrame.text:SetPoint("CENTER", SubZoneFrame, "CENTER", 0, 0)
SubZoneFrame.text:SetTextColor(1, 0.82, 0, 1) -- Altın sarısı
SubZoneFrame.text:SetJustifyH("CENTER")
SubZoneFrame.text:SetShadowColor(0, 0, 0, 1)
SubZoneFrame.text:SetShadowOffset(2, -2)

-- Animasyon Değişkenleri
local state = "hidden"
local alpha = 0
local holdTimer = 0

local function ShowSubZone(zoneName)
    SubZoneFrame.text:SetText(zoneName)
    SubZoneFrame:Show()
    
    state = "fadein"
    alpha = 0
    SubZoneFrame:SetAlpha(alpha)
    
    SubZoneFrame:SetScript("OnUpdate", function()
        local elapsed = arg1 or 0
        
        if state == "fadein" then
            alpha = alpha + (elapsed * 1.5)
            if alpha >= 1 then
                alpha = 1
                state = "hold"
                holdTimer = 0
            end
        elseif state == "hold" then
            holdTimer = holdTimer + elapsed
            if holdTimer >= 3 then
                state = "fadeout"
            end
        elseif state == "fadeout" then
            alpha = alpha - (elapsed * 1)
            if alpha <= 0 then
                alpha = 0
                state = "hidden"
                this:Hide()
                this:SetScript("OnUpdate", nil)
            end
        end
        
        this:SetAlpha(alpha)
    end)
end

-- ============================================================
-- YEŞİL YAZIYI KÖKÜNDEN YOK ETME FONKSİYONU (FONT HACK)
-- ============================================================
local function DestroyGreenText()
    -- 1. Çerçeveyi engelle
    if ZoneTextFrame then
        ZoneTextFrame:Hide()
        ZoneTextFrame:SetAlpha(0)
        ZoneTextFrame.Show = function() end
        ZoneTextFrame.SetAlpha = function(self) self:Hide() end
    end

    -- 2. Yazıyı yazdıran FontString'leri hackle
    if ZoneTextString then
        ZoneTextString:SetText("")
        -- Oyun yazı yazmaya çalıştığında fonksiyonu tamamen boşalt
        ZoneTextString.SetText = function() end 
    end

    if SubZoneTextString then
        SubZoneTextString:SetText("")
        -- Oyun yazı yazmaya çalıştığında fonksiyonu tamamen boşalt
        SubZoneTextString.SetText = function() end
    end
end

frame:SetScript("OnEvent", function()
    if event == "PLAYER_LOGIN" then
        DestroyGreenText()
        
        -- Oyun inat edip tekrar yazmaya çalışırsa diye sürekli kontrol eden bir bekçi
        local guard = CreateFrame("Frame")
        guard:SetScript("OnUpdate", function()
            if ZoneTextString then ZoneTextString:SetText("") end
            if SubZoneTextString then SubZoneTextString:SetText("") end
        end)
        
    elseif event == "ZONE_CHANGED" or event == "ZONE_CHANGED_NEW_AREA" then
        DestroyGreenText() -- Bölge değiştiğinde tekrar yok et
        
        local subzone = GetSubZoneText()
        local zone = GetZoneText()
        
        local displayName = zone
        if subzone and subzone ~= "" then
            displayName = subzone
        end
        
        if displayName and displayName ~= "" and displayName ~= lastZone then
            lastZone = displayName
            ShowSubZone(displayName)
        end
    end
end)