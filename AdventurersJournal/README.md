# Adventurer's Journal

A diary that writes itself while you play. Open it at the end of the day and you read not a dry log
but a short story in your character's own words. The English is kept simple on purpose.

**Version** 1.8.0 · **By** epico-dw-792 (written for this install) · **Needs** Folio · **Works with** Innkeeper Rumors, Inner Voice, Artisan's Ledger · **Saved** `AdventurersJournalDB` (per character)

A page (1.8):

> *This is where it all started: Teldrassil. I was young, and the world was very wide. I came upon
> Aldrassil, a place I did not know. Conservator Ilthalaine asked me to kill seven Young Nightsabers
> and four Young Thistle Boars.*
>
> *"You have done well, Naisra," Conservator Ilthalaine said when I came back. That was the end of
> "The Balance of Nature". Tenaron Stormgrip thanked me for "Tenaron's Summons", then asked me to fill
> the Jade Phial at the Moonwell. I learned new tricks to teach Cat: a stronger Growl.*
>
> *I fell in Darkshore. A Thistle Bear was too strong for me. I came back from death, weak and cold
> but alive. The hippogryph carried me from Auberdine to Rut'theran Village.*

## What gets written
- **Days:** each calendar date is one page. However often you log in and out, the date goes on in the
  same day; after a long break a line such as *"Later that day I took up the road again in
  Darkshore."* starts a new paragraph. Past midnight a new day begins. A day opens with a morning,
  midday, evening or night line by the hour; with Inner Voice it opens with your character's waking
  thought.
- **Travel:** a land's first visit, going back to a land, places discovered, dungeons. About 45 vanilla
  lands and 24 dungeons have their own short description.
- **Quests:** what you took from whom, what you handed in, what you gave up. Since 1.8 the quest's own
  objective is kept and told as *"X asked me to kill seven ..."* (when it would not read well, the
  quest's name is used); the quest giver's first words when you hand in, if short, are quoted.
- **Fights:** your deaths (by whom, or a fall, drowning, fire), coming back, and rare, elite and world
  boss enemies (each the first time it is killed).
- **Loot:** blue and better items, in their colour.
- **Progress:** levels (special lines for 10, 20, 30, 40, 50, 60), new flight points and flights,
  reputation standings, a new home inn, new spells, trades at 75/150/225/300, your first 1, 10, 50, 100,
  250, 500, 1000 and 5000 gold.
- **Companion (1.7):** a hunter's pets. One looking-back line for the pet you already had, a line for
  every newly tamed pet (name, kind, land) and a line for each time your pet falls (with the place).
- **Your own notes:** the *Add note* button in the book, or `/journal note ...`.

## How it is told (1.8)
The journal keeps what happened as data and tells it when you read it, so every old page reads the new
way too. Before a day is told it is tidied: a break with nothing after it, a land you only passed
through, "discovering" the land you just entered, and a hand-in written twice are left out (nothing is
removed from the save). Then each entry is told with an eye on the one before and after: handing in a
quest and taking the next from the same person is one sentence (with the reward); a chain that goes on
under the same name says so; tasks taken one after another get "Before I could leave ..." and
"Nearby ..."; hand-ins one after another "Then I went to ..."; a quest done right away "It did not take
long ...". Lessons at the same trainer visit are one sentence, without ranks ("a stronger Raptor
Strike"); a new trade comes with its first recipes; a hunter's pet lessons name the pet. Numbers are in
words ("five tasks"), creatures get an article where they should ("a Thistle Bear", but "Mother Fang"),
a land is "in Darkshore" and a place "at Gnarlpine Hold", and a flight names the land's beast (Alliance:
hippogryph in Kalimdor, gryphon in the Eastern Kingdoms; Horde: wind rider, bat around Tirisfal).

Paragraphs break when the land changes, after four sentences and before a death, so a page reads like
short paragraphs, not a block of text.

## The book
- **With Innkeeper Rumors the journal is the 4th tab of its book** (*Adventurer's Journal*): days on
  the left (newest on top, with that day's land), the day's page on the right. Shift+L, `/journal` and
  Rumors' *Read the Day* button open that tab. The search box reads inside the pages too. At the bottom
  *Today · Add Note · Older · Newer*. For this addon's own window: `/journal window`.
- Without Innkeeper Rumors (or with `/journal window`) its own window opens: Folio's metal frame, a
  torn-edged parchment on dark stone. The two arrows at the top turn pages, with a *Page 3 of 7* counter
  between them; *Today* goes back to today.
- On the paper: the day's title (Morpheus), a small level and land line, a thin rule, then the story
  (plain dark ink, no shadow).
- Drag it to move it; the place is remembered. Esc closes it.
- Key binding: Key Bindings, "Adventurer's Journal", "Open / close the journal".

## Commands
| Command | What it does |
|---|---|
| `/journal` (or `/aj`) | Opens or closes the book |
| `/journal note <text>` | Adds your own line to today's page |
| `/journal day <number>` | Opens that day's page |
| `/journal scale <0.6-1.4>` | The book's size |
| `/journal window` | Its own window, or the Innkeeper Rumors tab |
| `/journal clear confirm` | Deletes every page (cannot be undone) |

## With other addons
- **Inner Voice** gives the waking thought through `AdventurersJournal_SetWakeLine`. Either works alone.
- **ImmersiveDialogUI:** the quest accept and hand-in functions are wrapped in a chain; Immersive's own
  buttons call the same functions, so quests reach the journal either way, and the game's own function
  is always called.
- **Artisan's Ledger (1.8):** if installed, it tells whether a learned spell is a recipe (it has a
  remark for every 1.12 recipe), so the journal writes "I learned to make ...". Without it the journal
  still works.
- **Innkeeper Rumors, pfQuest, Cinematic Travel:** no shared globals or frame names; flights are followed
  through `TakeTaxiNode`, independently of Cinematic Travel.
- **pfQuest, AI_VoiceOver, Innkeeper Rumors** wrap `AbandonQuest` / `GetQuestReward` too. The journal
  puts its wrapper outermost after the game loads (`VARIABLES_LOADED`) and always calls the previous one;
  the chain does not break.
- In chat it writes only its own short "Journal:" notes (e.g. "written down."); it sends nothing to
  anyone.

## Changes
See [CHANGELOG.md](CHANGELOG.md).
