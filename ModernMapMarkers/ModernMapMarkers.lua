-- ModernMapMarkers.lua
-- Core logic: point index, marker pool, rendering, event handling.
-- UI (dropdowns, labels) is in ModernMapMarkers_UI.lua.
-- Marker data is defined in MarkerData.lua as MMM_MarkerData.

-- ============================================================
-- Constants
-- ============================================================

local HOVER_SIZE_MULTIPLIER   = 1.15
local HOVER_ALPHA             = 0.5
local FIND_SIZE_MULTIPLIER    = 1.4
local FIND_HIGHLIGHT_ALPHA    = 0.9
local FIND_HIGHLIGHT_DURATION = 3.5
local SOUND_CLICK             = "Sound\\Interface\\uCharacterSheetOpen.wav"
local MARKER_SIZE_LARGE       = 32
local MARKER_SIZE_SMALL       = 24
local UPDATE_THROTTLE         = 0.1
local MAX_POOL_SIZE           = 50
local CONTINENT_MULTIPLIER    = 100

local TEXTURES = {
    dungeon   = "Interface\\Addons\\ModernMapMarkers\\Textures\\dungeon.tga",
    raid      = "Interface\\Addons\\ModernMapMarkers\\Textures\\raid.tga",
    worldboss = "Interface\\Addons\\ModernMapMarkers\\Textures\\worldboss.tga",
    zepp      = "Interface\\Addons\\ModernMapMarkers\\Textures\\zepp.tga",
    boat      = "Interface\\Addons\\ModernMapMarkers\\Textures\\boat.tga",
    tram      = "Interface\\Addons\\ModernMapMarkers\\Textures\\tram.tga",
    portal    = "Interface\\Addons\\ModernMapMarkers\\Textures\\portal.tga",
}

local WORLD_BOSS_MAP = {
    ["Azuregos"]    = "AAzuregos",
    ["Lord Kazzak"] = "KKazzak",
}

local ATLAS_OUTDOOR_INDEX = {
    ["Azuregos"]                            = 1,
    ["Emerald Dragon - Spawn Point 1 of 4"] = 2,
    ["Emerald Dragon - Spawn Point 2 of 4"] = 2,
    ["Emerald Dragon - Spawn Point 3 of 4"] = 2,
    ["Emerald Dragon - Spawn Point 4 of 4"] = 2,
    ["Lord Kazzak"]                         = 3,
}

-- Atlas map keys of the world boss maps (Atlas' own keys, see Atlas\AtlasDropDown.lua).
-- Looked up by key because the Vanilla+ Atlas has more world boss maps than the index table above
-- expects (index 3 opened "Lady Hederine" instead of Lord Kazzak).
local ATLAS_OUTDOOR_KEY = {
    ["Azuregos"]    = "Azuregos",
    ["Lord Kazzak"] = "LordKazzak",
}
local ATLAS_EMERALD_KEY = "FourDragons"

-- [1]=atlasID, [2]=displayName
local NIGHTMARE_DRAGONS = {
    {"DLethon",  "Lethon"},
    {"DEmeriss", "Emeriss"},
    {"DTaerar",  "Taerar"},
    {"DYsondre", "Ysondre"},
}

-- Maps continent index to Atlas type index (Kalimdor=1->Atlas 2, EK=2->Atlas 1)
local ATLAS_CONTINENT_MAP = {2, 1}

-- ============================================================
-- Cached globals
-- ============================================================

local pairs       = pairs
local GetTime     = GetTime
local tinsert     = tinsert
local getn        = getn
local math_random = math.random
local math_sin    = math.sin
local strfind     = string.find
local strsub      = string.sub
local pcall       = pcall

-- ============================================================
-- State
-- ============================================================

local pointsByMap        = {}
local markerPool         = {}
local markerPoolCount    = 0
local activeMarkers      = {}
local activeMarkersCount = 0
local initialized        = false
local lastContinent      = 0
local lastZone           = 0
local lastUpdateTime     = 0
local worldMapFrameLevel
local frame              = CreateFrame("Frame")
local updateEnabled      = false
local flatDataCache
local pendingOriginC     -- transport click: origin continent for dest highlight
local pendingOriginZ     -- transport click: origin zone for dest highlight
local lootDelayFrame     -- reused timer frame for the world boss loot page

-- ============================================================
-- Global namespace (shared with ModernMapMarkers_UI.lua)
-- ============================================================

MMM = MMM or {}

function MMM.ForceRedraw()
    lastContinent = 0
    lastZone      = 0
end

function MMM.SetUpdateEnabled(state)
    if state and not updateEnabled then
        frame:RegisterEvent("WORLD_MAP_UPDATE")
        updateEnabled = true
    elseif not state and updateEnabled then
        frame:UnregisterEvent("WORLD_MAP_UPDATE")
        updateEnabled = false
    end
end

-- ============================================================
-- Point index
-- ============================================================

local function BuildPointIndex()
    for continentID, points in pairs(MMM_MarkerData) do
        local pointCount = getn(points)
        for i = 1, pointCount do
            local p      = points[i]
            local zoneID = p[1]
            local key    = continentID * CONTINENT_MULTIPLIER + zoneID
            local bucket = pointsByMap[key]
            if not bucket then
                bucket = {}
                pointsByMap[key] = bucket
            end
            -- p[8] is either a dest table (transports) or the string "dropdown".
            -- Internal format: { x, y, name, type, info, atlasID, dest, dropdownOnly }
            local dest         = (p[8] ~= "dropdown") and p[8] or nil
            local dropdownOnly = (p[8] == "dropdown")
            tinsert(bucket, {p[2], p[3], p[4], p[5], p[6], p[7], dest, dropdownOnly})
        end
    end
end

-- Returns a flat list of { continent, zone, name, type, description, atlasID }
-- for the Find Marker dropdown. Transport types are excluded.
-- Built once on first call and cached for the lifetime of the session.
function MMM.GetFlatData()
    if flatDataCache then return flatDataCache end
    local result = {}
    local skip = {boat=true, zepp=true, tram=true, portal=true}
    for continentID, points in pairs(MMM_MarkerData) do
        local pointCount = getn(points)
        for i = 1, pointCount do
            local p = points[i]
            if not skip[p[5]] then
                tinsert(result, {
                    continent    = continentID,
                    zone         = p[1],
                    name         = p[4],
                    type         = p[5],
                    description  = p[6],
                    atlasID      = p[7],
                    dropdownOnly = (p[8] == "dropdown"),
                })
            end
        end
    end
    flatDataCache = result
    return result
end

-- ============================================================
-- Marker pool
-- ============================================================

local function GetMarkerFromPool()
    if markerPoolCount > 0 then
        local marker = markerPool[markerPoolCount]
        markerPool[markerPoolCount] = nil
        markerPoolCount = markerPoolCount - 1
        return marker
    end
    local marker = CreateFrame("Button", nil, WorldMapDetailFrame)
    marker.texture   = marker:CreateTexture(nil, "OVERLAY")
    marker.highlight = marker:CreateTexture(nil, "HIGHLIGHT")
    marker.highlight:SetBlendMode("ADD")
    return marker
end

local function ReturnMarkerToPool(marker)
    marker:Hide()
    marker:ClearAllPoints()
    marker:SetScript("OnEnter", nil)
    marker:SetScript("OnLeave", nil)
    marker:SetScript("OnClick", nil)
    marker:SetScript("OnUpdate", nil)
    marker.findTimer       = nil
    marker.markerName      = nil
    marker.markerFullName  = nil
    marker.markerInfo      = nil
    marker.markerHint      = nil
    marker.markerKind      = nil
    marker.atlasID         = nil
    marker.transportDest   = nil
    marker.isDualDest      = nil
    marker.isEmeraldDragon = nil
    marker.originalSize    = nil
    if markerPoolCount < MAX_POOL_SIZE then
        markerPoolCount = markerPoolCount + 1
        markerPool[markerPoolCount] = marker
    else
        marker:SetParent(nil)
    end
end

-- ============================================================
-- Click handlers
-- ============================================================

local function GetRandomNightmareDragon()
    local d = NIGHTMARE_DRAGONS[math_random(1, 4)]
    return d[1], d[2]
end

local function IsWorldMapFullscreen()
    if BlackoutWorld and BlackoutWorld:IsVisible() then return true end
    return (WorldMapFrame:GetWidth()  / GetScreenWidth()  > 0.9 and
            WorldMapFrame:GetHeight() / GetScreenHeight() > 0.9)
end

-- ============================================================
-- Atlas / Atlas-CFM backend abstraction
-- ============================================================
local CFM_KALIMDOR_MAP = {
    [1]  = "BlackfathomDeeps",
    [2]  = "DireMaulEast",
    [3]  = "DireMaulNorth",
    [4]  = "DireMaulWest",
    [5]  = "Maraudon",
    [6]  = "OnyxiasLair",
    [7]  = "RagefireChasm",
    [8]  = "RazorfenDowns",
    [9]  = "RazorfenKraul",
    [10] = "TheRuinsofAhnQiraj",
    [11] = "TheTempleofAhnQiraj",
    [12] = "WailingCaverns",
    [13] = "ZulFarrak",
}
local CFM_EK_MAP = {
    [1]  = "BlackrockDepths",
    [2]  = "BlackwingLair",
    [3]  = "TheDeadmines",
    [4]  = "Gnomeregan",
    [5]  = "BlackrockSpireLower",
    [6]  = "MoltenCore",
    [7]  = "Naxxramas",
    [8]  = "ScarletMonasteryArmory",
    [9]  = "ScarletMonasteryCathedral",
    [10] = "ScarletMonasteryGraveyard",
    [11] = "ScarletMonasteryLibrary",
    [12] = "Scholomance",
    [13] = "ShadowfangKeep",
    [14] = "TheStockade",
    [15] = "Stratholme",
    [16] = "TheSunkenTemple",
    [17] = "Uldaman",
    [18] = "BlackrockSpireUpper",
    [19] = "ZulGurub",
}

local CFM_CONTINENT_ID_MAP = { CFM_KALIMDOR_MAP, CFM_EK_MAP }

-- The marker atlasIDs are positions in the Atlas-CFM lists above. The classic Atlas
-- (Vanilla+ build) sorts its own lists differently and has one Scarlet Monastery map, so
-- for it the marker is resolved by map key (the index alone opened wrong maps or failed).
local ATLAS_KEY_ALIAS = {
    ScarletMonasteryArmory    = "ScarletMonastery",
    ScarletMonasteryCathedral = "ScarletMonastery",
    ScarletMonasteryGraveyard = "ScarletMonastery",
    ScarletMonasteryLibrary   = "ScarletMonastery",
}

local CFM_WORLD_BOSS_BOSS_ID = {
    ["Azuregos"]    = "WBAzuregos",
    ["Lord Kazzak"] = "WBLordKazzak",
}

local CFM_WORLD_BOSS_KEY = {
    ["Azuregos"]    = "Azuregos",
    ["Lord Kazzak"] = "LordKazzak",
}

local CFM_NIGHTMARE_KEY = "FourDragons"

local function IsCFMBackend()
    return (AtlasCFM ~= nil) and (AtlasFrame == nil or AtlasFrame == AtlasCFMFrame)
end

-- Unified accessors -------------------------------------------------
local function GetAtlasFrame()
    if IsCFMBackend() then return AtlasCFMFrame end
    return AtlasFrame
end
local function GetAtlasOptions()
    if IsCFMBackend() then return AtlasCFMOptions end
    return AtlasOptions
end
local function GetAtlasDropDowns()
    if IsCFMBackend() then return AtlasCFM and AtlasCFM.DropDowns end
    return ATLAS_DROPDOWNS
end
local function DoAtlasRefresh()
    if IsCFMBackend() then
        if AtlasCFM and AtlasCFM.Refresh then AtlasCFM.Refresh() end
    else
        if Atlas_Refresh then Atlas_Refresh() end
    end
end
local function DoAtlasToggle()
    if IsCFMBackend() then
        if AtlasCFM and AtlasCFM.ToggleAtlas then AtlasCFM.ToggleAtlas() end
    else
        if Atlas_Toggle then Atlas_Toggle() end
    end
end
local function DoAtlasPopulateDropdowns()
    if IsCFMBackend() then
        if AtlasCFM and AtlasCFM.PopulateDropdowns then AtlasCFM.PopulateDropdowns() end
    else
        if Atlas_PopulateDropdowns then Atlas_PopulateDropdowns() end
    end
end

-- ============================================================
-- Atlas sort-mode compatibility
-- ============================================================

local mmmZoneID  = nil
local mmmAtlasType = nil
local mmmAtlasZone = nil

local function ParkAtlasOnZone(zoneID)
    if not zoneID then return false end
    local opts = GetAtlasOptions()
    if not opts then return false end
    local dropDowns = GetAtlasDropDowns()
    if not dropDowns then return false end
    for t, zones in pairs(dropDowns) do
        for z, id in pairs(zones) do
            if id == zoneID then
                opts.AtlasType = t
                opts.AtlasZone = z
                return true
            end
        end
    end
    return false
end

-- Classic Atlas: select the map with this key (or its alias). Returns true on success.
local function ParkAtlasOnKey(zoneKey)
    if not zoneKey then return false end
    if ParkAtlasOnZone(zoneKey) then return true end
    return ParkAtlasOnZone(ATLAS_KEY_ALIAS[zoneKey])
end

-- Classic Atlas: true when type/zone point at an existing map.
local function IsValidAtlasSelection(atlasType, atlasZone)
    return ATLAS_DROPDOWNS and atlasType and atlasZone and ATLAS_DROPDOWNS[atlasType]
        and ATLAS_DROPDOWNS[atlasType][atlasZone] and true or false
end

-- Raise the Atlas window above the world map while it was opened from a marker, and give it its
-- own strata back when it closes (it used to stay FULLSCREEN for the rest of the session, above
-- dialogs and popups).
local savedStrata = {}
local strataHooked = {}
local function RaiseAtlasFrame(f)
    if not f then return end
    if not savedStrata[f] then
        savedStrata[f] = f:GetFrameStrata()
    end
    if not strataHooked[f] then
        strataHooked[f] = true
        local origOnHide = f:GetScript("OnHide")
        f:SetScript("OnHide", function()
            if origOnHide then origOnHide() end
            local s = savedStrata[this]
            if s then
                savedStrata[this] = nil
                this:SetFrameStrata(s)
            end
        end)
    end
    f:SetFrameStrata("FULLSCREEN")
end

-- Classic Atlas: show the window. When it is already open (e.g. beside the windowed world map) its
-- OnShow does not run again, and the two map dropdowns kept the name of the previous map.
local function ShowAtlasFrame()
    local wasShown = AtlasFrame:IsShown()
    AtlasFrame:Show()
    if wasShown then
        if AtlasFrameDropDownType_OnShow then AtlasFrameDropDownType_OnShow() end
        if AtlasFrameDropDown_OnShow then AtlasFrameDropDown_OnShow() end
    end
end

local function WithContinentSort(callback)
    local opts = GetAtlasOptions()
    if not opts then
        callback()
        return
    end

    local savedSortBy = opts.AtlasSortBy
    local needsSwitch = savedSortBy and savedSortBy ~= 1

    if needsSwitch then
        local savedType = opts.AtlasType
        local savedZone = opts.AtlasZone

        opts.AtlasSortBy = 1
        DoAtlasPopulateDropdowns()

        callback()

        local dropDowns = GetAtlasDropDowns()
        local openedZoneID = dropDowns and dropDowns[opts.AtlasType]
                         and dropDowns[opts.AtlasType][opts.AtlasZone]

        opts.AtlasSortBy = savedSortBy
        DoAtlasPopulateDropdowns()

        if not ParkAtlasOnZone(openedZoneID) then
            opts.AtlasType = savedType
            opts.AtlasZone = savedZone
        end
    else
        callback()
    end
end

local function CFM_FindDropDownIndices(zoneKey)
    if not (AtlasCFM and AtlasCFM.DropDowns) then return nil, nil end
    for t, zones in pairs(AtlasCFM.DropDowns) do
        for z, id in pairs(zones) do
            if id == zoneKey then
                return t, z
            end
        end
    end
    return nil, nil
end

local function CFM_OpenMap(zoneKey)
    local t, z = CFM_FindDropDownIndices(zoneKey)
    if not t then return false end
    local opts = AtlasCFMOptions
    local savedAutoSelect = opts.AtlasAutoSelect
    opts.AtlasAutoSelect = false
    AtlasCFM.SkipRestore = true
    opts.AtlasType = t
    opts.AtlasZone = z
    AtlasCFM.Refresh()
    RaiseAtlasFrame(AtlasCFMFrame)
    AtlasCFMFrame:Show()
    if AtlasCFMLootItemsFrame then
        AtlasCFMLootItemsFrame.StoredElement = nil
        AtlasCFMLootItemsFrame.StoredMenu    = nil
        AtlasCFMLootItemsFrame.activeElement = nil
        AtlasCFMLootItemsFrame:Hide()
        if AtlasCFM.LootBrowserUI and AtlasCFM.LootBrowserUI.ScrollBarUpdate then
            AtlasCFM.LootBrowserUI.ScrollBarUpdate()
        end
    end
    opts.AtlasAutoSelect = savedAutoSelect
    mmmZoneID = zoneKey
    return true
end

local atlasToggleHooked = false
local function HookAtlasToggle()
    if atlasToggleHooked then return end
    atlasToggleHooked = true

    if IsCFMBackend() then
        if not (AtlasCFM and AtlasCFM.Refresh and AtlasCFM.ToggleAtlas) then return end

        local original_Refresh = AtlasCFM.Refresh
        AtlasCFM.Refresh = function()
            original_Refresh()
            if mmmZoneID and AtlasCFMOptions and AtlasCFM.DropDowns then
                local currentKey = AtlasCFM.DropDowns[AtlasCFMOptions.AtlasType]
                                and AtlasCFM.DropDowns[AtlasCFMOptions.AtlasType][AtlasCFMOptions.AtlasZone]
                if currentKey ~= mmmZoneID then
                    mmmZoneID = nil
                end
            end
        end

        local original_Toggle = AtlasCFM.ToggleAtlas
        AtlasCFM.ToggleAtlas = function()
            local frame = AtlasCFMFrame
            local willShow = frame and not frame:IsVisible()
            if willShow and mmmZoneID then
                CFM_OpenMap(mmmZoneID)
            else
                original_Toggle()
            end
        end
        if Atlas_Toggle == original_Toggle then
            Atlas_Toggle = AtlasCFM.ToggleAtlas
        end
    else
        if not Atlas_Toggle then return end
        local original_Atlas_Toggle = Atlas_Toggle
        Atlas_Toggle = function()
            local willShow = not AtlasFrame:IsVisible()
            if willShow
                and mmmAtlasType
                and AtlasOptions
                and AtlasOptions.AtlasSortBy ~= 1
            then
                local savedType = mmmAtlasType
                local savedZone = mmmAtlasZone
                WithContinentSort(function()
                    AtlasOptions.AtlasType = savedType
                    AtlasOptions.AtlasZone = savedZone
                    original_Atlas_Toggle()
                end)
            else
                original_Atlas_Toggle()
            end
        end

        local original_Type_OnClick = AtlasFrameDropDownType_OnClick
        if original_Type_OnClick then
            AtlasFrameDropDownType_OnClick = function(a1, a2)
                mmmZoneID    = nil
                mmmAtlasType = nil
                mmmAtlasZone = nil
                return original_Type_OnClick(a1, a2)
            end
        end

        local original_Zone_OnClick = AtlasFrameDropDown_OnClick
        if original_Zone_OnClick then
            AtlasFrameDropDown_OnClick = function(a1, a2)
                mmmZoneID    = nil
                mmmAtlasType = nil
                mmmAtlasZone = nil
                return original_Zone_OnClick(a1, a2)
            end
        end
    end
end

local function OnWorldBossClick()
    local bossName    = this.markerName
    local displayName = bossName

    if IsCFMBackend() then
        if not (AtlasCFM and AtlasCFM.Refresh and AtlasCFMFrame and AtlasCFMOptions) then
            DEFAULT_CHAT_FRAME:AddMessage("|cFFFF0000Atlas-CFM not loaded.|r")
            return
        end
        local zoneKey
        local cfmBossID
        if this.isEmeraldDragon then
            zoneKey = CFM_NIGHTMARE_KEY
            local dragonKey, dragonName = GetRandomNightmareDragon()
            local cfmDragonIDs = {
                DLethon  = "WBLethon",
                DEmeriss = "WBEmeriss",
                DTaerar  = "WBTaerar",
                DYsondre = "WBYsondre",
            }
            cfmBossID = cfmDragonIDs[dragonKey]
        else
            zoneKey  = CFM_WORLD_BOSS_KEY[bossName]
            cfmBossID = CFM_WORLD_BOSS_BOSS_ID[bossName]
        end
        if not zoneKey then
            DEFAULT_CHAT_FRAME:AddMessage("|cFFFF0000No Atlas data found for \"" .. bossName .. "\".|r")
            return
        end
        PlaySoundFile(SOUND_CLICK)
        if WorldMapFrame:IsVisible() and IsWorldMapFullscreen() then
            HideUIPanel(WorldMapFrame)
        end
        if not CFM_OpenMap(zoneKey) then
            DEFAULT_CHAT_FRAME:AddMessage("|cFFFF0000Atlas-CFM map not found for \"" .. bossName .. "\".|r")
            return
        end
        if cfmBossID and AtlasCFM.ScrollList then
            local zoneID = AtlasCFM.DropDowns
                       and AtlasCFM.DropDowns[AtlasCFMOptions.AtlasType]
                       and AtlasCFM.DropDowns[AtlasCFMOptions.AtlasType][AtlasCFMOptions.AtlasZone]
            for i = 1, table.getn(AtlasCFM.ScrollList) do
                local entry = AtlasCFM.ScrollList[i]
                if entry and entry.id == cfmBossID then
                    local lootTable = AtlasCFM.DataResolver.GetLootByElemName(entry.name, zoneID)
                    if lootTable then
                        AtlasCFMLootItemsFrame.StoredElement = entry.name
                        AtlasCFMLootItemsFrame.StoredMenu    = zoneID
                        AtlasCFMLootItemsFrame.activeElement = i
                        AtlasCFMLootItemsFrame:Show()
                        AtlasCFM.LootBrowserUI.ShowScrollBarLoading()
                        AtlasCFM.LootCache.CacheAllItems(lootTable, function()
                            AtlasCFM.LootBrowserUI.HideScrollBarLoading()
                            AtlasCFM.LootBrowserUI.ScrollBarLootUpdate()
                        end)
                        AtlasCFM.LootBrowserUI.ScrollBarUpdate()
                    end
                    break
                end
            end
        end
    else
        if not AtlasLoot_ShowBossLoot or not AtlasFrame or not Atlas_Refresh then
            DEFAULT_CHAT_FRAME:AddMessage("|cFFFF0000Atlas or AtlasLoot not loaded.|r")
            return
        end
        local dataID     = WORLD_BOSS_MAP[bossName]
        local atlasIndex = ATLAS_OUTDOOR_INDEX[bossName]
        local atlasKey   = ATLAS_OUTDOOR_KEY[bossName]
        if this.isEmeraldDragon then
            dataID, displayName = GetRandomNightmareDragon()
            atlasIndex = 2
            atlasKey   = ATLAS_EMERALD_KEY
        end
        if dataID and atlasIndex then
            PlaySoundFile(SOUND_CLICK)
            if WorldMapFrame:IsVisible() and IsWorldMapFullscreen() then
                HideUIPanel(WorldMapFrame)
            end
            WithContinentSort(function()
                if AtlasFrame and AtlasOptions then
                    if not ParkAtlasOnKey(atlasKey) then
                        AtlasOptions.AtlasType = 3
                        AtlasOptions.AtlasZone = atlasIndex
                    end
                    local savedAutoSelect = AtlasOptions.AtlasAutoSelect
                    AtlasOptions.AtlasAutoSelect = false
                    Atlas_Refresh()
                    RaiseAtlasFrame(AtlasFrame)
                    ShowAtlasFrame()
                    AtlasOptions.AtlasAutoSelect = savedAutoSelect
                    mmmAtlasType = AtlasOptions.AtlasType
                    mmmAtlasZone = AtlasOptions.AtlasZone
                    mmmZoneID = ATLAS_DROPDOWNS[mmmAtlasType] and ATLAS_DROPDOWNS[mmmAtlasType][mmmAtlasZone]
                end
            end)
            -- one reusable timer frame (a new frame per click was never freed)
            if not lootDelayFrame then lootDelayFrame = CreateFrame("Frame") end
            local delayFrame = lootDelayFrame
            delayFrame.timer = 0
            delayFrame:SetScript("OnUpdate", function()
                this.timer = this.timer + arg1
                if this.timer >= 0.1 then
                    this:SetScript("OnUpdate", nil)
                    local ok = pcall(AtlasLoot_ShowBossLoot, dataID, displayName, AtlasFrame)
                    if not ok then
                        DEFAULT_CHAT_FRAME:AddMessage("|cFFFF0000Error loading AtlasLoot data.|r")
                    end
                end
            end)
        else
            DEFAULT_CHAT_FRAME:AddMessage("|cFFFF0000No Atlas data found for \"" .. bossName .. "\".|r")
        end
    end
end

local function OnAtlasClick()
    if not this.atlasID then return end

    if IsCFMBackend() then
        if not (AtlasCFM and AtlasCFM.Refresh and AtlasCFMFrame and AtlasCFMOptions) then return end
        PlaySoundFile(SOUND_CLICK)
        if WorldMapFrame:IsVisible() and IsWorldMapFullscreen() then
            HideUIPanel(WorldMapFrame)
        end
        local continentMap = CFM_CONTINENT_ID_MAP[GetCurrentMapContinent()]
        local zoneKey = continentMap and continentMap[this.atlasID]
        if not zoneKey then
            DEFAULT_CHAT_FRAME:AddMessage("|cFFFF0000Atlas-CFM: no map for this marker.|r")
            return
        end
        if not CFM_OpenMap(zoneKey) then
            DEFAULT_CHAT_FRAME:AddMessage("|cFFFF0000Atlas-CFM map not found for this marker.|r")
        end
    else
        if not (AtlasFrame and AtlasOptions) then return end
        PlaySoundFile(SOUND_CLICK)
        if WorldMapFrame:IsVisible() and IsWorldMapFullscreen() then
            HideUIPanel(WorldMapFrame)
        end
        local atlasType = ATLAS_CONTINENT_MAP[GetCurrentMapContinent()]
        local atlasZone = this.atlasID
        local continentMap = CFM_CONTINENT_ID_MAP[GetCurrentMapContinent()]
        local zoneKey = continentMap and continentMap[atlasZone]
        WithContinentSort(function()
            if not ParkAtlasOnKey(zoneKey) then
                if not IsValidAtlasSelection(atlasType, atlasZone) then
                    DEFAULT_CHAT_FRAME:AddMessage("|cFFFF0000Atlas: no map for this marker.|r")
                    return
                end
                AtlasOptions.AtlasType = atlasType
                AtlasOptions.AtlasZone = atlasZone
            end
            local savedAutoSelect = AtlasOptions.AtlasAutoSelect
            AtlasOptions.AtlasAutoSelect = false
            Atlas_Refresh()
            RaiseAtlasFrame(AtlasFrame)
            ShowAtlasFrame()
            AtlasOptions.AtlasAutoSelect = savedAutoSelect
            mmmAtlasType = AtlasOptions.AtlasType
            mmmAtlasZone = AtlasOptions.AtlasZone
            mmmZoneID = ATLAS_DROPDOWNS[mmmAtlasType] and ATLAS_DROPDOWNS[mmmAtlasType][mmmAtlasZone]
        end)
        if AtlasQuestFrame then AtlasQuestFrame:Show() end
    end
end

local function StartPinHighlight(pin)
    pin.highlight:SetAlpha(0)
    pin.findTimer = 0
    pin:SetScript("OnUpdate", function()
        this.findTimer = this.findTimer + arg1
        local progress = this.findTimer / FIND_HIGHLIGHT_DURATION
        if progress >= 1 then
            this:SetWidth(this.originalSize)
            this:SetHeight(this.originalSize)
            this.highlight:SetAlpha(0)
            this.findTimer = nil
            this:SetScript("OnUpdate", nil)
        else
            local envelope = 1 - progress
            local pulse    = (math_sin(progress * 3.14159 * 8) + 1) * 0.5
            local sz = this.originalSize
                + (this.originalSize * (FIND_SIZE_MULTIPLIER - 1)) * pulse * envelope
            this:SetWidth(sz)
            this:SetHeight(sz)
            this.highlight:SetAlpha(FIND_HIGHLIGHT_ALPHA * pulse * envelope)
        end
    end)
end

local function OnTransportClick()
    local dest = this.transportDest
    if not dest then return end
    local chosen
    if this.isDualDest then
        chosen = (arg1 == "RightButton") and dest[2] or dest[1]
    else
        chosen = dest
    end
    local cc = GetCurrentMapContinent()
    local cz = GetCurrentMapZone()
    PlaySoundFile("Sound\\Interface\\MapPing.wav")
    -- Same-zone transport (e.g. Feralas intra-zone boats): no map change needed.
    -- Directly highlight the other transport pin on the current map.
    if chosen[1] == cc and chosen[2] == cz then
        local clicked = this
        for i = 1, activeMarkersCount do
            local pin = activeMarkers[i]
            if pin and pin ~= clicked and pin.transportDest then
                local d = pin.transportDest
                local match
                if pin.isDualDest then
                    match = (d[1][1] == cc and d[1][2] == cz)
                         or (d[2][1] == cc and d[2][2] == cz)
                else
                    match = (d[1] == cc and d[2] == cz)
                end
                if match then
                    StartPinHighlight(pin)
                    break
                end
            end
        end
        return
    end
    -- Different-zone transport: zoom to destination and highlight the return marker.
    pendingOriginC = cc
    pendingOriginZ = cz
    SetMapZoom(chosen[1], chosen[2])
    MMM.ForceRedraw()
end

-- ============================================================
-- Pin creation
-- ============================================================

local function CreateMapPin(x, y, size, texture, tooltipText, tooltipInfo, atlasID, kind, dest)
    local pin = GetMarkerFromPool()
    pin:SetWidth(size)
    pin:SetHeight(size)
    pin:SetPoint("CENTER", WorldMapDetailFrame, "TOPLEFT", x, -y)
    pin.texture:SetAllPoints()
    pin.texture:SetTexture(texture)
    pin:SetFrameLevel(worldMapFrameLevel)
    pin.highlight:SetAllPoints()
    pin.highlight:SetTexture(texture)
    pin.highlight:SetAlpha(0)
    pin.originalSize    = size
    pin.markerName      = tooltipText
    pin.markerInfo      = tooltipInfo
    pin.markerKind      = kind
    pin.atlasID         = atlasID
    pin.transportDest   = dest
    pin.isDualDest      = dest and type(dest[1]) == "table" or false
    pin.isEmeraldDragon = (kind == "worldboss" and tooltipInfo == "60"
                            and not WORLD_BOSS_MAP[tooltipText]) or nil

    -- Build a left/right-click hint for dual-destination transports.
    -- Name format is always "Zeppelins to A & B", so split on " & ".
    if pin.isDualDest then
        local _, _, left, right = strfind(tooltipText, "^.+ to (.+) %& (.+)$")
        pin.markerHint = "|cFFFFD700Left-click:|r " .. (left  or "Destination 1")
                      .. "   |cFFFFD700Right-click:|r " .. (right or "Destination 2")
    end

    pin:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    pin:SetScript("OnEnter", function()
        local hint = ModernMapMarkersDB.showTransportHints and this.markerHint or nil
        MMM.ShowMarkerInfo(this.markerName, this.markerInfo, hint)
        local newSize = this.originalSize * HOVER_SIZE_MULTIPLIER
        this:SetWidth(newSize)
        this:SetHeight(newSize)
        this.highlight:SetAlpha(HOVER_ALPHA)
    end)
    pin:SetScript("OnLeave", function()
        MMM.HideMarkerInfo()
        this:SetWidth(this.originalSize)
        this:SetHeight(this.originalSize)
        this.highlight:SetAlpha(0)
    end)
    pin:SetScript("OnClick", function()
        if this.markerKind == "worldboss" then
            OnWorldBossClick()
        elseif this.markerKind == "boat" or this.markerKind == "zepp"
            or this.markerKind == "tram" or this.markerKind == "portal" then
            OnTransportClick()
        elseif this.atlasID then
            OnAtlasClick()
        end
    end)
    pin:Show()
    return pin
end

-- ============================================================
-- Marker display
-- ============================================================

local function ClearMarkers()
    for i = 1, activeMarkersCount do
        ReturnMarkerToPool(activeMarkers[i])
        activeMarkers[i] = nil
    end
    activeMarkersCount = 0
    MMM.HideMarkerInfo()
end

function MMM.ClearMarkers()
    ClearMarkers()
end

-- A map change that comes within UPDATE_THROTTLE of the last redraw used to be dropped: that map
-- then had no markers until the next change. It happens when the map opens on the player's zone
-- and is switched to another one right away (pfQuest / InnkeeperRumors "show on map").
-- Such a change is now drawn as soon as the throttle time is over.
local UpdateMarkers
local function DeferredUpdate()
    if GetTime() - lastUpdateTime >= UPDATE_THROTTLE then
        this:SetScript("OnUpdate", nil)
        UpdateMarkers()
    end
end

function UpdateMarkers()
    if not initialized then return end
    if not ModernMapMarkersDB.showMarkers or not WorldMapFrame:IsVisible() then return end

    local currentContinent = GetCurrentMapContinent()
    local currentZone      = GetCurrentMapZone()

    if currentContinent == 0 or currentZone == 0 then
        if activeMarkersCount > 0 then
            ClearMarkers()
            lastContinent = 0
            lastZone      = 0
        end
        return
    end

    if currentContinent == lastContinent and currentZone == lastZone then return end

    local now = GetTime()
    if now - lastUpdateTime < UPDATE_THROTTLE then
        frame:SetScript("OnUpdate", DeferredUpdate)
        return
    end
    frame:SetScript("OnUpdate", nil)
    lastUpdateTime = now

    lastContinent = currentContinent
    lastZone      = currentZone

    ClearMarkers()

    local mapWidth  = WorldMapDetailFrame:GetWidth()
    local mapHeight = WorldMapDetailFrame:GetHeight()
    if mapWidth == 0 or mapHeight == 0 then return end

    local key = currentContinent * CONTINENT_MULTIPLIER + currentZone
    local relevantPoints = pointsByMap[key]
    if not relevantPoints then return end

    local db               = ModernMapMarkersDB
    local showDungeons     = db.showDungeons
    local showRaids        = db.showRaids
    local showWorldBosses  = db.showWorldBosses
    local showBoats        = db.showBoats
    local showZeppelins    = db.showZeppelins
    local showTrams        = db.showTrams
    local showPortals      = db.showPortals
    local transportFaction = db.transportFaction
    local portalFaction    = db.portalFaction

    local texDungeon   = TEXTURES.dungeon
    local texRaid      = TEXTURES.raid
    local texWorldBoss = TEXTURES.worldboss
    local texZepp      = TEXTURES.zepp
    local texBoat      = TEXTURES.boat
    local texTram      = TEXTURES.tram
    local texPortal    = TEXTURES.portal

    local pointCount = getn(relevantPoints)
    for i = 1, pointCount do
        local data    = relevantPoints[i]
        local kind    = data[4]
        local info    = data[5]
        local shouldDisplay = false
        local texture

        if kind == "dungeon" then
            shouldDisplay = showDungeons
            texture = texDungeon
        elseif kind == "raid" then
            shouldDisplay = showRaids
            texture = texRaid
        elseif kind == "worldboss" then
            shouldDisplay = showWorldBosses
            texture = texWorldBoss
        elseif kind == "boat" then
            shouldDisplay = showBoats
            if shouldDisplay and transportFaction ~= "all" then
                shouldDisplay = (info == transportFaction) or (info == "Neutral")
            end
            texture = texBoat
        elseif kind == "zepp" then
            shouldDisplay = showZeppelins
            if shouldDisplay and transportFaction ~= "all" then
                shouldDisplay = (info == transportFaction) or (info == "Neutral")
            end
            texture = texZepp
        elseif kind == "tram" then
            shouldDisplay = showTrams
            if shouldDisplay and transportFaction ~= "all" then
                shouldDisplay = (info == transportFaction) or (info == "Neutral")
            end
            texture = texTram
        elseif kind == "portal" then
            shouldDisplay = showPortals
            if shouldDisplay and portalFaction ~= "all" then
                shouldDisplay = (info == portalFaction) or (info == "Neutral")
            end
            texture = texPortal
        end

        if shouldDisplay then
            local size = (kind == "boat" or kind == "zepp" or kind == "tram" or kind == "portal")
                and MARKER_SIZE_SMALL or MARKER_SIZE_LARGE
            -- For "dropdown" markers, strip the \n comment from the hover label name
            -- but keep the full name on the pin so pendingHighlight matching still works.
            local displayName = data[3]
            if data[8] then
                local nl = strfind(displayName, "\n")
                if nl then displayName = strsub(displayName, 1, nl - 1) end
            end
            local pin = CreateMapPin(
                data[1] * mapWidth, data[2] * mapHeight,
                size, texture,
                displayName, info, data[6], kind, data[7])
            -- Store the full name (including \n comment) separately so
            -- pendingHighlight matching works even for "dropdown" markers.
            pin.markerFullName = data[3]
            activeMarkersCount = activeMarkersCount + 1
            activeMarkers[activeMarkersCount] = pin
        end
    end

    -- If a Find Marker selection is pending, highlight the matching pin now.
    if MMM.pendingHighlight then
        local target = MMM.pendingHighlight
        MMM.pendingHighlight = nil
        for i = 1, activeMarkersCount do
            local pin = activeMarkers[i]
            if pin and (pin.markerFullName == target or pin.markerName == target) then
                StartPinHighlight(pin)
                break
            end
        end
    end

    -- If a transport was just clicked, highlight the return transport at the destination.
    if pendingOriginC then
        local oc = pendingOriginC
        local oz = pendingOriginZ
        pendingOriginC = nil
        pendingOriginZ = nil
        for i = 1, activeMarkersCount do
            local pin = activeMarkers[i]
            if pin and pin.transportDest then
                local d = pin.transportDest
                local match
                if pin.isDualDest then
                    match = (d[1][1] == oc and d[1][2] == oz)
                         or (d[2][1] == oc and d[2][2] == oz)
                else
                    match = (d[1] == oc and d[2] == oz)
                end
                if match then
                    StartPinHighlight(pin)
                    break
                end
            end
        end
    end
end

function MMM.UpdateMarkers()
    UpdateMarkers()
end

function MMM.RestorePinAlpha()
    for i = 1, activeMarkersCount do
        local pin = activeMarkers[i]
        if pin then pin:SetAlpha(1) end
    end
end

function MMM.RefreshVisibleTooltip()
    for i = 1, activeMarkersCount do
        local pin = activeMarkers[i]
        if pin and pin:IsVisible() and MouseIsOver(pin) then
            local hint = ModernMapMarkersDB.showTransportHints and pin.markerHint or nil
            MMM.ShowMarkerInfo(pin.markerName, pin.markerInfo, hint)
            return
        end
    end
end

-- ============================================================
-- Saved variables
-- ============================================================

local DEFAULTS = {
    showMarkers        = true,
    showDungeons       = true,
    showRaids          = true,
    showWorldBosses    = true,
    showBoats          = true,
    showZeppelins      = true,
    showTrams          = true,
    showPortals        = false,
    transportFaction   = "all",
    portalFaction      = "all",
    showTransportHints = true,
}

local function InitializeSavedVariables()
    if not ModernMapMarkersDB then ModernMapMarkersDB = {} end
    local db = ModernMapMarkersDB
    for k, v in pairs(DEFAULTS) do
        if db[k] == nil then db[k] = v end
    end
end

-- ============================================================
-- Silent Atlas priming
-- ============================================================

-- Runs once per session. The player's own Atlas selection is put back afterwards (it used to
-- be replaced by map 1/7 after every loading screen).
local atlasPrimed = false
local function PrimeAtlasSilently()
    if atlasPrimed then return end
    atlasPrimed = true
    if IsCFMBackend() then return end
    if not Atlas_Refresh or not AtlasOptions then return end
    local savedType = AtlasOptions.AtlasType
    local savedZone = AtlasOptions.AtlasZone
    WithContinentSort(function()
        AtlasOptions.AtlasType = 1
        AtlasOptions.AtlasZone = 7
        Atlas_Refresh()
    end)
    if IsValidAtlasSelection(savedType, savedZone)
        and (AtlasOptions.AtlasType ~= savedType or AtlasOptions.AtlasZone ~= savedZone) then
        AtlasOptions.AtlasType = savedType
        AtlasOptions.AtlasZone = savedZone
        Atlas_Refresh()
    end
end

local primerFrame
local function ScheduleAtlasPriming()
    if atlasPrimed and atlasToggleHooked then return end
    if not primerFrame then primerFrame = CreateFrame("Frame") end
    primerFrame.timer = 0
    primerFrame:SetScript("OnUpdate", function()
        this.timer = this.timer + arg1
        if this.timer >= 0.5 then
            this:SetScript("OnUpdate", nil)
            PrimeAtlasSilently()
            HookAtlasToggle()
        end
    end)
end

-- ============================================================
-- Event handling
-- ============================================================

frame:RegisterEvent("VARIABLES_LOADED")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")

frame:SetScript("OnEvent", function()
    if event == "ADDON_LOADED" and arg1 == "ModernMapMarkers" then
        BuildPointIndex()
        worldMapFrameLevel = WorldMapDetailFrame:GetFrameLevel() + 3
        this:UnregisterEvent("ADDON_LOADED")

    elseif event == "VARIABLES_LOADED" then
        if not initialized then
            InitializeSavedVariables()
            initialized = true
            if ModernMapMarkersDB.showMarkers then
                frame:RegisterEvent("WORLD_MAP_UPDATE")
                updateEnabled = true
            end
        end
        this:UnregisterEvent("VARIABLES_LOADED")

    elseif event == "PLAYER_ENTERING_WORLD" then
        if not initialized then
            InitializeSavedVariables()
            BuildPointIndex()
            worldMapFrameLevel = WorldMapDetailFrame:GetFrameLevel() + 3
            initialized = true
            if ModernMapMarkersDB.showMarkers then
                frame:RegisterEvent("WORLD_MAP_UPDATE")
                updateEnabled = true
            end
        end
        lastContinent = 0
        lastZone      = 0
        ScheduleAtlasPriming()

    elseif event == "WORLD_MAP_UPDATE" then
        if initialized then UpdateMarkers() end
    end
end)