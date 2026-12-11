local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_LEVEL_UP")

print = function(msg) if msg then DEFAULT_CHAT_FRAME:AddMessage(msg) end end

newLevelFrame = CreateFrame("Frame", nil, UIParent)
newLevelFrameTexture = newLevelFrame:CreateTexture(nil, "BACKGROUND")

-- 1.3: while Cinematic Travel's or ImmersiveDialogUI's black bands are up (a quest turned in in a
-- dialog is the usual level-up), the frame is drawn above them (DIALOG), else BACKGROUND as before
local function BandsUp()
    if TravelTopBlackBar and TravelTopBlackBar:IsVisible() then return true end
    if DQuestTopBlackBar and DQuestTopBlackBar:IsVisible() then return true end
    return false
end

function showNewLevelFrame(level)
    if newLevelFrame.footer then
        newLevelFrame:SetFrameStrata(BandsUp() and "DIALOG" or "BACKGROUND")
        newLevelFrame.footer:SetText(string.format(NEW_LEVEL_NUM_STR, tonumber(level) or 0))
        if not newLevelFrame:IsVisible() or newLevelFrame:GetAlpha() < 0.1 then
            newLevelFrame:Show()
            UIFrameFadeIn(newLevelFrame, 2, 0, 1)
            newLevelFrame.timeShown = 0
            newLevelFrame:SetScript("OnUpdate", function(self, elapsed)
				local elapsed = arg1 or 0
                newLevelFrame.timeShown = newLevelFrame.timeShown + elapsed
                if newLevelFrame.timeShown >= 5 then
                    UIFrameFadeOut(newLevelFrame, 2, 1, 0)
                    -- hide when faded out, instead of staying shown at alpha 0
                    if newLevelFrame.fadeInfo then
                        newLevelFrame.fadeInfo.finishedFunc = function() newLevelFrame:Hide() end
                    end
                    newLevelFrame:SetScript("OnUpdate", nil)
                end
            end)
        end
    end
end

f:SetScript("OnEvent", function()
    if event == "PLAYER_LOGIN" then
        -- setup new frame
        newLevelFrame:SetFrameStrata("BACKGROUND")
        newLevelFrame:SetWidth(400)
        newLevelFrame:SetHeight(200)
        newLevelFrame:SetPoint("TOP", 0, -128)
        -- setup texture
        newLevelFrameTexture:SetTexture("Interface\\AddOns\\NewLevelFrame\\newlevel_frame")
        newLevelFrameTexture:SetAllPoints(newLevelFrame)
        -- setup header text
        newLevelFrame.header = newLevelFrame:CreateFontString(nil, "ARTWORK")
        newLevelFrame.header:SetFont("Fonts\\FRIZQT__.TTF", 18)
        newLevelFrame.header:SetPoint("CENTER", 0, 20)
        newLevelFrame.header:SetText(REACHED_LEVEL_STR)
        -- setup footer text
        newLevelFrame.footer = newLevelFrame:CreateFontString(nil, "ARTWORK")
        newLevelFrame.footer:SetFont("Fonts\\FRIZQT__.TTF", 30)
        newLevelFrame.footer:SetPoint("CENTER", 0, -20)
        newLevelFrame.footer:SetTextColor(207 / 255, 191 / 255, 20 / 255, 1)
        -- hide frame at startup
        newLevelFrame:Hide()
    elseif event == "PLAYER_LEVEL_UP" then
        newLevelFrame.footer:SetText("")
        showNewLevelFrame(arg1)
    end
end)

SLASH_LEVELFRAME1 = "/lvltest"

local function TestLevelFrame(msg, editbox)
    if newLevelFrame.footer then
        newLevelFrame.footer:SetText("")
        showNewLevelFrame(UnitLevel("player"))
    end
end

SlashCmdList["LEVELFRAME"] = TestLevelFrame