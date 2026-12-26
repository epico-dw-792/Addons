--[[
    Portrait Feedback 1.0

    The game writes what happens to you on your portrait: the damage you take, "Miss", "Dodge"...
    (WIIIUI moves that text onto its own portrait). This does two things more:

    - the target's portrait gets the same text: the damage it takes, its "Miss" and "Dodge" too,
      with the game's own look and timing; a critical hit (and a crushing blow) is written in red;
    - on your portrait, a blow that does not reach you (miss, dodge, parry, block, resist,
      absorb, immune, evade, deflect, reflect) is written in green instead of white.

    Everything else stays as the game draws it: ordinary hits white, spell damage yellow,
    healing green, mana blue, a critical hit half as large again.

    The target's text covers everything that hits the target, not only your own blows: your pet's
    and your party's too (the game tells only what happened to the unit, not who did it).
]]

local CRIT = { 1.0, 0.22, 0.16 }    -- a critical or crushing hit on the target
local SAFE = { 0.35, 1.0, 0.35 }    -- a blow that did not reach you

local AVOIDED = { MISS = true, DODGE = true, PARRY = true, BLOCK = true, RESIST = true, ABSORB = true,
	IMMUNE = true, EVADE = true, DEFLECT = true, REFLECT = true }

-- ----------------------------------------------------------------------------------------------
-- your portrait: the game's own text, coloured after the game has written it
-- ----------------------------------------------------------------------------------------------

local Original = CombatFeedback_OnCombatEvent
if Original then
	function CombatFeedback_OnCombatEvent(event, flags, amount, kind)
		Original(event, flags, amount, kind)
		local f = this
		if f and f == PlayerFrame and f.feedbackText then
			-- a "WOUND" of nothing is a blow fully absorbed, blocked or resisted, or a miss
			if AVOIDED[event] or (event == "WOUND" and amount == 0) then
				f.feedbackText:SetTextColor(SAFE[1], SAFE[2], SAFE[3])
			end
		end
	end
end

-- ----------------------------------------------------------------------------------------------
-- the target's portrait
-- ----------------------------------------------------------------------------------------------

if TargetFrame and TargetPortrait and Original then
	local f = CreateFrame("Frame", "PortraitFeedbackTarget", TargetFrame)
	f:SetAllPoints(TargetFrame)
	-- above the frame's border (drawn by TargetFrameTextureFrame), as the player's text is
	local over = TargetFrameTextureFrame or TargetFrame
	f:SetFrameLevel(over:GetFrameLevel() + 2)

	local text = f:CreateFontString("PortraitFeedbackTargetText", "OVERLAY", "NumberFontNormalHuge")
	text:SetPoint("CENTER", TargetPortrait, "CENTER", 0, 0)
	text:Hide()
	f.feedbackText = text
	f.feedbackFontHeight = 30        -- the player's portrait uses 30 as well
	f.feedbackStartTime = 0

	f:RegisterEvent("UNIT_COMBAT")
	f:RegisterEvent("PLAYER_TARGET_CHANGED")
	f:SetScript("OnEvent", function()
		if event == "PLAYER_TARGET_CHANGED" then
			text:Hide()                 -- the last target's number does not stay on the new one
			return
		end
		if arg1 ~= "target" then return end
		CombatFeedback_OnCombatEvent(arg2, arg3, arg4, arg5)
		if arg2 == "WOUND" and arg4 and arg4 > 0 and (arg3 == "CRITICAL" or arg3 == "CRUSHING") then
			text:SetTextColor(CRIT[1], CRIT[2], CRIT[3])
		end
	end)
	f:SetScript("OnUpdate", function()
		CombatFeedback_OnUpdate(arg1)
	end)
end
