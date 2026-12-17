# Modern Map Markers (1.12.1 build)

Adds **marks** to the world map for dungeons, raids, world bosses and travel (ships, zeppelins, the
Deeprun Tram, portals). Hover a mark for its name, level range or side (Alliance/Horde).

**Version** 1.65 · **By** tilr and Heallios, 1.12.1 build by Drakensangs (changed for this install) · **Works with** Atlas, AtlasLoot, pfQuest, ShaguTweaks · **Saved** `ModernMapMarkersDB` (per character)

## What it does
- **Click a dungeon or raid mark:** opens that place's map in Atlas.
- **Click a world boss mark:** opens the boss map in Atlas and shows the boss's loot with AtlasLoot
  (the Emerald Dragon marks pick one of the four dragons at random).
- **Click a travel mark:** the map goes to the destination and its return point glows for a moment. On
  zeppelin towers with two routes, left-click is the first destination and right-click the second.

## How to use
- Two menus at the top right of the world map:
  - **Filter Markers:** turns all marks, dungeons, raids, world bosses, ships, zeppelins, the tram and
    portals on or off one by one; for travel and portals a side choice (All / Alliance / Horde).
    Portals are off by default.
  - **Find Marker:** a list by continent and kind; click a row and the map goes there with the mark
    glowing.
- For an RPG-style, quieter map, turn off the kinds of marks you do not want in Filter Markers (keep
  only travel points, say).

## Commands
| Command | What it does |
|---|---|
| `/mmm` | Hides or shows the two menus |
| `/mmm hints` | Turns the "left-click / right-click" hint on two-way travel marks on or off |

## With other addons
- **Atlas / AtlasLoot:** clicking a mark opens Atlas; world bosses need AtlasLoot (without it chat says
  "Atlas or AtlasLoot not loaded."). The Atlas window is lifted to FULLSCREEN for that time so it shows
  over the world map, and goes back to its layer when closed. It wraps Atlas's `Atlas_Toggle`,
  `AtlasFrameDropDown_OnClick` and `AtlasFrameDropDownType_OnClick` in a chain (calling the previous
  function too), so reopening Atlas keeps the map the mark opened.
- **pfQuest:** the menus sit right below pfQuest's world map menu.
- **ShaguTweaks (WorldMap Window)** and pfUI: with the map in a window the menus are placed to fit. On
  the full-screen map, clicking a mark closes the map and opens Atlas; on the windowed map the map stays
  open.
- The world map's `OnHide` script is chained (the previous script runs too).

## Changes
See [CHANGELOG.md](CHANGELOG.md) for the changes made in this install.
