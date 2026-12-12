--[[
    Innkeeper Rumors - quest tracker

    Every quest you carry, on screen. Pinned quests come first, then the quests of the zone
    you are in, with their objectives and where the next step is: "~120 yd ahead, left",
    read from pfQuest's data and turned with your character (no map markers). The rest are
    listed by name under "Elsewhere".

    Blizzard's tracker shows at most five watched quests and only those with objectives;
    pfQuest's shows watched quests and quests whose markers are drawn. This one reads the
    quest log itself, so every quest is listed.

    Fades with SadeEkran when it is installed, and shows for a moment when a quest moves on.
    Written for World of Warcraft 1.12.1 (Lua 5.0).
--]]

local IR = InnkeeperRumors
if not IR or not IR.api then return end
local A = IR.api

local tinsert, tgetn, tsort, tconcat = table.insert, table.getn, table.sort, table.concat
local sfind, sformat, slower = string.find, string.format, string.lower
local mmin, mmax, mfloor, mmod, mdeg, mabs = math.min, math.max, math.floor, math.mod, math.deg, math.abs

local FONT = "Fonts\\FRIZQT__.TTF"
local WIDTH = 300          -- 3.1: the widest the tracker grows by default (longer lines wrap there)
local MIN_WIDTH = 150      -- 3.1: the narrowest it gets
local WIDTH_MIN, WIDTH_MAX = 200, 420   -- 3.1: /rumors tracker width <n>
local EDGE = 6             -- 3.1: room left of the longest line
local HEAD_INSET = 20      -- 3.1: the title ends left of the fold button
-- 3.0: Folio's tracker art: a gold bar under "Quests", darker bars under the groups, and a
-- round mark before each quest (dots while you work on it, a "?" when it is ready)
local F = Folio
local PAD = 20             -- room for the mark before a quest
local MAX_LINES = 32
local SHOW_FOR = 6         -- seconds the tracker stays visible after a quest moves on
local POS_EVERY = 0.5      -- seconds between position reads
local TURN_EVERY = 0.2     -- seconds between facing reads
local SIZE_MIN, SIZE_MAX, SIZE_DEFAULT = 9, 16, 11

local C_HEADER = { 1, 0.82, 0 }
local C_ZONE   = { 0.85, 0.7, 0.45 }
local C_OBJ    = { 0.88, 0.88, 0.88 }
local C_DONE   = { 0.5, 0.8, 0.5 }
local C_HINT   = { 0.78, 0.66, 0.42 }
local C_READY  = { 0.35, 1, 0.35 }

local function Settings()
    local db = A.GetDB()
    if type(db.tracker) ~= "table" then db.tracker = { on = true } end
    if type(db.tracker.pinned) ~= "table" then db.tracker.pinned = {} end
    return db.tracker
end

local function Size() return Settings().size or SIZE_DEFAULT end
-- 3.1: the widest the tracker may grow
local function MaxW() return Settings().width or WIDTH end
-- 2.6: two lines a quest (title with where; what is left to do) unless the full list is asked for
local function Compact() return Settings().layout ~= "full" end
local function LineH() return Size() + 5 end

-- ============================================================
-- WHERE AM I, WHICH WAY DO I FACE
-- ============================================================

-- the position without moving the world map around: the map is set to this zone only
-- when it shows another one (every map change fires WORLD_MAP_UPDATE for other addons)
local mapAt = {}
local function FastPos()
    if WorldMapFrame and WorldMapFrame:IsVisible() then return nil end
    local zone = GetRealZoneText()
    if not zone or zone == "" then return nil end
    local c = GetCurrentMapContinent and GetCurrentMapContinent()
    local z = GetCurrentMapZone and GetCurrentMapZone()
    if mapAt.zone ~= zone or mapAt.c ~= c or mapAt.z ~= z or c == nil then
        SetMapToCurrentZone()
        mapAt.zone = zone
        mapAt.c = GetCurrentMapContinent and GetCurrentMapContinent()
        mapAt.z = GetCurrentMapZone and GetCurrentMapZone()
    end
    local x, y = GetPlayerMapPosition("player")
    if x and y and (x > 0 or y > 0) then return x * 100, y * 100, zone end
    return nil
end
A.FastPos = FastPos

-- radians, counter-clockwise from north: pfQuest reads it from the minimap arrow
local function Facing()
    local f = pfQuestCompat and pfQuestCompat.GetPlayerFacing
    if not f then return nil end
    local ok, v = pcall(f)
    if ok and type(v) == "number" then return v end
    return nil
end

local DIRS = { "N", "NE", "E", "SE", "S", "SW", "W", "NW" }
local TURNS = { "ahead", "ahead, left", "to your left", "behind, left",
                "behind you", "behind, right", "to your right", "ahead, right" }

local function Rounded(d)
    local step = 5
    if d >= 300 then step = 50 elseif d >= 100 then step = 10 end
    return mfloor(d / step + 0.5) * step
end

-- h: { d = yards, a = bearing (degrees clockwise from north) } or { zone = name }
local function Where(h, facing)
    if not h then return nil end
    if h.zone then return "in " .. h.zone end
    if not h.d then return nil end
    if h.d < 25 then return "right here" end
    local dir
    if facing and Settings().compass ~= true then
        local rel = mmod((360 - h.a) - mdeg(facing), 360)
        if rel < 0 then rel = rel + 360 end
        dir = TURNS[mmod(mfloor((rel + 22.5) / 45), 8) + 1]
    else
        dir = DIRS[mmod(mfloor((h.a + 22.5) / 45), 8) + 1]
    end
    return sformat("~%d yd %s", Rounded(h.d), dir)
end

-- ============================================================
-- FRAME
-- ============================================================

local T = CreateFrame("Frame", "InnkeeperRumorTracker", UIParent)
T:SetWidth(WIDTH)
T:SetHeight(20)
T:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -24, -190)
T:SetFrameStrata("LOW")
if T.SetClampedToScreen then T:SetClampedToScreen(true) end
T:Hide()
IR.trackerFrame = T

local function Shadow(fs)
    fs:SetShadowColor(0, 0, 0, 1)
    fs:SetShadowOffset(1, -1)
end

-- 3.1: everything is right-aligned against the screen edge; the marks and the fold button make
-- one column on the right, and the tracker is as wide as its longest line (MIN_WIDTH to MaxW())
local header = CreateFrame("Button", "InnkeeperRumorTrackerHeader", T)
header:SetWidth(WIDTH)
header:SetPoint("TOPRIGHT", T, "TOPRIGHT", 0, 0)
header:RegisterForClicks("LeftButtonUp", "RightButtonUp")
header:RegisterForDrag("LeftButton")
header:EnableMouseWheel(true)
header.text = header:CreateFontString(nil, "OVERLAY")
header.text:SetPoint("TOPRIGHT", header, "TOPRIGHT", -HEAD_INSET, 0)
header.text:SetWidth(WIDTH - HEAD_INSET)
header.text:SetJustifyH("RIGHT")
header.text:SetTextColor(C_HEADER[1], C_HEADER[2], C_HEADER[3])
Shadow(header.text)

-- the gold bar under the header, and the fold button at its end
header.bar = header:CreateTexture(nil, "BACKGROUND")
header.bar:SetTexture(F.TEX .. "tracker")
header.bar:SetTexCoord(0.552914, 0.000977, 0.470703, 0.626953)   -- 3.1: mirrored
header.bar:SetPoint("TOPLEFT", header, "TOPLEFT", -6, 5)
header.bar:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", 10, -6)
header.fold = header:CreateTexture(nil, "OVERLAY")
header.fold:SetTexture(F.TEX .. "tracker")
header.fold:SetWidth(14)
header.fold:SetHeight(14)
header.fold:SetPoint("RIGHT", header, "RIGHT", -2, 0)
local function HeaderFold(folded)
    if folded then
        header.fold:SetTexCoord(0.883789, 0.918945, 0.314453, 0.388672)
    else
        header.fold:SetTexCoord(0.928711, 0.963867, 0.115234, 0.189453)
    end
end

local function SizeHeader()
    local h = LineH() + 3
    header:SetHeight(h)
    header.text:SetHeight(h)
    header.text:SetFont(FONT, Size() + 2)
    header.text:ClearAllPoints()
    header.text:SetPoint("TOPRIGHT", header, "TOPRIGHT", -HEAD_INSET, 0)
end
SizeHeader()

-- 2.7: the tracker stays against the right edge of the screen; dragging moves it up or down
local RIGHT_GAP, TOP_DEFAULT = 24, -190
local function Top() return Settings().top or TOP_DEFAULT end
local function PlaceTracker(top)
    T:ClearAllPoints()
    T:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -RIGHT_GAP, top)
end
-- 2.8.1: dragging, done by hand: the tracker follows the cursor up and down only.
-- Why it used to stay on the mouse: while you dragged, the cursor could leave the tracker
-- (it cannot follow sideways), SadeEkran faded it, and a faded tracker turned its mouse
-- off, so the game never told it the button came up. Now it never fades or goes deaf while
-- it is held, and a screen-wide catcher puts it down on the next click whatever happens.
local drag            -- { cursor y at the start, top at the start, top now, time }
local DRAG_MAX = 20   -- seconds: nobody holds it this long
local mover = CreateFrame("Frame", nil, UIParent)
mover:Hide()
local catcher = CreateFrame("Frame", "InnkeeperRumorTrackerCatcher", UIParent)
catcher:SetFrameStrata("FULLSCREEN_DIALOG")
catcher:SetAllPoints(UIParent)
catcher:EnableMouse(true)
catcher:Hide()

local function ScreenRoom()
    local scale = T:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local screen = (UIParent:GetHeight() or 768) / scale
    return mmax(0, screen - (T:GetHeight() or 0))
end

local function Follow()
    if not drag then return end
    local _, cy = GetCursorPosition()
    local y = drag[2] + ((cy or drag[1]) - drag[1]) / T:GetEffectiveScale()
    y = mmin(0, mmax(-ScreenRoom(), y))
    drag[3] = y
    PlaceTracker(y)
end

local function DropTracker()
    mover:Hide()
    catcher:Hide()
    if not drag then return end
    Follow()
    Settings().top = drag[3]
    drag = nil
    T.moving = nil
    PlaceTracker(Top())
end
IR.trackerDrop = DropTracker

local function PickUp()
    if drag then DropTracker() return end
    local _, cy = GetCursorPosition()
    drag = { cy or 0, Top(), Top(), GetTime() }
    T.moving = true
    mover:Show()
    catcher:Show()
end

mover:SetScript("OnUpdate", function()
    if not drag then this:Hide() return end
    -- the button is known to be up (later clients can tell), or it was held far too long
    if (IsMouseButtonDown and not IsMouseButtonDown("LeftButton")) or GetTime() - drag[4] > DRAG_MAX then
        DropTracker()
        return
    end
    Follow()
end)
catcher:SetScript("OnMouseDown", DropTracker)
catcher:SetScript("OnMouseUp", DropTracker)
catcher:SetScript("OnHide", function() if drag and not mover:IsShown() then DropTracker() end end)

header:SetScript("OnDragStart", PickUp)
header:SetScript("OnDragStop", DropTracker)
header:SetScript("OnMouseUp", DropTracker)
header:SetScript("OnHide", DropTracker)
header:SetScript("OnEnter", function()
    GameTooltip:SetOwner(this, "ANCHOR_LEFT")
    GameTooltip:SetText("Quests")
    GameTooltip:AddLine("Click: fold or unfold", 1, 1, 1)
    GameTooltip:AddLine("Right-click: your quest log", 1, 1, 1)
    GameTooltip:AddLine("Mouse wheel: text size (now " .. Size() .. ")", 1, 1, 1)
    GameTooltip:AddLine("Drag: move up or down", 0.7, 0.7, 0.7)
    GameTooltip:Show()
end)
header:SetScript("OnLeave", function() GameTooltip:Hide() end)

local function OpenLog()
    if IR.ui and IR.ui.Ready and IR.ui.Ready() then IR.ui.Open("quests") else A.ShowTaken() end
end

-- ============================================================
-- PINS
-- ============================================================

local function IsPinned(title)
    return title and Settings().pinned[title] and true or false
end

local function TogglePin(title)
    if not title then return end
    local p = Settings().pinned
    if p[title] then p[title] = nil else p[title] = true end
    if IR.trackerUpdate then IR.trackerUpdate() end
    if IR.onPinChanged then IR.onPinChanged(title) end
end
IR.trackerIsPinned = IsPinned
IR.trackerTogglePin = TogglePin

-- ============================================================
-- LINES
-- ============================================================

local lines = {}

local function LineClick()
    local e = this.e
    if this.kind == "others" then
        local s = Settings()
        local folded = s.othersFolded
        if folded == nil then folded = Compact() end
        s.othersFolded = not folded
        IR.trackerUpdate()
        return
    end
    if not e then return end
    if arg1 == "RightButton" then
        TogglePin(e.title)
    elseif IsShiftKeyDown() then
        A.LinkQuest(e)
    else
        A.OpenQuestLog(e.index)
    end
end

local function LineEnter()
    if this.e then
        A.TakenTooltip(this, this.e)
        GameTooltip:AddLine(IsPinned(this.e.title) and "Right-click: unpin" or "Right-click: pin to the top",
            0.6, 0.6, 0.6)
        GameTooltip:Show()
    elseif this.kind == "others" then
        GameTooltip:SetOwner(this, "ANCHOR_LEFT")
        GameTooltip:SetText("Quests in other zones")
        GameTooltip:AddLine("Click: show or hide the list", 1, 1, 1)
        GameTooltip:Show()
    end
end

local function GetLine(i)
    if lines[i] then return lines[i] end
    local b = CreateFrame("Button", nil, T)
    b:SetWidth(WIDTH)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    -- a group's bar, and a quest's round mark (its disc and what is on it)
    b.bar = b:CreateTexture(nil, "BACKGROUND")
    b.bar:SetTexture(F.TEX .. "tracker")
    b.bar:SetTexCoord(0.000977, 0.552914, 0.630859, 0.748047)
    b.bar:SetPoint("TOPLEFT", b, "TOPLEFT", -4, 3)
    b.bar:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 8, -4)
    b.bar:Hide()
    b.disc = b:CreateTexture(nil, "ARTWORK")
    b.disc:SetTexture(F.TEX .. "poi")
    b.disc:SetPoint("RIGHT", b, "RIGHT", 1, 0)
    b.disc:Hide()
    b.mark = b:CreateTexture(nil, "OVERLAY")
    b.mark:SetPoint("CENTER", b.disc, "CENTER", 0, 0)
    b.mark:Hide()
    b.text = b:CreateFontString(nil, "OVERLAY")
    b.text:SetPoint("TOPRIGHT", b, "TOPRIGHT", 0, 0)
    b.text:SetJustifyH("RIGHT")
    Shadow(b.text)
    b:SetScript("OnClick", LineClick)
    b:SetScript("OnEnter", LineEnter)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    if T.mouseOn == false then b:EnableMouse(false) end
    lines[i] = b
    return b
end

-- one line of text; indent in pixels, size relative to the base text size
local function SetLine(i, y, text, color, indent, bigger, e, kind)
    local b = GetLine(i)
    local lh = LineH()
    b:ClearAllPoints()
    b:SetPoint("TOPRIGHT", T, "TOPRIGHT", 0, y)
    b:SetHeight(lh)
    b.text:SetFont(FONT, Size() + (bigger or 0))
    b.text:ClearAllPoints()
    -- a quest and its lines stand in from the right, to leave room for its mark; a group label
    -- sits on its bar (3.1: the indent is from the right edge now)
    local pad = (e and kind ~= "others") and PAD or ((kind == "label" or kind == "others") and 4 or 0)
    indent = (indent or 0) + pad
    b.text:SetPoint("TOPRIGHT", b, "TOPRIGHT", -indent, 0)
    b.text:SetWidth(MaxW() - indent)
    b.indent = indent
    if kind == "label" or kind == "others" then b.bar:Show() else b.bar:Hide() end
    -- the mark: on the first line of a quest of this zone (not the short list of others)
    if e and kind == "quest" and indent == PAD then
        local size = lh + 3
        b.disc:SetWidth(size)
        b.disc:SetHeight(size)
        if e.complete then
            b.disc:SetTexCoord(0.384766, 0.509766, 0.261719, 0.511719)   -- gold, with a dark "?"
            b.mark:SetTexture(F.TEX .. "poi")
            b.mark:SetTexCoord(0.255859, 0.380859, 0.003906, 0.253906)
            b.mark:SetWidth(size * 0.9)
            b.mark:SetHeight(size * 0.9)
            b.mark:SetVertexColor(0.30, 0.14, 0.02)
            b.mark:Show()
        else
            b.disc:SetTexCoord(0.255859, 0.380859, 0.261719, 0.511719)   -- dark, with dots
            b.mark:SetTexture(F.TEX .. "poi-dots")
            b.mark:SetTexCoord(0.261719, 0.511719, 0.007812, 0.507812)
            b.mark:SetWidth(size * 0.8)
            b.mark:SetHeight(size * 0.8)
            if e.failed then b.mark:SetVertexColor(1, 0.3, 0.3) else b.mark:SetVertexColor(1, 1, 1) end
            b.mark:Show()
        end
        b.disc:Show()
    else
        b.disc:Hide()
        b.mark:Hide()
    end
    b.text:SetHeight(lh)
    b.text:SetText(text)
    b.text:SetTextColor(color[1], color[2], color[3])
    b.need = (b.text:GetStringWidth() or 0) + indent + EDGE   -- 3.1: how wide this line wants it
    b.e, b.kind = e, kind
    b:Show()
    return b
end

-- ============================================================
-- WHAT TO SHOW
-- ============================================================

-- quest texts for quests without objectives ("Speak with ..."), read once per quest
local summaries = {}
local function Summary(e)
    local key = e.title .. "#" .. (e.lvl or 0)
    if summaries[key] ~= nil then return summaries[key] or nil end
    -- reading the text selects the quest; never while the quest log is open on screen
    if QuestLogFrame and QuestLogFrame:IsVisible() then return nil end
    if not (GetQuestLogSelection and SelectQuestLogEntry and GetQuestLogQuestText) then
        summaries[key] = false
        return nil
    end
    -- the same select-read-restore pfQuest itself does
    local sel = GetQuestLogSelection()
    SelectQuestLogEntry(e.index)
    local _, objective = GetQuestLogQuestText()
    SelectQuestLogEntry(sel or 0)
    if type(objective) ~= "string" or objective == "" then
        summaries[key] = false
        return nil
    end
    objective = string.gsub(objective, "%s+", " ")
    summaries[key] = objective
    return objective
end

local function ZoneID(name)
    if not name then return nil end
    local m = A.BuildIndex()
    return m and m.zoneIDByName and m.zoneIDByName[name]
end

-- is the quest's work (or its turn-in, once done) in this zone?
local function IsHere(e, zone, zoneID)
    if e.header == zone then return true end
    if not e.qid or not zoneID then return false end
    local MD = A.MD()
    local q = MD and MD.quests[e.qid]
    if not q then return false end
    local info = A.QuestZones(e.qid, q, e.title)
    if e.complete then return info.turnin[zoneID] and true or false end
    return (info.obj[zoneID] or (not info.objMain and info.turnin[zoneID])) and true or false
end

local function Unfinished(e)
    local out = {}
    for i = 1, tgetn(e.objectives) do
        if not e.objectives[i].finished then tinsert(out, e.objectives[i].text) end
    end
    return out
end

local function Mentioned(name, texts)
    if not name then return false end
    for i = 1, tgetn(texts) do
        if sfind(texts[i], name, 1, true) then return true end
    end
    return false
end

-- where the next step of a quest can be done: { name, coordinate list } pairs
local function Targets(e)
    local MD = A.MD()
    local q = MD and e.qid and MD.quests[e.qid]
    if not q then return {} end
    local out = {}
    local function addEnd()
        local en = q["end"]
        if type(en) ~= "table" then return end
        for _, id in pairs(A.ToList(en["U"] or {})) do tinsert(out, { A.NpcName(id), A.UnitCoords(id) }) end
        for _, id in pairs(A.ToList(en["O"] or {})) do tinsert(out, { A.ObjName(id), A.ObjectCoords(id) }) end
    end
    if e.complete or tgetn(e.objectives) == 0 then
        addEnd()
        return out
    end
    local o = q["obj"]
    if type(o) ~= "table" then return out end
    local open = Unfinished(e)
    local function collect(onlyMentioned)
        for _, id in pairs(A.ToList(o["U"] or {})) do
            local name = A.NpcName(id)
            if not onlyMentioned or Mentioned(name, open) then tinsert(out, { name, A.UnitCoords(id) }) end
        end
        for _, id in pairs(A.ToList(o["O"] or {})) do
            local name = A.ObjName(id)
            if not onlyMentioned or Mentioned(name, open) then tinsert(out, { name, A.ObjectCoords(id) }) end
        end
        for _, id in pairs(A.ToList(o["I"] or {})) do
            if not onlyMentioned or Mentioned(A.ItemName(id), open) then
                local src = A.FindItemSources(id)
                for i = 1, tgetn(src) do tinsert(out, { src[i].name, src[i].coords }) end
            end
        end
    end
    collect(true)
    if tgetn(out) == 0 then collect(false) end
    return out
end

local targetCache = {}

-- the nearest place for the next step: { d, a, name }, or { zone } when it is elsewhere
local function Hint(e, zoneID, px, py)
    local key = (e.qid or e.title) .. (e.complete and "+" or "-") .. e.doneCount
    local targets = targetCache[key]
    if not targets then
        targets = Targets(e)
        targetCache[key] = targets
    end
    if tgetn(targets) == 0 then return nil end
    local best, elsewhere
    for i = 1, tgetn(targets) do
        local coords = targets[i][2]
        if type(coords) == "table" then
            if zoneID and px then
                local c = A.NearestCoord(coords, zoneID, px, py, 1e9)
                if c then
                    local d, _, a = A.Offset(zoneID, px, py, c[1], c[2])
                    if d and a and (not best or d < best.d) then best = { d = d, a = a, name = targets[i][1] } end
                end
            end
            if not elsewhere then
                for _, c in pairs(coords) do
                    if type(c) == "table" and type(c[3]) == "number" and c[3] > 0 then
                        elsewhere = c[3]
                        break
                    end
                end
            end
        end
    end
    if best then return best end
    if elsewhere and elsewhere ~= zoneID then
        local name = A.ZoneName(elsewhere)
        if name then return { zone = name } end
    end
    return nil
end

-- ============================================================
-- LAYOUT
-- ============================================================

local pos = {}       -- last known player position (for the quest log's directions): zone, x, y, t
local function SortHere(a, b)
    if a.complete ~= b.complete then return a.complete end
    if a.lvl ~= b.lvl then return a.lvl < b.lvl end
    return a.index < b.index
end

local Build

-- long text never runs off the line: it is measured and wrapped by words
local meter = T:CreateFontString(nil, "OVERLAY")
meter:Hide()
local function Fits(text, width, size)
    meter:SetFont(FONT, size)
    meter:SetText(text)
    return (meter:GetStringWidth() or 0) <= width
end

local function Wrap(text, width, size, maxLines)
    local out, line = {}, nil
    for word in string.gfind(text or "", "%S+") do
        local try = line and (line .. " " .. word) or word
        if not line or Fits(try, width, size) then
            line = try
        else
            tinsert(out, line)
            line = word
        end
    end
    if line then tinsert(out, line) end
    if maxLines and tgetn(out) > maxLines then
        local keep = {}
        for i = 1, maxLines do keep[i] = out[i] end
        keep[maxLines] = keep[maxLines] .. " ..."
        out = keep
    end
    return out
end

-- objectives side by side while they fit ("Raven Claw Talisman 0/1,  Black Feather Quill 0/1")
local function Pack(chunks, width, size)
    local out, line = {}, nil
    for i = 1, tgetn(chunks) do
        local c = chunks[i]
        local try = line and (line .. ",  " .. c)
        if try and Fits(try, width, size) then
            line = try
        else
            if line then tinsert(out, line) end
            if Fits(c, width, size) then
                line = c
            else
                local parts = Wrap(c, width, size)
                for j = 1, tgetn(parts) - 1 do tinsert(out, parts[j]) end
                line = parts[tgetn(parts)]
            end
        end
    end
    if line then tinsert(out, line) end
    return out
end

local function Short(text) return (string.gsub(text, ":%s*(%d+/%d+)%s*$", " %1")) end

-- one entry, on as many lines as it needs (the first line at indent, the rest a little further in)
local function AddLines(add, list, color, indent, bigger, e, kind, gap)
    local first
    for i = 1, tgetn(list) do
        local line = add(list[i], color, i == 1 and indent or indent + 8, bigger, e, kind, i == 1 and gap or nil)
        if not line then return first, false end
        first = first or line
    end
    return first, true
end

local function Detailed(add, e, zone, zoneID, first)
    local size = Size()
    local r, g, b = A.LevelColor(e.lvl)
    local title = Wrap(sformat("[%d] %s", e.lvl or 0, e.title), MaxW() - PAD, size + 1, 2)
    local _, ok = AddLines(add, title, { r, g, b }, 0, 1, e, "quest", not first and 4 or 0)
    if not ok then return false end
    local w = MaxW() - 10 - PAD
    if e.complete then
        local tname = e.qid and A.TurnInInfo(e.qid, zone)
        AddLines(add, Wrap(tname and ("Ready - turn in to " .. tname) or "Ready to turn in", w, size), C_READY, 10, 0, e)
    elseif e.failed then
        add("Failed", { 1, 0.35, 0.35 }, 10, 0, e)
    elseif tgetn(e.objectives) > 0 then
        if Compact() then
            -- what is left, packed: finished objectives are not listed
            local chunks = {}
            for j = 1, tgetn(e.objectives) do
                local o = e.objectives[j]
                if not o.finished then tinsert(chunks, Short(o.text)) end
            end
            if tgetn(chunks) == 0 then
                add("All done - find who asked for it", C_DONE, 10, 0, e)
            else
                AddLines(add, Pack(chunks, w, size), C_OBJ, 10, 0, e)
            end
        else
            for j = 1, tgetn(e.objectives) do
                local o = e.objectives[j]
                AddLines(add, Wrap(o.text, w, size, 2), o.finished and C_DONE or C_OBJ, 10, 0, e)
            end
        end
    else
        local text = Summary(e)
        if text then AddLines(add, Wrap(text, w, size, 3), C_OBJ, 10, 0, e) end
    end
    return true
end

-- 3.1: as wide as the longest line, between MIN_WIDTH and MaxW(); anchored on the right, so it
-- grows and shrinks to the left
local function FitWidth(n)
    local want = (header.text:GetStringWidth() or 0) + HEAD_INSET + EDGE
    for i = 1, n do
        local need = lines[i].need or 0
        if need > want then want = need end
    end
    local width = mfloor(mmax(MIN_WIDTH, mmin(MaxW(), want)) + 0.5)
    T:SetWidth(width)
    header:SetWidth(width)
    header.text:SetWidth(width - HEAD_INSET)
    for i = 1, n do
        local b = lines[i]
        b:SetWidth(width)
        b.text:SetWidth(width - (b.indent or 0))
    end
    T.fitWidth = width
end

Build = function()
    local log = IR.log
    if not log then return end
    local s = Settings()
    local zone = GetRealZoneText() or ""
    local zoneID = ZoneID(zone)

    local pinned, here, others = {}, {}, {}
    for i = 1, tgetn(log.list) do
        local e = log.list[i]
        if s.pinned[e.title] then tinsert(pinned, e)
        elseif IsHere(e, zone, zoneID) then tinsert(here, e)
        else tinsert(others, e) end
    end
    tsort(pinned, SortHere)
    tsort(here, SortHere)
    tsort(others, SortHere)

    SizeHeader()
    local lh = LineH()
    local total = tgetn(log.list)
    local n, y = 0, -(lh + 5)
    header.text:SetWidth(MaxW() - HEAD_INSET)
    header.text:SetText(sformat("Quests  |cffaaaaaa(%d)|r", total))
    HeaderFold(s.folded)
    local function add(text, color, indent, bigger, e, kind, gap)
        if n >= MAX_LINES then return nil end
        if gap then y = y - gap end
        n = n + 1
        local line = SetLine(n, y, text, color, indent, bigger, e, kind)
        y = y - lh
        return line
    end

    if not s.folded then
        if total == 0 then
            add("Your quest log is empty.", C_OBJ, 0, 0)
        end
        local np = tgetn(pinned)
        if np > 0 then
            add("Pinned", C_ZONE, 0, 0, nil, "label")
            for i = 1, np do
                if not Detailed(add, pinned[i], zone, zoneID, i == 1) then break end
            end
            if tgetn(here) > 0 then add(zone, C_ZONE, 0, 0, nil, "label", 9) end
        end
        for i = 1, tgetn(here) do
            if not Detailed(add, here[i], zone, zoneID, i == 1) then break end
        end

        local othersFolded = s.othersFolded
        if othersFolded == nil then othersFolded = Compact() end
        if tgetn(others) > 0 then
            local label = sformat("Elsewhere  |cffaaaaaa(%d)%s|r", tgetn(others), othersFolded and "  +" or "")
            add(label, C_ZONE, 0, 0, nil, "others", (np + tgetn(here)) > 0 and 9 or 0)
            if not othersFolded then
                for i = 1, tgetn(others) do
                    local e = others[i]
                    local r, g, b = A.LevelColor(e.lvl)
                    local text = sformat("[%d] %s", e.lvl or 0, e.title)
                    if e.complete then text = text .. " (ready)" end
                    if e.header and e.header ~= "" then text = text .. " - " .. e.header end
                    local _, ok = AddLines(add, Wrap(text, MaxW() - 6 - PAD, Size(), 2), { r * 0.85, g * 0.85, b * 0.85 }, 6, 0, e, "quest")
                    if not ok then break end
                end
            end
        end

        -- the list was cut short: the last line points to the quest log instead
        if n >= MAX_LINES then
            SetLine(n, y + lh, "... more in the quest log (L)", C_ZONE, 0, 0)
        end
    end

    for i = n + 1, tgetn(lines) do lines[i]:Hide() end
    T:SetHeight(-y)
    T.lineCount = n
    FitWidth(n)
end

-- ============================================================
-- VISIBILITY
-- ============================================================

local boostUntil = 0
local alpha = 1

local function SetMouse(on)
    if T.mouseOn == on then return end
    T.mouseOn = on
    header:EnableMouse(on)
    header:EnableMouseWheel(on)
    for i = 1, tgetn(lines) do lines[i]:EnableMouse(on) end
end

-- the quest log is open (L): this window or Blizzard's
local function QuestLogOpen()
    local w = InnkeeperRumorsWindow
    if w and w:IsVisible() then return true end
    return QuestLogFrame and QuestLogFrame:IsVisible() and true or false
end

local function UpdateAlpha(elapsed)
    local goal = 1
    -- 3.0.4: SadeEkran's quest share, so bags and the spellbook (B, P) do not bring it back
    if SadeEkran_GetFactor then goal = SadeEkran_GetFactor("quests") or 1 end
    if GetTime() < boostUntil or T.moving or QuestLogOpen() or (MouseIsOver and MouseIsOver(T)) then goal = 1 end
    if alpha ~= goal then
        local step = (elapsed or 0.1) * 3
        if goal > alpha then alpha = mmin(goal, alpha + step * 2) else alpha = mmax(goal, alpha - step) end
        T:SetAlpha(alpha)
    end
    SetMouse(alpha > 0.05 or T.moving == true)   -- never deaf while it is held
end

-- a quest moved on: show the tracker for a moment
local function Boost()
    boostUntil = GetTime() + SHOW_FOR
end

-- ============================================================
-- UPDATES
-- ============================================================

local lastSig
local function Signature(log)
    local parts = {}
    for i = 1, tgetn(log.list) do
        local e = log.list[i]
        tinsert(parts, e.title .. (e.complete and "!" or "") .. e.doneCount)
        for j = 1, tgetn(e.objectives) do tinsert(parts, e.objectives[j].text) end
    end
    return tconcat(parts, "|")
end

function IR.trackerUpdate()
    if not Settings().on then return end
    Build()
end

IR.onLogUpdated = function(log)
    local s = Settings()
    -- pins of quests that left the log
    if tgetn(log.list) > 0 then
        for title in pairs(s.pinned) do
            if not log.byTitle[title] then s.pinned[title] = nil end
        end
    end
    if not s.on then return end
    local sig = Signature(log)
    if lastSig and sig ~= lastSig then Boost() end
    lastSig = sig
    targetCache = {}
    Build()
end

local function UpdatePosition()
    local x, y, zone = FastPos()
    if not x then return false end
    pos.zone, pos.x, pos.y, pos.t = zone, x, y, GetTime()
    return true
end

-- the quest log asks too, also while the tracker is faded or folded
local function FreshPosition()
    if not pos.x or pos.zone ~= GetRealZoneText() or GetTime() - (pos.t or 0) > 0.3 then UpdatePosition() end
end

-- for the quest log: where the next step of a quest is, and what is there
IR.trackerHint = function(e)
    if not e then return nil end
    FreshPosition()
    local h = Hint(e, ZoneID(pos.zone), pos.x, pos.y)
    if not h then return nil end
    return Where(h, Facing()), h.name
end

-- for the quest log: distance and direction to a place in a zone
IR.trackerWhereTo = function(zoneID, x, y)
    if not zoneID or not x then return nil end
    FreshPosition()
    if not pos.x or ZoneID(pos.zone) ~= zoneID then return nil end
    local d, _, a = A.Offset(zoneID, pos.x, pos.y, x, y)
    if not d then return nil end
    return Where({ d = d, a = a }, Facing())
end

local fadeTimer = 0
T:SetScript("OnUpdate", function()
    fadeTimer = fadeTimer + (arg1 or 0)
    if fadeTimer >= 0.05 then
        UpdateAlpha(fadeTimer)
        fadeTimer = 0
    end
end)

-- Blizzard's own tracker would show the same quests a second time
local hider = CreateFrame("Frame")
hider:Hide()
local function HideBlizzardTracker(hide)
    if not QuestWatchFrame then return end
    if hide then QuestWatchFrame:SetParent(hider) else QuestWatchFrame:SetParent(UIParent) end
end

local function Apply()
    local s = Settings()
    s.point, s.relPoint, s.x, s.y = nil, nil, nil, nil   -- 2.7: free placement is gone
    PlaceTracker(Top())
    T:SetScale(s.scale or 1)
    HideBlizzardTracker(s.on)
    if s.on then
        T:Show()
        Build()
    else
        T:Hide()
    end
end
IR.trackerApply = Apply

local function SetTextSize(n)
    local s = Settings()
    s.size = mmax(SIZE_MIN, mmin(SIZE_MAX, mfloor(n + 0.5)))
    Build()
end

header:SetScript("OnClick", function()
    if arg1 == "RightButton" then
        OpenLog()
        return
    end
    local s = Settings()
    s.folded = not s.folded
    Build()
end)
header:SetScript("OnMouseWheel", function()
    SetTextSize(Size() + (arg1 > 0 and 1 or -1))
    if GameTooltip:IsOwned(this) then
        GameTooltip:SetText("Quests")
        GameTooltip:AddLine("Text size " .. Size(), 1, 1, 1)
        GameTooltip:Show()
    end
end)

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("ZONE_CHANGED_NEW_AREA")
ev:RegisterEvent("PLAYER_LEVEL_UP")
ev:SetScript("OnEvent", function()
    if event == "PLAYER_ENTERING_WORLD" then
        mapAt.zone = nil
        Apply()
    elseif Settings().on then
        if event == "ZONE_CHANGED_NEW_AREA" then
            pos.zone = nil
            mapAt.zone = nil
        end
        Build()
    end
end)

-- ============================================================
-- COMMANDS: /rumors tracker ...
-- ============================================================

local baseSlash = SlashCmdList["INNKEEPERRUMORS"]
SlashCmdList["INNKEEPERRUMORS"] = function(msg)
    local _, _, cmd, rest = sfind(slower(msg or ""), "^%s*(%S*)%s*(.-)%s*$")
    if cmd ~= "tracker" then return baseSlash(msg) end
    local s = Settings()
    local _, _, sub, value = sfind(rest or "", "^(%S*)%s*(.-)$")
    if sub == "" then
        s.on = not s.on
        Apply()
        A.Print("quest tracker " .. (s.on and "on." or "off. Blizzard's tracker is back."))
    elseif sub == "reset" then
        s.top, s.scale, s.size, s.width = nil, nil, nil, nil
        Apply()
        A.Print("quest tracker moved back to its place, default size.")
    elseif sub == "scale" and tonumber(value) then
        s.scale = mmax(0.6, mmin(1.8, tonumber(value)))
        T:SetScale(s.scale)
        A.Print("quest tracker scale " .. s.scale .. ".")
    elseif sub == "size" and tonumber(value) then
        SetTextSize(tonumber(value))
        A.Print("quest tracker text size " .. Size() .. ".")
    elseif sub == "compass" then
        s.compass = not s.compass
        Build()
        A.Print(s.compass and "directions as on a compass (N, NE, E ...)."
            or "directions turn with your character (ahead, left, behind ...).")
    elseif sub == "full" or sub == "compact" then
        s.layout = (sub == "full") and "full" or nil
        Build()
        A.Print(s.layout == "full" and "quest tracker: every objective on its own line, with the direction under it."
            or "quest tracker: two lines a quest, the direction next to the title.")
    elseif sub == "width" and tonumber(value) then
        s.width = mfloor(mmax(WIDTH_MIN, mmin(WIDTH_MAX, tonumber(value))) + 0.5)
        if s.width == WIDTH then s.width = nil end
        Build()
        A.Print("the quest tracker grows up to " .. MaxW() .. " wide for long lines (" .. WIDTH .. " by default).")
    elseif sub == "unpin" then
        s.pinned = {}
        Build()
        A.Print("every quest unpinned.")
    else
        A.Print("usage: /rumors tracker [reset | size 9-16 | scale 0.6-1.8 | width 200-420 | compass | full | compact | unpin]")
    end
end

IR.extraHelp = function()
    DEFAULT_CHAT_FRAME:AddMessage("  /rumors tracker - quest tracker on or off")
    DEFAULT_CHAT_FRAME:AddMessage("  /rumors tracker size <9-16> - text size (or the mouse wheel on its title)")
    DEFAULT_CHAT_FRAME:AddMessage("  /rumors tracker reset | scale <0.6-1.8> - its place and scale")
    DEFAULT_CHAT_FRAME:AddMessage("  /rumors tracker width <200-420> - how wide it may grow for long lines (300)")
    DEFAULT_CHAT_FRAME:AddMessage("  /rumors tracker compass - N/E/S/W instead of ahead/left/right")
    DEFAULT_CHAT_FRAME:AddMessage("  /rumors tracker full | compact - every objective on a line, or two lines a quest")
    DEFAULT_CHAT_FRAME:AddMessage("  /rumors tracker unpin - unpin every quest (right-click a quest to pin it)")
end
