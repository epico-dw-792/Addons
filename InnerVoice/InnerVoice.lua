-- Inner Voice 1.5 (WoW 1.12.1)
-- Your character's thoughts, written to your own chat frame. Nobody else sees them.
-- Lines live in Lines.lua. Slash: /iv  or  /innervoice

local L = InnerVoice_Lines
local G = L.general
local getn, tinsert, tremove = table.getn, table.insert, table.remove
local sfind, sgsub = string.find, string.gsub

local NAP_MIN = 120           -- back after less than this: a /reload, say nothing
local WAKE_GAP = 20 * 60      -- back after more than this: a real night (the journal starts a new day too)
local SPACING = 2.5           -- seconds between two thoughts

local DEFAULTS = {
	enabled = true, prefix = true, screen = false,
	level = true, trainer = true, lowhp = true, armor = true, skull = true,
	flight = true, sky = true, death = true,
	companion = true,
	meal = true,   -- 1.4
	body = true,   -- 1.5: poison, breath, fear... (handed over by Lifeblood)
}
-- slash name -> setting, and a few words for the help text
local TOGGLES = {
	{ "level", "level-up thoughts" },
	{ "trainer", "trainer and mount reminders" },
	{ "lowhp", "low health in a fight" },
	{ "armor", "worn or broken gear" },
	{ "skull", "skull-level enemies" },
	{ "flight", "after a flight" },
	{ "sky", "dawn and dusk" },
	{ "death", "death and coming back" },
	{ "companion", "your pet and your ammunition" },
	{ "meal", "sitting down to eat or drink" },
	{ "body", "poison, disease, curses, breath, fear (with Lifeblood)" },
}

local IV = CreateFrame("Frame", "InnerVoiceFrame")
local DB
local race, classTok
local queue = {}
local cooldown = {}
local skullSeen = {}

local function Print(msg)
	DEFAULT_CHAT_FRAME:AddMessage("|cff9d8ec4Inner Voice:|r " .. msg)
end

local function InitDB()
	if DB then return end
	if type(InnerVoiceDB) ~= "table" then InnerVoiceDB = {} end
	DB = InnerVoiceDB
	local k, v
	for k, v in pairs(DEFAULTS) do
		if DB[k] == nil then DB[k] = v end
	end
	DB.bags = DB.bags or {}
	DB.said = DB.said or {}
end

-- who am I? (asked again on entering the world, when the game surely knows)
local function WhoAmI()
	local _, tok = UnitRace("player")
	race = L.races[tok or ""]
	_, classTok = UnitClass("player")
end

-- ------------------------------------------------------------
-- picking lines
-- ------------------------------------------------------------

local function Append(out, list, noCity)
	if not list then return end
	local i
	for i = 1, getn(list) do
		if not (noCity and sfind(list[i], "{city}", 1, true)) then tinsert(out, list[i]) end
	end
end

-- your race's lines + the general lines (some races use only their own)
local function Pool(cat)
	local out = {}
	if race then Append(out, race[cat]) end
	if not (race and race.only and race.only[cat]) then Append(out, G[cat]) end
	return out
end

-- class lines + general trainer lines; before level 10 your trainer is not in the big city
local function TrainerPool(lv)
	local out = {}
	local noCity = (lv or UnitLevel("player")) < 10 or not race
	Append(out, L.classes[classTok or ""], noCity)
	Append(out, G.trainer, noCity)
	return out
end

-- shuffle bag: every line once before any line comes again (kept between sessions)
local function Pick(key, list)
	local n = getn(list)
	if n == 0 then return nil end
	if n == 1 then return list[1] end
	local bag = DB.bags[key]
	if not bag or bag.n ~= n or bag.pos > n then
		local last = bag and bag.last
		local order, i = {}, nil
		for i = 1, n do order[i] = i end
		for i = n, 2, -1 do
			local j = math.random(1, i)
			order[i], order[j] = order[j], order[i]
		end
		if last and order[1] == last then order[1], order[n] = order[n], order[1] end
		bag = { n = n, pos = 1, o = order }
		DB.bags[key] = bag
	end
	local idx = bag.o[bag.pos]
	bag.pos = bag.pos + 1
	bag.last = idx
	return list[idx]
end

local function Safe(s)
	return (sgsub(s or "", "%%", "%%%%"))
end

local function Fill(text)
	text = sgsub(text, "{name}", Safe(UnitName("player")))
	text = sgsub(text, "{city}", Safe(race and race.city or "the city"))
	text = sgsub(text, "{zone}", Safe(GetRealZoneText()))
	text = sgsub(text, "{level}", tostring(UnitLevel("player")))
	text = sgsub(text, "{pet}", Safe(UnitName("pet") or "my companion"))
	return text
end

-- optional subtitle under the middle of the screen (our own frame: HideErrorFrame hides UIErrorsFrame)
local Screen
local function OnScreen(text)
	if not Screen then
		Screen = CreateFrame("Frame", "InnerVoiceScreen", UIParent)
		Screen:SetWidth(760)
		Screen:SetHeight(60)
		Screen:SetPoint("CENTER", UIParent, "CENTER", 0, -200)
		Screen:SetFrameStrata("HIGH")
		Screen.text = Screen:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
		Screen.text:SetAllPoints(Screen)
		Screen.text:SetJustifyH("CENTER")
		Screen.text:SetTextColor(0.91, 0.88, 1.0)
		Screen.text:SetShadowOffset(1, -1)
		Screen:SetScript("OnUpdate", function()
			local t = GetTime() - (this.start or 0)
			if t < 0.6 then this:SetAlpha(t / 0.6)
			elseif t < 6 then this:SetAlpha(1)
			elseif t < 7.5 then this:SetAlpha(1 - (t - 6) / 1.5)
			else this:Hide() end
		end)
	end
	Screen.text:SetText(text)
	Screen.start = GetTime()
	Screen:SetAlpha(0)
	Screen:Show()
end

local function Out(text)
	local msg = "|cffe9e1ff" .. text .. "|r"
	if DB.prefix then msg = "|cffb9a7e6" .. (UnitName("player") or "You") .. " thinks:|r " .. msg end
	DEFAULT_CHAT_FRAME:AddMessage(msg)
	if DB.screen then OnScreen(text) end
	DB.lastLine = text
end

-- queue one thought; ambient ones wait until the fight is over (or are dropped after a minute)
local function Think(cat, delay, ambient, list)
	if not DB or not DB.enabled then return nil end
	local line = Pick(cat, list or Pool(cat))
	if not line then return nil end
	line = Fill(line)
	local at = GetTime() + (delay or 1)
	tinsert(queue, { at = at, text = line, amb = ambient, exp = at + 60 })
	return line
end

local function Ready(key, secs)
	local now = GetTime()
	if cooldown[key] and now - cooldown[key] < secs then return false end
	cooldown[key] = now
	return true
end

local function InCombat()
	return UnitAffectingCombat("player") or UnitAffectingCombat("pet")
end

-- ambient thoughts wait while you fight (dropped after a minute) or fly (CinematicTravel hides the chat)
-- 1.3: and while you talk (ImmersiveDialogUI hides the chat too; a thought written then was not seen)
local function Talking()
	return (DGossipFrame and DGossipFrame:IsVisible()) or (DQuestFrame and DQuestFrame:IsVisible()) or false
end
local function RunQueue(now)
	if getn(queue) == 0 or (IV.lastOut and now - IV.lastOut < SPACING) then return end
	local flying = UnitOnTaxi("player")
	local fighting = InCombat() or Talking()
	local i = 1
	while i <= getn(queue) do
		local q = queue[i]
		local wait = q.amb and (fighting or flying)
		if wait and not flying and now > q.exp then
			tremove(queue, i)
		elseif not wait and now >= q.at then
			tremove(queue, i)
			Out(q.text)
			IV.lastOut = now
			return
		else
			i = i + 1
		end
	end
end

-- ------------------------------------------------------------
-- waking up
-- ------------------------------------------------------------

local function InHomeCity()
	if not race or not race.zones then return false end
	local z = GetRealZoneText()
	local i
	for i = 1, getn(race.zones) do
		if race.zones[i] == z then return true end
	end
	return false
end

local function CheckCity(delay)
	if DB.trainer and DB.due and InHomeCity() and Ready("trainerCity", 600) then
		Think("trainerCity", delay or 3, true)
	end
end

local function WorstGear()
	local worst, i = 0, nil
	for i = 1, 11 do
		local s = GetInventoryAlertStatus(i) or 0
		if (s == 3 or s == 4) and s > worst then worst = s end
	end
	return worst
end

-- seconds since we were last seen in the world (nil: never)
local function TimeAway()
	local last = DB.logout
	if DB.seenAt and (not last or DB.seenAt > last) then last = DB.seenAt end
	return last and (time() - last) or nil
end

local function WakeCategory()
	local gap = IV.away
	if not DB.started then
		DB.started = true
		if UnitLevel("player") == 1 and (UnitXP("player") or 0) == 0 then return "firstLogin", true end
	end
	if gap and gap < NAP_MIN then return nil end
	local full = not gap or gap >= WAKE_GAP
	if UnitIsDeadOrGhost("player") then return "wakeGhost", full end
	if not full then return "nap", false end
	if IsInInstance() then return "wakeDungeon", true end
	if IsResting() or (DB.at and DB.at.rest) then return "wakeRested", true end
	return "wakeRough", true
end

local function DoWake()
	local cat, full = WakeCategory()
	if cat then
		local line = Think(cat, 1)
		if line and full then
			DB.wake = line
			local setWake = getglobal("AdventurersJournal_SetWakeLine")
			if setWake then setWake(line) end
		end
	end
	CheckCity(8)
	IV.gear = WorstGear()
	if DB.armor and IV.gear >= 3 then Think(IV.gear == 4 and "armorRed" or "armorYellow", 12, true) end
end

local function Remember()
	if not DB then return end
	DB.seenAt = time()
	DB.at = { rest = IsResting() and true or nil }
end

-- ------------------------------------------------------------
-- events
-- ------------------------------------------------------------

local function Mount(lv)
	if DB.said["mount" .. lv] then return end
	DB.said["mount" .. lv] = true
	local byClass = L["classMount" .. lv] and L["classMount" .. lv][classTok or ""]
	Think("mount" .. lv, 10, true, byClass or Pool("mount" .. lv))
end

local function OnLevel(lv)
	if lv == 10 or lv == 60 then
		if DB.level then Think("level" .. lv, 3, true) end
	elseif math.mod(lv, 2) == 1 then
		if DB.level then Think("level", 3, true) end
	end
	if math.mod(lv, 2) == 0 and DB.trainer then
		DB.due = lv
		Think("trainer", 6, true, TrainerPool(lv))
	end
	if (lv == 40 or lv == 60) and DB.trainer then Mount(lv) end
end

local function OnHealth()
	if not DB.lowhp or not UnitAffectingCombat("player") or UnitIsDeadOrGhost("player") then return end
	local hp, max = UnitHealth("player"), UnitHealthMax("player")
	if not max or max <= 0 or hp <= 0 or hp / max > 0.25 then return end
	if Ready("lowhp", 90) then Think("lowHealth", 0.2) end
end

local function OnGear()
	local w = WorstGear()
	local was = IV.gear or 0
	IV.gear = w
	if not DB.armor or w <= was then return end
	if w == 4 then
		if Ready("armorRed", 300) then Think("armorRed", 1, true) end
	elseif Ready("armorYellow", 900) then
		Think("armorYellow", 1, true)
	end
end

local function OnTarget()
	if not DB.skull or not UnitExists("target") or UnitIsPlayer("target") then return end
	if not UnitCanAttack("player", "target") or UnitLevel("target") ~= -1 or UnitIsDead("target") then return end
	if IsInInstance() then return end
	local name = UnitName("target") or "?"
	if skullSeen[name] and GetTime() - skullSeen[name] < 1800 then return end
	if Ready("skull", 300) then
		skullSeen[name] = GetTime()
		Think("skull", 0.5)
	end
end

-- ------------------------------------------------------------
-- the companion (a hunter's pet) and the ammunition
-- ------------------------------------------------------------

local function HunterPet()
	if not UnitExists("pet") then return nil end
	if HasPetUI then
		local _, isHunterPet = HasPetUI()
		if not isHunterPet then return nil end
	end
	local name = UnitName("pet")
	if not name or name == "" or name == UNKNOWNOBJECT or name == "Unknown" then return nil end
	return name
end

-- a pet seen for the first time (the one you have when Inner Voice first looks is known already)
local function OnPet(first)
	if not DB.companion then return end
	DB.pets = DB.pets or {}
	local name = HunterPet()
	if first and not DB.petsSeen then
		-- the game may name the pet a moment after login: one coming in the next 20 s is not new
		DB.petsSeen = true
		IV.firstLookUntil = GetTime() + 20
		if name then DB.pets[name] = true end
		return
	end
	DB.petsSeen = true
	if name and not DB.pets[name] then
		DB.pets[name] = true
		if IV.firstLookUntil and GetTime() < IV.firstLookUntil then
			IV.firstLookUntil = nil
		else
			Think("petNew", 3, true)
		end
	end
	IV.petHappy = name and GetPetHappiness and GetPetHappiness() or nil
	IV.petDead = name and UnitIsDead("pet") and true or false
end

local function OnPetHealth()
	if not DB.companion then return end
	local name = HunterPet()
	if not name then return end
	if UnitIsDead("pet") then
		if not IV.petDead then
			IV.petDead = true
			if Ready("petDead", 60) then Think("petDead", 0.5) end
		end
		return
	end
	local hp, max = UnitHealth("pet"), UnitHealthMax("pet")
	if IV.petDead and hp and hp > 0 then
		IV.petDead = false
		if Ready("petRevived", 60) then Think("petRevived", 1.5, true) end
		return
	end
	if InCombat() and max and max > 0 and hp and hp > 0 and hp / max < 0.3 and Ready("petHurt", 120) then
		Think("petHurt", 0.2)
	end
end

local function OnHappiness()
	if not DB.companion or not GetPetHappiness or not HunterPet() then return end
	local h = GetPetHappiness()
	local was = IV.petHappy
	IV.petHappy = h
	if h == 1 and was and was > 1 and Ready("petHungry", 600) then Think("petHungry", 2, true) end
end

-- the ammunition slot: low (under 100) and empty, said once each until it is filled again
local function CheckAmmo()
	if not DB.companion or classTok ~= "HUNTER" or not GetInventoryItemCount then return end
	local n = GetInventoryItemCount("player", 0) or 0
	local was = IV.ammo
	IV.ammo = n
	if not was then return end
	if n == 0 and was > 0 and GetInventoryItemTexture and GetInventoryItemTexture("player", 0) == nil and was < 100 then
		if Ready("ammoOut", 600) then Think("ammoOut", 1, true) end
	elseif n > 0 and n < 100 and was >= 100 then
		if Ready("ammoLow", 900) then Think("ammoLow", 1, true) end
	end
end

-- the hour of the sky you see. comfyatmos.dll (ComfyAtmosphere) can show the computer's clock or a fixed
-- hour instead of the server's; it writes "<hour> <state>" into the CVar comfyTimeShown (state 1: a fixed
-- hour, 4: the computer's clock). Without the DLL (the CVar does not exist and GetCVar raises an error),
-- or on the server's time, the server's hour. Only read, never set.
local skyCVar   -- nil: not asked yet; false: no comfyTimeShown (asked once only)
local function ReadSky() return GetCVar("comfyTimeShown") end
local function SkyHour()
	if skyCVar ~= false then
		local ok, raw = pcall(ReadSky)
		if ok and type(raw) == "string" then
			skyCVar = true
			-- the DLL writes it in place only while it is 16 characters long; another length is an old value
			local _, _, hour, state = sfind(raw, "^%s*([%d%.]+)%s+(%d)")
			hour, state = tonumber(hour), tonumber(state)
			if hour and string.len(raw) == 16 and (state == 1 or state == 4) then return math.mod(math.floor(hour), 24) end
		elseif not skyCVar then
			skyCVar = false
		end
	end
	return (GetGameTime())
end

-- ------------------------------------------------------------
-- 1.4: a meal. The game's "Food" and "Drink" buffs (its own spell names) are on you while you sit and
-- eat or drink; their names are read from a hidden tooltip. One thought as you sit down, at most every
-- fifteen minutes; none on a /reload in the middle of a meal.
-- ------------------------------------------------------------

local scan
local function MealNow()
	if not GetPlayerBuff then return nil end
	if not scan then scan = CreateFrame("GameTooltip", "InnerVoiceScanTip", nil, "GameTooltipTemplate") end
	local line = getglobal("InnerVoiceScanTipTextLeft1")
	local found, i
	for i = 0, 31 do
		local b = GetPlayerBuff(i, "HELPFUL")
		if b and b >= 0 then
			scan:SetOwner(WorldFrame, "ANCHOR_NONE")
			scan:ClearLines()
			scan:SetPlayerBuff(b)
			local name = line and line:GetText()
			if name == "Food" then return "meal" end   -- eating (drinking too, maybe): a meal
			if name == "Drink" then found = "drink" end
		end
	end
	return found
end

local function OnAuras()
	local now = MealNow()
	local was = IV.meal
	IV.meal = now
	if not DB.meal or not now or was then return end
	if Ready("meal", 900) then Think(now, 2, true) end
end

local function Slow(now)
	-- landing after a flight
	local onTaxi = UnitOnTaxi("player") and true or false
	if IV.taxi and not onTaxi and DB.flight and Ready("landing", 120) then Think("landing", 2, true) end
	IV.taxi = onTaxi
	-- coming back to life
	if IV.aliveAt and now >= IV.aliveAt then
		IV.aliveAt = nil
		if IV.dead and not UnitIsDeadOrGhost("player") then
			IV.dead = false
			if DB.death then Think("alive", 1.5) end
		end
	end
	-- dawn and dusk (server time, or the hour ComfyAtmosphere's sky shows)
	local h = SkyHour()
	if IV.hour and h ~= IV.hour and (h == 6 or h == 20) and DB.sky and not IsInInstance() and Ready("sky", 1800) then
		Think(h == 6 and "dawn" or "dusk", 1, true)
	end
	IV.hour = h
	-- the arrows, every few seconds
	if not IV.ammoAt or now >= IV.ammoAt then
		IV.ammoAt = now + 3
		CheckAmmo()
	end
	-- remember where we are, in case the game closes without a logout
	if not IV.wakeAt and (not IV.savedAt or now - IV.savedAt >= 60) then
		IV.savedAt = now
		Remember()
	end
end

IV:SetScript("OnUpdate", function()
	if not DB then return end
	local now = GetTime()
	if IV.wakeAt and now >= IV.wakeAt then
		IV.wakeAt = nil
		DoWake()
	end
	RunQueue(now)
	if IV.slowAt and now < IV.slowAt then return end
	IV.slowAt = now + 0.5
	if IV.ready then Slow(now) end
end)

local EVENTS = { "ADDON_LOADED", "VARIABLES_LOADED", "PLAYER_ENTERING_WORLD", "PLAYER_LOGOUT",
	"PLAYER_LEVEL_UP", "TRAINER_SHOW", "ZONE_CHANGED_NEW_AREA", "UNIT_HEALTH", "UPDATE_INVENTORY_ALERTS",
	"PLAYER_TARGET_CHANGED", "PLAYER_DEAD", "PLAYER_ALIVE", "PLAYER_UNGHOST", "UNIT_PET", "UNIT_HAPPINESS",
	"PLAYER_AURAS_CHANGED" }
local ei
for ei = 1, getn(EVENTS) do IV:RegisterEvent(EVENTS[ei]) end

IV:SetScript("OnEvent", function()
	if event == "ADDON_LOADED" then
		if arg1 == "InnerVoice" then InitDB() end
		return
	elseif event == "VARIABLES_LOADED" then
		InitDB()
		return
	end
	if not DB then InitDB() end

	if event == "PLAYER_ENTERING_WORLD" then
		WhoAmI()
		IV.dead = UnitIsDeadOrGhost("player") and true or false
		IV.taxi = UnitOnTaxi("player") and true or false
		IV.hour = SkyHour()
		if not IV.session then
			IV.session = true
			IV.away = TimeAway()
			IV.wakeAt = GetTime() + 4
		end
		IV.ready = true
		OnPet(true)
		IV.meal = MealNow()   -- 1.4: a meal going on through a /reload is not a new one
	elseif event == "PLAYER_LOGOUT" then
		Remember()
		DB.logout = time()
	elseif event == "PLAYER_LEVEL_UP" then
		OnLevel(tonumber(arg1) or (UnitLevel("player") + 1))
	elseif event == "TRAINER_SHOW" then
		if not IsTradeskillTrainer() then DB.due = nil end
	elseif event == "ZONE_CHANGED_NEW_AREA" then
		CheckCity(3)
	elseif event == "UNIT_HEALTH" then
		if arg1 == "player" then OnHealth()
		elseif arg1 == "pet" then OnPetHealth() end
	elseif event == "UNIT_PET" then
		if arg1 == "player" and IV.ready then OnPet(false) end
	elseif event == "UNIT_HAPPINESS" then
		OnHappiness()
	elseif event == "UPDATE_INVENTORY_ALERTS" then
		if IV.ready and not IV.wakeAt then OnGear() end
	elseif event == "PLAYER_TARGET_CHANGED" then
		OnTarget()
	elseif event == "PLAYER_DEAD" then
		if not IV.dead then
			IV.dead = true
			if DB.death then Think("death", 0.5) end
		end
	elseif event == "PLAYER_ALIVE" or event == "PLAYER_UNGHOST" then
		IV.aliveAt = GetTime() + 1
	elseif event == "PLAYER_AURAS_CHANGED" then
		if IV.ready then OnAuras() end
	end
end)

-- ------------------------------------------------------------
-- slash command
-- ------------------------------------------------------------

local TEST_CATS = { "wakeRested", "wakeRough", "nap", "wakeGhost", "wakeDungeon", "firstLogin", "level", "trainer",
	"trainerCity", "lowHealth", "death", "alive", "armorYellow", "armorRed", "skull", "landing", "dawn", "dusk",
	"mount40", "mount60", "level10", "level60",
	"petNew", "petHurt", "petDead", "petRevived", "petHungry", "ammoLow", "ammoOut", "meal", "drink",
	"bodyPoison", "bodyDisease", "bodyCurse", "bodyMagic", "bodyDrowning", "bodyAir", "bodyFear", "bodyDazed",
	"bodyExhausted" }

local function OnOff(v) return v and "|cff40ff40on|r" or "|cffff4040off|r" end

local function Help()
	Print("|cffffffff/iv on|off|r - all thoughts " .. OnOff(DB.enabled))
	Print("|cffffffff/iv name|r - show \"" .. (UnitName("player") or "You") .. " thinks:\" " .. OnOff(DB.prefix))
	Print("|cffffffff/iv screen|r - also show thoughts in the middle of the screen " .. OnOff(DB.screen))
	local i
	for i = 1, getn(TOGGLES) do
		Print("|cffffffff/iv " .. TOGGLES[i][1] .. "|r - " .. TOGGLES[i][2] .. " " .. OnOff(DB[TOGGLES[i][1]]))
	end
	Print("|cffffffff/iv again|r - today's waking thought again;  |cffffffff/iv test [kind]|r - a sample thought")
end

local function Slash(msg)
	InitDB()
	if not classTok then WhoAmI() end
	msg = string.lower(msg or "")
	local _, _, cmd, rest = sfind(msg, "^%s*(%S*)%s*(.-)%s*$")
	cmd = cmd or ""
	if cmd == "" or cmd == "help" then
		Help()
	elseif cmd == "on" or cmd == "off" then
		DB.enabled = (cmd == "on")
		if not DB.enabled then
			local i
			for i = getn(queue), 1, -1 do tremove(queue, i) end
		end
		Print("thoughts " .. OnOff(DB.enabled))
	elseif cmd == "name" or cmd == "screen" or DEFAULTS[cmd] ~= nil and cmd ~= "enabled" then
		local key = (cmd == "name") and "prefix" or cmd
		if rest == "on" then DB[key] = true
		elseif rest == "off" then DB[key] = false
		else DB[key] = not DB[key] end
		Print(cmd .. " " .. OnOff(DB[key]))
	elseif cmd == "again" then
		if DB.wake then Out(DB.wake) else Print("no waking thought yet today.") end
	elseif cmd == "test" then
		local cat = rest
		if cat == "" then cat = TEST_CATS[math.random(1, getn(TEST_CATS))] end
		local i, found
		for i = 1, getn(TEST_CATS) do
			if string.lower(TEST_CATS[i]) == cat then found = TEST_CATS[i] end
		end
		if not found then
			Print("kinds: " .. table.concat(TEST_CATS, ", "))
			return
		end
		local was = DB.enabled
		DB.enabled = true
		local list
		if found == "trainer" then list = TrainerPool() end
		Think(found, 0, false, list)
		DB.enabled = was
	elseif cmd == "reset" then
		DB.bags = {}
		Print("line order reshuffled.")
	else
		Help()
	end
end

-- 1.5: a thought about your body, handed over by another addon of this install (Lifeblood): kind is
-- poison, disease, curse, magic, drowning, air, fear, dazed or exhausted. Each kind at most once in
-- two minutes; the fight does not hold them back (they are about the fight).
local BODY = { poison = "bodyPoison", disease = "bodyDisease", curse = "bodyCurse", magic = "bodyMagic",
	drowning = "bodyDrowning", air = "bodyAir", fear = "bodyFear", dazed = "bodyDazed", exhausted = "bodyExhausted" }
function InnerVoice_Body(kind)
	InitDB()
	local cat = BODY[kind or ""]
	if not cat or not DB.enabled or not DB.body or UnitIsDeadOrGhost("player") then return nil end
	if not Ready(cat, 120) then return nil end
	return Think(cat, 0.4)
end

SLASH_INNERVOICE1 = "/iv"
SLASH_INNERVOICE2 = "/innervoice"
SlashCmdList["INNERVOICE"] = Slash
