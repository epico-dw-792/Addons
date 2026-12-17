# AlwaysWeapon

When a fight ends, your character puts the weapon away by itself.

**Version** not given · **By** author not given (changed for this install) · **Needs** nothing · **Saved** nothing

## What it does
- Half a second after you leave combat it presses the game's "sheathe weapon" command once
  (`ToggleSheath`, the **Z** key), so the weapon goes back to its sheath or onto your back.
- It only does this when the weapon was really drawn in that fight: when you swung in melee, or used
  Auto Shot or a wand. A character that only cast spells keeps its weapon where it was.
- A new fight within that half second cancels it; it tries again when that fight ends.
- Nothing happens while you are dead or a ghost.
- No settings and no commands.

## With other addons
No other addon touches the weapon. WIIIUI's weapon icons only show it.

## Notes
1.12 cannot tell an addon whether the weapon is drawn, and `ToggleSheath` only flips it. If you put
the weapon away yourself with Z during a fight, it may come out again when the fight ends.

## Changes
See [CHANGELOG.md](CHANGELOG.md).
