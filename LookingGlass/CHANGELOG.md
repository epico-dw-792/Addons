# Looking Glass: changes

Newest first. Written for this install.

## 1.1 · 18 Dec 2026: the book's look, everything open, the attributes' chart
- **Asked for:** "readability and the look did not please me": the background, the font and its
  size like our classic RPG menus; everything open at once instead of Attributes, Melee, Ranged,
  Spell, Defense one tab at a time (there is room); the attributes as a hexagon ("a more RPG menu").
  Also reported: closed with Esc the camera stayed at your face (RPG Camera 1.26 fixes it).
- **Why it was hard to read:** 1.0 kept its own size, never larger than the interface's units; with
  a small interface scale (yours) the panel and its letters came out small, on a thin veil.
- **The look:** Folio's window, as the Journal's: dark metal, your face in the gold ring, the page's
  name on the title bar, a red close button, dark stone and a torn parchment page, ink lettering
  without shadows (Morpheus for names and headings, Friz for the rest, as in the other books), the
  pages as Folio's tabs under the window (Honor moves up beside Character when you have no pet). The
  veil and its texture are gone.
- **Size:** the window fits the left half of the screen by itself, whatever the interface scale (as
  tall as the screen allows, never past the middle); Ctrl + wheel and `/lg scale` scale that fit.
- **Everything open:** Melee, Ranged, Spell and Defense side by side under the gear, then the
  resistances; the sub-tabs and the class's opening tab are gone. Spell's school lines are one row
  ("Fire +57"), each in its tooltip. The ammo row is gone (its count is on its slot); Health is a bar.
- **The chart:** five points, not six: 1.12 has five attributes (Strength, Agility, Stamina,
  Intellect, Spirit), and a sixth point would have had to be something else, or made up. The largest
  reaches the edge, the others in proportion, on a web of thirds; filled with your buffs, a thin line
  without them; each point's figure green or red as on Blizzard's window. Lines are drawn as the
  game's own flight map draws its routes (1.12's `DrawRouteLine`, one texture turned to any angle,
  with a soft line texture of Looking Glass's own); the inside is laid row by row.
- **Bars:** health, mana (or rage, energy) and experience with the rested part, in Folio's copper
  bars; they follow every change at once without reading the gear again.
- **Gear on paper:** the spellbook's gold frame round each icon (turned round on the right, its leaves
  outside), a thin line of the quality colour inside it from uncommon up, the names in the quality's
  ink deepened for paper, towards the middle of the page.
- **Pet and Honor pages** in the same look: the pet's face, its blocks, its chart and bars; the rank's
  badge (or your faction's emblem), the bar toward the next rank, five blocks.
- Checked: `test_lookingglass.lua` 74/0 (now also: the window's size on your screen and on short and
  narrow ones, Folio's frame, all four blocks at once, the chart's points, the bars and their
  updates, the pet and honor pages). A layout preview was drawn from the test with Folio's own
  textures (fonts stood in for the game's) to check that nothing overlaps or runs off the page. Lua
  5.0 compile, scanner and limit checks clean. Not tested in the game yet.

## 1.0.1 · 18 Dec 2026: W was blocked
- **Reported:** with the screen open, pressing W to walk gave "LookingGlass has been blocked from an
  action only available to the Blizzard UI", and you did not walk.
- **Why:** to close the screen when you start moving, 1.0 wrapped the movement keys' functions
  (`MoveForwardStart`, `Jump` and the others). In 1.12 those are the game's protected functions:
  once an addon has wrapped them, the key calls the addon's function, and the game blocks it.
- **Fix:** they are no longer touched. Moving is seen from where you stand, ten times a second:
  SuperWoW's `UnitPosition` (more than half a yard), or without SuperWoW your place on the map as it
  was last set (Looking Glass never moves the map). Walking away closes the screen within a moment;
  turning on the spot or jumping in place does not.
- Checked: `test_lookingglass.lua` 67/0 (1.0 fails the two new checks: the functions left alone,
  and moving seen without SuperWoW).

## 1.0 · 18 Dec 2026: first version
- **Asked for:** a character screen like the one in a video of a retail addon, made from that idea
  and BetterCharacterStats' figures, "beautiful and complete", but everything on the left half of
  the screen so the bags fit on the right and clothes can be changed with it open. Chosen: the real
  character in the world (not a model), a plain see-through panel, and C opening it.
- **Built:** the screen (veil, name, pages), the gear (slots that work as Blizzard's), the figures in
  five tabs, the Pet and Honor pages, the interface stepping aside, the closing rules, and the
  camera through RPG Camera 1.25's new mirror (the game's own turn round without it).
- **Figures:** the game's own wherever 1.12 gives one (Blizzard's own working for damage per second
  and armor; the spellbook's crit); hit, spell damage and healing, spell hit and crit and mana per 5
  seconds are added up from the gear's own lines and marked so. Nothing estimated (no item level, no
  mana regeneration: 1.12 gives neither). No code was taken from BetterCharacterStats (it has no
  licence): only the game's own texts it reads were checked against it.
- **Also changed:** WIIIUI's `WIIIUI_SceneUp` counts the open screen as a scene (see WIIIUI's
  CHANGELOG).
- Checked: `test_lookingglass.lua` 62/0 (opening with C, the interface stepping aside and coming
  back, bags staying, slots and their clicks, every figure tab, pet and honor pages, closing by Esc,
  walking, a fight, a conversation and another scene, `/lg classic`, without RPG Camera, a short
  screen); Lua 5.0 compile, scanner and limit checks clean. Not tested in the game yet.
