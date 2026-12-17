# Fizzwidget Hunter's Helper: changes made in this install

Newest first. The original description is in `README.md` and `readme.txt`. Settings (`FHH_Config`,
`FHH_AbilityInfo`, `FHH_NewInfo`) keep the same form; the third-party version number is unchanged.

## 11 Dec 2026 review
- **`/hh find` in an unknown land (HuntersHelper.lua):** somewhere not in the land tables (a dungeon
  missing from them, or a new Vanilla Plus land) the search should start from your race's home. The
  night elf race was compared as "Night Elf", but the game gives "NightElf", so night elf searches
  started next to Ironforge (Dun Morogh) instead of Teldrassil. Both spellings are recognised now; the
  search starts next to Teldrassil (Darkshore).

## 11200.3: Vanilla Plus pet families
In Vanilla Plus every family has its own ability and strengths and weaknesses. The facts come from the
game's own data (Vanilla Plus's `patch-3.MPQ`: Spell.dbc and SkillLineAbility.dbc), in
`HuntersHelper_Families.lua`. The community wiki's table is one short on every strength and weakness
(Bear: +25% health in the game, +24% on the wiki); Bash's and Devour's cooldowns are shorter in the game
too (45 s and 2 min).

Nothing is added to every beast's tooltip; the facts show only when asked:
- `/hh pet`: your target's (or your own pet's) family, the family ability (effect, cooldown, Focus, the
  levels its ranks come at), the family's strengths and weaknesses, and the teachable abilities Hunter's
  Helper knows (green: you lack it, grey: you know it). With nothing targeted, every family and its
  abilities.
- `/hh pet <family>`: one family, e.g. `/hh pet bear`. The wiki's names work too (crocodile, scorpion,
  tailstrider).
- It opens in the window where clicked links open (pfQuest's and ShaguTweaks' quest links open there
  too): movable, with a close button. The same command again closes it; it can go in a macro on a key.
- Beast Lore (level 24): two short lines under the tooltip (family ability and cooldown, strengths and
  weaknesses). Not on beasts that read "Cannot be Tamed".
- The code that builds the teachable-ability line moved into `FHH_AbilitiesText` (shared by the tooltip
  and `/hh pet`); the tooltip behaves the same.
- New globals: `FHH_FAMILY_INFO`, `FHH_FAMILY_ALIASES`, `FHH_FAMILY_SKILL_LABEL`, `FHH_FAMILY_LABEL`,
  `FHH_DIET_PATTERN`, `FHH_FamilyKey`, `FHH_FamilyNames`, `FHH_AddFamilyLines`, `FHH_ShowPetInfo`,
  `FHH_AbilitiesText`. Saved variables unchanged.

## Before 11200.3: fixes
- Learning a new pet ability ("You have learned a new spell: Bite (Rank 3)") wiped the learned-ability
  list and filled it with unreadable "Name Rank" text. It now uses the same form as the Beast Training
  scan (`[ability] = {ranks}`); old text entries are cleaned up.
- The Beast Training scan read ranks as one digit ("Rank 10" became 1). Fixed.
- `/hh findall <ability> <rank>` never worked (it read an undefined global `cmd`); it now lists every
  land.
- When a Beast Lore line could not be parsed, the error message itself errored on an undefined
  `critter`.
- `PLAYER_ENTERING_WORLD` was handled again at every loading screen; now only the first time.
- With other addons: after adding lines to a beast's tooltip, `GameTooltip` was resized by hand (+14
  pixels). Now, if shown, `GameTooltip:Show()` lets the tooltip measure itself (the right size with
  ShaguTweaks and other tooltip fonts and looks).
- The shared GFWTable library is the same v6 as in GFW_FeedOMatic (it was v5; the two copies now match).
- Leaked globals removed: `realClass`, `_`, `spellID` (AtlasLoot uses `spellID` too), `numSteps`
  (GFWZones).

## Unchanged
- By default the ability info shows on beast tooltips for every class (the original behaviour). Only
  for hunters: `/hh onlyhunter`; off entirely: `/hh off`.
- The data tables (beasts, lands) are the original 1.12 data; Vanilla Plus beasts missing from them are
  saved into `FHH_NewInfo` by the addon itself when tamed.
