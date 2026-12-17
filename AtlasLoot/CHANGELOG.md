# AtlasLoot: changes made in this install

Newest first.

## 11 Dec 2026 review
- `Core\AtlasLoot.lua` (boss list): with the list filtered by Atlas's search box, bag icons and clicks
  went to the wrong boss (in Ragefire Chasm, searching "a" made the Bazzalan row open Taragaman's loot;
  searching "Jergosh" left Jergosh without an icon). The row's place in the full list is used now.
- `Core\AtlasLoot.lua` (recipe links): Shift-clicking a recipe with the chat line open errored when the
  crafted item was not in the client cache. Then the recipe's name is written (with the item cached, an
  item link as before).

## Before 11 Dec 2026
- `AtlasLoot.toc`: removed the UTF-8 BOM at its start (the `## Interface: 11200` line was not read and
  the addon could count as out of date); removed the line for `Bossnames\BossNames.xml`, which does not
  exist.
- Removed the BOM from the Lua files in use (Ace/Babble libraries, language files, ButtonRegistry,
  instances, loot tables). Content unchanged.
- Atlas's functions are replaced only when Atlas is loaded (see the README).
- An invalid map choice in Atlas no longer gives a Lua error (it falls back to the first map). This
  happened, for example, clicking the Uldaman, Upper Blackrock Spire or Zul'Gurub mark of
  ModernMapMarkers.
- If another addon lifted the Atlas window to a higher layer, new boss rows are made in the same layer
  (they were fixed at MEDIUM and could fall under the window).
- The global `strsplit`/`strtrim` are no longer overwritten when they exist; AtlasLoot uses its own
  `AtlasLoot_StrSplit` and `AtlasLoot_StrTrim`. The old `strsplit` returned a table instead of the text
  when there was no separator.
- Search: text with `(`, `[`, `%` gave a Lua error; the search is now plain text.
- The search options menu relied on `string.gmatch`, which 1.12 lacks; it now falls back to
  `string.gfind`.
- Wish list and search results: tables whose parent table was not registered (e.g. Scarlet Monastery
  trash) skipped a category, added another twice and sometimes errored. The table's title (or
  "Unknown") is used now; the "Parent not found" warning is written once per table per session.
- Sending a spell or recipe link to chat always went to /say because of an undefined `channel`; it now
  goes to the last chat channel used, like other AtlasLoot links.
- A chat link for an uncached item errored; `[item name]` / `[item:ID]` plain text is used now.
- Dewdrop-2.0: the hooks that close AtlasLoot's menu when a Blizzard menu opens stopped working once
  SuperAPI's newer Dewdrop loaded; they now ask the current library.
- Globals made local: `i`, `j`, `_`, `button`, `spellID`, `queryitem`, `chatnumber`, `curline`,
  `increment`, `itemID`, `P`, `temp`, `check`, `prefix1/2`, `FilterStatus`, `ClassSubPatterns`,
  `Atlastextbase`, `dataSource_backup`, `quantityFrame`, `itemModified`, `itemRequiredLevel`,
  `pricetext1-5`, `priceicon1-5`.
- `Core\AtlasLoot.xml`: `Vplus.lua` written with its real name (`VPlus.Lua`).
