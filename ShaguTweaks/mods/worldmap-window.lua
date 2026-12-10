local _G = ShaguTweaks.GetGlobalEnv()
local T = ShaguTweaks.T
local HookScript = ShaguTweaks.HookScript

local module = ShaguTweaks:register({
  title = T["WorldMap Window"],
  description = T["Turns the world map into a movable window. The map can be scaled with <Ctrl> + Mousewheel."],
  expansions = { ["vanilla"] = true, ["tbc"] = true },
  category = T["World & MiniMap"],
  enabled = true,
})

module.enable = function(self)
  table.insert(UISpecialFrames, "WorldMapFrame")

  function _G.ToggleWorldMap()
    if WorldMapFrame:IsShown() then
      WorldMapFrame:Hide()
    else
      WorldMapFrame:Show()
    end
  end

  -- the window's size, place and see-through, kept per character in ShaguTweaks_cache.worldmap (it was set
  -- back to 0.85 and the middle of the screen each time the map opened)
  local MINSCALE, MAXSCALE, DEFSCALE = .4, 1.5, .85

  local function Saved()
    ShaguTweaks_cache = ShaguTweaks_cache or {}
    ShaguTweaks_cache.worldmap = ShaguTweaks_cache.worldmap or {}
    return ShaguTweaks_cache.worldmap
  end

  -- as big and where it was left
  local function Place()
    local s = Saved()
    WorldMapFrame:SetScale(s.scale or DEFSCALE)
    WorldMapFrame:ClearAllPoints()
    if s.x and s.y then
      WorldMapFrame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", s.x, s.y)
    else
      WorldMapFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 30)
    end
    if s.alpha then WorldMapFrame:SetAlpha(s.alpha) end
  end

  -- where its middle is, in its own scale (as SetPoint above reads it)
  local function SavePlace()
    local x, y = WorldMapFrame:GetCenter()
    if not x or not y then return end
    local s = Saved()
    s.x, s.y = x, y
  end

  -- Ctrl + mouse wheel: bigger or smaller around its middle, in steps of 0.05
  local function ScaleBy(delta)
    local s = Saved()
    local old = WorldMapFrame:GetScale() or DEFSCALE
    local new = math.floor((old + (delta > 0 and .05 or -.05)) * 100 + .5) / 100
    if new < MINSCALE then new = MINSCALE elseif new > MAXSCALE then new = MAXSCALE end
    if new == old then return end
    local x, y = WorldMapFrame:GetCenter()
    WorldMapFrame:SetScale(new)
    s.scale = new
    if x and y then
      x, y = x * old / new, y * old / new
      WorldMapFrame:ClearAllPoints()
      WorldMapFrame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
      s.x, s.y = x, y
    end
  end

  -- Shift + mouse wheel: more or less see-through
  local function FadeBy(delta)
    local a = WorldMapFrame:GetAlpha() + delta / 10
    if a < .2 then a = .2 elseif a > 1 then a = 1 end
    WorldMapFrame:SetAlpha(a)
    Saved().alpha = a
  end

  local delay = CreateFrame("Frame")
  delay:RegisterEvent("PLAYER_ENTERING_WORLD")
  delay:SetScript("OnEvent", function()
    -- do not load if other map addon is loaded
    if Cartographer then return end
    if METAMAP_TITLE then return end

    UIPanelWindows["WorldMapFrame"] = { area = "center" }

    -- make sure the hooks get only applied once
    if not this.hooked then
      this.hooked = true

      HookScript(WorldMapFrame, "OnShow", function()
        -- customize
        this:EnableKeyboard(false)
        this:EnableMouseWheel(1)

        -- as big and where it was left (other ways of opening the map may have moved it)
        Place()
      end)

      HookScript(WorldMapFrame, "OnMouseWheel", function()
        if IsShiftKeyDown() then
          FadeBy(arg1 or 0)
        elseif IsControlKeyDown() then
          ScaleBy(arg1 or 0)
        end
      end)

      HookScript(WorldMapFrame, "OnMouseDown",function()
        WorldMapFrame:StartMoving()
      end)

      HookScript(WorldMapFrame, "OnMouseUp",function()
        WorldMapFrame:StopMovingOrSizing()
        SavePlace()
      end)
    end

    WorldMapFrame:SetMovable(true)
    WorldMapFrame:EnableMouse(true)

    Place()
    WorldMapFrame:SetWidth(WorldMapButton:GetWidth() + 15)
    WorldMapFrame:SetHeight(WorldMapButton:GetHeight() + 55)
    BlackoutWorld:Hide()
  end)
end
