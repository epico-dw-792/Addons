# NewLevelFrame

When you level up, an ornate frame at the top of the screen says "You've Reached / Level N".

**Version** 1.3 · **By** alchem1ster (changed for this install) · **Needs** nothing · **Saved** nothing

## What it does
- Shows on `PLAYER_LEVEL_UP`, in the client's language (English, Russian, German, French, Spanish,
  Korean, Chinese). It fades in over 2 seconds, stays 5, fades out over 2.
- While Cinematic Travel's or ImmersiveDialogUI's black bands are on screen (most often: a quest handed
  in during a dialog makes you level), it is drawn above them; otherwise in the background layer, under
  every other window, without catching the mouse.

## Commands
| Command | What it does |
|---|---|
| `/lvltest` | Shows the frame with your current level |

## With other addons
- ElegantSubZones' place name is at the top of the screen too; a level-up and a new place at the same
  moment overlap for a short while.
- The addon defines a global `print` (it writes to the chat frame). Other addons here use `print` as
  well, so it is left as it is.

## Notes
This folder's `.gitignore` ignores `*.md` files. This README is already in git; a new `.md` file here
must be added by force, e.g. `git add -f NewLevelFrame/CHANGELOG.md`.

## Changes
See [CHANGELOG.md](CHANGELOG.md).
