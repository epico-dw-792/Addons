# SuperAPI: changes made in this install

SuperAPI is the Lua side of the SuperWoW (SuperWoWhook.dll) client mod: "mouseover" support on unit
frames, item charge counts in bags, Shift-clicking spell links from the spellbook, the healer's name in
floating combat text, and settings from its minimap icon (autoloot, clicking through corpses, field of
view and more). See `README.md` (unchanged) for the original description.

## Before 11 Dec 2026
### Fixes
- **Items with over 999 charges in bags gave a Lua error** (`SuperAPI.lua`, SetItemButtonCount): the
  number was turned into the text `"*"` and then multiplied by minus one ("arithmetic on a string").
  `*` now shows without error. Buttons without a name or a `Count` text fall back to Blizzard's own
  function. For charged items `button.count` is updated too (no stale stack count opening a wrong
  "split stack" window on Shift-click).
- **Combat text: a Lua error for an out-of-range healer:** when `UnitName(GUID)` returned nothing, the
  text join errored. The GUID is now dropped quietly in that case.
- **The combat text hook was set before Blizzard_CombatText loaded.** Blizzard_CombatText loads on
  demand: with "Floating Combat Text" off at login, `CombatText_AddMessage` does not exist. The hook was
  set with an empty "original", and lost when the option was turned on later. Now it hooks at once if
  the function exists, otherwise at `ADDON_LOADED("Blizzard_CombatText")`.
- **Hooks are set only once.** If OnEnable ran a second time (Ace2 standby), the old code took its own
  hook for the "original" and looped forever (SetItemRef, SetItemButtonCount ...).
- **SuperWoW functions are checked** (`SpellInfo`, `SetMouseoverUnit`, `Clickthrough`); with an old or
  partial SuperWoW, default behaviour instead of an error. Shift-clicking a spell whose ID cannot be read
  falls back to Blizzard's normal behaviour.
- The `SetItemRef` hook returns the original's return values and does not error on a `nil` link.
- `SuperAPIOptions.lua`: without SuperWoW (`SuperAPI` undefined) the file stops without error.
- If the macro window cannot load, OnEnable is not cut short (`MacroFrameText` is checked first).

### Libraries (Ace2)
- `libs/AceConsole-2.0`: `s` and `desc`, global by mistake, made local. (The AceConsole-2.0 copy that runs
  here is SuperAPI's; Lern2Spell's older copy does not run.)
- `libs/Tablet-2.0`: the global `num` leak made local.
- Version handling checked: AceLibrary keeps only the newest copy of each library live (Dewdrop-2.0:
  SuperAPI r15987 over AtlasLoot r11598; AceEvent/AceLibrary: the same version as AtlasLoot's, AtlasLoot's
  live). The WorldFrame OnMouseDown/OnMouseUp, CloseDropDownMenus, HideDropDownMenu, CloseWindows and
  DropDownList1.Show hooks are chained and not set twice on upgrade.

### With other addons
- `CombatText_AddMessage`: UnitXP_SP3_Addon hooks the same function. In whatever order they load (or with
  one off) the chain is right: the GUID-to-name step is done once and Blizzard's function is called once;
  with UnitXP's "Anti-aliased Combat Text" on, the DLL draws the text (that is the option's point).
- `SetItemRef` (ShaguTweaks and pfQuest hook it too) and `SetItemButtonCount` (ImmersiveDialogUI uses it)
  are chained.
- Globals: none new. Removed leaks: `s`, `desc`, `num`. Two fields added to the `SuperAPI` table:
  `SuperAPI.HookCombatText`, `SuperAPI.hooksInstalled`.
