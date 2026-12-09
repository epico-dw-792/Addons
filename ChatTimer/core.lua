-- ChatTimer 1.1: how long chat lines stay on screen before they fade.
-- /chattime delay <seconds>   (saved for all characters)

local DEFAULT = 15
local MIN, MAX = 1, 3600

local function Print(msg)
	DEFAULT_CHAT_FRAME:AddMessage("|cffffd100ChatTimer:|r " .. msg)
end

local function Delay()
	local d = type(ChatTimerDB) == "table" and tonumber(ChatTimerDB.delay)
	if not d or d < MIN or d > MAX then d = DEFAULT end
	return d
end

local function Apply()
	local d = Delay()
	local i
	for i = 1, (NUM_CHAT_WINDOWS or 7) do
		local chatFrame = getglobal("ChatFrame" .. i)
		-- only if the frame really exists (crash guard)
		if chatFrame and chatFrame.SetTimeVisible then
			chatFrame:SetTimeVisible(d)
		end
	end
end

local f = CreateFrame("Frame")
f:RegisterEvent("VARIABLES_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
	if type(ChatTimerDB) ~= "table" then ChatTimerDB = {} end
	Apply()
end)

local function Help()
	Print("chat lines fade after " .. Delay() .. " seconds.")
	Print("/chattime delay <" .. MIN .. "-" .. MAX .. ">  - seconds before a line fades (example: /chattime delay 10)")
	Print("/chattime reset  - back to " .. DEFAULT .. " seconds")
end

SLASH_CHATTIMER1 = "/chattime"
SLASH_CHATTIMER2 = "/chattimer"
SlashCmdList["CHATTIMER"] = function(msg)
	if type(ChatTimerDB) ~= "table" then ChatTimerDB = {} end
	local _, _, cmd, rest = string.find(string.lower(msg or ""), "^%s*(%S*)%s*(.-)%s*$")
	-- "/chattime delay 10" and the short "/chattime 10" both work
	local n = tonumber(rest)
	if cmd ~= "delay" then n = tonumber(cmd) end
	if cmd == "delay" or n then
		if n and n >= MIN and n <= MAX then
			ChatTimerDB.delay = n
			Apply()
			Print("chat lines now fade after " .. n .. " seconds.")
		else
			Print("give a number of seconds from " .. MIN .. " to " .. MAX .. ", for example: /chattime delay 10")
		end
	elseif cmd == "reset" then
		ChatTimerDB.delay = nil
		Apply()
		Print("back to " .. DEFAULT .. " seconds.")
	else
		Help()
	end
end
