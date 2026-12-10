local _G = ShaguTweaks.GetGlobalEnv()
local T = ShaguTweaks.T
local hooksecurefunc = ShaguTweaks.hooksecurefunc

local module = ShaguTweaks:register({
    title = T["Range Color"],
    description = T["Action buttons will be colored red when out of range."],
    expansions = { ["vanilla"] = true, ["tbc"] = nil },
    category = T["Action Bar"],
    enabled = nil,
})

-- 1.12 fix (epico-dw-792): a button that came back in range stayed red when the game said it
-- could not be used right then (too little mana, a dead target ...): only "usable" ever took
-- the red off. Now a button that is back in range always gets the game's own colour again
-- (white, blue for too little mana, grey when it cannot be used). The check runs on its own
-- timer after the game's update, so the game's red key label works again too (it never ran:
-- this module used to reset the game's range timer every frame).
local RED_R, RED_G, RED_B = 1, .1, .1
local CHECK_EVERY = 0.1

-- out of range for a living target (a corpse is out of nobody's range)
local function OutOfRange(button)
    if IsActionInRange(ActionButton_GetPagedID(button)) ~= 0 then return false end
    if UnitExists("target") and UnitIsDead("target") then return false end
    return true
end

local function Paint(button)
    local icon = _G[button:GetName() .. "Icon"]
    if icon then icon:SetVertexColor(RED_R, RED_G, RED_B, 1) end
end

module.enable = function(self)
    hooksecurefunc("ActionButton_OnUpdate", function(elapsed)
        -- no action with a range on this button (rangeTimer is the game's own mark)
        if not this.rangeTimer then
            if this.ShaguTweaks_red then
                this.ShaguTweaks_red = nil
                ActionButton_UpdateUsable()
            end
            return
        end
        this.ShaguTweaks_rangeTick = (this.ShaguTweaks_rangeTick or 0) - (elapsed or 0)
        if this.ShaguTweaks_rangeTick > 0 then return end
        this.ShaguTweaks_rangeTick = CHECK_EVERY

        if OutOfRange(this) then
            this.ShaguTweaks_red = true
            Paint(this)
        elseif this.ShaguTweaks_red then
            this.ShaguTweaks_red = nil
            ActionButton_UpdateUsable()   -- the game's colour for this button, right now
        end
    end)

    -- the game repaints buttons on its events (mana, target, cooldown): keep the red on the
    -- ones that are still out of range, so they do not blink white
    hooksecurefunc("ActionButton_UpdateUsable", function()
        if this and this.ShaguTweaks_red then Paint(this) end
    end)
end
