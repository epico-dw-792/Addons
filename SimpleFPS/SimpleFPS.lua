--[[
	SimpleFPS - 1.12.1
	Ekranın sağ alt köşesinde küçük bir FPS göstergesi.
	Font: ZoneIntro ile aynı (MORPHEUS.TTF)
	Arka plan yok.
--]]

local UPDATE_INTERVAL = 0.5 -- saniyede 2 kez güncelle

-- ============================================================
-- FRAME
-- ============================================================
local FPSFrame = CreateFrame("Frame", "SimpleFPSFrame", UIParent)
FPSFrame:SetWidth(80)
FPSFrame:SetHeight(16)
FPSFrame:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -10, 8)

-- FPS Yazısı
FPSFrame.text = FPSFrame:CreateFontString(nil, "OVERLAY")
FPSFrame.text:SetFont("Fonts\\MORPHEUS.TTF", 12)
FPSFrame.text:SetPoint("BOTTOMRIGHT", FPSFrame, "BOTTOMRIGHT", 0, 0)
FPSFrame.text:SetTextColor(1, 0.82, 0, 1)  -- ZoneIntro başlık rengiyle aynı altın tonu
FPSFrame.text:SetJustifyH("RIGHT")
FPSFrame.text:SetText("FPS: 0")

-- ============================================================
-- GÜNCELLEME
-- ============================================================
local elapsed = 0
local lastFPS

FPSFrame:SetScript("OnUpdate", function()
    elapsed = elapsed + arg1
    if elapsed >= UPDATE_INTERVAL then
        local fps = math.floor((GetFramerate() or 0) + 0.5)
        -- değer değişmediyse yazıyı yeniden kurma
        if fps ~= lastFPS then
            lastFPS = fps
            FPSFrame.text:SetText(string.format("FPS: %d", fps))
        end
        elapsed = 0
    end
end)

-- ============================================================
-- KAYITLI AYAR (gizle/göster durumu /reload ve girişten sonra korunur)
-- ============================================================
local function GetDB()
    if type(SimpleFPSDB) ~= "table" then SimpleFPSDB = {} end
    return SimpleFPSDB
end

FPSFrame:RegisterEvent("VARIABLES_LOADED")
FPSFrame:SetScript("OnEvent", function()
    if GetDB().hidden then
        FPSFrame:Hide()
    end
end)

-- ============================================================
-- SLASH COMMANDS
-- ============================================================
SLASH_SIMPLEFPS1 = "/sfps"
SLASH_SIMPLEFPS2 = "/simplefps"
SlashCmdList["SIMPLEFPS"] = function(msg)
    msg = string.lower(msg or "")
    if msg == "hide" then
        FPSFrame:Hide()
        GetDB().hidden = true
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[SimpleFPS]|r Gizlendi.")
    elseif msg == "show" then
        FPSFrame:Show()
        GetDB().hidden = nil
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[SimpleFPS]|r Gösteriliyor.")
    else
        if FPSFrame:IsShown() then
            FPSFrame:Hide()
            GetDB().hidden = true
            DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[SimpleFPS]|r Gizlendi.")
        else
            FPSFrame:Show()
            GetDB().hidden = nil
            DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[SimpleFPS]|r Gösteriliyor.")
        end
    end
end