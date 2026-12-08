local _G = ShaguTweaks.GetGlobalEnv()
local T = ShaguTweaks.T

local module = ShaguTweaks:register({
  title = T["Hide Errors"],
  description = T["Hides and ignores all Lua errors produced by broken addons."],
  expansions = { ["vanilla"] = true, ["tbc"] = true },
  enabled = nil,
})

module.enable = function(self)
  -- only silence the error handler; the global lua function "error"
  -- must keep raising errors, other addons depend on it.
  seterrorhandler(function() return end)
end
