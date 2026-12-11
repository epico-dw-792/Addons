--[[
	ZoneIntro - 1.12.1 (Fixed & Improved)
	- IsKeyDown hatası giderildi.
	- UIFrameFadeIn/Out çakışmaları giderildi, manuel fade eklendi.
	- Kod temizlendi ve optimize edildi.
	- (Kurulum) Bütün vanilla bölgeleri ve başkentler için giriş metni eklendi.
	- (Kurulum) Bir bölge ancak giriş gerçekten gösterilince "görüldü" sayılır (eski kayıt taşınır).
	- (Kurulum) 1.12'de olmayan PLAYER_STARTED_MOVING kaldırıldı; savaşta/ölüyken giriş bekletilir.
	- (Kurulum) ElegantSubZones ile sıra: giriş beklerken/sürerken ZoneIntroFrame.busy = true.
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
    },

    -- Eastern Kingdoms
    ["Tirisfal Glades"] = {
        title = "Tirisfal Glades",
        text = "Once the farmland of Lordaeron, these misty glades now belong to the Forsaken.\nAt their edges, the Scarlet Crusade still burns with zeal to purge the dead."
    },
    ["Silverpine Forest"] = {
        title = "Silverpine Forest",
        text = "Dark pines and cold fog cover the road south to the walls of Gilneas.\nWorgen howl in the night, and the shadow of Shadowfang Keep falls over the forest."
    },
    ["Loch Modan"] = {
        title = "Loch Modan",
        text = "Behind the great Stonewrought Dam lies a quiet land of dwarven farms and mines.\nYet troggs crawl up from below, and the Dark Iron clan watches from afar."
    },
    ["Redridge Mountains"] = {
        title = "Redridge Mountains",
        text = "Red cliffs and blue waters shelter the town of Lakeshire.\nThe Blackrock orcs gather in the hills, and the people of Redridge fear the next raid."
    },
    ["Duskwood"] = {
        title = "Duskwood",
        text = "An endless night has fallen over this once bright forest.\nThe dead rise in Raven Hill, beasts hunt among the trees, and Darkshire stands alone against the dark."
    },
    ["Wetlands"] = {
        title = "Wetlands",
        text = "Rain-soaked marshes guard the only road between Ironforge and the north.\nMenethil Harbor holds the coast, while the Dragonmaw orcs lurk near the dark fortress of Grim Batol."
    },
    ["Hillsbrad Foothills"] = {
        title = "Hillsbrad Foothills",
        text = "Rolling hills and apple orchards, where Southshore and Tarren Mill watch each other warily.\nThe war between Alliance and Horde is never far from these fields."
    },
    ["Alterac Mountains"] = {
        title = "Alterac Mountains",
        text = "The fallen kingdom of Alterac lies in ruins among the snowy peaks.\nOgres and the Syndicate rule these heights, and beneath a violet dome sleep the ruins of Dalaran."
    },
    ["Arathi Highlands"] = {
        title = "Arathi Highlands",
        text = "The cradle of humanity, where the empire of Arathor once rose.\nNow trolls, ogres and the Syndicate fight over the broken walls of Stromgarde."
    },
    ["The Hinterlands"] = {
        title = "The Hinterlands",
        text = "Wild forests and high cliffs, home of the proud Wildhammer dwarves of Aerie Peak.\nIn the old temples, the Witherbark trolls call upon dark powers."
    },
    ["Western Plaguelands"] = {
        title = "Western Plaguelands",
        text = "The Plague still poisons the fields of Lordaeron, and the Scourge teaches its dark arts in Scholomance.\nOnly the bravest hold the line against the endless dead."
    },
    ["Eastern Plaguelands"] = {
        title = "Eastern Plaguelands",
        text = "The heart of the Scourge, where the ruins of Stratholme still burn.\nThe Argent Dawn keeps its vigil at Light's Hope Chapel, a last light in a dead land."
    },
    ["Searing Gorge"] = {
        title = "Searing Gorge",
        text = "A land of ash and molten rock, scarred by the Dark Iron dwarves.\nThe Thorium Brotherhood toils here, in the shadow of Blackrock Mountain."
    },
    ["Burning Steppes"] = {
        title = "Burning Steppes",
        text = "Scorched by dragonfire, these plains smoulder at the feet of Blackrock Spire.\nThe Blackrock orcs gather under the banner of Rend Blackhand."
    },
    ["Badlands"] = {
        title = "Badlands",
        text = "A sun-baked wasteland of red rock and dragon bones.\nOgres, Dark Iron dwarves and the troggs of Uldaman fight over its buried secrets."
    },
    ["Blasted Lands"] = {
        title = "Blasted Lands",
        text = "Ash and dust cover the land where the Dark Portal once opened.\nDemons still linger here, and Nethergarde Keep stands guard against them."
    },
    ["Swamp of Sorrows"] = {
        title = "Swamp of Sorrows",
        text = "A sunken land of murky water and grey mist.\nDeep in its heart lies the drowned Temple of Atal'Hakkar, where trolls still pray to the Blood God."
    },
    ["Deadwind Pass"] = {
        title = "Deadwind Pass",
        text = "A dead and silent valley where no bird sings.\nAt its center stands Karazhan, the tower of Medivh, still full of whispers."
    },
    ["Stranglethorn Vale"] = {
        title = "Stranglethorn Vale",
        text = "A vast jungle full of tigers, raptors and the ruins of the Gurubashi trolls.\nAt its southern tip lies Booty Bay, where pirates and goblins trade with anyone who pays."
    },
    ["Stormwind City"] = {
        title = "Stormwind City",
        text = "The proud capital of the Alliance, rebuilt from the ashes of the First War.\nIts white walls shine, but old debts and dark plots stir beneath them."
    },
    ["Ironforge"] = {
        title = "Ironforge",
        text = "Carved deep into the mountains of Dun Morogh, the Great Forge never sleeps.\nThis is the ancient city of the Bronzebeard dwarves and King Magni."
    },
    ["Undercity"] = {
        title = "Undercity",
        text = "Beneath the ruins of Lordaeron's capital, the Forsaken have made their home in the old crypts.\nHere the Dark Lady Sylvanas plots her revenge against the Lich King."
    },

    -- Kalimdor
    ["Orgrimmar"] = {
        title = "Orgrimmar",
        text = "Built by Thrall and named for Orgrim Doomhammer, the capital of the Horde rises from the red rock.\nHere orcs, trolls and tauren stand together, free at last."
    },
    ["Mulgore"] = {
        title = "Mulgore",
        text = "Wide grasslands and gentle hills, the ancestral home of the tauren.\nThe Earth Mother watches over these plains, and Thunder Bluff rises in the north."
    },
    ["Thunder Bluff"] = {
        title = "Thunder Bluff",
        text = "High on the mesas above Mulgore, the city of the tauren reaches toward the sky.\nHigh Chieftain Cairne Bloodhoof leads his people from these heights."
    },
    ["The Barrens"] = {
        title = "The Barrens",
        text = "Endless golden plains under a burning sun.\nCaravans, quilboar and centaurs fight over every waterhole between the Crossroads and the sea."
    },
    ["Darnassus"] = {
        title = "Darnassus",
        text = "In the branches of Teldrassil, the night elves have built their new capital.\nThe Temple of the Moon shines softly in the eternal twilight."
    },
    ["Darkshore"] = {
        title = "Darkshore",
        text = "A long and misty coast under the stars, where ancient night elf ruins sleep.\nCorrupted furbolgs and restless spirits haunt its shores."
    },
    ["Ashenvale"] = {
        title = "Ashenvale",
        text = "A deep and ancient forest, sacred to the night elves.\nThe Horde's axes bite into its trees, and the war for Ashenvale never ends."
    },
    ["Stonetalon Mountains"] = {
        title = "Stonetalon Mountains",
        text = "Grey peaks where the goblins of the Venture Company tear the forests apart.\nThe druids of Stonetalon Peak watch over what still remains."
    },
    ["Desolace"] = {
        title = "Desolace",
        text = "A grey and broken land where the centaur tribes wage endless war.\nDemons haunt Mannoroc Coven, and the caverns of Maraudon hold the grave of Zaetar."
    },
    ["Thousand Needles"] = {
        title = "Thousand Needles",
        text = "Tall stone spires rise from a dry canyon floor.\nCentaurs rule the plains below, and goblins race across the Shimmering Flats."
    },
    ["Feralas"] = {
        title = "Feralas",
        text = "A green jungle by the sea, full of giant trees and ancient ruins.\nOgres now lurk in the broken halls of Dire Maul, once a great city of the Highborne."
    },
    ["Dustwallow Marsh"] = {
        title = "Dustwallow Marsh",
        text = "A misty swamp along the coast, home of black dragons and the Alliance fortress of Theramore.\nLady Jaina Proudmoore keeps watch from her island tower."
    },
    ["Tanaris"] = {
        title = "Tanaris",
        text = "A vast burning desert where the dunes hide the troll city of Zul'Farrak.\nThe goblins of Gadgetzan keep the peace here, for a price."
    },
    ["Un'Goro Crater"] = {
        title = "Un'Goro Crater",
        text = "A primal jungle deep in a crater, where dinosaurs still walk the earth.\nStrange crystals and ancient powers hide in its steaming heart."
    },
    ["Felwood"] = {
        title = "Felwood",
        text = "Once a beautiful forest, now poisoned by the demons of the Burning Legion.\nThe druids of the Emerald Sanctuary fight to cleanse its corrupted trees."
    },
    ["Azshara"] = {
        title = "Azshara",
        text = "Once the jewel of the Highborne, now a land of red leaves and silent ruins.\nThe naga haunt its shores, and the old empire of Queen Azshara lies beneath the waves."
    },
    ["Winterspring"] = {
        title = "Winterspring",
        text = "A land of snow and ice in the far north, where frostsabers roam the forests.\nThe goblins of Everlook trade with all who make the long journey."
    },
    ["Moonglade"] = {
        title = "Moonglade",
        text = "A peaceful and sacred valley where the druids of the Cenarion Circle gather.\nHere violence is forbidden, and the moon shines over Lake Elune'ara."
    },
    ["Silithus"] = {
        title = "Silithus",
        text = "A desert of giant insect hives at the southern edge of Kalimdor.\nThe silithid swarm grows, and something ancient stirs behind the walls of Ahn'Qiraj."
    },
}

-- Sürüm 1'de yalnız bu beş bölgenin metni vardı ama ziyaret edilen her bölge "görüldü" yazılırdı.
local V1_ZONES = {
    ["Elwynn Forest"] = true, ["Durotar"] = true, ["Teldrassil"] = true,
    ["Dun Morogh"] = true, ["Westfall"] = true,
}
local DB_VERSION = 2

local function MigrateDB()
    if type(ZoneIntroDB) ~= "table" then ZoneIntroDB = {} end
    if (ZoneIntroDB._version or 1) < DB_VERSION then
        -- Girişi hiç gösterilmemiş bölgeler bir kez gösterilsin
        for zone in pairs(ZoneIntroDB) do
            if not V1_ZONES[zone] then
                ZoneIntroDB[zone] = nil
            end
        end
        ZoneIntroDB._version = DB_VERSION
    end
end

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
-- ekranın %18'i: Cinematic Travel'ın uçuş bantları ve ImmersiveDialogUI'nin diyalog bantlarıyla aynı
local BAR_SHARE = 0.18
TopBar:SetHeight(GetScreenHeight() * BAR_SHARE)

local BottomBar = ZoneIntroFrame:CreateTexture(nil, "BACKGROUND")
BottomBar:SetTexture("Interface\\Buttons\\WHITE8X8")
BottomBar:SetVertexColor(0, 0, 0, 1)
BottomBar:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 0, 0)
BottomBar:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", 0, 0)
BottomBar:SetHeight(GetScreenHeight() * BAR_SHARE)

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
local fadeFrom = 1
local timeShown = 0
local FADE_DURATION = 1.5
local SHOW_DURATION = 7
local DELAY = 1.5         -- yükleme ekranı/sınır geçişi otursun
local MAX_WAIT = 120      -- savaş ya da ölüm sürerse en fazla bu kadar beklenir

local pendingZone = nil
local pendingTimer = 0

-- Savaşta, ölüyken ya da bir NPC ile konuşurken (ImmersiveDialogUI) giriş gösterilmez (bekletilir)
local function NotNow()
    if UnitAffectingCombat("player") or UnitIsDeadOrGhost("player") then return true end
    if DGossipFrame and DGossipFrame:IsVisible() then return true end
    if DQuestFrame and DQuestFrame:IsVisible() then return true end
    return false
end

-- Başka bir eklentinin aynı boydaki bantları zaten ekrandaysa (uçuş, diyalog) ikinci bir çift çizilmez
local function OtherBarsShown()
    if TravelTopBlackBar and TravelTopBlackBar:IsVisible() then return true end
    if DQuestTopBlackBar and DQuestTopBlackBar:IsVisible() then return true end
    return false
end

-- ElegantSubZones bu bayrağa bakar: giriş birazdan gelecekse ya da ekrandaysa kendi yazısını bekletir
local function RefreshBusy()
    if isShowing or (pendingZone and not NotNow()) then
        ZoneIntroFrame.busy = true
    else
        ZoneIntroFrame.busy = nil
    end
end

local logicFrame = CreateFrame("Frame")

local function HideCinematic()
    if not isShowing or fadeState == "out" then return end
    fadeState = "out"
    fadeTimer = 0
    fadeFrom = ZoneIntroFrame:GetAlpha()
end

local function UpdateLogic()
    local elapsed = arg1 or 0

    if fadeState ~= "out" and NotNow() then
        HideCinematic()
    end
    
    if fadeState == "in" then
        fadeTimer = fadeTimer + elapsed
        local alpha = math.min(fadeTimer / FADE_DURATION, 1)
        ZoneIntroFrame:SetAlpha(alpha)
        if alpha >= 1 then
            fadeState = "none"
        end
    elseif fadeState == "out" then
        fadeTimer = fadeTimer + elapsed
        local alpha = math.max(1 - (fadeTimer / FADE_DURATION), 0) * fadeFrom
        ZoneIntroFrame:SetAlpha(alpha)
        if alpha <= 0 then
            ZoneIntroFrame:Hide()
            isShowing = false
            fadeState = "none"
            logicFrame:SetScript("OnUpdate", nil)
            RefreshBusy()
        end
        return
    else -- fadeState == "none" (Tam görünür durumda)
        timeShown = timeShown + elapsed
        if timeShown >= SHOW_DURATION then
            HideCinematic()
        end
    end
end

local function ShowCinematic(zoneName, isTest)
    if not ZoneData[zoneName] then return end
    
    TextFrame.title:SetText(ZoneData[zoneName].title)
    TextFrame.text:SetText(ZoneData[zoneName].text)
    -- Ekran boyu/UI ölçeği değişmiş olabilir
    TopBar:SetHeight(GetScreenHeight() * BAR_SHARE)
    BottomBar:SetHeight(GetScreenHeight() * BAR_SHARE)
    if OtherBarsShown() then
        TopBar:Hide()
        BottomBar:Hide()
    else
        TopBar:Show()
        BottomBar:Show()
    end
    
    ZoneIntroFrame:SetAlpha(0)
    ZoneIntroFrame:Show()
    ZoneIntroFrame.zone = zoneName
    
    isShowing = true
    fadeState = "in"
    fadeTimer = 0
    timeShown = 0
    if not isTest then
        ZoneIntroDB[zoneName] = true
    end
    RefreshBusy()
    
    logicFrame:SetScript("OnUpdate", UpdateLogic)
end

-- Tek bir bekleme çerçevesi (eskiden her yeni bölgede yeni bir çerçeve yaratılıyordu)
local delayFrame = CreateFrame("Frame")
delayFrame:Hide()
delayFrame:SetScript("OnUpdate", function()
    pendingTimer = pendingTimer + (arg1 or 0)
    RefreshBusy()
    if pendingTimer < DELAY then return end
    local zone = pendingZone
    if not zone or GetRealZoneText() ~= zone or pendingTimer > MAX_WAIT then
        -- Bölgeden çıkıldı ya da çok beklendi: bir dahaki girişte gösterilir
        pendingZone = nil
        this:Hide()
        RefreshBusy()
        return
    end
    if NotNow() then return end
    pendingZone = nil
    this:Hide()
    ShowCinematic(zone)
end)

-- ============================================================
-- EVENT LISTENER
-- ============================================================
local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")

eventFrame:SetScript("OnEvent", function()
    if event == "ADDON_LOADED" then
        if arg1 == "ZoneIntro" then
            MigrateDB()
        end
        return
    end

    local zoneName = GetRealZoneText()
    if zoneName and zoneName ~= "" and ZoneData[zoneName] and not ZoneIntroDB[zoneName] then
        if isShowing and ZoneIntroFrame.zone == zoneName then return end
        pendingZone = zoneName
        pendingTimer = 0
        delayFrame:Show()
        RefreshBusy()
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
            ShowCinematic(z, true)
        else
            DEFAULT_CHAT_FRAME:AddMessage("|cffff0000[ZoneIntro]|r No data found for this zone: " .. tostring(z))
        end
    elseif msg == "reset" then
        ZoneIntroDB = { _version = DB_VERSION }
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[ZoneIntro]|r Memory reset. All zones will be shown again.")
    else
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[ZoneIntro]|r Commands: /zi test (Test current zone), /zi reset (Reset memory)")
    end
end
