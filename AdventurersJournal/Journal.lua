-- Adventurer's Journal: a diary that writes itself while you play.
-- Entries are stored small (kind + a few words) and turned into sentences when shown,
-- with the wording picked once and kept, so the same day always reads the same.

BINDING_HEADER_ADVENTURERSJOURNAL = "Adventurer's Journal"
BINDING_NAME_ADVENTURERSJOURNAL_TOGGLE = "Open / close the journal"

local T = AdventurersJournal_Texts
local AJ = CreateFrame("Frame", "AdventurersJournalCore")
local DB

local getn, tinsert, tconcat = table.getn, table.insert, table.concat
local sfind, sgsub, slower, sformat, ssub = string.find, string.gsub, string.lower, string.format, string.sub
local floor = math.floor

local SESSION_GAP = 20 * 60      -- a break longer than this is written down ("later that day ...")
local PROFESSIONS = {
	["Alchemy"] = true, ["Blacksmithing"] = true, ["Enchanting"] = true, ["Engineering"] = true,
	["Herbalism"] = true, ["Leatherworking"] = true, ["Mining"] = true, ["Skinning"] = true,
	["Tailoring"] = true, ["Cooking"] = true, ["First Aid"] = true, ["Fishing"] = true,
	["Lockpicking"] = true, ["Riding"] = true,
}
local SKILL_STEPS = { [75] = true, [150] = true, [225] = true, [300] = true }
local GOLD_STEPS = { 1, 10, 50, 100, 250, 500, 1000, 5000 }
-- ink on the parchment page (1.3: plain fonts set by hand, no shadows)
local FONT_HEAD = "Fonts\\MORPHEUS.TTF"
local FONT_TEXT = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
local INK = {
	title = { 0.22, 0.12, 0.03 },   -- day heading, Morpheus 18
	body  = { 0.10, 0.07, 0.03 },   -- the story, Friz 13
	meta  = { 0.33, 0.22, 0.10 },   -- level and places, Friz 12
}
-- colours made for dark tooltips, deepened so they read on paper (item links keep their hue)
local PAPER_HEX = {
	["ffffffff"] = "ff2a1d0e",   -- white (common) -> ink
	["ff9d9d9d"] = "ff55504a",   -- grey (poor)
	["ff1eff00"] = "ff137000",   -- green (uncommon)
	["ffe6cc80"] = "ff7a5c14",   -- pale gold (artifact)
	["ffffd100"] = "ff7a5800",   -- normal gold text
	["ffffff00"] = "ff7a6a00",   -- yellow
}

local function Print(msg)
	DEFAULT_CHAT_FRAME:AddMessage("|cffd8c08aJournal:|r " .. msg)
end

-- ------------------------------------------------------------
-- message patterns from the game's own strings
-- ------------------------------------------------------------

local function ToPattern(gs)
	if type(gs) ~= "string" then return nil end
	local p = sgsub(gs, "([%(%)%.%[%]%*%+%-%?%^%$])", "%%%1")
	p = sgsub(p, "%%s", "(.+)")
	p = sgsub(p, "%%d", "(%%d+)")
	return "^" .. p .. "$"
end

local P = {}
local function G(name, fallback) return ToPattern(getglobal(name) or fallback) end
P.lootSelf = G("LOOT_ITEM_SELF", "You receive loot: %s.")
P.lootSelfMulti = G("LOOT_ITEM_SELF_MULTIPLE", "You receive loot: %sx%d.")
P.lootPushed = G("LOOT_ITEM_PUSHED_SELF", "You receive item: %s.")
P.lootPushedMulti = G("LOOT_ITEM_PUSHED_SELF_MULTIPLE", "You receive item: %sx%d.")
P.explored = G("ERR_ZONE_EXPLORED", "Discovered: %s")
P.exploredXP = G("ERR_ZONE_EXPLORED_XP", "Discovered %s: %d experience gained")
P.repChange = G("FACTION_STANDING_CHANGED", "You are now %s with %s.")
P.skillUp = G("SKILL_RANK_UP", "Your skill in %s has increased to %d.")
P.skillGained = G("ERR_SKILL_GAINED_S", "You have gained the %s skill.")
P.learnSpell = G("ERR_LEARN_SPELL_S", "You have learned a new spell: %s.")
P.learnAbility = G("ERR_LEARN_ABILITY_S", "You have learned a new ability: %s.")
P.learnRecipe = G("ERR_LEARN_RECIPE_S", "You have learned how to create a new item: %s.")
P.home = G("ERR_DEATHBIND_SUCCESS_S", "%s is now your home.")
P.questAccepted = G("ERR_QUEST_ACCEPTED_S", "Quest accepted: %s")
P.slain = G("SELFKILLOTHER", "You have slain %s!")
P.dies = G("UNITDIESOTHER", "%s dies.")
P.xpKill = G("COMBATLOG_XPGAIN_FIRSTPERSON", "%s dies, you gain %d experience.")
P.newTaxi = G("ERR_NEWTAXIPATH", "New flight path discovered!")
P.fall = G("VSENVIRONMENTALDAMAGE_FALLING_SELF", "You fall and lose %d health.")
P.drown = G("VSENVIRONMENTALDAMAGE_DROWNING_SELF", "You are drowning and lose %d health.")
P.fire = G("VSENVIRONMENTALDAMAGE_FIRE_SELF", "You suffer %d points of fire damage.")
P.lava = G("VSENVIRONMENTALDAMAGE_LAVA_SELF", "You lose %d health for swimming in lava.")
-- "X hits you", "X's Spell hits you", "You suffer N damage from X's Spell"
local HIT_PATTERNS = {
	G("COMBATHITOTHERSELF", "%s hits you for %d."),
	G("COMBATHITCRITOTHERSELF", "%s crits you for %d."),
	G("SPELLLOGSCHOOLOTHERSELF", "%s's %s hits you for %d %s damage."),
	G("SPELLLOGCRITSCHOOLOTHERSELF", "%s's %s crits you for %d %s damage."),
	G("SPELLLOGOTHERSELF", "%s's %s hits you for %d."),
	G("SPELLLOGCRITOTHERSELF", "%s's %s crits you for %d."),
}
local DOT_PATTERN = G("PERIODICAURADAMAGEOTHERSELF", "You suffer %d %s damage from %s's %s.")

-- ------------------------------------------------------------
-- helpers
-- ------------------------------------------------------------

local function Period()
	local h = GetGameTime()
	if h >= 5 and h < 11 then return "morning" end
	if h >= 11 and h < 17 then return "day" end
	if h >= 17 and h < 21 then return "evening" end
	return "night"
end

local function Place()
	local sub, zone = GetSubZoneText(), GetRealZoneText()
	if sub and sub ~= "" then return sub end
	return zone or "somewhere"
end

-- pick a variant, never the same one twice in a row for the same list
local function Pick(listName, count)
	if count <= 1 then return 1 end
	DB.lastPick = DB.lastPick or {}
	local last = DB.lastPick[listName]
	local v = math.random(count)
	if v == last then v = math.mod(v, count) + 1 end
	DB.lastPick[listName] = v
	return v
end

local function Fill(text, a)
	return (sgsub(text, "{(%w+)}", function(key)
		local v = a and a[key]
		if v == nil then return "?" end
		return tostring(v)
	end))
end

-- ------------------------------------------------------------
-- days and entries
-- ------------------------------------------------------------

local function CurrentDay()
	return DB and DB.days[getn(DB.days)]
end

-- 1.5: a day of the journal is a day of the calendar: everything on one date goes under it
local function DateKey(t)
	return date("%Y-%m-%d", t or time())
end
local function IsToday(day)
	return day and day.d and DateKey(day.d) == DateKey() or false
end

-- Right after login the game can still report an empty zone name. Such a day starts
-- without a zone; CheckZone fills it in quietly once the name is known.
local function ZoneNow()
	local z = GetRealZoneText()
	if z == "" then return nil end
	return z
end

local function StartDay()
	local day = {
		d = time(), lv = UnitLevel("player"), z = ZoneNow(), p = Period(),
		v = math.random(3), e = {},
	}
	if getn(DB.days) == 0 and UnitLevel("player") <= 2 then day.first = true end
	tinsert(DB.days, day)
	DB.last = time()
	AJ.dayZones, AJ.dayDungeons = {}, {}
	AJ.lastZone = day.z
	if day.z and DB.seen.zones then DB.seen.zones[day.z] = true end
	return day
end

-- A day with nothing written in it (only a waking thought) is reused when the
-- next session starts, instead of piling up empty days.
local function ReuseDay(day)
	day.d, day.lv, day.lvEnd, day.p = time(), UnitLevel("player"), nil, Period()
	day.z, day.wake, day.v = ZoneNow(), nil, math.random(3)
	DB.last = time()
	AJ.dayZones, AJ.dayDungeons = {}, {}
	AJ.lastZone = day.z
	if day.z and DB.seen.zones then DB.seen.zones[day.z] = true end
	return day
end

local Refresh   -- defined with the UI

local function Add(kind, args, listName, count)
	if not DB then return end
	local day = CurrentDay()
	-- played past midnight: what happens now belongs to the new date
	if not day or (getn(day.e) > 0 and not IsToday(day)) then day = StartDay() end
	local e = { k = kind, a = args or {}, t = time(), p = Period(), z = ZoneNow() }
	if listName and count then e.v = Pick(listName, count) end
	tinsert(day.e, e)
	DB.last = time()
	if UnitLevel("player") > (day.lvEnd or day.lv or 0) then day.lvEnd = UnitLevel("player") end
	if Refresh then Refresh(true) end
	return e
end

-- public: Inner Voice gives the waking thought of the day
function AdventurersJournal_SetWakeLine(text)
	if not DB or type(text) ~= "string" then return end
	local day = CurrentDay() or StartDay()
	if not day.wake then
		day.wake = text
		if Refresh then Refresh(true) end
	end
end

-- public: a note written by the player
function AdventurersJournal_AddNote(text)
	if type(text) ~= "string" or text == "" then return end
	Add("note", { text = text })
end

-- public (Innkeeper Rumors): an innkeeper told what work there is around
function AdventurersJournal_AddRumor(who, zone, count)
	if not DB or not zone then return end
	who = who or "the innkeeper"
	count = tonumber(count) or 0
	if count == 0 then
		Add("rumor", { who = who, zone = zone, count = 0 }, "rumorNone", getn(T.rumorNone))
	else
		Add("rumor", { who = who, zone = zone, count = count }, "rumorHeard", getn(T.rumorHeard))
	end
end

-- "2 silver and 15 copper"
local function MoneyWords(c)
	c = math.floor(c or 0)
	local g, s, k = math.floor(c / 10000), math.mod(math.floor(c / 100), 100), math.mod(c, 100)
	local parts = {}
	if g > 0 then tinsert(parts, g .. " gold") end
	if s > 0 then tinsert(parts, s .. " silver") end
	if k > 0 then tinsert(parts, k .. " copper") end
	if getn(parts) == 0 then return nil end
	return tconcat(parts, " ")   -- "1 gold 20 silver", one item in a list
end

local function AndList(list)
	local n = getn(list)
	if n == 0 then return nil end
	if n == 1 then return list[1] end
	local out = list[1]
	local i
	for i = 2, n - 1 do out = out .. ", " .. list[i] end
	return out .. " and " .. list[n]
end

-- what the quest frame shows as the reward being given (choice: the item picked)
local function RewardText(choice)
	local got = {}
	local function item(kind, i)
		local link = GetQuestItemLink and GetQuestItemLink(kind, i)
		local name, _, count = GetQuestItemInfo(kind, i)
		-- 1.7.1: an item the game has not loaded yet has an empty name: no "[]" on the page
		if link == "" then link = nil end
		link = link or ((name and name ~= "") and ("[" .. name .. "]") or nil)
		if link then
			if count and count > 1 then link = count .. " " .. link end
			tinsert(got, link)
		end
	end
	if choice and choice > 0 and GetQuestItemInfo then item("choice", choice) end
	if GetNumQuestRewards and GetQuestItemInfo then
		local i
		for i = 1, (GetNumQuestRewards() or 0) do item("reward", i) end
	end
	local coin = MoneyWords(GetRewardMoney and GetRewardMoney() or 0)
	if coin then tinsert(got, coin) end
	return AndList(got)
end

-- ------------------------------------------------------------
-- turning entries into sentences
-- ------------------------------------------------------------

local function ItemText(a)
	local hex = "|cff0070dd"
	if ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[a.q or 3] and ITEM_QUALITY_COLORS[a.q or 3].hex then
		hex = ITEM_QUALITY_COLORS[a.q or 3].hex
	end
	return hex .. "[" .. (a.item or "?") .. "]|r"
end

local function ShortNode(name)
	if type(name) ~= "string" then return name end
	local _, _, short = sfind(name, "^(.-),")
	return short or name
end

local function FromList(list, v)
	local n = getn(list)
	if n == 0 then return "" end
	return list[math.mod((v or 1) - 1, n) + 1]
end

local function Sentence(e)
	local a, k, v = e.a, e.k, e.v
	local f = {}
	local key, val
	for key, val in pairs(a) do f[key] = val end
	f.zone = f.zone or e.z
	if k == "zone" then
		local list = (a.mode == "new" and T.zoneNew) or (a.mode == "back" and T.zoneBack) or T.zoneArrive
		local s = Fill(FromList(list, v), f)
		if a.mode ~= "back" and T.zoneFlavor[a.zone] then s = s .. " " .. T.zoneFlavor[a.zone] end
		return s
	elseif k == "dungeon" then
		local s = Fill(FromList(a.mode == "new" and T.dungeonNew or T.dungeonBack, v), f)
		if a.mode == "new" and T.dungeonFlavor[a.zone] then s = s .. " " .. T.dungeonFlavor[a.zone] end
		return s
	elseif k == "explore" then return Fill(FromList(T.explore, v), f)
	elseif k == "accept" then
		local s = Fill(FromList(a.npc and T.accept or T.acceptNoNpc, v), f)
		if a.who then s = s .. " " .. Fill(FromList(T.acceptRumor, a.wv), f) end
		return s
	elseif k == "complete" then
		local s = Fill(FromList(a.npc and T.complete or T.completeNoNpc, v), f)
		if a.got then s = s .. " " .. Fill(FromList(a.npc and T.completeGot or T.completeGotNoNpc, a.gv), f) end
		return s
	elseif k == "rumor" then
		if (a.count or 0) == 0 then return Fill(FromList(T.rumorNone, v), f) end
		f.count = a.count == 1 and "one task" or (a.count .. " tasks")
		return Fill(FromList(T.rumorHeard, v), f)
	elseif k == "abandon" then return Fill(FromList(T.abandon, v), f)
	elseif k == "level" then
		if T.levelSpecial[a.level] then return T.levelSpecial[a.level] end
		return Fill(FromList(T.level, v), f)
	elseif k == "death" then
		local list = T.death
		if a.killer == "fall" then list = T.deathFall
		elseif a.killer == "water" then list = T.deathWater
		elseif a.killer == "fire" then list = T.deathFire
		elseif a.killer then list = T.deathBy end
		return Fill(FromList(list, v), f)
	elseif k == "alive" then return FromList(T.alive, v)
	elseif k == "kill" then return Fill(FromList(T.kill[a.class] or T.kill.elite, v), f)
	elseif k == "loot" then
		f.item = ItemText(a)
		return Fill(FromList(T.loot[a.q] or T.loot[3], v), f)
	elseif k == "taxinew" then
		f.node = ShortNode(a.node)
		return Fill(FromList(T.taxiNew, v), f)
	elseif k == "flight" then
		f.from, f.to = ShortNode(a.from), ShortNode(a.to)
		return Fill(FromList(T.flight, v), f)
	elseif k == "rep" then return Fill(FromList(T.rep, v), f)
	elseif k == "home" then return Fill(FromList(T.home, v), f)
	elseif k == "skill" then return Fill(FromList(a.new and T.skillNew or T.skill, v), f)
	elseif k == "money" then
		if a.gold == 1 then return T.moneyFirst end
		return Fill(FromList(T.money, v), f)
	elseif k == "learn" then return Fill(FromList(T.learn, v), f)
	elseif k == "note" then return T.noteIntro .. " \"" .. (a.text or "") .. "\""
	elseif k == "resume" then return Fill(FromList(T.resume, v), f)
	elseif k == "pet" then
		local list = (a.mode == "first" and T.petFirst) or (a.mode == "death" and T.petDeath) or T.petNew
		local s = FromList(list, v)
		-- 1.7.1: "an owl", not "a owl"
		if type(f.family) == "string" and sfind(f.family, "^[AEIOUaeiou]") then
			s = sgsub(s, "^([Aa]) {family}", "%1n {family}")
			s = sgsub(s, "([^%a])([Aa]) {family}", "%1%2n {family}")
		end
		return Fill(s, f)
	end
	return ""
end

local MONTHS = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" }
local function DayTitle(i, day)
	local m = tonumber(date("%m", day.d)) or 1
	return sformat("Day %d  -  %d %s %s", i, tonumber(date("%d", day.d)) or 1, MONTHS[m] or "", date("%Y", day.d))
end

-- a day as (header line, story): the book shows them in their own type
local function DayParts(day)
	local out = {}
	-- small header line: levels and places
	local zones, seenZ = {}, {}
	if day.z and day.z ~= "" then tinsert(zones, day.z) seenZ[day.z] = true end
	local i
	for i = 1, getn(day.e) do
		local z = day.e[i].z
		if z and z ~= "" and not seenZ[z] then seenZ[z] = true tinsert(zones, z) end
	end
	local lv = "Level " .. (day.lv or "?")
	if day.lvEnd and day.lvEnd ~= day.lv then lv = lv .. " to " .. day.lvEnd end
	if getn(zones) > 0 then lv = lv .. "  -  " .. tconcat(zones, ", ") end

	-- opening
	local para = {}
	local dayZone = zones[1] or "these lands"
	if day.first then
		tinsert(para, Fill(FromList(T.firstDay, day.v), { zone = dayZone }))
	elseif day.wake then
		tinsert(para, day.wake)
	else
		tinsert(para, Fill(FromList(T.dayStart[day.p or "day"], day.v), { zone = dayZone }))
	end

	local lastZone, lastP = day.z, day.p
	for i = 1, getn(day.e) do
		local e = day.e[i]
		local newPara = false
		if e.p and lastP and e.p ~= lastP then
			tinsert(out, tconcat(para, " "))
			para = {}
			tinsert(para, Fill(FromList(T.turn[e.p], i), { zone = e.z or lastZone or dayZone }))
			newPara = true
		end
		if not newPara and ((e.z and lastZone and e.z ~= lastZone) or getn(para) >= 4 or e.k == "death"
			or e.k == "resume") then
			tinsert(out, tconcat(para, " "))
			para = {}
		end
		local s = Sentence(e)
		if s ~= "" then tinsert(para, s) end
		lastZone, lastP = e.z or lastZone, e.p or lastP
	end
	if getn(para) > 0 then tinsert(out, tconcat(para, " ")) end
	return lv, tconcat(out, "\n\n")
end

-- the whole day as one text (kept for other addons and the tests)
local function RenderDay(day)
	local lv, story = DayParts(day)
	return "|cff5a3c1e" .. lv .. "|r\n\n" .. story
end
AdventurersJournal_RenderDay = RenderDay

-- deepen light colour codes for the paper page
local function OnPaper(text)
	return (sgsub(text or "", "|c(%x%x%x%x%x%x%x%x)", function(hex)
		return "|c" .. (PAPER_HEX[slower(hex)] or hex)
	end))
end

-- public (Innkeeper Rumors 2.9 shows this journal as a tab of its book)
function AdventurersJournal_NumDays()
	return DB and getn(DB.days) or 0
end
-- cheap facts for a list: title, time, first place, level at the start
function AdventurersJournal_DayInfo(i)
	local day = DB and DB.days[i]
	if not day then return nil end
	local zone = day.z
	if (not zone or zone == "") and day.e and day.e[1] then zone = day.e[1].z end
	return DayTitle(i, day), day.d, zone, day.lv
end
-- the page itself: the small line with levels and places, and the story, inked for paper
function AdventurersJournal_DayText(i)
	local day = DB and DB.days[i]
	if not day then return nil end
	local lv, story = DayParts(day)
	return lv, OnPaper(story)
end
-- the day a moment belongs to
function AdventurersJournal_DayAt(t)
	if not DB or not t then return nil end
	local found
	local i
	for i = 1, getn(DB.days) do
		if DB.days[i].d and DB.days[i].d <= t then found = i end
	end
	return found
end

-- the Innkeeper Rumors book shows the journal, unless you asked for this addon's own window
local function InBook(action, arg)
	if DB and DB.ownWindow then return false end
	if not InnkeeperRumors_Book then return false end
	local ok, shown = pcall(InnkeeperRumors_Book, action, arg)
	return ok and shown
end

-- ------------------------------------------------------------
-- what happens in the world
-- ------------------------------------------------------------

AJ.recent = {}           -- recently recorded quest titles (avoid doubles)
AJ.targets = {}          -- name -> { cls = classification, t = GetTime() }
AJ.learnBuffer = {}

local function RecentlyRecorded(kind, title)
	local key = kind .. "|" .. (title or "")
	local t = AJ.recent[key]
	return t and GetTime() - t < 10
end
local function MarkRecorded(kind, title)
	AJ.recent[kind .. "|" .. (title or "")] = GetTime()
end

local function RecordAccept(title, npc)
	if not title or title == "" or RecentlyRecorded("accept", title) then return end
	MarkRecorded("accept", title)
	local list = npc and T.accept or T.acceptNoNpc
	local args = { title = title, npc = npc }
	-- Innkeeper Rumors knows who first told of it
	if InnkeeperRumors_QuestContext then
		local ok, ctx = pcall(InnkeeperRumors_QuestContext, "accept", title)
		if ok and type(ctx) == "table" and ctx.rumorFrom then
			args.who = ctx.rumorFrom
			args.wv = math.random(getn(T.acceptRumor))
		end
	end
	Add("accept", args, npc and "accept" or "acceptNoNpc", getn(list))
end

local function CheckZone()
	local zone = GetRealZoneText()
	if not zone or zone == "" then return end
	local inInstance, kind = IsInInstance()
	-- the day began before the zone name was known: this is where we woke up,
	-- not a journey, so fill it in without writing a line
	local today = CurrentDay()
	if today and not today.z then
		today.z = zone
		AJ.lastZone = zone
		if inInstance and (kind == "party" or kind == "raid") then
			DB.seen.dungeons[zone] = true
			AJ.dayDungeons[zone] = true
		elseif not inInstance then
			DB.seen.zones[zone] = true
		end
		if Refresh then Refresh(true) end
		return
	end
	if inInstance and (kind == "party" or kind == "raid") then
		if AJ.lastZone == zone then return end
		AJ.lastZone = zone
		if not DB.seen.dungeons[zone] then
			DB.seen.dungeons[zone] = true
			AJ.dayDungeons[zone] = true
			Add("dungeon", { zone = zone, mode = "new" }, "dungeonNew", getn(T.dungeonNew))
		elseif not AJ.dayDungeons[zone] then
			AJ.dayDungeons[zone] = true
			Add("dungeon", { zone = zone, mode = "back" }, "dungeonBack", getn(T.dungeonBack))
		end
		return
	end
	if inInstance then return end   -- battlegrounds
	if AJ.lastZone == zone then return end
	AJ.lastZone = zone
	local mode
	if not DB.seen.zones[zone] then
		DB.seen.zones[zone] = true
		mode = DB.fresh and "new" or "arrive"
	else
		mode = "back"
	end
	local list = (mode == "new" and T.zoneNew) or (mode == "back" and T.zoneBack) or T.zoneArrive
	Add("zone", { zone = zone, mode = mode }, "zone" .. mode, getn(list))
end

local function CheckMoney(silent)
	local gold = floor((GetMoney() or 0) / 10000)
	local top, i
	for i = 1, getn(GOLD_STEPS) do
		local step = GOLD_STEPS[i]
		if gold >= step and not DB.seen.money[step] then
			DB.seen.money[step] = true
			top = step
		end
	end
	if top and not silent then Add("money", { gold = top }, "money", getn(T.money)) end
end

local function FlushLearned()
	if getn(AJ.learnBuffer) == 0 then return end
	local list = AJ.learnBuffer
	AJ.learnBuffer = {}
	local text
	if getn(list) == 1 then
		text = list[1]
	else
		local last = table.remove(list)
		text = tconcat(list, ", ") .. " and " .. last
	end
	Add("learn", { spells = text }, "learn", getn(T.learn))
end

local function KnownTaxiNodes()
	local out, current = {}, nil
	local i
	for i = 1, NumTaxiNodes() do
		local name, kind = TaxiNodeName(i), TaxiNodeGetType(i)
		if name and (kind == "CURRENT" or kind == "REACHABLE") then
			out[name] = true
			if kind == "CURRENT" then current = name end
		end
	end
	return out, current
end

local function OnTaxiOpened()
	local known, current = KnownTaxiNodes()
	local name
	if not DB.seen.taxiInit then
		DB.seen.taxiInit = true
		for name in pairs(known) do DB.seen.taxi[name] = true end
		-- the node just learned when talking to this flight master still counts
		if current and AJ.newTaxiAt and GetTime() - AJ.newTaxiAt < 15 then
			Add("taxinew", { node = current }, "taxiNew", getn(T.taxiNew))
		end
		return
	end
	for name in pairs(known) do
		if not DB.seen.taxi[name] then
			DB.seen.taxi[name] = true
			Add("taxinew", { node = name }, "taxiNew", getn(T.taxiNew))
		end
	end
end

local function NoteAttacker(msg)
	local i, a
	for i = 1, getn(HIT_PATTERNS) do
		local p = HIT_PATTERNS[i]
		if p then
			local _, _, who = sfind(msg, p)
			if who then AJ.attacker, AJ.attackerAt = who, GetTime() return end
		end
	end
	if DOT_PATTERN then
		local _, _, _, _, who = sfind(msg, DOT_PATTERN)
		if who then AJ.attacker, AJ.attackerAt = who, GetTime() return end
	end
	if P.fall and sfind(msg, P.fall) then AJ.attacker, AJ.attackerAt = "fall", GetTime() return end
	if P.drown and sfind(msg, P.drown) then AJ.attacker, AJ.attackerAt = "water", GetTime() return end
	if (P.fire and sfind(msg, P.fire)) or (P.lava and sfind(msg, P.lava)) then
		AJ.attacker, AJ.attackerAt = "fire", GetTime()
	end
end

local function OnKillMessage(msg)
	local _, _, name = sfind(msg, P.slain or "^$")
	local byMe = name ~= nil
	if not name and P.xpKill then
		_, _, name = sfind(msg, P.xpKill)
		byMe = name ~= nil
	end
	if not name and P.dies then _, _, name = sfind(msg, P.dies) end
	if not name then return end
	local c = AJ.targets[name]
	if not c or GetTime() - c.t > 300 then return end
	if not byMe and not (AJ.combatAt and GetTime() - AJ.combatAt < 15) then return end
	local cls = c.cls
	local inInstance = IsInInstance()
	local wanted = cls == "rare" or cls == "rareelite" or cls == "worldboss" or (cls == "elite" and not inInstance)
	if not wanted or DB.seen.kills[name] then return end
	DB.seen.kills[name] = true
	Add("kill", { name = name, class = cls }, "kill" .. cls, getn(T.kill[cls] or T.kill.elite))
end

local function OnLoot(msg)
	local link
	local pats = { P.lootSelfMulti, P.lootSelf, P.lootPushedMulti, P.lootPushed }
	local i
	for i = 1, getn(pats) do
		if pats[i] then
			local _, _, l = sfind(msg, pats[i])
			if l then link = l break end
		end
	end
	if not link then return end
	local _, _, id = sfind(link, "item:(%d+)")
	local _, _, name = sfind(link, "%[(.-)%]")
	if not id or not name then return end
	local q
	local _, _, quality = GetItemInfo(tonumber(id))
	q = tonumber(quality)
	if not q then
		local _, _, hex = sfind(link, "^|c(%x%x%x%x%x%x%x%x)")
		local known = { ff0070dd = 3, ffa335ee = 4, ffff8000 = 5 }
		q = hex and known[slower(hex)]
	end
	if not q or q < 3 then return end
	if q > 5 then q = 5 end
	Add("loot", { item = name, q = q }, "loot" .. q, getn(T.loot[q] or T.loot[3]))
end

local function OnSystem(msg)
	local _, _, a, b
	if P.exploredXP then _, _, a = sfind(msg, P.exploredXP) end
	if not a and P.explored then _, _, a = sfind(msg, P.explored) end
	if a then
		if not RecentlyRecorded("explore", a) then
			MarkRecorded("explore", a)
			Add("explore", { sub = a }, "explore", getn(T.explore))
		end
		return
	end
	if P.newTaxi and sfind(msg, P.newTaxi) then AJ.newTaxiAt = GetTime() return end
	_, _, a = sfind(msg, P.home or "^$")
	if a then Add("home", { place = a }, "home", getn(T.home)) return end
	_, _, a = sfind(msg, P.questAccepted or "^$")
	if a then
		local pend = AJ.pendingAccept
		local npc = pend and pend.title == a and GetTime() - pend.t < 10 and pend.npc or nil
		RecordAccept(a, npc)
		return
	end
	_, _, a = sfind(msg, P.learnSpell or "^$")
	if not a then _, _, a = sfind(msg, P.learnAbility or "^$") end
	if not a then _, _, a = sfind(msg, P.learnRecipe or "^$") end
	if a then
		tinsert(AJ.learnBuffer, a)
		AJ.learnAt = GetTime()
	end
end

local function OnSkill(msg)
	local _, _, skill, value = sfind(msg, P.skillUp or "^$")
	if skill then
		value = tonumber(value)
		if PROFESSIONS[skill] and SKILL_STEPS[value] then
			Add("skill", { skill = skill, value = value }, "skill", getn(T.skill))
		end
		return
	end
	_, _, skill = sfind(msg, P.skillGained or "^$")
	if skill and PROFESSIONS[skill] then
		Add("skill", { skill = skill, new = true }, "skillNew", getn(T.skillNew))
	end
end

-- ------------------------------------------------------------
-- hooks on the game's own actions (all chained)
-- ------------------------------------------------------------

-- 1.7.1: what the journal writes runs inside pcall, so an error in it can never keep the game
-- from accepting, turning in or abandoning a quest, or from taking the flight
local function NoteAccept()
	local title, npc = GetTitleText(), UnitName("npc")
	AJ.pendingAccept = { title = title, npc = npc, t = GetTime() }
	RecordAccept(title, npc)
end

local function NoteComplete(choice)
	local title, npc = GetTitleText(), UnitName("npc")
	if title and title ~= "" and not RecentlyRecorded("complete", title) then
		MarkRecorded("complete", title)
		local list = npc and T.complete or T.completeNoNpc
		local args = { title = title, npc = npc }
		local ok, got = pcall(RewardText, choice)
		if ok and got then
			args.got = got
			args.gv = math.random(getn(T.completeGot))
		end
		Add("complete", args, npc and "complete" or "completeNoNpc", getn(list))
	end
end

local function NoteAbandon()
	local sel = GetQuestLogSelection and GetQuestLogSelection()
	local title = sel and sel > 0 and GetQuestLogTitle(sel)
	if title then Add("abandon", { title = title }, "abandon", getn(T.abandon)) end
end

local function NoteFlight(node)
	local to = node and TaxiNodeName(node)
	local _, from = KnownTaxiNodes()
	if to and from and to ~= from then
		Add("flight", { from = from, to = to }, "flight", getn(T.flight))
	end
end

local function HookAll()
	if AJ.hooked then return end
	AJ.hooked = true
	if type(AcceptQuest) == "function" then
		local orig = AcceptQuest
		AcceptQuest = function(a1, a2, a3)
			pcall(NoteAccept)
			return orig(a1, a2, a3)
		end
	end
	if type(GetQuestReward) == "function" then
		local orig = GetQuestReward
		GetQuestReward = function(a1, a2, a3)
			pcall(NoteComplete, a1)
			return orig(a1, a2, a3)
		end
	end
	if type(AbandonQuest) == "function" then
		local orig = AbandonQuest
		AbandonQuest = function(a1, a2, a3)
			pcall(NoteAbandon)
			return orig(a1, a2, a3)
		end
	end
	if type(TakeTaxiNode) == "function" then
		local orig = TakeTaxiNode
		TakeTaxiNode = function(a1, a2, a3)
			pcall(NoteFlight, a1)
			return orig(a1, a2, a3)
		end
	end
end

-- ------------------------------------------------------------
-- events
-- ------------------------------------------------------------

-- the companion (a hunter's pet): a new one is written down once, its falls too
local function PetName()
	if not UnitExists("pet") then return nil end
	if HasPetUI then
		local _, isHunterPet = HasPetUI()
		if not isHunterPet then return nil end
	end
	local name = UnitName("pet")
	if not name or name == "" or name == UNKNOWNOBJECT or name == "Unknown" then return nil end
	return name
end

local function CheckPet(first)
	if not DB then return end
	DB.pets = DB.pets or {}
	local name = PetName()
	if first and not DB.petsSeen then
		-- the first look: a pet you already have gets its page now, once. The game may name the
		-- pet a moment after login, so a pet that comes in the next 20 seconds counts as this look.
		DB.petsSeen = true
		AJ.firstLookUntil = GetTime() + 20
		if name and not DB.pets[name] then
			local family = string.lower(UnitCreatureFamily and UnitCreatureFamily("pet") or "beast")
			DB.pets[name] = { f = family, t = time() }
			AJ.firstLookUntil = nil
			Add("pet", { mode = "first", pet = name, family = family }, "petFirst", getn(T.petFirst))
		end
		return
	end
	DB.petsSeen = true
	if not name or DB.pets[name] then return end
	local family = string.lower(UnitCreatureFamily and UnitCreatureFamily("pet") or "beast")
	DB.pets[name] = { f = family, t = time() }
	if AJ.firstLookUntil and GetTime() < AJ.firstLookUntil then
		AJ.firstLookUntil = nil
		Add("pet", { mode = "first", pet = name, family = family }, "petFirst", getn(T.petFirst))
	else
		Add("pet", { mode = "new", pet = name, family = family }, "petNew", getn(T.petNew))
	end
end

local function CheckPetDeath()
	local name = PetName()
	if not name then AJ.petDead = nil return end
	if UnitIsDead("pet") then
		if not AJ.petDead then
			AJ.petDead = true
			Add("pet", { mode = "death", pet = name, place = Place() }, "petDeath", getn(T.petDeath))
		end
	elseif (UnitHealth("pet") or 0) > 0 then
		AJ.petDead = nil
	end
end

local EVENTS = {
	"UNIT_PET", "UNIT_HEALTH",
	"VARIABLES_LOADED", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "PLAYER_LEVEL_UP",
	"PLAYER_DEAD", "PLAYER_ALIVE", "PLAYER_UNGHOST", "PLAYER_MONEY", "TAXIMAP_OPENED",
	"PLAYER_TARGET_CHANGED", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "PLAYER_LOGOUT",
	"CHAT_MSG_SYSTEM", "UI_INFO_MESSAGE", "CHAT_MSG_LOOT", "CHAT_MSG_SKILL",
	"CHAT_MSG_COMBAT_FACTION_CHANGE", "CHAT_MSG_COMBAT_HOSTILE_DEATH", "CHAT_MSG_COMBAT_XP_GAIN",
	"CHAT_MSG_COMBAT_CREATURE_VS_SELF_HITS", "CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE",
	"CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "CHAT_MSG_COMBAT_HOSTILEPLAYER_HITS",
	"CHAT_MSG_SPELL_HOSTILEPLAYER_DAMAGE", "CHAT_MSG_COMBAT_SELF_HITS", "CHAT_MSG_COMBAT_MISC_INFO",
}
local i
for i = 1, getn(EVENTS) do AJ:RegisterEvent(EVENTS[i]) end

-- 1.0 started days before the zone name was known. That left days with an empty
-- zone, a "traveled back to <zone>" (or "first time in <zone>") line written on
-- waking, and empty days from short sessions. Repair what is already saved.
local function MigrateV2()
	DB.seen.zones[""] = nil
	local i, j
	for i = 1, getn(DB.days) do
		local day = DB.days[i]
		day.e = day.e or {}
		if day.z == "" then day.z = nil end
		for j = 1, getn(day.e) do
			if day.e[j].z == "" then day.e[j].z = nil end
		end
		if not day.z then
			local first = day.e[1]
			if first and first.k == "zone" and first.a and first.a.zone then
				-- the waking place, written as a journey by mistake
				day.z = first.a.zone
				table.remove(day.e, 1)
			elseif first and first.z then
				day.z = first.z
			end
		end
	end
	-- drop the days that are now empty, but keep the newest one and a first day
	local kept, n = {}, getn(DB.days)
	for i = 1, n do
		local day = DB.days[i]
		if getn(day.e) > 0 or day.first or i == n then tinsert(kept, day) end
	end
	DB.days = kept
	-- the level read 0 when 1.0 created the journal, so every character looked new
	if DB.days[1] and (DB.days[1].lv or 0) > 2 and not DB.days[1].first then DB.fresh = false end
	DB.v = 2
end

-- 1.5: days used to start after every long break, so one date could hold several days.
-- Join them: each later one goes on under the first, after a "later that day" line.
local function MigrateV3()
	local merged = {}
	local i, j
	for i = 1, getn(DB.days) do
		local day = DB.days[i]
		local prev = merged[getn(merged)]
		if prev and prev.d and day.d and DateKey(prev.d) == DateKey(day.d) then
			-- a later "day" with only a waking thought had nothing happen in it: it is dropped
			if getn(day.e) > 0 then
				if getn(prev.e) > 0 or prev.wake then
					tinsert(prev.e, { k = "resume", a = { zone = day.z }, t = day.d, p = day.p, z = day.z,
						v = math.mod(i, getn(T.resume)) + 1 })
				end
				for j = 1, getn(day.e) do tinsert(prev.e, day.e[j]) end
			end
			local top = day.lvEnd or day.lv or 0
			if top > (prev.lvEnd or prev.lv or 0) then prev.lvEnd = top end
			if not prev.z then prev.z = day.z end
		else
			tinsert(merged, day)
		end
	end
	DB.days = merged
	DB.v = 3
end

local function InitDB()
	if type(AdventurersJournalDB) ~= "table" then AdventurersJournalDB = {} end
	DB = AdventurersJournalDB
	if not DB.v then
		-- a new journal; whether the character is brand new is decided at
		-- PLAYER_ENTERING_WORLD, because the level can read 0 this early
		DB.v = 3
		DB.days = {}
	end
	DB.days = DB.days or {}
	DB.seen = DB.seen or {}
	local k
	for _, k in ipairs({ "zones", "dungeons", "kills", "taxi", "money" }) do
		DB.seen[k] = DB.seen[k] or {}
	end
	DB.scale = DB.scale or 1
	if DB.v < 2 then MigrateV2() end
	if DB.v < 3 then MigrateV3() end
end

AJ:SetScript("OnEvent", function()
	if event == "VARIABLES_LOADED" then
		InitDB()
		HookAll()
		return
	end
	if not DB then return end

	if event == "UNIT_HEALTH" then
		if arg1 == "pet" then CheckPetDeath() end
		return
	elseif event == "UNIT_PET" then
		if arg1 == "player" then CheckPet(false) end
		return
	end

	if event == "PLAYER_ENTERING_WORLD" then
		if not AJ.session then
			AJ.session = true
			if DB.fresh == nil then DB.fresh = UnitLevel("player") <= 2 end
			local day = CurrentDay()
			if day and IsToday(day) then
				-- 1.5: the same date goes on in the same day; a long break is written down
				AJ.dayZones, AJ.dayDungeons = {}, {}
				AJ.lastZone = (day.e[getn(day.e)] and day.e[getn(day.e)].z) or day.z
				if getn(day.e) > 0 and DB.last and time() - DB.last > SESSION_GAP then
					Add("resume", { zone = ZoneNow() or AJ.lastZone }, "resume", getn(T.resume))
				end
			elseif not day or not DB.last or time() - DB.last > SESSION_GAP or not IsToday(day) then
				if day and getn(day.e) == 0 then ReuseDay(day) else StartDay() end
			else
				AJ.dayZones, AJ.dayDungeons = {}, {}
				AJ.lastZone = (day.e[getn(day.e)] and day.e[getn(day.e)].z) or day.z
			end
			if not DB.seen.moneyInit then
				DB.seen.moneyInit = true
				CheckMoney(true)
			end
			CheckPet(true)
		end
		AJ.dead = UnitIsDeadOrGhost("player")
		CheckZone()
	elseif event == "ZONE_CHANGED_NEW_AREA" then
		CheckZone()
	elseif event == "PLAYER_LEVEL_UP" then
		local lv = tonumber(arg1) or UnitLevel("player")
		local day = CurrentDay()
		if day then day.lvEnd = lv end
		Add("level", { level = lv }, "level", getn(T.level))
	elseif event == "PLAYER_DEAD" then
		AJ.dead = true
		local killer
		if AJ.attacker and AJ.attackerAt and GetTime() - AJ.attackerAt < 15 then killer = AJ.attacker end
		local list = T.death
		if killer == "fall" then list = T.deathFall
		elseif killer == "water" then list = T.deathWater
		elseif killer == "fire" then list = T.deathFire
		elseif killer then list = T.deathBy end
		Add("death", { killer = killer, place = Place() }, "death" .. (killer and "x" or ""), getn(list))
		AJ.attacker = nil
	elseif event == "PLAYER_UNGHOST" or event == "PLAYER_ALIVE" then
		if AJ.dead and not UnitIsDeadOrGhost("player") then
			AJ.dead = false
			Add("alive", {}, "alive", getn(T.alive))
		end
	elseif event == "PLAYER_MONEY" then
		CheckMoney(false)
	elseif event == "TAXIMAP_OPENED" then
		OnTaxiOpened()
	elseif event == "PLAYER_TARGET_CHANGED" then
		if UnitExists("target") and not UnitIsPlayer("target") and UnitCanAttack("player", "target") then
			local name = UnitName("target")
			if name then AJ.targets[name] = { cls = UnitClassification("target"), t = GetTime() } end
		end
	elseif event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED" then
		AJ.combatAt = GetTime()
	elseif event == "PLAYER_LOGOUT" then
		DB.last = time()
	elseif event == "CHAT_MSG_SYSTEM" or event == "UI_INFO_MESSAGE" then
		if arg1 then OnSystem(arg1) end
	elseif event == "CHAT_MSG_LOOT" then
		if arg1 then OnLoot(arg1) end
	elseif event == "CHAT_MSG_SKILL" then
		if arg1 then OnSkill(arg1) end
	elseif event == "CHAT_MSG_COMBAT_FACTION_CHANGE" then
		local _, _, standing, faction = sfind(arg1 or "", P.repChange or "^$")
		if standing then Add("rep", { standing = standing, faction = faction }, "rep", getn(T.rep)) end
	elseif event == "CHAT_MSG_COMBAT_HOSTILE_DEATH" or event == "CHAT_MSG_COMBAT_XP_GAIN" then
		if arg1 then OnKillMessage(arg1) end
	else
		if arg1 then NoteAttacker(arg1) end
	end
end)

-- learned spells arrive in a burst at the trainer: write them as one line
AJ:SetScript("OnUpdate", function()
	if AJ.learnAt and GetTime() - AJ.learnAt > 3 then
		AJ.learnAt = nil
		FlushLearned()
	end
end)

-- ------------------------------------------------------------
-- the book
-- ------------------------------------------------------------

-- 1.6: Folio's frame (the same as the Innkeeper Rumors book): dark metal, the book in the
-- ring, a red close button; inside, a torn parchment page on dark stone
local F = Folio
local Book = F.Window("AdventurersJournalFrame", { width = 400, height = 548, title = "Adventurer's Journal",
	portrait = F.TEX .. "portrait-book", body = "rock" })
Book:ClearAllPoints()
Book:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 40, -104)
Book:RegisterForDrag("LeftButton")
Book:SetScript("OnDragStart", function() this:StartMoving() end)
Book:SetScript("OnDragStop", function()
	this:StopMovingOrSizing()
	local p, _, rp, x, y = this:GetPoint(1)
	if DB then DB.pos = { p, rp, x, y } end
end)
tinsert(UISpecialFrames, "AdventurersJournalFrame")

local paper = Book:CreateTexture(nil, "BORDER")
paper:SetTexture(F.TEX .. "parchment")
paper:SetTexCoord(0, 300 / 512, 0, 408 / 512)
paper:SetWidth(362)
paper:SetHeight(486)
paper:SetPoint("TOP", Book, "TOP", 2, -54)

-- on the stone above the paper: the page counter between the two arrows
local pageTitle = Book:CreateFontString(nil, "OVERLAY")
F.Pen(pageTitle, 12)
pageTitle:SetPoint("TOP", Book, "TOP", 0, -32)
pageTitle:SetWidth(200)

local scroll = CreateFrame("ScrollFrame", "AdventurersJournalScroll", Book, "UIPanelScrollFrameTemplate")
scroll:SetWidth(280)
scroll:SetHeight(370)
scroll:SetPoint("TOPLEFT", paper, "TOPLEFT", 28, -30)
F.SkinScroll(scroll, true)
local child = CreateFrame("Frame", "AdventurersJournalScrollChild", scroll)
child:SetWidth(280)
child:SetHeight(10)
scroll:SetScrollChild(child)
-- on the paper: day heading, a small line with level and places, a rule, then the story
local function PageText(face, size, ink, justify)
	local fs = child:CreateFontString(nil, "OVERLAY")
	if GameFontBlack then fs:SetFontObject(GameFontBlack) end   -- something to fall back on
	fs:SetFont(face, size)
	fs:SetTextColor(ink[1], ink[2], ink[3])
	fs:SetShadowOffset(0, 0)
	fs:SetWidth(270)
	fs:SetJustifyH(justify)
	return fs
end
local heading = PageText(FONT_HEAD, 18, INK.title, "CENTER")
heading:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -4)
local meta = PageText(FONT_TEXT, 12, INK.meta, "CENTER")
meta:SetPoint("TOPLEFT", heading, "BOTTOMLEFT", 0, -3)
local rule = F.Rule(child)
rule:SetWidth(240)
rule:SetPoint("TOP", meta, "BOTTOM", 0, -4)
local body = PageText(FONT_TEXT, 13, INK.body, "LEFT")
body:SetPoint("TOPLEFT", meta, "BOTTOMLEFT", 0, -20)

local prev = F.Square("AdventurersJournalPrevPage", Book, "back", 22)
prev:SetPoint("TOPLEFT", Book, "TOPLEFT", 66, -27)
local nextB = F.Square("AdventurersJournalNextPage", Book, "next", 22)
nextB:SetPoint("TOPRIGHT", Book, "TOPRIGHT", -66, -27)

local function SmallButton(name, text, point, x)
	local b = F.Button(name, Book, text, 104, 24)
	b:SetPoint("BOTTOM" .. point, paper, "BOTTOM" .. point, x, 26)
	return b
end
local todayB = SmallButton("AdventurersJournalTodayButton", "Today", "LEFT", 30)
local noteB = SmallButton("AdventurersJournalNoteButton", "Add note", "RIGHT", -30)

-- a line to write on, in ink: a faint tint and a rule under it
local noteBox = CreateFrame("EditBox", "AdventurersJournalNoteBox", Book)
noteBox:SetWidth(290)
noteBox:SetHeight(20)
noteBox:SetPoint("BOTTOM", paper, "BOTTOM", 0, 58)
noteBox:SetAutoFocus(false)
noteBox:SetMaxLetters(200)
noteBox:SetFontObject(ChatFontNormal)
if noteBox.SetFont then noteBox:SetFont(FONT_TEXT, 13) end
if noteBox.SetShadowOffset then noteBox:SetShadowOffset(0, 0) end
noteBox:SetTextColor(INK.body[1], INK.body[2], INK.body[3])
noteBox:SetTextInsets(4, 4, 0, 0)
do
	local fill = noteBox:CreateTexture(nil, "BACKGROUND")
	fill:SetTexture(1, 0.96, 0.82, 0.35)
	fill:SetAllPoints(noteBox)
	local line = noteBox:CreateTexture(nil, "BORDER")
	line:SetTexture(0.34, 0.21, 0.07, 0.85)
	line:SetHeight(1)
	line:SetPoint("BOTTOMLEFT", noteBox, "BOTTOMLEFT", 0, 0)
	line:SetPoint("BOTTOMRIGHT", noteBox, "BOTTOMRIGHT", 0, 0)
end
noteBox:Hide()

Book.page = nil   -- index into DB.days, nil = last

local function ShowPage(i)
	if not DB then return end
	local n = getn(DB.days)
	if n == 0 then
		pageTitle:SetText("")
		heading:SetText("")
		meta:SetText("")
		rule:Hide()
		body:SetText("The pages are still empty. The story starts the next time you set out.")
		prev:Disable() nextB:Disable()
		return
	end
	if not i or i > n then i = n end
	if i < 1 then i = 1 end
	Book.page = i
	local lv, story = DayParts(DB.days[i])
	pageTitle:SetText(sformat("Page %d of %d", i, n))
	heading:SetText(DayTitle(i, DB.days[i]))
	meta:SetText(lv)
	rule:Show()
	body:SetText(OnPaper(story))
	-- FontString height follows the wrapped text; estimate if the client gives nothing useful
	local h = body:GetHeight() or 0
	if h < 20 then
		local text = body:GetText() or ""
		local _, breaks = sgsub(text, "\n", "")
		h = (floor(string.len(text) / 42) + breaks + 2) * 16
	end
	child:SetHeight(4 + (heading:GetHeight() or 20) + 3 + (meta:GetHeight() or 14) + 20 + h + 16)
	if scroll.UpdateScrollChildRect then scroll:UpdateScrollChildRect() end
	if i > 1 then prev:Enable() else prev:Disable() end
	if i < n then nextB:Enable() else nextB:Disable() end
end

Refresh = function(onlyIfLast)
	if InnkeeperRumors_DiaryChanged then pcall(InnkeeperRumors_DiaryChanged) end
	if not Book:IsVisible() then return end
	if onlyIfLast and Book.page and DB and Book.page ~= getn(DB.days) then return end
	ShowPage(onlyIfLast and getn(DB.days) or Book.page)
end

prev:SetScript("OnClick", function() ShowPage((Book.page or 1) - 1) scroll:SetVerticalScroll(0) end)
nextB:SetScript("OnClick", function() ShowPage((Book.page or 0) + 1) scroll:SetVerticalScroll(0) end)
todayB:SetScript("OnClick", function() ShowPage(nil) end)
noteB:SetScript("OnClick", function()
	if noteBox:IsShown() then
		noteBox:Hide()
	else
		noteBox:SetText("")
		noteBox:Show()
		noteBox:SetFocus()
	end
end)
noteBox:SetScript("OnEnterPressed", function()
	local text = this:GetText()
	this:ClearFocus()
	this:Hide()
	if text and text ~= "" then
		AdventurersJournal_AddNote(text)
		ShowPage(nil)
	end
end)
noteBox:SetScript("OnEscapePressed", function() this:ClearFocus() this:Hide() end)

Book:SetScript("OnShow", function()
	if DB then
		this:SetScale(DB.scale or 1)
		if DB.pos then
			this:ClearAllPoints()
			this:SetPoint(DB.pos[1], UIParent, DB.pos[2], DB.pos[3], DB.pos[4])
		end
	end
	ShowPage(nil)
	PlaySound("igSpellBookOpen")
end)
Book:SetScript("OnHide", function()
	noteBox:Hide()
	PlaySound("igSpellBookClose")
end)

function AdventurersJournal_Toggle()
	if not Book:IsShown() and InBook("toggle") then return end
	if Book:IsShown() then Book:Hide() else Book:Show() end
end

-- public (Innkeeper Rumors): open the book on the day of a moment
function AdventurersJournal_OpenAt(t)
	if not DB or not t then return end
	local found = AdventurersJournal_DayAt(t)
	if InBook("day", found) then return end
	Book:Show()
	if found then ShowPage(found) end
end

-- ------------------------------------------------------------
-- /journal
-- ------------------------------------------------------------

SLASH_ADVENTURERSJOURNAL1 = "/journal"
SLASH_ADVENTURERSJOURNAL2 = "/aj"
SlashCmdList["ADVENTURERSJOURNAL"] = function(msg)
	if not DB then return end
	msg = msg or ""
	local _, _, cmd, rest = sfind(msg, "^%s*(%S*)%s*(.-)%s*$")
	cmd = slower(cmd or "")
	if cmd == "" then
		AdventurersJournal_Toggle()
	elseif cmd == "note" and rest ~= "" then
		AdventurersJournal_AddNote(rest)
		Print("written down.")
	elseif cmd == "scale" and tonumber(rest) and tonumber(rest) >= 0.6 and tonumber(rest) <= 1.4 then
		DB.scale = tonumber(rest)
		Book:SetScale(DB.scale)
	elseif cmd == "day" and tonumber(rest) then
		if InBook("day", tonumber(rest)) then return end
		Book:Show()
		ShowPage(tonumber(rest))
	elseif cmd == "window" then
		DB.ownWindow = not DB.ownWindow
		Print(DB.ownWindow and "the journal opens in its own book again."
			or "the journal opens as a tab of the Innkeeper Rumors book (when it is installed).")
	elseif cmd == "clear" and rest == "confirm" then
		DB.days = {}
		Print("the journal is empty now.")
		Refresh()
	else
		Print("/journal  - open or close the book")
		Print("/journal note <text>  - write your own line")
		Print("/journal day <number>  - open a day   /journal scale <0.6-1.4>")
		Print("/journal window  - its own book, or a tab of the Innkeeper Rumors book")
		Print("/journal clear confirm  - tear out every page")
	end
end
