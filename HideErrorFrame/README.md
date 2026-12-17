# HideErrorFrame

Hides the red error lines at the top of the screen ("Not enough rage", "Out of range", "Spell is not
ready yet" ...). Quest progress and newly discovered places still show.

**Version** 1.1 · **By** Trckster (changed for this install) · **Needs** nothing · **Saved** `HideErrorFrameDB`

## What it does
- When the game starts it takes the game's own error, info and system lines away from `UIErrorsFrame`:
  red errors no longer appear.
- Quest progress and discoveries ("Wolf Pelt: 3/10", "... (Complete)", "Discovered: Goldshire") still
  show in the same place in yellow, when they match the game's own wording (the default,
  `/hideerrors progress`).
- What other addons write to that frame stays hidden, as before.
- `/hideerrors all` hides the frame completely (the 1.0 behaviour).

## Commands
| Command | What it does |
|---|---|
| `/hideerrors` | Says what it is doing |
| `/hideerrors progress` | Quest progress and discoveries show (default) |
| `/hideerrors all` | Hides everything |

## With other addons
- ShaguTweaks' "Hide Errors" is something else: it hides Lua (addon) error windows. The two do not
  affect each other.
- ShaguTweaks-mods' "Smaller Error Frame" (off) makes this frame a third as tall; if you turn it on,
  quest progress fits on fewer lines.
- ShaguTweaks-mods' "Loot Monitor" anchors its window below this frame; anchoring to a hidden frame is
  fine, the place stays the same.
- Inner Voice shows its own on-screen line in its own frame, so hiding this one does not hide it.

## Changes
See [CHANGELOG.md](CHANGELOG.md).
