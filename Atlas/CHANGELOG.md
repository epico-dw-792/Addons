# Atlas: changes made in this install

Newest first.

## 11 Dec 2026 review
- `Atlas.lua`: when the search box filtered the list, AtlasLoot found a boss row's loot by the row's
  place on screen, so after a search the bag icon showed on the wrong row and a click opened another
  boss's loot. Each row's place in the full list is now kept too (`ATLAS_SCROLL_INDEX`) and AtlasLoot
  uses it. Search and look are the same.

## Before 11 Dec 2026
- Removed the UTF-8 BOM at the start of the Lua files in use (AceAddon-2.0, Babble-Boss-2.2,
  Babble-Zone-2.2 and the deDE/frFR/zhCN/zhTW/ruRU language files). Content unchanged.
- `Atlas.lua`: `i` in `AtlasFrameDropDown_OnClick` was global by mistake; made local (so it does not
  overwrite other addons' `i`).
- `Atlas.lua`: `Atlas_Refresh` called with an invalid or stale map choice (e.g. a number set by another
  addon that does not exist) falls back to the first map instead of erroring.
- `AtlasOptions.lua` and `AtlasTitan.lua`: the global `info` made local.
