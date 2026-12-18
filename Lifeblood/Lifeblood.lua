--[[
    Lifeblood 1.0

    Your body, felt at the edges of the screen (and nowhere else: no bars, no numbers, no text).
    - Wounds: the game's own red glow at the screen's edges (Blizzard made it for 1.12 and never
      switched it on) throbs with your heartbeat when your health is low: under 40% softly, under
      20% hard. Under 50% in a fight (under 30% out of one) you hear the heartbeat, and the lower
      your health the faster it beats.
    - Mana: in a fight, under 30% the game's blue glow pulses slowly, under 15% faster.
    - Breath: under water, once half your breath is gone, the dark closes in from the edges; when
      little is left, air escapes in bubbles, more and more often; out of breath, the dark throbs.
      On the surface it clears again. Deep water's fatigue dims the edges the same way, drab.
    - Afflictions: poison creeps in green from the edges, disease in a sickly ochre, a curse in
      violet shadow, a spell's hold in cold blue; faintly while it lasts, more with every one, with a
      stronger wave when a new one takes hold.
    - Dazed: a white flash, and the edges shimmer while it lasts ("seeing stars").
    - Fear and charm (when the game takes your control): a dark, fast-pulsing edge and a racing heart.
    - Feign Death: the edges darken, as eyes half closed.
    The effects are drawn on the world, under the interface, so they stay when the interface steps
    aside (Looking Glass, Cinematic Travel, Alt+Z). With Inner Voice 1.5 your character also thinks
    about it (once in two minutes per kind).

    The textures and sounds are Lifeblood's own (made for it), except the red and blue glows, which
    are the game's own (Interface\FullScreenTextures).

    /lb or /lifeblood: the commands. Written for World of Warcraft 1.12.1 (Lua 5.0).
--]]

Lifeblood = {}
local LB = Lifeblood
LB.VERSION = "1.0"

local getn, tinsert = table.getn, table.insert
local mmin, mmax, mexp, mcos, mfloor = math.min, math.max, math.exp, math.cos, math.floor
local PI2 = 2 * math.pi

local DIR = "Interface\\AddOns\\Lifeblood\\"
local EDGE, BLIGHT = DIR .. "Textures\\edge", DIR .. "Textures\\blight"
local HEART = DIR .. "Sounds\\heartbeat.wav"
local BUBBLES = { DIR .. "Sounds\\bubbles1.wav", DIR .. "Sounds\\bubbles2.wav", DIR .. "Sounds\\bubbles3.wav" }

local PARTS = { "wounds", "mana", "breath", "afflictions", "daze", "fear", "feign" }
local PART_WORDS = { wounds = "low health: the red glow and the heartbeat", mana = "low mana in a fight",
	breath = "breath under water, and deep water's fatigue", afflictions = "poison, disease, curses, spells",
	daze = "dazed: seeing stars", fear = "fear and charm", feign = "Feign Death" }
local DEFAULTS = { on = true, sound = true, strength = 1, thoughts = true }

local DB
local function Settings()
	if type(LifebloodDB) ~= "table" then LifebloodDB = {} end
	DB = LifebloodDB
	local k, v
	for k, v in pairs(DEFAULTS) do if DB[k] == nil then DB[k] = v end end
	local i
	for i = 1, getn(PARTS) do if DB[PARTS[i]] == nil then DB[PARTS[i]] = true end end
	return DB
end
LB.Settings = Settings

local function Print(msg)
	DEFAULT_CHAT_FRAME:AddMessage("|cffc0504dLifeblood:|r " .. msg)
end

-- a thought (Inner Voice 1.5), when it is there and you want them
local function Think(kind)
	if DB and DB.thoughts and InnerVoice_Body then InnerVoice_Body(kind) end
end

local function Sound(file)
	if DB and DB.sound then PlaySoundFile(file) end
end

-- ------------------------------------------------------------
-- the layers: one texture each over the whole world
-- ------------------------------------------------------------

local root = CreateFrame("Frame", "LifebloodFrame", WorldFrame)
root:SetAllPoints(WorldFrame)
LB.root = root

local layers, order = {}, {}
-- level: where it settles; rate: how fast it gets there; period/depth: a slow throb;
-- flash: a wave on top that dies away (flashFall per second)
local function Layer(key, tex, blend, r, g, b, drawLayer)
	local t = root:CreateTexture("Lifeblood_" .. key, drawLayer or "ARTWORK")
	t:SetTexture(tex)
	t:SetAllPoints(root)
	t:SetBlendMode(blend)
	t:SetVertexColor(r, g, b)
	t:SetAlpha(0)
	t:Hide()
	local L = { key = key, tex = t, level = 0, cur = 0, rate = 3, period = nil, depth = 0, flash = 0, flashFall = 1, born = 0 }
	layers[key] = L
	tinsert(order, L)
	return L
end
-- darkness first, tints over it, glows on top
Layer("breath", EDGE, "BLEND", 0.01, 0.03, 0.08, "BACKGROUND")
Layer("exhaust", EDGE, "BLEND", 0.13, 0.11, 0.04, "BACKGROUND")
Layer("feign", EDGE, "BLEND", 0, 0, 0, "BACKGROUND")
Layer("fear", BLIGHT, "BLEND", 0.06, 0.00, 0.09, "BORDER")
Layer("Poison", BLIGHT, "BLEND", 0.22, 0.62, 0.08, "ARTWORK")
Layer("Disease", BLIGHT, "BLEND", 0.52, 0.40, 0.10, "ARTWORK")
Layer("Curse", BLIGHT, "BLEND", 0.33, 0.04, 0.46, "ARTWORK")
Layer("Magic", EDGE, "BLEND", 0.18, 0.42, 0.95, "ARTWORK")
Layer("mana", "Interface\\FullScreenTextures\\OutOfControl", "ADD", 1, 1, 1, "OVERLAY")
Layer("daze", EDGE, "ADD", 1, 1, 1, "OVERLAY")
Layer("wound", "Interface\\FullScreenTextures\\LowHealth", "ADD", 1, 1, 1, "OVERLAY")
LB.layers = layers

local function Flash(L, amount, seconds)
	L.flash = mmax(L.flash, amount)
	L.flashFall = amount / mmax(0.05, seconds)
end

local function Settle(L, level, period, depth, rate)
	L.level = level or 0
	if period ~= L.period then L.born = GetTime() end
	L.period = period
	L.depth = depth or 0
	L.rate = rate or 3
end

-- one frame of a layer; true while it shows or is still on its way
local function Step(L, dt, now, strength)
	L.cur = L.cur + (L.level - L.cur) * (1 - mexp(-dt * L.rate))
	if L.level == 0 and L.cur < 0.002 then L.cur = 0 end
	local a = L.cur
	if L.period and a > 0 then
		local w = 0.5 + 0.5 * mcos(PI2 * (now - L.born) / L.period)
		a = a * (1 - L.depth + L.depth * w)
	end
	if L.flash > 0 then
		a = a + L.flash
		L.flash = mmax(0, L.flash - dt * L.flashFall)
	end
	a = mmin(1, a * strength)
	if a > 0.004 then
		L.tex:SetAlpha(a)
		L.tex:Show()
	else
		L.tex:Hide()
	end
	return a > 0.004 or L.level > 0 or L.flash > 0
end

-- ------------------------------------------------------------
-- what the body says
-- ------------------------------------------------------------

local state = {
	hp = 1, combat = false, dead = false,
	controlLost = false,
	timers = {},       -- the game's mirror timers: BREATH, EXHAUSTION, FEIGNDEATH
	low = {},          -- the lowest a timer went (for the thought on the surface)
	debuffs = {}, dazed = false,
	nextBeat = nil, nextBubble = nil,
	test = nil,
}
LB.state = state

local function On(part) return DB and DB.on and DB[part] end

-- seconds between two heartbeats: slower with more health (LifeSafer's measure: 0.5 + 2 x health)
local function BeatGap()
	if state.controlLost and On("fear") then return 0.42 end
	return 0.5 + 2.0 * state.hp
end

local function Health()
	local max = UnitHealthMax("player") or 1
	state.hp = (max > 0) and ((UnitHealth("player") or 0) / max) or 1
	state.dead = UnitIsDeadOrGhost("player") and true or false
	local L = layers.wound
	if state.dead or not On("wounds") then Settle(L, 0) return end
	if state.hp <= 0.20 then Settle(L, 0.30, nil, 0, 5)
	elseif state.hp <= 0.40 then Settle(L, 0.14, nil, 0, 3)
	else Settle(L, 0, nil, 0, 2) end
end

local function Mana()
	local L = layers.mana
	if state.dead or not On("mana") or not state.combat or UnitPowerType("player") ~= 0 then Settle(L, 0, nil, 0, 2) return end
	local max = UnitManaMax("player") or 0
	local f = max > 0 and (UnitMana("player") or 0) / max or 1
	if f <= 0.15 then Settle(L, 0.34, 1.0, 0.65, 3)
	elseif f <= 0.30 then Settle(L, 0.18, 1.7, 0.55, 2)
	else Settle(L, 0, nil, 0, 2) end
end

-- the debuffs on you, by kind; a new one, or more of a kind, comes with a wave
local KINDS = { "Poison", "Disease", "Curse", "Magic" }
local THOUGHT = { Poison = "poison", Disease = "disease", Curse = "curse", Magic = "magic" }
local function Afflictions()
	local count = { Poison = 0, Disease = 0, Curse = 0, Magic = 0 }
	local dazed = false
	local i
	for i = 1, 16 do
		local tex, stacks, kind = UnitDebuff("player", i)
		if not tex then break end
		stacks = stacks or 1
		if stacks < 1 then stacks = 1 end
		if kind and count[kind] then count[kind] = count[kind] + stacks end
		-- Dazed (and the stuns drawn with its icon)
		if string.find(string.lower(tex), "spell_frost_stun", 1, true) then dazed = true end
	end
	local k
	for k = 1, getn(KINDS) do
		local kind = KINDS[k]
		local L = layers[kind]
		local n = count[kind]
		if n > 0 and On("afflictions") and not state.dead then
			Settle(L, mmin(0.40, 0.18 + 0.06 * (n - 1)), 2.8, 0.45, 2)
			if n > (state.debuffs[kind] or 0) then
				Flash(L, 0.34, 1.4)
				Think(THOUGHT[kind])
			end
		else
			Settle(L, 0, nil, 0, 1.5)
		end
		state.debuffs[kind] = n
	end
	local L = layers.daze
	if dazed and On("daze") and not state.dead then
		if not state.dazed then
			Flash(L, 0.55, 0.9)
			Think("dazed")
		end
		Settle(L, 0.08, 1.1, 0.7, 4)
	else
		Settle(L, 0, nil, 0, 3)
	end
	state.dazed = dazed
end

local function Control()
	local L = layers.fear
	if state.controlLost and On("fear") and not state.dead then
		Settle(L, 0.50, 0.84, 0.5, 4)
	else
		Settle(L, 0, nil, 0, 2)
	end
end

-- the mirror timers, followed as the game's own bars follow them (value in seconds, scale per second)
local function TimerStart(name, value, max, scale, paused)
	if not name then return end
	local t = state.timers[name] or {}
	t.value = (value or 0) / 1000
	t.max = mmax(0.001, (max or 1) / 1000)
	t.scale = scale or -1
	t.paused = paused and paused > 0
	state.timers[name] = t
	if t.scale < 0 and not state.low[name] then state.low[name] = 1 end
end

local function TimerStop(name)
	state.timers[name] = nil
	local low = state.low[name]
	state.low[name] = nil
	-- back on the surface after a close call
	if name == "BREATH" and low and low < 0.25 and not state.dead then Think("air") end
end

local function Breath(dt)
	local b, e, f = state.timers.BREATH, state.timers.EXHAUSTION, state.timers.FEIGNDEATH
	local t, name
	for name, t in pairs(state.timers) do
		if not t.paused then t.value = mmax(0, mmin(t.max, t.value + t.scale * dt)) end
	end
	-- breath: from half gone, the dark closes in
	local L = layers.breath
	if b and On("breath") and not state.dead then
		local frac = b.value / b.max
		if b.scale < 0 then
			state.low.BREATH = mmin(state.low.BREATH or 1, frac)
			if frac < 0.22 and not b.warned then b.warned = true Think("drowning") end
		end
		if frac <= 0 then
			Settle(L, 0.88, 0.9, 0.3, 3)
		elseif frac < 0.5 then
			local x = (0.5 - frac) / 0.5
			Settle(L, 0.82 * x ^ 1.3, nil, 0, b.scale < 0 and 2 or 1.5)
		else
			Settle(L, 0, nil, 0, 1.6)
		end
		-- bubbles: air escaping, more often as it runs out
		if b.scale < 0 and frac < 0.45 then
			local now = GetTime()
			if not state.nextBubble or now >= state.nextBubble then
				Sound(BUBBLES[math.random(1, getn(BUBBLES))])
				state.nextBubble = now + 0.7 + 3.2 * frac + math.random() * 0.4
			end
		else
			state.nextBubble = nil
		end
	else
		Settle(L, 0, nil, 0, 1.6)
		state.nextBubble = nil
	end
	-- deep water's fatigue: the same, drab
	L = layers.exhaust
	if e and On("breath") and not state.dead then
		local frac = e.value / e.max
		if e.scale < 0 and frac < 0.3 and not e.warned then e.warned = true Think("exhausted") end
		if frac < 0.6 then Settle(L, 0.75 * ((0.6 - frac) / 0.6) ^ 1.2, nil, 0, 1.5) else Settle(L, 0, nil, 0, 1.5) end
	else
		Settle(L, 0, nil, 0, 1.5)
	end
	-- Feign Death: eyes half closed
	L = layers.feign
	if f and On("feign") and not state.dead then Settle(L, 0.55, nil, 0, 2.5) else Settle(L, 0, nil, 0, 2.5) end
end

-- the heartbeat: heard under 50% health in a fight (30% out of one) and with fear; under 40%
-- the red glow throbs with it (seen also when the sound is off)
local function Heart(now)
	local feared = state.controlLost and On("fear")
	local hearing = On("wounds") and (state.hp <= (state.combat and 0.5 or 0.3))
	local seeing = On("wounds") and state.hp <= 0.4
	if state.dead or not (hearing or seeing or feared) then
		state.nextBeat = nil
		return false
	end
	if not state.nextBeat then state.nextBeat = now + 0.15 end
	if now >= state.nextBeat then
		if hearing or feared then Sound(HEART) end
		if seeing then Flash(layers.wound, state.hp <= 0.2 and 0.5 or 0.32, mmin(0.55, BeatGap() * 0.6)) end
		state.nextBeat = now + BeatGap()
	end
	return true
end

-- ------------------------------------------------------------
-- the driver: runs only while something shows
-- ------------------------------------------------------------

local driver = CreateFrame("Frame")
driver:Hide()
local function Wake() driver:Show() end
LB.Wake = Wake

driver:SetScript("OnUpdate", function()
	local dt = arg1 or 0
	local now = GetTime()
	if state.test and now >= state.test.untilT then LB.EndTest() end
	Breath(dt)
	local busy = Heart(now)
	local strength = (DB and DB.strength) or 1
	local i
	for i = 1, getn(order) do
		if Step(order[i], dt, now, strength) then busy = true end
	end
	if next(state.timers) then busy = true end
	if not busy then this:Hide() end
end)

local function Refresh()
	if not DB then return end
	state.combat = UnitAffectingCombat("player") and true or false
	Health()
	Mana()
	Afflictions()
	Control()
	Wake()
end
LB.Refresh = Refresh

-- ------------------------------------------------------------
-- events
-- ------------------------------------------------------------

local ev = CreateFrame("Frame")
local EVENTS = { "VARIABLES_LOADED", "PLAYER_ENTERING_WORLD", "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_MANA",
	"UNIT_MAXMANA", "UNIT_DISPLAYPOWER", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "PLAYER_AURAS_CHANGED",
	"PLAYER_CONTROL_LOST", "PLAYER_CONTROL_GAINED", "PLAYER_DEAD", "PLAYER_ALIVE", "PLAYER_UNGHOST",
	"MIRROR_TIMER_START", "MIRROR_TIMER_STOP" }
local i
for i = 1, getn(EVENTS) do ev:RegisterEvent(EVENTS[i]) end
ev:SetScript("OnEvent", function()
	if event == "VARIABLES_LOADED" then Settings() return end
	if not DB then Settings() end
	if state.test then return end
	if event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" then
		if arg1 ~= "player" then return end
		Health()
	elseif event == "UNIT_MANA" or event == "UNIT_MAXMANA" or event == "UNIT_DISPLAYPOWER" then
		if arg1 ~= "player" then return end
		Mana()
	elseif event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED" then
		state.combat = (event == "PLAYER_REGEN_DISABLED")
		Mana()
	elseif event == "PLAYER_AURAS_CHANGED" then
		Afflictions()
	elseif event == "PLAYER_CONTROL_LOST" then
		if UnitOnTaxi("player") then return end
		state.controlLost = true
		Control()
		if On("fear") then Think("fear") end
	elseif event == "PLAYER_CONTROL_GAINED" then
		state.controlLost = false
		Control()
	elseif event == "MIRROR_TIMER_START" then
		TimerStart(arg1, arg2, arg3, arg4, arg5)
	elseif event == "MIRROR_TIMER_STOP" then
		TimerStop(arg1)
	else
		-- entering the world, death, coming back: everything read again
		if event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_DEAD" then
			state.timers, state.low = {}, {}
			state.controlLost = false
		end
		Refresh()
		return
	end
	Wake()
end)

-- ------------------------------------------------------------
-- seeing them: /lb test <kind>
-- ------------------------------------------------------------

local TESTS = { wounds = true, critical = true, mana = true, breath = true, drowning = true, exhausted = true,
	poison = true, disease = true, curse = true, magic = true, daze = true, fear = true, feign = true }

function LB.EndTest()
	state.test = nil
	state.controlLost = false
	state.timers, state.low = {}, {}
	Refresh()
end

function LB.Test(kind)
	if not TESTS[kind] then return false end
	if state.test then LB.EndTest() end
	local now = GetTime()
	state.test = { kind = kind, untilT = now + 6 }
	local L
	if kind == "wounds" or kind == "critical" then
		state.hp = kind == "critical" and 0.12 or 0.33
		state.combat = true
		Settle(layers.wound, kind == "critical" and 0.30 or 0.14, nil, 0, 4)
		state.nextBeat = now + 0.1
	elseif kind == "mana" then
		Settle(layers.mana, 0.34, 1.0, 0.65, 3)
	elseif kind == "breath" then
		state.timers.BREATH = { value = 18, max = 60, scale = -3, paused = false }
	elseif kind == "drowning" then
		state.timers.BREATH = { value = 6, max = 60, scale = -2, paused = false }
	elseif kind == "exhausted" then
		state.timers.EXHAUSTION = { value = 20, max = 60, scale = -3, paused = false }
	elseif kind == "feign" then
		state.timers.FEIGNDEATH = { value = 360, max = 360, scale = -1, paused = false }
	elseif kind == "daze" then
		Flash(layers.daze, 0.55, 0.9)
		Settle(layers.daze, 0.08, 1.1, 0.7, 4)
	elseif kind == "fear" then
		state.controlLost = true
		Settle(layers.fear, 0.50, 0.84, 0.5, 4)
		state.nextBeat = now + 0.1
	else
		local cap = string.upper(string.sub(kind, 1, 1)) .. string.sub(kind, 2)
		L = layers[cap]
		Settle(L, 0.24, 2.8, 0.45, 2)
		Flash(L, 0.34, 1.4)
	end
	Wake()
	return true
end

-- ------------------------------------------------------------
-- /lb
-- ------------------------------------------------------------

local function Help()
	Print("v" .. LB.VERSION .. ": " .. (DB.on and "on" or "off") .. ", sound " .. (DB.sound and "on" or "off")
		.. ", strength " .. string.format("%.1f", DB.strength) .. ".")
	Print("/lb on | off  -  /lb sound on | off  -  /lb strength <0.5-1.5>  -  /lb thoughts on | off (Inner Voice)")
	local i
	for i = 1, getn(PARTS) do
		local p = PARTS[i]
		Print("/lb " .. p .. " on | off  -  " .. PART_WORDS[p] .. " (" .. (DB[p] and "on" or "off") .. ")")
	end
	Print("/lb test wounds | critical | mana | breath | drowning | exhausted | poison | disease | curse | magic | daze | fear | feign")
end

SLASH_LIFEBLOOD1 = "/lb"
SLASH_LIFEBLOOD2 = "/lifeblood"
SlashCmdList["LIFEBLOOD"] = function(msg)
	Settings()
	local _, _, cmd, rest = string.find(string.lower(msg or ""), "^%s*(%S*)%s*(.-)%s*$")
	local flag
	if rest == "on" then flag = true elseif rest == "off" then flag = false end
	if cmd == "on" or cmd == "off" then
		DB.on = (cmd == "on")
		if not DB.on and state.test then state.test = nil end
		Refresh()
		Print(DB.on and "on." or "off.")
	elseif (cmd == "sound" or cmd == "thoughts") and flag ~= nil then
		DB[cmd] = flag
		Print(cmd .. " " .. rest .. ".")
	elseif cmd == "strength" and tonumber(rest) then
		DB.strength = mmax(0.5, mmin(1.5, tonumber(rest)))
		Print(string.format("strength %.1f.", DB.strength))
	elseif PART_WORDS[cmd] and flag ~= nil then
		DB[cmd] = flag
		Refresh()
		Print(PART_WORDS[cmd] .. ": " .. rest .. ".")
	elseif cmd == "test" then
		if not DB.on then Print("it is off: /lb on first.") return end
		if not LB.Test(rest) then Help() return end
		Print("showing " .. rest .. " for a few seconds.")
	else
		Help()
	end
end
