local _G = ShaguTweaks.GetGlobalEnv()
local T = ShaguTweaks.T

local module = ShaguTweaks:register({
  title = T["Movable Unit Frames Extended"],
  description = T["Party frames, Minimap, Buffs, Weapon Buffs and Debuffs can be moved while <Shift> and <Ctrl> are pressed together. Drag the first (end) buff or debuff to move."],
  expansions = { ["vanilla"] = true, ["tbc"] = true },
  category = T["Unit Frames"],
  enabled = nil,
})

local movables = { 
  "PartyMemberFrame1",
  "PartyMemberFrame2",
  "PartyMemberFrame3",
  "PartyMemberFrame4"
}

local defaultnonmovables = {
  "Minimap",
  "BuffButton0", -- buffs
  "BuffButton16", -- debuffs
  "TempEnchant1" -- weapon buffs
}

module.enable = function(self)
  -- WIIIUI (loaded after ShaguTweaks) owns the minimap and re-anchors the
  -- buff / weapon buff buttons itself, so only the party frames are movable
  -- then. The minimap is only moved through its default parent MinimapCluster:
  -- when another UI reparents it to UIParent, dragging it moved the whole UI.
  local wiiiui = IsAddOnLoaded("WIIIUI")
  local nonmovables = {}
  for _, frame in pairs(defaultnonmovables) do
    if not wiiiui and (frame ~= "Minimap" or Minimap:GetParent() == MinimapCluster) then
      table.insert(nonmovables, frame)
    end
  end

  ShaguTweaks_config = ShaguTweaks_config or {}
  ShaguTweaks_config["MoveUnitframesExtended"] = ShaguTweaks_config["MoveUnitframesExtended"] or {}
  local movedb = ShaguTweaks_config["MoveUnitframesExtended"]

  local unlocker = CreateFrame("Frame", nil, UIParent)
  unlocker:SetAllPoints(UIParent)

  unlocker.movable = nil
  unlocker:SetScript("OnUpdate", function()
    if IsShiftKeyDown() and IsControlKeyDown() then
      if not unlocker.movable then
        for _, frame in pairs(movables) do
         _G[frame]:SetUserPlaced(true)
         _G[frame]:SetMovable(true)
         _G[frame]:EnableMouse(true)
         _G[frame]:RegisterForDrag("LeftButton")
         _G[frame]:SetScript("OnDragStart", function() this:StartMoving() end)
         _G[frame]:SetScript("OnDragStop", function() this:StopMovingOrSizing() end)
        end

        for _, frame in pairs(nonmovables) do
         _G[frame]:SetMovable(true)
         _G[frame]:EnableMouse(true)
         _G[frame]:RegisterForDrag("LeftButton")

         if frame == "Minimap" then
          MinimapCluster:SetMovable(true)
          _G[frame]:SetScript("OnDragStart", function()
            -- this:StartMoving()
            if this:GetParent() == MinimapCluster then MinimapCluster:StartMoving() end
          end)
          _G[frame]:SetScript("OnDragStop", function()
            -- this:StopMovingOrSizing()
            MinimapCluster:StopMovingOrSizing()
          end)
         else
          _G[frame]:SetScript("OnDragStart", function() this:StartMoving() end)
          _G[frame]:SetScript("OnDragStop", function() this:StopMovingOrSizing() end)
         end
        end

        unlocker.movable = true
        unlocker.grid:Show()
      end
    elseif unlocker.movable then
      for _, frame in pairs(movables) do
       _G[frame]:SetScript("OnDragStart", function() end)
       _G[frame]:SetScript("OnDragStop", function() end)
       _G[frame]:StopMovingOrSizing()
      end

      for _, frame in pairs(nonmovables) do
       _G[frame]:SetScript("OnDragStart", function() end)
       _G[frame]:SetScript("OnDragStop", function() end)
       _G[frame]:StopMovingOrSizing()

       if frame == "Minimap" then
        if _G[frame]:GetParent() == MinimapCluster then
          movedb["MinimapCluster"] = {MinimapCluster:GetLeft(), MinimapCluster:GetTop()}
        end
       else
        movedb[_G[frame]:GetName()] = {_G[frame]:GetLeft(), _G[frame]:GetTop()}
       end
      end      

      unlocker.movable = nil
      unlocker.grid:Hide()
    end
  end)

  unlocker.grid = CreateFrame("Frame", nil, WorldFrame)
  unlocker.grid:SetAllPoints(WorldFrame)
  unlocker.grid:Hide()

  local size = 1
  local line = {}

  local width = GetScreenWidth()
  local height = GetScreenHeight()

  local ratio = width / GetScreenHeight()
  local rheight = GetScreenHeight() * ratio

  local wStep = width / 64
  local hStep = rheight / 64

  -- vertical lines
  for i = 0, 64 do
    if i == 64 / 2 then
      line = unlocker.grid:CreateTexture(nil, 'BORDER')
      line:SetTexture(.8, .6, 0)
    else
      line = unlocker.grid:CreateTexture(nil, 'BACKGROUND')
      line:SetTexture(0, 0, 0, .2)
    end
    line:SetPoint("TOPLEFT", unlocker.grid, "TOPLEFT", i*wStep - (size/2), 0)
    line:SetPoint('BOTTOMRIGHT', unlocker.grid, 'BOTTOMLEFT', i*wStep + (size/2), 0)
  end

  -- horizontal lines
  for i = 1, floor(height/hStep) do
    if i == floor(height/hStep / 2) then
      line = unlocker.grid:CreateTexture(nil, 'BORDER')
      line:SetTexture(.8, .6, 0)
    else
      line = unlocker.grid:CreateTexture(nil, 'BACKGROUND')
      line:SetTexture(0, 0, 0, .2)
    end

    line:SetPoint("TOPLEFT", unlocker.grid, "TOPLEFT", 0, -(i*hStep) + (size/2))
    line:SetPoint('BOTTOMRIGHT', unlocker.grid, 'TOPRIGHT', 0, -(i*hStep + size/2))
  end

  -- position nonmovables
  for _, frame in pairs(nonmovables) do
    if frame == "Minimap" then
      if movedb[_G[frame]:GetParent():GetName()] then 
       _G[frame]:GetParent():ClearAllPoints()
       _G[frame]:GetParent():SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", movedb[_G[frame]:GetParent():GetName()][1], movedb[_G[frame]:GetParent():GetName()][2])
      end
    else
      if movedb[_G[frame]:GetName()] then
       _G[frame]:ClearAllPoints()
       _G[frame]:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", movedb[_G[frame]:GetName()][1], movedb[_G[frame]:GetName()][2])
      end
    end
  end
end