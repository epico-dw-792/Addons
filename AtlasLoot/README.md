# AtlasLoot Enhanced for Vanilla+

A loot browser for the **possible drops** of dungeon and raid bosses, world bosses, sets, trade recipes,
PvP and reputation rewards, world events and items only in Vanilla Plus. With Atlas it works inside the
Atlas window; without Atlas it has its own window. Items new in Vanilla Plus (a V+ icon) or changed
there (a cog icon) are marked.

**Version** 5.06.14 · **By** the AtlasLoot team, Vanilla+ build by Hawaiisa (changed for this install) · **Works with** Atlas, ModernMapMarkers · **Saved** `AtlasLootCharDB` (per character), `AtlasLootNewItemResults`

## How to use
- **Minimap button:** left-click opens or closes, middle-click opens the options, hold right-click and
  drag to move it.
- **Inside Atlas:** click a boss row with a bag icon and its loot opens over the map; click again or
  use the close button to get the map back. The bottom panel has search, wish list and QuickLook
  buttons.
- **Clicking an item:** Shift-click links it in chat (items not in your cache as plain text with
  "SafeLinks" on), Ctrl-click for the dressing room, Alt-click adds or removes it from the wish list,
  right-click asks the server about it (for uncached items the 1.12 client risks a disconnect; a red
  frame warns you).
- **Search:** type part of an item's name (Options > "Partial matching" switches to exact). The text is
  searched as plain text; brackets and the like cause no trouble.

## Commands
| Command | What it does |
|---|---|
| `/al` or `/atlasloot` | Opens the loot browser |
| `/al options` | The options window |
| `/al reset` | Resets the minimap button's position |
| `/al default` | Back to default settings. **Careful:** also clears QuickLook slots and the wish list |
| `/newitem <item link or ID>;...` | A developer tool: writes AtlasLoot table rows for the items to chat |

## With other addons
- **Atlas:** AtlasLoot replaces Atlas's `Atlas_Refresh`, `Atlas_OnShow` and `AtlasScrollBar_Update`
  with its own (on purpose). This is now done only when Atlas is really loaded; with Atlas off those
  names stay undefined, so other addons do not think Atlas is there.
- **ModernMapMarkers:** clicking a world boss mark on the world map opens the map in Atlas and shows
  the boss's loot with `AtlasLoot_ShowBossLoot`.
- **SuperAPI / Lern2Spell** carry the same Ace2 libraries (AceLibrary, AceEvent-2.0, Dewdrop-2.0).
  AceLibrary's version check keeps one live copy of each (AceEvent20Frame is made once). SuperAPI's
  newer Dewdrop upgrades AtlasLoot's in place; clicking the world, Esc and Blizzard drop-downs close
  AtlasLoot's menus.
- **MinimapButtonFrame / WIIIUI:** button-collecting addons may collect its minimap button; the minimap
  layout belongs to WIIIUI.

## Changes
See [CHANGELOG.md](CHANGELOG.md) for the changes made in this install.
