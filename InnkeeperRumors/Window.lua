--[[
    Innkeeper Rumors - the window (3.0)

    3.0: the book wears Folio's look, the same as the Artisan's Ledger: a dark metal frame
    with a portrait ring and a red close button, tabs hanging under it, and inside an open
    spellbook: a wood band (search, filter, counts), two parchment pages, a ribbon in the fold.

    One open book in the middle of the screen for everything: the rumors innkeepers tell, the
    quests you carry (it takes the place of Blizzard's quest log, the L key opens it), and the
    journal of quests you finished. The list is written on the left leaf, the quest text on
    the right one, in dark ink without shadows. Ctrl + mouse wheel makes the book bigger or
    smaller. No texture is stretched out of shape.

    The Quests tab does what Blizzard's quest log does: zone headers, level colours, timers,
    objectives, description, rewards (with item tooltips, links and the dressing room),
    who in the party has the quest, Share and Abandon. On top of that: where the next step is,
    turning with your character, pinning to the tracker and AI_VoiceOver's voices.

    Written for World of Warcraft 1.12.1 (Lua 5.0).
--]]

local IR = InnkeeperRumors
if not IR or not IR.api then return end
local A = IR.api

local tinsert, tgetn, tsort = table.insert, table.getn, table.sort
local sfind, slower, ssub, slen, sgsub, sformat = string.find, string.lower, string.sub, string.len, string.gsub, string.format
local mmax, mmin, mfloor, mmod, mabs = math.max, math.min, math.floor, math.mod, math.abs

local F = Folio
if not F then return end
local FONT = "Fonts\\FRIZQT__.TTF"
local MORPH = "Fonts\\MORPHEUS.TTF"
-- 3.0: Folio's book. The list is written on the left page, the text of what you chose on the
-- right one; the search, the filter and the counts sit on the wood band above them.
local W_W, W_H = 1000, 560
local LIST_X, LIST_Y, LIST_W = 34, -66, 404        -- on the left page
local ROW_H = 19
local ROWS = 19
local LIST_H = ROWS * ROW_H
local TEXT_X, TEXT_Y, PAGE_W, PAGE_H = 40, -24, 412, 412   -- on the right page
local TEXT_W = PAGE_W - 14
local VO_PLAY = "Interface\\AddOns\\AI_VoiceOver\\Textures\\QuestLogPlayButton"
local VO_STOP = "Interface\\AddOns\\AI_VoiceOver\\Textures\\QuestLogStopButton"
local TAB_QUESTS, TAB_RUMORS, TAB_JOURNAL, TAB_DIARY = 1, 2, 3, 4
local TAB_NAMES = { quests = 1, rumors = 2, journal = 3, adventure = 4, diary = 4 }
-- 2.9: the Adventurer's Journal is the book's fourth tab, when it is installed (it loads first)
local DIARY = AdventurersJournal_DayInfo and AdventurersJournal_DayText and AdventurersJournal_NumDays and true or false
local HIDDEN_KEY = "h:hidden"

local function Settings()
    local db = A.GetDB()
    if type(db.window) ~= "table" then db.window = {} end
    local s = db.window
    if type(s.collapsed) ~= "table" then s.collapsed = {} end
    return s
end

-- shared by all your characters: what quests were seen to pay
local function Lore()
    if type(InnkeeperRumors_Lore) ~= "table" then InnkeeperRumors_Lore = {} end
    local l = InnkeeperRumors_Lore
    if type(l.rewards) ~= "table" then l.rewards = {} end
    return l
end

-- an item as text: its link, else [its name]; nil while the game has not loaded the item (its name is empty
-- then), so no "[]" is kept
local function ItemText(link, name)
    if link and link ~= "" then return link end
    if name and name ~= "" then return "[" .. name .. "]" end
    return nil
end

-- the items of a kept list that have a name (3.0.2 and before kept "[]" for an item not loaded yet)
local function Named(list)
    local out = {}
    for i = 1, tgetn(list or {}) do
        local t = list[i]
        if type(t) == "string" and t ~= "" and not sfind(t, "^%[%]") then tinsert(out, t) end
    end
    return out
end

-- what a quest pays, for all your characters; a list that names fewer items than the one kept (items the game had
-- not loaded yet) does not replace it
local function StoreRewards(qid, rec)
    local old = Lore().rewards[qid]
    if type(old) == "table" then
        if tgetn(rec.c) < tgetn(Named(old.c)) then rec.c = old.c end
        if tgetn(rec.r) < tgetn(Named(old.r)) then rec.r = old.r end
        if rec.s == nil then rec.s = old.s end
    end
    Lore().rewards[qid] = rec
end

-- where you first heard of a quest you took: [title] = { who, zone, time }
local function Origins()
    local db = A.GetDB()
    if type(db.origin) ~= "table" then db.origin = {} end
    return db.origin
end

-- ============================================================
-- TEXT
-- ============================================================

-- quest text tokens, with $B as a line break for the parchment
local function Tokens(s)
    if type(s) ~= "string" or s == "" then return nil end
    local sex = UnitSex and UnitSex("player")
    local female = (sex == 3) or (sex == 1)
    s = sgsub(s, "%$[Gg]%s*([^:;]*):([^;]*);", female and "%2" or "%1")
    s = sgsub(s, "%$[Bb]", "\n")
    s = sgsub(s, "%$[Nn]", UnitName("player") or "")
    s = sgsub(s, "%$[Cc]", slower(UnitClass("player") or ""))
    s = sgsub(s, "%$[Rr]", UnitRace("player") or "")
    s = sgsub(s, "\n\n\n+", "\n\n")
    return s
end

local VERBS = {}
for w in string.gfind("bring collect kill slay gather find speak deliver take travel obtain recover retrieve "
    .. "get destroy go seek investigate use search escort protect defeat hunt explore venture acquire fetch "
    .. "discover read give place free rescue look burn clear help aid assist cleanse put check inspect make "
    .. "craft cook capture learn visit meet talk scout locate fight", "%a+") do
    VERBS[w] = true
end

-- 3.2: small numbers in words ("kill seven Young Nightsabers"), as people say them
local NUMWORDS = { "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve" }
local function Spoken(o)
    o = sgsub(" " .. o .. " ", " (%d+) ", function(d)
        local n = tonumber(d)
        if n and NUMWORDS[n] then return " " .. NUMWORDS[n] .. " " end
        return " " .. d .. " "
    end)
    return ssub(o, 2, -2)
end
-- 3.2: an objective written to the reader ("use your Bundle of Seeds", "who you will find") does not
-- read well in someone else's mouth: such a task is left unsaid
local function ToReader(o)
    local w = slower(" " .. o .. " ")
    return sfind(w, "[^%a]you[^%a]") or sfind(w, "[^%a]your[^%a]") or sfind(w, "[^%a]yours[^%a]")
        or sfind(w, "[^%a]yourself[^%a]") or sfind(w, "[^%a]you'")
end

-- "kill 7 Young Nightsabers", from the quest's objective text
local function Task(qid)
    local loc = qid and A.QuestLoc(qid)
    local o = loc and Tokens(loc["O"])
    if not o then return nil end
    o = sgsub(o, "%s+", " ")
    local cut = sfind(o, "[%.!?;:]")
    if cut then o = ssub(o, 1, cut - 1) end
    local stops = { ", then ", " and then ", " and return", " and report", ", and return", " then return" }
    for i = 1, tgetn(stops) do
        local p = sfind(o, stops[i], 1, true)
        if p then o = ssub(o, 1, p - 1) end
    end
    o = sgsub(o, "^%s+", "")
    o = sgsub(o, "[%s,]+$", "")
    local _, _, first = sfind(o, "^(%a+)")
    if not first or not VERBS[slower(first)] or slen(o) > 110 or ToReader(o) then return nil end
    return Spoken(slower(ssub(o, 1, 1)) .. ssub(o, 2))
end

-- 3.2: more ways of saying it, so a board of rumors does not read like a list (one is picked by the
-- quest, so a rumor is always told the same way)
local SAY_TASK = {
    "Word is that %s in %s is looking for someone to %s.",
    "%s has been asking around %s for a capable hand. Something about needing someone to %s.",
    "If it's work you're after, look for %s in %s. They need someone to %s.",
    "%s, over in %s? Mentioned needing someone to %s. I'd ask for half up front.",
    "You didn't hear it from me, but %s in %s wants someone to %s.",
    "There's talk that %s in %s needs someone willing to %s.",
}
local SAY_PLAIN = {
    "Word is that %s in %s could use a capable hand.",
    "%s has been asking around %s for help. Best ask them yourself.",
    "If it's work you're after, %s in %s might have some.",
    "%s in %s had a worried look last I saw them. Could be work in it for you.",
    "Go and see %s in %s. Something's troubling them, and they won't say what over a drink.",
    "%s, in %s, was asking after adventurers. That's all I know.",
}
local SAY_NOTICE_TASK = {
    "There's a notice, %s, in %s. Someone wants help to %s.",
    "Somebody nailed up a notice, %s, in %s. They need someone to %s.",
}
local SAY_NOTICE = {
    "There's a notice, %s, in %s. Worth a look.",
    "Somebody nailed up a notice, %s, in %s. Go and read it yourself.",
}

-- what the innkeeper said about it
local function Voice(q)
    local place = q.sub or q.zoneName or "these parts"
    local who = q.npc or "Someone"
    local task = Task(q.qid)
    local pick = mmod(q.qid or 0, tgetn(SAY_TASK)) + 1
    if q.startKind == "object" then
        if task then return sformat(SAY_NOTICE_TASK[mmod(q.qid or 0, 2) + 1], who, place, task) end
        return sformat(SAY_NOTICE[mmod(q.qid or 0, 2) + 1], who, place)
    elseif q.startKind == "item_drop" then
        return sformat("They say %s carries %s around %s, and that there is a tale behind it.",
            who, q.itemName or "something odd", place)
    elseif q.startKind == "item_container" then
        return sformat("They say %s can be found in %s around %s, and that there is a tale behind it.",
            q.itemName or "something odd", who, place)
    end
    if task then return sformat(SAY_TASK[pick], who, place, task) end
    return sformat(SAY_PLAIN[pick], who, place)
end

local function MoneyWords(c)
    c = mfloor(c or 0)
    local g, s, k = mfloor(c / 10000), mmod(mfloor(c / 100), 100), mmod(c, 100)
    local parts = {}
    if g > 0 then tinsert(parts, g .. " gold") end
    if s > 0 then tinsert(parts, s .. " silver") end
    if k > 0 then tinsert(parts, k .. " copper") end
    if tgetn(parts) == 0 then return nil end
    return table.concat(parts, " ")   -- "1 gold 20 silver", one item in a list
end

-- "a, b or c" / "a, b and c"
local function ListWords(list, word)
    local n = tgetn(list)
    if n == 0 then return nil end
    if n == 1 then return list[1] end
    local out = list[1]
    for i = 2, n - 1 do out = out .. ", " .. list[i] end
    return out .. " " .. word .. " " .. list[n]
end

local function Money(c)
    c = mfloor(c or 0)
    local g, s, k = mfloor(c / 10000), mmod(mfloor(c / 100), 100), mmod(c, 100)
    local parts = {}
    if g > 0 then tinsert(parts, "|cff7a5a00" .. g .. "g|r") end
    if s > 0 then tinsert(parts, "|cff4a4a4a" .. s .. "s|r") end
    if k > 0 or tgetn(parts) == 0 then tinsert(parts, "|cff7a3a10" .. k .. "c|r") end
    return table.concat(parts, " ")
end

-- ============================================================
-- AI_VoiceOver
-- ============================================================

local function VO()
    local v = VoiceOver
    if type(v) == "table" and type(v.DataModules) == "table" and type(v.SoundQueue) == "table"
        and type(v.Enums) == "table" and type(v.Enums.SoundEvent) == "table" then
        return v
    end
    return nil
end

local voSounds = {}   -- [qid .. ":" .. event] = soundData while it plays

-- the voice line for a quest, or nil when AI_VoiceOver has none; only for quests you carry
-- (you have met the one who gave them), never for rumors or the journal
local function VoiceEvent(qid, kind)
    if kind ~= "taken" then return nil end
    local v = VO()
    if not v or not qid then return nil end
    local events = v.Enums.SoundEvent
    local order = kind == "journal" and { events.QuestComplete, events.QuestAccept } or { events.QuestAccept }
    for i = 1, tgetn(order) do
        local ev = order[i]
        if ev then
            local ok, has = pcall(v.DataModules.PrepareSound, v.DataModules, { event = ev, questID = qid })
            if ok and has then return ev end
        end
    end
    return nil
end

local function VoicePlaying(qid, ev)
    local v = VO()
    local sd = voSounds[(qid or 0) .. ":" .. (ev or 0)]
    if not v or not sd then return false end
    local ok, res = pcall(v.SoundQueue.Contains, v.SoundQueue, sd)
    return ok and res and true or false
end

local RefreshVoiceButtons

local function PlayVoice(q, ev)
    local v = VO()
    if not v or not q.qid or not ev then return end
    local key = q.qid .. ":" .. ev
    if VoicePlaying(q.qid, ev) then
        pcall(v.SoundQueue.RemoveSoundFromQueue, v.SoundQueue, voSounds[key])
        voSounds[key] = nil
        RefreshVoiceButtons()
        return
    end
    local name, guid = q.npc
    local ok, typ, id = pcall(v.DataModules.GetQuestLogQuestGiverTypeAndID, v.DataModules, q.qid)
    if ok and id then
        local ok2, n = pcall(v.DataModules.GetObjectName, v.DataModules, typ, id)
        if ok2 and n then name = n end
        if v.Enums.GUID and v.Utils and v.Utils.MakeGUID then
            local ok3, can = pcall(v.Enums.GUID.CanHaveID, v.Enums.GUID, typ)
            if ok3 and can then
                local ok4, g = pcall(v.Utils.MakeGUID, v.Utils, typ, id)
                if ok4 then guid = g end
            end
        end
    end
    local sd = { event = ev, questID = q.qid, name = name or "Unknown Name", title = q.title, unitGUID = guid }
    sd.stopCallback = function()
        voSounds[key] = nil
        RefreshVoiceButtons()
    end
    voSounds[key] = sd
    pcall(v.SoundQueue.AddSoundToQueue, v.SoundQueue, sd)
    RefreshVoiceButtons()
end

-- ============================================================
-- THE WINDOW
-- ============================================================

-- on the DIALOG layer: WIIIUI puts chat frames there; stay above them, like the board
local W = F.Window("InnkeeperRumorsWindow", { width = W_W, height = W_H, title = "Quest Log",
    portrait = F.TEX .. "portrait-questlog" })
W:EnableMouseWheel(true)
W:RegisterForDrag("LeftButton")
tinsert(UISpecialFrames, "InnkeeperRumorsWindow")
W:SetScript("OnDragStart", function() this:StartMoving() end)
W:SetScript("OnDragStop", function()
    this:StopMovingOrSizing()
    local point, _, relPoint, x, y = this:GetPoint(1)
    if point then
        local s = Settings()
        s.point, s.relPoint, s.x, s.y = point, relPoint, x, y
    end
end)

-- ------------------------------------------------------------
-- ink: every text on the pages is set here, in the game's own fonts, without shadows
-- ------------------------------------------------------------

local STYLE = {
    PageTitle            = { MORPH, 20, 0.22, 0.12, 0.02 },  -- the title of the left leaf
    QuestTitleFont       = { MORPH, 18, 0.20, 0.11, 0.02 },  -- the title on the right leaf
    Heading              = { MORPH, 16, 0.27, 0.15, 0.04 },
    QuestFont            = { FONT, 13, 0.10, 0.07, 0.03 },   -- what you read
    QuestFontNormalSmall = { FONT, 12, 0.30, 0.20, 0.09 },   -- who, where, when
    Row                  = { FONT, 13, 0.18, 0.11, 0.03 },
    Tag                  = { FONT, 11, 0.30, 0.21, 0.10 },
    Meta                 = { FONT, 12, 0.30, 0.20, 0.09 },
}

local function Pen(fs, name)
    local st = STYLE[name] or STYLE.QuestFont
    fs:SetFontObject(GameFontBlack)   -- something to fall back on
    fs:SetFont(st[1], st[2])
    if fs.SetShadowOffset then fs:SetShadowOffset(0, 0) end
    fs:SetTextColor(st[3], st[4], st[5])
end

-- ------------------------------------------------------------
-- the book
-- ------------------------------------------------------------

local BOOK = F.Book(W)
local LP, RP = BOOK.left, BOOK.right
local HALF = BOOK.half

-- the heading of the left page: an icon, the name, the curled rule under it
LP.title = F.Heading(LP, LIST_W + 10, 20, nil, "InnkeeperRumorsWindowHeading")
LP.title:SetPoint("TOPLEFT", LP, "TOPLEFT", LIST_X - 4, -10)

-- 3.0: thin scroll bars
local function Track(scroll)
    F.SkinScroll(scroll, true)
end

local ui = { tab = TAB_QUESTS }
local rows = {}
local listScroll, detailScroll, detailChild
local blocks, nBlocks = {}, 0
local itemButtons = {}
local Refresh, UpdateList, ShowDetail, UpdateHeader

-- ------------------------------------------------------------
-- the detail text on the parchment
-- ------------------------------------------------------------

local rules, nRules = {}, 0

local function ClearDetail()
    for i = 1, nBlocks do blocks[i]:Hide() end
    nBlocks = 0
    for i = 1, nRules do rules[i]:Hide() end
    nRules = 0
    for i = 1, tgetn(itemButtons) do itemButtons[i]:Hide() end
    ui.nItems = 0
    ui.chain = {}
    ui.live, ui.liveTo, ui.liveQuest = nil, nil, nil
    ui.pairOpen = nil
    if ui.rule then ui.rule:Hide() end
end

-- the next region under the last one
local function Chain(region, gap, x)
    local chain = ui.chain
    region:ClearAllPoints()
    local last = chain[tgetn(chain)]
    if last then
        region:SetPoint("TOPLEFT", last, "BOTTOMLEFT", x or 0, -(gap or 4))
    else
        region:SetPoint("TOPLEFT", detailChild, "TOPLEFT", 6 + (x or 0), -6)
    end
    tinsert(chain, region)
    ui.pairOpen = nil
end

-- one paragraph; font is the name of a font object
local function Add(font, text, gap, r, g, b)
    if not text or text == "" then return nil end
    nBlocks = nBlocks + 1
    local fs = blocks[nBlocks]
    if not fs then
        fs = detailChild:CreateFontString(nil, "ARTWORK")
        fs:SetJustifyH("LEFT")
        blocks[nBlocks] = fs
    end
    Pen(fs, font)
    fs:SetWidth(TEXT_W)
    Chain(fs, gap)
    fs:SetText(text)
    if r then fs:SetTextColor(r, g, b) end
    fs:Show()
    return fs
end

local function Heading(text) return Add("Heading", text, 12) end

-- the title of the page, with the curled rule under it
local function Rule()
    nRules = nRules + 1
    local r = rules[nRules]
    if not r then
        r = F.Rule(detailChild)
        rules[nRules] = r
    end
    r:SetWidth(TEXT_W)
    Chain(r, 3)
    r:Show()
end

local function Title(text)
    local fs = Add("QuestTitleFont", text)
    if fs then Rule() end
    return fs
end

-- a reward: Blizzard's own quest log reward button, two to a row
local function Item(kind, rewardType, index, name, texture, count, usable)
    ui.nItems = ui.nItems + 1
    local n = ui.nItems
    local b = itemButtons[n]
    if not b then
        b = CreateFrame("Button", "InnkeeperRumorsWindowItem" .. n, detailChild, "QuestLogRewardItemTemplate")
        itemButtons[n] = b
    end
    b.type, b.rewardType = kind, rewardType
    b:SetID(index)
    local bn = b:GetName()
    -- 3.0: Folio's plate behind the name, in place of Blizzard's
    if not b.folio then
        b.folio = true
        local plate = getglobal(bn .. "NameFrame")
        local icon0 = getglobal(bn .. "IconTexture")
        if plate and icon0 then
            F.Cut(plate, "prof-parts", 256, 128, 1, 19, 108, 41)
            plate:ClearAllPoints()
            plate:SetPoint("LEFT", icon0, "RIGHT", -2, 0)
            plate:SetWidth(108)
            plate:SetHeight(37)
            local label0 = getglobal(bn .. "Name")
            if label0 then
                label0:ClearAllPoints()
                label0:SetPoint("LEFT", plate, "LEFT", 8, 0)
                label0:SetWidth(96)
            end
        end
    end
    local icon = getglobal(bn .. "IconTexture")
    if icon then
        icon:SetTexture(texture)
        if usable == nil or usable then icon:SetVertexColor(1, 1, 1) else icon:SetVertexColor(0.9, 0, 0) end
    end
    local label = getglobal(bn .. "Name")
    if label then label:SetText(name or "") end
    local num = getglobal(bn .. "Count")
    if num then
        if count and count > 1 then num:SetText(count) num:Show() else num:Hide() end
    end
    if ui.pairOpen then
        b:ClearAllPoints()
        b:SetPoint("LEFT", ui.pairOpen, "RIGHT", 2, 0)
        ui.pairOpen = nil
    else
        Chain(b, 4)
        ui.pairOpen = b
    end
    b:Show()
    return b
end

local function FinishDetail(scrollTop)
    local h = 16
    local chain = ui.chain
    for i = 1, tgetn(chain) do h = h + (chain[i]:GetHeight() or 0) + 6 end
    detailChild:SetHeight(mmax(h, 50))
    if detailScroll.UpdateScrollChildRect then detailScroll:UpdateScrollChildRect() end
    if scrollTop then
        detailScroll:SetVerticalScroll(0)
        local bar = getglobal(detailScroll:GetName() .. "ScrollBar")
        if bar then bar:SetValue(0) end
    end
end

-- ------------------------------------------------------------
-- what is listed
-- ------------------------------------------------------------

local function SearchWords()
    local words = {}
    local text = ui.search and ui.search:GetText() or ""
    for w in string.gfind(slower(text), "%S+") do tinsert(words, w) end
    return words
end

local function KeyOf(q)
    if not q then return nil end
    if q.isHeader then return q.ckey end
    if q.row == "taken" then return "taken:" .. (q.title or "?") end
    return (q.row or "?") .. ":" .. (q.qid or q.key or q.title or "?")
end

local function Collapsed(key)
    return not ui.searching and Settings().collapsed[key] and true or false
end

local function RumorItems(words)
    local s = Settings()
    local db = A.GetDB()
    local lists = A.BuildLists()
    local items, hidden = {}, {}
    local src = lists[1]
    for i = 1, tgetn(src) do
        if A.Matches(src[i], words) then tinsert(items, src[i]) end
    end
    A.SortRumors(items, db.sort or "level")
    ui.counts = { tgetn(src), tgetn(lists[4]) }
    if s.showHidden then
        for i = 1, tgetn(lists[4]) do
            if A.Matches(lists[4][i], words) then tinsert(hidden, lists[4][i]) end
        end
        if tgetn(hidden) > 0 then
            A.SortRumors(hidden, "name")
            tinsert(items, { isHeader = true, header = "Hidden rumors", count = tgetn(hidden), ckey = HIDDEN_KEY })
            if not Collapsed(HIDDEN_KEY) then
                for i = 1, tgetn(hidden) do tinsert(items, hidden[i]) end
            end
        end
    end
    return items
end

-- the quests you carry, under their zone headers as in Blizzard's quest log
local function QuestItems(words)
    local log = IR.log or A.QuestLogSnapshot()
    IR.log = log
    local groups, order = {}, {}
    local ready = 0
    for i = 1, tgetn(log.list) do
        local e = log.list[i]
        if e.complete then ready = ready + 1 end
        if A.Matches(e, words) then
            local h = e.header or "Other"
            if not groups[h] then
                groups[h] = {}
                tinsert(order, h)
            end
            tinsert(groups[h], e)
        end
    end
    local items = {}
    for i = 1, tgetn(order) do
        local h = order[i]
        local key = "q:" .. h
        tinsert(items, { isHeader = true, header = h, count = tgetn(groups[h]), ckey = key })
        if not Collapsed(key) then
            for j = 1, tgetn(groups[h]) do tinsert(items, groups[h][j]) end
        end
    end
    local _, numQuests = GetNumQuestLogEntries()
    ui.counts = { numQuests or tgetn(log.list), ready }
    return items
end

-- journal entries under the zone they came from, the most recent zone first
local function JournalItems(words)
    local lists = A.BuildLists()
    local all = lists[3]
    local byZone, zones = {}, {}
    local shown = 0
    for i = 1, tgetn(all) do
        local q = all[i]
        if A.Matches(q, words) then
            local z = q.zoneName or "Elsewhere"
            if not byZone[z] then
                byZone[z] = { name = z, list = {}, newest = 0 }
                tinsert(zones, byZone[z])
            end
            tinsert(byZone[z].list, q)
            if (q.time or 0) > byZone[z].newest then byZone[z].newest = q.time or 0 end
            shown = shown + 1
        end
    end
    tsort(zones, function(a, b)
        if a.newest ~= b.newest then return a.newest > b.newest end
        return a.name < b.name
    end)
    ui.counts = { tgetn(all), shown }
    local items = {}
    for i = 1, tgetn(zones) do
        local z = zones[i]
        A.SortByTime(z.list)
        local key = "j:" .. z.name
        tinsert(items, { isHeader = true, header = z.name, count = tgetn(z.list), ckey = key })
        if not Collapsed(key) then
            for j = 1, tgetn(z.list) do tinsert(items, z.list[j]) end
        end
    end
    return items
end

-- the Adventurer's Journal: one row a day, the newest first; the search reads the pages too
local function DiaryItems(words)
    local items = {}
    local n = DIARY and AdventurersJournal_NumDays() or 0
    local searching = tgetn(words) > 0
    for i = n, 1, -1 do
        local title, t, zone, lvl = AdventurersJournal_DayInfo(i)
        if title then
            local q = { row = "day", key = i, title = title, time = t, zoneName = zone, lvl = lvl }
            local ok = true
            if searching then
                local meta, story = AdventurersJournal_DayText(i)
                local hay = slower(title .. " " .. (meta or "") .. " " .. (story or ""))
                for w = 1, tgetn(words) do
                    if not sfind(hay, words[w], 1, true) then ok = false end
                end
            end
            if ok then tinsert(items, q) end
        end
    end
    ui.counts = { n, tgetn(items) }
    return items
end

-- ------------------------------------------------------------
-- live distance: the rows of rumors in this zone, and the parchment
-- ------------------------------------------------------------

local here = {}   -- player position: x, y, zoneID

local function ReadPosition()
    if not A.FastPos then return false end
    local x, y, zone = A.FastPos()
    if not x then return false end
    local m = A.BuildIndex()
    local zid = m and m.zoneIDByName and m.zoneIDByName[zone]
    local moved = here.zid ~= zid or not here.x or mabs(here.x - x) + mabs(here.y - y) > 0.005
    here.x, here.y, here.zid = x, y, zid
    return moved
end

local function RowDistance(q)
    if not q.zoneID or not q.x then return nil end
    if here.zid ~= q.zoneID or not here.x then return q.zoneName end
    local d = A.Offset(q.zoneID, here.x, here.y, q.x, q.y)
    if not d then return nil end
    if d < 25 then return "here" end
    local step = d >= 300 and 50 or 10
    return (mfloor(d / step + 0.5) * step) .. " yd"
end

local function UpdateLive(force)
    if not ui.live then return end
    local text
    if ui.liveQuest then
        local e = ui.liveQuest
        if IR.trackerHint and not e.failed then
            local where, what = IR.trackerHint(e)
            if where then
                text = (e.complete and "Turn in: " or "Next: ") .. where .. (what and ("  -  " .. what) or "")
            end
        end
    elseif ui.liveTo and IR.trackerWhereTo then
        local where = IR.trackerWhereTo(ui.liveTo[1], ui.liveTo[2], ui.liveTo[3])
        if where then text = "From here: " .. where end
    end
    text = text or " "
    if force or text ~= ui.liveText then
        ui.liveText = text
        ui.live:SetText(text)
    end
end

-- ------------------------------------------------------------
-- rows
-- ------------------------------------------------------------

-- the quest colours of the game, darkened to read as ink on parchment
local function Ink(lvl)
    local d = (lvl or 0) - (UnitLevel("player") or 0)
    if d >= 5 then return 0.62, 0.05, 0.02
    elseif d >= 3 then return 0.62, 0.28, 0.0
    elseif d >= -2 then return 0.18, 0.11, 0.03
    elseif d >= -8 then return 0.08, 0.36, 0.04
    else return 0.38, 0.36, 0.33 end
end

local function IsPinned(q)
    return q.row == "taken" and IR.trackerIsPinned and IR.trackerIsPinned(q.title)
end

local function RowColor(row, q)
    if q.isHeader then
        row.text:SetTextColor(0.34, 0.16, 0.02)
        return
    end
    local r, g, b = Ink(q.lvl)
    if q.row == "hidden" then r, g, b = 0.38, 0.34, 0.28 end
    if q.row == "journal" or q.row == "day" then r, g, b = 0.18, 0.11, 0.03 end
    row.text:SetTextColor(r, g, b)
end

local function PartyOnQuest(index)
    local names = {}
    local n = GetNumPartyMembers and GetNumPartyMembers() or 0
    if n > 0 and IsUnitOnQuest then
        for j = 1, n do
            if IsUnitOnQuest(index, "party" .. j) then tinsert(names, UnitName("party" .. j) or "?") end
        end
    end
    return names
end

local function FillRow(row, q)
    row.q = q
    row.vo:Hide()
    row.icon:Hide()
    row.text:ClearAllPoints()
    row.tag:SetTextColor(0.30, 0.21, 0.10)
    if q.isHeader then row.strip:Show() else row.strip:Hide() end
    if q.isHeader then
        F.FoldIcon(row.icon, Collapsed(q.ckey))
        row.icon:Show()
        row.text:SetPoint("LEFT", row, "LEFT", 20, 0)
        row.text:SetText(q.header)
        row.tag:SetText("(" .. (q.count or 0) .. ")")
        RowColor(row, q)
        return
    end
    if q.row == "day" then
        row.text:SetPoint("LEFT", row, "LEFT", 6, 0)
        row.text:SetText(q.title)
        row.tag:SetText(q.zoneName or "")
        RowColor(row, q)
        return
    end
    row.ev = VoiceEvent(q.qid, q.row)
    if row.ev then
        row.vo:SetNormalTexture(VoicePlaying(q.qid, row.ev) and VO_STOP or VO_PLAY)
        row.vo:Show()
    end
    row.text:SetPoint("LEFT", row, "LEFT", 24, 0)
    row.text:SetText(sformat("[%d] %s", q.lvl or 0, q.title or "?"))
    if q.row == "taken" then
        local party = tgetn(PartyOnQuest(q.index))
        local tag = ""
        if q.complete then
            tag = "Complete"
            row.tag:SetTextColor(0.05, 0.4, 0.05)
        elseif q.failed then
            tag = "Failed"
            row.tag:SetTextColor(0.6, 0.05, 0.05)
        elseif q.tag then
            tag = q.tag
        elseif IsPinned(q) then
            tag = "pinned"
        end
        if party > 0 then tag = "(" .. party .. ") " .. tag end
        row.tag:SetText(tag)
    elseif q.row == "journal" then
        local d = A.FormatDate(q.time)
        row.tag:SetText(d ~= "" and ssub(d, 1, 6) or "")
    elseif q.row == "hidden" then
        row.tag:SetText("hidden")
    else
        row.tag:SetText(RowDistance(q) or "")
    end
    RowColor(row, q)
end

UpdateList = function()
    local items = ui.items or {}
    local n = tgetn(items)
    FauxScrollFrame_Update(listScroll, n, ROWS, ROW_H)
    local offset = FauxScrollFrame_GetOffset(listScroll) or 0
    ui.hl:Hide()
    for i = 1, ROWS do
        local row = rows[i]
        local q = items[i + offset]
        if q then
            FillRow(row, q)
            row:Show()
            if ui.sel and ui.sel == KeyOf(q) then
                ui.hl:ClearAllPoints()
                ui.hl:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
                ui.hl:Show()
            end
        else
            row.q = nil
            row:Hide()
        end
    end
end

RefreshVoiceButtons = function()
    if not W:IsVisible() then return end
    for i = 1, ROWS do
        local row = rows[i]
        if row.q and row.ev and row.vo:IsShown() then
            row.vo:SetNormalTexture(VoicePlaying(row.q.qid, row.ev) and VO_STOP or VO_PLAY)
        end
    end
    if ui.dvo and ui.dvo:IsShown() and ui.selQ then
        ui.dvo:SetNormalTexture(VoicePlaying(ui.selQ.qid, ui.dvo.ev) and VO_STOP or VO_PLAY)
    end
end

local function FindItem(key)
    if not key then return nil end
    local items = ui.items or {}
    for i = 1, tgetn(items) do
        if KeyOf(items[i]) == key then return items[i], i end
    end
    return nil
end

local function ResetScroll()
    FauxScrollFrame_SetOffset(listScroll, 0)
    local bar = getglobal(listScroll:GetName() .. "ScrollBar")
    if bar then bar:SetValue(0) end
end

-- make the row at position i of the list visible
local function ScrollTo(i)
    local offset = FauxScrollFrame_GetOffset(listScroll) or 0
    if i > offset and i <= offset + ROWS then return end
    local o = mmax(0, mmin(i - 1, tgetn(ui.items or {}) - ROWS))
    FauxScrollFrame_SetOffset(listScroll, o)
    local bar = getglobal(listScroll:GetName() .. "ScrollBar")
    if bar then bar:SetValue(o * ROW_H) end
end

local function Select(q)
    if q and q.isHeader then return end
    ui.sel = q and KeyOf(q) or nil
    ui.selQ = q
    if q and q.row == "taken" and q.index then SelectQuestLogEntry(q.index) end
    UpdateHeader()
    UpdateList()
    ShowDetail(true)
end

local function RowClick()
    local q = this.q
    if not q then return end
    if q.isHeader then
        local c = Settings().collapsed
        if c[q.ckey] then c[q.ckey] = nil else c[q.ckey] = true end
        Refresh()
        return
    end
    if q.row == "day" then
        PlaySound("igMainMenuOptionCheckBoxOn")
        Select(q)
        return
    end
    if arg1 == "LeftButton" and IsShiftKeyDown() then
        A.LinkQuest(q)
        return
    end
    if (q.row == "rumor" or q.row == "hidden") and arg1 == "LeftButton" and IsControlKeyDown() then
        IR:MarkDone(q)
        return
    end
    if arg1 == "RightButton" then
        if q.row == "rumor" then IR:HideRumor(q)
        elseif q.row == "hidden" then IR:RestoreRumor(q.qid)
        elseif q.row == "taken" and IR.trackerTogglePin then
            IR.trackerTogglePin(q.title)
            Refresh()
        end
        return
    end
    PlaySound("igMainMenuOptionCheckBoxOn")
    Select(q)
end

local function RowEnter()
    local q = this.q
    if not q then return end
    -- who in the party has it, as Blizzard's quest log shows
    if q.row == "taken" and q.index then
        local names = PartyOnQuest(q.index)
        if tgetn(names) > 0 then
            GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
            GameTooltip:SetText(q.title)
            GameTooltip:AddLine("Party members on this quest:", 1, 1, 1)
            for i = 1, tgetn(names) do GameTooltip:AddLine(names[i], 1, 1, 0.6) end
            GameTooltip:Show()
        end
    end
end

local function MakeRow(parent, i)
    local row = CreateFrame("Button", "InnkeeperRumorsWindowRow" .. i, parent)
    row:SetWidth(LIST_W)
    row:SetHeight(ROW_H)
    row:SetPoint("TOPLEFT", parent, "TOPLEFT", LIST_X, LIST_Y - (i - 1) * ROW_H)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    -- under the mouse: a soft light on the page
    local over = F.Glow(row, "HIGHLIGHT")
    over:SetAllPoints(row)
    over:SetAlpha(0.45)
    -- 3.0.2: a heading sits on a thin strip, like the ledger's
    row.strip = F.Strip(row)
    row.strip:Hide()
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetWidth(13)
    row.icon:SetHeight(13)
    row.icon:SetPoint("LEFT", row, "LEFT", 3, 0)
    row.text = row:CreateFontString(nil, "ARTWORK")
    Pen(row.text, "Row")
    row.text:SetJustifyH("LEFT")
    row.text:SetWidth(LIST_W - 24 - 72)
    row.text:SetHeight(ROW_H)
    row.tag = row:CreateFontString(nil, "ARTWORK")
    Pen(row.tag, "Tag")
    row.tag:SetJustifyH("RIGHT")
    row.tag:SetPoint("RIGHT", row, "RIGHT", -2, 0)
    row:Hide()
    row:SetScript("OnClick", RowClick)
    row:SetScript("OnEnter", RowEnter)
    row:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- AI_VoiceOver's play button, the same look as on its quest log rows
    local vo = CreateFrame("Button", nil, row)
    vo:SetWidth(20)
    vo:SetHeight(20)
    vo:SetPoint("LEFT", row, "LEFT", 1, 0)
    vo:SetFrameLevel(row:GetFrameLevel() + 2)
    vo:SetNormalTexture(VO_PLAY)
    vo:SetHighlightTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight")
    vo:SetScript("OnClick", function()
        if row.q and row.ev then PlayVoice(row.q, row.ev) end
    end)
    vo:SetScript("OnEnter", function()
        GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
        GameTooltip:SetText(VoicePlaying(row.q and row.q.qid, row.ev) and "Stop" or "Listen")
        GameTooltip:Show()
    end)
    vo:SetScript("OnLeave", function() GameTooltip:Hide() end)
    vo:Hide()
    row.vo = vo
    rows[i] = row
    return row
end

-- ------------------------------------------------------------
-- the parchment: what a quest, a rumor or a journal entry says
-- ------------------------------------------------------------

local function Intro()
    if ui.tab == TAB_RUMORS then
        local zone = IR.zoneName or GetRealZoneText() or "this place"
        Title("Rumors of " .. zone)
        local data = IR.data
        if not A.PfReady() then
            Add("QuestFont", "pfQuest's quest database is not loaded.", 8)
        elseif data and data.notHeard then
            Add("QuestFont", "Nobody has told you anything about " .. zone .. " yet.\n\n"
                .. "Speak with an innkeeper or a flight master here to hear what the locals need.", 8)
        else
            local heard = data and data.heard
            local who = heard and heard.who or "An innkeeper"
            local ago = heard and A.FormatAgo(heard.time)
            Add("QuestFont", who .. " told you what the folk around here need"
                .. (ago and (", " .. ago) or "") .. ".", 8)
            local lo, hi = A.LevelRange()
            local n = ui.counts and ui.counts[1] or 0
            local text = sformat("%d %s for levels %d to %d.", n, n == 1 and "rumor" or "rumors", lo, hi)
            if n == 0 then text = "Quiet day. No one nearby needs help right now." end
            local hidden = ui.counts and ui.counts[2] or 0
            if hidden > 0 then text = text .. sformat(" %d hidden (Filter: Hidden rumors).", hidden) end
            Add("QuestFont", text, 8)
        end
        Heading("How to use")
        Add("QuestFontNormalSmall", "Click a rumor to read it. Shift-click links it in chat, Ctrl-click marks it as "
            .. "one you have already done, right-click hides it.\n\nFilter: far away work, low level rumors, "
            .. "the hidden ones, and the order of the list.", 4)
    elseif ui.tab == TAB_DIARY then
        Title("Adventurer's Journal")
        if (ui.counts and ui.counts[1] or 0) == 0 then
            Add("QuestFont", "The pages are still empty. The story starts the next time you set out.", 8)
        else
            Add("QuestFont", "No page holds those words.", 8)
        end
        Add("QuestFontNormalSmall", "Your days are written here as you play: where you went, what you fought, "
            .. "what you found and who you helped. Add Note writes a line of your own.", 8)
    elseif ui.tab == TAB_QUESTS then
        Title("Quest Log")
        Add("QuestFont", "You are not on any quests.\n\nAsk an innkeeper what the locals need, "
            .. "or look for those with something to say.", 8)
    else
        Title("Journal")
        local total = ui.counts and ui.counts[1] or 0
        if total == 0 then
            Add("QuestFont", "Your journal is empty.\n\nTurn in a quest and its tale is written here: "
                .. "who asked for help, who you brought it back to and what they said.", 8)
        else
            Add("QuestFont", sformat("%d %s you have finished, the most recent first.", total,
                total == 1 and "quest" or "quests"), 8)
            Add("QuestFontNormalSmall", "Quests you turn in are remembered with the one you brought them to, "
                .. "where, and their words. Quests pfQuest recorded earlier are listed too.", 8)
        end
    end
end

-- what a quest you carry pays, as the quest log shows it; remembered for the rumors
local function Rewards(e)
    local nChoice = GetNumQuestLogChoices and GetNumQuestLogChoices() or 0
    local nReward = GetNumQuestLogRewards and GetNumQuestLogRewards() or 0
    local money = GetQuestLogRewardMoney and GetQuestLogRewardMoney() or 0
    local spellTex, spellName
    if GetQuestLogRewardSpell then spellTex, spellName = GetQuestLogRewardSpell() end
    Heading("Rewards")
    local rec = { c = {}, r = {}, m = money, s = spellName }
    if nChoice + nReward == 0 and money == 0 and not spellTex then
        Add("QuestFont", "Nothing is promised for this one but the experience, and the thanks.", 4)
    else
        if nChoice > 0 then
            Add("QuestFont", nChoice == 1 and "You will receive:" or "You will be able to choose one of these rewards:", 4)
            for i = 1, nChoice do
                local name, texture, count, _, usable = GetQuestLogChoiceInfo(i)
                Item("choice", "item", i, name, texture, count, usable)
                local text = ItemText(GetQuestLogItemLink and GetQuestLogItemLink("choice", i), name)
                if text then tinsert(rec.c, text) end
            end
        end
        if nReward > 0 or spellTex or money > 0 then
            Add("QuestFont", nChoice > 0 and "You will also receive:" or "You will receive:", 8)
            for i = 1, nReward do
                local name, texture, count, _, usable = GetQuestLogRewardInfo(i)
                Item("reward", "item", i, name, texture, count, usable)
                local link = ItemText(GetQuestLogItemLink and GetQuestLogItemLink("reward", i), name)
                if link then tinsert(rec.r, (count and count > 1) and (link .. " x" .. count) or link) end
            end
            if spellTex then Item("reward", "spell", 1, spellName, spellTex, 1, true) end
            if money > 0 then Add("QuestFont", Money(money), 6) end
        end
    end
    if e and e.qid then StoreRewards(e.qid, rec) end
end

-- "they say it pays ..." from what was seen of a quest, by any of your characters
local function PaysText(qid)
    local rec = qid and Lore().rewards[qid]
    if not rec then return nil end
    local parts = {}
    local c, r = Named(rec.c), Named(rec.r)
    -- items kept without a name (3.0.2 and before): still a reward, told without the name
    local nc, nr = tgetn(rec.c or {}) - tgetn(c), tgetn(rec.r or {}) - tgetn(r)
    local choose = ListWords(c, "or")
    if choose then
        tinsert(parts, choose .. (tgetn(c) > 1 and ", your pick" or ""))
    elseif nc > 1 then
        tinsert(parts, "your pick of " .. (({ "two", "three", "four", "five", "six" })[nc - 1] or nc) .. " things")
    elseif nc == 1 then
        tinsert(parts, "a thing of some worth")
    end
    for i = 1, tgetn(r) do tinsert(parts, r[i]) end
    if nr > 0 then tinsert(parts, "something more") end
    if rec.s then tinsert(parts, "the knowledge of " .. rec.s) end
    local coin = MoneyWords(rec.m)
    if coin then tinsert(parts, coin) end
    if tgetn(parts) == 0 then return "They say it pays in thanks more than in coin." end
    return "They say it pays " .. ListWords(parts, "and") .. "."
end

local function QuestDetail(e)
    if GetQuestLogSelection and GetQuestLogSelection() ~= e.index then SelectQuestLogEntry(e.index) end
    local desc, obj = GetQuestLogQuestText()
    Title(e.title)
    local info = "Level " .. (e.lvl or 0)
    if e.tag then info = info .. "  (" .. e.tag .. ")" end
    if e.header then info = info .. " - " .. e.header end
    Add("QuestFontNormalSmall", info, 2)
    local origin = Origins()[e.title]
    if origin and origin.who then
        Add("QuestFontNormalSmall", "You first heard of it from " .. origin.who
            .. (origin.zone and (" in " .. origin.zone) or "") .. ".", 2)
    end
    if e.complete then Add("QuestFont", "Ready to turn in.", 6, 0.05, 0.35, 0.05)
    elseif e.failed then Add("QuestFont", "Failed.", 6, 0.6, 0.05, 0.05) end

    Add("QuestFont", Tokens(obj), 8)
    ui.live = Add("QuestFont", " ", 6, 0.42, 0.14, 0.02)
    ui.liveQuest, ui.liveText = e, nil
    local timeLeft = GetQuestLogTimeLeft and GetQuestLogTimeLeft()
    if timeLeft and timeLeft > 0 and SecondsToTime then
        Add("QuestFontNormalSmall", "Time remaining: " .. SecondsToTime(timeLeft), 4)
    end
    for i = 1, tgetn(e.objectives) do
        local o = e.objectives[i]
        if o.finished then Add("QuestFont", o.text, i == 1 and 8 or 2, 0.12, 0.34, 0.06)
        else Add("QuestFont", o.text, i == 1 and 8 or 2) end
    end
    local need = GetQuestLogRequiredMoney and GetQuestLogRequiredMoney() or 0
    if need > 0 then Add("QuestFont", "Required money: " .. Money(need), 6) end
    local party = PartyOnQuest(e.index)
    if tgetn(party) > 0 then
        Add("QuestFontNormalSmall", "Party members on this quest: " .. table.concat(party, ", "), 6)
    end

    local d = Tokens(desc)
    if d then
        Heading("Description")
        Add("QuestFont", d, 4)
    end
    Rewards(e)
end

-- the page of a rumor: who told it, who asks, what for, where
local function RumorDetail(q)
    local loc = q.qid and A.QuestLoc(q.qid)
    Title(q.title)
    local lvl = "Level " .. (q.lvl or 0)
    if q.min and q.min ~= q.lvl then lvl = lvl .. "  (requires " .. q.min .. ")" end
    Add("QuestFontNormalSmall", lvl, 2)

    local heard = q.row == "rumor" and IR.data and IR.data.heard
    Add("QuestFont", "\"" .. Voice(q) .. "\"", 8)
    if heard then
        local ago = A.FormatAgo(heard.time)
        Add("QuestFontNormalSmall", "- " .. (heard.who or "an innkeeper") .. ", over a drink" .. (ago and (", " .. ago) or ""), 2)
    elseif q.row == "hidden" then
        local ago = A.FormatAgo(q.time)
        Add("QuestFontNormalSmall", "You set this rumor aside" .. (ago and (" " .. ago) or "") .. ".", 4)
    end
    Add("QuestFont", PaysText(q.qid) or "What it pays, nobody could say. You'd have to ask.", 6, 0.32, 0.17, 0.02)

    Heading("Where to find them")
    local who = q.npc
    if q.startKind == "object" then who = "A notice: " .. (who or "?")
    elseif q.startKind == "item_drop" then who = (q.itemName or "Something") .. ", carried by " .. (who or "?")
    elseif q.startKind == "item_container" then who = (q.itemName or "Something") .. ", found in " .. (who or "?")
    end
    local place = q.sub and q.zoneName and (q.sub .. ", " .. q.zoneName) or q.sub or q.zoneName
    if who then Add("QuestFont", who .. (place and (", " .. place) or "") .. (q.x and ("  (" .. A.Coords(q.x, q.y) .. ")") or ""), 4) end
    if q.zoneID and q.x then
        ui.live = Add("QuestFont", " ", 2, 0.42, 0.14, 0.02)
        ui.liveTo, ui.liveText = { q.zoneID, q.x, q.y }, nil
    end
    if q.far then Add("QuestFont", "The work itself is in " .. q.far .. ".", 4, 0.45, 0.2, 0) end
    local tname, tplace = A.TurnInInfo(q.qid, q.zoneName)
    if tname and tname ~= q.npc then
        Add("QuestFont", "When it's done, word goes to " .. tname .. (tplace and (" in " .. tplace) or "") .. ".", 4)
    end
    if q.pre then
        local preTitle = A.QuestTitle(A.ToList(q.pre)[1])
        if preTitle and preTitle ~= q.title then Add("QuestFont", "It follows on from \"" .. preTitle .. "\".", 4) end
    end

    local desc = loc and Tokens(loc["D"])
    if desc then
        Heading("In their own words")
        Add("QuestFont", desc, 4)
    end
    local obj = loc and Tokens(loc["O"])
    if obj then
        Heading("What needs doing")
        Add("QuestFont", obj, 4)
    end
end

-- 3.2: the sentences of a finished quest's tale, in more than one way (one is picked by the quest,
-- each part with its own turn, so two tales side by side do not read alike)
local TALE = {
    heard = { "%s had told me someone needed help.", "I first heard of it from %s, over a drink.",
        "%s had mentioned it, and I went to see." },
    task = { "I went to %s%s, who needed someone to %s.", "%s%s needed someone to %s, and I took the job.",
        "%s%s asked me to %s.", "It was %s%s who wanted someone to %s. I said I would." },
    plain = { "It was %s%s who asked for my help.", "%s%s needed a hand, and I gave it.",
        "The work came from %s%s." },
    back = { "When it was done I went back to %s.", "Then I returned to %s with the news.",
        "With the work done, I went back to %s." },
    other = { "When it was done I went to %s%s.", "The work done, it was %s%s I had to see.",
        "I took the news to %s%s." },
    got = { "For my trouble I was given %s.", "The reward was %s.", "I came away with %s." },
    none = { "There was no reward but the thanks, and what I learned along the way.",
        "There was no pay, only thanks. That was enough.", "Nothing but thanks for it, and that was fine." },
}
local function TaleLine(kind, qid, turn)
    local list = TALE[kind]
    return list[mmod((qid or 0) + turn, tgetn(list)) + 1]
end

-- the page of a finished quest, as you would write it down
local function JournalDetail(q)
    local loc = q.qid and A.QuestLoc(q.qid)
    Title(q.title)
    local d = A.FormatDate(q.time)
    local line
    if q.manual then line = "Marked as done" .. (d ~= "" and (" on " .. d) or "")
    else line = (d ~= "" and d or "Done") end
    if q.doneLevel then line = line .. " - level " .. q.doneLevel end
    Add("QuestFontNormalSmall", line, 2)

    local story = {}
    local id = q.qid or 0
    if q.heardFrom then tinsert(story, sformat(TaleLine("heard", id, 0), q.heardFrom)) end
    local task = Task(q.qid)
    local place = q.sub and q.zoneName and (q.sub .. ", " .. q.zoneName) or q.sub or q.zoneName
    local inPlace = place and (" in " .. place) or ""
    if q.npc and task then
        tinsert(story, sformat(TaleLine("task", id, 1), q.npc, inPlace, task))
    elseif q.npc then
        tinsert(story, sformat(TaleLine("plain", id, 1), q.npc, inPlace))
    end
    if q.ender and q.ender == q.npc then
        tinsert(story, sformat(TaleLine("back", id, 2), q.ender))
    elseif q.ender then
        tinsert(story, sformat(TaleLine("other", id, 2), q.ender, q.endPlace and (" in " .. q.endPlace) or ""))
    end
    local got = {}
    for i = 1, tgetn(q.got or {}) do tinsert(got, q.got[i]) end
    local coin = MoneyWords(q.money)
    if coin then tinsert(got, coin) end
    if tgetn(got) > 0 then
        tinsert(story, sformat(TaleLine("got", id, 3), ListWords(got, "and")))
    elseif q.ender then
        tinsert(story, TaleLine("none", id, 3))
    end
    if tgetn(story) > 0 then Add("QuestFont", table.concat(story, " "), 8) end
    local tale = Tokens(q.tale)
    if tale then
        Heading((q.ender or "They") .. " said")
        Add("QuestFont", "\"" .. tale .. "\"", 4)
    end

    local desc = Tokens(q.desc) or (loc and Tokens(loc["D"]))
    if desc then
        Heading("How it began")
        Add("QuestFont", desc, 4)
    end
    local obj = Tokens(q.obj) or (loc and Tokens(loc["O"]))
    if obj then
        Heading("The task")
        Add("QuestFont", obj, 4)
    end
    if q.source == "pfquest" then
        Add("QuestFontNormalSmall", "Recorded by pfQuest before this journal was kept. To undo it, remove it in pfQuest's own journal.", 10)
    end
end

-- the four buttons under the parchment
-- a day of the Adventurer's Journal, paragraph by paragraph
local function DiaryDetail(q)
    local meta, story = AdventurersJournal_DayText(q.key)
    -- the day, the line of level and places, then the curled rule
    Add("QuestTitleFont", q.title)
    Add("QuestFontNormalSmall", meta, 2)
    Rule()
    story = story or ""
    local gap, start, any = 4, 1, false
    while start <= slen(story) do
        local a, b = sfind(story, "\n\n", start, true)
        local para = ssub(story, start, a and (a - 1) or slen(story))
        if para ~= "" then
            Add("QuestFont", para, gap)
            gap, any = 8, true
        end
        if not a then break end
        start = b + 1
    end
    if not any then Add("QuestFont", "Nothing is written on this page yet.", 4) end
end

local function SetButton(i, text, enabled)
    local b = ui.btn[i]
    if not text then
        b:Hide()
        return
    end
    b:SetText(text)
    if enabled then b:Enable() else b:Disable() end
    b:Show()
end

local function UpdateButtons()
    local q = ui.selQ
    if ui.tab == TAB_QUESTS then
        local has = q and q.row == "taken"
        SetButton(1, "Show on Map", has and q.qid)
        SetButton(2, (has and IsPinned(q)) and "Unpin" or "Pin", has and IR.trackerTogglePin)
        SetButton(3, "Share", has and GetQuestLogPushable and GetQuestLogPushable() and (GetNumPartyMembers() or 0) > 0)
        SetButton(4, "Abandon", has)
    elseif ui.tab == TAB_DIARY then
        local n = ui.counts and ui.counts[1] or 0
        local i = q and q.key
        SetButton(1, "Today", n > 0 and i ~= n)
        SetButton(2, "Add Note", AdventurersJournal_AddNote and true)
        SetButton(3, "Older", i and i > 1)
        SetButton(4, "Newer", i and i < n)
    elseif ui.tab == TAB_JOURNAL then
        SetButton(1, "Show on Map", q and q.qid)
        SetButton(2, "Forget", q and q.key and q.source ~= "pfquest")
        -- the Adventurer's Journal, on the day it was done
        if AdventurersJournal_OpenAt then SetButton(3, "Read the Day", q and q.time and q.time > 0) else SetButton(3, nil) end
        SetButton(4, nil)
    else
        SetButton(1, "Show on Map", q and q.qid)
        SetButton(2, (q and q.row == "hidden") and "Restore" or "Hide Rumor", q)
        SetButton(3, "Mark as Done", q)
        SetButton(4, nil)
    end
    -- writing a note: its line takes the place of the buttons
    if ui.note and ui.note:IsShown() then
        for i = 1, 4 do ui.btn[i]:Hide() end
    end
end

ShowDetail = function(scrollTop)
    ClearDetail()
    local q = ui.selQ
    local ev = q and VoiceEvent(q.qid, q.row)
    if not q then Intro()
    elseif q.row == "taken" then QuestDetail(q)
    elseif q.row == "journal" then JournalDetail(q)
    elseif q.row == "day" then DiaryDetail(q)
    else RumorDetail(q) end
    UpdateLive(true)
    FinishDetail(scrollTop)
    if ev then
        ui.dvo.ev = ev
        ui.dvo:SetNormalTexture(VoicePlaying(q.qid, ev) and VO_STOP or VO_PLAY)
        ui.dvo:Show()
    else
        ui.dvo:Hide()
    end
    UpdateButtons()
end

-- ------------------------------------------------------------
-- header, refresh
-- ------------------------------------------------------------

UpdateHeader = function()
    local tab = ui.tab
    local c = ui.counts or { 0, 0 }
    if tab == TAB_RUMORS then
        local zone = IR.zoneName or GetRealZoneText() or "?"
        LP.title:SetText("Rumors of " .. zone)
        ui.counter:SetText(c[1] .. (c[1] == 1 and " rumor" or " rumors"))
        local heard = IR.data and IR.data.heard
        local lo, hi = A.LevelRange()
        local text = sformat("Levels %d-%d", lo, hi)
        if heard then
            local ago = A.FormatAgo(heard.time)
            text = "Told by " .. (heard.who or "an innkeeper") .. (ago and (", " .. ago) or "")
        end
        ui.sub:SetText(text)
        ui.filter:Show()
    elseif tab == TAB_QUESTS then
        LP.title:SetText("Quest Log")
        ui.counter:SetText(sformat("Quests: %d/%d", c[1], MAX_QUESTLOG_QUESTS or 20))
        ui.sub:SetText(c[2] > 0 and (c[2] .. (c[2] == 1 and " quest" or " quests") .. " ready to turn in") or "")
        ui.filter:Hide()
    elseif tab == TAB_DIARY then
        LP.title:SetText("Adventurer's Journal")
        ui.counter:SetText(c[1] .. (c[1] == 1 and " day" or " days"))
        ui.sub:SetText("Your own story, day by day")
        ui.filter:Hide()
    else
        LP.title:SetText("Journal")
        ui.counter:SetText(c[1] .. (c[1] == 1 and " tale" or " tales"))
        ui.sub:SetText("Quests done, and how they went")
        ui.filter:Hide()
    end
end

Refresh = function()
    if not W:IsVisible() then return end
    local words = SearchWords()
    ui.searching = tgetn(words) > 0
    if ui.tab == TAB_RUMORS then
        local zone = GetRealZoneText()
        if ui.loadedFor ~= zone or not IR.data then
            ui.loadedFor = zone
            IR:LoadZone(zone)
        end
        ui.items = RumorItems(words)
    elseif ui.tab == TAB_QUESTS then
        ui.items = QuestItems(words)
    elseif ui.tab == TAB_DIARY then
        ui.items = DiaryItems(words)
    else
        ui.items = JournalItems(words)
    end
    -- keep the selection when it is still listed; the Quests tab always has one
    local q = FindItem(ui.sel)
    if not q and (ui.tab == TAB_QUESTS or ui.tab == TAB_DIARY) then
        for i = 1, tgetn(ui.items) do
            if not ui.items[i].isHeader then
                q = ui.items[i]
                break
            end
        end
    end
    ui.selQ = q
    ui.sel = q and KeyOf(q) or nil
    if q and q.row == "taken" and q.index and GetQuestLogSelection() ~= q.index then SelectQuestLogEntry(q.index) end
    UpdateHeader()
    UpdateList()
    ShowDetail(false)
end

-- ------------------------------------------------------------
-- building it
-- ------------------------------------------------------------

local function Button(name, text, w, parent)
    return F.Button(name, parent or W, text, w, 24)
end

local function FilterMenu()
    local db = A.GetDB()
    local s = Settings()
    local function add(text, checked, func, isTitle)
        local info = {}
        info.text = text
        if isTitle then
            info.isTitle = 1
            info.notCheckable = 1
        else
            info.checked = checked and 1 or nil
            info.func = func
            info.keepShownOnClick = 1
        end
        UIDropDownMenu_AddButton(info)
    end
    local function changed()
        IR:Invalidate()
        IR:Refresh()
        Refresh()
    end
    add("Show", nil, nil, true)
    add("Far away work", db.showFar, function() db.showFar = not db.showFar changed() end)
    add("Low level rumors", db.showLow, function() db.showLow = not db.showLow changed() end)
    add("Hidden rumors", s.showHidden, function() s.showHidden = not s.showHidden Refresh() end)
    add("Sort by", nil, nil, true)
    local sort = db.sort or "level"
    add("Level", sort == "level", function() db.sort = "level" CloseDropDownMenus() Refresh() end)
    add("Distance", sort == "distance", function() db.sort = "distance" CloseDropDownMenus() Refresh() end)
    add("Name", sort == "name", function() db.sort = "name" CloseDropDownMenus() Refresh() end)
end

-- a line to write on, in ink on the page: a faint tint and a ruled line under it
local function InkLine(name, parent, w, hint)
    local e = CreateFrame("EditBox", name, parent)
    e:SetWidth(w)
    e:SetHeight(20)
    e:SetAutoFocus(false)
    e:EnableMouse(true)
    e:SetFontObject(ChatFontNormal)
    if e.SetFont then e:SetFont(FONT, 13) end
    if e.SetShadowOffset then e:SetShadowOffset(0, 0) end
    e:SetTextColor(0.10, 0.07, 0.03)
    e:SetTextInsets(4, 4, 0, 0)
    local fill = e:CreateTexture(nil, "BACKGROUND")
    fill:SetTexture(1, 0.96, 0.82, 0.30)
    fill:SetAllPoints(e)
    local rule = e:CreateTexture(nil, "BORDER")
    rule:SetTexture(0.34, 0.21, 0.07, 0.85)
    rule:SetHeight(1)
    rule:SetPoint("BOTTOMLEFT", e, "BOTTOMLEFT", 0, 0)
    rule:SetPoint("BOTTOMRIGHT", e, "BOTTOMRIGHT", 0, 0)
    e.hint = e:CreateFontString(nil, "ARTWORK")
    Pen(e.hint, "Meta")
    e.hint:SetPoint("LEFT", e, "LEFT", 5, 0)
    e.hint:SetText(hint)
    return e
end

local function BuildTop()
    -- the wood band: the search line and the filter over the left page, the count at its end,
    -- a running head over the right page
    local band = BOOK.band
    local search = F.Search("InnkeeperRumorsWindowSearch", band, 210, "Search...")
    search:SetPoint("LEFT", band, "LEFT", 62, 0)
    search:SetScript("OnTextChanged", function()
        F.SearchChanged(this)
        if not ui.quiet then
            ResetScroll()
            Refresh()
        end
    end)
    search:SetScript("OnEscapePressed", function() this:ClearFocus() end)
    search:SetScript("OnEnterPressed", function() this:ClearFocus() end)
    ui.search = search

    local filter = F.MenuButton("InnkeeperRumorsWindowFilter", band, "Filter", 88)
    filter:SetPoint("LEFT", search, "RIGHT", 12, 0)
    ui.filter = filter
    ui.menu = CreateFrame("Frame", "InnkeeperRumorsWindowFilterMenu", LP, "UIDropDownMenuTemplate")
    filter:SetScript("OnClick", function()
        UIDropDownMenu_Initialize(ui.menu, FilterMenu, "MENU")
        ToggleDropDownMenu(1, nil, ui.menu, "InnkeeperRumorsWindowFilter", 0, 0)
    end)
    ui.counter = band:CreateFontString(nil, "OVERLAY")
    F.Pen(ui.counter, 11, 0.93, 0.84, 0.66)
    ui.counter:SetPoint("RIGHT", band, "LEFT", HALF - 30, 0)
    ui.counter:SetJustifyH("RIGHT")

    ui.sub = band:CreateFontString(nil, "OVERLAY")
    F.Pen(ui.sub, 11, 0.93, 0.84, 0.66)
    ui.sub:SetPoint("LEFT", band, "LEFT", HALF + 36, 0)
    ui.sub:SetWidth(HALF - 110)
    ui.sub:SetHeight(14)
    ui.sub:SetJustifyH("LEFT")
end

local function BuildList()
    listScroll = CreateFrame("ScrollFrame", "InnkeeperRumorsWindowListScroll", LP, "FauxScrollFrameTemplate")
    listScroll:SetWidth(LIST_W)
    listScroll:SetHeight(LIST_H)
    listScroll:SetPoint("TOPLEFT", LP, "TOPLEFT", LIST_X, LIST_Y)
    listScroll:SetScript("OnVerticalScroll", function()
        FauxScrollFrame_OnVerticalScroll(ROW_H, UpdateList)
    end)
    Track(listScroll)

    -- the row you read: a light patch, and a thin gold line under it
    ui.hl = CreateFrame("Frame", nil, LP)
    ui.hl:SetFrameLevel(LP:GetFrameLevel())   -- under the rows
    ui.hl:SetWidth(LIST_W)
    ui.hl:SetHeight(ROW_H)
    ui.hlTex = F.Glow(ui.hl, "BACKGROUND")
    ui.hlTex:SetPoint("TOPLEFT", ui.hl, "TOPLEFT", -10, 4)
    ui.hlTex:SetPoint("BOTTOMRIGHT", ui.hl, "BOTTOMRIGHT", 10, -4)
    ui.hlTex:SetAlpha(0.95)
    local line = ui.hl:CreateTexture(nil, "BORDER")
    line:SetTexture(0.55, 0.36, 0.10, 0.55)
    line:SetHeight(1)
    line:SetPoint("BOTTOMLEFT", ui.hl, "BOTTOMLEFT", 4, 0)
    line:SetPoint("BOTTOMRIGHT", ui.hl, "BOTTOMRIGHT", -4, 0)
    ui.hl:Hide()

    for i = 1, ROWS do MakeRow(LP, i) end
end

local function BuildParchment()
    detailScroll = CreateFrame("ScrollFrame", "InnkeeperRumorsWindowDetail", RP, "UIPanelScrollFrameTemplate")
    detailScroll:SetWidth(PAGE_W)
    detailScroll:SetHeight(PAGE_H)
    detailScroll:SetPoint("TOPLEFT", RP, "TOPLEFT", TEXT_X, TEXT_Y)
    Track(detailScroll)
    detailChild = CreateFrame("Frame", "InnkeeperRumorsWindowDetailChild", detailScroll)
    detailChild:SetWidth(PAGE_W)
    detailChild:SetHeight(100)
    detailScroll:SetScrollChild(detailChild)

    -- AI_VoiceOver, for the quests you carry: by the title of the page
    local dvo = CreateFrame("Button", "InnkeeperRumorsWindowVoice", RP)
    dvo:SetWidth(24)
    dvo:SetHeight(24)
    dvo:SetPoint("RIGHT", BOOK.band, "RIGHT", -40, 0)
    dvo:SetFrameLevel(BOOK.band:GetFrameLevel() + 2)
    dvo:SetNormalTexture(VO_PLAY)
    dvo:SetHighlightTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight")
    dvo:SetScript("OnClick", function() if ui.selQ then PlayVoice(ui.selQ, this.ev) end end)
    dvo:SetScript("OnEnter", function()
        GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
        GameTooltip:SetText(VoicePlaying(ui.selQ and ui.selQ.qid, this.ev) and "Stop" or "Listen")
        GameTooltip:Show()
    end)
    dvo:SetScript("OnLeave", function() GameTooltip:Hide() end)
    dvo:Hide()
    ui.dvo = dvo

    -- a short ruled line under the head of a journal day
    local rule = CreateFrame("Frame", nil, detailChild)
    rule:SetWidth(TEXT_W)
    rule:SetHeight(10)
    local line = F.Rule(rule)
    line:SetWidth(220)
    line:SetPoint("CENTER", rule, "CENTER", 0, 0)
    rule:Hide()
    ui.rule = rule
end

local function Abandon(e)
    SelectQuestLogEntry(e.index)
    SetAbandonQuest()
    local items = GetAbandonQuestItems and GetAbandonQuestItems()
    local popup
    if items then
        StaticPopup_Hide("ABANDON_QUEST")
        popup = StaticPopup_Show("ABANDON_QUEST_WITH_ITEMS", GetAbandonQuestName(), items)
    else
        StaticPopup_Hide("ABANDON_QUEST_WITH_ITEMS")
        popup = StaticPopup_Show("ABANDON_QUEST", GetAbandonQuestName())
    end
    -- the question must not open behind this window (both live on the DIALOG layer)
    if type(popup) == "table" and popup.SetFrameStrata then popup:SetFrameStrata("FULLSCREEN_DIALOG") end
end

local function ButtonClick(i)
    local q = ui.selQ
    local tab = ui.tab
    if tab == TAB_DIARY then
        local n = ui.counts and ui.counts[1] or 0
        if i == 1 then ui.showDay(n)
        elseif i == 2 then
            ui.note:SetText("")
            ui.note:Show()
            ui.note:SetFocus()
            UpdateButtons()
        elseif i == 3 and q then ui.showDay(q.key - 1)
        elseif i == 4 and q then ui.showDay(q.key + 1) end
        return
    end
    if not q then return end
    if i == 1 then
        A.ShowOnMap(q)   -- pfQuest opens the world map on it
    elseif tab == TAB_QUESTS then
        if i == 2 and IR.trackerTogglePin then
            IR.trackerTogglePin(q.title)
            Refresh()
        elseif i == 3 then
            SelectQuestLogEntry(q.index)
            QuestLogPushQuest()
        elseif i == 4 then
            Abandon(q)
        end
    elseif tab == TAB_JOURNAL then
        if i == 2 and q.key and q.source ~= "pfquest" then
            ui.sel, ui.selQ = nil, nil
            IR:ForgetJournal(q.key, q.qid)
        elseif i == 3 and q.time then
            if DIARY then
                ui.showDay(AdventurersJournal_DayAt and AdventurersJournal_DayAt(q.time))
            elseif AdventurersJournal_OpenAt then
                W:Hide()
                AdventurersJournal_OpenAt(q.time)
            end
        end
    else
        if i == 2 then
            if q.row == "hidden" then IR:RestoreRumor(q.qid) else IR:HideRumor(q) end
        elseif i == 3 then
            IR:MarkDone(q)
        end
    end
end

local function BuildButtons()
    ui.btn = {}
    for i = 1, 4 do
        local b = Button("InnkeeperRumorsWindowButton" .. i, "", 100, RP)
        b:SetPoint("BOTTOMLEFT", RP, "BOTTOMLEFT", TEXT_X + (i - 1) * 104, 22)
        b:SetID(i)
        b:SetScript("OnClick", function() ButtonClick(this:GetID()) end)
        ui.btn[i] = b
    end

    -- Add Note (Adventurer's Journal): a line of your own, written where the buttons are
    local note = InkLine("InnkeeperRumorsWindowNote", RP, 412, "Write a line; Enter keeps it, Esc puts the pen down")
    note:SetPoint("BOTTOMLEFT", RP, "BOTTOMLEFT", TEXT_X, 24)
    if note.SetMaxLetters then note:SetMaxLetters(200) end
    note:Hide()
    note:SetScript("OnTextChanged", function()
        if this:GetText() == "" then this.hint:Show() else this.hint:Hide() end
    end)
    note:SetScript("OnEnterPressed", function()
        local text = this:GetText()
        this:ClearFocus()
        this:Hide()
        if text and text ~= "" and AdventurersJournal_AddNote then
            AdventurersJournal_AddNote(text)
            ui.showDay(AdventurersJournal_NumDays())
        end
    end)
    note:SetScript("OnEscapePressed", function() this:ClearFocus() this:Hide() end)
    note:SetScript("OnHide", function() UpdateButtons() end)
    ui.note = note
end

-- ------------------------------------------------------------
-- tabs under the window
-- ------------------------------------------------------------

-- 3.0: each tab has its own name on the frame and its own picture: the same picture in the
-- ring and beside the heading of the page (round = a game icon, cut round)
local LOOK = {
    [TAB_QUESTS]  = { "Quest Log", F.TEX .. "portrait-questlog", false },
    [TAB_RUMORS]  = { "Innkeeper Rumors", "Interface\\Icons\\INV_Drink_05", true },
    [TAB_JOURNAL] = { "Journal", "Interface\\Icons\\INV_Scroll_03", true },   -- a scroll: not the diary's book
    [TAB_DIARY]   = { "Adventurer's Journal", F.TEX .. "portrait-book", false },
}

local function Look(id)
    F.SelectTab(W, id)
    local look = LOOK[id]
    if look then
        F.SetTitle(W, look[1])
        F.SetPortrait(W, look[2], look[3])
        LP.title:SetPicture(look[2], look[3])
    end
end

local function SelectTab(id)
    if ui.note and ui.note:IsShown() and id ~= ui.tab then ui.note:Hide() end
    ui.tab = id
    Look(id)
    if ui.shownTab ~= id then
        ui.sel, ui.selQ = nil, nil
        ui.quiet = true
        ui.search:SetText("")
        ui.quiet = false
        ui.search:ClearFocus()
        ResetScroll()
        ui.shownTab = id
        -- the Quests tab opens on the quest selected in the game's quest log
        if id == TAB_QUESTS then
            local sel = GetQuestLogSelection and GetQuestLogSelection()
            local log = IR.log
            if sel and sel > 0 and log then
                for i = 1, tgetn(log.list) do
                    if log.list[i].index == sel then ui.sel = KeyOf(log.list[i]) end
                end
            end
        end
    end
    Refresh()
end

local function BuildTabs()
    local labels = { "Quests", "Rumors", "Journal" }
    if DIARY then tinsert(labels, "Adventurer's Journal") end
    F.Tabs(W, labels, function(id) SelectTab(id) end)
    F.SelectTab(W, TAB_QUESTS)
end

BuildTop()
BuildList()
BuildParchment()
BuildButtons()
BuildTabs()

-- Ctrl + mouse wheel over the book makes it bigger or smaller; it stays where it is
local function ScaleBy(delta)
    local s = Settings()
    local old = W:GetScale() or 1
    local new = mfloor((old + (delta > 0 and 0.05 or -0.05)) * 100 + 0.5) / 100
    new = mmax(0.6, mmin(1.5, new))
    if new == old then return end
    local x, y = W:GetCenter()
    W:SetScale(new)
    s.scale = new
    if x and y then
        x, y = x * old / new, y * old / new
        W:ClearAllPoints()
        W:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
        s.point, s.relPoint, s.x, s.y = "CENTER", "BOTTOMLEFT", x, y
    end
end
IR.windowScaleBy = ScaleBy

local function WheelScales(f)
    local base = f:GetScript("OnMouseWheel")
    f:EnableMouseWheel(true)
    f:SetScript("OnMouseWheel", function()
        if IsControlKeyDown() then ScaleBy(arg1 or 0)
        elseif base then base() end
    end)
end
WheelScales(W)
WheelScales(listScroll)
WheelScales(detailScroll)

-- live distance and direction while the window is open
local posT, turnT = 0, 0
W:SetScript("OnUpdate", function()
    posT = posT + (arg1 or 0)
    turnT = turnT + (arg1 or 0)
    if posT >= 0.5 then
        posT, turnT = 0, 0
        if ReadPosition() and ui.tab == TAB_RUMORS then
            for i = 1, ROWS do
                local row = rows[i]
                if row.q and row.q.row == "rumor" then row.tag:SetText(RowDistance(row.q) or "") end
            end
        end
        UpdateLive()
    elseif turnT >= 0.2 then
        turnT = 0
        UpdateLive()
    end
end)
-- 3.0.6: the lists changed while the window was open but hidden by a scene (ImmersiveDialogUI's
-- conversation, Cinematic Travel's flight, Alt+Z): a quest taken or turned in while talking was
-- missing (or still listed) when the window came back, until the next quest log change
local stale = false
W:SetScript("OnShow", function()
    ReadPosition()
    PlaySound("igQuestLogOpen")
    if stale then
        stale = false
        Refresh()
    end
end)
W:SetScript("OnHide", function()
    PlaySound("igQuestLogClose")
    if ui.search then ui.search:ClearFocus() end
    if ui.note then ui.note:Hide() end
end)

-- ============================================================
-- OPENING, AND TAKING THE PLACE OF BLIZZARD'S QUEST LOG
-- ============================================================

local function Place()
    local s = Settings()
    W:ClearAllPoints()
    if s.point then
        W:SetPoint(s.point, UIParent, s.relPoint or s.point, s.x or 0, s.y or 0)
    else
        W:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
    end
    W:SetScale(Settings().scale or 1)
end

local function Open(which)
    local id = TAB_NAMES[which or "rumors"] or TAB_RUMORS
    if id == TAB_QUESTS then IR.log = A.QuestLogSnapshot() end
    if not W:IsShown() then
        Place()
        W:Show()
    end
    SelectTab(id)
end

local function Toggle(which)
    local id = TAB_NAMES[which or "rumors"] or TAB_RUMORS
    if W:IsShown() and ui.tab == id then W:Hide() else Open(which) end
end

-- the Adventurer's Journal tab on a day (nil: the newest)
local function ShowDay(i)
    if not DIARY then return end
    if not W:IsShown() then
        Place()
        W:Show()
    end
    ui.shownTab = nil   -- like the journal's own book: no search, the newest page unless a day is asked for
    SelectTab(TAB_DIARY)
    if i then
        ui.sel = "day:" .. i
        Refresh()
        local _, pos = FindItem(ui.sel)
        if pos then
            ScrollTo(pos)
            UpdateList()
        end
    end
end
ui.showDay = ShowDay

-- what the Adventurer's Journal asks of the book (Shift+L, "Read the Day", /journal day)
function InnkeeperRumors_Book(action, arg)
    if not DIARY then return false end
    if action == "toggle" then
        if W:IsShown() and ui.tab == TAB_DIARY then W:Hide() else ShowDay(nil) end
        return true
    elseif action == "day" then
        ShowDay(arg)
        return true
    end
    return false
end

-- a line was written in the Adventurer's Journal
function InnkeeperRumors_DiaryChanged()
    if W:IsVisible() and ui.tab == TAB_DIARY and not (ui.note and ui.note:IsShown()) then Refresh() end
end

local function Replacing() return not Settings().classic end

-- open the Quests tab on a quest of the game's quest log (the tracker, the old board)
local function ShowQuest(index)
    if not Replacing() then return false end
    IR.log = A.QuestLogSnapshot()
    local log = IR.log
    for i = 1, tgetn(log.list) do
        if log.list[i].index == index then
            ui.sel = KeyOf(log.list[i])
            ui.shownTab = TAB_QUESTS
            SelectQuestLogEntry(index)
        end
    end
    if not W:IsShown() then
        Place()
        W:Show()
    end
    ui.tab = TAB_QUESTS
    Look(TAB_QUESTS)
    Refresh()
    local _, pos = FindItem(ui.sel)
    if pos then
        ScrollTo(pos)
        UpdateList()
    end
    return true
end

IR.ui = {
    Ready = function() return true end,
    Open = Open,
    Toggle = Toggle,
    ShowQuest = ShowQuest,
    Refresh = function() if W:IsVisible() then Refresh() end end,
    Tab = function() return ui.tab end,
    -- 3.0.5: for the old board's contract (CinematicTravel's campfire mode)
    IsShown = function() return W:IsShown() end,
    Close = function() if W:IsShown() then W:Hide() end end,
}

-- the game hides the quests under a collapsed header from everyone; keep them all open
local function ExpandHeaders()
    if not (GetNumQuestLogEntries and ExpandQuestHeader) then return end
    for i = 1, (GetNumQuestLogEntries() or 0) do
        local _, _, _, isHeader, isCollapsed = GetQuestLogTitle(i)
        if isHeader and isCollapsed then
            ExpandQuestHeader(0)
            return
        end
    end
end

-- a quest taken, moved on or turned in: the lists change
local baseLog = IR.onLogUpdated
IR.onLogUpdated = function(log)
    if baseLog then baseLog(log) end
    if Replacing() then ExpandHeaders() end
    if W:IsVisible() then Refresh() else stale = true end
end
local basePin = IR.onPinChanged
IR.onPinChanged = function(title)
    if basePin then basePin(title) end
    if W:IsVisible() then UpdateList() UpdateButtons() else stale = true end
end

-- whatever opens Blizzard's quest log opens this window instead (one frame later, so the
-- game's own panel code has finished)
local redirect = CreateFrame("Frame")
redirect:Hide()
redirect:SetScript("OnUpdate", function()
    this:Hide()
    if QuestLogFrame and QuestLogFrame:IsShown() and Replacing() and not ui.classicOnce then
        local sel = GetQuestLogSelection and GetQuestLogSelection() or 0
        HideUIPanel(QuestLogFrame)
        if sel > 0 then ShowQuest(sel) else Open("quests") end
    end
end)

local hooked = false
local function HookQuestLog()
    if hooked then return end
    hooked = true
    if ToggleQuestLog then
        local orig = ToggleQuestLog
        ToggleQuestLog = function()
            if not Replacing() then return orig() end
            Toggle("quests")
        end
    end
    if QuestLogFrame then
        local origShow = QuestLogFrame:GetScript("OnShow")
        QuestLogFrame:SetScript("OnShow", function()
            if origShow then origShow() end
            if Replacing() and not ui.classicOnce then redirect:Show() end
        end)
        local origHide = QuestLogFrame:GetScript("OnHide")
        QuestLogFrame:SetScript("OnHide", function()
            if origHide then origHide() end
            ui.classicOnce = nil
        end)
    end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent", function()
    HookQuestLog()
    if Replacing() then ExpandHeaders() end
    -- 2.6: L opens this window, so Shift+L goes to the Adventurer's Journal (once, if free or ours)
    local db = A.GetDB()
    if not db.bind26 and AdventurersJournal_Toggle and SetBinding and GetBindingAction then
        db.bind26 = true
        local cur = GetBindingAction("SHIFT-L") or ""
        if cur == "" or cur == "INNKEEPERRUMORS_TOGGLE" then
            SetBinding("SHIFT-L", "ADVENTURERSJOURNAL_TOGGLE")
            if SaveBindings then SaveBindings(GetCurrentBindingSet and GetCurrentBindingSet() or 1) end
            A.Print("Shift+L now opens your Adventurer's Journal; L opens your quest log.")
        end
    end
end)

-- ============================================================
-- WHAT QUESTS PAY, WHERE YOU HEARD OF THEM
-- ============================================================

-- the rumor a quest came from, if an innkeeper told of it here
local function RumorOf(title)
    if not title or not IR.GetData then return nil end
    local zone = GetRealZoneText()
    local data = IR:GetData(zone)
    if not data or not data.heard or not data.list then return nil end
    for i = 1, tgetn(data.list) do
        local e = data.list[i]
        if e.title == title then return e, data.heard, zone end
    end
    return nil
end

-- for the Adventurer's Journal: what this addon knows of a quest being taken or turned in
function InnkeeperRumors_QuestContext(kind, title)
    title = title and A.CleanTitle(title)
    if not title then return nil end
    if kind == "accept" then
        local o = Origins()[title]
        if o then return { rumorFrom = o.who, zone = o.zone } end
        local e, heard, zone = RumorOf(title)
        if e then return { rumorFrom = heard.who, zone = zone, giver = e.npc } end
    end
    return nil
end

-- the quest frame shows what a quest pays when it is offered and when it is turned in
local function LearnFromQuestFrame()
    local title = GetTitleText and A.CleanTitle(GetTitleText())
    local qid = title and title ~= "" and A.GuessQuestID(title)
    if not qid then return end
    local rec = { c = {}, r = {} }
    local function item(kind, i, list)
        local link = GetQuestItemLink and GetQuestItemLink(kind, i)
        local name, _, count = GetQuestItemInfo(kind, i)
        link = ItemText(link, name)
        if link then tinsert(list, (kind == "reward" and count and count > 1) and (link .. " x" .. count) or link) end
    end
    for i = 1, (GetNumQuestChoices and GetNumQuestChoices() or 0) do item("choice", i, rec.c) end
    for i = 1, (GetNumQuestRewards and GetNumQuestRewards() or 0) do item("reward", i, rec.r) end
    rec.m = GetRewardMoney and GetRewardMoney() or 0
    if GetRewardSpell then
        local _, spell = GetRewardSpell()
        rec.s = spell
    end
    StoreRewards(qid, rec)
end

local learn = CreateFrame("Frame")
learn:RegisterEvent("QUEST_DETAIL")
learn:RegisterEvent("QUEST_COMPLETE")
learn:SetScript("OnEvent", function() pcall(LearnFromQuestFrame) end)

-- taking a quest you heard of as a rumor: remember who told you
-- (3.0.5: all of it inside pcall, so nothing here can keep the quest from being accepted)
local function RememberOrigin()
    local title = A.CleanTitle(GetTitleText())
    if not title then return end
    local e, heard, zone = RumorOf(title)
    if e and heard and heard.who then Origins()[title] = { who = heard.who, zone = zone, time = time() } end
end
if AcceptQuest then
    local origAccept = AcceptQuest
    AcceptQuest = function(a1, a2, a3)
        pcall(RememberOrigin)
        return origAccept(a1, a2, a3)
    end
end

-- ============================================================
-- COMMANDS
-- ============================================================

local baseSlash = SlashCmdList["INNKEEPERRUMORS"]
SlashCmdList["INNKEEPERRUMORS"] = function(msg)
    local _, _, cmd, rest = sfind(slower(msg or ""), "^%s*(%S*)%s*(.-)%s*$")
    local s = Settings()
    if cmd == "journal" then
        Open("journal")
    elseif cmd == "quests" then
        Open("quests")
    elseif (cmd == "adventure" or cmd == "diary") and DIARY then
        ShowDay(nil)
    elseif cmd == "classic" then
        -- Blizzard's own quest log, this once
        ui.classicOnce = true
        W:Hide()
        if QuestLogFrame then ShowUIPanel(QuestLogFrame) end
    elseif cmd == "questlog" then
        s.classic = not s.classic
        A.Print(s.classic and "the L key opens Blizzard's quest log again."
            or "the L key opens the Quests tab of this window.")
    elseif cmd == "tabs" then
        A.Print("the tabs hang from the book's frame now; there is nothing to move.")
    elseif cmd == "reset" and rest == "window" then
        s.point, s.relPoint, s.x, s.y, s.tabY, s.tabDrop, s.scale = nil, nil, nil, nil, nil, nil, nil
        Place()
        A.Print("window back in the middle of the screen.")
    else
        baseSlash(msg)
        if cmd == "scale" and tonumber(rest) then
            Settings().scale = A.GetDB().scale
            W:SetScale(Settings().scale or 1)
        end
        if W:IsVisible() then Refresh() end
    end
end

local baseHelp = IR.extraHelp
IR.extraHelp = function()
    if baseHelp then baseHelp() end
    DEFAULT_CHAT_FRAME:AddMessage("  /rumors quests | journal - open the window on that tab (L: Quests)")
    DEFAULT_CHAT_FRAME:AddMessage("  /rumors questlog - L opens this window or Blizzard's quest log")
    DEFAULT_CHAT_FRAME:AddMessage("  /rumors classic - Blizzard's quest log, this once")
    DEFAULT_CHAT_FRAME:AddMessage("  Ctrl + mouse wheel over the book - bigger or smaller (/rumors reset window)")
    if DIARY then DEFAULT_CHAT_FRAME:AddMessage("  Shift+L or /rumors adventure - the Adventurer's Journal tab") end
    DEFAULT_CHAT_FRAME:AddMessage("  /rumors reset window - put the window back in the middle")
end
