--[[
    WIIIUI class bar (epico-dw-792)

    The game's stance bar (ShapeshiftBarFrame) only holds stances, forms and stealth: a warrior,
    a druid or a rogue fill it themselves. A hunter's aspects, a paladin's auras, a shaman's
    Ghost Wolf and a priest's Shadowform are ordinary spells in 1.12, so for those classes
    WIIIUI's "Shapeshift/Aura" bar stayed empty. This fills it with them:
    - the same place (above the minimap by default) and the same "Shapeshift/Aura Pos." button
      in the WIIIUI settings to move it (position 5 hides it), the same look;
    - click: cast it (the highest rank you know); drag: put it on an action bar;
    - the one that is on is lit, and cooldowns show;
    - the game's "Shapeshift button 1-10" key bindings use it too;
    - over the minimap or the portrait (positions 1 and 2) it sits a little higher than the
      game's stance bar, in front of the frame's leaves: /classbar up <number> moves it.
    When the game has stances of its own for the character, this bar stays out of the way.
    Spell names are the English client's, as in the rest of WIIIUI.

    Written for World of Warcraft 1.12.1 (Lua 5.0).
--]]

local SPELLS = {
	HUNTER = { "Aspect of the Monkey", "Aspect of the Hawk", "Aspect of the Cheetah", "Aspect of the Pack",
		"Aspect of the Beast", "Aspect of the Wild" },
	PALADIN = { "Devotion Aura", "Retribution Aura", "Concentration Aura", "Sanctity Aura",
		"Shadow Resistance Aura", "Frost Resistance Aura", "Fire Resistance Aura" },
	SHAMAN = { "Ghost Wolf" },
	PRIEST = { "Shadowform" },
}
local MAX = 10
local BOOK = "spell"
local UP = 16         -- positions 1 and 2: this much higher than the game's stance bar (/classbar up)

local list            -- this class's spells, or nil
local buttons = {}    -- WIIIUI_ClassButton1, 2 ... (made when needed)
local shown = 0       -- how many are in use

local function Native()
	return (GetNumShapeshiftForms() or 0) > 0
end

-- WIIIUI's "Shapeshift/Aura Pos." 5: the bar is hidden
local function HiddenByOption()
	return wc3UI_Options and wc3UI_Options.shapeshiftAuraPos == 5
end

local function Active()
	return list and shown > 0 and not Native()
end

-- ------------------------------------------------------------
-- the buttons (the game's own stance button, so they look the same)
-- ------------------------------------------------------------

local function OnClick()
	this:SetChecked(this.on)   -- the template would flip it; the aura decides
	if this.spell then CastSpell(this.spell, BOOK) end
end

local function OnEnter()
	if GetCVar("UberTooltips") == "1" then
		GameTooltip_SetDefaultAnchor(GameTooltip, this)
	else
		GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
	end
	if this.spell then GameTooltip:SetSpell(this.spell, BOOK) end
end

local function OnDragStart()
	if this.spell then PickupSpell(this.spell, BOOK) end
end

local function Button(i)
	local b = buttons[i]
	if b then return b end
	b = CreateFrame("CheckButton", "WIIIUI_ClassButton" .. i, ShapeshiftBarFrame, "ShapeshiftButtonTemplate")
	b:SetID(i)
	b:ClearAllPoints()
	if i > 1 then b:SetPoint("LEFT", buttons[i - 1], "RIGHT", 1, 0) end
	local normal = getglobal(b:GetName() .. "NormalTexture")
	if normal then
		normal:SetWidth(51)
		normal:SetHeight(51)
	end
	b:RegisterForDrag("LeftButton")
	b:SetScript("OnClick", OnClick)
	b:SetScript("OnEnter", OnEnter)
	b:SetScript("OnDragStart", OnDragStart)
	b:Hide()
	buttons[i] = b
	return b
end

-- where WIIIUI puts the game's stance buttons (AlignShapeshiftButtons), a little higher over the
-- minimap and the portrait, and in front of the frame's leaves (the stance bar itself is at the back)
local function Up()
	local pos = wc3UI_Options and wc3UI_Options.shapeshiftAuraPos
	if pos ~= 1 and pos ~= 2 then return 0 end
	local up = wc3UI_Options.classBarUp
	if type(up) ~= "number" then up = UP end
	return up
end

local function Place()
	local first = buttons[1]
	if not first then return end
	first:ClearAllPoints()
	first:SetPoint("BOTTOMLEFT", ShapeshiftBarFrame, "BOTTOMLEFT", 10, 3 + Up())
	local over = WIIIUI_leftpart
	local level = over and over.GetFrameLevel and over:GetFrameLevel()
	for i = 1, table.getn(buttons) do
		local b = buttons[i]
		local cd = getglobal(b:GetName() .. "Cooldown")
		if level then
			b:SetFrameStrata("LOW")
			b:SetFrameLevel(level + 3)
			if cd then
				cd:SetFrameStrata("LOW")
				cd:SetFrameLevel(level + 4)
			end
		end
	end
end

-- ------------------------------------------------------------
-- what to show
-- ------------------------------------------------------------

-- the spellbook index of the highest rank of every spell (ranks come in order)
local function Known()
	local found = {}
	local i = 1
	while true do
		local name = GetSpellName(i, BOOK)
		if not name then break end
		found[name] = i
		i = i + 1
	end
	return found
end

-- the names of the buffs on you (a hidden tooltip reads them)
local scan
local function BuffNames()
	if not scan then
		scan = CreateFrame("GameTooltip", "WIIIUI_ClassBarScan", nil, "GameTooltipTemplate")
	end
	local on = {}
	for i = 0, 31 do
		local id = GetPlayerBuff(i, "HELPFUL")
		if not id or id < 0 then break end
		scan:SetOwner(WorldFrame, "ANCHOR_NONE")
		scan:SetPlayerBuff(id)
		local line = getglobal("WIIIUI_ClassBarScanTextLeft1")
		local text = line and line:GetText()
		if text then on[text] = true end
	end
	scan:Hide()
	return on
end

local function UpdateOn()
	if shown == 0 then return end
	local on = BuffNames()
	for i = 1, shown do
		local b = buttons[i]
		b.on = on[b.spellName] and 1 or nil
		b:SetChecked(b.on)
	end
end

local function UpdateCooldowns()
	for i = 1, shown do
		local b = buttons[i]
		local cd = getglobal(b:GetName() .. "Cooldown")
		if cd and b.spell then
			local start, duration, enable = GetSpellCooldown(b.spell, BOOK)
			CooldownFrame_SetTimer(cd, start, duration, enable)
		end
	end
end

-- WIIIUI's positions 3 and 4 centre the bar on its width
function WIIIUI_ClassBarWidth()
	if not Active() then return 0 end
	local first, last = buttons[1], buttons[shown]
	local l, r = first:GetLeft(), last:GetRight()
	if not l or not r then return 0 end
	return r - l
end

-- a conversation, a flight or Alt+Z hides the interface (WIIIUI_SceneUp): the bar is not shown in
-- the middle of it; WIIIUI places and shows it once the scene is over
local function ShowBar()
	if not Active() or HiddenByOption() then return end
	if type(WIIIUI_SceneUp) == "function" and WIIIUI_SceneUp() then
		if type(WIIIUI_Later) == "function" then WIIIUI_Later("AlignShapeshiftButtons") end
		return
	end
	ShapeshiftBarFrame:Show()
end

local function Build()
	for i = 1, table.getn(buttons) do
		buttons[i]:Hide()
		buttons[i].spell, buttons[i].spellName, buttons[i].on = nil, nil, nil
	end
	shown = 0
	if not list or Native() then return end
	local known = Known()
	for n = 1, table.getn(list) do
		local name = list[n]
		local index = known[name]
		if index and shown < MAX then
			shown = shown + 1
			local b = Button(shown)
			b.spell, b.spellName = index, name
			getglobal(b:GetName() .. "Icon"):SetTexture(GetSpellTexture(index, BOOK))
			b:Show()
		end
	end
	Place()
	UpdateOn()
	UpdateCooldowns()
	ShowBar()
	-- positions 3 and 4 are worked out from the bar's width: place it again now it has one
	if shown > 0 and wc3UI_Options and WIIIUI_leftpart and type(AlignShapeshiftButtons) == "function"
		and (wc3UI_Options.shapeshiftAuraPos == 3 or wc3UI_Options.shapeshiftAuraPos == 4) then
		AlignShapeshiftButtons()
	end
end

-- ------------------------------------------------------------
-- the game's stance bar code
-- ------------------------------------------------------------

local hooked
local function Hook()
	if hooked then return end
	hooked = true
	-- it hides the bar when the game has no stances for you
	local update = ShapeshiftBar_Update
	if type(update) == "function" then
		ShapeshiftBar_Update = function(a1)
			update(a1)
			ShowBar()
		end
	end
	-- WIIIUI places the bar again (its settings button, spells changed): place ours with it
	local align = AlignShapeshiftButtons
	if type(align) == "function" then
		AlignShapeshiftButtons = function(a1)
			align(a1)
			Place()
		end
	end
	-- the "Shapeshift button N" key bindings
	local change = ShapeshiftBar_ChangeForm
	if type(change) == "function" then
		ShapeshiftBar_ChangeForm = function(id)
			if Active() and buttons[id] and buttons[id]:IsShown() and buttons[id].spell then
				CastSpell(buttons[id].spell, BOOK)
				return
			end
			return change(id)
		end
	end
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("SPELLS_CHANGED")
events:RegisterEvent("LEARNED_SPELL_IN_TAB")
events:RegisterEvent("UPDATE_SHAPESHIFT_FORMS")
events:RegisterEvent("PLAYER_AURAS_CHANGED")
events:RegisterEvent("SPELL_UPDATE_COOLDOWN")
events:SetScript("OnEvent", function()
	if event == "PLAYER_ENTERING_WORLD" then
		local _, class = UnitClass("player")
		list = class and SPELLS[class]
		if not list then
			events:UnregisterAllEvents()
			return
		end
		Hook()
		Build()
	elseif not list then
		return
	elseif event == "PLAYER_AURAS_CHANGED" then
		UpdateOn()
	elseif event == "SPELL_UPDATE_COOLDOWN" then
		UpdateCooldowns()
	else
		Build()
	end
end)

-- /classbar up <number>: how much higher than the game's stance bar (positions 1 and 2)
SLASH_WIIIUICLASSBAR1 = "/classbar"
SlashCmdList["WIIIUICLASSBAR"] = function(msg)
	local _, _, cmd, rest = string.find(string.lower(msg or ""), "^%s*(%S*)%s*(.-)%s*$")
	local n = tonumber(rest)
	if cmd == "up" and n and wc3UI_Options then
		wc3UI_Options.classBarUp = math.max(-20, math.min(80, n))
		Place()
		DEFAULT_CHAT_FRAME:AddMessage("|cffd8c08aClass bar:|r " .. wc3UI_Options.classBarUp .. " higher than the stance bar.")
	elseif cmd == "up" and rest == "reset" and wc3UI_Options then
		wc3UI_Options.classBarUp = nil
		Place()
		DEFAULT_CHAT_FRAME:AddMessage("|cffd8c08aClass bar:|r back to " .. UP .. ".")
	else
		DEFAULT_CHAT_FRAME:AddMessage("|cffd8c08aClass bar:|r /classbar up <-20 to 80> (now " .. Up()
			.. ") moves it up or down over the minimap and the portrait; /classbar up reset. "
			.. "Its place: WIIIUI settings, Shapeshift/Aura Pos.")
	end
end
