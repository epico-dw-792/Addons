# Cinematic Travel: changes made in this install

Newest first.

## 1.1
- Esc brings the interface back (for that flight, or ends the camp fire mode); only a real Esc counts.
- The sit-by-the-fire button, with `/ctravel sitbutton on|off`.
- The bands are 18% of the screen, the same as ImmersiveDialogUI's and ZoneIntro's.

## Before 1.1
- When the flight and camp fire modes overlapped (taking a flight while at a camp fire), the list of
  hidden frames was reset and those frames never came back (an invisible interface). Now there is one
  list and one place that decides; when both modes are over, everything comes back.
- Every hidden frame is remembered: closed by its owner during the mode, it stays closed; opened by its
  owner or you, it stays visible. Other addons' replacements of a frame's `Show`/`Hide` are kept.
- Confirmation pop-ups, place names and timer frames are no longer hidden; more NPC windows are on the
  never-reopen list.
- The interface comes back on logout and `/reload`; death and a fight end the camp fire mode at once;
  an error while reopening one frame does not stop the rest.
- After closing the book, standing up with X started the mode again (`SitOrStand` toggles). Whether you
  sit is tracked now (walking, `/stand` and the "must be standing" error update it).
- Without Innkeeper Rumors, or when the book could not open, the interface was hidden for half a second
  and came back; now it is not hidden at all. The mode closes only the book it opened itself.
- The bands are anchored to both screen edges (full width at any UI scale or resolution).
- The buff-scanning tooltip is re-anchored before every scan (it came back empty once it lost its owner).
- The `SitOrStand` and `DoEmote` hooks are fully chained.
- New: `/ctravel`, `/cinematictravel`.
