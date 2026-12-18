--[[
    Looking Glass 1.1.2

    A character screen for an RPG-minded install. Press C and:
    - the interface steps aside (as on a flight with Cinematic Travel) and the camera turns round to
      your face and comes nearer (RPG Camera's mirror; without it, the game only turns the camera
      round): your real character, in the world, stands right of the middle of the screen;
    - on the left half, a book window like the other books of this install (Folio: the dark metal
      frame with your face in the gold ring, a torn parchment page on dark stone, ink lettering, the
      tabs hanging under it): your name, your gear, and every figure at once, the attributes drawn
      as a five-pointed chart; the right half is left free for your bags, so you can change clothes
      with the screen open (drag an item onto a slot, or right-click it in a bag);
    - the figures are the game's own (the same numbers as Blizzard's character window, the crit
      chance of the spellbook's Attack, dodge, parry and block where the game gives them); what the
      game does not give is only added up from your gear's own lines, and said so: nothing is
      estimated;
    - Character, Pet and Honor pages; Esc, C again, moving, a fight, a flight or talking to someone
      closes it, and the camera you had comes back whole.

    1.1: the window is sized to the left half of the screen whatever the interface scale (1.0 kept
    its own size, which a small interface scale made tiny).

    Blizzard's character window stays a command away: /lg classic.

    Files: Core.lua (opening, the window, the interface stepping aside, the camera), Paper.lua (ink,
    headings, rows of figures), Chart.lua (the attributes' chart), Gear.lua (the slots), Stats.lua
    (the figures and the pages).

    Written for World of Warcraft 1.12.1 (Lua 5.0).
--]]

LookingGlass = LookingGlass or {}
local LG = LookingGlass
LG.VERSION = "1.1.2"
local F = Folio

local getn, tinsert = table.getn, table.insert
local mmin, mmax, mabs, mfloor = math.min, math.max, math.abs, math.floor

LG.FONT = F.FONT
LG.TITLE_FONT = F.MORPH
LG.W = 840          -- the window's width (its own units)
LG.H = 910          -- and its height
LG.CW = 728         -- the page's writing width
LG.GOLD = F.GOLD
-- ink on the parchment (the same as the Journal's and the Ledger's)
LG.INK = { 0.10, 0.07, 0.03 }         -- figures
LG.INK_TITLE = { 0.22, 0.12, 0.03 }   -- names, headings (Morpheus)
LG.INK_LABEL = { 0.24, 0.16, 0.07 }   -- what a figure is
LG.INK_META = { 0.33, 0.22, 0.10 }    -- small lines
LG.INK_FADED = { 0.46, 0.38, 0.26 }   -- an empty slot
LG.GREEN = { 0.05, 0.42, 0.00 }       -- a buff, an enchantment, a guild
LG.RED = { 0.62, 0.07, 0.03 }         -- a debuff, a broken item
-- an item's quality, deepened so it reads on paper (the hue kept)
LG.QUALITY = { [0] = { 0.36, 0.34, 0.31 }, [1] = { 0.16, 0.11, 0.05 }, [2] = { 0.07, 0.44, 0.00 },
	[3] = { 0.00, 0.28, 0.62 }, [4] = { 0.42, 0.10, 0.62 }, [5] = { 0.70, 0.32, 0.00 }, [6] = { 0.48, 0.36, 0.08 } }

local DEFAULTS = { classic = false, keepUI = false, scale = 1 }
local DB_V = 2   -- 1.1.1: the size is a share of the window's fit to the left half

function LG.Settings()
	if type(LookingGlassDB) ~= "table" then LookingGlassDB = {} end
	-- 1.1.1: a size kept from before (1.0's Ctrl + wheel, which scaled a smaller panel of another
	-- size) made the 1.1 window smaller than the left half (yours: four steps down, 0.8); it starts
	-- again at the fit, once
	if (LookingGlassDB.v or 1) < DB_V then
		LookingGlassDB.scale = 1
		LookingGlassDB.v = DB_V
	end
	local k, v
	for k, v in pairs(DEFAULTS) do
		if LookingGlassDB[k] == nil then LookingGlassDB[k] = v end
	end
	return LookingGlassDB
end

function LG.Print(msg)
	DEFAULT_CHAT_FRAME:AddMessage("|cffd8c08aLooking Glass:|r " .. msg)
end

local isOpen = false
function LG.IsOpen() return isOpen end

-- ------------------------------------------------------------
-- the frames: an invisible frame over the whole screen (it takes no mouse: the world and your bags
-- stay clickable), and on its left the book window
-- ------------------------------------------------------------

local root = CreateFrame("Frame", "LookingGlassFrame", UIParent)
root:SetAllPoints(UIParent)
root:SetFrameStrata("HIGH")
root:EnableMouse(false)
root:Hide()
tinsert(UISpecialFrames, "LookingGlassFrame")   -- Esc closes it
LG.root = root

-- 1.1: Folio's window, as the Journal's: dark metal, your face in the gold ring, the page's name on
-- the title bar, a red close button; inside, dark stone and a torn parchment page
local panel = CreateFrame("Frame", "LookingGlassPanel", root)
panel:SetWidth(LG.W)
panel:SetHeight(LG.H)
panel:SetFrameStrata("HIGH")
panel:EnableMouse(true)        -- a click on the window does not walk you into the world
panel:EnableMouseWheel(true)
F.Dress(panel, { width = LG.W, title = "Character", body = "rock" })
panel.close:SetScript("OnClick", function() LG.Close() end)
LG.panel = panel

local paper = panel:CreateTexture(nil, "BORDER")
paper:SetTexture(F.TEX .. "parchment")
paper:SetTexCoord(0, 300 / 512, 0, 408 / 512)
paper:SetPoint("TOPLEFT", panel, "TOPLEFT", 14, -30)
paper:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -14, 12)

-- the writing on the page: the pages (Stats.lua) are laid out in it
local content = CreateFrame("Frame", "LookingGlassContent", panel)
content:SetWidth(LG.CW)
content:SetHeight(800)
content:SetPoint("TOPLEFT", panel, "TOPLEFT", 56, -64)
LG.content = content

-- your face in the ring (as Blizzard's character window has it)
function LG.Portrait()
	local p = panel.portrait
	if not p then return end
	p:SetWidth(45)
	p:SetHeight(45)
	if SetPortraitTexture then SetPortraitTexture(p, "player") end
	p:SetTexCoord(0, 1, 0, 1)
end

-- 1.1: the window fills the left half of the screen, whatever the interface scale: as tall as the
-- screen allows, no wider than its half (the frame's corners and the tabs under it included), times
-- your own choice (Ctrl + mouse wheel over the window, or /lg scale).
-- 1.1.1: never taller than the screen: on a wide screen the fit is already the largest (a choice
-- above it is brought back to it, so the wheel turned back makes it smaller at once); on a narrow
-- one it may grow past the middle.
-- 1.1.2: the screen's size in the window's units. In 1.12 UIParent:GetWidth() and GetHeight() give
-- the screen before the interface scale (768 tall), not in UIParent's own units: divided by
-- UIParent's scale (the interface scale) they are (pfQuest reads its "virtual screen" the same
-- way). 1.1 and 1.1.1 used them as they were: with an interface scale of 0.64 the window came out
-- at 0.64 of its size (your screenshots: 1.1 at its largest, 1.3, and 1.1.1 at 1.0).
function LG.Screen()
	local ui = UIParent:GetScale() or 1
	if ui <= 0 then ui = 1 end
	return (UIParent:GetWidth() or 1024) / ui, (UIParent:GetHeight() or 768) / ui
end

function LG.Layout()
	local db = LG.Settings()
	local sw, sh = LG.Screen()
	local hfit = (sh - 84) / LG.H
	local wfit = (sw / 2 - 34) / LG.W
	local fit = mmin(hfit, wfit)
	if (db.scale or 1) > hfit / fit then db.scale = hfit / fit end
	local s = (db.scale or 1) * fit
	panel:SetScale(s)
	panel:ClearAllPoints()
	panel:SetPoint("TOPLEFT", root, "TOPLEFT", 26 / s, -28 / s)
end

panel:SetScript("OnMouseWheel", function()
	if not IsControlKeyDown() then return end
	local db = LG.Settings()
	db.scale = mmax(0.7, mmin(1.3, (db.scale or 1) + (arg1 > 0 and 0.05 or -0.05)))
	LG.Layout()
end)

-- ------------------------------------------------------------
-- the interface steps aside
-- ------------------------------------------------------------
-- What is on screen when the screen opens is hidden, and shown again when it closes. Your bags,
-- tooltips, confirmations (a bind-on-equip warning, an invite) and the error line are never
-- hidden: they are what you need with the screen open. A hidden piece stays hidden even if its
-- addon shows it meanwhile (WIIIUI's bars on a level, a quest tracker's update); when it closes it
-- comes back only if its addon still wants it (one it hid itself meanwhile stays hidden).
-- (The way Cinematic Travel hides the interface on a flight, as a scene: WIIIUI_SceneUp knows it.)

local KEEP = {
	WorldFrame = true, UIErrorsFrame = true, GameTooltip = true, ItemRefTooltip = true,
	ShoppingTooltip1 = true, ShoppingTooltip2 = true,
	StaticPopup1 = true, StaticPopup2 = true, StaticPopup3 = true, StaticPopup4 = true,
	DropDownList1 = true, DropDownList2 = true, DropDownList3 = true,
	StackSplitFrame = true, DressUpFrame = true, LootFrame = true, CinematicFrame = true, MovieFrame = true,
	ZoneTextFrame = true, SubZoneTextFrame = true, ColorPickerFrame = true,
}
-- windows of NPCs: hidden, the game ends the talk; they are not shown again
local NO_RESTORE = {
	GossipFrame = true, QuestFrame = true, MerchantFrame = true, TaxiFrame = true, BankFrame = true,
	MailFrame = true, OpenMailFrame = true, TradeFrame = true, TabardFrame = true,
	GuildRegistrarFrame = true, PetitionFrame = true, ItemTextFrame = true, PetStableFrame = true,
	ClassTrainerFrame = true, AuctionFrame = true, BattlefieldFrame = true, CharacterFrame = true,
}

local hidden = {}     -- records, in the order hidden
local hiddenSet = {}  -- frame -> record
local faded = {}      -- frames made see-through instead (AI_VoiceOver's: hiding those can crash)
local busy = false    -- we are hiding: the Show/Hide that causes is ours

local function Keep(frame)
	if frame == root then return true end
	local name = frame.GetName and frame:GetName()
	if name then
		if KEEP[name] then return true end
		if string.find(name, "^ContainerFrame%d+$") then return true end
		if string.find(name, "^LookingGlass") then return true end
	end
	-- a frame that draws nothing and only ticks (WIIIUI's timers): hidden, it would stop
	if frame.GetScript and frame:GetScript("OnUpdate") then
		local regions = frame.GetRegions and frame:GetRegions()
		local kids = frame.GetChildren and frame:GetChildren()
		local w, h = frame:GetWidth(), frame:GetHeight()
		if not regions and not kids and ((not w or w == 0) or (not h or h == 0)) then return true end
	end
	return false
end

local function Track(frame)
	if hiddenSet[frame] then return end
	local rec = { frame = frame, want = true, active = true, show = frame.Show, hide = frame.Hide,
		rawShow = rawget(frame, "Show"), rawHide = rawget(frame, "Hide") }
	rec.showWrap = function(self)
		if rec.active then
			if not busy then rec.want = true end
			return
		end
		return rec.show(self)
	end
	rec.hideWrap = function(self)
		if rec.active and not busy then rec.want = false end
		return rec.hide(self)
	end
	frame.Show = rec.showWrap
	frame.Hide = rec.hideWrap
	hiddenSet[frame] = rec
	pcall(rec.hide, frame)
	-- an addon that keeps its frame on screen whatever is asked: left alone
	if frame.IsShown and frame:IsShown() then
		rec.active = false
		if rawget(frame, "Show") == rec.showWrap then frame.Show = rec.rawShow end
		if rawget(frame, "Hide") == rec.hideWrap then frame.Hide = rec.rawHide end
		hiddenSet[frame] = nil
		return
	end
	tinsert(hidden, rec)
end

local function Untrack(rec)
	rec.active = false
	local f = rec.frame
	if rawget(f, "Show") == rec.showWrap then f.Show = rec.rawShow end
	if rawget(f, "Hide") == rec.hideWrap then f.Hide = rec.rawHide end
	hiddenSet[f] = nil
end

function LG.HideUI()
	local list = {}
	local kids = { UIParent:GetChildren() }
	local i
	for i = 1, getn(kids) do
		local f = kids[i]
		if f:IsVisible() and not hiddenSet[f] and not Keep(f) then tinsert(list, f) end
	end
	-- textures WIIIUI puts straight on UIParent
	if UIParent.GetRegions then
		local regions = { UIParent:GetRegions() }
		for i = 1, getn(regions) do
			local r = regions[i]
			if r and r.IsVisible and r:IsVisible() and not hiddenSet[r] then tinsert(list, r) end
		end
	end
	busy = true
	for i = 1, getn(list) do
		local f = list[i]
		local name = string.lower((f.GetName and f:GetName()) or "")
		if string.find(name, "voiceover") then
			if not faded[f] then
				faded[f] = f:GetAlpha()
				f:SetAlpha(0)
			end
		else
			pcall(Track, f)
		end
	end
	busy = false
end

function LG.RestoreUI()
	busy = true
	local i
	for i = 1, getn(hidden) do
		local rec = hidden[i]
		Untrack(rec)
		local name = rec.frame.GetName and rec.frame:GetName()
		if rec.want and not (name and NO_RESTORE[name]) then pcall(rec.show, rec.frame) end
	end
	busy = false
	hidden = {}
	local f, a
	for f, a in pairs(faded) do pcall(f.SetAlpha, f, a) end
	faded = {}
end

-- ------------------------------------------------------------
-- the camera
-- ------------------------------------------------------------
-- RPG Camera 1.25 turns the camera to your face, brings it in and puts you right of the middle,
-- and gives your camera back whole when the screen closes. Without it (or with its mirror off)
-- the game's own turn round is used, and undone when the screen closes.

local camByRPG, flipped = false, false

local function Camera(on)
	if on then
		camByRPG = type(RPGCamera_Mirror) == "function" and RPGCamera_Mirror(true) and true or false
		if not camByRPG and FlipCameraYaw then
			FlipCameraYaw(180)
			flipped = true
		end
	else
		if camByRPG and type(RPGCamera_Mirror) == "function" then RPGCamera_Mirror(false) end
		if flipped and FlipCameraYaw then FlipCameraYaw(180) end
		camByRPG, flipped = false, false
	end
end

-- ------------------------------------------------------------
-- opening and closing
-- ------------------------------------------------------------

local startX, startY, startMove   -- where you stood when it opened, and how far counts as moving
local closing = false

-- another scene that hides the interface (ImmersiveDialogUI's conversation, Cinematic Travel's
-- flight or camp fire, Alt+Z): what Looking Glass hid is given back only once it is over, so it does
-- not come up in the middle of it (that scene did not see it, and would not hide it)
local function SceneUp()
	if not UIParent:IsVisible() then return true end
	if DGossipFrame and DGossipFrame:IsVisible() then return true end
	if DQuestFrame and DQuestFrame:IsVisible() then return true end
	if TravelEscCatcher and TravelEscCatcher:IsShown() then return true end
	return false
end
local waiter = CreateFrame("Frame")   -- no parent: a scene never hides it
waiter:Hide()
waiter:SetScript("OnUpdate", function()
	if SceneUp() then return end
	this:Hide()
	if not isOpen then LG.RestoreUI() end
end)

function LG.Open(page)
	if page then LG.page = page end
	if isOpen then
		if LG.ShowPage then LG.ShowPage() end
		return
	end
	if UnitOnTaxi and UnitOnTaxi("player") then return end
	if not UIParent:IsVisible() then return end   -- the interface hidden (Alt+Z): nothing to show it on
	if UnitAffectingCombat("player") then
		LG.Print("not in a fight.")
		return
	end
	isOpen = true
	startX, startY, startMove = LG.Where()
	root:Show()
	if not LG.Settings().keepUI then LG.HideUI() end
	Camera(true)
	LG.Layout()
	if LG.ShowPage then LG.ShowPage() end
	PlaySound("igCharacterInfoOpen")
end

-- later: someone else hid the screen (Esc, a conversation, a flight): the interface comes back
-- once their scene is over, at the earliest the next frame
function LG.Close(later)
	if not isOpen or closing then return end
	closing = true
	isOpen = false
	Camera(false)
	if later or SceneUp() then waiter:Show() else LG.RestoreUI() end
	if root:IsShown() then root:Hide() end
	closing = false
	PlaySound("igCharacterInfoClose")
end

function LG.Toggle(page)
	if isOpen and (not page or page == LG.page) then LG.Close() else LG.Open(page) end
end

-- Esc (the game closes UISpecialFrames), Alt+Z, the world map, another addon's scene: it closed
root:SetScript("OnHide", function() LG.Close(true) end)
-- shown again by a scene that hid it and gives back what it hid (ImmersiveDialogUI does): not open
root:SetScript("OnShow", function() if not isOpen then this:Hide() end end)

-- ImmersiveDialogUI hides the interface for a conversation: Looking Glass gives back what it hid
-- first, so the conversation hides (and later gives back) all of it
local function Before(name)
	local orig = getglobal(name)
	if type(orig) ~= "function" then return end
	setglobal(name, function(a1, a2, a3)
		if isOpen then LG.Close() end
		return orig(a1, a2, a3)
	end)
end
Before("HideAllFramesExceptDGossip")
Before("HideAllFramesExceptDQuest")

-- moving closes it (your camera is turned round to your face); so do a flight, a fight, death,
-- a loading screen, and talking to someone (their window takes the screen)
local CLOSE_ON = { "PLAYER_REGEN_DISABLED", "PLAYER_ENTERING_WORLD", "PLAYER_DEAD", "GOSSIP_SHOW",
	"QUEST_GREETING", "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE", "MERCHANT_SHOW", "TRAINER_SHOW",
	"TAXIMAP_OPENED", "BANKFRAME_OPENED", "MAIL_SHOW", "AUCTION_HOUSE_SHOW", "TRADE_SHOW", "CINEMATIC_START" }
local closer = CreateFrame("Frame")
local i
for i = 1, getn(CLOSE_ON) do closer:RegisterEvent(CLOSE_ON[i]) end
closer:SetScript("OnEvent", function()
	if isOpen then LG.Close() end
end)

-- 1.0.1: moving is seen from where you stand, not from the movement keys. The keys' functions
-- (MoveForwardStart, Jump ...) are the game's protected ones: wrapped by an addon, pressing W ended
-- in "LookingGlass has been blocked from an action only available to the Blizzard UI" and you did
-- not walk. Where you stand: SuperWoW's UnitPosition (yards); without it, your place on the map
-- (as the map was last set: Looking Glass never moves the map, which makes WIIIUI lay its bars out).
function LG.Where()
	if UnitPosition then
		local x, y = UnitPosition("player")
		if x and y then return x, y, 0.5 end
	end
	if GetPlayerMapPosition then
		local x, y = GetPlayerMapPosition("player")
		if x and y and (x > 0 or y > 0) then return x, y, 0.0004 end
	end
	return nil
end

local watch = 0
root:SetScript("OnUpdate", function()
	watch = watch + (arg1 or 0)
	if watch < 0.1 then return end
	watch = 0
	if UnitOnTaxi and UnitOnTaxi("player") then LG.Close() return end
	if not startX then
		startX, startY, startMove = LG.Where()
		return
	end
	local x, y, d = LG.Where()
	if x and d == startMove and (mabs(x - startX) > d or mabs(y - startY) > d) then LG.Close() end
end)

-- ------------------------------------------------------------
-- C, and the character window's other keys
-- ------------------------------------------------------------
-- ToggleCharacter is what C (and Blizzard's micro button, and WIIIUI's) calls. Artisan's Ledger
-- takes its Skills and Reputation tabs (it loads first: OptionalDeps); Looking Glass the
-- Character, Pet and Honor ones. /lg classic gives them back to Blizzard's window.

local PAGES = { PaperDollFrame = "char", PetPaperDollFrame = "pet", HonorFrame = "honor" }
local origToggle = ToggleCharacter
ToggleCharacter = function(tab)
	local page = PAGES[tab or ""]
	if page and not LG.Settings().classic then
		if page == "pet" and not HasPetUI() then return end
		if CharacterFrame and CharacterFrame:IsVisible() then HideUIPanel(CharacterFrame) end
		LG.Toggle(page)
		return
	end
	return origToggle(tab)
end

BINDING_HEADER_LOOKINGGLASS = "Looking Glass"
BINDING_NAME_LOOKINGGLASS_TOGGLE = "Open / close the character screen"

function LookingGlass_Key()
	LG.Toggle("char")
end

-- ------------------------------------------------------------
-- /lg
-- ------------------------------------------------------------

SLASH_LOOKINGGLASS1 = "/lg"
SLASH_LOOKINGGLASS2 = "/lookingglass"
SlashCmdList["LOOKINGGLASS"] = function(msg)
	local db = LG.Settings()
	local _, _, cmd, rest = string.find(string.lower(msg or ""), "^%s*(%S*)%s*(.-)%s*$")
	if cmd == "" or cmd == "char" or cmd == "character" then
		LG.Toggle("char")
	elseif cmd == "pet" then
		if HasPetUI() then LG.Toggle("pet") else LG.Print("you have no companion with you.") end
	elseif cmd == "honor" then
		LG.Toggle("honor")
	elseif cmd == "classic" then
		db.classic = not db.classic
		if db.classic and isOpen then LG.Close() end
		LG.Print(db.classic and "C opens Blizzard's character window again (/lg still opens this screen)."
			or "C opens this screen again.")
	elseif cmd == "ui" then
		db.keepUI = not db.keepUI
		LG.Print(db.keepUI and "the interface stays on screen when it opens."
			or "the interface steps aside when it opens.")
	elseif cmd == "scale" and tonumber(rest) then
		db.scale = mmax(0.7, mmin(1.3, tonumber(rest)))
		LG.Layout()
		LG.Print(string.format("size %.2f.", db.scale))
	elseif cmd == "reset" then
		db.scale = 1
		LG.Layout()
		LG.Print("size back to the first.")
	else
		LG.Print("/lg (or C) the character screen | /lg pet | /lg honor | /lg classic: C for Blizzard's window"
			.. " | /lg ui: keep the interface on screen | /lg scale <0.7-1.3> (or Ctrl + mouse wheel) | /lg reset")
	end
end
