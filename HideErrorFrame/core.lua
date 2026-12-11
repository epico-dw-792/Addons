-- HideErrorFrame (this setup, 1.1)
-- The red error lines in the middle of the screen ("Not enough rage", "Out of range", "Spell is not
-- ready yet" ...) and the lines other addons write there stay hidden, as before. Only quest progress
-- ("Wolf Pelt: 3/10", "Gnarlpine slain: 2/8", "... (Complete)", "... completed.") and discovered
-- places still show, in the game's own yellow line.
--   /hideerrors          what it does now
--   /hideerrors all      hide everything (the old way)
--   /hideerrors progress quest progress and discoveries show (the default)
-- 1.12: handlers get no arguments (this/event/arg1 are globals).

local frame = CreateFrame("Frame")
local ours = false
local PATTERNS

local function FormatToPattern(s)
	s = string.gsub(s, "([%.%(%)%+%-%*%?%[%]%^%$])", "%%%1")
	s = string.gsub(s, "%%s", "(.+)")
	s = string.gsub(s, "%%d", "%%d+")
	return "^" .. s .. "$"
end

local function Allowed(msg)
	if type(msg) ~= "string" then return false end
	if not PATTERNS then
		PATTERNS = {}
		local names = { "ERR_QUEST_ADD_KILL_SII", "ERR_QUEST_ADD_ITEM_SII", "ERR_QUEST_ADD_FOUND_SII",
			"ERR_QUEST_ADD_PLAYER_KILL_SII", "ERR_QUEST_OBJECTIVE_COMPLETE_S", "ERR_QUEST_UNKNOWN_COMPLETE",
			"ERR_QUEST_COMPLETE_S", "ERR_ZONE_EXPLORED", "ERR_ZONE_EXPLORED_XP" }
		local i
		for i = 1, table.getn(names) do
			local g = getglobal(names[i])
			if type(g) == "string" then table.insert(PATTERNS, FormatToPattern(g)) end
		end
	end
	local i
	for i = 1, table.getn(PATTERNS) do
		if string.find(msg, PATTERNS[i]) then return true end
	end
	return false
end

local function Setup()
	if not UIErrorsFrame then return end
	if HideErrorFrameDB.mode == "all" then
		UIErrorsFrame:Hide()
		return
	end
	-- the frame stays, but the game no longer writes its errors and notices there itself
	UIErrorsFrame:UnregisterEvent("UI_ERROR_MESSAGE")
	UIErrorsFrame:UnregisterEvent("UI_INFO_MESSAGE")
	UIErrorsFrame:UnregisterEvent("SYSMSG")
	-- other addons' lines (pfQuest, BMRecLevel, ModernSpellBook ...) stay hidden, as before
	if not frame.wrapped then
		frame.wrapped = true
		local orig = UIErrorsFrame.AddMessage
		UIErrorsFrame.AddMessage = function(self, a1, a2, a3, a4, a5, a6)
			if ours then return orig(self, a1, a2, a3, a4, a5, a6) end
		end
	end
	UIErrorsFrame:Show()
end

frame:RegisterEvent("VARIABLES_LOADED")
frame:RegisterEvent("UI_INFO_MESSAGE")
frame:SetScript("OnEvent", function()
	if event == "VARIABLES_LOADED" then
		if type(HideErrorFrameDB) ~= "table" then HideErrorFrameDB = {} end
		if HideErrorFrameDB.mode ~= "all" then HideErrorFrameDB.mode = "progress" end
		Setup()
	elseif event == "UI_INFO_MESSAGE" then
		if HideErrorFrameDB and HideErrorFrameDB.mode == "progress" and UIErrorsFrame and Allowed(arg1) then
			ours = true
			UIErrorsFrame:AddMessage(arg1, 1.0, 1.0, 0.0, 1.0)
			ours = false
		end
	end
end)

SLASH_HIDEERRORFRAME1 = "/hideerrors"
SlashCmdList["HIDEERRORFRAME"] = function(msg)
	if not HideErrorFrameDB then return end
	msg = string.lower(msg or "")
	if msg == "all" or msg == "progress" then
		HideErrorFrameDB.mode = msg
		Setup()
		if msg == "progress" and UIErrorsFrame then UIErrorsFrame:Show() end
	end
	DEFAULT_CHAT_FRAME:AddMessage("|cffd8c08aHideErrorFrame:|r " .. (HideErrorFrameDB.mode == "all"
		and "everything in the middle of the screen is hidden. /hideerrors progress lets quest progress through."
		or "errors hidden; quest progress and discovered places still show. /hideerrors all hides those too."))
end
