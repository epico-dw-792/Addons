# Wayfinder: changes

Newest first. Written for this install.

## 1.0 · 18 Dec 2026: first version
- **Asked for:** the hunter's tracking spells (and Herbalism's Find Herbs) sat on a bar at the right
  edge of the screen that spoiled the look; something that finds and gathers them by itself and takes
  little room, as they are not pressed all the time. PSA Hunter Trackbar was looked at and not taken
  (another bar).
- **Built:** the minimap's tracking icon, taken over in its own place and look; a quarter-circle fan
  of the tracking skills on a click (towards the middle of the screen, one arc that grows with the
  number of skills, choices 37 apart); the wheel to step through them; right-click to stop; the
  game's own tooltips; the spellbook read again on every new spell; the game's icon silenced and given
  back with `/wf game`.
- **1.12's own:** `GetTrackingTexture`, `CancelTrackingBuff`, `GameTooltip:SetTrackingSpell` (the
  minimap's tracking icon, Minimap.xml), `GetSpellName`, `GetSpellTexture`, `CastSpell` and
  `GameTooltip:SetSpell` (the spellbook, SpellBookFrame.lua), `MouseIsOver` (UIParent.lua). Where the
  icon is on the screen is read as pfQuest reads it on 1.12 (UIParent's size over its scale).
- Checked: new `test_wayfinder.lua` 25/0 (found in the spellbook, aspects and passives left out, a
  server's own "Track ..." found; the icon in the game's icon's place, the game's icon silenced; the
  fan opens up and right from the bottom left, the choices apart; a choice tracks and folds; wheel
  both ways and round; right-click stops; a new spell joins; `/wf game` both ways; nothing without
  tracking skills). A preview drawn over your screenshot's minimap corner. Lua 5.0 compile, scanner
  and limit checks clean. Not tested in the game yet.
