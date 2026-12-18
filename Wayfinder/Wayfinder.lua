--[[
    Wayfinder 1.0

    Your tracking skills, gathered behind the minimap's own tracking icon, so they need no bar and
    no room on the screen:
    - the round icon beside the minimap (where the game shows what you track) is Wayfinder's: the
      same place, size and gold ring, and it is there also when you track nothing (then faded);
    - click it and your tracking skills unfold around it in a fan, towards the middle of the
      screen; click one to track it (the fan folds away). Esc, a click on the icon again or moving
      the mouse away folds it too;
    - the mouse wheel over the icon goes to the next (or the previous) tracking at once;
    - right-click stops tracking (as the game's icon does);
    - hover it: what you track (the game's own tooltip), and what the buttons do.
    The skills are found by themselves in your spellbook and kept up to date as you learn them: a
    hunter's eight tracks, Find Herbs (Herbalism), Find Minerals (Mining), Find Treasure (dwarves),
    Sense Undead (paladins), Sense Demons (warlocks), and any other spell called "Track ...".

    The game's own tracking icon is silenced (Wayfinder takes its place); /wf game gives it back.
    Key bindings: "Wayfinder" (open the fan, next tracking).

    Written for World of Warcraft 1.12.1 (Lua 5.0).
--]]

Wayfinder = {}
local WF = Wayfinder
WF.VERSION = "1.0"

local getn, tinsert = table.getn, table.insert
local mfloor, mmax, mmin, mcos, msin, mrad = math.floor, math.max, math.min, math.cos, math.sin, math.rad
local BOOK = "spell"

-- the order they come in: gathering first, then a hunter's tracks, then the others
local ORDER = { "Find Herbs", "Find Minerals", "Find Treasure", "Track Beasts", "Track Humanoids",
	"Track Undead", "Track Hidden", "Track Elementals", "Track Demons", "Track Giants", "Track Dragonkin",
	"Sense Undead", "Sense Demons" }
local KNOWN = {}
local k
for k = 1, getn(ORDER) do KNOWN[ORDER[k]] = k end

local function Print(msg)
	DEFAULT_CHAT_FRAME:AddMessage("|cffd8c08aWayfinder:|r " .. msg)
end

local function DB()
	if type(WayfinderDB) ~= "table" then WayfinderDB = {} end
	return WayfinderDB
end

-- ------------------------------------------------------------
-- your tracking skills
-- ------------------------------------------------------------

WF.spells = {}   -- { id = spellbook place, name =, tex = }

local function Lower(s) return s and string.lower(s) or nil end

function WF.Scan()
	local found, extra = {}, {}
	local i = 1
	while true do
		local name, sub = GetSpellName(i, BOOK)
		if not name then break end
		if sub ~= "Passive" then
			if KNOWN[name] then
				found[name] = i
			elseif string.find(name, "^Track ") then
				if not found[name] then tinsert(extra, name) end
				found[name] = i
			end
		end
		i = i + 1
	end
	local list = {}
	for k = 1, getn(ORDER) do
		local id = found[ORDER[k]]
		if id then tinsert(list, { id = id, name = ORDER[k], tex = GetSpellTexture(id, BOOK) }) end
	end
	table.sort(extra)
	for k = 1, getn(extra) do
		local id = found[extra[k]]
		tinsert(list, { id = id, name = extra[k], tex = GetSpellTexture(id, BOOK) })
	end
	WF.spells = list
	return list
end

-- the one you track now (by its icon, which the game gives), or nil
function WF.Active()
	local tex = Lower(GetTrackingTexture and GetTrackingTexture())
	if not tex then return nil end
	local k
	for k = 1, getn(WF.spells) do
		if Lower(WF.spells[k].tex) == tex then return WF.spells[k], k end
	end
	return nil
end

function WF.Cast(s)
	if not s then return end
	CastSpell(s.id, BOOK)
	DB().last = s.name
end

-- ------------------------------------------------------------
-- the icon: the game's own tracking icon, copied (size, gold ring, place)
-- ------------------------------------------------------------

local BORDER = "Interface\\Minimap\\MiniMap-TrackingBorder"
local GLOW = "Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight"
local NONE = "Interface\\Icons\\INV_Misc_Spyglass_02"

local function Face(b, parent, name)
	b:SetWidth(33)
	b:SetHeight(33)
	b.icon = b:CreateTexture(name and (name .. "Icon") or nil, "BACKGROUND")
	b.icon:SetWidth(26)
	b.icon:SetHeight(26)
	b.icon:SetPoint("TOPLEFT", b, "TOPLEFT", 7, -6)
	b.border = b:CreateTexture(nil, "OVERLAY")
	b.border:SetTexture(BORDER)
	b.border:SetWidth(64)
	b.border:SetHeight(64)
	b.border:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
	b.glow = b:CreateTexture(nil, "ARTWORK")
	b.glow:SetTexture(GLOW)
	b.glow:SetBlendMode("ADD")
	b.glow:SetWidth(36)
	b.glow:SetHeight(36)
	b.glow:SetPoint("CENTER", b.icon, "CENTER", 0, 0)
	b.glow:Hide()
	b:SetHighlightTexture(GLOW)
	local hl = b:GetHighlightTexture()
	if hl and hl.ClearAllPoints then
		hl:SetBlendMode("ADD")
		hl:ClearAllPoints()
		hl:SetWidth(36)
		hl:SetHeight(36)
		hl:SetPoint("CENTER", b.icon, "CENTER", 0, 0)
	end
end

local holder = MiniMapTrackingFrame and MiniMapTrackingFrame:GetParent() or UIParent
local btn = CreateFrame("Button", "WayfinderButton", holder)
Face(btn, holder, "WayfinderButton")
btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
btn:EnableMouseWheel(true)
btn:Hide()
WF.button = btn

-- the fan, over everything; Esc folds it
local wheel = CreateFrame("Frame", "WayfinderWheel", UIParent)
wheel:SetFrameStrata("DIALOG")
wheel:SetWidth(1)
wheel:SetHeight(1)
wheel:Hide()
tinsert(UISpecialFrames, "WayfinderWheel")
WF.wheel = wheel
WF.choices = {}

function WF.Place()
	btn:ClearAllPoints()
	if MiniMapTrackingFrame then
		btn:SetPoint("CENTER", MiniMapTrackingFrame, "CENTER", 0, 0)
		btn:SetFrameLevel(MiniMapTrackingFrame:GetFrameLevel() + 2)
	elseif Minimap then
		btn:SetPoint("TOPLEFT", Minimap, "TOPLEFT", -15, 0)
	else
		btn:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 20, -20)
	end
	btn:SetScale(DB().scale or 1)
end

-- the game's icon: quiet while Wayfinder is in its place, back with /wf game
function WF.Silence(on)
	local f = MiniMapTrackingFrame
	if not f then return end
	if on then
		f:UnregisterEvent("PLAYER_AURAS_CHANGED")
		f:Hide()
	else
		f:RegisterEvent("PLAYER_AURAS_CHANGED")
		if GetTrackingTexture and GetTrackingTexture() then
			if MiniMapTrackingIcon then MiniMapTrackingIcon:SetTexture(GetTrackingTexture()) end
			f:Show()
		end
	end
end

function WF.Update()
	if DB().game or getn(WF.spells) == 0 then
		btn:Hide()
		wheel:Hide()
		return
	end
	btn:Show()
	local s = WF.Active()
	if s then
		btn.icon:SetTexture(s.tex)
		btn.icon:SetAlpha(1)
		if SetDesaturation then SetDesaturation(btn.icon, nil) end
	else
		-- nothing tracked: the last one you chose (or a spyglass), faded
		local last
		local k
		for k = 1, getn(WF.spells) do if WF.spells[k].name == DB().last then last = WF.spells[k] end end
		btn.icon:SetTexture(last and last.tex or NONE)
		btn.icon:SetAlpha(0.6)
		if SetDesaturation then SetDesaturation(btn.icon, 1) end
	end
	if wheel:IsShown() then WF.PaintChoices() end
end

-- ------------------------------------------------------------
-- the fan
-- ------------------------------------------------------------

local function Effective(f)
	local e = f.GetEffectiveScale and f:GetEffectiveScale()
	if not e or e <= 0 then e = 1 end
	return e
end

-- the fan: one quarter circle round the icon, wide enough that the choices keep apart
local GAP = 37     -- from one choice's middle to the next, along the arc
local NEAR = 58    -- the smallest radius

-- towards the middle of the screen (pfQuest's way of reading where a frame is on 1.12's screen)
local function Toward()
	local x, y = btn:GetCenter()
	if not x or not y then return 45 end
	local e = Effective(btn) / (UIParent:GetScale() or 1)
	x, y = x * e, y * e
	local w = (UIParent:GetWidth() or 1024) / (UIParent:GetScale() or 1)
	local h = (UIParent:GetHeight() or 768) / (UIParent:GetScale() or 1)
	local dx = x < w / 2 and 1 or -1
	local dy = y < h / 2 and 1 or -1
	if dx > 0 and dy > 0 then return 45 elseif dx < 0 and dy > 0 then return 135
	elseif dx < 0 then return 225 else return 315 end
end

-- where each choice goes: { x, y } from the icon's middle, on a quarter circle facing toward
function WF.Layout(n, toward)
	local spots = {}
	local r = mmax(NEAR, (n - 1) * GAP / (math.pi / 2))
	local i
	for i = 1, n do
		local share = n == 1 and 0.5 or (i - 1) / (n - 1)
		local a = mrad(toward - 45 + 90 * share)
		tinsert(spots, { mcos(a) * r, msin(a) * r })
	end
	return spots
end

local function ChoiceEnter()
	GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
	if this.spell and GameTooltip:SetSpell(this.spell.id, BOOK) then
		GameTooltip:Show()
	else
		GameTooltip:SetText(this.spell and this.spell.name or "")
		GameTooltip:Show()
	end
end

local function ChoiceClick()
	if this.spell then WF.Cast(this.spell) end
	PlaySound("igMainMenuOptionCheckBoxOn")
	wheel:Hide()
end

local function Choice(i)
	local b = WF.choices[i]
	if b then return b end
	b = CreateFrame("Button", "WayfinderChoice" .. i, wheel)
	Face(b, wheel)
	b:SetScript("OnEnter", ChoiceEnter)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	b:SetScript("OnClick", ChoiceClick)
	WF.choices[i] = b
	return b
end

function WF.PaintChoices()
	local active = WF.Active()
	local i
	for i = 1, getn(WF.spells) do
		local b = WF.choices[i]
		if b then
			if b.spell == active then b.glow:Show() else b.glow:Hide() end
		end
	end
end

local unfold, away = 0, 0
local UNFOLD = 0.14   -- seconds to open

-- byKey: opened with the key binding, the mouse is elsewhere: a little longer before it folds
function WF.Open(byKey)
	if getn(WF.spells) == 0 then return end
	wheel:SetScale(Effective(btn) / Effective(UIParent))
	wheel:ClearAllPoints()
	wheel:SetPoint("CENTER", btn, "CENTER", 0, 0)
	local spots = WF.Layout(getn(WF.spells), Toward())
	local i
	for i = 1, getn(WF.spells) do
		local b = Choice(i)
		b.spell = WF.spells[i]
		b.icon:SetTexture(b.spell.tex)
		b.to = spots[i]
		b:ClearAllPoints()
		b:SetPoint("CENTER", wheel, "CENTER", 0, 0)
		b:Show()
	end
	for i = getn(WF.spells) + 1, getn(WF.choices) do WF.choices[i]:Hide() end
	WF.PaintChoices()
	unfold, away = 0, byKey and -2 or 0
	wheel:SetAlpha(0)
	wheel:Show()
	PlaySound("igMainMenuOpen")
end

function WF.Toggle(byKey)
	if wheel:IsShown() then wheel:Hide() else WF.Open(byKey) end
end

wheel:SetScript("OnUpdate", function()
	local dt = arg1 or 0
	if unfold < UNFOLD then
		unfold = mmin(UNFOLD, unfold + dt)
		local t = unfold / UNFOLD
		t = 1 - (1 - t) * (1 - t)   -- quick, then slow
		this:SetAlpha(t)
		local i
		for i = 1, getn(WF.spells) do
			local b = WF.choices[i]
			if b and b.to then
				b:ClearAllPoints()
				b:SetPoint("CENTER", this, "CENTER", b.to[1] * t, b.to[2] * t)
			end
		end
	end
	-- the mouse away from the icon and the fan for a moment: it folds
	local over = MouseIsOver and MouseIsOver(btn)
	local i
	for i = 1, getn(WF.spells) do
		local b = WF.choices[i]
		if not over and b and b:IsShown() and MouseIsOver and MouseIsOver(b) then over = true end
	end
	if over then away = 0 else away = away + dt end
	if away > 1.5 then this:Hide() end
end)

-- ------------------------------------------------------------
-- the icon's mouse
-- ------------------------------------------------------------

-- the next (step 1) or previous (step -1) tracking, at once
function WF.Next(step)
	local n = getn(WF.spells)
	if n == 0 then return end
	local _, at = WF.Active()
	if not at then
		-- nothing tracked: the last one you chose, else the first
		local k
		for k = 1, n do if WF.spells[k].name == DB().last then at = k - (step or 1) end end
		at = at or (step and step < 0 and 2 or 0)
	end
	local nxt = math.mod(at - 1 + (step or 1) + n * 2, n) + 1
	WF.Cast(WF.spells[nxt])
end

btn:SetScript("OnClick", function()
	if arg1 == "RightButton" then
		wheel:Hide()
		if CancelTrackingBuff then CancelTrackingBuff() end
		return
	end
	WF.Toggle()
end)
btn:SetScript("OnMouseWheel", function()
	WF.Next(arg1 > 0 and -1 or 1)
end)
btn:SetScript("OnEnter", function()
	GameTooltip:SetOwner(this, "ANCHOR_BOTTOMLEFT")
	if WF.Active() and GameTooltip.SetTrackingSpell then
		GameTooltip:SetTrackingSpell()
	else
		GameTooltip:SetText("Wayfinder", 1, 1, 1)
		GameTooltip:AddLine("You track nothing now.", 0.8, 0.8, 0.8)
	end
	GameTooltip:AddLine("Click: your tracking skills.  Wheel: the next one.  Right-click: stop.", 1, 0.82, 0, 1)
	GameTooltip:Show()
end)
btn:SetScript("OnLeave", function() GameTooltip:Hide() end)

-- ------------------------------------------------------------
-- events, key bindings, /wf
-- ------------------------------------------------------------

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("PLAYER_AURAS_CHANGED")
ev:RegisterEvent("SPELLS_CHANGED")
ev:RegisterEvent("LEARNED_SPELL_IN_TAB")
ev:SetScript("OnEvent", function()
	if event == "PLAYER_ENTERING_WORLD" then
		WF.Place()
		WF.Silence(not DB().game)
		WF.Scan()
	elseif event == "SPELLS_CHANGED" or event == "LEARNED_SPELL_IN_TAB" then
		WF.Scan()
		if wheel:IsShown() then wheel:Hide() end
	end
	WF.Update()
end)

BINDING_HEADER_WAYFINDER = "Wayfinder"
BINDING_NAME_WAYFINDER_WHEEL = "Your tracking skills (open / close)"
BINDING_NAME_WAYFINDER_NEXT = "The next tracking"
function Wayfinder_Wheel() WF.Toggle(true) end
function Wayfinder_Next(step) WF.Next(step) end

SLASH_WAYFINDER1 = "/wf"
SLASH_WAYFINDER2 = "/wayfinder"
SlashCmdList["WAYFINDER"] = function(msg)
	local db = DB()
	local _, _, cmd, rest = string.find(string.lower(msg or ""), "^%s*(%S*)%s*(.-)%s*$")
	if cmd == "game" then
		db.game = not db.game
		WF.Silence(not db.game)
		WF.Update()
		Print(db.game and "the game's own tracking icon is back (/wf game again for Wayfinder)."
			or "Wayfinder is in the tracking icon's place again.")
	elseif cmd == "scale" and tonumber(rest) then
		db.scale = mmax(0.6, mmin(2, tonumber(rest)))
		WF.Place()
		Print(string.format("size %.2f.", db.scale))
	elseif cmd == "list" then
		local names = {}
		local k
		for k = 1, getn(WF.spells) do tinsert(names, WF.spells[k].name) end
		Print(getn(names) > 0 and table.concat(names, ", ") or "no tracking skills in your spellbook yet.")
	elseif cmd == "" then
		WF.Toggle(true)
	else
		Print("click the icon by the minimap (or /wf) for your tracking skills; wheel over it: the next one;"
			.. " right-click: stop. /wf list | /wf scale <0.6-2> | /wf game: the game's own icon back")
	end
end
