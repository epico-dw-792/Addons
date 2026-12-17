# Atlas (Vanilla+ build, Ace2)

An in-game **map browser** for dungeons and raids. Each map lists its bosses, notable NPCs, entrances
and level range. This Vanilla Plus build adds entrance maps, world bosses (V+ bosses too),
battlegrounds, dungeon locations, flight paths and levelling-guide maps.

**Version** 2.2.1 · **By** Dan Gilbert and the Atlas team, Vanilla+ build by Hawaiisa (changed for this install) · **Works with** AtlasLoot, ModernMapMarkers · **Saved** `AtlasOptions` (account-wide)

## How to use
- **Minimap button:** left-click opens or closes, middle-click opens the options, hold right-click and
  drag to move it around the minimap.
- **Key bindings** (Main Menu > Key Bindings > "Atlas Bindings"): toggle Atlas, Options, Auto-select
  (opens the map of where you are).
- Pick a category and a map from the two drop-downs at the top; the list on the right can be searched.
  If a dungeon has both an inside and an entrance map, the "Entrance / Dungeon" button switches between
  them.

### Options
Show the minimap button, auto-select (the map of the dungeon you are in when Atlas opens), right-click
for the world map, show acronyms (e.g. [BRD]), keep the window on screen, map sorting (continent /
group size / type / all / levelling guide), transparency, scale, the minimap button's position and
radius.

When Atlas's version number changes, its settings go back to the defaults (the addon's own behaviour).

## Commands
| Command | What it does |
|---|---|
| `/atlas` | Opens or closes the Atlas window |
| `/atlas options` (or `/atlas opt`) | Opens the options |

## With other addons
- **AtlasLoot** adds loot lists to the Atlas window. For that it replaces Atlas's `Atlas_Refresh`,
  `Atlas_OnShow` and `AtlasScrollBar_Update` with its own (on purpose). Click a boss row with a bag icon
  to open that boss's loot.
- **ModernMapMarkers:** clicking a dungeon, raid or world boss mark on the world map opens the right map
  in Atlas. The window is lifted to FULLSCREEN for that time so it shows over the world map, and goes
  back to its layer when Atlas closes.
- **MinimapButtonFrame / WIIIUI:** button-collecting addons may collect Atlas's minimap button; the
  minimap and bottom bar layout belong to WIIIUI.
- While loading (its own behaviour) Atlas sets `MultiBarBottomLeft/Right`, `MultiBarLeft/Right` and
  `MainMenuBarOverlayFrame` to MEDIUM so the action bars do not cover its window. This happens at the
  very start of the session; if WIIIUI or ShaguTweaks, loaded later, set those bars themselves, theirs
  wins.

## Changes
See [CHANGELOG.md](CHANGELOG.md) for the changes made in this install.
