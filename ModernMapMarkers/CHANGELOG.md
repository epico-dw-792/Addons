# Modern Map Markers: changes made in this install

Newest first.

## 11 Dec 2026 review
- `ModernMapMarkers.lua`: a map change within 0.1 seconds of the last drawing was skipped and that map
  got no marks (e.g. pfQuest's or Innkeeper Rumors' "Show on Map": the map opens on your land and moves
  to another at once). That change is now drawn a moment later.
- `ModernMapMarkers.lua`: with the Atlas window already open (the map in a window via ShaguTweaks'
  "WorldMap Window"), clicking a mark changed the map but Atlas's two drop-downs still showed the old
  map's name. The drop-downs are updated too.
- `ModernMapMarkers_UI.lua`: `InitFilterDropdown`, which builds the filter menu, was a global name; made
  local (so it cannot clash with another addon's function). The menu is the same.

## Before 11 Dec 2026
- **Wrong maps and a Lua error:** the marks' map numbers followed Atlas-CFM's list. With this install's
  Atlas, the Uldaman, Upper Blackrock Spire and Zul'Gurub marks in the Eastern Kingdoms gave a Lua
  error; Stratholme, Shadowfang Keep, The Stockade, Sunken Temple, Scholomance and Scarlet Monastery
  opened another map; Lord Kazzak opened "Lady Hederine". Maps are now found by Atlas's own map keys
  (the four Scarlet Monastery marks open this Atlas's one Scarlet Monastery map).
- The Atlas window's FULLSCREEN layer is undone when it closes (it stayed above pop-ups and dialogs for
  the whole session).
- After every loading screen Atlas's chosen map was set to "1/7"; that preparation now runs once per
  session and your chosen map is restored. No new frame is made at every loading screen either.
- World boss clicks and the side choice reuse one frame instead of making a new frame on every click.
- The Atlas drop-down wrappers pass arguments and return values on, and do not wrap when the original
  function is missing.
- `ModernMapMarkers_UI.lua`: compatibility values such as `isCartographer` are defined before the
  function that builds the mark label (the function read a global of the same name).
