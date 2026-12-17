# Innkeeper Rumors: changes

Newest first. Written for this install.

## 3.2.0 · 18 Dec 2026: how rumors and tales are told
- **Asked for:** in the review of all addons, the "robotic sentences" fixed in Adventurer's Journal
  were here too. A finished quest's tale (Journal tab) always had the same bones: "X had told me someone
  needed help. I went to Y in Z, who needed someone to ... When it was done I went back to Y. For my
  trouble I was given ...". Page after page read the same. The innkeeper's rumor was one of three
  moulds; numbers were digits ("kill 7 Young Nightsabers"); an objective written to the reader ("use
  your Bundle of Seeds") went into the innkeeper's mouth as "someone to use your Bundle".
- **Rumors:** six ways to say one with a task, six without, two each for the notice board; the quest
  picks which (the same rumor is always said the same way). Small numbers in words ("kill seven Young
  Nightsabers"). An objective with "you / your" is not said; a way without the task is used instead.
- **Tale page:** every sentence (who told me, whom I went to, where I went back, what I got, no reward)
  has three or four ways; each part is picked by the quest, so two tales side by side do not read
  alike. The facts are the same.
- Checked: `test_ir_words.py` (on Window.lua's own code) 10/0; 5 fail on 3.1.0. The older
  `test_ir_review` (version line now 3.2.0) and `test_ir_scene` pass.

## 3.1.0 · 12 Dec 2026: the tracker aligned right
- All tracker text is right-aligned against the screen edge. Quest marks and the title's fold button
  are in one column on the right. The title bar is mirrored, its ornament on the empty side.
- The tracker is as wide as its longest line: narrower for short quests (at least 150), wider for a
  long line but at most 300; longer lines wrap as before. Anchored to the right edge, it grows and
  shrinks to the left; it does not move.
- `/rumors tracker width <200-420>`: how wide it may grow (default 300). `/rumors tracker reset` resets
  it too.

## 3.0.6 · 12 Dec 2026
- Talking to an NPC with the quest window open, ImmersiveDialogUI hides the window. A quest taken or
  handed in meanwhile did not refresh it, so after the conversation it came back with the old list (no
  new quest, the handed-in one still there) until the next quest change. The same for flights and
  Alt+Z. A change while hidden is now noted and the window refreshes once when it comes back.

## 3.0.5 · 11 Dec 2026 review
- **Campfire (Cinematic Travel):** Cinematic Travel opens and closes the book by the old board's name
  and asks "is the board open". Since 2.5 rumors open in the new window, so the board always looked
  closed: sitting at a fire hid the interface for a moment and brought it right back, and the calm mode
  never started. The board now says "open" while the new window is open, and Cinematic Travel's close
  request closes the window; in a land with no rumors heard, the book opens on Quests.
- **Taking a quest:** the look-up of "which innkeeper told of this" was unguarded; an error there would
  have stopped the quest from being taken. It now runs in `pcall`; the game's `AcceptQuest` is always
  called.
- **A refused hand-in:** who told you of a quest was forgotten the moment you pressed hand in. If the
  game refused (full bags), it was lost: "You first heard of it from ..." in the quest log and "... had
  told me" in the journal were gone. It is now forgotten only when the quest really leaves the log.
- **Version:** `/rumors` help said "v2.9.0"; it now matches the .toc.

## 3.0.4
- Opening bags (B) made SadeEkran bring the bars back, and the tracker came with them. The tracker now
  stays hidden; it shows on mouse-over or with the quest log (L) open. Fights, targets, casting and Alt
  bring it back as before. Needs SadeEkran 1.0.6.

## 3.0.3
- When the game had not loaded a reward item yet, its name came empty and was saved as "[]"; the rumor
  said "They say it pays [] or [], your pick". An item without a name is no longer saved, and an
  incomplete record does not overwrite a named one. Old nameless records read "your pick of two
  things" until the items are seen.

## 3.0.2
- The pictures in the ring are the same size. The Journal's picture is a scroll, unlike Adventurer's
  Journal's leather book. Land headings in lists sit on a thin strip.

## 3.0.1
- The ribbon in the fold is right (Folio 1.1). The picture beside the left page's heading matches the
  ring on every tab.

## 3.0.0
- A new look with **Folio** (a new shared addon; Artisan's Ledger and Adventurer's Journal wear it
  too): metal frame, portrait ring with the tab's picture, red close button, hanging tabs, spellbook
  pages and ribbon, search and filter on a wooden strip, curled-rule headings, red buttons, thin scroll
  bars. The tracker has a gold title bar, group bars and quest marks. The old board is in the metal
  frame too. The window is 1000x560. `/rumors tabs` is no longer needed.

## 2.9.0
- Adventurer's Journal became the book's 4th tab (Shift+L opens it, Read the Day goes there, Add Note
  writes your line). The real cause of the tracker sticking to the mouse: while dragging, the cursor
  slid off and SadeEkran faded it; a faded tracker stops listening to the mouse and never heard the
  button go up. It no longer fades while held; if it sticks anyway, one click lets go.

## 2.8.0
- The window is one open book: a leather binding, left and right leaves, the spine between, drawn by the
  addon, not blurred. No double portrait or title. All text in dark ink with no shadow, no bold or faint
  text (the same in Adventurer's Journal 1.3). Ctrl + mouse wheel scales the book; it is bigger than
  before. Fixed the tracker sometimes following the mouse after being let go.

## 2.7.0
- Redrawn: two book pages side by side, Blizzard's book and letter art at its own size, no see-through
  parts; list and text in dark ink on parchment. VoiceOver only on Quests. The tracker is fixed to the
  right edge (moves up and down), wraps long text, and direction and distance are only in the quest log.
  Removed the "·" sign the game font lacks.

## 2.6.0
- Quests is the first tab. The cobwebbed dark part over the parchment was cut; the window grew a little.
  VoiceOver buttons do not stay on empty rows and are not on rumors. A quest with no reward says so.
  Rumors and the Journal are written like stories; rewards are learned and remembered; who told you of
  a quest goes to the quest log and the journal. The compact tracker. Shift+L went to Adventurer's
  Journal; the two addons were linked.

## 2.5.0
- One window: rumors, the quest log and the journal in the same window in the middle of the screen. L
  opens its Quests tab, which does everything Blizzard's quest log does (rewards, time, group, Share,
  Abandon). 2.4's quest log tabs and longer list were removed.

## 2.4.1
- A step back: the board opens in the middle again (Shift+L, minimap, innkeeper). Blizzard's quest log
  is left alone: the tabs and the longer list are off by default. The tracker, the hand-in memory and
  the direction line stayed.

## 2.4.0
- Rumors and the journal inside the quest log (L): Quests / Rumors / Journal tabs. Rumors in the
  innkeeper's voice, live distance and direction. AI_VoiceOver buttons. The journal remembers the
  hand-in (to whom, where, last words). The next step's place under the quest text; "Track Quest"
  became "Pin to tracker". Tracker: smaller adjustable text, pinning, a live direction by your facing.
  The tracker no longer resets the world map every 1.5 seconds (each reset could fire
  WORLD_MAP_UPDATE, on which WIIIUI re-lays its action bars). The old board stays as `/rumors board`.

## 2.3.0
- An on-screen quest tracker (`Tracker.lua`). The quest log list has 16 rows instead of 6
  (`QuestLog.lua`). A bigger board: text two points larger, wider rows, default scale 1.1 (up to 1.6
  with `/rumors scale`). The Shift+L shortcut.

## 2.2.2
- With ImmersiveDialogUI on, the extra "Ask about rumors" button on the left of the screen was removed;
  the rumor option is only in the dialog list. Quest givers in a capital no longer have an empty place
  (from Dolanaar, Sister Aquinne reads "Darnassus").

## 2.2.1
- The board moved to the DIALOG layer; WIIIUI's chat windows no longer cover it.

## 2.0-2.2
- Rewritten: the local quest filter, the PvP filter, "done" marks, a hidden-rumors section, pfQuest's
  history in the journal, Vanilla Plus data, speed-ups.
