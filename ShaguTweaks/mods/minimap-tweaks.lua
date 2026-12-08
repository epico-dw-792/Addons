local _G = ShaguTweaks.GetGlobalEnv()
local T = ShaguTweaks.T

local module = ShaguTweaks:register({
  title = T["MiniMap Tweaks"],
  description = T["Hides unnecessary mini map buttons and allows to zoom using the mouse wheel."],
  expansions = { ["vanilla"] = true, ["tbc"] = true },
  category = T["World & MiniMap"],
  enabled = true,
})

module.enable = function(self)
  -- WIIIUI (loaded after ShaguTweaks, so checked here at enable time) owns
  -- the minimap layout: it places the zone text and sets its own zoom wheel.
  local wiiiui = IsAddOnLoaded("WIIIUI")

  -- hide daytime circle
  GameTimeFrame:Hide()
  GameTimeFrame:SetScript("OnShow", function() this:Hide() end)

  -- hide minimap zone background
  MinimapBorderTop:Hide()
  MinimapToggleButton:Hide()
  if not wiiiui then
    MinimapZoneTextButton:SetPoint("CENTER", 7, 85)
  end

  -- hide zoom buttons and enable mousewheel
  MinimapZoomIn:Hide()
  MinimapZoomOut:Hide()
  if wiiiui then return end
  Minimap:EnableMouseWheel(true)
  Minimap:SetScript("OnMouseWheel", function()
    if(arg1 > 0) then Minimap_ZoomIn() else Minimap_ZoomOut() end
  end)
end
