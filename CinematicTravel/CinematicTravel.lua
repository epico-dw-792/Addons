--[[
	Cinematic Travel - 1.12.1 (Final)
	- WorldFrame gizleme hatası giderildi (Ekranın kararması önlendi)
	- Siyah barların katmanı yükseltildi
	- Eski kodun kusursuz UI gizleme mantığı geri getirildi.
	- Kamp ateşi (Cozy Fire) üstünde /sit yapınca "huzur modu" eklendi.
	- Siyah barlar GetScreenWidth() kullanılarak tam ekran yapıldı.
--]]

local CT = CreateFrame("Frame")
CinematicTravel = CT

local isFlying = false
local isCampfireResting = false
local HiddenFrames = {}
local VOFrames = {}

-- ============================================================
-- SİYAH BARLAR (GetScreenWidth ile tam ekran)
-- ============================================================

local function ShowBlackBars()
    local screenWidth = GetScreenWidth() or 1024
    local screenHeight = GetScreenHeight() or 768
    local barHeight = screenHeight * 0.15

    if not TravelTopBlackBar then
        TravelTopBlackBar = CreateFrame("Frame", nil, UIParent)
        -- FIX: BACKGROUND yerine HIGH kullanıldı (Görünürlüğü garanti altına alır)
        TravelTopBlackBar:SetFrameStrata("HIGH") 
        TravelTopBlackBar:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8" })
        TravelTopBlackBar:SetBackdropColor(0, 0, 0, 1)
        TravelTopBlackBar:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -5, 5)
    end
    TravelTopBlackBar:SetWidth(screenWidth + 10)
    TravelTopBlackBar:SetHeight(barHeight + 10)
    TravelTopBlackBar:Show()

    if not TravelBottomBlackBar then
        TravelBottomBlackBar = CreateFrame("Frame", nil, UIParent)
        TravelBottomBlackBar:SetFrameStrata("HIGH") -- FIX: HIGH katmanı
        TravelBottomBlackBar:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8" })
        TravelBottomBlackBar:SetBackdropColor(0, 0, 0, 1)
        TravelBottomBlackBar:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", -5, -5)
    end
    TravelBottomBlackBar:SetWidth(screenWidth + 10)
    TravelBottomBlackBar:SetHeight(barHeight + 10)
    TravelBottomBlackBar:Show()
end

local function HideBlackBars()
    if TravelTopBlackBar then TravelTopBlackBar:Hide() end
    if TravelBottomBlackBar then TravelBottomBlackBar:Hide() end
end

-- ============================================================
-- GİZLEME (Eski kodun kusursuz taraması)
-- ============================================================

local function ShouldKeepFrame(name)
    if not name then return false end
    if string.find(name, "^Travel") then return true end
    
    -- FIX: Oyun motorunun 3D dünyası ve hata mesajları ASLA gizlenmemeli
    if name == "WorldFrame" or name == "UIErrorsFrame" or name == "GameTooltip" then 
        return true 
    end
    
    -- ImmersiveDialogUI klavye dinleyicisi
    if name == "DGossipKeyFrame" then return true end
    
    -- Bizim kitabımız ve bildirimlerimiz açık kalmalı
    if name == "InnkeeperRumorBoard" or name == "InnkeeperRumorNotice" then return true end
    
    return false
end

local function HideAllUI()
    HiddenFrames = {}
    VOFrames = {}
    local children = { UIParent:GetChildren() }
    for _, frame in ipairs(children) do
        local name = frame:GetName()
        if frame:IsVisible() and not ShouldKeepFrame(name) then
            local lowerName = string.lower(name or "")
            
            -- Ses eklentilerini Alpha ile gizle (yoksa oyun çökebilir)
            if string.find(lowerName, "voiceover") or string.find(lowerName, "aivoice") then
                table.insert(VOFrames, {frame = frame, alpha = frame:GetAlpha()})
                frame:SetAlpha(0)
            else
                -- Geri kalan HER ŞEYİ gizle (WIIIUI, ActionBar, Minimap vs.)
                frame:Hide()
                table.insert(HiddenFrames, frame)
            end
        end
    end

    -- WIIIUI özel ikonları (Texture oldukları için GetChildren ile yakalanamaz)
    local w3Icons = {
        PlayerRestIcon, PlayerRestGlow, PlayerStatusGlow, 
        PlayerAttackIcon, PlayerAttackGlow, PlayerPVPIcon, 
        PlayerLeaderIcon, PlayerMasterIcon
    }
    for _, icon in ipairs(w3Icons) do
        if icon and icon.IsVisible and icon:IsVisible() then
            icon:Hide()
            table.insert(HiddenFrames, icon)
        end
    end
end

-- Uçuş bittiğinde asılı kalmaması gerekenleri filtrele
local function ShouldRestoreFrame(name)
    if not name then return true end
    local lowerName = string.lower(name)
    
    if string.find(lowerName, "gossip") then return false end
    if string.find(lowerName, "questframe") then return false end
    if string.find(lowerName, "dquest") then return false end
    if string.find(lowerName, "taxiframe") then return false end
    if string.find(lowerName, "merchant") then return false end

    if string.find(lowerName, "targetframe") then
        if not UnitExists("target") then return false end
    end
    
    return true
end

local function RestoreAllUI()
    for _, data in ipairs(VOFrames) do
        if data.frame and data.frame.SetAlpha then
            data.frame:SetAlpha(data.alpha or 1)
        end
    end
    
    for _, frame in ipairs(HiddenFrames) do
        if frame and frame.Show then
            local name = nil
            if frame.GetName then name = frame:GetName() end
            if ShouldRestoreFrame(name) then
                frame:Show()
            end
        end
    end
    
    HiddenFrames = {}
    VOFrames = {}
end

-- ============================================================
-- MOD BAŞLAT / BİTİR
-- ============================================================

local function StartCinematicMode()
    if isFlying then return end
    isFlying = true
    ClearTarget()
    HideAllUI()
    ShowBlackBars()
end

local function StopCinematicMode()
    if not isFlying then return end
    isFlying = false
    RestoreAllUI()
    HideBlackBars()
end

-- ============================================================
-- KAMP ATEŞİ DİNLENME MODU (Yeni)
-- ============================================================

local CampTooltip = CreateFrame("GameTooltip", "CampfireScanTooltip", nil, "GameTooltipTemplate")
CampTooltip:SetOwner(WorldFrame, "ANCHOR_NONE")

local function HasCozyFireBuff()
    for i = 0, 31 do
        local buffIndex = GetPlayerBuff(i, "HELPFUL")
        if buffIndex and buffIndex > -1 then
            local tex = GetPlayerBuffTexture(buffIndex)
            if tex and string.find(string.lower(tex), "spell_fire_fire") then
                CampTooltip:ClearLines()
                CampTooltip:SetPlayerBuff(buffIndex)
                local buffName = CampfireScanTooltipTextLeft1 and CampfireScanTooltipTextLeft1:GetText()
                if buffName then
                    local lower = string.lower(buffName)
                    if string.find(lower, "cozy fire") or string.find(lower, "campfire") then
                        return true
                    end
                end
            end
        end
    end
    return false
end

local function OpenRumorsBookSafely()
    if not InnkeeperRumors or not InnkeeperRumorBoard then return end
    local z = GetRealZoneText()
    if not z or z == "" then return end
    if InnkeeperRumors_DB and InnkeeperRumors_DB.heard and InnkeeperRumors_DB.heard[z] then
        InnkeeperRumors:ShowBoard(z)
    else
        InnkeeperRumorBoard.tab = 2
        InnkeeperRumors:ShowBoard(z, true)
    end
end

local function StartCampfireMode()
    if isCampfireResting or isFlying or UnitAffectingCombat("player") then return end
    isCampfireResting = true
    HideAllUI()
    ShowBlackBars()
    OpenRumorsBookSafely()
end

local function StopCampfireMode()
    if not isCampfireResting then return end
    isCampfireResting = false
    if InnkeeperRumorBoard and InnkeeperRumorBoard:IsShown() then
        InnkeeperRumorBoard:Hide()
    end
    RestoreAllUI()
    HideBlackBars()
end

-- ============================================================
-- /sit YAKALAMA
-- ============================================================

if not CT.emoteHooked then
    CT.emoteHooked = true

    local origDoEmote = DoEmote
    DoEmote = function(emote, target)
        origDoEmote(emote, target)
        if not emote then return end
        local e = string.upper(emote)
        if e == "SIT" and HasCozyFireBuff() then
            StartCampfireMode()
        elseif e == "STAND" and isCampfireResting then
            StopCampfireMode()
        end
    end

    local origSitOrStand = SitOrStand
    SitOrStand = function()
        if isCampfireResting then
            origSitOrStand()
            StopCampfireMode()
            return
        end
        origSitOrStand()
        if HasCozyFireBuff() then
            StartCampfireMode()
        end
    end
end

-- ============================================================
-- ONAY / TAKİP (Eski kodun OnUpdate mantığı, 1.12 uyumlu)
-- ============================================================

local updateTimer = 0
CT:SetScript("OnUpdate", function()
    updateTimer = updateTimer + arg1
    if updateTimer < 0.5 then return end
    updateTimer = 0

    -- Uçuş kontrolü (1.12 için UnitOnTaxi güvenli çağrı)
    local onTaxi = UnitOnTaxi and UnitOnTaxi("player")
    if onTaxi and not isFlying then
        StartCinematicMode()
    elseif not onTaxi and isFlying then
        StopCinematicMode()
    end

    -- Kamp ateşi kontrolü
    if isCampfireResting then
        if not HasCozyFireBuff() or UnitAffectingCombat("player") then
            StopCampfireMode()
        elseif InnkeeperRumorBoard and not InnkeeperRumorBoard:IsShown() then
            StopCampfireMode()
        end
    end
end)