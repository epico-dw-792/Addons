# pfQuest [Vanilla Plus DB]

The **Vanilla Plus** (vanillaplus.org) database for pfQuest. Source:
https://github.com/hawaiisa/pfQuest-vanillaplus

**Version** 1.0.1 · **By** hawaiisa, with Bennylavaa and Voronwion (changed for this install) · **Needs** pfQuest, an enUS client · **Saved** `pfQuest_vanillapluscount` (account-wide)

## What it does
- Adds Vanilla Plus's own quests (the "Broken Key" chain, "The Lingering Mother", "Kodo Hunt", "Duty of
  the Light" and more), NPCs, objects and items to pfQuest's database. Fixes the places of NPCs the
  server moved and removes flight masters it took out.
- Merges this data into pfQuest's own tables (`pfDB[...]["data"]`, `pfDB[...]["enUS"]`, `pfDB["meta"]`)
  while the game loads, so pfQuest's map, quest log, database browser (`/db show`) and addons that read
  pfQuest's data (Innkeeper Rumors) see Vanilla Plus quests too.
- **Quests started by an item:** for quests started by a dropped item, it puts a "quest here" mark in
  the land of the creature that drops it most; the mark's tooltip lists which creatures drop it (with
  level and drop rate).
- Inside an instance (dungeon or battleground), it turns minimap marks off on maps with continent
  number 3 and up (the server's own).

## How to use
It has no commands, key bindings or settings of its own; everything goes through pfQuest (`/db`,
`/pfquest`, `/shagu`, `/pfdb` and the minimap button).
- **Map marks:** item-started quest marks follow pfQuest's quest giver settings: none at all with
  "Display Available Quest Givers" off, and "Display Low Level Quest Givers", "Display Level+3 Quest
  Givers" and "Display Event & Daily Quests" apply to them too. For an RPG-style, quiet map, turn them
  off in pfQuest; nothing to turn off here.
- **`/db query`:** asks the server for your finished quests and **replaces** pfQuest's quest history
  (`pfQuest_history`) with that list. It sends the `.queststatus` server command on the guild channel.
  If the server lacks the command or does not answer within 3 seconds, your history now **stays as it
  is** (it used to be wiped). On a server that does not know the command the text may show in guild
  chat; whether Vanilla Plus supports it could not be checked here.
- **Saved data:** `pfQuest_vanillapluscount`, the number of known Vanilla Plus quests. When it changes
  (a new version), pfQuest's quest cache (`pfQuest_questcache`) is reset once; the history is not
  touched.
- It shares version info with group, raid and guild members and tells you once in chat if it sees a
  newer one.

## With other addons
- **pfQuest:** it wraps these pfQuest functions (always calling the previous one):
  `pfDatabase.SearchQuestID`, `pfDatabase.SearchQuests`, `pfDatabase.BuildQuestDescription`,
  `pfMap.NodeEnter`; it replaces `pfMap:HasMinimap` and `pfDatabase:QueryServer`.
- **Innkeeper Rumors** reads pfQuest's database and detects by itself whether the Vanilla Plus data was
  merged. The way of merging (the same reference written into the tables) is kept. With the fixed
  `meta` merge Innkeeper Rumors knows every flight master.
- No global name clashes with other addons (only the `pfQuest_vanillapluscount` saved variable).

## Changes
See [CHANGELOG.md](CHANGELOG.md) for the changes made in this install.
