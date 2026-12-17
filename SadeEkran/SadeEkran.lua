-- Sade Ekran: a quiet screen for WIIIUI.
-- Out of combat the WIIIUI console (portrait, bars, action grid, inventory, buffs ...)
-- fades away. What stays is chosen with "/sade keep":
--   character (default): the minimap with its frame + the portrait panel (health, mana, name,
--              level and XP, weapons, armor, ammo)
--   frame:     the minimap with its frame and the buttons beside it
--   map:       only the square minimap
-- Chat is left alone (ChatTimer and the chat frames handle that).
--
-- 1.0.8, smart reveals: a few pieces come back on their own while the rest stays faded
--   the pet frame while your pet needs you (dead, hurt, not happy; Pet Mood's setting is used)
--   the buff icons for a few seconds when a new buff or debuff comes
--   InnkeeperRumors' quest tracker for a few seconds when a quest moves on ("Wolf Pelt: 3/10")
-- "/sade why" tells why the interface (or one of these pieces) is visible right now.
--
-- 1.0.11: a buff with a timer (food, potion) fades too; before, its icon stayed and only its time faded.
--
-- 1.0.10: the portrait panel's top right corner stays whole when the beam over the action grid
-- fades: the leaf (night elf theme) and the skull (undead theme); see UpdateCorner.
--
-- How it fades: every faded object gets an instance SetAlpha/GetAlpha wrapper.
-- The alpha other code asks for is kept, and the screen multiplies it by one shared
-- factor. So WIIIUI, ShaguTweaks and others can keep setting their own alpha.
-- Nothing is moved, re-parented or re-anchored.

BINDING_HEADER_SADEEKRAN = "Sade Ekran"
BINDING_NAME_SADEEKRAN_PEEK = "Show / hide the interface now"
BINDING_NAME_SADEEKRAN_TOGGLE = "Turn Sade Ekran on / off"

local DEFAULTS = {
	enabled = true,
	fadedAlpha = 0,       -- alpha of the faded interface (0 = gone)
	delay = 3,            -- seconds to wait before fading out
	fadeOut = 1.5,        -- seconds a fade-out takes
	fadeIn = 0.2,         -- seconds a fade-in takes
	target = "any",       -- any | hostile | none : which target brings the interface back
	health = 50,          -- show the interface below this health percent (0 = never)
	modifier = "ALT",     -- ALT | CTRL | SHIFT | NONE : hold to show the interface
	buffs = true,         -- fade the buff icons too
	targetFrame = true,   -- fade the target frame too
	keep = "character",   -- character | frame | map : what stays visible (see the top of the file)
	reveal = true,        -- 1.0.8: smart reveals (pet frame, new buffs, quest progress)
	petHealth = 50,       -- 1.0.8: show the pet frame below this pet health percent (0 = never)
	revealTime = 6,       -- 1.0.8: seconds new buffs and quest progress stay visible
}

local SE = CreateFrame("Frame", "SadeEkranFrame")
local DB

local getn, tinsert = table.getn, table.insert
local floor = math.floor

local factor = 1          -- multiplier applied to every faded object (1 = fully visible)
local goal = 1
local lastWanted = 0      -- GetTime() when the interface was last wanted
-- 1.0.6: the same for InnkeeperRumors' quest tracker, which open windows (bags, spellbook)
-- and an item on the cursor do not bring back
local qFactor, qGoal, qLastWanted = 1, 1, 0
local peek = false        -- key binding: keep the interface visible
local inCombat = false
local casting = false
local scanned = false

-- 1.0.8: pieces that can come back on their own (smart reveals), each with its own factor;
-- such a piece shows with max(factor, its group's factor)
local GROUP_OF = { PetFrame = "pet", BuffFrame = "buffs", TemporaryEnchantFrame = "buffs" }
local gFactor = { pet = 1, buffs = 1 }
local gGoal = { pet = 1, buffs = 1 }
local gWhy = {}           -- group -> why it is shown now (nil: it is not)
local buffsUntil, questsUntil = 0, 0
local lastWhy, qWhy = nil, nil   -- why the interface / the quest tracker was last wanted
local wantedNow = false          -- the last check wanted the interface

local objects = {}        -- wrapped objects, in wrap order
local wrapped = {}        -- object -> true
local hoverFrames = {}    -- frames whose area brings the interface back on mouseover
local cameraPending = false  -- 1.0.9: a model shown again still waits for its face camera

local function Print(msg)
	DEFAULT_CHAT_FRAME:AddMessage("|cffd8c08aSade Ekran:|r " .. msg)
end

-- ------------------------------------------------------------
-- what fades and what stays
-- ------------------------------------------------------------

-- whole frames (children fade with them); WIIIUI_backgroundMain is split into its two backgrounds
local FADE_FRAMES = {
	"WIIIUI_backgroundMain", "WIIIUI_texts", "Warcaft3_UI_xpFrame",
	"WIIIUI_weaponIcon_1", "WIIIUI_weaponIcon_2", "WIIIUI_weaponIcon_3", "WIIIUI_armorIcon",
	"WIIIUI_actionslotGrid", "WIIIUI_rightpart", "WIIIUI_inventorySlots", "WIIIUI_pagesFrame",
	"WIIIUI_cogwheel", "WIIIUI_cogwheel_hover",
	"MainMenuBar", "BonusActionBarFrame",
	"MultiBarBottomLeft", "MultiBarBottomRight", "MultiBarLeft", "MultiBarRight",
	"ShapeshiftBarFrame", "PetActionBarFrame", "PetFrame",
	"PlayerFrameHealthBar", "PlayerFrameManaBar",
	"MainMenuBarBackpackButton", "CharacterBag0Slot", "CharacterBag1Slot", "CharacterBag2Slot",
	"CharacterBag3Slot", "KeyRingButton",
	"CharacterMicroButton", "SpellbookMicroButton", "TalentMicroButton", "QuestLogMicroButton",
	"SocialsMicroButton", "WorldMapMicroButton", "MainMenuMicroButton", "HelpMicroButton",
	"CustomPlayerModelPortrait",
	-- player state icons that WIIIUI moves onto UIParent
	"PlayerStatusGlow", "PlayerLeaderIcon", "PlayerMasterIcon", "PlayerPVPIcon",
	"PlayerRestIcon", "PlayerRestGlow", "PlayerAttackIcon", "PlayerAttackGlow",
}
-- buttons WIIIUI re-parents one by one
local NUMBERED = {
	{ "PetActionButton", 10 },
	{ "ShapeshiftButton", 10 },
}
local BUFF_FRAMES = { "BuffFrame", "TemporaryEnchantFrame" }
-- 1.0.11: the buff buttons set their own alpha. The game's BuffButton_OnUpdate calls SetAlpha on a buff
-- with a timer (food, potions, elixirs) every frame (1, or the flash before it runs out), and so do the
-- weapon enchant buttons; in 1.12 that undoes the fade they get from BuffFrame. The icon stayed while
-- its time text (a piece of BuffFrame itself) faded. They are faded themselves too, with the buffs.
local BUFF_BUTTONS = { { "BuffButton", 0, 23 }, { "TempEnchant", 1, 2 } }
local TARGET_FRAMES = { "TargetFrame", "TargetofTargetFrame" }
-- WIIIUI's buttons on the tree beside the minimap (UIParent children) and MinimapButtonFrame's panel
local MINIMAP_SIDE = { "ActionButton_Custom1", "ActionButton_Custom2", "ActionButton_Custom3", "MinimapButtonFrame" }

-- never faded: the square map itself and what is drawn inside it
-- (SadeEkranCorner: our own copy of the panel's corner piece, see UpdateCorner)
local KEEP = { "Minimap", "MinimapCluster", "MinimapZoneTextButton", "MiniMapPing", "SadeEkranCorner" }
-- kept only with "/sade mapframe on": the frame art and everything around the map
local KEEP_FRAME = {
	"Wc3_UI_minimap", "Wc3_UI_minimapNoMail", "MiniMapTrackingFrame", "MiniMapMailFrame",
	"MiniMapBattlefieldFrame", "MiniMapMeetingStoneFrame", "GameTimeFrame", "MBFMiniButtonFrame",
	"ActionButton_Custom1", "ActionButton_Custom2", "ActionButton_Custom3", "MinimapButtonFrame",
}
-- kept with "/sade keep character" (as well as KEEP_FRAME): the portrait panel
local KEEP_CHARACTER = {
	"Wc3_UI_portrait", "Wc3_UI_portraitBackground", "CustomPlayerModelPortrait",
	"PlayerFrameHealthBar", "PlayerFrameManaBar", "WIIIUI_texts", "Warcaft3_UI_xpFrame",
	"WIIIUI_weaponIcon_1", "WIIIUI_weaponIcon_2", "WIIIUI_weaponIcon_3", "WIIIUI_armorIcon",
	"PlayerStatusGlow", "PlayerLeaderIcon", "PlayerMasterIcon", "PlayerPVPIcon",
	"PlayerRestIcon", "PlayerRestGlow", "PlayerAttackIcon", "PlayerAttackGlow",
}
-- frames whose pieces fade one by one (some pieces may be kept)
local SPLIT = { WIIIUI_backgroundMain = true }
-- children of the minimap that are part of the map: quest pins (pfQuest) and anything unnamed
local PIN_PREFIXES = { "pfMiniMapPin" }
-- never faded with /sade add
local NEVER = { UIParent = true, WorldFrame = true, Minimap = true, MinimapCluster = true }

-- open windows that need the bars (dragging spells and items onto them)
-- ModernTalentTreeFrame: ModernSpellBook's talent window (its spellbook lives inside SpellBookFrame)
local PANELS = { "SpellBookFrame", "MacroFrame", "WIIIUI_menu", "WIIIUI_customizedMainFrame",
	"ModernTalentTreeFrame", "TalentFrame" }

local function InList(obj, list)
	local i
	for i = 1, getn(list) do
		if obj == getglobal(list[i]) then return true end
	end
	return false
end

local function IsKept(obj)
	if InList(obj, KEEP) then return true end
	if DB.keep ~= "map" and InList(obj, KEEP_FRAME) then return true end
	if DB.keep == "character" and InList(obj, KEEP_CHARACTER) then return true end
	-- pieces you chose with /sade keep (mouse)
	local name = obj.GetName and obj:GetName()
	if name and DB.kept[name] then return true end
	return false
end

local function IsPin(name)
	if not name or name == "" then return true end
	local i
	for i = 1, getn(PIN_PREFIXES) do
		if string.find(name, PIN_PREFIXES[i], 1, true) == 1 then return true end
	end
	return false
end

-- an object already fades with an ancestor we wrapped
local function AncestorWrapped(obj)
	local p = obj.GetParent and obj:GetParent()
	local guard = 0
	while p and guard < 30 do
		if wrapped[p] then return true end
		p = p.GetParent and p:GetParent()
		guard = guard + 1
	end
	return false
end

local function IsModel(obj)
	if obj.GetObjectType then
		local t = obj:GetObjectType()
		return t == "PlayerModel" or t == "Model" or t == "DressUpModel"
	end
	return obj.SetCamera ~= nil
end

-- the factor an object shows with: the shared one, or its group's when that is higher
local function Eff(obj)
	local g = obj.sadeGroup and gFactor[obj.sadeGroup]
	if g and g > factor then return g end
	return factor
end

local function ApplyAlpha(obj)
	local f = Eff(obj)
	local a = (obj.sadeBase or 1) * f
	obj.sadeSetAlpha(obj, a)
	-- 3D models may ignore frame alpha: hide them while the interface is fully gone
	if obj.sadeModel then
		if f <= 0.01 then
			if obj:IsShown() then
				obj.sadeHid = true
				obj:Hide()
			end
		elseif obj.sadeHid then
			obj.sadeHid = nil
			obj:Show()
			obj.sadeRefreshCamera = true
			cameraPending = true
		end
	end
end

-- ownGroup (1.0.11): a frame that sets its own alpha all the time; it is wrapped even inside a
-- faded parent, in that reveal group
local function Wrap(obj, ownGroup)
	if not obj or wrapped[obj] or type(obj) ~= "table" then return end
	if not obj.SetAlpha or not obj.GetAlpha then return end
	if IsKept(obj) or (not ownGroup and AncestorWrapped(obj)) then return end
	local origSet, origGet = obj.SetAlpha, obj.GetAlpha
	obj.sadeSetAlpha = origSet
	obj.sadeBase = origGet(obj) or 1
	obj.SetAlpha = function(self, a)
		self.sadeBase = a or 1
		origSet(self, (a or 1) * Eff(self))
	end
	obj.GetAlpha = function(self)
		return self.sadeBase or 1
	end
	obj.sadeModel = IsModel(obj) or nil
	local name = obj.GetName and obj:GetName()
	obj.sadeGroup = ownGroup or (name and GROUP_OF[name]) or nil
	wrapped[obj] = true
	tinsert(objects, obj)
	ApplyAlpha(obj)
end

-- Textures and FontStrings have no GetEffectiveScale in 1.12 (PlayerRestIcon, PlayerPVPIcon ...)
local function IsRegion(o)
	local t = o.GetObjectType and o:GetObjectType()
	return t == "Texture" or t == "FontString"
end

-- only real frames are hover areas
local function AddHover(frame)
	if frame and frame.GetLeft and not IsRegion(frame) and not frame.sadeHover then
		frame.sadeHover = true
		tinsert(hoverFrames, frame)
	end
end

-- find everything to fade; safe to call again (only new objects are added)
local function Scan()
	if not WIIIUI_leftpart then return end
	local i, j, name
	for i = 1, getn(FADE_FRAMES) do
		local f = getglobal(FADE_FRAMES[i])
		if f and SPLIT[FADE_FRAMES[i]] then
			local parts = { f:GetRegions() }
			for j = 1, getn(parts) do Wrap(parts[j]) end
		else
			Wrap(f)
			if f and wrapped[f] then AddHover(f) end
		end
	end
	for i = 1, getn(NUMBERED) do
		for j = 1, NUMBERED[i][2] do Wrap(getglobal(NUMBERED[i][1] .. j)) end
	end
	if DB.buffs then
		for i = 1, getn(BUFF_FRAMES) do Wrap(getglobal(BUFF_FRAMES[i])) end
		for i = 1, getn(BUFF_BUTTONS) do
			local b = BUFF_BUTTONS[i]
			for j = b[2], b[3] do Wrap(getglobal(b[1] .. j), "buffs") end
		end
	end
	if DB.targetFrame then
		for i = 1, getn(TARGET_FRAMES) do Wrap(getglobal(TARGET_FRAMES[i])) end
	end
	-- the left part holds both the minimap frame and the portrait: fade its pieces one by one
	local left = WIIIUI_leftpart
	local regions = { left:GetRegions() }
	for i = 1, getn(regions) do Wrap(regions[i]) end
	local children = { left:GetChildren() }
	for i = 1, getn(children) do Wrap(children[i]) end
	-- the left part's area brings the interface back only when the portrait fades too
	if DB.keep ~= "character" then AddHover(left) end
	-- around the minimap: buttons beside it, icons on its edge, addon minimap buttons
	if DB.keep == "map" then
		for i = 1, getn(MINIMAP_SIDE) do
			local f = getglobal(MINIMAP_SIDE[i])
			Wrap(f)
			AddHover(f)
		end
		if Minimap then
			local kids = { Minimap:GetChildren() }
			for i = 1, getn(kids) do
				local k = kids[i]
				if not IsPin(k.GetName and k:GetName()) then
					Wrap(k)
					AddHover(k)
				end
			end
		end
	end
	-- frames you picked with /sade add
	for name in pairs(DB.extra) do
		local f = getglobal(name)
		Wrap(f)
		AddHover(f)
	end
	scanned = true
end

-- ------------------------------------------------------------
-- when the interface is wanted
-- ------------------------------------------------------------

local function ModifierDown()
	local m = DB.modifier
	if m == "ALT" then return IsAltKeyDown() end
	if m == "CTRL" then return IsControlKeyDown() end
	if m == "SHIFT" then return IsShiftKeyDown() end
	return false
end

local function PanelOpen()
	local i
	for i = 1, getn(PANELS) do
		local f = getglobal(PANELS[i])
		if f and f:IsVisible() then return true end
	end
	for i = 1, (NUM_CONTAINER_FRAMES or 12) do
		local f = getglobal("ContainerFrame" .. i)
		if f and f:IsVisible() then return true end
	end
	return false
end

-- like FrameXML's MouseIsOver, but safe for any region (a Texture takes its parent's scale)
local function IsOver(f)
	local l, r, t, b = f:GetLeft(), f:GetRight(), f:GetTop(), f:GetBottom()
	if not l or not r or not t or not b then return false end
	local scaled = f
	if IsRegion(f) then scaled = (f.GetParent and f:GetParent()) or UIParent end
	local s = scaled:GetEffectiveScale() or 1
	if s <= 0 then s = 1 end
	local x, y = GetCursorPosition()
	x, y = x / s, y / s
	return x >= l and x <= r and y >= b and y <= t
end

local function MouseOverInterface()
	if Minimap and Minimap:IsVisible() and IsOver(Minimap) then return false end
	-- the piece under the mouse (WIIIUI's icons and bars often have no size of their own,
	-- but they still take the mouse and show their tooltip)
	local focus = GetMouseFocus and GetMouseFocus()
	if focus and focus ~= WorldFrame and focus ~= UIParent and type(focus) == "table" then
		if wrapped[focus] or focus.sadeHover or AncestorWrapped(focus) then return true end
	end
	local i
	for i = 1, getn(hoverFrames) do
		local f = hoverFrames[i]
		if f:IsVisible() and IsOver(f) then return true end
	end
	return false
end

local function TargetWanted()
	if DB.target == "none" or not UnitExists("target") then return false end
	if UnitIsUnit("target", "player") then return false end
	if DB.target == "hostile" then return UnitCanAttack("player", "target") end
	return true
end

local function LowHealth()
	if DB.health <= 0 or UnitIsDeadOrGhost("player") then return false end
	local hp, maxHp = UnitHealth("player"), UnitHealthMax("player")
	return maxHp and maxHp > 0 and hp * 100 < maxHp * DB.health
end

-- three answers: is the interface wanted, is the quest tracker wanted with it, and why
local function Wanted()
	if peek then return true, true, "/sade show is on" end
	if inCombat or UnitAffectingCombat("player") then return true, true, "you are in combat" end
	if UnitExists("pet") and UnitAffectingCombat("pet") then return true, true, "your pet is fighting" end
	if casting then return true, true, "you are casting" end
	if TargetWanted() then return true, true, "you have a target (/sade target)" end
	if LowHealth() then return true, true, "your health is below " .. DB.health .. "% (/sade health)" end
	if ModifierDown() then return true, true, "you hold " .. string.lower(DB.modifier) .. " (/sade key)" end
	if MouseOverInterface() then return true, true, "the mouse is over the interface" end
	-- bags, the spellbook and an item on the cursor need the bars, not the quest tracker
	if CursorHasItem() or SpellIsTargeting() or (CursorHasSpell and CursorHasSpell()) then
		return true, false, "something is on the cursor"
	end
	if PanelOpen() then return true, false, "a window that needs the bars is open (bags, spellbook ...)" end
	return false, false, nil
end

-- ------------------------------------------------------------
-- 1.0.8: smart reveals
-- ------------------------------------------------------------

-- why the pet frame should show, or nil
local function PetNeedsYou()
	if not UnitExists("pet") then return nil end
	if UnitIsDead("pet") then return "your pet is dead" end
	local hp, maxHp = UnitHealth("pet"), UnitHealthMax("pet")
	if DB.petHealth > 0 and maxHp and maxHp > 0 and hp and hp * 100 < maxHp * DB.petHealth then
		return "your pet's health is below " .. DB.petHealth .. "% (/sade pethealth)"
	end
	if HasPetUI and GetPetHappiness then
		local _, isHunterPet = HasPetUI()
		local h = isHunterPet and GetPetHappiness()
		-- the same line as Pet Mood's pulse: not happy (default) or only unhappy (/petmood red)
		local below = type(PetMood_Config) == "table" and tonumber(PetMood_Config.below) or 3
		if h and h < below then
			return h == 1 and "your pet is unhappy" or "your pet is not happy"
		end
	end
	return nil
end

-- the player's buffs and debuffs by icon, to see when a new one comes
local auraSeen = {}
local function NewAura()
	local now, new = {}, false
	local i, t
	for i = 1, 32 do
		t = UnitBuff("player", i)
		if not t then break end
		now[t] = (now[t] or 0) + 1
	end
	for i = 1, 16 do
		t = UnitDebuff("player", i)
		if not t then break end
		now["-" .. t] = (now["-" .. t] or 0) + 1
	end
	local k, n
	for k, n in pairs(now) do
		if n > (auraSeen[k] or 0) then new = true end
	end
	auraSeen = now
	return new
end

-- "Wolf Pelt: 3/10", "Gnarlpine slain: 2/8", "... (Complete)", "Objective Complete."
local QUEST_PATTERNS
local function FormatToPattern(s)
	s = string.gsub(s, "([%.%(%)%+%-%*%?%[%]%^%$])", "%%%1")
	s = string.gsub(s, "%%s", "(.+)")
	s = string.gsub(s, "%%d", "%%d+")
	return "^" .. s .. "$"
end
local function IsQuestProgress(msg)
	if type(msg) ~= "string" then return false end
	if not QUEST_PATTERNS then
		QUEST_PATTERNS = {}
		local names = { "ERR_QUEST_ADD_KILL_SII", "ERR_QUEST_ADD_ITEM_SII", "ERR_QUEST_ADD_FOUND_SII",
			"ERR_QUEST_OBJECTIVE_COMPLETE_S", "ERR_QUEST_UNKNOWN_COMPLETE" }
		local i
		for i = 1, getn(names) do
			local g = getglobal(names[i])
			if type(g) == "string" then tinsert(QUEST_PATTERNS, FormatToPattern(g)) end
		end
		if getn(QUEST_PATTERNS) == 0 then tinsert(QUEST_PATTERNS, "%d+/%d+$") end
	end
	local i
	for i = 1, getn(QUEST_PATTERNS) do
		if string.find(msg, QUEST_PATTERNS[i]) then return true end
	end
	return false
end

local function SetGroupFactor(g, v)
	if gFactor[g] == v then return end
	gFactor[g] = v
	local i
	for i = 1, getn(objects) do
		if objects[i].sadeGroup == g then ApplyAlpha(objects[i]) end
	end
end

-- one step of a fade towards its goal (fadeIn / fadeOut seconds for the whole way)
local function Step(cur, to, elapsed)
	if cur == to then return cur end
	if to > cur then
		return math.min(to, cur + elapsed / math.max(DB.fadeIn, 0.01))
	end
	local step = elapsed / math.max(DB.fadeOut, 0.01) * (1 - DB.fadedAlpha)
	if step <= 0 then step = 1 end
	return math.max(to, cur - step)
end

-- ------------------------------------------------------------
-- fading
-- ------------------------------------------------------------

-- 1.0.10: the corner piece on the portrait panel's top right. WIIIUI draws it as the left end of
-- the beam over the action grid (Wc3_UI_extension1): the first leaf (night elf), the skull (undead).
-- The portrait art under it ends in a straight cut. When the beam fades and the portrait stays,
-- the same piece is drawn on its own (art: the beam image with only that piece left), at the
-- beam's exact place. It shows only while the interface is fading or faded.
local CORNER_ART = {
	nightelf = "Interface\\AddOns\\SadeEkran\\art\\leaf_nightelf",
	undead = "Interface\\AddOns\\SadeEkran\\art\\skull_undead",
}
local corner, cornerArt

local function Faded(obj)
	return wrapped[obj] or AncestorWrapped(obj)
end

local function UpdateCorner()
	local ext, portrait, left = Wc3_UI_extension1, Wc3_UI_portrait, WIIIUI_leftpart
	local art = type(wc3UI_Options) == "table" and CORNER_ART[wc3UI_Options.theme]
	local want = factor < 1 and art and ext and portrait and left
		and Faded(ext) and not Faded(portrait)
	if not want then
		if corner and corner:IsShown() then corner:Hide() end
		return
	end
	if not corner then
		corner = left:CreateTexture("SadeEkranCorner", "OVERLAY")
		-- same rectangle as the beam: it follows when WIIIUI moves or resizes it
		corner:SetPoint("TOPLEFT", ext, "TOPLEFT", 0, 0)
		corner:SetPoint("BOTTOMRIGHT", ext, "BOTTOMRIGHT", 0, 0)
	end
	if cornerArt ~= art then
		cornerArt = art
		corner:SetTexture(art)
	end
	if not corner:IsShown() then corner:Show() end
end

local function SetFactor(f)
	if f == factor then return end
	factor = f
	local i
	for i = 1, getn(objects) do ApplyAlpha(objects[i]) end
	UpdateCorner()
end

local checkTimer = 0
SE:SetScript("OnUpdate", function()
	if not DB or not scanned then return end
	local elapsed = arg1 or 0
	local now = GetTime()

	checkTimer = checkTimer + elapsed
	if checkTimer >= 0.1 then
		checkTimer = 0
		local ui, quests, why = true, true, "Sade Ekran is off"
		if DB.enabled then ui, quests, why = Wanted() end
		wantedNow = ui
		if ui then
			lastWanted = now
			lastWhy = why
			goal = 1
		elseif now - lastWanted >= DB.delay then
			goal = DB.fadedAlpha
		end
		if quests then
			qWhy = why
		elseif DB.enabled and DB.reveal and now < questsUntil then
			quests = true
			qWhy = "a quest moved on"
		end
		if quests then
			qLastWanted = now
			qGoal = 1
		elseif now - qLastWanted >= DB.delay then
			qGoal = DB.fadedAlpha
		end
		-- smart reveals
		gWhy.pet = DB.enabled and DB.reveal and PetNeedsYou() or nil
		gWhy.buffs = DB.enabled and DB.reveal and now < buffsUntil and "a new buff or debuff came" or nil
		local g
		for g in pairs(gGoal) do
			gGoal[g] = gWhy[g] and 1 or DB.fadedAlpha
		end
	end

	if factor ~= goal then SetFactor(Step(factor, goal, elapsed)) end
	qFactor = Step(qFactor, qGoal, elapsed)
	local g
	for g in pairs(gGoal) do
		if gFactor[g] ~= gGoal[g] then SetGroupFactor(g, Step(gFactor[g], gGoal[g], elapsed)) end
	end

	-- WIIIUI points the portrait camera at the face after it is shown again
	-- (1.0.9: only while a model waits for it; this looked at every faded piece every frame)
	if cameraPending then
		cameraPending = false
		local i
		for i = 1, getn(objects) do
			local o = objects[i]
			if o.sadeRefreshCamera then
				if o:IsVisible() then
					o.sadeRefreshCamera = nil
					if o.SetCamera then o:SetCamera(0) end
				else
					cameraPending = true
				end
			end
		end
	end
end)

-- ------------------------------------------------------------
-- public functions for the key bindings
-- ------------------------------------------------------------

function SadeEkran_TogglePeek()
	peek = not peek
	if not peek then
		lastWanted = GetTime() - (DB and DB.delay or 0)
		qLastWanted = lastWanted
	end
end

-- for other addons: how visible the faded interface is right now, from 0 to 1. 1 while
-- SadeEkran is off. SadeEkran_GetFactor("quests") is the quest tracker's share: it stays
-- faded while only bags, the spellbook or an item on the cursor bring the bars back.
function SadeEkran_GetFactor(which)
	if not DB or not DB.enabled then return 1 end
	if which == "quests" then return qFactor end
	return factor
end

function SadeEkran_ToggleEnabled()
	if not DB then return end
	DB.enabled = not DB.enabled
	Print(DB.enabled and "on: the interface fades out of combat." or "off: the interface always stays visible.")
end

-- ------------------------------------------------------------
-- events
-- ------------------------------------------------------------

-- 1.0.9: the scan timer runs only while a scan is due (it was called every frame)
local scanFrame = CreateFrame("Frame")
scanFrame:Hide()
scanFrame:SetScript("OnUpdate", function()
	if not SE.scanAt then
		this:Hide()
	elseif GetTime() >= SE.scanAt then
		SE.scanAt = nil
		this:Hide()
		Scan()
		UpdateCorner()   -- what fades may have changed (WIIIUI rebuilt its layout)
	end
end)

local function ScheduleScan(delay)
	SE.scanAt = GetTime() + (delay or 1)
	scanFrame:Show()
end

SE:RegisterEvent("VARIABLES_LOADED")
SE:RegisterEvent("PLAYER_ENTERING_WORLD")
SE:RegisterEvent("PLAYER_REGEN_DISABLED")
SE:RegisterEvent("PLAYER_REGEN_ENABLED")
SE:RegisterEvent("SPELLCAST_START")
SE:RegisterEvent("SPELLCAST_CHANNEL_START")
SE:RegisterEvent("SPELLCAST_STOP")
SE:RegisterEvent("SPELLCAST_FAILED")
SE:RegisterEvent("SPELLCAST_INTERRUPTED")
SE:RegisterEvent("SPELLCAST_CHANNEL_STOP")
SE:RegisterEvent("PLAYER_DEAD")
SE:RegisterEvent("UNIT_AURA")
SE:RegisterEvent("UI_INFO_MESSAGE")

SE:SetScript("OnEvent", function()
	if event == "VARIABLES_LOADED" then
		if type(SadeEkranDB) ~= "table" then SadeEkranDB = {} end
		DB = SadeEkranDB
		local k, v
		for k, v in pairs(DEFAULTS) do
			if DB[k] == nil then DB[k] = v end
		end
		DB.extra = DB.extra or {}
		DB.kept = DB.kept or {}
		-- 1.0.3: "/sade keep" replaces mapFrame / minimapButtons; the portrait panel stays by default
		if (DB.v or 1) < 3 then
			DB.v = 3
			DB.keep = "character"
			DB.mapFrame = nil
			DB.minimapButtons = nil
		end
		-- WIIIUI rebuilds its layout through AlignUI; look for new pieces afterwards
		if type(AlignUI) == "function" and not SE.alignHooked then
			SE.alignHooked = true
			local origAlignUI = AlignUI
			AlignUI = function(a1, a2, a3)
				local r = origAlignUI(a1, a2, a3)
				ScheduleScan(1)
				return r
			end
		end
		-- 1.0.7: when a pet comes (summoned, tamed), WIIIUI moves its ten buttons from the game's
		-- pet bar onto the screen itself (AlignPetFrames). A scan before that saw them inside the
		-- pet bar, which fades, and left them to it; out of it they never faded. Look again then.
		if type(AlignPetFrames) == "function" and not SE.petHooked then
			SE.petHooked = true
			local origAlignPet = AlignPetFrames
			AlignPetFrames = function(a1, a2, a3)
				local r = origAlignPet(a1, a2, a3)
				ScheduleScan(0.5)
				return r
			end
		end
	elseif event == "PLAYER_ENTERING_WORLD" then
		lastWanted = GetTime() + 2   -- show the interface for a few seconds after loading
		ScheduleScan(2)
		NewAura()                    -- what you have now is not new
	elseif event == "UNIT_AURA" then
		if arg1 == "player" and NewAura() and DB and DB.reveal then
			buffsUntil = GetTime() + DB.revealTime
		end
	elseif event == "UI_INFO_MESSAGE" then
		if DB and DB.reveal and IsQuestProgress(arg1) then
			questsUntil = GetTime() + DB.revealTime
		end
	elseif event == "PLAYER_REGEN_DISABLED" then
		inCombat = true
	elseif event == "PLAYER_REGEN_ENABLED" then
		inCombat = false
	elseif event == "SPELLCAST_START" or event == "SPELLCAST_CHANNEL_START" then
		casting = true
	elseif event == "PLAYER_DEAD" then
		casting = false
	else
		casting = false
	end
end)

-- ------------------------------------------------------------
-- /sade
-- ------------------------------------------------------------

local function OnOff(v) return v and "on" or "off" end
local KEEP_TEXT = {
	character = "the minimap with its frame and the portrait panel (health, mana, XP, weapons, armor, ammo)",
	frame = "the minimap with its frame and buttons",
	map = "only the square minimap",
}

SLASH_SADEEKRAN1 = "/sade"
SLASH_SADEEKRAN2 = "/sadeekran"
SlashCmdList["SADEEKRAN"] = function(msg)
	if not DB then return end
	local rawmsg = msg or ""
	msg = string.lower(rawmsg)
	local _, _, cmd, rest = string.find(msg, "^%s*(%S*)%s*(.-)%s*$")
	local num = tonumber(rest)
	if cmd == "on" then
		DB.enabled = true
		Print("on.")
	elseif cmd == "off" then
		DB.enabled = false
		Print("off: the interface always stays visible.")
	elseif cmd == "show" then
		SadeEkran_TogglePeek()
		Print(peek and "showing the interface until you use /sade show again." or "back to normal.")
	elseif cmd == "alpha" and num and num >= 0 and num <= 1 then
		DB.fadedAlpha = num
		Print("faded interface alpha: " .. num)
	elseif cmd == "delay" and num and num >= 0 and num <= 60 then
		DB.delay = num
		Print("fades out " .. num .. " seconds after you are done.")
	elseif cmd == "target" and (rest == "any" or rest == "hostile" or rest == "none") then
		DB.target = rest
		Print("target that brings the interface back: " .. rest)
	elseif cmd == "health" and num and num >= 0 and num <= 100 then
		DB.health = num
		Print("shows below " .. num .. "% health" .. (num == 0 and " (never)" or ""))
	elseif cmd == "key" and (rest == "alt" or rest == "ctrl" or rest == "shift" or rest == "none") then
		DB.modifier = string.upper(rest)
		Print("hold key: " .. rest)
	elseif cmd == "buffs" and (rest == "on" or rest == "off") then
		DB.buffs = rest == "on"
		Print("fade buffs: " .. rest .. ". Takes effect after /reload.")
	elseif cmd == "targetframe" and (rest == "on" or rest == "off") then
		DB.targetFrame = rest == "on"
		Print("fade the target frame: " .. rest .. ". Takes effect after /reload.")
	elseif (cmd == "mapframe" or cmd == "minimapbuttons") and (rest == "on" or rest == "off") then
		DB.keep = (rest == "on") and "frame" or "map"
		Print("stays visible: " .. KEEP_TEXT[DB.keep] .. ". Takes effect after /reload.")
	elseif cmd == "keep" and KEEP_TEXT[rest] then
		DB.keep = rest
		Print("stays visible: " .. KEEP_TEXT[rest] .. ". Takes effect after /reload.")
	elseif cmd == "keep" and rest == "" then
		-- keep the piece under the mouse visible
		local f = GetMouseFocus and GetMouseFocus()
		local name = f and f.GetName and f:GetName()
		if not name or NEVER[name] then
			Print("point at a named piece of the interface with the mouse, then type /sade keep")
		else
			DB.kept[name] = true
			DB.extra[name] = nil
			Print(name .. " will stay visible after /reload. (/sade remove " .. name .. " to undo)")
		end
	elseif cmd == "add" then
		-- /sade add <FrameName>, or point at something with the mouse and type /sade add
		local name = rest ~= "" and rest or nil
		local f
		if name then
			-- frame names are case-sensitive: take the name as typed
			local _, _, typed = string.find(rawmsg, "^%s*%S+%s+(%S+)")
			name = typed
			f = getglobal(name)
		else
			f = GetMouseFocus and GetMouseFocus()
			name = f and f.GetName and f:GetName()
		end
		if not f or not name or NEVER[name] or IsPin(name) then
			Print("nothing to add. Point at a named piece of the interface with the mouse, or give its name.")
		elseif wrapped[f] then
			Print(name .. " already fades.")
		else
			DB.extra[name] = true
			DB.kept[name] = nil
			Wrap(f)
			AddHover(f)
			Print(name .. " will fade too. (/sade remove " .. name .. " to undo)")
		end
	elseif cmd == "remove" and rest ~= "" then
		local _, _, typed = string.find(rawmsg, "^%s*%S+%s+(%S+)")
		if typed and DB.extra[typed] then
			DB.extra[typed] = nil
			Print(typed .. " is off your fade list. Takes effect after /reload.")
		elseif typed and DB.kept[typed] then
			DB.kept[typed] = nil
			Print(typed .. " is off your keep list. Takes effect after /reload.")
		else
			Print("not in your lists.")
			local n
			for n in pairs(DB.extra) do Print("  fades too: " .. n) end
			for n in pairs(DB.kept) do Print("  stays: " .. n) end
		end
	elseif cmd == "why" then
		local now = GetTime()
		if not DB.enabled then
			Print("off: the interface always stays visible (/sade on).")
			return
		end
		if wantedNow then
			Print("the interface is shown: " .. (lastWhy or "?") .. ".")
		elseif goal == 1 then
			local left = math.max(0, DB.delay - (now - lastWanted))
			Print(string.format("the interface fades in %.0f s (it was shown because %s).", left, lastWhy or "it was just loaded"))
		elseif factor > DB.fadedAlpha + 0.01 then
			Print("the interface is fading out (it was shown because " .. (lastWhy or "?") .. ").")
		else
			Print("the interface is faded. Nothing wants it now.")
		end
		if DB.reveal then
			Print("pet frame: " .. (gWhy.pet and ("shown, " .. gWhy.pet) or "follows the interface"))
			if gWhy.buffs then
				Print(string.format("buff icons: shown %.0f s more, %s.", buffsUntil - now, gWhy.buffs))
			else
				Print("buff icons: follow the interface")
			end
			Print("quest tracker: " .. (qGoal == 1 and ("shown, " .. (qWhy or "?")) or "faded"))
		else
			Print("smart reveals are off (/sade reveal on).")
		end
	elseif cmd == "reveal" and (rest == "on" or rest == "off") then
		DB.reveal = rest == "on"
		Print("smart reveals (pet frame, new buffs, quest progress): " .. rest)
	elseif cmd == "pethealth" and num and num >= 0 and num <= 100 then
		DB.petHealth = num
		Print("pet frame shows below " .. num .. "% pet health" .. (num == 0 and " (never)" or ""))
	elseif cmd == "list" then
		Print(getn(objects) .. " pieces fade:")
		local names, i = {}, nil
		for i = 1, getn(objects) do
			local n = objects[i].GetName and objects[i]:GetName()
			tinsert(names, n or "(unnamed)")
		end
		Print(table.concat(names, ", "))
	else
		Print("on " .. OnOff(DB.enabled) .. ", faded alpha " .. DB.fadedAlpha .. ", delay " .. DB.delay
			.. "s, target " .. DB.target .. ", health " .. DB.health .. "%, key " .. string.lower(DB.modifier))
		Print("/sade on | off | show | alpha 0-1 | delay <sec> | target any|hostile|none | health <0-100>")
		Print("stays visible: " .. KEEP_TEXT[DB.keep] .. "  (/sade keep character|frame|map)")
		Print("/sade key alt|ctrl|shift|none | buffs on|off | targetframe on|off | list")
		Print("smart reveals " .. OnOff(DB.reveal) .. ", pet health " .. DB.petHealth .. "%: /sade reveal on|off | pethealth <0-100> | why")
		Print("point with the mouse, then: /sade add (fade it too) | /sade keep (keep it visible) | /sade remove <name>")
	end
end
