local _G = ShaguTweaks.GetGlobalEnv()
local T = ShaguTweaks.T
local GetUnitData = ShaguTweaks.GetUnitData

local module = ShaguTweaks:register({
  title = T["Nameplate Class Colors"],
  description = T["Changes the nameplate health bar color to the class color."],
  expansions = { ["vanilla"] = true, ["tbc"] = true },
  category = T["Nameplates"],
  enabled = true,
})

module.enable = function(self)
  if ShaguPlates then return end

  table.insert(ShaguTweaks.libnameplate.OnUpdate, function()
    -- SuperWoW: the plate knows its unit (GetName(1) is the unit's GUID), so the
    -- class is read directly. The name lookup below queues unknown names for
    -- libunitscan, which targets them for a moment (TargetByName + ClearTarget);
    -- that fired PLAYER_TARGET_CHANGED for every other addon (RPG Camera turned
    -- to its focus view and back), so it is only used without SuperWoW.
    local guid = SUPERWOW_VERSION and this:GetName(1)
    if guid and UnitExists(guid) then
      if UnitIsPlayer(guid) then
        local _, class = UnitClass(guid)
        local color = RAID_CLASS_COLORS[class] or { r = .5, g = .5, b = .5, a = 1 }
        this.healthbar:SetStatusBarColor(color.r, color.g, color.b, 1)
      end
      return
    end

    local name = this.name:GetText()
    local class, _, elite, player = GetUnitData(name, true)
    if class and player then
      local color = RAID_CLASS_COLORS[class] or { r = .5, g = .5, b = .5, a = 1 }
      this.healthbar:SetStatusBarColor(color.r, color.g, color.b, 1)
    end
  end)
end
