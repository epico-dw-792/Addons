--[[
    Artisan's Ledger - the Professions tab (1.0)

    Opening a trade (Cooking, Tailoring, Enchanting...) opens it in the ledger instead of
    Blizzard's window: the recipes on the left page, by their headings and in the colours of
    how much they still teach you; the chosen recipe on the right page, with what it needs,
    what you have, and the buttons to make it. With no trade open, the tab lists your trades.

    Beast Training (the hunter's pet window) stays Blizzard's own.
--]]

local AL = ArtisansLedger
if not AL then return end
local INK = AL.INK
local F = Folio

local tinsert, tgetn = table.insert, table.getn
local sformat = string.format
local mmax = math.max

local TAB = AL.TAB_TRADES
local T = { mode = nil }   -- "trade", "craft", or nil: no trade open, the list of your trades
AL.trades = T

local function call(name, a, b)
    local f = getglobal(name)
    if f then return f(a, b) end
end

-- the two kinds of trade window the game has: most trades, and Enchanting
local API = {
    trade = {
        num = "GetNumTradeSkills", pick = "SelectTradeSkill", line = "GetTradeSkillLine",
        icon = "GetTradeSkillIcon", nreag = "GetTradeSkillNumReagents", reag = "GetTradeSkillReagentInfo",
        tools = "GetTradeSkillTools", expand = "ExpandTradeSkillSubClass", close = "CloseTradeSkill",
        link = "GetTradeSkillItemLink", rlink = "GetTradeSkillReagentItemLink", desc = "GetTradeSkillDescription",
    },
    craft = {
        num = "GetNumCrafts", pick = "SelectCraft", line = "GetCraftDisplaySkillLine",
        icon = "GetCraftIcon", nreag = "GetCraftNumReagents", reag = "GetCraftReagentInfo",
        tools = "GetCraftSpellFocus", expand = "ExpandCraftSkillLine", close = "CloseCraft",
        link = "GetCraftItemLink", rlink = "GetCraftReagentItemLink", desc = "GetCraftDescription",
    },
}
local function A() return API[T.mode] end

-- name, kind, how many you can make, expanded
local function Info(i)
    if T.mode == "craft" then
        local name, _, kind, num, expanded = GetCraftInfo(i)
        return name, kind, num, expanded
    end
    return GetTradeSkillInfo(i)
end

-- ------------------------------------------------------------
-- your trades, when none is open
-- ------------------------------------------------------------

local TRADES = {
    ["Alchemy"]        = { art = "alchemy", icon = "Trade_Alchemy", open = "Alchemy",
        text = "The patient art of turning herbs into potions, elixirs and flasks. A good alchemist is welcome in any company that means to survive." },
    ["Blacksmithing"]  = { art = "blacksmithing", icon = "Trade_BlackSmithing", open = "Blacksmithing",
        text = "Metal, fire and the hammer: weapons and armour, sharpening stones and weightstones. It needs an anvil, a forge and a blacksmith hammer." },
    ["Enchanting"]     = { art = "enchanting", icon = "Trade_Engraving", open = "Enchanting",
        text = "Magic laid into arms and armour, drawn from things that held magic before. What the enchanter makes is not an item but a gift upon one." },
    ["Engineering"]    = { art = "engineering", icon = "Trade_Engineering", open = "Engineering",
        text = "Gears, blasting powder and bright ideas. Some of them even work as intended." },
    ["Leatherworking"] = { art = "leatherworking", icon = "Trade_LeatherWorking", open = "Leatherworking",
        text = "Hides cured and cut into armour, kits and bags. The hunter's companion trade." },
    ["Tailoring"]      = { art = "tailoring", icon = "Trade_Tailoring", open = "Tailoring",
        text = "Cloth turned into robes, bags and bandage-cloth for others. Every stitch is patience." },
    ["Cooking"]        = { art = "cooking", icon = "INV_Misc_Food_15", open = "Cooking",
        text = "A fire, a pan and whatever the road provides. Good food keeps the strength up and the spirits higher." },
    ["First Aid"]      = { art = "firstaid", icon = "Spell_Holy_SealOfSacrifice", open = "First Aid",
        text = "Bandages and antidotes: the healing anyone can learn, and the one that has saved the most lives." },
    ["Mining"]         = { art = "mining", icon = "Trade_Mining", open = "Smelting",
        text = "Veins of ore in the rock, and the smelting that turns them into bars. Ore shows on the minimap when you look for minerals." },
    ["Herbalism"]      = { art = "herbalism", icon = "Trade_Herbalism",
        text = "Knowing which plants heal and which harm, and where they grow. Herbs show on the minimap when you look for them." },
    ["Skinning"]       = { art = "skinning", icon = "INV_Misc_Pelt_Wolf_01",
        text = "Taking the hide from the beasts you have slain, for the leatherworkers of the world." },
    ["Fishing"]        = { art = "fishing", icon = "Trade_Fishing",
        text = "A pole, a line and the patience of the water. What it gives depends on where you cast." },
}

local function Mastery(maxRank)
    if not maxRank or maxRank <= 75 then return "Apprentice" end
    if maxRank <= 150 then return "Journeyman" end
    if maxRank <= 225 then return "Expert" end
    return "Artisan"
end

-- Folio's picture of a trade (a framed square icon), or the game's icon
local function Art(name)
    local t = TRADES[name or ""]
    if t and t.art then return F.TEX .. "prof-" .. t.art end
    return "Interface\\Icons\\" .. (t and t.icon or "INV_Misc_QuestionMark")
end
T.Art = Art

-- the same picture, round: for the ring, the heading and the banner's emblem.
-- Returns the path, and true when it is a game icon still to be cut round
local function Round(name)
    local t = TRADES[name or ""]
    if t and t.art then return F.TEX .. "round-" .. t.art, false end
    return "Interface\\Icons\\" .. (t and t.icon or "INV_Misc_QuestionMark"), true
end
T.Round = Round

-- the trades among your skills: { name, rank, max, index }
local function YourTrades()
    local list = {}
    local section
    for i = 1, (GetNumSkillLines and GetNumSkillLines() or 0) do
        local name, header, _, rank, _, _, maxRank = GetSkillLineInfo(i)
        if header then
            section = name
        elseif name and (TRADES[name] or section == TRADE_SKILLS or section == "Secondary Skills") then
            tinsert(list, { name = name, rank = rank or 0, max = maxRank or 0, index = i, secondary = section ~= TRADE_SKILLS })
        end
    end
    return list
end
T.YourTrades = YourTrades

-- a trade with recipes to open (not a gathering trade, and not one the ledger does not know:
-- casting "Fishing" would cast a line)
function T.CanOpen(name)
    local t = TRADES[name or ""]
    return t and t.open and true or false
end

-- open one of your trades in the ledger (the game sends its recipes, then TRADE_SKILL_SHOW)
function T.OpenTrade(name)
    if not T.CanOpen(name) then return false end
    CastSpellByName(TRADES[name].open)
    return true
end

local function OverviewItems(words)
    local items = {}
    local list = YourTrades()
    for i = 1, tgetn(list) do
        local t = list[i]
        if AL.Matches(t.name, words) then
            local info = TRADES[t.name]
            tinsert(items, {
                key = "p:" .. t.name, text = t.name, trade = t,
                tag = t.rank .. " / " .. t.max,
                icon = Art(t.name),
            })
        end
    end
    T.count = tgetn(list)
    return items
end

local function OverviewDetail(q)
    local t = q.trade
    local info = TRADES[t.name] or {}
    AL.Icon({ size = 40, texture = q.icon, text = t.name, style = "Title",
        sub = Mastery(t.max) .. (t.secondary and ", a secondary trade" or "") }, 0)
    AL.Rule()
    AL.Bar(t.rank, t.max, t.rank .. " / " .. t.max, 0.45, 0.30, 0.10, 8)
    if info.text then AL.Add("Text", info.text, 10) end
    if t.rank >= t.max and t.max < 300 then
        AL.Add("Text", "You have learned all you can at this rank. A trainer can teach you the next one.", 8,
            INK.gold[1], INK.gold[2], INK.gold[3])
    end
    if not info.open then
        AL.Add("Meta", "A gathering trade: it has no recipes to open. It rises as you gather.", 10)
    end
end

-- ------------------------------------------------------------
-- 1.1: no trade open: your trades as banners across both pages, as in the modern
-- interface's professions book: the two professions on the left, the secondary skills
-- on the right, each with its emblem, rank, bar and the spells that open it
-- ------------------------------------------------------------

-- the spells a trade gives, in the order they are shown
local SPELLS = {
    ["Alchemy"] = { "Alchemy" }, ["Blacksmithing"] = { "Blacksmithing" },
    ["Enchanting"] = { "Enchanting", "Disenchant" }, ["Engineering"] = { "Engineering" },
    ["Leatherworking"] = { "Leatherworking" }, ["Tailoring"] = { "Tailoring" },
    ["Mining"] = { "Smelting", "Find Minerals" }, ["Herbalism"] = { "Find Herbs" }, ["Skinning"] = {},
    ["Cooking"] = { "Cooking", "Basic Campfire" }, ["First Aid"] = { "First Aid" }, ["Fishing"] = { "Fishing" },
}
local SECONDARY = { "Cooking", "Fishing", "First Aid" }   -- the order of the page's watermarks
local LEARN = {
    ["Cooking"] = "Visit a trainer to learn Cooking. A warm meal mends body and mind, and keeps the road short.",
    ["Fishing"] = "Visit a trainer to learn Fishing: fish and stranger things from the waters, and much for a cook.",
    ["First Aid"] = "Visit a trainer to learn First Aid: bandages from cloth, to mend yourself and your friends.",
}

-- a spell you know, and its icon
local function KnownSpell(name)
    if not GetSpellName then return nil end
    local i = 1
    while true do
        local n = GetSpellName(i, BOOKTYPE_SPELL or "spell")
        if not n then return nil end
        if n == name then return GetSpellTexture(i, BOOKTYPE_SPELL or "spell") or "Interface\\Icons\\INV_Misc_QuestionMark" end
        i = i + 1
    end
end

local spread = {}
T.spread = spread

local function Ability(parent, i)
    local b = CreateFrame("Button", nil, parent)
    b:SetWidth(128)
    b:SetHeight(28)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetWidth(26)
    b.icon:SetHeight(26)
    b.icon:SetPoint("LEFT", b, "LEFT", 0, 0)
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    local edge = b:CreateTexture(nil, "BORDER")
    edge:SetTexture(0.10, 0.06, 0.02, 1)
    edge:SetPoint("TOPLEFT", b.icon, "TOPLEFT", -1, 1)
    edge:SetPoint("BOTTOMRIGHT", b.icon, "BOTTOMRIGHT", 1, -1)
    local plate = b:CreateTexture(nil, "ARTWORK")
    F.Cut(plate, "prof-parts", 256, 128, 1, 19, 108, 41)
    plate:SetPoint("TOPLEFT", b.icon, "TOPRIGHT", 2, 0)
    plate:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
    b.label = b:CreateFontString(nil, "OVERLAY")
    F.Pen(b.label, 10)
    b.label:SetPoint("CENTER", plate, "CENTER", 0, 0)
    b.label:SetWidth(96)
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
    hl:SetBlendMode("ADD")
    hl:SetAllPoints(b.icon)
    b:SetScript("OnClick", function()
        if this.spell then CastSpellByName(this.spell) end
    end)
    b:SetScript("OnEnter", function()
        if not this.spell then return end
        GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
        GameTooltip:SetText(this.spell)
        GameTooltip:AddLine("Click: cast it" .. ((SPELLS[this.trade or ""] or {})[1] == this.spell and ", and open its pages" or ""), 1, 1, 1)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return b
end

local function Banner(parent, kind, y)
    local big = kind == "primary" or kind == "primary2"
    local h = big and 92 or 70
    local f = CreateFrame("Frame", nil, parent)
    f:SetWidth(432)
    f:SetHeight(h)
    f:SetPoint("TOPLEFT", parent, "TOPLEFT", 33, y)
    -- 1.1.2: Folio's cleaned banner (rounded, edged, with a soft shadow)
    local bg = f:CreateTexture(nil, "BACKGROUND")
    F.BannerTex(bg, kind, f)
    -- the emblem: the trade's round picture in a thin gold ring
    local es = big and 58 or 0
    if big then
        f.emblem = CreateFrame("Button", nil, f)
        f.emblem:SetWidth(es)
        f.emblem:SetHeight(es)
        f.emblem:SetPoint("LEFT", f, "LEFT", 14, -2)
        f.emblem.iconName = "ArtisansLedgerEmblem" .. kind
        f.emblem.icon = f.emblem:CreateTexture(f.emblem.iconName, "ARTWORK")
        f.emblem.disc = f.emblem:CreateTexture(nil, "BACKGROUND")
        f.emblem.disc:SetTexture(F.TEX .. "disc")
        f.emblem.disc:SetAllPoints(f.emblem)
        f.emblem.icon:SetPoint("CENTER", f.emblem, "CENTER", 0, 0)
        f.emblem.icon:SetWidth(es)
        f.emblem.icon:SetHeight(es)
        local ring = f.emblem:CreateTexture(nil, "OVERLAY")
        F.GoldRing(ring)
        ring:SetPoint("TOPLEFT", f.emblem, "TOPLEFT", -4, 4)
        ring:SetPoint("BOTTOMRIGHT", f.emblem, "BOTTOMRIGHT", 4, -4)
        f.emblem:SetScript("OnClick", function() if f.trade then T.OpenTrade(f.trade) end end)
    end
    local x = big and (14 + es + 14) or 16
    f.name = f:CreateFontString(nil, "OVERLAY")
    if big then F.Pen(f.name, 18, 0.90, 0.76, 0.62, F.MORPH) else F.Pen(f.name, 16, 0.14, 0.07, 0.04, F.MORPH) end
    f.name:SetPoint("TOPLEFT", f, "TOPLEFT", x, big and -12 or -9)
    f.name:SetJustifyH("LEFT")
    f.rank = f:CreateFontString(nil, "OVERLAY")
    if big then F.Pen(f.rank, 10, 0.95, 0.88, 0.76) else F.Pen(f.rank, 10, 0.20, 0.12, 0.06) end
    f.rank:SetPoint("TOPLEFT", f.name, "BOTTOMLEFT", 0, big and -8 or -5)
    f.rank:SetJustifyH("LEFT")
    f.bar = F.Bar(f, 128, 14)
    f.bar:SetPoint("TOPLEFT", f.rank, "BOTTOMLEFT", -2, -3)
    f.hint = f:CreateFontString(nil, "OVERLAY")
    F.Pen(f.hint, 10, 0.16, 0.09, 0.04)
    f.hint:SetPoint("TOPLEFT", f, "TOPLEFT", big and x or 150, big and -38 or -14)
    f.hint:SetWidth(big and 300 or 262)
    f.hint:SetJustifyH("LEFT")
    f.ab = { Ability(f, 1), Ability(f, 2) }
    f.ab[1]:SetPoint("RIGHT", f, "RIGHT", -14, big and 14 or 0)
    f.ab[2]:SetPoint("TOP", f.ab[1], "BOTTOM", 0, -4)
    return f
end

local function FillBanner(f, t, name, big)
    f.trade = t and t.name or nil
    if t then
        f.name:SetText(t.name)
        f.rank:SetText(Mastery(t.max) .. " " .. t.name)
        f.bar:SetValue(t.rank, t.max)
        f.bar:SetText(t.rank .. " / " .. t.max)
        f.bar:Show()
        f.rank:Show()
        f.hint:Hide()
        if f.emblem then
            -- the trade's round picture, as in the ring when its pages are open
            local pic, round = Round(t.name)
            local size = round and 46 or 58
            f.emblem.icon:SetWidth(size)
            f.emblem.icon:SetHeight(size)
            if round and SetPortraitToTexture and f.emblem.iconName then
                SetPortraitToTexture(f.emblem.iconName, pic)
            else
                f.emblem.icon:SetTexture(pic)
            end
            f.emblem.icon:SetVertexColor(1, 1, 1)
            f.emblem:Show()
        end
        local spells = SPELLS[t.name] or {}
        local shown = 0
        for i = 1, 2 do
            local b = f.ab[i]
            local spell = spells[i]
            local icon = spell and KnownSpell(spell)
            if icon then
                shown = shown + 1
                b.spell, b.trade = spell, t.name
                b.icon:SetTexture(icon)
                b.label:SetText(spell)
                b:Show()
            else
                b:Hide()
            end
        end
        -- one spell: in the middle of the banner's height
        f.ab[1]:ClearAllPoints()
        f.ab[1]:SetPoint("RIGHT", f, "RIGHT", -14, (shown > 1 and big) and 16 or (shown > 1 and 15 or 0))
    else
        f.name:SetText(name or "Profession")
        f.rank:Hide()
        f.bar:Hide()
        f.ab[1]:Hide()
        f.ab[2]:Hide()
        if f.emblem then
            f.emblem.icon:SetWidth(58)
            f.emblem.icon:SetHeight(58)
            f.emblem.icon:SetTexture(F.TEX .. "portrait-book")
            f.emblem.icon:SetVertexColor(0.45, 0.40, 0.35)
            f.emblem:Show()
        end
        f.hint:SetText(LEARN[name or ""] or "An empty page. Visit a trainer in any city to learn a profession; you may know two.")
        f.hint:Show()
    end
end

function T.DrawSpread(show)
    if not show then
        if spread.left then
            spread.left:Hide()
            spread.right:Hide()
        end
        return
    end
    if not spread.left then
        -- the left page under its heading: two professions; the right page: three skills
        spread.left = CreateFrame("Frame", nil, AL.LP)
        spread.left:SetAllPoints(AL.LP)
        spread.right = CreateFrame("Frame", nil, AL.RP)
        spread.right:SetAllPoints(AL.RP)
        spread.head = F.Heading(spread.right, 414, 20, nil, "ArtisansLedgerSpreadHeading")
        spread.head:SetPoint("TOPLEFT", spread.right, "TOPLEFT", 30, -10)
        spread.head:SetText("Secondary Skills")
        spread.head:SetPicture(F.TEX .. "portrait-book", false)   -- the book of the ring
        spread.p = { Banner(spread.left, "primary", -70), Banner(spread.left, "primary2", -170) }
        spread.s = {}
        for i = 1, 3 do spread.s[i] = Banner(spread.right, SECONDARY[i], -70 - (i - 1) * 80) end
        spread.note = spread.left:CreateFontString(nil, "OVERLAY")
        F.Pen(spread.note, 12, 0.24, 0.15, 0.06)
        spread.note:SetPoint("TOPLEFT", spread.left, "TOPLEFT", 40, -282)
        spread.note:SetWidth(416)
        spread.note:SetJustifyH("LEFT")
    end
    local list = YourTrades()
    local primary, second = {}, {}
    for i = 1, tgetn(list) do
        local t = list[i]
        if t.secondary then second[t.name] = t else tinsert(primary, t) end
    end
    for i = 1, 2 do FillBanner(spread.p[i], primary[i], nil, true) end
    for i = 1, 3 do FillBanner(spread.s[i], second[SECONDARY[i]], SECONDARY[i], false) end
    local n = tgetn(primary)
    spread.note:SetText((n == 0 and "You have learned no profession yet."
        or (n == 1 and "You know one profession: there is room for one more." or "You know two professions, all one can."))
        .. "\n\nClick a picture or a spell to open its pages. Opening a trade from your spellbook opens it here too.")
    spread.left:Show()
    spread.right:Show()
end

-- ------------------------------------------------------------
-- an open trade: its recipes
-- ------------------------------------------------------------

local function Filters() return AL.Settings().filters end

local function RecipeItems(words)
    local items = {}
    local f = Filters()
    local lineName = call(A().line) or "?"
    local n = call(A().num) or 0
    local header, headerItem, shownUnder = nil, nil, 0
    local total = 0
    local function closeHeader()
        if headerItem then
            headerItem.tag = "(" .. shownUnder .. ")"
            if shownUnder == 0 and (f.haveMats or f.skillUps or tgetn(words) > 0) then
                -- nothing of this heading is shown: no heading either
                for j = tgetn(items), 1, -1 do
                    if items[j] == headerItem then table.remove(items, j) break end
                end
            end
        end
    end
    for i = 1, n do
        local name, kind, num = Info(i)
        if name then
            if kind == "header" then
                closeHeader()
                header = name
                headerItem = { isHeader = true, text = name, ckey = "t:" .. lineName .. ":" .. name }
                shownUnder = 0
                tinsert(items, headerItem)
            else
                total = total + 1
                local ok = AL.Matches(name, words)
                if ok and f.haveMats and (num or 0) <= 0 then ok = false end
                if ok and f.skillUps and kind == "trivial" then ok = false end
                if ok then
                    shownUnder = shownUnder + 1
                    if not (headerItem and AL.Collapsed(headerItem.ckey)) then
                        -- 1.2: the dot says how much it teaches; the name is faded when you lack
                        -- the reagents, and [n] (in green) is how many you can make
                        local can = (num or 0) > 0
                        tinsert(items, {
                            key = "r:" .. name, index = i, text = name, kind = kind, num = num or 0,
                            dot = AL.DOT[kind] or AL.DOT.trivial, dim = not can,
                            indent = headerItem and 6 or 0,
                            tag = can and ("[" .. num .. "]") or "", tagColor = can and INK.good or nil,
                        })
                    end
                end
            end
        end
    end
    closeHeader()
    T.count = total
    return items
end

-- 1.2: in the recipe's tooltip, in the game's colours (the page shows the dot)
local CHANCE = {
    optimal = "Always teaches you something",
    medium  = "Often teaches you something",
    easy    = "Sometimes teaches you something",
    trivial = "Nothing left to teach you",
}
local function ChanceLine(kind)
    local c = AL.DOT[kind or ""]
    if c and CHANCE[kind] then GameTooltip:AddLine(CHANCE[kind], c[1], c[2], c[3]) end
end

-- the tools a recipe needs, red if you do not have them: name, have, name, have...
local function Tools(i)
    local f = getglobal(A().tools)
    if not f then return nil end
    local list = { f(i) }
    local out = {}
    local k = 1
    while list[k] do
        local name, have = list[k], list[k + 1]
        if have then tinsert(out, name) else tinsert(out, "|cff9e0f0a" .. name .. "|r") end
        k = k + 2
    end
    if tgetn(out) == 0 then return nil end
    return table.concat(out, ", ")
end

local function RecipeDetail(q)
    local i = q.index
    local a = A()
    local made = ""
    if T.mode == "trade" and GetTradeSkillNumMade then
        local lo, hi = GetTradeSkillNumMade(i)
        if hi and hi > 1 then made = (lo == hi) and tostring(lo) or (lo .. "-" .. hi) end
    end
    local cooldown
    if T.mode == "trade" and GetTradeSkillCooldown then
        local cd = GetTradeSkillCooldown(i)
        if cd and cd > 0 then cooldown = "Ready again in " .. SecondsToTime(cd) end
    end
    local kind = q.kind or "trivial"
    -- 1.2: the dot before the name, and a line of talk under it (Lines.lua)
    AL.Icon({ size = 40, texture = call(a.icon, i), count = made, text = q.text, style = "Title",
        dot = AL.DOT[kind] or AL.DOT.trivial,
        sub = AL.RecipeLine and AL.RecipeLine((call(a.line)), q.text) or nil, subStyle = "Talk",
        tip = function()
            if T.mode == "craft" then GameTooltip:SetCraftSpell(i) else GameTooltip:SetTradeSkillItem(i) end
            ChanceLine(kind)
        end,
        link = function() return call(a.link, i) end }, 0)
    AL.Rule()
    if cooldown then AL.Add("Meta", cooldown, 6, INK.red[1], INK.red[2], INK.red[3]) end
    local tools = Tools(i)
    if tools then AL.Add("Meta", "Requires: " .. tools, 8) end
    local desc = call(a.desc, i)
    if desc and desc ~= "" then AL.Add("Text", desc, 8) end

    AL.Heading("Reagents")
    local nr = call(a.nreag, i) or 0
    local missing = 0
    for r = 1, nr do
        local name, tex, need, have = call(a.reag, i, r)
        if name then
            local enough = (have or 0) >= (need or 0)
            if not enough then missing = missing + 1 end
            local rr = r
            AL.Icon({ size = 28, texture = tex, count = (need and need > 1) and need or "",
                text = name, dim = not enough,
                r = enough and 0.10 or INK.red[1], g = enough and 0.07 or INK.red[2], b = enough and 0.03 or INK.red[3],
                sub = "You have " .. (have or 0) .. " of " .. (need or 0) .. (enough and "" or (", " .. ((need or 0) - (have or 0)) .. " more needed")),
                tip = function()
                    if T.mode == "craft" then GameTooltip:SetCraftItem(i, rr) else GameTooltip:SetTradeSkillItem(i, rr) end
                end,
                link = function() return call(a.rlink, i, rr) end }, 4)
        end
    end
    if nr == 0 then AL.Add("Meta", "Nothing but your skill.", 4) end
    if q.num > 0 then
        AL.Add("Text", "You have enough for " .. q.num .. ".", 10, INK.good[1], INK.good[2], INK.good[3])
    elseif missing > 0 then
        AL.Add("Text", "You lack what it needs.", 10, INK.red[1], INK.red[2], INK.red[3])
    end
end

-- ------------------------------------------------------------
-- the page
-- ------------------------------------------------------------

local page = {}
AL.pages[TAB] = page

function page.IsSpread() return T.mode == nil end
page.DrawSpread = function(show) T.DrawSpread(show) end

function page.Items(words)
    page.autoSelect = T.mode ~= nil
    if T.mode then return RecipeItems(words) end
    return OverviewItems(words)
end

function page.Header()
    if T.mode then
        local name, rank, maxRank = call(A().line)
        return name or "Trade", Mastery(maxRank) .. " " .. (name or ""),
            (T.count or 0) .. ((T.count == 1) and " recipe" or " recipes")
    end
    local n = tgetn(YourTrades())
    return "Professions", "Your trades, and the spells that open them", n .. (n == 1 and " trade" or " trades")
end

-- the frame's name, the picture in the ring, the heading's icon, the rank on the band
function page.Look()
    if T.mode then
        local name, rank, maxRank = call(A().line)
        local pic, round = Round(name)
        return { title = name, portrait = pic, round = round, rank = rank or 0, max = maxRank or 0 }
    end
    return { title = "Professions", portrait = F.TEX .. "portrait-book", round = false }
end

function page.Intro()
    if T.mode then
        AL.Title((call(A().line)) or "Recipes")
        AL.Add("Text", "No recipe is shown. Clear the search, or the filters, to see them all.", 8)
        return
    end
    AL.Title("Your Trades")
    local list = YourTrades()
    if tgetn(list) == 0 then
        AL.Add("Text", "You have learned no trade yet. Trainers in every city teach them, and anyone may learn"
            .. " Cooking, First Aid and Fishing besides two others.", 8)
    else
        AL.Add("Text", "Choose one on the left to read about it, then open its pages to see its recipes.", 8)
    end
    AL.Add("Meta", "Opening a trade from your spellbook opens it here too.", 8)
end

function page.Detail(q)
    if q.trade then OverviewDetail(q) else RecipeDetail(q) end
end

function page.Select(q)
    if T.mode and q.index then call(A().pick, q.index) end
end

function page.RowTip(q)
    if T.mode and q.index then
        if T.mode == "craft" then GameTooltip:SetCraftSpell(q.index) else GameTooltip:SetTradeSkillItem(q.index) end
        ChanceLine(q.kind)
        return true
    end
    return false
end

-- Shift-click a recipe: its link in chat
function page.RowClick(q, button)
    if T.mode and q.index and button == "LeftButton" and IsShiftKeyDown() then
        local link = call(A().link, q.index)
        if link and ChatFrameEditBox and ChatFrameEditBox:IsVisible() then ChatFrameEditBox:Insert(link) end
        return true
    end
    return false
end

function page.HasFilter() return T.mode ~= nil end

function page.FilterMenu()
    if not T.mode then return end
    local f = Filters()
    local function add(text, key)
        local info = {}
        info.text = text
        info.checked = f[key] and 1 or nil
        info.keepShownOnClick = 1
        info.func = function()
            f[key] = not f[key]
            AL.ResetScroll()
            AL.Refresh()
        end
        UIDropDownMenu_AddButton(info)
    end
    add("I have the reagents", "haveMats")
    add("It still teaches me", "skillUps")
end

function page.Buttons(q)
    if not T.mode then return end   -- the banners have their own buttons
    if T.mode == "craft" then
        AL.SetButton(1, "Enchant", q and q.num > 0)
    else
        AL.ShowCount()
        AL.SetButton(2, "Create", q and q.num > 0)
        AL.SetButton(3, "Create All", q and q.num > 1)
    end
    AL.SetButton(4, "Your Trades", true)
end

function page.Click(i, q)
    if not T.mode then
        if i == 1 and q and q.trade then T.OpenTrade(q.trade.name) end
        return
    end
    if i == 4 then
        T.Close()
        AL.ui.sel = nil
        AL.ResetScroll()
        AL.Refresh()
        return
    end
    if not q or not q.index then return end
    if T.mode == "craft" then
        if i == 1 then DoCraft(q.index) end
    elseif i == 2 then
        DoTradeSkill(q.index, AL.Count())
    elseif i == 3 then
        DoTradeSkill(q.index, q.num)
    end
end

-- leaving the tab (or closing the book) ends the open trade, as Blizzard's window does
function page.Leave()
    T.Close()
end

function page.Enter() end

-- ------------------------------------------------------------
-- taking the place of Blizzard's windows
-- ------------------------------------------------------------

function T.Close()
    local mode = T.mode
    T.mode = nil
    if mode then call(API[mode].close) end
end

local function Opened(mode)
    T.mode = mode
    local a = API[mode]
    -- every heading open (the ledger folds them itself), and no filter of Blizzard's window
    call(a.expand, 0)
    if mode == "trade" then
        if SetTradeSkillSubClassFilter then SetTradeSkillSubClassFilter(0, 1, 1) end
        if SetTradeSkillInvSlotFilter then SetTradeSkillInvSlotFilter(0, 1, 1) end
    end
    AL.ui.sel = nil
    if AL.W:IsShown() and AL.ui.tab == TAB then
        AL.ui.quiet = true
        AL.ui.search:SetText("")
        AL.ui.quiet = false
        AL.ResetScroll()
        AL.Refresh()
    else
        AL.Open(TAB)
    end
end

local function Closed(mode)
    if T.mode ~= mode then return end
    T.mode = nil
    AL.ui.sel = nil
    AL.Changed(TAB)
end

local orig = {}
local function Classic() return AL.Settings().classic end

local function HookTrade()
    if orig.tradeShow or not TradeSkillFrame_Show then return end
    orig.tradeShow, orig.tradeHide = TradeSkillFrame_Show, TradeSkillFrame_Hide
    TradeSkillFrame_Show = function()
        if Classic() then return orig.tradeShow() end
        Opened("trade")
    end
    TradeSkillFrame_Hide = function()
        if Classic() or T.mode ~= "trade" then
            if orig.tradeHide then return orig.tradeHide() end
            return
        end
        Closed("trade")
    end
end

local function HookCraft()
    if orig.craftShow or not CraftFrame_Show then return end
    orig.craftShow, orig.craftHide = CraftFrame_Show, CraftFrame_Hide
    CraftFrame_Show = function()
        -- Enchanting has a trade line; the hunter's Beast Training has none and stays Blizzard's
        if Classic() or not (GetCraftDisplaySkillLine and GetCraftDisplaySkillLine()) then
            return orig.craftShow()
        end
        Opened("craft")
    end
    CraftFrame_Hide = function()
        if Classic() or T.mode ~= "craft" then
            if orig.craftHide then return orig.craftHide() end
            return
        end
        Closed("craft")
    end
end

-- Blizzard's trade windows load on demand, just before they are shown: take their place
-- right after they load (and on ADDON_LOADED too, in case another addon loaded them)
local function WrapLoad(name, after)
    local base = getglobal(name)
    if not base then return end
    setglobal(name, function()
        base()
        after()
    end)
end
WrapLoad("TradeSkillFrame_LoadUI", function() HookTrade() end)
WrapLoad("CraftFrame_LoadUI", function() HookCraft() end)

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_LOGIN")
ev:RegisterEvent("TRADE_SKILL_UPDATE")
ev:RegisterEvent("CRAFT_UPDATE")
ev:RegisterEvent("SKILL_LINES_CHANGED")
ev:RegisterEvent("BAG_UPDATE")
local bagT
ev:SetScript("OnEvent", function()
    if event == "ADDON_LOADED" then
        if arg1 == "Blizzard_TradeSkillUI" then HookTrade()
        elseif arg1 == "Blizzard_CraftUI" then HookCraft() end
    elseif event == "PLAYER_LOGIN" then
        HookTrade()
        HookCraft()
    elseif event == "BAG_UPDATE" then
        -- many at once while crafting: once, a moment later
        if T.mode then
            bagT = 0.3
            this:Show()
        end
    else
        AL.Changed(TAB)
    end
end)
ev:SetScript("OnUpdate", function()
    if not bagT then this:Hide() return end
    bagT = bagT - (arg1 or 0)
    if bagT <= 0 then
        bagT = nil
        AL.Changed(TAB)
    end
end)
