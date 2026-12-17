# UnitXP_SP3_Addon: changes made in this install

UnitXP_SP3_Addon is the settings window of the UnitXP_SP3.dll client mod (`/unitxp` or the minimap
icon): camera position, nameplates, FPS cap, background notifications (whispers, trades, entering
combat ...), "Anti-aliased Combat Text", "Disable Rain" and targeting key bindings. See `README.md`
(unchanged) for the original description.

## Before 11 Dec 2026
### Fixes
- **Rain was always off, even with "Disable Rain" unticked** (`UnitXP_SP3_Addon.lua`,
  `UnitXP_SP3_setWeatherAlwaysClear`): the function gets the text `"enable"`/`"disable"`, and both count
  as true in Lua, so `disableRain` always went to the DLL. With the option off, `enableRain` is sent now;
  rain (and with ComfyAtmosphere, the weather's atmosphere) comes back. Nothing changes for those who
  tick the option.
- **Combat text: a Lua error for an out-of-range healer** (SuperWoW's GUID-to-name step, when `UnitName`
  returns nothing). The GUID is dropped quietly now.
- **The combat text hook was set before Blizzard_CombatText loaded.** With "Floating Combat Text" off at
  login the hook now waits and is set at `ADDON_LOADED("Blizzard_CombatText")` (SP3 combat text used to
  stay broken until `/reload` when the option was turned on later). The chain with SuperAPI is right in
  either order.
- **Key bindings could error without the DLL** (`Bindings.xml`): the targeting bindings now call
  `pcall(UnitXP, "target", ...)`.
- `libs/AceCore-3.0.lua`: `strsplit` read and wrote a global `beg` (another addon's `beg` would break the
  search); made local. AI_VoiceOver loads the same version first, so its copy is the one that runs.

### Improvements
- The settings window closes with Esc (`UISpecialFrames`) and does not lock the keyboard while open
  (`enableKeyboard="false"`); Esc in its text boxes leaves the box.
- With the minimap icon taken into a collector such as MinimapButtonFrame, the "Show Minimap Button" box
  only hides and shows it; LibDBIcon's `Refresh` used to pull it out of the collector and back onto the
  map's edge.

### With other addons
- **WIIIUI / ImmersiveDialogUI / ShaguTweaks-mods `UnitXP("player")`:** SP3 hooks the built-in `UnitXP`
  inside the DLL; a one-argument call (or an unknown command) goes straight to the game's original and
  returns the player's XP. `UnitXPMax` is never changed. No change is needed in those addons. Do NOT use
  `if UnitXP then` to detect SP3 (UnitXP always exists); the right check is `pcall(UnitXP, "nop", "nop")`.
- LibDBIcon-1.0: the same minor version (44) as AI_VoiceOver; AI_VoiceOver's copy, loaded first, is live
  and UnitXP's is skipped. `LibDBIconTooltip` is made once.
- Globals: none new. Removed leak: `beg` (only in this folder's copy).
