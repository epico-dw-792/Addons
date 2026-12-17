# Innkeeper Rumors

A quest board where innkeepers and flight masters tell you about the work in the land as "rumors".
It takes its quest data from **pfQuest** but puts no creature or NPC marks on the map: the point is to
learn about quests by word of mouth, as in an RPG.

**Version** 3.2.0 · **By** epico-dw-792 (written for this install) · **Needs** pfQuest, Folio · **Works with** pfQuest-vanillaplus, ImmersiveDialogUI, WIIIUI, SadeEkran, AI_VoiceOver, Adventurer's Journal · **Saved** `InnkeeperRumors_DB`, `InnkeeperRumors_LastZone` (per character), `InnkeeperRumors_Lore` (account-wide)

## How you hear rumors
- Talk to an **innkeeper** or a **flight master**. The conversation has an "I am an adventurer
  looking for work..." option; choose it and the window opens on the Rumors tab.
  - With ImmersiveDialogUI on, the option is added to its dialog list; otherwise a button appears on
    Blizzard's conversation window.
  - With the flight map (TaxiFrame) open you can ask with the button at the bottom too.
- Rumors are **local** quests only: ones that start in the land and are done in it. Quests far away and
  PvP or battleground quests are hidden (the Filter menu shows them).
- **Shift+L** opens Adventurer's Journal (L opens the quest log). The key is given once, if it is free
  or used to be this addon's; if you bound it to something else it is left alone.

## The window
Everything is in **one open book** in the middle of the screen. Since 3.0 its look comes from **Folio**
(the same as Artisan's Ledger): a dark metal frame, the tab's picture in a gold ring at the top left
(Quests: a blue quest book, Rumors: an ale mug, Journal: a scroll, Adventurer's Journal: a leather
diary), the tab's name on the metal title bar, a red X at the top right. Inside, the modern spellbook:
a wooden strip on top, two parchment pages, a ribbon in the fold.
- **Wooden strip:** the search box and *Filter* on the left, counts at the end of the left page
  ("Quests: 12/20"), a short info line over the right page; the VoiceOver button at the right end.
- **Left page:** a heading with an icon, a curled rule, then the list. The row under the mouse gets a
  soft glow; the selected row a thin gold line. Folding headings have a gold + / -.
- **Right page:** the text of what you selected, under a curled rule. Red buttons at the bottom.
- Thin scroll bars. The tabs hang below the window; the open one is long, with white text.
- All text is in the game's own fonts, dark ink with no shadow: Morpheus headings, Friz Quadrata 13
  text. Tabs: **Quests · Rumors · Journal · Adventurer's Journal** (the last with Adventurer's Journal
  installed).

Drag the book to move it; the place is saved. Esc or the X closes it.
- **Ctrl + mouse wheel** over the book makes it bigger or smaller (0.6-1.5); place and size are saved.
  `/rumors reset window` resets both.
- Folio is an addon with new textures: **quit the game and start it again** once; `/reload` is not
  enough.
- **L** (and the quest log button on the menu bar) opens and closes the window on **Quests**.
- The minimap button, `/rumors` and asking an innkeeper open it on **Rumors**.
- Clicking a quest in the tracker opens the window at that quest.
- If another addon tries to open Blizzard's quest log, this window opens instead, at the same quest.

### Quests: in place of Blizzard's quest log
Everything Blizzard's window has:
- Quests under land headings (click a heading to fold it), level colours, *Complete / Failed / Elite*
  tags, how many in your group are on the quest (hover for names).
- The selected quest's objective, progress counts, the time left on timed quests, money needed, the
  description and **rewards**: choice and given items as Blizzard's own reward buttons (hover for the
  item, Shift-click to link, Ctrl-click for the dressing room), money and a taught spell.
- Buttons: **Show on Map** (pfQuest's map), **Pin / Unpin** (to the top of the tracker), **Share** (in a
  group), **Abandon** (with Blizzard's confirmation, which names the quest items too).
- More: under the quest text, **where the next step is**, updated as you turn and walk (`Next: ~290 yd
  ahead, right - Melenas`, or `Turn in: ...` when ready). If an innkeeper told you of it: *"You first
  heard of it from Innkeeper Keldamyr"*. A quest with no reward says so. A play button on quests with an
  AI_VoiceOver voice. A search box. Right-click a quest to pin or unpin it; Shift-click to link it.
- Headings folded in the game's own quest log are opened, so no quest is hidden from the tracker or
  this list.

### Rumors
What the innkeepers told you. Each row has the level, the title and your live distance.
- Click one and the parchment tells it like a rumor: a line in the innkeeper's voice (*"You didn't hear
  it from me, but Moon Priestess Amara in Dolanaar wants someone to slay six Gnarlpine Ambushers."*;
  each rumor has its own way of being said, and keeps it), who told it, **what it pays**, who to find
  and where, a **live direction from you** (`From here: ~300 yd ahead, right`), who to go to when it is
  done, which quest it follows, the quest giver's own words (*In their own words*) and the task.
- **Pay:** pfQuest's data has no rewards. So the reward is learned when one of your characters sees the
  quest in an NPC's window (offered or handed in) or opens it in the quest log, and it is remembered for
  all your characters. Until then: *"What it pays, nobody could say"*.
- No VoiceOver here: you do not hear the voice of someone you have not met. Voices are on the Quests tab
  only, once you have taken the quest.
- Buttons: **Show on Map**, **Hide Rumor / Restore**, **Mark as Done** (a quest you finished before this
  addon).
- On a row: Shift-click to link, Ctrl-click for "already done", right-click to hide.
- **Filter** menu: far work, low-level rumors, hidden ones (under their own heading), sorting (level /
  distance / name).
- If you have asked no innkeeper yet, it tells you whom to ask.

### Journal
The quests you finished, under the land where you took them (the latest land on top).
- The parchment tells each like a diary page, in words chosen for that quest, so two pages side by side
  do not read alike: *"I first heard of it from Innkeeper Keldamyr, over a drink. Moon Priestess Amara
  in Dolanaar asked me to slay six Gnarlpine Ambushers. Then I returned to Moon Priestess Amara with the
  news. I came away with [Shimmering Boots] and 15 silver."* Then the giver's last words, how the quest
  began and the task. (Rewards and "who told it" exist for quests handed in after 2.6.)
- **Read the Day:** opens Adventurer's Journal at the day the quest ended.
- **Forget** deletes the entry (old quests saved by pfQuest are deleted from pfQuest).

## Blizzard's quest log
Its window is not changed. `/rumors classic` opens it once; `/rumors questlog` gives L back to it for
good. When open, the next step's place is written under the quest text there too, and "Track Quest"
reads "Pin to tracker".

## The quest tracker
On the **right edge of the screen**, with **every** quest you carry. Like the modern tracker: "Quests"
on a gold bar (with a fold button at its end), "Pinned" / the land's name / "Elsewhere" on dark bars, a
round mark before each quest (dots on one you are working on, a gold "?" on one ready to hand in). All
text is right-aligned against the screen edge (3.1). The tracker is as wide as its longest line (at
least 150, at most 300, `/rumors tracker width`); longer lines wrap. Dragging its title moves it only
up and down, and it never leaves the screen. **Compact layout:** the quest title, then only the work
left, side by side as it fits (`Raven Claw Talisman 0/1,  Black Feather Quill 0/1`). Finished
objectives are not shown; other lands start folded. Direction and distance are in the quest log, not
here. The old long layout: `/rumors tracker full` (back: `compact`).
- **Pinned** quests on top, then the quests of the land you are in, with objectives and counts. Quests
  ready to hand in come first and say to whom.
- Other lands' quests are one line under "Elsewhere"; click to open or close.
- Click a quest to open it in the window. Shift-click to link. **Right-click to pin or unpin.**
- Click the title to fold. Drag the title to move it up or down; it stays where you let go. It does not
  fade while held; if it ever sticks to the mouse, one click anywhere lets go (or by itself after 20
  seconds). **Mouse wheel on the title: text size** (9-16, default 11). Right-click the title: the quest
  log.
- With SadeEkran it fades with the interface. It shows for 6 seconds when a quest moves on, and comes
  back on mouse-over and while the quest log (L) is open. Bags (B), the spellbook or an item on the
  cursor bring the action bars back but not the tracker. While faded, clicks go through to the world.
- Blizzard's own tracker is hidden while this one is on. pfQuest's tracker is already off.

## Commands
| Command | What it does |
|---|---|
| `/rumors` | Opens or closes the window on Rumors |
| `/rumors quests` · `/rumors journal` | Opens it on that tab |
| `/rumors adventure` | Opens it on Adventurer's Journal |
| `/rumors classic` | Opens Blizzard's quest log once |
| `/rumors questlog` | The L key: this window or Blizzard's quest log |
| `/rumors scale <0.5-1.6>` | Window size (Ctrl + mouse wheel too) |
| `/rumors reset window` | Book back to the middle, default size |
| `/rumors board` | The old separate board or the new window |
| `/rumors sort level\|distance\|name` | Rumor sorting |
| `/rumors radius <10-100>` | How far rumors reach |
| `/rumors tracker` | Tracker on or off |
| `/rumors tracker size <9-16>` | Tracker text size (mouse wheel on its title too) |
| `/rumors tracker width <200-420>` | How wide it may grow for long lines (default 300) |
| `/rumors tracker compass` | Directions in the quest log by your facing (ahead/left) or the compass (N/E) |
| `/rumors tracker full` · `compact` | Every objective on its own line, or two lines per quest |
| `/rumors tracker unpin` | Removes all pins |
| `/rumors tracker reset` | Tracker back to its place, size, text size and width |
| `/rumors tracker scale <0.6-1.8>` | The tracker's whole size |
| `/rumors minimap` | Shows or hides the minimap button |
| `/rumors unhide` | Brings back every hidden rumor |
| `/rumors clearjournal` | Empties the Journal |
| `/rumors forget` | Forgets everything the innkeepers told you |

`/rumours` works too.

## With other addons
- **pfQuest / pfQuest-vanillaplus:** quest, NPC and land data come from here, including Vanilla Plus's
  own quests.
- **ImmersiveDialogUI:** the "rumor" option is added to its dialog list.
- **Cinematic Travel:** opens the book at the campfire rest (by the old board's name,
  `InnkeeperRumorBoard`; since 3.0.5 the board answers for the new window when it is open).
- **WIIIUI:** moves the chat windows to the DIALOG layer; the old board opens in DIALOG too. The
  tracker and the quest log read your position without moving the world map; this matters because
  WIIIUI re-lays its action bars on every map change.
- **AI_VoiceOver:** a play button before quests with a voice on the Quests tab and at the top of the
  right page (with VoiceOver's own queue and NPC portrait). Its buttons in Blizzard's quest log stay.
- **pfQuest:** its map opens with "Show on Map". Its buttons and translation in Blizzard's quest log
  keep working; with translation on, no direction line is added there.
- **MinimapButtonFrame:** may collect the minimap button; then open it from MBF's box.
- To record hand-ins it chains a hook on `GetQuestReward`; other addons' hand-in buttons keep working.

## With Adventurer's Journal
With both installed:
- The journal is the book's **4th tab**, *Adventurer's Journal*: days on the left (newest on top, with
  that day's land), the day's page on the right, paragraph by paragraph. The search box reads inside
  the pages. At the bottom **Today**, **Add Note** (Enter writes, Esc cancels), **Older / Newer**.
- **Shift+L** and `/rumors adventure` open the book on this tab; Shift+L closes it when open.
- For the journal's own window: `/journal window` (again to switch back).
- Asking an innkeeper for work goes in the journal: *"Over a drink, Innkeeper Keldamyr shared the talk
  of Teldrassil."*
- Taking a quest an innkeeper told of, the journal writes who told it; handing in, the reward.
- **Read the Day** on the Journal tab goes to the 4th tab at that day's page.

## Saved data
`InnkeeperRumors_DB` and `InnkeeperRumors_LastZone` per character; `InnkeeperRumors_Lore` account-wide
(quest rewards, for all your characters). Data left from 1.x is moved over at the first start.

## Changes
See [CHANGELOG.md](CHANGELOG.md).
