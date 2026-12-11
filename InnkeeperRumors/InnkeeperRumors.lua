--[[
    Innkeeper Rumors 2.0 - an RPG notice board driven by pfQuest.

    Ask an innkeeper or a flight master whether anyone around needs help:
    the board lists the quest givers near them that suit your level.

    Read-only pfQuest consumer: pfQuest tables are never modified.
    Written for World of Warcraft 1.12.1 (Lua 5.0).
--]]

local IR_VERSION = "3.0.5"

-- ============================================================
-- LOCALS (Lua 5.0 names only)
-- ============================================================

local type, pairs, ipairs, next, pcall = type, pairs, ipairs, next, pcall
local tonumber, tostring = tonumber, tostring
local floor, mmin, mmax, mod, sqrt, abs = math.floor, math.min, math.max, math.mod, math.sqrt, math.abs
local atan2, deg, rad, cos, sin = math.atan2, math.deg, math.rad, math.cos, math.sin
local tinsert, tgetn, tconcat, tsort = table.insert, table.getn, table.concat, table.sort
local sfind, slower, supper, sformat = string.find, string.lower, string.upper, string.format
local ssub, slen, sgsub, sgfind = string.sub, string.len, string.gsub, string.gfind

local FONT = "Fonts\\FRIZQT__.TTF"
local CHAT_PREFIX = "|cffffd100Innkeeper Rumors:|r "

local LEVEL_BELOW, LEVEL_ABOVE = 4, 3
local DEFAULT_RADIUS = 35

local ICON_AVAILABLE = "Interface\\GossipFrame\\AvailableQuestIcon"
local ICON_ACTIVE    = "Interface\\GossipFrame\\ActiveQuestIcon"
local ICON_ITEM      = "Interface\\Icons\\INV_Misc_Note_01"
local ICON_OBJECT    = "Interface\\Icons\\INV_Scroll_03"
local ICON_JOURNAL   = "Interface\\Icons\\INV_Misc_Book_09"
local ICON_BOARD     = "Interface\\Icons\\INV_Misc_Note_06"
local ICON_SEARCH    = "Interface\\Icons\\INV_Misc_Spyglass_02"

-- main frame doubles as the event frame; no parent so OnUpdate keeps
-- running while the interface is hidden (Alt+Z)
local IR = CreateFrame("Frame", "InnkeeperRumorsFrame")
InnkeeperRumors = IR
IR.version = IR_VERSION
IR.cache = {}
IR.pending = {}
IR.debug = false

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage(CHAT_PREFIX .. msg)
end

-- ============================================================
-- SAVED DATA
-- ============================================================

local DB
local function GetDB()
    if not DB then
        if type(InnkeeperRumors_DB) ~= "table" then InnkeeperRumors_DB = {} end
        DB = InnkeeperRumors_DB
        DB.heard   = DB.heard or {}     -- [zone] = { x, y, who, time }
        DB.journal = DB.journal or {}   -- completed quests
        DB.hidden  = DB.hidden or {}    -- [qid] = rumors the player chose to ignore
        DB.done    = DB.done or {}      -- [qid] = time, turn-ins seen by this addon
        DB.doneT   = DB.doneT or {}     -- v1 legacy: completed titles (prerequisites only)
    end
    return DB
end

-- ============================================================
-- TEXT HELPERS
-- ============================================================

local function CleanTitle(t)
    if not t then return nil end
    return (sgsub(t, "^%[[^%]]*%]%s*", ""))
end

local function FormatDate(t)
    if not t or t == 0 or not date then return "" end
    local ok, res = pcall(date, "%d %b %Y", t)
    if ok and res then return res end
    return ""
end

local function FormatAgo(t)
    if not t or t == 0 then return nil end
    local d = time() - t
    if d < 90 then return "just now" end
    if d < 3600 then return floor(d / 60) .. " min ago" end
    if d < 86400 then return floor(d / 3600) .. " h ago" end
    return FormatDate(t)
end

-- quest text tokens: $N name, $C class, $R race, $B line break, $G male:female;
local function QuestText(s, maxLen)
    if type(s) ~= "string" or s == "" then return nil end
    local sex = UnitSex and UnitSex("player")
    local female = (sex == 3) or (sex == 1)
    s = sgsub(s, "%$[Gg]%s*([^:;]*):([^;]*);", female and "%2" or "%1")
    s = sgsub(s, "%$[Bb]", " ")
    s = sgsub(s, "%$[Nn]", UnitName("player") or "")
    s = sgsub(s, "%$[Cc]", slower(UnitClass("player") or ""))
    s = sgsub(s, "%$[Rr]", UnitRace("player") or "")
    s = sgsub(s, "%s%s+", " ")
    if maxLen and slen(s) > maxLen then
        s = ssub(s, 1, maxLen - 3) .. "..."
    end
    return s
end

-- ============================================================
-- pfQuest DATA INDEX
-- ============================================================

local MD
local EMPTY_MD = {
    quests = {}, units = {}, objects = {}, items = {}, refloot = {}, areatrigger = {}, qzones = {},
    zoneByID = {}, zoneIDByName = {}, subzones = {}, zoneSize = {}, titles = {},
}
local vpMerged = true   -- pfQuest-vanillaplus writes its data into pfQuest itself

local function SafeTable(t) if type(t) == "table" then return t end return {} end

local function ToList(v)
    if type(v) == "table" then return v end
    return { v }
end

-- pfQuest's table for a database. pfQuest-vanillaplus normally patches its
-- entries straight into it; only when that has not happened is a merged
-- copy built here.
local function DataSource(db)
    local root = pfDB and pfDB[db]
    local base = SafeTable(root and root["data"])
    local vp = root and root["data-vanillaplus"]
    if type(vp) ~= "table" or not next(vp) then return base end

    local merged = true
    for k, v in pairs(vp) do
        if type(v) == "table" then merged = (base[k] == v) break end
    end
    if merged then return base end

    if db == "quests" then vpMerged = false end
    local out = {}
    for k, v in pairs(base) do out[k] = v end
    for k, v in pairs(vp) do
        if type(v) == "table" then out[k] = v
        elseif v == "_" then out[k] = nil end
    end
    return out
end

local function BuildIndex()
    if MD then return MD end
    if type(pfDB) ~= "table" then return EMPTY_MD end

    local m = { zoneByID = {}, zoneIDByName = {}, subzones = {}, titles = {} }
    m.quests  = DataSource("quests")
    m.units   = DataSource("units")
    m.objects = DataSource("objects")
    m.items   = DataSource("items")
    m.refloot = DataSource("refloot")
    m.areatrigger = DataSource("areatrigger")
    m.qzones = {}
    m.zoneSize = SafeTable(pfDB["minimap"])   -- [zone] = { width, height } in yards

    -- zone names: several IDs can share a name (Westfall 40/206, Alterac
    -- Valley 2597/2839); the ID that has a map is the one coordinates use
    local zl = pfDB["zones"] and pfDB["zones"]["loc"]
    for id, name in pairs(SafeTable(zl)) do
        if type(name) == "string" then
            m.zoneByID[id] = name
            local cur = m.zoneIDByName[name]
            if not cur or (m.zoneSize[id] and not m.zoneSize[cur]) then
                m.zoneIDByName[name] = id
            end
        end
    end

    -- sub-zone boxes: zones.data[id] = { parent, width, height, centerX, centerY }
    local zd = pfDB["zones"] and pfDB["zones"]["data"]
    for id, z in pairs(SafeTable(zd)) do
        if type(z) == "table" and type(z[1]) == "number" and z[1] > 0
           and z[2] and z[3] and z[4] and z[5] and m.zoneByID[id] then
            local list = m.subzones[z[1]]
            if not list then list = {} m.subzones[z[1]] = list end
            tinsert(list, { name = m.zoneByID[id], hw = mmax(z[2] / 2, 0.5),
                            hh = mmax(z[3] / 2, 0.5), x = z[4], y = z[5] })
        end
    end

    MD = m
    return MD
end

local function PfReady()
    local m = BuildIndex()
    return m ~= EMPTY_MD and next(m.quests) ~= nil
end

-- ============================================================
-- NAMES
-- ============================================================

local function LocByID(db, id)
    local root = pfDB and pfDB[db]
    if not root then return nil end
    if not vpMerged then
        local vp = root["enUS-vanillaplus"]
        local v = vp and vp[id]
        if v ~= nil and v ~= "_" then return v end
    end
    local loc = root["loc"]
    return loc and loc[id]
end

local function QuestLoc(qid)
    local l = LocByID("quests", qid)
    if type(l) == "table" then return l end
    return nil
end

local function QuestTitle(qid)
    local l = QuestLoc(qid)
    return l and l["T"]
end

local function NpcName(id)
    local n = LocByID("units", id)
    if type(n) == "string" then return n end
    return "Unknown"
end

local function ObjName(id)
    local n = LocByID("objects", id)
    if type(n) == "string" then return n end
    return "Object"
end

local function ItemName(id)
    local n = LocByID("items", id)
    if type(n) == "string" then return n end
    return "Item"
end

local function ZoneName(zid)
    return BuildIndex().zoneByID[zid] or ("Zone " .. tostring(zid))
end

-- title -> { qid, ... }, built on first use
local function TitleIndex()
    local m = BuildIndex()
    if m == EMPTY_MD then return {} end
    if not m.titlesBuilt then
        for qid in pairs(m.quests) do
            local t = QuestTitle(qid)
            if t then
                local list = m.titles[t]
                if not list then list = {} m.titles[t] = list end
                tinsert(list, qid)
            end
        end
        m.titlesBuilt = true
    end
    return m.titles
end

-- ============================================================
-- PLACES & DISTANCES
-- ============================================================

-- capitals and the zone around them count as one place
local LINKED = {
    [1519] = 12, [12] = 1519,       -- Stormwind City / Elwynn Forest
    [1537] = 1, [1] = 1537,         -- Ironforge / Dun Morogh
    [1657] = 141, [141] = 1657,     -- Darnassus / Teldrassil
    [1637] = 14, [14] = 1637,       -- Orgrimmar / Durotar
    [1638] = 215, [215] = 1638,     -- Thunder Bluff / Mulgore
    [1497] = 85, [85] = 1497,       -- Undercity / Tirisfal Glades
}

local function SubzoneAt(zoneID, x, y)
    local list = MD and MD.subzones[zoneID]
    if not list or not x or not y then return nil end
    local best, bestScore
    for i = 1, tgetn(list) do
        local s = list[i]
        local score = mmax(abs(x - s.x) / s.hw, abs(y - s.y) / s.hh)
        if not bestScore or score < bestScore then best, bestScore = s, score end
    end
    if not best or bestScore > 1.6 then return nil end
    if bestScore <= 1 then return best.name end
    return "near " .. best.name
end

-- the place name for a spot; spots inside a capital fall back to the capital's own map
-- (pfQuest lists e.g. Darnassus NPCs on the Teldrassil map too, where no subzone covers them)
local function PlaceName(coords, zoneID, x, y)
    local sub = SubzoneAt(zoneID, x, y)
    if sub then return sub end
    local link = LINKED[zoneID]
    if not link or type(coords) ~= "table" then return nil end
    for _, c in pairs(coords) do
        if type(c) == "table" and c[3] == link then
            local city = ZoneName(link)
            local inner = SubzoneAt(link, c[1], c[2])
            if inner and city then return inner .. ", " .. city end
            return city
        end
    end
    return nil
end

local DIRS = { "N", "NE", "E", "SE", "S", "SW", "W", "NW" }

-- distance in yards and compass direction from (ox, oy) to (x, y)
local function Offset(zoneID, ox, oy, x, y)
    local size = MD and MD.zoneSize[zoneID]
    if not size or not ox or not oy or not x or not y then return nil end
    local east = (x - ox) / 100 * size[1]
    local south = (y - oy) / 100 * size[2]
    local d = sqrt(east * east + south * south)
    local a = deg(atan2(east, -south))
    if a < 0 then a = a + 360 end
    return d, DIRS[mod(floor((a + 22.5) / 45), 8) + 1], a
end

local function FormatDistance(d, dir)
    if not d then return nil end
    if d < 40 then return "right here" end
    local step = 10
    if d >= 200 then step = 50 end
    return sformat("~%d yd %s", floor(d / step + 0.5) * step, dir or "")
end

local function Coords(x, y)
    if not x or not y then return "" end
    return sformat("%d, %d", floor(x + 0.5), floor(y + 0.5))
end

local function PlayerPos(zoneName)
    if GetRealZoneText() ~= zoneName then return nil end
    SetMapToCurrentZone()
    local x, y = GetPlayerMapPosition("player")
    if x and y and (x > 0 or y > 0) then return x * 100, y * 100 end
    return nil
end

-- ============================================================
-- FILTERS
-- ============================================================

local RACE_BITS = { HUMAN = 1, ORC = 2, DWARF = 4, NIGHTELF = 8, SCOURGE = 16, UNDEAD = 16,
                    TAUREN = 32, GNOME = 64, TROLL = 128 }
local CLASS_BITS = { WARRIOR = 1, PALADIN = 2, HUNTER = 4, ROGUE = 8, PRIEST = 16,
                     SHAMAN = 64, MAGE = 128, WARLOCK = 256, DRUID = 1024 }

-- unknown (custom) races and classes are never filtered out
local function MaskOK(mask, bit)
    if type(mask) ~= "number" or mask <= 0 or not bit then return true end
    return mod(floor(mask / bit), 2) == 1
end

local SKILL_NAMES = {
    [164] = "Blacksmithing", [165] = "Leatherworking", [171] = "Alchemy", [182] = "Herbalism",
    [185] = "Cooking", [186] = "Mining", [197] = "Tailoring", [202] = "Engineering",
    [333] = "Enchanting", [356] = "Fishing", [393] = "Skinning", [129] = "First Aid", [762] = "Riding",
}

local function PlayerSkills()
    local set = {}
    for i = 1, (GetNumSkillLines() or 0) do
        local name, isHeader = GetSkillLineInfo(i)
        if name and not isHeader then set[name] = true end
    end
    return set
end

local function SkillOK(id, skills)
    local name = id and SKILL_NAMES[id]
    if not name then return true end
    return skills[name] and true or false
end

local function FactionOK(fac, playerFaction)
    if not fac or fac == "" or fac == "AH" then return true end
    if playerFaction == "Alliance" and fac == "H" then return false end
    if playerFaction == "Horde" and fac == "A" then return false end
    return true
end

local function IsIgnoredQuest(title)
    if sfind(title, "^A Donation of ") then return true end
    if sfind(title, "^Additional Runecloth") then return true end
    if sfind(title, "Scourge of ") then return true end
    if sfind(title, "Lunar Festival") or sfind(title, " the Elder$") then return true end
    if sfind(title, "Love is in the Air") or sfind(title, "Greatfather Winter") then return true end
    return false
end

-- quests that require exactly one earlier quest: [earlier] = { later, ... }
local function Followers()
    local m = BuildIndex()
    if m == EMPTY_MD then return {} end
    if not m.followers then
        local f = {}
        for qid, q in pairs(m.quests) do
            local pre = type(q) == "table" and q["pre"]
            local only
            if type(pre) == "table" and tgetn(pre) == 1 then only = pre[1]
            elseif type(pre) == "number" then only = pre end
            if only then
                if not f[only] then f[only] = {} end
                tinsert(f[only], qid)
            end
        end
        m.followers = f
    end
    return m.followers
end

local function DoneDirect(qid)
    if pfQuest_history and pfQuest_history[qid] then return true end
    return GetDB().done[qid] and true or false
end

-- a quest also counts as done when a later quest that needs it is done
-- or sits in the quest log (history from before pfQuest was installed)
local function IsCompleted(qid, depth)
    if DoneDirect(qid) then return true end
    depth = depth or 0
    if depth > 12 then return false end
    local later = Followers()[qid]
    if not later then return false end
    local log = IR.log
    for i = 1, tgetn(later) do
        local n = later[i]
        if (log and log.byQid[n]) or IsCompleted(n, depth + 1) then return true end
    end
    return false
end

local function PreDone(pid)
    pid = tonumber(pid) or pid
    if not pid then return false end
    if IsCompleted(pid) then return true end
    local t = QuestTitle(pid)
    if not t then return false end
    if pfQuest_history and pfQuest_history[t] then return true end
    return GetDB().doneT[t] and true or false
end

local function IsUnlocked(q)
    local pre = q["pre"]
    if not pre then return true end
    for _, pid in pairs(ToList(pre)) do
        if PreDone(pid) then return true end
    end
    return false
end

-- ============================================================
-- QUEST DETAILS
-- ============================================================

local function ObjectivesLine(qid)
    local q = MD and MD.quests[qid]
    local o = q and q["obj"]
    if not o then return nil end
    local parts = {}
    local function add(label, ids, namer)
        local names = {}
        for _, id in pairs(ToList(ids)) do tinsert(names, namer(id)) end
        if tgetn(names) > 0 then tinsert(parts, label .. tconcat(names, ", ")) end
    end
    if o["U"] then add("Kill: ", o["U"], NpcName) end
    if o["I"] then add("Collect: ", o["I"], ItemName) end
    if o["O"] then add("Use: ", o["O"], ObjName) end
    if o["A"] then tinsert(parts, "Explore an area") end
    if tgetn(parts) == 0 then return nil end
    return tconcat(parts, "  ·  ")
end

-- name and place of the quest ender; place is relative to boardZone
local function TurnInInfo(qid, boardZone)
    local q = MD and MD.quests[qid]
    local e = q and q["end"]
    if not e then return nil end
    local function place(c)
        if not c or not c[3] or c[3] <= 0 then return nil end
        local sub = SubzoneAt(c[3], c[1], c[2])
        local zone = ZoneName(c[3])
        if sub and zone ~= boardZone then return sub .. ", " .. zone end
        return sub or zone
    end
    if e["U"] then
        local id = ToList(e["U"])[1]
        if id then
            local ud = MD.units[id]
            return NpcName(id), place(ud and ud["coords"] and ud["coords"][1])
        end
    end
    if e["O"] then
        local id = ToList(e["O"])[1]
        if id then
            local od = MD.objects[id]
            return ObjName(id), place(od and od["coords"] and od["coords"][1])
        end
    end
    return nil
end

-- where a quest starts, for the journal and hidden lists
local function GiverInfo(qid)
    local q = MD and MD.quests[qid]
    local st = q and q["start"]
    if not st then return nil end
    local function first(ids, tbl, namer)
        local id = ToList(ids)[1]
        if not id then return nil end
        local d = tbl[id]
        local c = d and d["coords"] and d["coords"][1]
        if not c or not c[3] or c[3] <= 0 then return namer(id) end
        return namer(id), ZoneName(c[3]), PlaceName(d["coords"], c[3], c[1], c[2])
    end
    if st["U"] then return first(st["U"], MD.units, NpcName) end
    if st["O"] then return first(st["O"], MD.objects, ObjName) end
    if st["I"] then return ItemName(ToList(st["I"])[1]) end
    return nil
end

-- ============================================================
-- LOCAL WORK ONLY
-- ============================================================


-- battlegrounds (and Vanilla Plus' Azshara Crater)
local BG_ZONES = { [2597] = true, [3277] = true, [3358] = true, [268] = true }
local PVP_TITLES = { "Warsong Gulch", "Arathi Basin", "Alterac Valley", "Past Victories", "Past Efforts", "Concerted Efforts" }
local PVP_ITEMS = { "Mark of Honor", "Ribbon of Sacrifice", "Talisman of Merit", "Resource Crate" }

local function HasAny(s, list)
    if not s then return false end
    for i = 1, tgetn(list) do
        if sfind(s, list[i], 1, true) then return true end
    end
    return false
end

local function CountCoords(counts, coords)
    for _, c in pairs(SafeTable(coords)) do
        if type(c) == "table" and type(c[3]) == "number" and c[3] > 0 then
            counts[c[3]] = (counts[c[3]] or 0) + 1
        end
    end
end

local function UnitCoords(id) local u = MD.units[id] return type(u) == "table" and u["coords"] end
local function ObjectCoords(id) local o = MD.objects[id] return type(o) == "table" and o["coords"] end

local function CountItem(counts, iid)
    local it = MD.items[iid]
    if type(it) ~= "table" then return end
    for id in pairs(SafeTable(it["U"])) do CountCoords(counts, UnitCoords(id)) end
    for id in pairs(SafeTable(it["V"])) do CountCoords(counts, UnitCoords(id)) end
    for id in pairs(SafeTable(it["O"])) do CountCoords(counts, ObjectCoords(id)) end
    for ref in pairs(SafeTable(it["R"])) do
        local r = MD.refloot[ref]
        if type(r) == "table" then
            for id in pairs(SafeTable(r["U"])) do CountCoords(counts, UnitCoords(id)) end
            for id in pairs(SafeTable(r["O"])) do CountCoords(counts, ObjectCoords(id)) end
        end
    end
end

local function MainZone(counts)
    local best, n = nil, 0
    for z, c in pairs(counts) do
        if c > n then best, n = z, c end
    end
    return best
end

-- where the work of a quest happens (objectives and turn-in), cached
local function QuestZones(qid, q, title)
    local info = MD.qzones[qid]
    if info then return info end
    info = { obj = {}, turnin = {} }

    local o = q["obj"]
    if type(o) == "table" then
        for _, id in pairs(ToList(o["U"] or {})) do CountCoords(info.obj, UnitCoords(id)) end
        for _, id in pairs(ToList(o["O"] or {})) do CountCoords(info.obj, ObjectCoords(id)) end
        for _, id in pairs(ToList(o["I"] or {})) do
            if HasAny(ItemName(id), PVP_ITEMS) then info.pvp = true end
            CountItem(info.obj, id)
        end
        for _, id in pairs(ToList(o["A"] or {})) do
            local a = MD.areatrigger[id]
            CountCoords(info.obj, type(a) == "table" and a["coords"])
        end
    end
    local e = q["end"]
    if type(e) == "table" then
        for _, id in pairs(ToList(e["U"] or {})) do CountCoords(info.turnin, UnitCoords(id)) end
        for _, id in pairs(ToList(e["O"] or {})) do CountCoords(info.turnin, ObjectCoords(id)) end
    end

    -- battleground work: every known objective (or turn-in) place is a battleground
    local function allBG(set)
        local any = false
        for z in pairs(set) do
            if not BG_ZONES[z] then return false end
            any = true
        end
        return any
    end
    if HasAny(title, PVP_TITLES) or allBG(info.obj) or allBG(info.turnin) then info.pvp = true end
    info.objMain = MainZone(info.obj)
    info.endMain = MainZone(info.turnin)

    MD.qzones[qid] = info
    return info
end

-- "local", "far" (+ the zone where the work is) or "pvp"
local function Locality(qid, q, title, here)
    local info = QuestZones(qid, q, title)
    if info.pvp then return "pvp" end
    if info.objMain then
        for z in pairs(info.obj) do if here[z] then return "local" end end
        return "far", info.objMain
    end
    if info.endMain then
        for z in pairs(info.turnin) do if here[z] then return "local" end end
        return "far", info.endMain
    end
    return "local"
end

-- ============================================================
-- SCAN
-- ============================================================

local function NearestCoord(coords, zoneID, ox, oy, rSq)
    local best, bestD
    for _, c in pairs(coords) do
        if type(c) == "table" and c[3] == zoneID and c[1] and c[2] then
            if ox and oy then
                local dx, dy = c[1] - ox, c[2] - oy
                local d = dx * dx + dy * dy
                if d <= rSq and (not bestD or d < bestD) then best, bestD = c, d end
            elseif not best then
                best = c
            end
        end
    end
    return best
end

local function FindItemSources(iid)
    local out = {}
    local it = MD.items[iid]
    if type(it) ~= "table" then return out end
    local function addUnits(list)
        for npc in pairs(SafeTable(list)) do
            local ud = MD.units[npc]
            if ud and ud["coords"] then
                tinsert(out, { kind = "item_drop", name = NpcName(npc), coords = ud["coords"] })
            end
        end
    end
    local function addObjects(list)
        for obj in pairs(SafeTable(list)) do
            local od = MD.objects[obj]
            if od and od["coords"] then
                tinsert(out, { kind = "item_container", name = ObjName(obj), coords = od["coords"] })
            end
        end
    end
    addUnits(it["U"])
    addObjects(it["O"])
    for ref in pairs(SafeTable(it["R"])) do
        local r = MD.refloot[ref]
        if type(r) == "table" then
            addUnits(r["U"])
            addObjects(r["O"])
        end
    end
    return out
end

local function MakeEntry(qid, title, name, kind, c, ox, oy, coords)
    local zoneID = c[3]
    local d, dir = Offset(zoneID, ox, oy, c[1], c[2])
    return {
        row = "rumor", qid = qid, title = title, npc = name, startKind = kind,
        x = c[1], y = c[2], zoneID = zoneID, zoneName = ZoneName(zoneID),
        sub = PlaceName(coords, zoneID, c[1], c[2]), dist = d, dir = dir,
    }
end

local function StarterFor(qid, q, title, zoneID, ox, oy, rSq, faction)
    local st = q["start"]
    if not st then return nil end

    if st["U"] then
        for _, uid in pairs(ToList(st["U"])) do
            local ud = MD.units[uid]
            if ud and ud["coords"] and FactionOK(ud["fac"], faction) then
                local c = NearestCoord(ud["coords"], zoneID, ox, oy, rSq)
                if c then return MakeEntry(qid, title, NpcName(uid), "npc", c, ox, oy, ud["coords"]) end
            end
        end
    end

    if st["O"] then
        for _, oid in pairs(ToList(st["O"])) do
            local od = MD.objects[oid]
            if od and od["coords"] then
                local c = NearestCoord(od["coords"], zoneID, ox, oy, rSq)
                if c then return MakeEntry(qid, title, ObjName(oid), "object", c, ox, oy, od["coords"]) end
            end
        end
    end

    if st["I"] then
        for _, iid in pairs(ToList(st["I"])) do
            local sources = FindItemSources(iid)
            for i = 1, tgetn(sources) do
                local src = sources[i]
                local c = NearestCoord(src.coords, zoneID, ox, oy, rSq)
                if c then
                    local e = MakeEntry(qid, title, src.name, src.kind, c, ox, oy, src.coords)
                    e.itemName = ItemName(iid)
                    return e
                end
            end
        end
    end

    return nil
end

local function ScanQuests(zoneName, ox, oy, radius)
    local out = {}
    if not PfReady() then return out end
    local m = BuildIndex()
    local zoneID = m.zoneIDByName[zoneName]
    if not zoneID then return out end

    local db = GetDB()
    local pLevel = UnitLevel("player")
    local lo, hi = pLevel - LEVEL_BELOW, pLevel + LEVEL_ABOVE
    if db.showLow then lo = 1 end

    local _, raceTok = UnitRace("player")
    local _, classTok = UnitClass("player")
    local rbit = RACE_BITS[supper(raceTok or "")]
    local cbit = CLASS_BITS[supper(classTok or "")]
    local faction = UnitFactionGroup("player")
    local skills = PlayerSkills()
    local r = radius or DEFAULT_RADIUS
    local rSq = r * r
    local seen = {}
    local here = { [zoneID] = true }
    if LINKED[zoneID] then here[LINKED[zoneID]] = true end

    for qid, q in pairs(m.quests) do
        if type(q) == "table" and not q["event"] then
            -- cheap numeric level test first: it rules out most quests
            local minLvl = tonumber(q["min"]) or 1
            local qLvl = tonumber(q["lvl"]) or minLvl
            if qLvl >= lo and qLvl <= hi and minLvl <= pLevel then
                local title = QuestTitle(qid)
                if title and title ~= "" and not sfind(title, "^%[") and not IsIgnoredQuest(title)
                   and MaskOK(q["race"], rbit) and MaskOK(q["class"], cbit)
                   and SkillOK(q["skill"], skills) and not IsCompleted(qid) and IsUnlocked(q) then
                    local e = StarterFor(qid, q, title, zoneID, ox, oy, rSq, faction)
                    if e then
                        local where, farZone = Locality(qid, q, title, here)
                        if where == "local" or (where == "far" and db.showFar) then
                            if where == "far" then e.far = farZone and ZoneName(farZone) or "elsewhere" end
                            e.lvl, e.min = qLvl, minLvl
                            e.pre = q["pre"]
                            local key = e.npc .. "|" .. title
                            if not seen[key] then
                                seen[key] = true
                                tinsert(out, e)
                            end
                        end
                    end
                end
            end
        end
    end
    return out
end

function IR:GetData(zoneName)
    local db = GetDB()
    local heard = zoneName and db.heard[zoneName]
    if not heard then return { list = {}, notHeard = true } end
    local ox, oy = heard.x, heard.y
    local qx = ox and floor(ox / 5) * 5
    local qy = oy and floor(oy / 5) * 5
    local radius = db.radius or DEFAULT_RADIUS
    local key = zoneName .. "|" .. UnitLevel("player") .. "|" .. (qx and (qx .. "," .. qy) or "-")
        .. "|" .. radius .. "|" .. (db.showLow and "low" or "-") .. "|" .. (db.showFar and "far" or "-")
    local cached = self.cache[key]
    if not cached then
        local t0 = GetTime()
        cached = { list = ScanQuests(zoneName, ox, oy, radius), heard = heard }
        self.cache[key] = cached
        if self.debug then
            Print(sformat("scanned %s: %d rumors in %.0f ms", zoneName, tgetn(cached.list), (GetTime() - t0) * 1000))
        end
    end
    return cached
end

function IR:Invalidate()
    self.cache = {}
end

-- ============================================================
-- QUEST LOG SNAPSHOT
-- ============================================================

local function GuessQuestID(title, level)
    local ids = TitleIndex()[title]
    if not ids then return nil end
    local fallback
    for i = 1, tgetn(ids) do
        local qid = ids[i]
        local q = MD.quests[qid]
        if q and tonumber(q["lvl"]) == level then
            if not IsCompleted(qid) then return qid end
            fallback = fallback or qid
        end
    end
    if fallback then return fallback end
    if tgetn(ids) == 1 then return ids[1] end
    return nil
end

local function QuestLogSnapshot()
    local snap = { list = {}, byTitle = {}, byQid = {}, unmapped = {} }

    -- pfQuest already maps quest log entries to quest IDs
    local idByLog = {}
    if pfQuest and type(pfQuest.questlog) == "table" then
        for qid, data in pairs(pfQuest.questlog) do
            if type(qid) == "number" and type(data) == "table" and data.qlogid then
                idByLog[data.qlogid] = qid
            end
        end
    end

    local header
    local n = GetNumQuestLogEntries() or 0
    for i = 1, n do
        local title, level, tag, isHeader, _, isComplete = GetQuestLogTitle(i)
        if title then
            if isHeader then
                header = title
            else
                title = CleanTitle(title)
                local e = {
                    row = "taken", index = i, title = title, lvl = level or 0, tag = tag,
                    header = header, complete = (isComplete == 1), failed = (isComplete == -1),
                }
                e.qid = idByLog[i] or GuessQuestID(title, level)

                local objectives = {}
                local doneCount = 0
                for j = 1, (GetNumQuestLeaderBoards(i) or 0) do
                    local text, _, finished = GetQuestLogLeaderBoard(j, i)
                    if text then
                        tinsert(objectives, { text = text, finished = finished and true or false })
                        if finished then doneCount = doneCount + 1 end
                    end
                end
                e.objectives = objectives
                e.doneCount = doneCount

                tinsert(snap.list, e)
                snap.byTitle[title] = e
                if e.qid then snap.byQid[e.qid] = e else snap.unmapped[title] = e end
            end
        end
    end
    return snap
end

local function IsActive(log, qid, title)
    if not log then return false end
    if qid and log.byQid[qid] then return true end
    return log.unmapped[title] and true or false
end

-- ============================================================
-- JOURNAL & HIDDEN LIST
-- ============================================================

local function JournalKey(qid, title)
    if qid then return "q" .. qid end
    return "t" .. (title or "")
end

-- memory: who took the quest back, where, and the quest's own words
local function JournalRecord(qid, title, lvl, memo)
    if not title or title == "" then return end
    IR.journalGen = (IR.journalGen or 0) + 1
    local db = GetDB()
    local key = JournalKey(qid, title)
    if db.journal[key] then return end
    local npc, zone, sub
    if qid then npc, zone, sub = GiverInfo(qid) end
    memo = memo or {}
    db.journal[key] = {
        qid = qid, title = title, npc = npc, zoneName = zone, sub = sub,
        lvl = lvl or 0, time = time(),
        ender = memo.ender, endPlace = memo.endPlace, tale = memo.tale,
        desc = memo.desc, obj = memo.obj, got = memo.got, money = memo.money, heardFrom = memo.heardFrom,
    }
end

function IR:HideRumor(q)
    if not q or not q.qid then return end
    GetDB().hidden[q.qid] = {
        title = q.title, npc = q.npc, zoneName = q.zoneName, sub = q.sub,
        lvl = q.lvl or 0, time = time(),
    }
    self:Redraw()
end

function IR:MarkDone(q)
    if not q or not q.qid then return end
    self.journalGen = (self.journalGen or 0) + 1
    local db = GetDB()
    db.done[q.qid] = time()
    db.hidden[q.qid] = nil
    local key = JournalKey(q.qid, q.title)
    if not db.journal[key] then
        db.journal[key] = {
            qid = q.qid, title = q.title, npc = q.npc, zoneName = q.zoneName, sub = q.sub,
            lvl = q.lvl or 0, time = time(), manual = true,
        }
    end
    self:Invalidate()
    self:Refresh(self.log)
end

-- removing a journal entry also takes back a "done" mark made by this addon
function IR:ForgetJournal(key, qid)
    self.journalGen = (self.journalGen or 0) + 1
    local db = GetDB()
    db.journal[key] = nil
    if qid then db.done[qid] = nil end
    self:Invalidate()
    self:Refresh(self.log)
end

function IR:RestoreRumor(qid)
    if not qid then return end
    GetDB().hidden[qid] = nil
    self:Redraw()
end

-- ============================================================
-- TURN-IN TRACKING
-- ============================================================

local function RememberTurnIn(choice)
    local title = CleanTitle(GetTitleText())
    if not title or title == "" then return end
    local snap = QuestLogSnapshot()
    local e = snap.byTitle[title]
    -- 2.3: the journal keeps who you brought it to, where, and what they said
    local memo = { ender = UnitName("npc"), tale = GetRewardText and GetRewardText() or nil }
    local sub, zone = GetSubZoneText and GetSubZoneText() or "", GetRealZoneText() or ""
    memo.endPlace = (sub ~= "" and sub ~= zone) and (sub .. ", " .. zone) or zone
    if e and e.index and GetQuestLogSelection and SelectQuestLogEntry and GetQuestLogQuestText then
        local sel = GetQuestLogSelection()
        SelectQuestLogEntry(e.index)
        memo.desc, memo.obj = GetQuestLogQuestText()
        SelectQuestLogEntry(sel or 0)
    end
    -- 2.6: what you were given, and who had told you of the work
    local got = {}
    local function item(kind, i)
        local link = GetQuestItemLink and GetQuestItemLink(kind, i)
        local name, _, count = GetQuestItemInfo(kind, i)
        -- the game gives an empty name for an item it has not loaded yet: no "[]"
        if not link and name and name ~= "" then link = "[" .. name .. "]" end
        if link then tinsert(got, (count and count > 1) and (link .. " x" .. count) or link) end
    end
    if choice and choice > 0 and GetQuestItemInfo then item("choice", choice) end
    if GetNumQuestRewards and GetQuestItemInfo then
        for i = 1, (GetNumQuestRewards() or 0) do item("reward", i) end
    end
    if GetRewardSpell then
        local _, spell = GetRewardSpell()
        if spell then tinsert(got, spell) end
    end
    memo.got = tgetn(got) > 0 and got or nil
    memo.money = GetRewardMoney and GetRewardMoney() or nil
    if memo.money == 0 then memo.money = nil end
    -- 3.0.5: kept until the quest has really left the log (ProcessPending): a turn-in the game
    -- refuses (full bags) no longer loses who told you of it
    local origin = GetDB().origin
    if type(origin) == "table" and origin[title] then
        memo.heardFrom = origin[title].who
    end
    IR.pending[title] = { t = GetTime(), qid = e and e.qid, lvl = e and e.lvl, memo = memo }
end

local origGetQuestReward = GetQuestReward
GetQuestReward = function(choice)
    pcall(RememberTurnIn, choice)
    return origGetQuestReward(choice)
end

-- a pending turn-in is complete once the quest has left the quest log
local function ProcessPending(log)
    local changed = false
    local now = GetTime()
    local db = GetDB()
    for title, p in pairs(IR.pending) do
        if not log.byTitle[title] then
            if p.qid then db.done[p.qid] = time() end
            JournalRecord(p.qid, title, p.lvl, p.memo)
            if type(db.origin) == "table" then db.origin[title] = nil end
            IR.pending[title] = nil
            changed = true
        elseif now - p.t > 30 then
            IR.pending[title] = nil
        end
    end
    if changed then IR:Invalidate() end
    return changed
end

-- ============================================================
-- pfQuest MAP & CHAT LINKS
-- ============================================================

local function ShowOnMap(q)
    if not q or not q.qid then return end
    if not (pfDatabase and pfDatabase.SearchQuestID and pfMap and pfMap.ShowMapID) then
        Print("pfQuest's map is not available.")
        return
    end
    if IR.mapTitle and pfMap.DeleteNode then
        pcall(pfMap.DeleteNode, pfMap, "PFDB", IR.mapTitle)
    end
    -- make sure pfQuest draws the quest giver, whatever its own setting is
    local cfg = pfQuest_config and pfQuest_config["currentquestgivers"]
    if pfQuest_config then pfQuest_config["currentquestgivers"] = "1" end
    local ok, maps = pcall(pfDatabase.SearchQuestID, pfDatabase, q.qid, { ["addon"] = "PFDB" })
    if pfQuest_config then pfQuest_config["currentquestgivers"] = cfg end
    if not ok then
        Print("pfQuest could not show this quest.")
        return
    end
    IR.mapTitle = q.title
    local zone = q.zoneID
    if not zone and pfDatabase.GetBestMap then zone = pfDatabase:GetBestMap(maps) end
    pcall(pfMap.ShowMapID, pfMap, zone)
end

local function LinkQuest(q)
    if not q or not q.title then return end
    local text
    if q.qid then
        text = "|cffffff00|Hquest:" .. q.qid .. ":" .. (q.lvl or 0) .. "|h[" .. q.title .. "]|h|r"
    else
        text = "[" .. q.title .. "]"
    end
    if ChatFrameEditBox and ChatFrameEditBox:IsVisible() then
        ChatFrameEditBox:Insert(text)
    elseif ChatFrame_OpenChat then
        ChatFrame_OpenChat(text)
    end
end

local function OpenQuestLog(index)
    if not index then return end
    -- 2.5: the Quests tab of this addon's window takes the place of Blizzard's quest log
    if IR.ui and IR.ui.ShowQuest and IR.ui.ShowQuest(index) then return end
    if not QuestLogFrame then return end
    if not QuestLogFrame:IsShown() then ShowUIPanel(QuestLogFrame) end
    if QuestLog_SetSelection then
        pcall(QuestLog_SetSelection, index)
    else
        SelectQuestLogEntry(index)
    end
    if QuestLog_Update then pcall(QuestLog_Update) end
end

-- ============================================================
-- WINDOW
-- ============================================================

-- 2.3: larger rows and type; the board was hard to read at 1080p
local FRAME_W, FRAME_H = 940, 610
local COL_W = 455
local COL_X = { 15, 470 }
local ROW_H, ROW_PITCH = 40, 42
local ROWS_PER_COL = 10
local PER_PAGE = ROWS_PER_COL * 2
local LIST_TOP = 88

local TAB_RUMORS, TAB_TAKEN, TAB_JOURNAL, TAB_HIDDEN = 1, 2, 3, 4
local TAB_LABELS = { "Rumors", "Taken", "Journal", "Hidden" }
local SORT_MODES = { "level", "distance", "name" }
local SORT_LABELS = { level = "Level", distance = "Distance", name = "Name" }

local Board = CreateFrame("Frame", "InnkeeperRumorBoard", UIParent)
Board:SetWidth(FRAME_W)
Board:SetHeight(FRAME_H)
Board:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
Board:SetFrameStrata("DIALOG") -- WIIIUI and others put chat frames on DIALOG; stay above them
Board:SetFrameLevel(50)
Board:SetMovable(true)
Board:EnableMouse(true)
Board:RegisterForDrag("LeftButton")
Board:Hide()
Board.tab = TAB_RUMORS
Board.page = 1
tinsert(UISpecialFrames, "InnkeeperRumorBoard")

-- 3.0: Folio's metal frame over dark stone, the mug of the inn in the ring
Folio.Dress(Board, { title = "Innkeeper Rumors", portrait = "Interface\\Icons\\INV_Drink_05", round = true, body = "rock" })

Board:SetScript("OnDragStart", function() this:StartMoving() end)
Board:SetScript("OnDragStop", function()
    this:StopMovingOrSizing()
    if not this.GetPoint then return end
    local point, _, relPoint, x, y = this:GetPoint(1)
    if point then GetDB().pos = { point = point, relPoint = relPoint, x = x, y = y } end
end)

-- the title is written on the frame's title bar
Board.titleText = Board.title

Board.subText = Board:CreateFontString(nil, "OVERLAY")
Board.subText:SetFont(FONT, 12)
Board.subText:SetPoint("TOP", Board, "TOP", 0, -30)
Board.subText:SetTextColor(0.75, 0.75, 0.78)

local function Separator(y)
    local t = Board:CreateTexture(nil, "ARTWORK")
    t:SetTexture(0.65, 0.52, 0.2, 0.45)
    t:SetHeight(1)
    t:SetPoint("TOPLEFT", Board, "TOPLEFT", 14, y)
    t:SetPoint("TOPRIGHT", Board, "TOPRIGHT", -14, y)
    return t
end
Separator(-80)

-- ============================================================
-- TOOLBAR: TABS, LOW LEVEL, SORT, SEARCH
-- ============================================================

local tabs = {}
for i = 1, 4 do
    local t = CreateFrame("Button", "InnkeeperRumorTab" .. i, Board, "UIPanelButtonTemplate")
    t:SetWidth(92)
    t:SetHeight(22)
    if i == 1 then
        t:SetPoint("TOPLEFT", Board, "TOPLEFT", 18, -52)
    else
        t:SetPoint("LEFT", tabs[i - 1], "RIGHT", 4, 0)
    end
    t:SetText(TAB_LABELS[i])
    t.idx = i
    t:SetScript("OnClick", function()
        if Board.tab == this.idx then return end
        Board.tab = this.idx
        Board.page = 1
        PlaySound("igAbiliityPageTurn")
        IR:Redraw()
    end)
    tabs[i] = t
end

local search = CreateFrame("EditBox", "InnkeeperRumorSearchBar", Board)
search:SetWidth(140)
search:SetHeight(20)
search:SetPoint("TOPRIGHT", Board, "TOPRIGHT", -26, -53)
search:SetAutoFocus(false)
search:SetFontObject(ChatFontNormal)
search:SetTextInsets(18, 16, 0, 0)
search:SetMaxLetters(40)
Board.search = search

do
    local left = search:CreateTexture(nil, "BACKGROUND")
    left:SetTexture("Interface\\Common\\Common-Input-Border")
    left:SetWidth(8) left:SetHeight(20)
    left:SetPoint("LEFT", search, "LEFT", -5, 0)
    left:SetTexCoord(0, 0.0625, 0, 0.625)

    local right = search:CreateTexture(nil, "BACKGROUND")
    right:SetTexture("Interface\\Common\\Common-Input-Border")
    right:SetWidth(8) right:SetHeight(20)
    right:SetPoint("RIGHT", search, "RIGHT", 5, 0)
    right:SetTexCoord(0.9375, 1, 0, 0.625)

    local mid = search:CreateTexture(nil, "BACKGROUND")
    mid:SetTexture("Interface\\Common\\Common-Input-Border")
    mid:SetHeight(20)
    mid:SetPoint("LEFT", left, "RIGHT", 0, 0)
    mid:SetPoint("RIGHT", right, "LEFT", 0, 0)
    mid:SetTexCoord(0.0625, 0.9375, 0, 0.625)

    local icon = search:CreateTexture(nil, "OVERLAY")
    icon:SetWidth(12) icon:SetHeight(12)
    icon:SetPoint("LEFT", search, "LEFT", 2, 0)
    icon:SetTexture(ICON_SEARCH)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    icon:SetVertexColor(0.8, 0.8, 0.8)

    local hint = search:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    hint:SetPoint("LEFT", search, "LEFT", 18, 0)
    hint:SetText("Search")
    search.hint = hint

    local clear = CreateFrame("Button", nil, search)
    clear:SetWidth(14) clear:SetHeight(14)
    clear:SetPoint("RIGHT", search, "RIGHT", -1, 0)
    clear.label = clear:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    clear.label:SetPoint("CENTER", clear, "CENTER", 0, 1)
    clear.label:SetText("x")
    clear:SetScript("OnClick", function()
        search:SetText("")
        search:ClearFocus()
        search.hint:Show()
    end)
    clear:Hide()
    search.clear = clear

    search:SetScript("OnTextChanged", function()
        if this:GetText() == "" then this.clear:Hide() else this.clear:Show() end
        if Board.suspend then return end
        Board.page = 1
        IR:Redraw()
    end)
    search:SetScript("OnEscapePressed", function() this:ClearFocus() end)
    search:SetScript("OnEnterPressed", function() this:ClearFocus() end)
    search:SetScript("OnEditFocusGained", function() this.hint:Hide() end)
    search:SetScript("OnEditFocusLost", function()
        if this:GetText() == "" then this.hint:Show() end
    end)
end

local sortBtn = CreateFrame("Button", "InnkeeperRumorSortButton", Board, "UIPanelButtonTemplate")
sortBtn:SetWidth(96)
sortBtn:SetHeight(22)
sortBtn:SetPoint("RIGHT", search, "LEFT", -12, 0)
sortBtn:SetScript("OnClick", function()
    local db = GetDB()
    local cur = db.sort or "level"
    local nextMode = SORT_MODES[1]
    for i = 1, tgetn(SORT_MODES) do
        if SORT_MODES[i] == cur then nextMode = SORT_MODES[mod(i, tgetn(SORT_MODES)) + 1] end
    end
    db.sort = nextMode
    Board.page = 1
    IR:Redraw()
end)
sortBtn:SetScript("OnEnter", function()
    GameTooltip:SetOwner(this, "ANCHOR_BOTTOM")
    GameTooltip:SetText("Sort rumors")
    GameTooltip:AddLine("Level, distance from where you heard them, or name.", 1, 1, 1, 1)
    GameTooltip:Show()
end)
sortBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

local lowCheck = CreateFrame("CheckButton", "InnkeeperRumorLowCheck", Board, "UICheckButtonTemplate")
lowCheck:SetWidth(22)
lowCheck:SetHeight(22)
lowCheck:SetPoint("RIGHT", sortBtn, "LEFT", -70, 0)
getglobal("InnkeeperRumorLowCheckText"):SetText("Low level")
lowCheck:SetScript("OnClick", function()
    GetDB().showLow = this:GetChecked() and true or false
    IR:Invalidate()
    IR:Refresh()
end)
lowCheck:SetScript("OnEnter", function()
    GameTooltip:SetOwner(this, "ANCHOR_BOTTOM")
    GameTooltip:SetText("Low level rumors")
    GameTooltip:AddLine("Also list easy quests far below your level.", 1, 1, 1, 1)
    GameTooltip:Show()
end)
lowCheck:SetScript("OnLeave", function() GameTooltip:Hide() end)

local farCheck = CreateFrame("CheckButton", "InnkeeperRumorFarCheck", Board, "UICheckButtonTemplate")
farCheck:SetWidth(22)
farCheck:SetHeight(22)
farCheck:SetPoint("RIGHT", lowCheck, "LEFT", -70, 0)
getglobal("InnkeeperRumorFarCheckText"):SetText("Far away")
farCheck:SetScript("OnClick", function()
    GetDB().showFar = this:GetChecked() and true or false
    IR:Invalidate()
    IR:Refresh()
end)
farCheck:SetScript("OnEnter", function()
    GameTooltip:SetOwner(this, "ANCHOR_BOTTOM")
    GameTooltip:SetText("Far-away work")
    GameTooltip:AddLine("Also list quests given here whose work is in another zone. Off: only local work.", 1, 1, 1, 1)
    GameTooltip:Show()
end)
farCheck:SetScript("OnLeave", function() GameTooltip:Hide() end)

Board:SetScript("OnMouseDown", function() search:ClearFocus() end)

-- ============================================================
-- BOTTOM BAR
-- ============================================================

local bottomBg = Board:CreateTexture(nil, "BORDER")   -- over Folio's stone
bottomBg:SetPoint("BOTTOMLEFT", Board, "BOTTOMLEFT", 8, 12)
bottomBg:SetPoint("BOTTOMRIGHT", Board, "BOTTOMRIGHT", -8, 12)
bottomBg:SetHeight(40)
bottomBg:SetTexture(0.03, 0.03, 0.04, 0.85)

Board.counter = Board:CreateFontString(nil, "OVERLAY")
Board.counter:SetFont(FONT, 12)
Board.counter:SetPoint("BOTTOMLEFT", Board, "BOTTOMLEFT", 24, 27)
Board.counter:SetTextColor(0.85, 0.85, 0.85)

Board.hint = Board:CreateFontString(nil, "OVERLAY")
Board.hint:SetFont(FONT, 12)
Board.hint:SetPoint("BOTTOM", Board, "BOTTOM", 0, 27)
Board.hint:SetTextColor(0.6, 0.6, 0.65)

Board.pageText = Board:CreateFontString(nil, "OVERLAY")
Board.pageText:SetFont(FONT, 12)
Board.pageText:SetPoint("BOTTOMRIGHT", Board, "BOTTOMRIGHT", -88, 27)
Board.pageText:SetTextColor(1, 1, 1)

Board.prev = CreateFrame("Button", nil, Board)
Board.prev:SetWidth(25) Board.prev:SetHeight(25)
Board.prev:SetPoint("LEFT", Board.pageText, "RIGHT", 6, 0)
Board.prev:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up")
Board.prev:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Down")
Board.prev:SetDisabledTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Disabled")

Board.next = CreateFrame("Button", nil, Board)
Board.next:SetWidth(25) Board.next:SetHeight(25)
Board.next:SetPoint("LEFT", Board.prev, "RIGHT", 2, 0)
Board.next:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up")
Board.next:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Down")
Board.next:SetDisabledTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Disabled")

Board.empty = Board:CreateFontString(nil, "OVERLAY")
Board.empty:SetFont(FONT, 15)
Board.empty:SetPoint("CENTER", Board, "CENTER", 0, 0)
Board.empty:SetTextColor(0.85, 0.85, 0.85)
Board.empty:SetWidth(520)
Board.empty:SetJustifyH("CENTER")
Board.empty:Hide()

-- ============================================================
-- ROWS & TOOLTIPS
-- ============================================================

local function LevelColor(lvl)
    local d = (lvl or 0) - UnitLevel("player")
    if d >= 5 then return 1.0, 0.35, 0.35
    elseif d >= 3 then return 1.0, 0.6, 0.2
    elseif d >= -2 then return 1.0, 0.92, 0.4
    elseif d >= -8 then return 0.5, 1.0, 0.5
    else return 0.7, 0.7, 0.7 end
end

local function PlaceLine(q)
    local parts = {}
    if q.sub then tinsert(parts, q.sub) end
    local dist = FormatDistance(q.dist, q.dir)
    if dist then tinsert(parts, dist) end
    if tgetn(parts) == 0 and q.zoneName then tinsert(parts, q.zoneName) end
    return tconcat(parts, "  ·  ")
end

local function TooltipHints(lines)
    GameTooltip:AddLine(" ")
    for i = 1, tgetn(lines) do GameTooltip:AddLine(lines[i], 0.6, 0.6, 0.6) end
end

local function RumorTooltip(owner, q, hidden)
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    local cr, cg, cb = LevelColor(q.lvl)
    GameTooltip:SetText(q.title, cr, cg, cb)
    if q.min and q.min ~= q.lvl then
        GameTooltip:AddLine(sformat("Level %d  (requires %d)", q.lvl or 0, q.min), 1, 1, 1)
    else
        GameTooltip:AddLine(sformat("Level %d", q.lvl or 0), 1, 1, 1)
    end

    if q.startKind == "item_drop" then
        GameTooltip:AddLine("Starts from: " .. (q.itemName or "an item"), 1, 0.82, 0)
        GameTooltip:AddLine("Dropped by: " .. q.npc, 0.9, 0.9, 0.9)
    elseif q.startKind == "item_container" then
        GameTooltip:AddLine("Starts from: " .. (q.itemName or "an item"), 1, 0.82, 0)
        GameTooltip:AddLine("Found in: " .. q.npc, 0.9, 0.9, 0.9)
    elseif q.startKind == "object" then
        GameTooltip:AddLine("Notice: " .. q.npc, 1, 0.82, 0)
    elseif q.npc then
        GameTooltip:AddLine("Giver: " .. q.npc, 1, 0.82, 0)
    end

    local where = q.sub or q.zoneName
    if where then
        local text = where
        if q.sub and q.zoneName then text = q.sub .. ", " .. q.zoneName end
        if q.x then text = text .. "  (" .. Coords(q.x, q.y) .. ")" end
        GameTooltip:AddLine(text, 0.7, 0.7, 0.7)
    end
    if q.dist and not hidden then
        if q.dist < 40 then
            GameTooltip:AddLine("Right where you heard it", 0.7, 0.7, 0.7)
        else
            GameTooltip:AddLine(FormatDistance(q.dist, q.dir) .. " of where you heard it", 0.7, 0.7, 0.7)
        end
    end

    if q.far then GameTooltip:AddLine("The work is in " .. q.far .. ".", 1, 0.63, 0.25) end

    local loc = q.qid and QuestLoc(q.qid)
    local objText = loc and QuestText(loc["O"], 260)
    if objText then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(objText, 0.95, 0.88, 0.7, 1)
    end
    local obj = q.qid and ObjectivesLine(q.qid)
    if obj then
        GameTooltip:AddLine(obj, 0.8, 0.8, 0.8, 1)
    end
    local tname, tplace = TurnInInfo(q.qid, q.zoneName)
    if tname then
        GameTooltip:AddLine("Turn in: " .. tname .. (tplace and ("  (" .. tplace .. ")") or ""), 0.9, 0.75, 0.5)
    end
    if q.pre then
        local preTitle = QuestTitle(ToList(q.pre)[1])
        if preTitle and preTitle ~= q.title then
            GameTooltip:AddLine("Follow-up to: " .. preTitle, 0.6, 0.75, 1)
        elseif preTitle then
            GameTooltip:AddLine("Next part of this story", 0.6, 0.75, 1)
        end
    end

    if hidden then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Hidden " .. (FormatAgo(q.time) or ""), 0.6, 0.6, 0.6)
        TooltipHints({ "Click: show on map", "Ctrl-click: mark as done", "Right-click: restore to rumors" })
    else
        TooltipHints({ "Click: show on map", "Shift-click: link in chat", "Ctrl-click: mark as done (already completed)", "Right-click: hide" })
    end
    GameTooltip:Show()
end

local function TakenTooltip(owner, q)
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    local cr, cg, cb = LevelColor(q.lvl)
    GameTooltip:SetText(q.title, cr, cg, cb)
    local info = sformat("Level %d", q.lvl or 0)
    if q.tag then info = info .. "  (" .. q.tag .. ")" end
    if q.header then info = info .. "  ·  " .. q.header end
    GameTooltip:AddLine(info, 1, 1, 1)
    if q.complete then
        GameTooltip:AddLine("Ready to turn in", 0.35, 1, 0.35)
    elseif q.failed then
        GameTooltip:AddLine("Failed", 1, 0.35, 0.35)
    end
    if tgetn(q.objectives) > 0 then
        GameTooltip:AddLine(" ")
        for i = 1, tgetn(q.objectives) do
            local o = q.objectives[i]
            if o.finished then
                GameTooltip:AddLine(o.text, 0.45, 0.9, 0.45)
            else
                GameTooltip:AddLine(o.text, 0.85, 0.85, 0.85)
            end
        end
    end
    local tname, tplace
    if q.qid then tname, tplace = TurnInInfo(q.qid, GetRealZoneText()) end
    if tname then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Turn in: " .. tname .. (tplace and ("  (" .. tplace .. ")") or ""), 0.9, 0.75, 0.5)
    end
    TooltipHints({ "Click: open in quest log", "Shift-click: link in chat" })
    GameTooltip:Show()
end

local function JournalTooltip(owner, q)
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:SetText(q.title, 0.75, 0.95, 0.75)
    local d = FormatDate(q.time)
    if q.manual then
        GameTooltip:AddLine("You marked this as done" .. (d ~= "" and (" on " .. d) or ""), 0.7, 0.7, 0.7)
    else
        GameTooltip:AddLine(d ~= "" and ("Completed " .. d) or "Completed", 0.7, 0.7, 0.7)
    end
    if q.doneLevel then GameTooltip:AddLine("at level " .. q.doneLevel, 0.7, 0.7, 0.7) end
    if q.npc then GameTooltip:AddLine("Giver: " .. q.npc, 1, 0.82, 0) end
    if q.zoneName then
        GameTooltip:AddLine((q.sub and (q.sub .. ", ") or "") .. q.zoneName, 0.75, 0.75, 0.75)
    end
    if q.source == "pfquest" then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Recorded by pfQuest. To undo it, remove it in pfQuest's own journal.", 0.6, 0.75, 1, 1)
        TooltipHints({ "Shift-click: link in chat" })
    else
        TooltipHints({ "Shift-click: link in chat", "Right-click: remove from journal (and unmark)" })
    end
    GameTooltip:Show()
end

local function ShowRowTooltip(r)
    local q = r.q
    if not q then return end
    if q.row == "taken" then TakenTooltip(r, q)
    elseif q.row == "journal" then JournalTooltip(r, q)
    elseif q.row == "hidden" then RumorTooltip(r, q, true)
    else RumorTooltip(r, q, false) end
end

local function RowClick(q, button)
    if not q then return end
    if button == "LeftButton" and IsShiftKeyDown() then
        LinkQuest(q)
        return
    end
    if (q.row == "rumor" or q.row == "hidden") and button == "LeftButton" and IsControlKeyDown() then
        IR:MarkDone(q)
        return
    end
    if q.row == "rumor" then
        if button == "RightButton" then IR:HideRumor(q) else ShowOnMap(q) end
    elseif q.row == "hidden" then
        if button == "RightButton" then IR:RestoreRumor(q.qid) else ShowOnMap(q) end
    elseif q.row == "taken" then
        if button == "LeftButton" then OpenQuestLog(q.index) end
    elseif q.row == "journal" then
        if button == "RightButton" and q.key then IR:ForgetJournal(q.key, q.qid) end
    end
end

local rows = {}

local function GetRow(i)
    if rows[i] then return rows[i] end
    local r = CreateFrame("Button", nil, Board)
    r:SetWidth(COL_W)
    r:SetHeight(ROW_H)
    r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    r:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")

    r.bg = r:CreateTexture(nil, "BACKGROUND")
    r.bg:SetAllPoints(r)

    r.accent = r:CreateTexture(nil, "ARTWORK")
    r.accent:SetWidth(3)
    r.accent:SetPoint("TOPLEFT", r, "TOPLEFT", 0, 0)
    r.accent:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 0, 0)

    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetWidth(18) r.icon:SetHeight(18)
    r.icon:SetPoint("LEFT", r, "LEFT", 8, 0)

    r.lvl = r:CreateFontString(nil, "OVERLAY")
    r.lvl:SetFont(FONT, 15)
    r.lvl:SetPoint("LEFT", r, "LEFT", 28, 8)
    r.lvl:SetWidth(30) r.lvl:SetHeight(17)
    r.lvl:SetJustifyH("RIGHT")

    r.title = r:CreateFontString(nil, "OVERLAY")
    r.title:SetFont(FONT, 15)
    r.title:SetPoint("TOPLEFT", r, "TOPLEFT", 64, -3)
    r.title:SetWidth(COL_W - 96) r.title:SetHeight(17)
    r.title:SetJustifyH("LEFT")

    r.line = r:CreateFontString(nil, "OVERLAY")
    r.line:SetFont(FONT, 12)
    r.line:SetPoint("TOPLEFT", r, "TOPLEFT", 64, -22)
    r.line:SetWidth(COL_W - 96) r.line:SetHeight(14)
    r.line:SetJustifyH("LEFT")

    r.done = CreateFrame("Button", nil, r)
    r.done:SetWidth(20) r.done:SetHeight(20)
    r.done:SetPoint("RIGHT", r, "RIGHT", -6, 0)
    r.done:SetNormalTexture("Interface\\Buttons\\UI-CheckBox-Check")
    r.done:SetHighlightTexture("Interface\\Buttons\\UI-CheckBox-Highlight")
    r.done:SetAlpha(0.35)
    r.done:SetScript("OnEnter", function()
        this:SetAlpha(1)
        GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
        GameTooltip:SetText("Mark as done")
        GameTooltip:AddLine("You already completed this quest.", 1, 1, 1)
        GameTooltip:AddLine("Undo it from the Journal with a right-click.", 0.7, 0.7, 0.7)
        GameTooltip:Show()
    end)
    r.done:SetScript("OnLeave", function()
        this:SetAlpha(0.35)
        GameTooltip:Hide()
    end)
    r.done:SetScript("OnClick", function()
        GameTooltip:Hide()
        IR:MarkDone(this:GetParent().q)
    end)

    r:SetScript("OnEnter", function() ShowRowTooltip(this) end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    r:SetScript("OnClick", function() RowClick(this.q, arg1) end)

    rows[i] = r
    return r
end

local function SetIcon(r, texture, isSpellIcon, cr, cg, cb)
    r.icon:SetTexture(texture)
    if isSpellIcon then r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    else r.icon:SetTexCoord(0, 1, 0, 1) end
    r.icon:SetVertexColor(cr or 1, cg or 1, cb or 1)
end

local function SetRow(r, q, x, y, idx)
    r.q = q
    r:ClearAllPoints()
    r:SetPoint("TOPLEFT", Board, "TOPLEFT", x, y)
    if mod(idx, 2) == 0 then
        r.bg:SetTexture(0.11, 0.11, 0.13, 0.6)
    else
        r.bg:SetTexture(0.08, 0.08, 0.10, 0.6)
    end

    local cr, cg, cb = LevelColor(q.lvl)
    r.lvl:SetText(q.lvl and q.lvl > 0 and tostring(q.lvl) or "")
    r.lvl:SetTextColor(cr, cg, cb)
    r.title:SetText(q.title)

    if q.row == "rumor" or q.row == "hidden" then r.done:Show() else r.done:Hide() end

    if q.row == "rumor" or q.row == "hidden" then
        local who = q.npc or "?"
        if q.startKind == "item_drop" then who = "Drop: " .. who
        elseif q.startKind == "item_container" then who = "Loot: " .. who
        elseif q.startKind == "object" then who = "Notice: " .. who end
        local place = PlaceLine(q)
        if q.row == "hidden" then place = q.sub or q.zoneName or "" end
        if q.far then place = place .. "  ·  |cffffa040work in " .. q.far .. "|r" end
        r.line:SetText(place ~= "" and (who .. "  ·  " .. place) or who)

        if q.row == "hidden" then
            r.accent:SetTexture(0.4, 0.4, 0.4, 1)
            r.title:SetTextColor(0.6, 0.6, 0.6)
            r.line:SetTextColor(0.5, 0.5, 0.5)
            SetIcon(r, ICON_AVAILABLE, false, 0.5, 0.5, 0.5)
        else
            r.accent:SetTexture(cr, cg, cb, 1)
            r.title:SetTextColor(cr, cg, cb)
            r.line:SetTextColor(0.72, 0.72, 0.72)
            if q.startKind == "item_drop" or q.startKind == "item_container" then
                SetIcon(r, ICON_ITEM, true)
            elseif q.startKind == "object" then
                SetIcon(r, ICON_OBJECT, true)
            else
                SetIcon(r, ICON_AVAILABLE, false)
            end
        end

    elseif q.row == "taken" then
        local line
        local tname, tplace
        if q.qid then tname, tplace = TurnInInfo(q.qid, GetRealZoneText()) end
        local turnIn = tname and (tname .. (tplace and (" (" .. tplace .. ")") or "")) or nil
        if q.complete then
            line = "|cff55ff55Ready to turn in|r" .. (turnIn and ("  ·  " .. turnIn) or "")
            r.accent:SetTexture(0.35, 1, 0.35, 1)
            SetIcon(r, ICON_ACTIVE, false)
        elseif q.failed then
            line = "|cffff5555Failed|r"
            r.accent:SetTexture(1, 0.35, 0.35, 1)
            SetIcon(r, ICON_ACTIVE, false, 1, 0.4, 0.4)
        else
            local total = tgetn(q.objectives)
            if total > 0 then
                line = sformat("%d/%d objectives", q.doneCount, total)
            else
                line = "In progress"
            end
            if turnIn then line = line .. "  ·  Turn in: " .. turnIn end
            r.accent:SetTexture(0.35, 0.65, 1, 1)
            SetIcon(r, ICON_ACTIVE, false, 0.55, 0.55, 0.55)
        end
        r.title:SetTextColor(cr, cg, cb)
        r.line:SetText(line)
        r.line:SetTextColor(0.72, 0.72, 0.78)

    else -- journal
        r.accent:SetTexture(0.55, 0.85, 0.55, 1)
        SetIcon(r, ICON_JOURNAL, true)
        r.lvl:SetTextColor(0.6, 0.75, 0.6)
        r.title:SetTextColor(0.75, 0.95, 0.75)
        local parts = {}
        if q.npc then tinsert(parts, q.npc) end
        if q.sub or q.zoneName then tinsert(parts, q.sub or q.zoneName) end
        local d = FormatDate(q.time)
        if q.manual then
            tinsert(parts, "marked as done" .. (d ~= "" and (" " .. d) or ""))
        elseif d ~= "" then
            tinsert(parts, d)
        end
        r.line:SetText(tconcat(parts, "  ·  "))
        r.line:SetTextColor(0.6, 0.72, 0.6)
    end
    r:Show()
end

-- ============================================================
-- LISTS, SORTING, LAYOUT
-- ============================================================

local function SortRumors(list, mode)
    local function byLevel(a, b)
        if a.lvl ~= b.lvl then return a.lvl < b.lvl end
        if a.title ~= b.title then return a.title < b.title end
        return a.qid < b.qid
    end
    if mode == "distance" then
        tsort(list, function(a, b)
            local da, dbb = a.dist or 99999, b.dist or 99999
            if da ~= dbb then return da < dbb end
            return byLevel(a, b)
        end)
    elseif mode == "name" then
        tsort(list, function(a, b)
            if a.title ~= b.title then return a.title < b.title end
            return a.qid < b.qid
        end)
    else
        tsort(list, byLevel)
    end
end

local function SortTaken(list)
    tsort(list, function(a, b)
        if a.complete ~= b.complete then return a.complete end
        if a.lvl ~= b.lvl then return a.lvl < b.lvl end
        return a.index < b.index
    end)
end

local function SortByTime(list)
    tsort(list, function(a, b)
        local ta, tb = a.time or 0, b.time or 0
        if ta ~= tb then return ta > tb end
        return (a.title or "") < (b.title or "")
    end)
end

local function SearchWords()
    local words = {}
    for w in sgfind(slower(search:GetText() or ""), "%S+") do tinsert(words, w) end
    return words
end

local function Matches(q, words)
    if tgetn(words) == 0 then return true end
    local hay = slower((q.title or "") .. " " .. (q.npc or "") .. " " .. (q.sub or "") .. " "
        .. (q.zoneName or "") .. " " .. (q.itemName or "") .. " " .. (q.header or ""))
    for i = 1, tgetn(words) do
        if not sfind(hay, words[i], 1, true) then return false end
    end
    return true
end

-- the journal shows this addon's records and every quest pfQuest has
-- recorded as completed (its own Journal window), without duplicates
local giverCache = {}
local function CachedGiver(qid)
    local g = giverCache[qid]
    if not g then
        local npc, zone, sub = GiverInfo(qid)
        g = { npc = npc, zone = zone, sub = sub }
        giverCache[qid] = g
    end
    return g.npc, g.zone, g.sub
end

local function JournalEntries()
    local db = GetDB()
    local list, seenQ, seenT = {}, {}, {}

    for key, rec in pairs(db.journal) do
        if rec.qid then
            seenQ[rec.qid] = true
            if rec.title then seenT[rec.title] = true end
            tinsert(list, {
                row = "journal", key = key, qid = rec.qid, title = rec.title or "?",
                npc = rec.npc, zoneName = rec.zoneName, sub = rec.sub, lvl = rec.lvl or 0,
                time = rec.time, manual = rec.manual,
                ender = rec.ender, endPlace = rec.endPlace, tale = rec.tale, desc = rec.desc, obj = rec.obj,
                got = rec.got, money = rec.money, heardFrom = rec.heardFrom,
            })
        end
    end

    if type(pfQuest_history) == "table" then
        for id, h in pairs(pfQuest_history) do
            local qid = type(id) == "number" and id or nil
            if not (qid and seenQ[qid]) then
                local title = qid and QuestTitle(qid) or (type(id) == "string" and id) or nil
                if title then
                    seenT[title] = true
                    local npc, zone, sub
                    if qid then npc, zone, sub = CachedGiver(qid) end
                    local q = qid and MD and MD.quests[qid]
                    tinsert(list, {
                        row = "journal", source = "pfquest", qid = qid, title = title,
                        npc = npc, zoneName = zone, sub = sub,
                        lvl = (type(q) == "table" and tonumber(q["lvl"])) or 0,
                        time = type(h) == "table" and tonumber(h[1]) or 0,
                        doneLevel = type(h) == "table" and tonumber(h[2]) or nil,
                    })
                end
            end
        end
    end

    -- old title-only records, unless the same quest is already listed
    for key, rec in pairs(db.journal) do
        if not rec.qid and rec.title and not seenT[rec.title] then
            tinsert(list, {
                row = "journal", key = key, title = rec.title, npc = rec.npc,
                zoneName = rec.zoneName, sub = rec.sub, lvl = rec.lvl or 0, time = rec.time,
            })
        end
    end
    return list
end

-- rebuilt only when the journal or pfQuest's history changes
local journalCache, journalSig
local function JournalEntriesCached()
    local n1, n2 = 0, 0
    for _ in pairs(GetDB().journal) do n1 = n1 + 1 end
    if type(pfQuest_history) == "table" then
        for _ in pairs(pfQuest_history) do n2 = n2 + 1 end
    end
    local sig = n1 .. ":" .. n2 .. ":" .. (IR.journalGen or 0)
    if sig ~= journalSig or not journalCache then
        journalCache = JournalEntries()
        journalSig = sig
    end
    return journalCache
end

local function BuildLists()
    local db = GetDB()
    local log = IR.log or QuestLogSnapshot()
    local lists = { {}, {}, {}, {} }
    local hiddenHere = 0

    local data = IR.data and IR.data.list or {}
    for i = 1, tgetn(data) do
        local e = data[i]
        if db.hidden[e.qid] then
            hiddenHere = hiddenHere + 1
        elseif not IsActive(log, e.qid, e.title) then
            tinsert(lists[TAB_RUMORS], e)
        end
    end

    for i = 1, tgetn(log.list) do tinsert(lists[TAB_TAKEN], log.list[i]) end

    lists[TAB_JOURNAL] = JournalEntriesCached()

    for qid, rec in pairs(db.hidden) do
        local giver, zone, sub = rec.npc, rec.zoneName, rec.sub
        if not giver then giver, zone, sub = GiverInfo(qid) end
        local q = MD and MD.quests[qid]
        local e = {
            row = "hidden", qid = qid, title = rec.title or QuestTitle(qid) or ("Quest " .. qid),
            npc = giver, zoneName = zone, sub = sub, lvl = rec.lvl or 0, time = rec.time,
            min = q and tonumber(q["min"]), pre = q and q["pre"],
        }
        tinsert(lists[TAB_HIDDEN], e)
    end

    return lists, hiddenHere, log
end

local function Layout()
    for i = 1, tgetn(rows) do rows[i]:Hide() end

    local list = Board.filtered or {}
    local total = tgetn(list)
    local maxPage = mmax(1, math.ceil(total / PER_PAGE))
    if Board.page > maxPage then Board.page = maxPage end
    if Board.page < 1 then Board.page = 1 end

    local first = (Board.page - 1) * PER_PAGE + 1
    local last = mmin(first + PER_PAGE - 1, total)
    local idx = 0
    for i = first, last do
        idx = idx + 1
        local col = floor((idx - 1) / ROWS_PER_COL)
        local rr = mod(idx - 1, ROWS_PER_COL)
        SetRow(GetRow(idx), list[i], COL_X[col + 1], -(LIST_TOP + rr * ROW_PITCH), rr)
    end

    if maxPage > 1 then
        Board.pageText:SetText(Board.page .. " / " .. maxPage)
        Board.pageText:Show() Board.prev:Show() Board.next:Show()
        if Board.page <= 1 then Board.prev:Disable() else Board.prev:Enable() end
        if Board.page >= maxPage then Board.next:Disable() else Board.next:Enable() end
    else
        Board.pageText:Hide() Board.prev:Hide() Board.next:Hide()
    end
end

local function GoPage(d)
    local total = tgetn(Board.filtered or {})
    local maxPage = mmax(1, math.ceil(total / PER_PAGE))
    local np = Board.page + d
    if np < 1 or np > maxPage then return end
    PlaySound("igAbiliityPageTurn")
    Board.page = np
    Layout()
end

Board.prev:SetScript("OnClick", function() GoPage(-1) end)
Board.next:SetScript("OnClick", function() GoPage(1) end)
if Board.EnableMouseWheel then
    Board:EnableMouseWheel(true)
    Board:SetScript("OnMouseWheel", function()
        if arg1 > 0 then GoPage(-1) else GoPage(1) end
    end)
end

local function UpdateHeader(log)
    local tab = Board.tab
    if tab == TAB_TAKEN then
        Board.titleText:SetText("Quest Log")
        local ready = 0
        for i = 1, tgetn(log.list) do if log.list[i].complete then ready = ready + 1 end end
        if ready > 0 then
            Board.subText:SetText(sformat("Quests you are carrying  ·  %d ready to turn in", ready))
        else
            Board.subText:SetText("Quests you are carrying")
        end
    elseif tab == TAB_JOURNAL then
        Board.titleText:SetText("Quest Journal")
        Board.subText:SetText("Completed quests and where they came from  ·  includes pfQuest's history")
    elseif tab == TAB_HIDDEN then
        Board.titleText:SetText("Hidden Rumors")
        Board.subText:SetText("Rumors you chose to ignore  ·  right-click one to bring it back")
    else
        local zone = IR.zoneName
        Board.titleText:SetText((zone and zone ~= "") and (zone .. " Rumors") or "Local Rumors")
        local heard = IR.data and IR.data.heard
        local lvl = UnitLevel("player")
        local range = GetDB().showLow and sformat("Levels 1-%d", lvl + LEVEL_ABOVE)
            or sformat("Levels %d-%d", mmax(1, lvl - LEVEL_BELOW), lvl + LEVEL_ABOVE)
        if heard then
            local text = "Told by " .. (heard.who or "an innkeeper")
            local ago = FormatAgo(heard.time)
            if ago then text = text .. ", " .. ago end
            Board.subText:SetText(text .. "  ·  " .. range)
        else
            Board.subText:SetText(range)
        end
    end
end

local function UpdateTabs(counts)
    for i = 1, 4 do
        local t = tabs[i]
        t:SetText(TAB_LABELS[i] .. " (" .. (counts[i] or 0) .. ")")
        local fs = t:GetFontString()
        if Board.tab == i then
            t:LockHighlight()
            if fs then fs:SetTextColor(1, 0.82, 0) end
        else
            t:UnlockHighlight()
            if fs then fs:SetTextColor(0.65, 0.65, 0.65) end
        end
    end
    local rumorsTab = Board.tab == TAB_RUMORS
    if rumorsTab then sortBtn:Show() lowCheck:Show() farCheck:Show() else sortBtn:Hide() lowCheck:Hide() farCheck:Hide() end
    sortBtn:SetText("Sort: " .. SORT_LABELS[GetDB().sort or "level"])
    lowCheck:SetChecked(GetDB().showLow and 1 or nil)
    farCheck:SetChecked(GetDB().showFar and 1 or nil)
end

local HINTS = {
    [TAB_RUMORS]  = "Click: map   ·   Shift-click: link   ·   Ctrl-click: done   ·   Right-click: hide",
    [TAB_TAKEN]   = "Click: open in quest log   ·   Shift-click: link",
    [TAB_JOURNAL] = "Shift-click: link   ·   Right-click: remove (also unmarks it)",
    [TAB_HIDDEN]  = "Click: map   ·   Ctrl-click: done   ·   Right-click: restore",
}

local function EmptyText(total, words)
    if total > 0 then return nil end
    if tgetn(words) > 0 then return "Nothing matches your search." end
    local tab = Board.tab
    if tab == TAB_TAKEN then return "Your quest log is empty." end
    if tab == TAB_JOURNAL then return "Your journal is empty.\nTurn in a quest to write its tale here." end
    if tab == TAB_HIDDEN then return "No hidden rumors.\nRight-click a rumor to hide it." end
    if not PfReady() then return "pfQuest's quest database is not loaded." end
    local zone = IR.zoneName or GetRealZoneText()
    if IR.data and IR.data.notHeard then
        return "Nobody has told you anything about " .. (zone or "this place") .. " yet.\n"
            .. "Speak with an innkeeper or a flight master here to hear what the locals need."
    end
    return "Quiet day. No one nearby needs help right now."
end

function IR:Redraw()
    local lists, hiddenHere, log = BuildLists()
    local words = SearchWords()
    local tab = Board.tab

    local filtered = {}
    local source = lists[tab]
    for i = 1, tgetn(source) do
        if Matches(source[i], words) then tinsert(filtered, source[i]) end
    end

    if tab == TAB_RUMORS then SortRumors(filtered, GetDB().sort or "level")
    elseif tab == TAB_TAKEN then SortTaken(filtered)
    else SortByTime(filtered) end

    Board.filtered = filtered
    UpdateHeader(log)
    UpdateTabs({ tgetn(lists[1]), tgetn(lists[2]), tgetn(lists[3]), tgetn(lists[4]) })
    Layout()

    local total = tgetn(filtered)
    local empty = EmptyText(total, words)
    if empty then Board.empty:SetText(empty) Board.empty:Show() else Board.empty:Hide() end

    local counter
    if tab == TAB_RUMORS then
        counter = total .. (total == 1 and " rumor" or " rumors")
        if hiddenHere > 0 then counter = counter .. "   (" .. hiddenHere .. " hidden)" end
    elseif tab == TAB_TAKEN then
        counter = total .. (total == 1 and " quest" or " quests")
    elseif tab == TAB_JOURNAL then
        counter = total .. (total == 1 and " completed quest" or " completed quests")
    else
        counter = total .. " hidden"
    end
    Board.counter:SetText(counter)
    Board.hint:SetText(HINTS[tab])
    if IR.ui and IR.ui.Refresh then IR.ui.Refresh() end
end

-- re-read data that may have changed, then redraw
function IR:Refresh(log)
    self.log = log or QuestLogSnapshot()
    if self.zoneName then self.data = self:GetData(self.zoneName) end
    self:Redraw()
end

-- ============================================================
-- SHOW BOARD
-- ============================================================

-- 2.3: the rumors can be shown in the quest log's own window (QuestLog.lua)
function IR:LoadZone(zoneName, fromNpc)
    local m = BuildIndex()
    zoneName = zoneName or GetRealZoneText()
    if (not zoneName or not m.zoneIDByName[zoneName]) and InnkeeperRumors_LastZone then
        zoneName = InnkeeperRumors_LastZone
    end
    if zoneName and m.zoneIDByName[zoneName] then InnkeeperRumors_LastZone = zoneName end
    local db = GetDB()
    if fromNpc and zoneName then
        local x, y = PlayerPos(zoneName)
        db.heard[zoneName] = { x = x, y = y, who = self.speaker or "an innkeeper", time = time() }
        self:Invalidate()
    end
    self.zoneName = zoneName
    self.log = QuestLogSnapshot()
    self.data = self:GetData(zoneName)
    if fromNpc and zoneName then
        local n = 0
        local data = self.data and self.data.list or {}
        for i = 1, tgetn(data) do
            local e = data[i]
            if not db.hidden[e.qid] and not IsActive(self.log, e.qid, e.title) then n = n + 1 end
        end
        local who = self.speaker or "The innkeeper"
        if n == 0 then
            Print(who .. " has no news about " .. zoneName .. " for you.")
        else
            Print(who .. " shares " .. n .. (n == 1 and " rumor" or " rumors") .. " about " .. zoneName .. ".")
            if AdventurersJournal_AddRumor then pcall(AdventurersJournal_AddRumor, self.speaker, zoneName, n) end
        end
    end
    return zoneName
end

-- the rumors live in the quest log (QuestLog.lua) unless the old board was asked for
local function UseQuestLog()
    return IR.ui and IR.ui.Ready and IR.ui.Ready() and not GetDB().classicBoard
end

-- 3.0.5: CinematicTravel's campfire mode speaks the 2.2 contract: it opens the book with
-- ShowBoard (Board.tab = 2 and a silent call: the quests you carry), keeps the mode while
-- InnkeeperRumorBoard:IsShown() and closes the book it opened with InnkeeperRumorBoard:Hide().
-- Since the window took the board's place the board stayed hidden, so the mode ended at once.
-- Now the board answers for the window while the window is used; this file asks the board itself.
local boardIsShown, boardHide = Board.IsShown, Board.Hide
local function BoardShown() return boardIsShown(Board) end
Board.IsShown = function(self)
    if boardIsShown(self) then return 1 end
    if self == Board and UseQuestLog() and IR.ui.IsShown and IR.ui.IsShown() then return 1 end
    return nil
end
Board.Hide = function(self)
    boardHide(self)
    if self == Board and UseQuestLog() and IR.ui.Close then IR.ui.Close() end
end

function IR:ShowBoard(zoneName, silent, fromNpc)
    if UseQuestLog() then
        self:LoadZone(zoneName, fromNpc)
        local which = "rumors"
        if silent and Board.tab == TAB_TAKEN then
            which = "quests"
            Board.tab = TAB_RUMORS
        end
        self.ui.Open(which)
        return
    end
    local m = BuildIndex()
    zoneName = zoneName or GetRealZoneText()
    if (not zoneName or not m.zoneIDByName[zoneName]) and InnkeeperRumors_LastZone then
        zoneName = InnkeeperRumors_LastZone
    end
    if zoneName and m.zoneIDByName[zoneName] then InnkeeperRumors_LastZone = zoneName end

    local db = GetDB()
    if fromNpc and zoneName then
        local x, y = PlayerPos(zoneName)
        db.heard[zoneName] = { x = x, y = y, who = self.speaker or "an innkeeper", time = time() }
        self:Invalidate()
        Board.tab = TAB_RUMORS
    end

    self.zoneName = zoneName
    self.log = QuestLogSnapshot()
    self.data = self:GetData(zoneName)

    if not silent then
        Board.suspend = true
        search:SetText("")
        search:ClearFocus()
        search.hint:Show()
        Board.suspend = false
        Board.page = 1
    end

    self:Redraw()

    if not Board:IsShown() then
        Board:Show()
        if not silent then PlaySound("igSpellBookOpen") end
    end

    if fromNpc and zoneName then
        local n = 0
        local data = self.data and self.data.list or {}
        for i = 1, tgetn(data) do
            local e = data[i]
            if not db.hidden[e.qid] and not IsActive(self.log, e.qid, e.title) then n = n + 1 end
        end
        local who = self.speaker or "The innkeeper"
        if n == 0 then
            Print(who .. " has no news about " .. zoneName .. " for you.")
        else
            Print(who .. " shares " .. n .. (n == 1 and " rumor" or " rumors") .. " about " .. zoneName .. ".")
            if AdventurersJournal_AddRumor then pcall(AdventurersJournal_AddRumor, self.speaker, zoneName, n) end
        end
    end
end

function IR:Toggle()
    if UseQuestLog() then
        self.ui.Toggle("rumors")
        return
    end
    if Board:IsShown() then
        Board:Hide()
    else
        self.speaker = nil
        self:ShowBoard(GetRealZoneText())
    end
end

function InnkeeperRumors_Toggle()
    IR:Toggle()
end

BINDING_HEADER_INNKEEPERRUMORS = "Innkeeper Rumors"
BINDING_NAME_INNKEEPERRUMORS_TOGGLE = "Toggle the notice board"

-- ============================================================
-- INNKEEPERS & FLIGHT MASTERS
-- ============================================================

local serviceNames
local function ServiceNames()
    if serviceNames then return serviceNames end
    serviceNames = {}
    local meta = pfDB and pfDB["meta"]
    if type(meta) == "table" then
        for _, cat in pairs({ "innkeeper", "flight" }) do
            for id in pairs(SafeTable(meta[cat])) do
                local n = LocByID("units", id)
                if type(n) == "string" then serviceNames[n] = true end
            end
        end
    end
    return serviceNames
end

local function IsInnkeeperOrFlightMaster()
    local opts = { GetGossipOptions() }
    for i = 1, tgetn(opts), 2 do
        local typ = slower(opts[i + 1] or "")
        if typ == "binder" or typ == "taxi" then return true end
    end
    local name = UnitName("npc")
    return (name and ServiceNames()[name]) and true or false
end

local function AskFromGossip()
    IR.speaker = UnitName("npc") or "The innkeeper"
    local zone = GetRealZoneText()
    if DGossipFrame_CloseUI then DGossipFrame_CloseUI() else CloseGossip() end
    IR:ShowBoard(zone, false, true)
end

-- ImmersiveDialogUI: add a dialogue option to its gossip list
local function HookImmersiveGossip()
    if IR.gossipHooked or not DGossipFrameUpdate or not DGossipTitleButton_OnClick_Direct then return end
    IR.gossipHooked = true

    local origUpdate = DGossipFrameUpdate
    DGossipFrameUpdate = function()
        origUpdate()
        if not IsInnkeeperOrFlightMaster() or not DGossipFrame then return end
        local bi = DGossipFrame.buttonIndex
        if not bi or bi > (NUMGOSSIPBUTTONS or 32) then return end
        local tb = getglobal("DGossipTitleButton" .. bi)
        if not tb then return end
        tb:SetText(bi .. ". I am an adventurer looking for work. Has anyone around here asked for help?")
        tb:SetHeight((tb:GetTextHeight() or 20) + 5)
        tb.type = "InnkeeperRumor"
        tb:SetNormalTexture(nil)
        if SetFontColor then SetFontColor(tb, "TitleBrown") end
        local ic = getglobal(tb:GetName() .. "GossipIcon")
        if not ic then
            ic = tb:CreateTexture(tb:GetName() .. "GossipIcon", "OVERLAY")
            ic:SetPoint("TOPLEFT", tb, "TOPLEFT", 5, -6)
        end
        ic:SetTexture("Interface\\AddOns\\ImmersiveDialogUI\\src\\assets\\art\\icons\\gossipGossipIcon")
        ic:SetWidth(20) ic:SetHeight(20) ic:Show()
        tb:Show()
        DGossipFrame.buttonIndex = bi + 1
    end

    local origClick = DGossipTitleButton_OnClick_Direct
    DGossipTitleButton_OnClick_Direct = function(button)
        if button and button.type == "InnkeeperRumor" then
            AskFromGossip()
            return
        end
        origClick(button)
    end
end

-- Blizzard gossip window (used when ImmersiveDialogUI is not loaded)
local function UpdateGossipButton()
    if not GossipFrame then return end
    if not IR.gossipBtn then
        local btn = CreateFrame("Button", "InnkeeperRumorGossipButton", GossipFrame, "UIPanelButtonTemplate")
        btn:SetWidth(150)
        btn:SetHeight(22)
        if GossipFrameGreetingGoodbyeButton then
            btn:SetPoint("RIGHT", GossipFrameGreetingGoodbyeButton, "LEFT", -6, 0)
        else
            btn:SetPoint("BOTTOMLEFT", GossipFrame, "BOTTOMLEFT", 24, 80)
        end
        btn:SetText("Ask about rumors")
        btn:SetScript("OnClick", AskFromGossip)
        btn:Hide()
        IR.gossipBtn = btn
    end
    -- ImmersiveDialogUI only makes the Blizzard window transparent and already lists our option
    if IR.gossipHooked and DGossipFrame then
        IR.gossipBtn:Hide()
        return
    end
    if IsInnkeeperOrFlightMaster() then IR.gossipBtn:Show() else IR.gossipBtn:Hide() end
end

local function CreateTaxiRumorButton()
    if not TaxiFrame or IR.taxiBtn then return end
    local btn = CreateFrame("Button", "InnkeeperRumorTaxiButton", TaxiFrame, "UIPanelButtonTemplate")
    btn:SetWidth(180)
    btn:SetHeight(22)
    btn:SetPoint("BOTTOM", TaxiFrame, "BOTTOM", 0, 12)
    btn:SetText("Ask About Local Rumors")
    btn:SetScript("OnClick", function()
        IR.speaker = UnitName("npc") or "The flight master"
        local zone = GetRealZoneText()
        HideUIPanel(TaxiFrame)
        IR:ShowBoard(zone, false, true)
    end)
    IR.taxiBtn = btn
end

-- ============================================================
-- MINIMAP BUTTON (drag it around the minimap)
-- ============================================================

local mini = CreateFrame("Button", "InnkeeperRumorMinimapButton", Minimap)
mini:SetWidth(32)
mini:SetHeight(32)
mini:SetFrameStrata("MEDIUM")
mini:SetFrameLevel(8)
mini:RegisterForClicks("LeftButtonUp", "RightButtonUp")
mini:RegisterForDrag("LeftButton")
mini:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

mini.icon = mini:CreateTexture(nil, "BACKGROUND")
mini.icon:SetTexture(ICON_BOARD)
mini.icon:SetWidth(20)
mini.icon:SetHeight(20)
mini.icon:SetPoint("CENTER", mini, "CENTER", -1, 1)

mini.border = mini:CreateTexture(nil, "OVERLAY")
mini.border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
mini.border:SetWidth(54)
mini.border:SetHeight(54)
mini.border:SetPoint("TOPLEFT", mini, "TOPLEFT", 0, 0)

local function PlaceMinimapButton(angle)
    local a = rad(angle or 225)
    mini:ClearAllPoints()
    mini:SetPoint("CENTER", Minimap, "CENTER", 80 * cos(a), 80 * sin(a))
end
PlaceMinimapButton(225)

local function MinimapDragUpdate()
    local mx, my = Minimap:GetCenter()
    local cx, cy = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    local angle = deg(atan2(cy / scale - my, cx / scale - mx))
    GetDB().minimapAngle = angle
    PlaceMinimapButton(angle)
end

mini:SetScript("OnDragStart", function()
    this:SetScript("OnUpdate", MinimapDragUpdate)
end)
mini:SetScript("OnDragStop", function()
    this:SetScript("OnUpdate", nil)
end)
mini:SetScript("OnClick", function()
    if arg1 == "RightButton" and UseQuestLog() then
        IR.ui.Toggle("quests")
    elseif arg1 == "RightButton" then
        if not Board:IsShown() then IR:ShowBoard(GetRealZoneText()) end
        Board.tab = TAB_TAKEN
        Board.page = 1
        IR:Redraw()
    else
        IR:Toggle()
    end
end)
mini:SetScript("OnEnter", function()
    GameTooltip:SetOwner(this, "ANCHOR_LEFT")
    GameTooltip:SetText("Innkeeper Rumors")
    GameTooltip:AddLine("Left-click: open the notice board", 1, 1, 1)
    GameTooltip:AddLine("Right-click: your quest log", 1, 1, 1)
    GameTooltip:AddLine("Drag: move around the minimap", 0.7, 0.7, 0.7)
    GameTooltip:Show()
end)
mini:SetScript("OnLeave", function() GameTooltip:Hide() end)

-- ============================================================
-- SLASH COMMANDS
-- ============================================================

local function Help()
    Print("v" .. IR_VERSION .. " commands:")
    DEFAULT_CHAT_FRAME:AddMessage("  /rumors - open or close the notice board")
    DEFAULT_CHAT_FRAME:AddMessage("  /rumors sort level|distance|name")
    DEFAULT_CHAT_FRAME:AddMessage("  /rumors radius <10-100> - how far rumors reach (now " .. (GetDB().radius or DEFAULT_RADIUS) .. ")")
    DEFAULT_CHAT_FRAME:AddMessage("  /rumors scale <0.5-1.6> - window size (now " .. (GetDB().scale or 1.1) .. ")")
    DEFAULT_CHAT_FRAME:AddMessage("  /rumors minimap - show or hide the minimap button")
    DEFAULT_CHAT_FRAME:AddMessage("  /rumors unhide - bring back every hidden rumor")
    DEFAULT_CHAT_FRAME:AddMessage("  /rumors clearjournal - empty the quest journal")
    DEFAULT_CHAT_FRAME:AddMessage("  /rumors forget - forget everything innkeepers told you")
    DEFAULT_CHAT_FRAME:AddMessage("  /rumors board - the old notice board instead of the new window")
    if IR.extraHelp then IR.extraHelp() end
end

SLASH_INNKEEPERRUMORS1 = "/rumors"
SLASH_INNKEEPERRUMORS2 = "/rumours"
SlashCmdList["INNKEEPERRUMORS"] = function(msg)
    msg = slower(msg or "")
    local _, _, cmd, arg = sfind(msg, "^%s*(%S*)%s*(.-)%s*$")
    local db = GetDB()

    if cmd == "" then
        IR:Toggle()
    elseif cmd == "unhide" or cmd == "reset" then
        db.hidden = {}
        Print("every hidden rumor is back on the board.")
        if BoardShown() then IR:Redraw() end
    elseif cmd == "clearjournal" then
        db.journal = {}
        IR.journalGen = (IR.journalGen or 0) + 1
        Print("your quest journal is empty.")
        if BoardShown() then IR:Redraw() end
    elseif cmd == "forget" then
        db.heard = {}
        IR:Invalidate()
        Print("you have forgotten every rumor you were told.")
        if BoardShown() then IR:Refresh() end
    elseif cmd == "scale" then
        local s = tonumber(arg)
        if s then
            s = mmax(0.5, mmin(1.6, s))
            db.scale = s
            Board:SetScale(s)
        else
            Print("usage: /rumors scale 0.9")
        end
    elseif cmd == "radius" then
        local r = tonumber(arg)
        if r then
            r = mmax(10, mmin(100, r))
            db.radius = r
            IR:Invalidate()
            Print("rumors now reach " .. r .. " map units.")
            if BoardShown() then IR:Refresh() end
        else
            Print("usage: /rumors radius 35 (10-100, now " .. (db.radius or DEFAULT_RADIUS) .. ")")
        end
    elseif cmd == "sort" then
        if SORT_LABELS[arg] then
            db.sort = arg
            if BoardShown() then IR:Redraw() end
            Print("sorting by " .. slower(SORT_LABELS[arg]) .. ".")
        else
            Print("usage: /rumors sort level|distance|name")
        end
    elseif cmd == "minimap" then
        db.hideMinimap = not db.hideMinimap
        if db.hideMinimap then mini:Hide() else mini:Show() end
    elseif cmd == "board" then
        db.classicBoard = not db.classicBoard
        Print(db.classicBoard and "the old notice board is back (Shift+L, minimap button)."
            or "rumors open in the new window again.")
    elseif cmd == "debug" then
        IR.debug = not IR.debug
        Print("debug " .. (IR.debug and "on" or "off"))
    else
        Help()
    end
end

-- ============================================================
-- SAVED DATA MIGRATION (v1 -> v2)
-- ============================================================

-- v1 kept right-click hides and turn-ins together in doneQ/journal.
-- Quests pfQuest knows as completed stay in the journal; the rest were
-- hidden by hand and move to the hidden list.
local function Migrate()
    local db = GetDB()
    for _, h in pairs(db.heard) do
        if type(h) == "table" and h.who == "Unknown" then h.who = nil end
    end
    if db.version == 2 then return end
    if type(db.doneQ) == "table" then
        for qid in pairs(db.doneQ) do
            if not (pfQuest_history and pfQuest_history[qid]) then
                local j = db.journal["q" .. qid]
                db.hidden[qid] = {
                    title = (j and j.title) or QuestTitle(qid) or ("Quest " .. qid),
                    npc = j and j.npc, zoneName = j and j.zoneName,
                    lvl = j and j.lvl or 0, time = (j and j.time ~= 0 and j.time) or time(),
                }
                db.journal["q" .. qid] = nil
            end
        end
    end
    db.doneQ = nil
    db.version = 2
end

-- ============================================================
-- EVENTS
-- ============================================================

IR:RegisterEvent("ADDON_LOADED")
IR:RegisterEvent("PLAYER_ENTERING_WORLD")
IR:RegisterEvent("QUEST_LOG_UPDATE")
IR:RegisterEvent("PLAYER_LEVEL_UP")
IR:RegisterEvent("SKILL_LINES_CHANGED")
IR:RegisterEvent("TAXIMAP_OPENED")
IR:RegisterEvent("GOSSIP_SHOW")
IR:RegisterEvent("GOSSIP_CLOSED")

IR:SetScript("OnEvent", function()
    if event == "ADDON_LOADED" then
        if arg1 ~= "InnkeeperRumors" then return end
        DB = nil   -- bind to the table WoW just loaded
        local db = GetDB()
        Board:SetScale(db.scale or 1.1)   -- 2.3: a little larger by default
        if db.pos and db.pos.point then
            Board:ClearAllPoints()
            Board:SetPoint(db.pos.point, UIParent, db.pos.relPoint or db.pos.point, db.pos.x or 0, db.pos.y or 0)
        end
        PlaceMinimapButton(db.minimapAngle or 225)
        if db.hideMinimap then mini:Hide() end

    elseif event == "PLAYER_ENTERING_WORLD" then
        BuildIndex()
        Migrate()
        -- 2.3: Shift+L opens the board, once, if the key and the action are both free
        local db = GetDB()
        if not db.bindChecked and GetBindingKey and SetBinding then
            db.bindChecked = true
            if not AdventurersJournal_Toggle and not GetBindingKey("INNKEEPERRUMORS_TOGGLE")
                and (GetBindingAction("SHIFT-L") or "") == "" then
                SetBinding("SHIFT-L", "INNKEEPERRUMORS_TOGGLE")
                if SaveBindings then SaveBindings(GetCurrentBindingSet and GetCurrentBindingSet() or 1) end
                Print("Shift+L now opens the notice board. Change it under Key Bindings.")
            end
        end
        HookImmersiveGossip()
        CreateTaxiRumorButton()
        IR.logDirty = true

    elseif event == "QUEST_LOG_UPDATE" then
        IR.logDirty = true

    elseif event == "PLAYER_LEVEL_UP" or event == "SKILL_LINES_CHANGED" then
        IR:Invalidate()
        IR.logDirty = true

    elseif event == "TAXIMAP_OPENED" then
        CreateTaxiRumorButton()

    elseif event == "GOSSIP_SHOW" then
        HookImmersiveGossip()
        UpdateGossipButton()

    elseif event == "GOSSIP_CLOSED" then
        if IR.gossipBtn then IR.gossipBtn:Hide() end
    end
end)

-- quest log changes are handled at most twice a second
IR.elapsed = 0
IR:SetScript("OnUpdate", function()
    if not IR.logDirty and not next(IR.pending) then return end
    IR.elapsed = IR.elapsed + arg1
    if IR.elapsed < 0.5 then return end
    IR.elapsed = 0
    IR.logDirty = false

    IR.log = QuestLogSnapshot()
    local ids = {}
    for i = 1, tgetn(IR.log.list) do ids[i] = tostring(IR.log.list[i].qid or IR.log.list[i].title) end
    tsort(ids)
    local sig = tconcat(ids, ",")
    if sig ~= IR.logSig then
        IR.logSig = sig
        IR:Invalidate()
    end
    ProcessPending(IR.log)
    if BoardShown() then IR:Refresh(IR.log) end
    if IR.onLogUpdated then IR.onLogUpdated(IR.log) end
end)

-- ============================================================
-- SHARED WITH THE OTHER FILES OF THIS ADDON (Tracker.lua)
-- ============================================================

IR.api = {
    GetDB = GetDB, Print = Print, PfReady = PfReady, BuildIndex = BuildIndex,
    MD = function() return MD end,
    QuestLogSnapshot = QuestLogSnapshot, QuestZones = QuestZones, LevelColor = LevelColor,
    TurnInInfo = TurnInInfo, Offset = Offset, FormatDistance = FormatDistance,
    NearestCoord = NearestCoord, FindItemSources = FindItemSources,
    UnitCoords = UnitCoords, ObjectCoords = ObjectCoords, ToList = ToList,
    NpcName = NpcName, ItemName = ItemName, ObjName = ObjName, ZoneName = ZoneName,
    PlayerPos = PlayerPos, OpenQuestLog = OpenQuestLog, LinkQuest = LinkQuest,
    TakenTooltip = TakenTooltip, RumorTooltip = RumorTooltip, JournalTooltip = JournalTooltip,
    BuildLists = BuildLists, SortRumors = SortRumors, SortByTime = SortByTime, Matches = Matches,
    ShowOnMap = ShowOnMap, GiverInfo = GiverInfo, QuestLoc = QuestLoc, QuestTitle = QuestTitle,
    FormatAgo = FormatAgo, FormatDate = FormatDate, PlaceLine = PlaceLine,
    ObjectivesLine = ObjectivesLine, Coords = Coords, QuestText = QuestText, CleanTitle = CleanTitle,
    GuessQuestID = function(title, level) return MD and GuessQuestID(title, level) or nil end,
    LevelRange = function()
        local lvl = UnitLevel("player")
        if GetDB().showLow then return 1, lvl + LEVEL_ABOVE end
        return mmax(1, lvl - LEVEL_BELOW), lvl + LEVEL_ABOVE
    end,
    ShowTaken = function()
        if UseQuestLog() then
            IR.ui.Open("quests")
            return
        end
        if not Board:IsShown() then IR:ShowBoard(GetRealZoneText()) end
        Board.tab = TAB_TAKEN
        Board.page = 1
        IR:Redraw()
    end,
}
