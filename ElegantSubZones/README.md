# ElegantSubZones

Replaces the game's green or yellow place name in the middle of the screen with an elegant one at the
top: gold, in the Morpheus font, fading in and out slowly.

**Version** 1.1 · **By** Mert (changed for this install) · **Needs** nothing · **Saved** nothing

## What it shows
- **Entering a new land:** its name in large letters (e.g. "Elwynn Forest"), below it the subzone
  you are in (e.g. "Goldshire") and the land's PvP status ("(Alliance Territory)", "(Contested
  Territory)"), in the game's own colours.
- **Moving within a land** (subzones, buildings, caves): the subzone's name; back out in the open, the
  land's name. The same name is not repeated twice in a row.
- The "Free-For-All PvP Zone" warning (e.g. Gurubashi Arena) still comes from the game's own frame.
- No settings, no commands. It never catches the mouse.

## With ZoneIntro: who shows what
- **ZoneIntro** shows a land's **first** visit (if it has a text): black bands and the land's story.
  While that intro waits or plays, ElegantSubZones holds its own text; afterwards it shows only the
  **subzone's** name (the land's name was in the intro).
- Every later visit and every change within a land is ElegantSubZones'.
- In a fight ZoneIntro holds its intro until the fight ends; ElegantSubZones then shows the land's
  name without waiting.
- The contract: ZoneIntro sets `ZoneIntroFrame.busy = true` while an intro waits or plays;
  ElegantSubZones checks it (and waits at most 30 seconds). Without ZoneIntro it shows everything
  itself.

## With other addons
- The game's `ZoneTextFrame` (its `Show` and `SetAlpha`) and the `ZoneTextString` /
  `SubZoneTextString` texts are emptied. No other addon here touches them. WIIIUI's "Move/Hide Zone
  text" only affects the name above the minimap (`MinimapZoneTextButton`).
- **Cinematic Travel:** the name stays visible while the interface is hidden in flight, so the lands
  you fly over are named. While a flight's or a dialog's black bands are on screen the text is drawn
  above them (1.1).
- NewLevelFrame's level-up frame is at the top too; a level-up and a new place at the same moment
  overlap for a short while.

## Changes
See [CHANGELOG.md](CHANGELOG.md).
