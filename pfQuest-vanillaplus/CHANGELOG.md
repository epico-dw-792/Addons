# pfQuest [Vanilla Plus DB]: changes made in this install

Newest first. The installed version was 1.0.0; upstream's 1.0.1 fix was taken and the version set to
1.0.1. The other data files are the same as upstream 1.0.1.

## 1.0.1 and local fixes
- **patchtable.lua, the meta merge (upstream 1.0.1):** Vanilla Plus's `meta` table was copied over
  pfQuest's one sub-table at a time, which deleted **flight masters (63 to 1)** and **chests (60 to 1)**
  from pfQuest's tracking lists. It now merges entry by entry (55 flight masters, 61 chests).
- **db/meta-vanillaplus.lua (upstream 1.0.1):** 9 flight masters removed from the server were taken off
  the tracking list.
- **patchtable.lua, `/db query`:** when the server does not answer, the quest history is no longer
  wiped (it was replaced with an empty list).
- **patchtable.lua:** `pfDatabase:SearchQuestID(id)` called without its second argument (meta) gave a
  Lua error.
- **patchtable.lua:** item-started quest marks could take on the colour (red/blue) of the last quest
  pfQuest handled; they are in the normal colour now.
- **patchtable.lua:** item-started quest marks follow pfQuest's quest giver settings (low level,
  level+3, event quests).
- **patchtable.lua:** the quest count check runs once per session, not at every loading screen.
- **Data fixes** (still wrong upstream):
  - `db/units-vanillaplus.lua`: Landro Longshot's Stormwind place `{54, 59, 7, 1519, 1800}` (wrong land:
    7) is now `{54.0, 59.7, 1519, 1800}`.
  - `db/enUS/items-vanillaplus.lua`: item 50002 had no name; now "Tog's Letter" (the objective of "A
    Change of Heart").
  - `db/enUS/quests-vanillaplus.lua`: broken characters (mis-encoded quotes and dashes) in the texts of
    30000 "The Lingering Mother", 30002 "Kodo Hunt" and 30004 "Don't Lose (Part Of) Your Head" replaced
    with plain `"` and `-`.
