# Wayfinder

Your tracking skills, gathered behind the minimap's own tracking icon. No action bar and no room on the
screen: click the icon and they unfold around it.

**Version** 1.0 · **By** epico-dw-792 (written for this install) · **Works with** WIIIUI, Sade Ekran · **Saved** `WayfinderDB` (account)

## What it does
- **The icon** beside the minimap, where the game shows what you track, is Wayfinder's: the same place
  (where WIIIUI puts it), the same size and the same gold ring. It shows what you track; when you track
  nothing it stays there, faded, with the last one you chose (or a spyglass).
- **Click it:** your tracking skills unfold around it in a quarter circle, towards the middle of the
  screen. Click one to track it; the fan folds away. Esc, another click on the icon, or the mouse away
  from it for a moment folds it too. The one you track glows.
- **Mouse wheel over the icon:** the next (down) or the previous (up) tracking, at once.
- **Right-click:** stop tracking (as the game's icon does).
- **Hover it:** the game's own tooltip of what you track, and what the buttons do.
- **Found by itself:** your spellbook is read, and read again whenever you learn a spell: a hunter's
  eight tracks, Find Herbs (Herbalism), Find Minerals (Mining), Find Treasure (dwarves), Sense Undead
  (paladins), Sense Demons (warlocks), and any other spell whose name begins with "Track". Gathering
  comes first in the fan, then the tracks. A character with none of them sees nothing.

## How to use
- Take the tracking spells off your bars if you like: everything is in the icon.
- Key bindings (Key Bindings, "Wayfinder"): open or close the fan; the next tracking.

## Commands
| Command | What it does |
|---|---|
| `/wf` (or `/wayfinder`) | Opens or closes the fan |
| `/wf list` | Lists the tracking skills it found |
| `/wf scale <0.6-2>` | The icon's size |
| `/wf game` | Gives the place back to the game's own icon (again to bring Wayfinder back) |
| `/wf help` | The commands |

## With other addons
- **WIIIUI** moves the game's tracking icon beside its minimap; Wayfinder sits exactly there.
- **Sade Ekran:** the icon sits on the minimap: it stays with `/sade keep character` or `frame`, and
  with `map` it fades and comes back like the minimap's edge icons.
- **Looking Glass, Cinematic Travel:** it steps aside with the rest of the interface.

## Notes
- The game's own tracking icon is silenced while Wayfinder is in its place (it would show the same
  thing under it); `/wf game` gives it back.
- Spell names are the English client's (as in the rest of this install); any spell called "Track ..."
  is found on any client.
- Choosing a tracking costs the global cooldown, as casting it from a bar does. In 1.12 only one
  tracking is on at a time.

## How to install
A new addon: put the `Wayfinder` folder into `Interface\AddOns` and start the game (or `/reload`).

## Changes
See [CHANGELOG.md](CHANGELOG.md).
