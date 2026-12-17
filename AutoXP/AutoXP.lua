-- AutoXP: sends ".xp 1.0" to the server once, two seconds after you enter the world.
-- 1.1: the frame is hidden while it has nothing to do, so OnUpdate runs only during those two seconds.
local f = CreateFrame("Frame")
local elapsedTime = 0
local sentThisSession = false

f:Hide()
f:RegisterEvent("PLAYER_ENTERING_WORLD")

f:SetScript("OnEvent", function()
    if event == "PLAYER_ENTERING_WORLD" and not sentThisSession then
        elapsedTime = 0
        f:Show()
    end
end)

f:SetScript("OnUpdate", function()
    elapsedTime = elapsedTime + arg1
    if elapsedTime >= 2.0 then
        sentThisSession = true
        f:Hide()
        SendChatMessage(".xp 1.0", "SAY")
    end
end)
