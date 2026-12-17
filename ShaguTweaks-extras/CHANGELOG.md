# ShaguTweaks-extras: changes made in this install

Newest first. Source: https://github.com/shagu/ShaguTweaks-extras (the local copy matched upstream
`master`). Module defaults and setting keys are unchanged.

## Before 11 Dec 2026
### Fixes
- **mods/raid.lua** ("Enable Raid Frames", on by default): the health bar colour used an undefined global
  `a`. WIIIUI leaves a global of that name here, so the raid bars' transparency depended on WIIIUI's
  value. Now a local `a = 1`.
- **mods/raid-aggro-indicator.lua:** the global `unitstrings` leak fixed (a local table).
- **mods/worldmap-reveal.lua** ("Reveal World Map", on by default): land data was written into a field
  of the frame `this`, which could be another addon's frame or empty; moved into a local. ShaguTweaks-mods'
  "WorldMap Reveal" now turns itself off while this module is on (both did the same work and drew two
  sets of discovery marks). Discovered areas are left to the game, which draws them from its own data in
  its own order, as if the module were not there. The module draws only undiscovered areas, with its own
  textures, darkened, under the discovered ones (BORDER layer). It used to redraw every area in its own
  table's order; on the HD map, whose overlapping pieces carry not-quite-aligned copies of the same name,
  one area's piece cut its neighbour's name ("Starbreeze Village" in Teldrassil showed as two halves).
- **mods/unitframe-energytick.lua** ("Show Energy Ticks"): the spark's place follows the real mana bar
  width instead of a fixed 120 pixels (WIIIUI resizes the bar).

### Clashes with WIIIUI (skipped with WIIIUI loaded)
- **chat-input-center** ("Center Text Input Box"): skipped, as WIIIUI places the chat input box.
- **reduced-actionbar-bags / reduced-actionbar-micromenu** ("Show Bags", "Show Micro Menu"): skipped, as
  WIIIUI places the bag and micro menu buttons.

### Overlaps left alone (harmless)
- "Chat Timestamps" exists in ShaguTweaks-mods too; mods loads later, so only its version shows in the
  settings and runs (no double timestamps).
- "Macro Icons" also existed in ShaguTweaks-mods; mods' .toc pointed at a missing file and that line was
  commented out; nothing changed here.
- "Floating Actionbar", "Center Vertical Actionbar", "Dragonflight Gryphons" (off by default) touch parts
  WIIIUI hides or places; WIIIUI runs later and applies its own layout; no visible clash.
- The UIParent_ManageFramePositions hook (chat-input-center) is chained with ShaguTweaks' "Reduced
  Actionbar Size".
- Checked: Lua 5.0 scanner, limit check, syntax check and tests in a mock 1.12 setup. Not tested in the
  game.
