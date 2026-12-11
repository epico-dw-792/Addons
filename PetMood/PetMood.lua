--[[ Pet Mood 1.0 (made for epico-dw-792; replaces Fizzwidget Feed-O-Matic)

  It never feeds the pet. The happiness icon on the pet frame is the game's own
  (green happy, yellow content, red unhappy; hover it for the game's tooltip).
  Pet Mood only makes that icon pulse softly when the pet should eat:
    - the pet is a hunter's pet, alive, and not happy (or only when unhappy: /petmood red)
    - you are out of combat (a pet can't be fed in combat)
    - the pet is not already eating (Feed Pet Effect)
  You feed the pet yourself.

  /petmood          what it is doing now
  /petmood on|off   pulse on / off
  /petmood yellow   pulse when the pet is not happy (yellow or red), the default
  /petmood red      pulse only when the pet is unhappy (red)
  /petmood test     pulse for a few seconds, to see it
]]

PetMood_Config = nil -- saved; filled at VARIABLES_LOADED

local DEFAULTS = { on = true, below = 3 } -- pulse while happiness < below (3: yellow or red, 2: red)
local EATING = "Feed Pet Effect"
local PERIOD = 1.2  -- seconds for one pulse
local LOW = 0.35    -- the icon's faintest alpha in a pulse
local TEST_T = 6
local PI = 3.14159265

local cfg
local inCombat = false
local eating = false
local pulsing = false
local testUntil = 0
local t = 0

local f = CreateFrame("Frame", "PetMoodFrame")
f:Hide() -- OnUpdate runs only while shown, that is while pulsing

local function Say(msg)
	DEFAULT_CHAT_FRAME:AddMessage("|cffd8c08aPet mood:|r " .. msg)
end

-- the pet's happiness (1 red, 2 yellow, 3 green), or nil: no hunter pet, or it is dead
local function Happiness()
	if not UnitExists("pet") or UnitIsDead("pet") then return nil end
	local hasUI, isHunterPet = HasPetUI()
	if not isHunterPet then return nil end
	return GetPetHappiness()
end

local tip = CreateFrame("GameTooltip", "PetMoodTip", nil, "GameTooltipTemplate")

local function IsEating()
	if not UnitExists("pet") then return false end
	for i = 1, 16 do
		if not UnitBuff("pet", i) then return false end
		tip:SetOwner(WorldFrame, "ANCHOR_NONE")
		tip:ClearLines()
		tip:SetUnitBuff("pet", i)
		local line = getglobal("PetMoodTipTextLeft1")
		if line and line:GetText() == EATING then return true end
	end
	return false
end

local function Stop()
	if pulsing then
		pulsing = false
		f:Hide()
		if PetFrameHappiness then PetFrameHappiness:SetAlpha(1) end
	end
end

local function Start()
	if not pulsing then
		pulsing = true
		t = 0
		f:Show()
	end
end

local function Update()
	if GetTime() < testUntil then Start() return end
	local h = Happiness()
	if cfg and cfg.on and h and h < (cfg.below or 3) and not inCombat and not eating then
		Start()
	else
		Stop()
	end
end

f:SetScript("OnUpdate", function()
	local icon = PetFrameHappiness
	if not icon then return end
	if testUntil > 0 and GetTime() >= testUntil then
		testUntil = 0
		Stop()
		Update()
		return
	end
	if testUntil == 0 and UnitIsDead("pet") then Stop() return end
	t = t + (arg1 or 0)
	local phase = (t - math.floor(t / PERIOD) * PERIOD) / PERIOD
	icon:SetAlpha(LOW + (1 - LOW) * (0.5 + 0.5 * math.cos(phase * 2 * PI)))
end)

f:RegisterEvent("VARIABLES_LOADED")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("PLAYER_REGEN_DISABLED")
f:RegisterEvent("PLAYER_REGEN_ENABLED")
f:RegisterEvent("UNIT_PET")
f:RegisterEvent("UNIT_HAPPINESS")
f:RegisterEvent("UNIT_AURA")
f:RegisterEvent("PET_UI_UPDATE")

f:SetScript("OnEvent", function()
	if event == "VARIABLES_LOADED" then
		if type(PetMood_Config) ~= "table" then PetMood_Config = {} end
		cfg = PetMood_Config
		for k, v in pairs(DEFAULTS) do
			if cfg[k] == nil then cfg[k] = v end
		end
	elseif event == "PLAYER_ENTERING_WORLD" then
		inCombat = UnitAffectingCombat("player") and true or false
		eating = IsEating()
	elseif event == "PLAYER_REGEN_DISABLED" then
		inCombat = true
	elseif event == "PLAYER_REGEN_ENABLED" then
		inCombat = false
	elseif event == "UNIT_PET" then
		if arg1 ~= "player" then return end
		eating = IsEating()
	elseif event == "UNIT_AURA" then
		if arg1 ~= "pet" then return end
		eating = IsEating()
	end
	Update()
end)

SLASH_PETMOOD1 = "/petmood"
SlashCmdList["PETMOOD"] = function(msg)
	if not cfg then return end
	msg = string.lower(msg or "")
	if msg == "on" then
		cfg.on = true
	elseif msg == "off" then
		cfg.on = false
	elseif msg == "yellow" then
		cfg.below = 3
	elseif msg == "red" then
		cfg.below = 2
	elseif msg == "test" then
		testUntil = GetTime() + TEST_T
		Update()
		Say("the icon pulses for " .. TEST_T .. " seconds (it is on the pet frame; Sade Ekran may be hiding it).")
		return
	elseif msg ~= "" then
		Say("/petmood on | off | yellow | red | test")
		return
	end
	Update()
	local h = Happiness()
	local state = "no pet"
	if h == 3 then state = "happy" elseif h == 2 then state = "content" elseif h == 1 then state = "unhappy" end
	Say("pulse " .. (cfg.on and "on" or "off") .. ", when the pet is "
		.. (cfg.below == 2 and "unhappy (red)" or "not happy (yellow or red)")
		.. ". Your pet: " .. state .. (eating and ", eating" or "") .. (pulsing and ", pulsing now" or "") .. ".")
end
