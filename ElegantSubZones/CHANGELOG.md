# ElegantSubZones: changes made in this install

Newest first.

## 1.1 · 11 Dec 2026
- Place names did not show in flight. Cinematic Travel's bands are in the HIGH layer and 18% of the
  screen; at this install's UI scale (0.64) the top band reaches 216 units down, and this text sat
  between 150 and 232, in the lower MEDIUM layer: behind the band. Now, while a flight's or a dialog's
  bands are on screen, the text is in the DIALOG layer, above the band. Without bands nothing changed
  (place, size, colour, timing).

## Before 11 Dec 2026
- Removed the per-frame "guard": `SetText` was already emptied, so it only ran for nothing every frame.
- The game's text is switched off while the interface loads (no flash at login), once.
- A new land shows its name, the subzone and the PvP status (before only the subzone showed, never the
  land). Buildings and caves (`ZONE_CHANGED_INDOORS`) were added.
- The order with ZoneIntro (see the README).
- The animation function is no longer created anew for every message.
