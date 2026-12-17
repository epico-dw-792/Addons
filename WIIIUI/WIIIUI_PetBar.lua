--[[
    WIIIUI pet frame and pet bar (epico-dw-792)

    WIIIUI puts the pet frame above the portrait and the pet's ten action buttons under it
    (AlignPetFrames). After it has done so, this:
    - makes the pet frame bigger, its bottom left corner where WIIIUI put it (/petbar frame);
    - makes the pet's buttons smaller and closer together, a little to the right of the frame's
      leaves and a little higher (/petbar size, /petbar right, /petbar up);
    - lifts the pet frame (and the auras beside it) a little above its buttons, which stay where
      they were, so the auras are not pressed against them (/petbar gap);
    - shows the pet's buffs and debuffs beside the pet frame, with their tooltips. The game shows
      only four of the pet's buffs there, and no debuffs. On buffs whose length the game's data
      gives (Feed Pet Effect 20 sec, Mend Pet, Dash, Furious Howl ...), the seconds left: the game
      does not tell an addon how long a pet's buff has left, so it is counted from when the buff
      came. One that was already there (after a /reload) shows no time until it comes again.
    Everything is a child of the pet frame, so it comes and goes with it (and with Sade Ekran).

    Written for World of Warcraft 1.12.1 (Lua 5.0).
--]]

local DEFAULTS = { frame = 130, size = 75, right = 20, up = 10, gap = 10 }
local LIMITS = { frame = { 80, 200 }, size = { 50, 120 }, right = { -40, 150 }, up = { -40, 80 }, gap = { 0, 40 } }
local KEYS = { frame = "petFrameSize", size = "petBarSize", right = "petBarRight", up = "petBarUp",
	gap = "petBarGap" }
local GAP = 4            -- between two pet buttons (screen units)
local MAX_AURAS = 8      -- buffs, and debuffs, shown
local ICON = 16          -- aura icon size, in the pet frame's units (it is scaled with the frame)

-- how long a buff lasts, from the game's data (Vanilla Plus' patch-3.MPQ, Spell.dbc)
local LASTS = {
	["Feed Pet Effect"] = 20, ["Mend Pet"] = 10, ["Bestial Wrath"] = 30,
	["Frenzy"] = 15, ["Frenzy Effect"] = 15, ["Dash"] = 15, ["Dive"] = 15,
	["Furious Howl"] = 10, ["Pack Tactics"] = 10, ["Battle Squawk"] = 120, ["Eyes of the Beast"] = 180,
}

local function Get(k)
	local v = wc3UI_Options and wc3UI_Options[KEYS[k]]
	if v == nil then return DEFAULTS[k] end
	return v
end

local function Say(msg)
	DEFAULT_CHAT_FRAME:AddMessage("|cffd8c08aPet bar:|r " .. msg)
end

-- ------------------------------------------------------------
-- the pet frame and the pet's buttons
-- ------------------------------------------------------------

local hidden = CreateFrame("Frame", "WIIIUI_PetHidden")   -- holds what is not shown
hidden:Hide()

local auraFrame   -- made with the pet frame's auras below
local anchor      -- where WIIIUI last put the pet frame: { point, relativeTo, relativePoint, x, y }

local function Place()
	if not PetFrame or not anchor then return end
	-- the pet frame: bigger, its bottom left corner where WIIIUI anchored it (WIIIUI's offsets
	-- are meant for scale 1, and a frame's offsets are counted in its own scale). Always from
	-- WIIIUI's own offsets, so placing it again never divides them twice.
	-- 18 Dec 2026: the frame goes up by "gap" and the buttons down by as much, so the buttons stay
	-- where they were (clear of the portrait's leaves) and the auras get room above them.
	local scale = Get("frame") / 100
	local gap = Get("gap")
	PetFrame:SetScale(scale)
	PetFrame:ClearAllPoints()
	PetFrame:SetPoint(anchor[1], anchor[2], anchor[3], (anchor[4] or 0) / scale, ((anchor[5] or 0) + gap) / scale)

	-- the buttons: offsets in the button's own scale, so divided by it
	local s = Get("size") / 100
	local step = 30 * s + GAP
	local x0, y0 = 45 + Get("right"), -25 + Get("up") - gap
	local i
	for i = 1, 10 do
		local b = getglobal("PetActionButton" .. i)
		if b then
			b:SetScale(s)
			b:ClearAllPoints()
			b:SetPoint("BOTTOMLEFT", PetFrame, "BOTTOMLEFT", (x0 + step * (i - 1)) / s, y0 / s)
		end
	end

	-- the game's four buff icons give way to the buffs and debuffs below
	for i = 1, 4 do
		local d = getglobal("PetFrameDebuff" .. i)
		if d then d:SetParent(hidden) end
	end
	if auraFrame then
		auraFrame:ClearAllPoints()
		-- WIIIUI's own spacing: room for the happiness icon when it is there
		local extra = (PetFrameHappiness and PetFrameHappiness:IsVisible()) and 20 or -7
		auraFrame:SetPoint("BOTTOMLEFT", PetFrame, "BOTTOMRIGHT", extra, 8)
	end
end

-- ------------------------------------------------------------
-- the pet's buffs and debuffs
-- ------------------------------------------------------------

local tip = CreateFrame("GameTooltip", "WIIIUI_PetAuraTip", nil, "GameTooltipTemplate")
tip:SetOwner(WorldFrame, "ANCHOR_NONE")

local function BuffName(i)
	tip:SetOwner(WorldFrame, "ANCHOR_NONE")
	tip:ClearLines()
	tip:SetUnitBuff("pet", i)
	local line = getglobal("WIIIUI_PetAuraTipTextLeft1")
	return line and line:GetText()
end

local came = {}       -- buff name -> GetTime() it came; false: it was there before we looked
local looked = false  -- the pet's buffs have been looked at once (since the pet came)
local buffIcons, debuffIcons = {}, {}

local function Icon(kind, i)
	local name = "WIIIUI_Pet" .. kind .. i
	local b = CreateFrame("Button", name, auraFrame)
	b:SetWidth(ICON)
	b:SetHeight(ICON)
	b.icon = b:CreateTexture(nil, "ARTWORK")
	b.icon:SetAllPoints(b)
	b.count = b:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
	b.count:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 2, 0)
	b.time = b:CreateFontString(nil, "OVERLAY")
	b.time:SetFont("Fonts\\FRIZQT__.TTF", 8, "OUTLINE")
	b.time:SetPoint("TOP", b, "BOTTOM", 0, 1)
	if kind == "Debuff" then
		b.border = b:CreateTexture(nil, "OVERLAY")
		-- the game's small debuff border (PartyBuffButtonTemplate)
		b.border:SetTexture("Interface\\Buttons\\UI-Debuff-Overlays")
		b.border:SetTexCoord(0.296875, 0.5703125, 0, 0.515625)
		b.border:SetWidth(ICON + 2)
		b.border:SetHeight(ICON + 2)
		b.border:SetPoint("CENTER", b, "CENTER", 0, 0)
	end
	b.kind = kind
	b:SetScript("OnEnter", function()
		GameTooltip:SetOwner(this, "ANCHOR_BOTTOMRIGHT")
		if this.kind == "Debuff" then
			GameTooltip:SetUnitDebuff("pet", this.index)
		else
			GameTooltip:SetUnitBuff("pet", this.index)
		end
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	return b
end

local function TimeText(b)
	local start = b.buff and came[b.buff]
	local lasts = b.buff and LASTS[b.buff]
	if not start or not lasts then return "" end
	local left = lasts - (GetTime() - start)
	if left <= 0 then return "" end
	if left >= 60 then return math.ceil(left / 60) .. "m" end
	return tostring(math.ceil(left))
end

local function UpdateAuras()
	if not auraFrame then return end
	local now = GetTime()
	local here = {}
	local i
	-- buffs: the top row
	for i = 1, MAX_AURAS do
		local texture, count = UnitBuff("pet", i)
		local b = buffIcons[i]
		if texture then
			if not b then
				b = Icon("Buff", i)
				buffIcons[i] = b
				b:SetPoint("BOTTOMLEFT", auraFrame, "BOTTOMLEFT", (i - 1) * (ICON + 3), ICON + 8)
			end
			local name = BuffName(i)
			b.index, b.buff = i, name
			b.icon:SetTexture(texture)
			b.count:SetText((count and count > 1) and count or "")
			if name then
				here[name] = true
				if came[name] == nil then
					came[name] = looked and now or false
				end
			end
			b.time:SetText(TimeText(b))
			b:Show()
		elseif b then
			b.buff = nil
			b:Hide()
		end
	end
	for name in pairs(came) do
		if not here[name] then came[name] = nil end
	end
	looked = true
	-- debuffs: the bottom row, bordered in their kind's color (magic, curse ...)
	for i = 1, MAX_AURAS do
		local texture, count, kind = UnitDebuff("pet", i)
		local b = debuffIcons[i]
		if texture then
			if not b then
				b = Icon("Debuff", i)
				debuffIcons[i] = b
				b:SetPoint("BOTTOMLEFT", auraFrame, "BOTTOMLEFT", (i - 1) * (ICON + 3), 0)
			end
			b.index = i
			b.icon:SetTexture(texture)
			b.count:SetText((count and count > 1) and count or "")
			local color = DebuffTypeColor and (DebuffTypeColor[kind or "none"] or DebuffTypeColor["none"])
			if color then b.border:SetVertexColor(color.r, color.g, color.b) end
			b:Show()
		elseif b then
			b:Hide()
		end
	end
end

-- a buff that comes again while it is on ("Pet gains Feed Pet Effect." when you feed it again)
-- starts its time again; the icon alone does not change then
local GAINS, GAINS_N
local function Pattern(s)
	if not s then return nil end
	s = string.gsub(s, "([%.%(%)%+%-%*%?%[%]%^%$])", "%%%1")
	s = string.gsub(s, "%%s", "(.+)")
	s = string.gsub(s, "%%d", "%%d+")
	return "^" .. s .. "$"
end

local function Gained(msg)
	if not msg or not UnitExists("pet") then return end
	GAINS = GAINS or Pattern(AURAADDEDOTHERHELPFUL or "%s gains %s.")
	GAINS_N = GAINS_N or Pattern(AURAAPPLICATIONADDEDOTHERHELPFUL or "%s gains %s (%d).")
	local _, _, who, what = string.find(msg, GAINS_N)
	if not who then _, _, who, what = string.find(msg, GAINS) end
	if who and what and who == UnitName("pet") and LASTS[what] then
		came[what] = GetTime()
	end
end

local function MakeAuras()
	if auraFrame or not PetFrame then return end
	auraFrame = CreateFrame("Frame", "WIIIUI_PetAuras", PetFrame)
	auraFrame:SetWidth(MAX_AURAS * (ICON + 3))
	auraFrame:SetHeight(2 * ICON + 8)
	local elapsed = 0
	auraFrame:SetScript("OnUpdate", function()
		elapsed = elapsed + arg1
		if elapsed < 0.2 then return end
		elapsed = 0
		local i
		for i = 1, MAX_AURAS do
			local b = buffIcons[i]
			if b and b:IsShown() then b.time:SetText(TimeText(b)) end
		end
	end)
end

local events = CreateFrame("Frame", "WIIIUI_PetBarEvents")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("UNIT_PET")
events:RegisterEvent("UNIT_AURA")
events:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_BUFFS")
events:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_BUFFS")
events:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_BUFFS")
events:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS")
events:SetScript("OnEvent", function()
	if event == "UNIT_AURA" then
		if arg1 == "pet" then UpdateAuras() end
	elseif event == "UNIT_PET" then
		if arg1 == "player" then
			came, looked = {}, false   -- another pet (or none): its buffs are new to us
			UpdateAuras()
		end
	elseif event == "PLAYER_ENTERING_WORLD" then
		MakeAuras()
		came, looked = {}, false
		UpdateAuras()
	else
		Gained(arg1)
	end
end)

-- after WIIIUI has placed the pet frame and its buttons
if type(AlignPetFrames) == "function" then
	local wiiiui = AlignPetFrames
	AlignPetFrames = function(a1, a2, a3)
		local r = wiiiui(a1, a2, a3)
		if PetHasActionBar and PetHasActionBar() and PetFrame then
			-- WIIIUI has just anchored the pet frame: keep its offsets
			local point, rel, relPoint, x, y = PetFrame:GetPoint(1)
			if point then anchor = { point, rel, relPoint, x, y } end
			MakeAuras()
			Place()
		end
		return r
	end
end

-- ------------------------------------------------------------
-- /petbar
-- ------------------------------------------------------------

SLASH_WIIIUIPETBAR1 = "/petbar"
SlashCmdList["WIIIUIPETBAR"] = function(msg)
	local _, _, what, number = string.find(string.lower(msg or ""), "^(%a+)%s*(%-?%d*)")
	if what == "reset" then
		local k
		for k in pairs(KEYS) do
			if wc3UI_Options then wc3UI_Options[KEYS[k]] = nil end
		end
		Say("back to its first look.")
	elseif what and KEYS[what] and tonumber(number) then
		local lo, hi = LIMITS[what][1], LIMITS[what][2]
		wc3UI_Options = wc3UI_Options or {}
		wc3UI_Options[KEYS[what]] = math.max(lo, math.min(hi, tonumber(number)))
		Say(what .. " " .. wc3UI_Options[KEYS[what]] .. ".")
	else
		Say("frame " .. Get("frame") .. "% (the pet frame's size), size " .. Get("size")
			.. "% (the buttons'), right " .. Get("right") .. ", up " .. Get("up")
			.. ", gap " .. Get("gap") .. " (between the frame and its buttons).")
		Say("/petbar frame <80-200>, size <50-120>, right <-40 to 150>, up <-40 to 80>, gap <0-40>, reset")
		return
	end
	if PetHasActionBar and PetHasActionBar() and type(AlignPetFrames) == "function" then
		AlignPetFrames()
	end
end
