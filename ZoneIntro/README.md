# ZoneIntro

The **first** time you enter a land, black bands slide over the top and bottom of the screen, its name
appears in large letters, and below it a short text tells the land's story.

**Version** 1.1 · **By** Mert (changed for this install) · **Needs** nothing · **Saved** `ZoneIntroDB` (account-wide: which lands were shown)

## What it does
- About 1.5 seconds after you arrive it fades in, stays 7 seconds and fades out. Each land is shown
  once.
- Every open land of the Eastern Kingdoms and Kalimdor has a text, and so do the six capitals
  (Stormwind City, Ironforge, Undercity, Orgrimmar, Thunder Bluff, Darnassus). Dungeons and
  battlegrounds have none.
- Not during a fight or while dead (a ghost): it waits until the fight is over (at most 2 minutes). A
  fight that starts during the intro ends it at once.
- Leave the land while it waits and it is not shown and not counted; it comes the next time.
- While you talk to someone (an ImmersiveDialogUI window is open) it waits, and comes when the window
  closes.
- It never catches the mouse; clicks go through to the world.

## Commands
| Command | What it does |
|---|---|
| `/zi` (or `/zoneintro`) | Lists the commands |
| `/zi test` | Shows the intro of the land you are in (not counted as seen) |
| `/zi reset` | Forgets what was shown: every intro comes once more |

## With other addons
- **ElegantSubZones:** ZoneIntro shows a land's first visit, ElegantSubZones every other place name.
  While an intro waits or plays, ZoneIntro sets `ZoneIntroFrame.busy = true`; ElegantSubZones waits, and
  afterwards shows only the subzone's name. Details in ElegantSubZones' README.
- **Cinematic Travel:** flying over a land for the first time shows its intro during the flight (the
  intro is in the FULLSCREEN layer, above the flight's bands). Bands already on screen (a flight or a
  dialog) are not drawn twice. The bands are 18% of the screen, the same as Cinematic Travel's and
  ImmersiveDialogUI's.

## Changes
See [CHANGELOG.md](CHANGELOG.md).
