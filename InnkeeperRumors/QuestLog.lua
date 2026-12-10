--[[
    Innkeeper Rumors - Blizzard's quest log

    Since 2.5 the L key opens the Quests tab of this addon's window (Window.lua), and
    Blizzard's quest log stays as it is. When it is opened anyway (/rumors classic, or with
    /rumors questlog), two small things are added to it:
    - under the quest text, where the next step is ("Next: ~120 yd ahead, left - Melenas"),
      turning with your character while the log is open;
    - "Track Quest" becomes "Pin to tracker" while the tracker of this addon is on.

    Written for World of Warcraft 1.12.1 (Lua 5.0).
--]]

local IR = InnkeeperRumors
if not IR or not IR.api then return end
local A = IR.api
local tgetn = table.getn

local function SelectedEntry()
    local sel = GetQuestLogSelection and GetQuestLogSelection()
    local log = IR.log
    if not sel or sel == 0 or not log then return nil end
    for i = 1, tgetn(log.list) do
        if log.list[i].index == sel then return log.list[i] end
    end
    return nil
end

local qlBase, qlShown
local function QuestHint(force)
    if not QuestLogObjectivesText or not IR.trackerHint or not qlBase then return end
    -- pfQuest rewrites this text every frame while it translates quests: leave it to pfQuest then
    local lang = pfQuest_config and pfQuest_config.translate
    if lang and pfDB and pfDB["quests"] and pfDB["quests"][lang] then return end
    local e = SelectedEntry()
    local text = qlBase
    if e and not e.failed then
        local where, what = IR.trackerHint(e)
        if where then
            text = qlBase .. "\n\n|cff5c3a1e" .. (e.complete and "Turn in: " or "Next: ") .. where
                .. (what and ("  -  " .. what) or "") .. "|r"
        end
    end
    if force or text ~= qlShown then
        qlShown = text
        QuestLogObjectivesText:SetText(text)
    end
end

local function TrackerOn()
    local t = A.GetDB().tracker
    return IR.trackerIsPinned and (type(t) ~= "table" or t.on ~= false)
end

local function PinIndicator()
    if not (QuestLogTrack and QuestLogTrackTitle and QuestLogTrackTracking) or not TrackerOn() then return end
    QuestLogTrackTitle:SetText("Pin to tracker")
    local e = SelectedEntry()
    if e and IR.trackerIsPinned(e.title) then
        QuestLogTrackTracking:SetVertexColor(0, 1, 0)
    else
        QuestLogTrackTracking:SetVertexColor(1, 0, 0)
    end
end

local hooked = false
local function HookQuestLog()
    if hooked or not QuestLogFrame then return end
    hooked = true

    if QuestLog_UpdateQuestDetails then
        local orig = QuestLog_UpdateQuestDetails
        QuestLog_UpdateQuestDetails = function(a1)
            local r = orig(a1)
            if QuestLogObjectivesText then
                qlBase = QuestLogObjectivesText:GetText()
                qlShown = qlBase
                QuestHint(true)
            end
            PinIndicator()
            return r
        end
    end
    if QuestWatch_Update then
        local orig = QuestWatch_Update
        QuestWatch_Update = function()
            local r = orig()
            PinIndicator()
            return r
        end
    end

    -- "Track Quest" pins the selected quest to the top of this addon's tracker
    if QuestLogTrack then
        local origUp = QuestLogTrack:GetScript("OnMouseUp")
        QuestLogTrack:SetScript("OnMouseUp", function()
            if not TrackerOn() then
                if origUp then origUp() end
                return
            end
            local e = SelectedEntry()
            if e then
                IR.trackerTogglePin(e.title)
                PlaySound("igMainMenuOptionCheckBoxOn")
                PinIndicator()
            end
        end)
        local origEnter = QuestLogTrack:GetScript("OnEnter")
        QuestLogTrack:SetScript("OnEnter", function()
            if not TrackerOn() then
                if origEnter then origEnter() end
                return
            end
            GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
            GameTooltip:SetText("Pin to tracker")
            GameTooltip:AddLine("Keeps the selected quest at the top of the quest tracker, "
                .. "wherever its work is. Click again to unpin.", 1, 1, 1, 1)
            GameTooltip:Show()
        end)
    end

    -- the hint turns with the character while the quest log is open
    local tick = CreateFrame("Frame", nil, QuestLogFrame)
    local t = 0
    tick:SetScript("OnUpdate", function()
        t = t + (arg1 or 0)
        if t < 0.25 then return end
        t = 0
        if QuestLogDetailScrollFrame and QuestLogDetailScrollFrame:IsVisible() then QuestHint() end
    end)
end

local basePin = IR.onPinChanged
IR.onPinChanged = function(title)
    if basePin then basePin(title) end
    PinIndicator()
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent", function()
    HookQuestLog()
    this:UnregisterEvent("PLAYER_ENTERING_WORLD")
end)
