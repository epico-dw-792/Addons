# Adventurer's Journal: changes

Newest first. Written for this install.

## 1.8.0 · 17 Dec 2026: a narrator, not a list
- **Asked for:** the journal wrote robotic lines ("I did this quest, he asked me that, I slept, a new
  day"); it should read like an adventurer's, an RPG character's diary.
- **Why:** every entry was told alone, always in the same mould: five "X asked for my help. The task:
  "Y"." in a row; handing in and taking the next from the same person made two sentences and the same
  name twice; a chain under one name ("Taming the Beast" three times) read "done / new task: the same
  name". Lessons read "Growl (Rank 1), Growl (Rank 2)", "Parry (Passive)", "Cooking (Apprentice )".
  "After a rest I set out ..." lines with nothing after them, lands only passed through, "I found
  Darnassus", a hand-in written twice, "There was 5 tasks", "Thistle Bear was too strong" and "at
  Darkshore" spoiled the page too.
- **The narrator** (the records are the same; only the telling changed): see "How it is told" in the
  README.
- **New records** keep the quest's objective and the quest giver's short first words on hand-in; learned
  recipes are marked.
- Every old journal reads the new way. The objective and the giver's words exist only for quests taken
  after 1.8.

## 1.7: companion
- Your pet goes into the journal (see the README). `pets` and `petsSeen` were added to the saved data.

## 1.6: its own window in the Folio look
- Its own window (without Innkeeper Rumors, or with `/journal window`) has the metal frame: a leather
  diary in the ring, a red X; a torn-edged parchment on dark stone, the page counter between two arrow
  buttons at the top, red *Today* and *Add note* buttons at the bottom. Needs Folio.

## 1.5: one date, one day
- A page is a calendar date, not a session. Logging in again the same day continues the same page.
  After a break of over 20 minutes a "Later that day ..." line and a new paragraph. Playing past
  midnight, the new date is a new day.
- Old journals are fixed once: days with the same date are merged under the first, with a return line
  between; extra days with nothing in them (only a waking thought) are removed. No line of yours is lost.

## 1.4: the 4th tab of Innkeeper Rumors' book
- With Innkeeper Rumors 2.9 the journal opens in that book's *Adventurer's Journal* tab instead of its
  own window (Shift+L, `/journal`, *Read the Day*). The records are the same.
- Reading functions for the book: `AdventurersJournal_NumDays`, `_DayInfo`, `_DayText`, `_DayAt`. A new
  line updates the book at once.
- `/journal window`: its own window, if you prefer.

## 1.3: readability (the same page layout as Innkeeper Rumors 2.8)
- The story is in plain Friz 13 instead of ornate Morpheus, in dark ink, without a shadow.
- The day's title moved onto the paper (Morpheus 18, dark brown); the faint "Level 8 - Teldrassil" line
  has its own line (Friz 12, darker) with a thin rule below.
- Light colours made for dark backgrounds are darkened on the paper: white item names become ink,
  green ones dark green. Blue and purple keep their colour. Only the page shows them so.
- Where the title was (the dark band) there is now a *Page 3 of 7* counter.

## 1.2: with Innkeeper Rumors
- **Shift+L** opens the journal (Innkeeper Rumors 2.6 gives it Shift+L once, when the key is free or was
  Rumors').
- Asking an innkeeper about work is written down: *"Over a drink, Innkeeper Keldamyr shared the talk of
  Teldrassil."*
- Taking a quest an innkeeper told of writes who told it: *"It was Innkeeper Keldamyr who had put me
  onto it."*
- Handing in writes the reward: *"For my trouble I was given [Gnarled Staff] and 15 silver."* (This part
  works without Innkeeper Rumors.)
- Rumors' Journal tab has a **Read the Day** button that opens the journal at the day the quest ended.

## 1.1
- At login the land's name came empty for a moment, so a day started with no land: the title read
  "Level 7 - , Teldrassil" and waking up was written as travel ("I traveled back to Teldrassil."). The
  day is now completed quietly when the name arrives.
- A day with nothing in it (only a waking thought) is reused at the next login instead of opening a new
  one; short logins no longer pile up empty days.
- "Is this a new character?" is decided on entering the world, not while loading, when the level can
  still read 0. The addon used to think every character it was installed on was new and wrote its first
  lands as "the first time".
- The saved journal repairs itself once: empty lands filled in, wrong "went back" lines and empty days
  removed (the latest day stays). Real records (quests, discoveries) are not touched.

## 11 Dec 2026 review
- **The game's function is always called:** the accept, hand-in, abandon and flight hooks wrote to the
  journal unguarded; an error in the journal would have stopped the game's own function (taking,
  handing in, abandoning a quest, flying). The journal's work now runs in `pcall`, and the game's
  function is always called.
- **No "[]":** if the game had not loaded a reward item yet, its name came empty and "[]" went on the
  page. An item without a name is left out (the same fix as Innkeeper Rumors 3.0.3).
- **"an owl":** pet lines wrote "a owl" for kinds starting with a vowel (a Teldrassil hunter's first tame
  is often a Strigid Owl). Now "an owl" / "An owl". Old lines read right too.

## 1.0
- First version, written for this install.
