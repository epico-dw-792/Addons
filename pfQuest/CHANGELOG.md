# pfQuest: changes made in this install

Newest first. This pfQuest matched the official **7.0.1** release (shagu/pfQuest, tag `7.0.1`): no local
code changes, and `db/` was the 7.0.1 release package's (minified) database. Upstream `master` has 12 more
commits after 7.0.1; only their bug fixes were taken, not the visual changes (icon sizes, fade
distances, the minimap arrow's layer). Default settings and your saved data (`pfQuest_config`,
`pfQuest_history`, `pfQuest_track` ...) are unchanged. The files in `db/` were not touched.

## 11 Dec 2026: English database only
`pfQuest.toc` now loads only `init\data.xml`, `init\enUS.xml` and `init\addon.xml`; the `init\koKR.xml` to
`init\ptBR.xml` lines were removed. This is the layout of pfQuest's official "pfQuest-enUS" package: the
databases of 8 languages that are never read (about 27 MB of text) no longer load into memory at every
login, so logins and `/reload` are shorter.
- Why it is safe: the client language is enUS (`Config.wtf`: `PreferedLocale "enUS"`) and pfQuest's
  "Translate" setting is not used (Naisra: "Reset Language"). pfQuest-vanillaplus loads only
  `enUS-vanillaplus` and checks other languages with `if pfDB[db][loc]`.
- Side effect: the "Translate" menu in the quest window no longer lists other languages (pfQuest itself
  drops languages that are not loaded, in `database.lua`).
- The language folders under `db/` are still there; to undo, put the 8 lines back under the
  `init\enUS.xml` line.

## 11 Dec 2026 review
- **quest.lua, folded headings:** when a land heading in the quest log is folded, the game hides its
  quests from the list. pfQuest took them for "gone from the log", wrote them to `pfQuest_history` as
  **completed** and removed their map marks (unfinished quests looked "done" in pfQuest's and Innkeeper
  Rumors' journals). With the heading folded they now count as in the log and are not written as done. A
  quest really handed in is still recorded (if handed in while folded, when the heading opens or goes
  away).
- **tracker.lua, a quest under a folded heading:** it has no index in the log, so right-clicking it in
  the tracker now does nothing (no `SelectQuestLogEntry` with an empty index).
- **quest.lua, "Enable Quest Log Buttons":** turning this on in the settings window in the game made every
  quest log update error until the interface reloaded (the buttons are made only at login). No error now;
  the buttons show after "Save & Close" (a reload).
- **tracker.lua, the hidden tracker:** even with pfQuest's tracker off (it is off on Naisra) every
  `QUEST_LOG_UPDATE` / `QUEST_WATCH_UPDATE` / `QUEST_FINISHED` recalculated each row and sorted and laid out
  all rows. That is skipped while the tracker is hidden; all rows refresh once when it opens. The look is
  the same.
- **map.lua, world map marks:** the map refreshed by the land's index only; moving to a land with the same
  index on the other continent (a hearthstone or a ship) left the previous land's marks on the new map in
  wrong places until the next mark change. The continent is compared too now.
- **map.lua, creature tooltips:** when all of an addon's marks were removed (`/db clean`, "Reset", "All
  Quests / Tracked / Hide Quests" in the world map menu, closing the tracking list) the quest lines in
  creature and object tooltips stayed, so removed quests lingered there. And removing one title (Innkeeper
  Rumors' "Show on Map" clean-up) also removed the same quest's log progress lines from tooltips. Only the
  removed addon's tooltip entries are removed now.
- **map.lua, Shift-click:** Shift-clicking a map mark added without an addon name (e.g. one shown by
  clicking a quest in pfQuest's journal) removed **every** mark on the map (quests, innkeeper tracking,
  searches). Only that mark is removed now.
- Checked: tests in `a_pfquest/tests/` (Lua 5.0).

## Before 11 Dec 2026
### Fixes
- **database.lua:** `pfDatabase:SearchMetaRelation` errored while the player's faction was not known yet
  (`UnitFactionGroup` empty, e.g. while tracked flight master or chest lists were restored at login).
  (upstream 3dd8cc5)
- **database.lua:** failed quests showed on the map with the "ready to hand in" icon (a gold ?). They are
  grey now. Upstream's fix for NPC hand-ins (104f356) was taken, and the same was applied to quests handed
  in to objects.
- **map.lua / tracker.lua:** the same bug: failed quests showed `[?]` in map tooltips and 100% done in the
  world map's quest list.
- **config.lua:** turning off "Enable Minimap Button" did not hide the button: the code looked for its old
  name (`pfBrowserIcon`); since 7.0 it is `pfQuestIcon`.
- **quest.lua:** clicking the chat link of a quest with no level in the database (there are 15) errored.
- **route.lua:** with the quest arrow on, its title and text were rebuilt every frame (`lasttarget` was
  never set). They refresh only when the target changes now (no needless work and garbage per frame).

### Speed
- **map.lua:** `pfMap:GetMapIDByName` (land ID from land name) caches its result. While moving, the
  minimap refresh scanned the 1081-entry land table up to 20 times a second. The cache resets itself if
  the table changes; results are the same.
- **map.lua:** the land look-up made whenever a tooltip (GameTooltip) opens now runs only if the tooltip
  belongs to a creature or object pfQuest knows.

### Other addons and leaked globals
- **map.lua:** the globals `r`, `g`, `b` made local. WIIIUI uses globals of the same names; they no longer
  overwrite each other.
- **route.lua:** `target` and `cell`, written every frame as globals, made local. (The global function
  `modulo` stays.)
- **database.lua:** the global `xmax` made local (a typo: `ymax` was declared twice).
- **compat/pfUI.lua:** the globals `_` and `class` made local.
- **tracker.lua:** the global `tracker` made local. The frame is still reachable as `pfQuest.tracker` and
  `pfQuestMapTracker`.
- **quest.lua:** the `AbandonQuest` and `QuestLog_Update` hooks pass their arguments to the previous
  function in the chain and return its values (AI_VoiceOver hooks these two too).
- **quest.lua:** with "Quest log level" on, pfQuest rewrote the quest log titles and removed the space
  AI_VoiceOver leaves before a title (the play button's place), so the button sat on the `[level]` text.
  That space is kept now. With the option off (the default) nothing changes.

### With other addons in this install
- **pfQuest-vanillaplus** adds Vanilla Plus quests and NPCs to pfQuest's database while loading and wraps
  some pfQuest functions.
- **Innkeeper Rumors** uses `pfDB`, `pfQuest.questlog`, `pfQuest_history`, `pfDatabase:SearchQuestID`,
  `pfDatabase:GetBestMap`, `pfMap:ShowMapID`, `pfMap:DeleteNode`; all are kept as they were.
- **ModernMapMarkers** aligns its drop-down with pfQuest's world map menu (`pfQuestMapDropdown`) and reads
  the `pfUI`/`pfUI_config` tables (pfQuest makes them without pfUI).
- **MinimapButtonFrame** may collect pfQuest's minimap button (`pfQuestIcon`); it does not touch map pins
  (`pfMiniMapPin...`).
- **ShaguTweaks** leaves quest links to pfQuest when pfQuest is loaded.
- **SuperAPI / ShaguTweaks:** the `SetItemRef` hooks are chained; non-quest links are passed on to them.
