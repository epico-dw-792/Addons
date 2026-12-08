--[[
	ZoneIntro - 1.12.1 (Fixed & Improved)
	- IsKeyDown hatası giderildi.
	- UIFrameFadeIn/Out çakışmaları giderildi, manuel fade eklendi.
	- Kod temizlendi ve optimize edildi.
--]]

if not ZoneIntroDB then ZoneIntroDB = {} end

-- ============================================================
-- ZONE DATABASE (English Lore)
-- ============================================================
local ZoneData = {
    ["Elwynn Forest"] = {
        title = "Elwynn Forest",
        text = "These peaceful forests leading to the heart of Stormwind are a starting point for new adventurers.\nHowever, the Defias Brotherhood whispers in the shadows."
    },
    ["Durotar"] = {
        title = "Durotar",
        text = "Red lands and scorching sun... The mighty walls of Orgrimmar rise in these barren lands.\nThe honor of the Horde is forged here."
    },
    ["Teldrassil"] = {
        title = "Teldrassil",
        text = "Beneath the massive shadow of the World Tree, the Elves live in harmony with nature.\nYet even in these sacred lands, a darkness awakens."
    },
    ["Dun Morogh"] = {
        title = "Dun Morogh",
        text = "The realm of snow and freezing winds. The massive gates of Ironforge are a testament to the resilience of the Dwarves."
    },
    ["Westfall"] = {
        title = "Westfall",
        text = "The once fertile breadbasket is now covered in dust clouds blowing in the wind.\nDespair and banditry rule these lands."
    }
}

-- ============================================================
-- UI CREATION
-- ============================================================
local ZoneIntroFrame = CreateFrame("Frame", "ZoneIntroFrame", UIParent)
ZoneIntroFrame:SetAllPoints(UIParent)
ZoneIntroFrame:SetFrameStrata("FULLSCREEN")
ZoneIntroFrame:Hide()

-- Black Bars
local TopBar = ZoneIntroFrame:CreateTexture(nil, "BACKGROUND")
TopBar:SetTexture("Interface\\Buttons\\WHITE8X8")
TopBar:SetVertexColor(0, 0, 0, 1)
TopBar:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 0, 0)
TopBar:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", 0, 0)
TopBar:SetHeight(GetScreenHeight() * 0.22)

local BottomBar = ZoneIntroFrame:CreateTexture(nil, "BACKGROUND")
BottomBar:SetTexture("Interface\\Buttons\\WHITE8X8")
BottomBar:SetVertexColor(0, 0, 0, 1)
BottomBar:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 0, 0)
BottomBar:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", 0, 0)
BottomBar:SetHeight(GetScreenHeight() * 0.22)

-- Text Frame
local TextFrame = CreateFrame("Frame", "ZoneIntroTextFrame", ZoneIntroFrame)
TextFrame:SetWidth(600)
TextFrame:SetHeight(150)
TextFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)

-- Title (Zone Name)
TextFrame.title = TextFrame:CreateFontString(nil, "ARTWORK")
TextFrame.title:SetFont("Fonts\\MORPHEUS.TTF", 42)
TextFrame.title:SetPoint("TOP", 0, 0)
TextFrame.title:SetTextColor(1, 0.82, 0, 1)
TextFrame.title:SetJustifyH("CENTER")
TextFrame.title:SetWidth(600)

-- Lore Text
TextFrame.text = TextFrame:CreateFontString(nil, "ARTWORK")
TextFrame.text:SetFont("Fonts\\MORPHEUS.TTF", 22)
TextFrame.text:SetPoint("TOP", TextFrame.title, "BOTTOM", 0, -15)
TextFrame.text:SetTextColor(0.9, 0.9, 0.9, 1)
TextFrame.text:SetJustifyH("CENTER")
TextFrame.text:SetJustifyV("TOP")
TextFrame.text:SetWidth(600)

-- ============================================================
-- CINEMATIC LOGIC (Manual Fade)
-- ============================================================
local isShowing = false
local fadeState = "none" -- "in", "out", "none"
local fadeTimer = 0
local timeShown = 0
local FADE_DURATION = 1.5
local SHOW_DURATION = 7

local logicFrame = CreateFrame("Frame")

local function HideCinematic()
    if not isShowing or fadeState == "out" then return end
    fadeState = "out"
    fadeTimer = 0
end

local function UpdateLogic()
    local elapsed = arg1 or 0
    
    if fadeState == "in" then
        fadeTimer = fadeTimer + elapsed
        local alpha = math.min(fadeTimer / FADE_DURATION, 1)
        ZoneIntroFrame:SetAlpha(alpha)
        if alpha >= 1 then
            fadeState = "none"
        end
    elseif fadeState == "out" then
        fadeTimer = fadeTimer + elapsed
        local alpha = math.max(1 - (fadeTimer / FADE_DURATION), 0)
        ZoneIntroFrame:SetAlpha(alpha)
        if alpha <= 0 then
            ZoneIntroFrame:Hide()
            isShowing = false
            fadeState = "none"
            logicFrame:SetScript("OnUpdate", nil)
        end
        return
    else -- fadeState == "none" (Tam görünür durumda)
        timeShown = timeShown + elapsed
        if timeShown >= SHOW_DURATION or UnitAffectingCombat("player") then
            HideCinematic()
        end
    end
end

local function ShowCinematic(zoneName)
    if not ZoneData[zoneName] then return end
    
    TextFrame.title:SetText(ZoneData[zoneName].title)
    TextFrame.text:SetText(ZoneData[zoneName].text)
    
    ZoneIntroFrame:SetAlpha(0)
    ZoneIntroFrame:Show()
    
    isShowing = true
    fadeState = "in"
    fadeTimer = 0
    timeShown = 0
    
    logicFrame:SetScript("OnUpdate", UpdateLogic)
end

-- ============================================================
-- EVENT LISTENER
-- ============================================================
local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
eventFrame:RegisterEvent("PLAYER_STARTED_MOVING")

eventFrame:SetScript("OnEvent", function()
    if event == "PLAYER_STARTED_MOVING" then
        HideCinematic()
        return
    end

    local zoneName = GetRealZoneText()
    if zoneName and zoneName ~= "" then
        if not ZoneIntroDB[zoneName] then
            ZoneIntroDB[zoneName] = true
            
            local delayTimer = 0
            local delayFrame = CreateFrame("Frame")
            
            delayFrame:SetScript("OnUpdate", function()
                local elapsed = arg1 or 0
                delayTimer = delayTimer + elapsed
                if delayTimer > 1.5 then
                    ShowCinematic(zoneName)
                    delayFrame:SetScript("OnUpdate", nil)
                end
            end)
        end
    end
end)

-- ============================================================
-- SLASH COMMANDS
-- ============================================================
SLASH_ZONEINTRO1 = "/zi"
SLASH_ZONEINTRO2 = "/zoneintro"

SlashCmdList["ZONEINTRO"] = function(msg)
    msg = string.lower(msg or "")
    if msg == "test" then
        local z = GetRealZoneText()
        if ZoneData[z] then
            ShowCinematic(z)
        else
            DEFAULT_CHAT_FRAME:AddMessage("|cffff0000[ZoneIntro]|r No data found for this zone: " .. tostring(z))
        end
    elseif msg == "reset" then
        ZoneIntroDB = {}
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[ZoneIntro]|r Memory reset. All zones will be shown again.")
    else
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[ZoneIntro]|r Commands: /zi test (Test current zone), /zi reset (Reset memory)")
    end
end