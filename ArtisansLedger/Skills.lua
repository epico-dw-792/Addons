--[[
    Artisan's Ledger - the Skills and Reputation tabs, keys and commands (1.0)

    Skills: your weapon skills, armour, languages and trades with their ranks.
    Reputation: where you stand with each faction, which one you watch, and with whom you are at war.

    K (Skills) and U (Reputation) open these tabs instead of the character window's, and the
    character window's own Skills and Reputation tabs do the same. /ledger classic gives
    Blizzard's windows back.
--]]

local AL = ArtisansLedger
if not AL then return end
local INK = AL.INK
local F = Folio

local tinsert, tgetn = table.insert, table.getn
local mfloor = math.floor

local SKILLS, REP = AL.TAB_SKILLS, AL.TAB_REP

-- ------------------------------------------------------------
-- Skills
-- ------------------------------------------------------------

local SECTION_TEXT = {
    ["Weapon Skills"] = "Fighting with such a weapon trains it, up to five points for every level you have.",
    ["Class Skills"] = "The schools of your calling. They grow with your level.",
    ["Armor Proficiencies"] = "You know how to wear it.",
    ["Languages"] = "You speak it, and understand those who do.",
}

local skills = {}
AL.pages[SKILLS] = skills

-- 1.1: a small picture beside each skill
local SKILL_ICON = {
    ["Axes"] = "INV_Axe_01", ["Two-Handed Axes"] = "INV_Axe_04", ["Bows"] = "INV_Weapon_Bow_05",
    ["Crossbows"] = "INV_Weapon_Crossbow_01", ["Daggers"] = "INV_Weapon_ShortBlade_01",
    ["Fist Weapons"] = "INV_Gauntlets_04", ["Guns"] = "INV_Weapon_Rifle_01", ["Maces"] = "INV_Mace_01",
    ["Two-Handed Maces"] = "INV_Hammer_04", ["Polearms"] = "INV_Spear_06", ["Staves"] = "INV_Staff_08",
    ["Swords"] = "INV_Sword_04", ["Two-Handed Swords"] = "INV_Sword_06", ["Thrown"] = "INV_ThrowingKnife_02",
    ["Wands"] = "INV_Wand_01", ["Defense"] = "Ability_Defend", ["Unarmed"] = "Ability_GolemThunderClap",
    ["Cloth"] = "INV_Chest_Cloth_21", ["Leather"] = "INV_Chest_Leather_09", ["Mail"] = "INV_Chest_Chain_05",
    ["Plate Mail"] = "INV_Chest_Plate01", ["Shield"] = "INV_Shield_04",
}
local function SkillIcon(name, section)
    if AL.trades and AL.trades.CanOpen and (section == TRADE_SKILLS or section == "Secondary Skills") then
        return AL.trades.Art(name)
    end
    local icon = SKILL_ICON[name or ""]
    if icon then return "Interface\\Icons\\" .. icon end
    if section == "Languages" then return "Interface\\Icons\\INV_Misc_Note_02" end
    return nil
end

-- the ledger folds the headings itself: open all of the game's
local function SkillLines()
    local n = GetNumSkillLines and GetNumSkillLines() or 0
    for i = n, 1, -1 do
        local _, header, expanded = GetSkillLineInfo(i)
        if header and not expanded then ExpandSkillHeader(i) end
    end
    return GetNumSkillLines and GetNumSkillLines() or 0
end

function skills.Items(words)
    local items = {}
    local headerItem, under = nil, 0
    local total = 0
    local function close()
        if headerItem then
            headerItem.tag = "(" .. under .. ")"
            if under == 0 and tgetn(words) > 0 then
                for j = tgetn(items), 1, -1 do
                    if items[j] == headerItem then table.remove(items, j) break end
                end
            end
        end
    end
    for i = 1, SkillLines() do
        local name, header, _, rank, temp, mod, maxRank, abandon, _, _, _, _, desc = GetSkillLineInfo(i)
        if name then
            if header then
                close()
                headerItem = { isHeader = true, text = name, ckey = "k:" .. name }
                under = 0
                tinsert(items, headerItem)
            elseif AL.Matches(name, words) then
                total = total + 1
                under = under + 1
                if not (headerItem and AL.Collapsed(headerItem.ckey)) then
                    local tag = ""
                    if maxRank and maxRank > 1 then
                        tag = (rank or 0) .. " / " .. maxRank
                        if mod and mod ~= 0 then tag = tag .. (mod > 0 and (" +" .. mod) or (" " .. mod)) end
                    end
                    local full = maxRank and maxRank > 1 and (rank or 0) >= maxRank
                    tinsert(items, {
                        key = "s:" .. name, index = i, text = name, indent = 6, tag = tag,
                        icon = SkillIcon(name, headerItem and headerItem.text),
                        tagColor = full and INK.gold or nil,
                        rank = rank or 0, max = maxRank or 0, mod = mod or 0, temp = temp or 0,
                        abandon = abandon, desc = desc, section = headerItem and headerItem.text,
                    })
                end
            end
        end
    end
    close()
    skills.count = total
    return items
end

function skills.Header()
    local n = skills.count or 0
    return "Skills", UnitName("player") .. ", level " .. UnitLevel("player"), n .. (n == 1 and " skill" or " skills")
end

-- the picture of your class in the ring
function skills.Look()
    local _, class = UnitClass("player")
    local art = F.TEX .. "class-" .. string.lower(class or "warrior")
    return { title = "Skills", portrait = art, round = false }   -- the art is round already
end

function skills.Intro()
    AL.Title("Skills")
    AL.Add("Text", "What your hands have learned: the weapons you fight with, the armour you can wear, the tongues you"
        .. " speak and the trades you practise. Choose one on the left.", 8)
    AL.Add("Meta", "Weapon skills rise as you fight with that weapon. A low one misses often and is stopped more.", 8)
end

function skills.Detail(q)
    if q.icon then
        AL.Icon({ size = 40, texture = q.icon, text = q.text, style = "Title", sub = q.section }, 0)
        AL.Rule()
    else
        AL.Title(q.text)
        if q.section then AL.Add("Meta", q.section, 2) end
    end
    if q.max > 1 then
        local label = q.rank .. " / " .. q.max
        if q.mod ~= 0 then label = label .. "   (" .. (q.mod > 0 and "+" or "") .. q.mod .. " from gear and spells)" end
        AL.Bar(q.rank, q.max, label, nil, nil, nil, 10)
        if q.rank >= q.max then
            local more = q.section == "Weapon Skills" and "It cannot rise further until your level does."
                or "You have learned all this rank allows."
            AL.Add("Text", more, 6, INK.gold[1], INK.gold[2], INK.gold[3])
        end
    end
    if q.desc and q.desc ~= "" then AL.Add("Text", q.desc, 10) end
    local note = SECTION_TEXT[q.section or ""]
    if note then AL.Add("Meta", note, 8) end
    if q.abandon then
        AL.Add("Meta", "You can unlearn it to make room for another; all of its rank and recipes are lost.", 10)
    end
end

local function IsTrade(q)
    return AL.trades and q and AL.trades.CanOpen(q.text)
end

function skills.Buttons(q)
    if q and IsTrade(q) then AL.SetButton(1, "Open", true) end
    if q and q.abandon then AL.SetButton(4, "Unlearn", true) end
end

function skills.Click(i, q)
    if not q then return end
    if i == 1 and IsTrade(q) then
        AL.trades.OpenTrade(q.text)
    elseif i == 4 and q.abandon then
        local dialog = StaticPopup_Show("UNLEARN_SKILL", q.text)
        if dialog then dialog.data = q.index end
        -- 1.1.3: the question must not open behind the book (both live on the DIALOG layer),
        -- as the Innkeeper Rumors book does for Abandon
        if type(dialog) == "table" and dialog.SetFrameStrata then dialog:SetFrameStrata("FULLSCREEN_DIALOG") end
    end
end

function skills.Leave()
    StaticPopup_Hide("UNLEARN_SKILL")
end

-- ------------------------------------------------------------
-- Reputation
-- ------------------------------------------------------------

-- the game's standing colours, for the bar
local STANDING_BAR = {
    { 0.80, 0.30, 0.22 }, { 0.80, 0.30, 0.22 }, { 0.75, 0.27, 0.00 }, { 0.90, 0.70, 0.00 },
    { 0.00, 0.60, 0.10 }, { 0.00, 0.60, 0.10 }, { 0.00, 0.60, 0.10 }, { 0.00, 0.60, 0.10 },
}
-- and darkened to ink, for the words
local STANDING_INK = {
    { 0.60, 0.08, 0.05 }, { 0.60, 0.08, 0.05 }, { 0.62, 0.25, 0.00 }, { 0.52, 0.40, 0.00 },
    { 0.08, 0.40, 0.06 }, { 0.06, 0.42, 0.10 }, { 0.04, 0.42, 0.24 }, { 0.10, 0.34, 0.50 },
}
local function Standing(id)
    return getglobal("FACTION_STANDING_LABEL" .. (id or 4)) or "?"
end

local rep = {}
AL.pages[REP] = rep

local function Factions()
    local n = GetNumFactions and GetNumFactions() or 0
    for i = n, 1, -1 do
        local _, _, _, _, _, _, _, _, isHeader, collapsed = GetFactionInfo(i)
        if isHeader and collapsed then
            ExpandFactionHeader(i)
        end
    end
    return GetNumFactions and GetNumFactions() or 0
end

function rep.Items(words)
    local items = {}
    local headerItem, under = nil, 0
    local total = 0
    local function close()
        if headerItem then
            headerItem.tag = "(" .. under .. ")"
            if under == 0 and tgetn(words) > 0 then
                for j = tgetn(items), 1, -1 do
                    if items[j] == headerItem then table.remove(items, j) break end
                end
            end
        end
    end
    for i = 1, Factions() do
        local name, desc, standing, lo, hi, value, atWar, canWar, isHeader, _, watched = GetFactionInfo(i)
        if name then
            if isHeader then
                close()
                headerItem = { isHeader = true, text = name, ckey = "f:" .. name }
                under = 0
                tinsert(items, headerItem)
            elseif AL.Matches(name, words) then
                total = total + 1
                under = under + 1
                if not (headerItem and AL.Collapsed(headerItem.ckey)) then
                    local inactive = IsFactionInactive and IsFactionInactive(i)
                    tinsert(items, {
                        key = "fr:" .. name, index = i, text = (watched and "* " or "") .. name, name = name,
                        indent = 6, tag = Standing(standing), tagColor = STANDING_INK[standing] or INK.trivial,
                        color = inactive and INK.trivial or nil,
                        desc = desc, standing = standing or 4, lo = lo or 0, hi = hi or 0, value = value or 0,
                        atWar = atWar, canWar = canWar, watched = watched, inactive = inactive,
                        section = headerItem and headerItem.text,
                    })
                end
            end
        end
    end
    close()
    rep.count = total
    return items
end

function rep.Select(q)
    if q.index and SetSelectedFaction then SetSelectedFaction(q.index) end
end

function rep.Header()
    local n = rep.count or 0
    local watched = GetWatchedFactionInfo and GetWatchedFactionInfo()
    return "Reputation", watched and ("Watching: " .. watched) or "Choose a faction to watch",
        n .. (n == 1 and " faction" or " factions")
end

-- your side's banner in the ring
function rep.Look()
    local side = UnitFactionGroup and UnitFactionGroup("player")
    local art = side == "Horde" and "Interface\\Icons\\INV_BannerPVP_01" or "Interface\\Icons\\INV_BannerPVP_02"
    return { title = "Reputation", portrait = art, round = true }
end

function rep.Intro()
    AL.Title("Reputation")
    AL.Add("Text", "How the peoples of Azeroth think of you. Deeds done for a faction, and against its enemies, change"
        .. " where you stand with it.", 8)
    AL.Add("Meta", "Watch a faction to keep its bar under your experience bar. A * marks the one you watch.", 8)
end

function rep.Detail(q)
    local c = STANDING_INK[q.standing] or INK.trivial
    AL.Title(q.name)
    AL.Add("Text", Standing(q.standing), 2, c[1], c[2], c[3])
    local span = q.hi - q.lo
    if span > 0 then
        local have = q.value - q.lo
        local bc = STANDING_BAR[q.standing] or STANDING_BAR[4]
        AL.Bar(have, span, have .. " / " .. span, bc[1], bc[2], bc[3], 10)
        if q.standing < 8 then
            AL.Add("Meta", (span - have) .. " more to " .. Standing(q.standing + 1) .. ".", 4)
        end
    end
    if q.desc and q.desc ~= "" then AL.Add("Text", q.desc, 10) end
    if q.atWar then
        AL.Add("Text", "You are at war with them: you may attack them, and they you.", 10, INK.red[1], INK.red[2], INK.red[3])
    end
    if q.watched then AL.Add("Meta", "You are watching this faction.", 8) end
    if q.inactive then AL.Add("Meta", "Set aside as inactive.", 8) end
end

function rep.Buttons(q)
    if not q then return end
    AL.SetButton(1, q.watched and "Unwatch" or "Watch", true)
    if q.canWar then AL.SetButton(2, q.atWar and "Make Peace" or "At War", true) end
    if SetFactionInactive then AL.SetButton(3, q.inactive and "Active" or "Inactive", true) end
end

function rep.Click(i, q)
    if not q then return end
    if i == 1 then
        if q.watched then SetWatchedFactionIndex(0) else SetWatchedFactionIndex(q.index) end
    elseif i == 2 and q.canWar then
        FactionToggleAtWar(q.index)
    elseif i == 3 and SetFactionInactive then
        if q.inactive then SetFactionActive(q.index) else SetFactionInactive(q.index) end
    end
    AL.Refresh()
end

-- ------------------------------------------------------------
-- events
-- ------------------------------------------------------------

local ev = CreateFrame("Frame")
ev:RegisterEvent("SKILL_LINES_CHANGED")
ev:RegisterEvent("CHAT_MSG_SKILL")
ev:RegisterEvent("UPDATE_FACTION")
ev:RegisterEvent("CHAT_MSG_COMBAT_FACTION_CHANGE")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent", function()
    if event == "UPDATE_FACTION" or event == "CHAT_MSG_COMBAT_FACTION_CHANGE" then
        AL.Changed(REP)
    elseif event == "PLAYER_ENTERING_WORLD" then
        this:UnregisterEvent("PLAYER_ENTERING_WORLD")
        AL.DefaultKey()
    else
        AL.Changed(SKILLS)
        AL.Changed(AL.TAB_TRADES)
    end
end)

-- ------------------------------------------------------------
-- K, U and the character window's tabs
-- ------------------------------------------------------------

local function Classic() return AL.Settings().classic end

local GOES_TO = { SkillFrame = SKILLS, ReputationFrame = REP }
local origToggle = ToggleCharacter
ToggleCharacter = function(tab)
    local to = GOES_TO[tab or ""]
    if to and not Classic() then
        -- from the character window's own tab: the ledger takes its place
        if CharacterFrame and CharacterFrame:IsVisible() then HideUIPanel(CharacterFrame) end
        AL.Toggle(to)
        return
    end
    return origToggle(tab)
end

-- the ledger's own keys (Key Bindings > Artisan's Ledger)
BINDING_HEADER_ARTISANSLEDGER = "Artisan's Ledger"
BINDING_NAME_ARTISANSLEDGER_TRADES = "Professions"
BINDING_NAME_ARTISANSLEDGER_SKILLS = "Skills"
BINDING_NAME_ARTISANSLEDGER_REP = "Reputation"

function ArtisansLedger_Key(tab)
    AL.Toggle(tab)
end

-- Shift-K for the professions, if nothing else has it and you gave the professions no key of
-- your own. Only for this session (your saved keys are never rewritten): bind it in Key Bindings
-- to keep it, or give Shift-K to something else and the ledger leaves it alone.
function AL.DefaultKey()
    if AL.Settings().noKey then return end
    if GetBindingKey("ARTISANSLEDGER_TRADES") then return end
    local taken = GetBindingAction("SHIFT-K")
    if taken and taken ~= "" then return end
    SetBinding("SHIFT-K", "ARTISANSLEDGER_TRADES")
end

-- ------------------------------------------------------------
-- /ledger
-- ------------------------------------------------------------

SLASH_ARTISANSLEDGER1 = "/ledger"
SLASH_ARTISANSLEDGER2 = "/artisan"
SlashCmdList["ARTISANSLEDGER"] = function(msg)
    local cmd = string.lower(msg or "")
    cmd = string.gsub(cmd, "^%s+", "")
    cmd = string.gsub(cmd, "%s+$", "")
    local s = AL.Settings()
    if cmd == "" or cmd == "trades" or cmd == "professions" then
        AL.Toggle(AL.TAB_TRADES)
    elseif cmd == "skills" then
        AL.Toggle(SKILLS)
    elseif cmd == "rep" or cmd == "reputation" then
        AL.Toggle(REP)
    elseif cmd == "classic" then
        s.classic = not s.classic
        AL.W:Hide()
        if s.classic then
            AL.Print("Blizzard's own windows are back for trades, skills and reputation. /ledger classic again to return to the ledger.")
        else
            AL.Print("Trades, skills and reputation open in the ledger again.")
        end
    elseif cmd == "key" then
        s.noKey = not s.noKey
        if s.noKey then
            if GetBindingAction("SHIFT-K") == "ARTISANSLEDGER_TRADES" then SetBinding("SHIFT-K") end
            AL.Print("Shift-K is no longer given to the professions.")
        else
            AL.DefaultKey()
            AL.Print("Shift-K opens the professions again (if nothing else has it).")
        end
    elseif cmd == "reset" then
        s.point, s.relPoint, s.x, s.y, s.scale = nil, nil, nil, nil, nil
        s.collapsed = {}
        if AL.W:IsShown() then
            AL.W:Hide()
            AL.Open()
        end
        AL.Print("Place, size and folded headings reset.")
    else
        AL.Print("/ledger [trades | skills | rep] opens a tab. /ledger classic: Blizzard's windows instead."
            .. " /ledger key: Shift-K for the professions on or off. /ledger reset: place and size."
            .. " Ctrl + mouse wheel over the book: bigger or smaller.")
    end
end
