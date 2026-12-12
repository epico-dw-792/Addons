--[[ Ortala 1.1 (made for epico-dw-792)

  The pop-up windows of this setup open in the middle of the screen, whatever their scale.
  A window is anchored by its own centre to the centre of the screen, so a bigger or smaller
  scale (Ctrl + mouse wheel, an option, the UI scale) keeps it in the middle.

  It does not change the other addons: it watches the windows on the list, and when one
  opens it is centred at once and again on the next two frames (some addons put their
  window back where it was saved a moment after it opens). While a window is open you can
  still drag it; the next time it opens it is in the middle again.

  /ortala                list the windows and whether they are centred
  /ortala on | off       centre windows, or leave them where their addons put them
  /ortala <name> on|off  one window (e.g. /ortala AtlasFrame off)
  /ortala add            add the window under the mouse to the list
]]

Ortala_DB = nil -- saved; filled at VARIABLES_LOADED

-- the windows: frame name, what it is
local LIST = {
	{ "InnkeeperRumorsWindow", "quest log and rumors (Innkeeper Rumors)" },
	{ "InnkeeperRumorBoard", "old rumor board (Innkeeper Rumors)" },
	{ "AdventurersJournalFrame", "Adventurer's Journal" },
	{ "ArtisansLedgerWindow", "professions (Artisan's Ledger)" },
	{ "ModernSpellBookFrame", "spellbook (Modern Spellbook)" },
	{ "ModernTalentTreeFrame", "talents (Modern Spellbook)" },
	{ "ItemTextFrame", "books, letters and plaques" },
	{ "AtlasFrame", "Atlas" },
	{ "AtlasLootDefaultFrame", "AtlasLoot" },
	{ "pfQuestBrowser", "pfQuest database browser" },
	{ "pfQuestJournal", "pfQuest journal" },
	{ "pfQuestConfig", "pfQuest settings" },
	{ "AtlasOptionsFrame", "Atlas settings" },
	{ "AtlasLootOptionsFrame", "AtlasLoot settings" },
	{ "ComfyAtmosphereWindow", "Comfy Atmosphere" },
	{ "AdvancedSettingsGUI", "ShaguTweaks settings" },
	{ "WIIIUI_menu", "WIIIUI settings" },
	{ "MBFC", "Minimap Button Frame settings" },
	{ "BMRecLevelOptions", "BMRecLevel settings" },
	{ "xpsp3Frame", "UnitXP SP3 settings" },
}

local AGAIN = 2          -- frames after opening it is centred again

local DB
local watch = {}         -- name -> { frame, open, again }
local missing = 0        -- windows on the list not made yet (some are made only when first opened)

local f = CreateFrame("Frame", "OrtalaFrame")

local function Say(msg)
	DEFAULT_CHAT_FRAME:AddMessage("|cffd8c08aOrtala:|r " .. msg)
end

local function Wanted(name)
	return DB and DB.on and not DB.off[name]
end

local function Center(frame)
	frame:ClearAllPoints()
	frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
end

local function Names()
	local out, seen = {}, {}
	local i
	for i = 1, table.getn(LIST) do
		table.insert(out, LIST[i][1])
		seen[LIST[i][1]] = true
	end
	if DB then
		local name
		for name in pairs(DB.added) do
			if not seen[name] then table.insert(out, name) end
		end
	end
	return out
end

-- find windows made since the last look. A window found already open has just been made and
-- opened, so it counts as opening now.
local function Lookup()
	local names = Names()
	missing = 0
	local i
	for i = 1, table.getn(names) do
		local name = names[i]
		if not watch[name] then
			local frame = getglobal(name)
			if type(frame) == "table" and frame.IsVisible and frame.SetPoint then
				watch[name] = { frame = frame, open = false, again = 0 }
			else
				missing = missing + 1
			end
		end
	end
end

-- 1.1: a "scene" hides the windows with the rest of the interface and gives them back after it:
-- ImmersiveDialogUI's conversations and Cinematic Travel's flights hide them one by one, Alt+Z
-- hides UIParent. 1.0 took a window given back for a window opened and pulled it to the middle
-- again, even one you had dragged aside. Now Alt+Z changes nothing, and a window that a scene
-- hid comes back where it was; a window opened during a scene is still centred.
local function SceneUp()
	if DGossipFrame and DGossipFrame:IsVisible() then return true end
	if DQuestFrame and DQuestFrame:IsVisible() then return true end
	if TravelEscCatcher and TravelEscCatcher:IsShown() then return true end
	return false
end
local GRACE = 1          -- seconds after a scene that a window it hid may take to come back

f:SetScript("OnUpdate", function()
	if not DB or not DB.on then return end
	if not UIParent:IsVisible() then return end   -- Alt+Z: nothing opens or closes
	if missing > 0 then Lookup() end
	local scene = SceneUp()
	local now = GetTime()
	local name, w
	for name, w in pairs(watch) do
		local open = w.frame:IsVisible() and true or false
		if w.open and not open and scene then
			w.scene = now      -- hidden by the scene, not closed
		end
		if open and not w.open then
			if w.scene then
				w.scene = nil  -- given back after the scene: left where it was
			elseif Wanted(name) then
				Center(w.frame)
				w.again = AGAIN
			end
		elseif open and w.again > 0 then
			w.again = w.again - 1
			Center(w.frame)
		end
		if open then
			w.scene = nil
		elseif w.scene then
			if scene then
				w.scene = now
			elseif now - w.scene > GRACE then
				w.scene = nil  -- not given back: the next time it opens, it is centred
			end
		end
		w.open = open
	end
end)

f:RegisterEvent("VARIABLES_LOADED")
f:SetScript("OnEvent", function()
	if type(Ortala_DB) ~= "table" then Ortala_DB = {} end
	DB = Ortala_DB
	if DB.on == nil then DB.on = true end
	if type(DB.off) ~= "table" then DB.off = {} end
	if type(DB.added) ~= "table" then DB.added = {} end
	Lookup()
end)

-- the top window under the mouse (the child of UIParent that holds it)
local function WindowUnderMouse()
	local frame = GetMouseFocus and GetMouseFocus()
	local guard = 0
	while frame and frame.GetParent and frame:GetParent() and frame:GetParent() ~= UIParent and guard < 30 do
		frame = frame:GetParent()
		guard = guard + 1
	end
	if frame and frame ~= UIParent and frame ~= WorldFrame and frame.GetName then return frame:GetName() end
	return nil
end

SLASH_ORTALA1 = "/ortala"
SLASH_ORTALA2 = "/center"
SlashCmdList["ORTALA"] = function(msg)
	if not DB then return end
	msg = msg or ""
	local lower = string.lower(msg)
	if lower == "on" or lower == "off" then
		DB.on = (lower == "on")
		Say(DB.on and "pop-up windows open in the middle of the screen." or "off: windows open where their addons put them.")
		return
	end
	if lower == "add" then
		local name = WindowUnderMouse()
		if not name then
			Say("put the mouse over a window that has a name, then type /ortala add.")
			return
		end
		DB.added[name] = true
		DB.off[name] = nil
		Lookup()
		Say(name .. " is on the list: it opens in the middle from now on.")
		return
	end
	local _, _, name, state = string.find(msg, "^(%S+)%s+(%a+)$")
	if name and (string.lower(state) == "on" or string.lower(state) == "off") then
		DB.off[name] = (string.lower(state) == "off") or nil
		Say(name .. (DB.off[name] and ": left where its addon puts it." or ": opens in the middle."))
		return
	end
	Say(DB.on and "on. Windows that open in the middle:" or "off (/ortala on). The list:")
	local i
	for i = 1, table.getn(LIST) do
		local n = LIST[i][1]
		DEFAULT_CHAT_FRAME:AddMessage("  " .. (DB.off[n] and "|cff808080" or "|cffffffff") .. n .. "|r  "
			.. LIST[i][2] .. (DB.off[n] and " (off)" or ""))
	end
	local n
	for n in pairs(DB.added) do
		DEFAULT_CHAT_FRAME:AddMessage("  |cffffffff" .. n .. "|r  added by you" .. (DB.off[n] and " (off)" or ""))
	end
	Say("/ortala <name> on|off, /ortala add (the window under the mouse), /ortala on|off.")
end
