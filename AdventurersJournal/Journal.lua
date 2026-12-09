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

local SESSION_GAP = 20 * 60      -- a break longer than this starts a new day
local PROFESSIONS = {
	["Alchemy"] = true, ["Blacksmithing"] = true, ["Enchanting"] = true, ["Engineering"] = true,
	["Herbalism"] = true, ["Leatherworking"] = true, ["Mining"] = true, ["Skinning"] = true,
	["Tailoring"] = true, ["Cooking"] = true, ["First Aid"] = true, ["Fishing"] = true,
	["Lockpicking"] = true, ["Riding"] = true,
}
local SKILL_STEPS = { [75] = true, [150] = true, [225] = true, [300] = true }
local GOLD_STEPS = { 1, 10, 50, 100, 250, 500, 1000, 5000 }
local PARCHMENT = { 0.18, 0.12, 0.06 }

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
	local day = CurrentDay() or StartDay()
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
	elseif k == "accept" then return Fill(FromList(a.npc and T.accept or T.acceptNoNpc, v), f)
	elseif k == "complete" then return Fill(FromList(a.npc and T.complete or T.completeNoNpc, v), f)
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
	end
	return ""
end

local MONTHS = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" }
local function DayTitle(i, day)
	local m = tonumber(date("%m", day.d)) or 1
	return sformat("Day %d  -  %d %s %s", i, tonumber(date("%d", day.d)) or 1, MONTHS[m] or "", date("%Y", day.d))
end

local function RenderDay(day)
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
	tinsert(out, "|cff5a3c1e" .. lv .. "|r")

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
		if not newPara and ((e.z and lastZone and e.z ~= lastZone) or getn(para) >= 4 or e.k == "death") then
			tinsert(out, tconcat(para, " "))
			para = {}
		end
		local s = Sentence(e)
		if s ~= "" then tinsert(para, s) end
		lastZone, lastP = e.z or lastZone, e.p or lastP
	end
	if getn(para) > 0 then tinsert(out, tconcat(para, " ")) end
	return tconcat(out, "\n\n")
end
AdventurersJournal_RenderDay = RenderDay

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
	Add("accept", { title = title, npc = npc }, npc and "accept" or "acceptNoNpc", getn(list))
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

local function HookAll()
	if AJ.hooked then return end
	AJ.hooked = true
	if type(AcceptQuest) == "function" then
		local orig = AcceptQuest
		AcceptQuest = function(a1, a2, a3)
			local title, npc = GetTitleText(), UnitName("npc")
			AJ.pendingAccept = { title = title, npc = npc, t = GetTime() }
			RecordAccept(title, npc)
			return orig(a1, a2, a3)
		end
	end
	if type(GetQuestReward) == "function" then
		local orig = GetQuestReward
		GetQuestReward = function(a1, a2, a3)
			local title, npc = GetTitleText(), UnitName("npc")
			if title and title ~= "" and not RecentlyRecorded("complete", title) then
				MarkRecorded("complete", title)
				local list = npc and T.complete or T.completeNoNpc
				Add("complete", { title = title, npc = npc }, npc and "complete" or "completeNoNpc", getn(list))
			end
			return orig(a1, a2, a3)
		end
	end
	if type(AbandonQuest) == "function" then
		local orig = AbandonQuest
		AbandonQuest = function(a1, a2, a3)
			local sel = GetQuestLogSelection and GetQuestLogSelection()
			local title = sel and sel > 0 and GetQuestLogTitle(sel)
			if title then Add("abandon", { title = title }, "abandon", getn(T.abandon)) end
			return orig(a1, a2, a3)
		end
	end
	if type(TakeTaxiNode) == "function" then
		local orig = TakeTaxiNode
		TakeTaxiNode = function(a1, a2, a3)
			local to = a1 and TaxiNodeName(a1)
			local _, from = KnownTaxiNodes()
			if to and from and to ~= from then
				Add("flight", { from = from, to = to }, "flight", getn(T.flight))
			end
			return orig(a1, a2, a3)
		end
	end
end

-- ------------------------------------------------------------
-- events
-- ------------------------------------------------------------

local EVENTS = {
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

local function InitDB()
	if type(AdventurersJournalDB) ~= "table" then AdventurersJournalDB = {} end
	DB = AdventurersJournalDB
	if not DB.v then
		-- a new journal; whether the character is brand new is decided at
		-- PLAYER_ENTERING_WORLD, because the level can read 0 this early
		DB.v = 2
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
end

AJ:SetScript("OnEvent", function()
	if event == "VARIABLES_LOADED" then
		InitDB()
		HookAll()
		return
	end
	if not DB then return end

	if event == "PLAYER_ENTERING_WORLD" then
		if not AJ.session then
			AJ.session = true
			if DB.fresh == nil then DB.fresh = UnitLevel("player") <= 2 end
			local day = CurrentDay()
			if not day or not DB.last or time() - DB.last > SESSION_GAP then
				if day and getn(day.e) == 0 then ReuseDay(day) else StartDay() end
			else
				AJ.dayZones, AJ.dayDungeons = {}, {}
				AJ.lastZone = (day.e[getn(day.e)] and day.e[getn(day.e)].z) or day.z
			end
			if not DB.seen.moneyInit then
				DB.seen.moneyInit = true
				CheckMoney(true)
			end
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

local Book = CreateFrame("Frame", "AdventurersJournalFrame", UIParent)
Book:Hide()
Book:SetWidth(384)
Book:SetHeight(512)
Book:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 40, -104)
Book:SetFrameStrata("DIALOG")
Book:EnableMouse(true)
Book:SetMovable(true)
Book:RegisterForDrag("LeftButton")
Book:SetHitRectInsets(0, 30, 0, 70)
Book:SetScript("OnDragStart", function() this:StartMoving() end)
Book:SetScript("OnDragStop", function()
	this:StopMovingOrSizing()
	local p, _, rp, x, y = this:GetPoint(1)
	if DB then DB.pos = { p, rp, x, y } end
end)
tinsert(UISpecialFrames, "AdventurersJournalFrame")

local function Tex(file, w, h, x, y, layer)
	local t = Book:CreateTexture(nil, layer or "BORDER")
	t:SetTexture(file)
	t:SetWidth(w)
	t:SetHeight(h)
	t:SetPoint("TOPLEFT", Book, "TOPLEFT", x, y)
	return t
end
Tex("Interface\\Spellbook\\Spellbook-Icon", 58, 58, 10, -8, "BACKGROUND")
Tex("Interface\\ItemTextFrame\\UI-ItemText-TopLeft", 256, 256, 0, 0)
Tex("Interface\\Spellbook\\UI-SpellbookPanel-TopRight", 128, 256, 256, 0)
Tex("Interface\\ItemTextFrame\\UI-ItemText-BotLeft", 256, 256, 0, -256)
Tex("Interface\\Spellbook\\UI-SpellbookPanel-BotRight", 128, 256, 256, -256)

local title = Book:CreateFontString(nil, "OVERLAY", "GameFontNormal")
title:SetPoint("CENTER", Book, "CENTER", 6, 230)
title:SetText("Adventurer's Journal")

local pageTitle = Book:CreateFontString(nil, "OVERLAY", "GameFontNormal")
pageTitle:SetPoint("TOP", Book, "TOP", 10, -50)
pageTitle:SetWidth(200)

local close = CreateFrame("Button", "AdventurersJournalCloseButton", Book, "UIPanelCloseButton")
close:SetPoint("CENTER", Book, "TOPRIGHT", -45, -26)

local scroll = CreateFrame("ScrollFrame", "AdventurersJournalScroll", Book, "UIPanelScrollFrameTemplate")
scroll:SetWidth(280)
scroll:SetHeight(330)
scroll:SetPoint("TOPRIGHT", Book, "TOPRIGHT", -66, -76)
local child = CreateFrame("Frame", "AdventurersJournalScrollChild", scroll)
child:SetWidth(280)
child:SetHeight(10)
scroll:SetScrollChild(child)
local body = child:CreateFontString(nil, "OVERLAY")
if ItemTextFontNormal then body:SetFontObject(ItemTextFontNormal) else body:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 14) end
body:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -8)
body:SetWidth(270)
body:SetJustifyH("LEFT")
body:SetTextColor(PARCHMENT[1], PARCHMENT[2], PARCHMENT[3])

local function PageButton(name, up, down, disabled, point, x)
	local b = CreateFrame("Button", name, Book)
	b:SetWidth(32)
	b:SetHeight(32)
	b:SetPoint("CENTER", Book, point, x, -56)
	b:SetNormalTexture(up)
	b:SetPushedTexture(down)
	b:SetDisabledTexture(disabled)
	b:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight")
	return b
end
local prev = PageButton("AdventurersJournalPrevPage", "Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up",
	"Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Down", "Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Disabled", "TOPLEFT", 90)
local nextB = PageButton("AdventurersJournalNextPage", "Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up",
	"Interface\\Buttons\\UI-SpellbookIcon-NextPage-Down", "Interface\\Buttons\\UI-SpellbookIcon-NextPage-Disabled", "TOPRIGHT", -55)

local function SmallButton(name, text, point, x)
	local b = CreateFrame("Button", name, Book, "UIPanelButtonTemplate")
	b:SetWidth(90)
	b:SetHeight(22)
	b:SetPoint("BOTTOM" .. point, Book, "BOTTOM" .. point, x, 81)
	b:SetText(text)
	return b
end
local todayB = SmallButton("AdventurersJournalTodayButton", "Today", "LEFT", 24)
local noteB = SmallButton("AdventurersJournalNoteButton", "Add note", "RIGHT", -40)

local noteBox = CreateFrame("EditBox", "AdventurersJournalNoteBox", Book, "InputBoxTemplate")
noteBox:SetWidth(170)
noteBox:SetHeight(20)
noteBox:SetPoint("BOTTOM", Book, "BOTTOM", -10, 83)
noteBox:SetAutoFocus(false)
noteBox:SetMaxLetters(200)
noteBox:Hide()

Book.page = nil   -- index into DB.days, nil = last

local function ShowPage(i)
	if not DB then return end
	local n = getn(DB.days)
	if n == 0 then
		pageTitle:SetText("")
		body:SetText("The pages are still empty. The story starts the next time you set out.")
		prev:Disable() nextB:Disable()
		return
	end
	if not i or i > n then i = n end
	if i < 1 then i = 1 end
	Book.page = i
	pageTitle:SetText(DayTitle(i, DB.days[i]))
	body:SetText(RenderDay(DB.days[i]))
	-- FontString height follows the wrapped text; estimate if the client gives nothing useful
	local h = body:GetHeight() or 0
	if h < 20 then
		local text = body:GetText() or ""
		local _, breaks = sgsub(text, "\n", "")
		h = (floor(string.len(text) / 42) + breaks + 2) * 16
	end
	child:SetHeight(h + 16)
	if scroll.UpdateScrollChildRect then scroll:UpdateScrollChildRect() end
	if i > 1 then prev:Enable() else prev:Disable() end
	if i < n then nextB:Enable() else nextB:Disable() end
end

Refresh = function(onlyIfLast)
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
	if Book:IsShown() then Book:Hide() else Book:Show() end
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
		Book:Show()
		ShowPage(tonumber(rest))
	elseif cmd == "clear" and rest == "confirm" then
		DB.days = {}
		Print("the journal is empty now.")
		Refresh()
	else
		Print("/journal  - open or close the book")
		Print("/journal note <text>  - write your own line")
		Print("/journal day <number>  - open a day   /journal scale <0.6-1.4>")
		Print("/journal clear confirm  - tear out every page")
	end
end
