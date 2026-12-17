# ZoneIntro: changes made in this install

Newest first.

## 11 Dec 2026
- The bands are 18% of the screen (they were 22%), the same as Cinematic Travel and ImmersiveDialogUI.
  When a flight's or a dialog's bands are already on screen, no second pair is drawn.
- While you talk to an NPC (an ImmersiveDialogUI window open) the intro waits; it comes when the window
  closes.

## 1.1
- Only 5 lands had a text; every vanilla land and the capitals have one now (the first 5 texts are
  unchanged).
- Fix: every land without a text was still saved as "seen". A land is saved only once its intro was
  really shown. Old saves are moved over once: the 5 lands that had a text stay seen, the rest are
  forgotten so they are shown once (`ZoneIntroDB._version = 2`).
- Removed `PLAYER_STARTED_MOVING`, which 1.12 does not have (it never fired).
- Waits during a fight or while dead; the fade-out starts from the current transparency.
- One waiting frame instead of a new frame for every new land.
- The bands' height is worked out from the screen size each time.
- `ZoneIntroFrame.busy` and `ZoneIntroFrame.zone` for ElegantSubZones (no new globals).
