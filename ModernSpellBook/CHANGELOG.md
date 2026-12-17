# ModernSpellBook: changes made in this install (1.5.5-VP)

Newest first. Source: https://github.com/vegeta1k95/ModernSpellBook (1.5.4-TW, for Turtle WoW): a
modern two-page spellbook and a modern talent window with the three trees side by side.

## Why most of it works as it came
- Talent trees are read from the game itself (`GetTalentInfo`), not from a fixed list. The Vanilla+
  client (patch-3.MPQ) gives the game its new trees; V+ trees are 7 rows by 4 columns too, which the
  addon's grid fits.
- Unlearned spells are read from the trainer's list, so V+'s spell list comes by itself (visit your
  class trainer once).
- Turtle WoW's Mounts / Companions / Toys tabs do not exist in V+; the addon already skips them when
  missing.

## How to use the additions
- `/msb check`: what the game knows for each talent tree: talents shown, without a name, missing a
  prerequisite.
- **Ctrl + mouse wheel** scales the spellbook and the talent window (0.5-1.5; place and size saved).
- Other commands (from upstream): `/msb` (modern or Blizzard's spellbook), `/msb talents` (modern or
  Blizzard's talent window), `/msb rescan` (forgets the trainer's list until the next visit), `/msb
  reset` (resets settings). The cog in the book: unlearned spells, highlights, text size, light or dark
  text.

## 12 Dec 2026
- **The talent tree no longer misses a change made while hidden.** If the interface was hidden for a
  while with the tree open (a conversation, a flight, Alt+Z) and your points changed meanwhile (levelling
  up while talking), the tree came back with the old points. It is now marked "needs refresh", as the
  spellbook is, and refreshes once when it comes back.

## 11 Dec 2026 review
- **Empty action slots stayed shown:** closing the book hid the extra action bars' grid twice (our window
  plus Blizzard's `SpellBookFrame_OnHide`), and the hidden open-and-close at login hid it once more. The
  count went below zero, and after the book had been opened once the extra bars' empty slots stayed on
  screen. The grid is now shown once per opening and hidden once by Blizzard's on close
  (`MSB_Spellbook.lua`, `MSB_Settings.lua`; `/msb` uses the same function when switching back,
  `MSB_SlashCommands.lua`).
- **Cooldowns never showed on spell icons:** in 1.12 `GetSpellCooldown` wants the book index, not the
  spell name; asking by name always errored and was silently swallowed. It now asks by index, only while
  that index still holds the same spell, and handles the time only when it changes (`MSB_SpellItem.lua`).
- **Passive spells:** the 1.12 name is `IsSpellPassive`; only spells whose rank was exactly "Passive"
  counted as passive, so "Racial Passive" ones (Nature Resistance) were drawn as usable spells. They are
  among the passives now (`MSB_Compat.lua`).
- **The page-turn sound** did not play: in 1.12 the sound is "igAbiliityPageTurn" (double i). Fixed.
- **Shift-click a spell into chat:** on an unlearned (grey) spell it gave a Lua error; without
  SuperWoW's spell IDs the book index went into a wrong link. Both now write the spell's name.
- **Pet tab:** when the pet left (died, dismissed) with its tab open, the class tab opened but did not
  look selected and the last tab was not saved. Fixed (`MSB_Tabs.lua`).
- **The talent window's place and size** were saved but not restored at login (the window is made
  before the settings are read). The saved place and size are used at the first opening now
  (`MSB_TalentTree.lua`).
- After `/msb reset`, without a `/reload`, "Spell icon frame" in the cog menu gave a Lua error; the
  reset now writes those defaults too.
- The global `spells` (by mistake) made local.

## 1.5.5-VP
- **Missing talents:** the addon draws every talent the game gives. When the game knows a talent's place
  but not its name (the talent table is newer than the spell data), neither this window nor Blizzard's
  can show it. The window now says so at the bottom ("N talents are missing from your game's data");
  `/msb check` gives the detail per tree. The fix is in the game files: an up-to-date `patch-3.MPQ`
  (vanillaplus.org) and no other patch file loading over it in the Data folder.
- **Arrows:** only real prerequisite arrows are drawn; none when the talent they come from is not in the
  tree (no more arrows from empty space). The decorative lines between talents are off by default (they
  were taken for arrows); turn them on in the settings (*Grid lines*).
- **Readability:** talent icons are bigger (30 to 38, key talents 34 to 42). Rank numbers grew from 9 to
  12, with an outline, in Blizzard's colours: green when you can spend, gold when full, grey when locked.
  Key talents with several ranks show the number too. Tree titles are 17, outlined.
- **Size:** Ctrl + mouse wheel scales both windows (0.5-1.5, saved). The resize grip at the bottom
  right is visible now (it was invisible) and goes up to 1.5 instead of 1.2. The wheel alone still turns
  pages in the book.

## 1.5.4-VP
- **Spec introductions rewritten for V+** (`Talents/MSB_TalentTree.lua`, `SPEC_DESCRIPTIONS`, 27 specs).
  For example: Survival is melee now, Protection Paladin a raid tank (Second Wind), every Crusader
  Strike in Retribution speeds up the next, Enhancement DPS or tank, Disc/Holy can deal damage with
  Smite, Prayer of Healing hits the whole group, Arcane's Brilliance Aura, Drain Soul a short finisher,
  Demonology pets can tank, Moonkin Form earlier, Cloak of Shadows at 21 points, Adrenaline Rush grants
  fear immunity, Blade Flurry every 30 seconds.
- **Window layer:** WIIIUI puts its chat windows in the DIALOG layer, so the spellbook (HIGH) and the
  talent window (HIGH) could fall under the chat. Both moved to DIALOG (like Innkeeper Rumors' book).
  Blizzard's close button was raised to stay over the book.
- `ModernSpellBook.toc`: version `1.5.4-VP`.

## With other addons
- **SadeEkran 1.0.5:** the spellbook was already known (ModernSpellBook opens inside Blizzard's
  `SpellBookFrame`); the new talent window (`ModernTalentTreeFrame`) was added. With either open the
  interface does not fade, so you can drag spells to the action bars.
- **WIIIUI:** its book and talent buttons call Blizzard's `ToggleSpellBook` / `ToggleTalentFrame`;
  ModernSpellBook takes these over, so the buttons and the P / N keys open the new windows.
- **SuperAPI:** the spell ID shown in Blizzard's spellbook does not show in the new book (a small gap).
- No other addon uses `/msb`.
