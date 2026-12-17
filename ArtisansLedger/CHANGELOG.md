# Artisan's Ledger: changes

Newest first. Written for this install.

## 1.2.1 · 17 Dec 2026: every recipe has its own remark
- **Asked for:** only Cooking and First Aid recipes had remarks of their own; the other trades used 4-8
  shared lines per trade. "Write them wherever you can."
- **Recipe names** come from the game's own data (1.12 `Spell.dbc` and `SkillLineAbility.dbc`), limited
  to recipes in AtlasLoot's (Vanilla+) crafting lists, that is, recipes you can learn; names exactly as
  the window shows them (e.g. `Enchant  Weapon - Spell Power` with two spaces, `Smelt Copper`,
  `Transmute: Arcanite`).
- **1173 new remarks:** Alchemy 112, Blacksmithing 239, Enchanting 155, Engineering 162, Leatherworking
  233, Tailoring 225 (the Gordok Ogre Suit shares Leatherworking's), Smelting 12, Poisons 21, Cooking 16.
  All English, plain ASCII, at most 101 letters (two lines on the page); none repeats. Game facts I was
  not sure of (what a weapon does) were left out.
- **Fix:** 1.2.0's remark for `Mithril Head Trout` never showed (the game calls it `Mithril Headed
  Trout`); `Juicy Bear Burger` and `Charred Bear Kabobs` are not in 1.12 and were removed.
- The trades' shared lines stay, for recipes a server adds.
- Checked: `test_ledger.lua` 143/0 (7 of the 8 new checks fail on 1.2.0); all 1255 recipes get their
  own remark; the longest one was drawn on the page and fits two lines.

## 1.2.0 · 17 Dec 2026: skill dots, reagent state, recipe remarks
- **Asked for:** you could not tell how much skill a recipe gives (orange, yellow, green, grey) or
  whether you have the reagents; "Making it will often teach you something" on the right page was hard
  to read and dull.
- **Why:** the colours worked, but they had been darkened so much for the paper that yellow, orange and
  brown looked alike. A recipe without reagents looked the same, only without a count. The remark was one
  of four fixed lines, chosen by difficulty, in dark yellow.
- **List:** a small bead before every recipe (`Textures\dot.tga`, white with a dark edge, tinted with
  the game's TradeSkillTypeColor). The name in plain ink; without reagents it is faded; the makeable
  count `[n]` in green. No dot on headings.
- **Right page:** the same dot before the title; below it a remark per recipe (`Lines.lua`: 82 Cooking
  and First Aid recipes with their own, 4-8 lines per trade for the rest, always the same one for the
  same recipe). The cooldown moved below the rule, in red.
- **Tooltip:** in the list and on the right page's icon, one line under the item in the game's colour,
  such as "Often teaches you something".
- New files (`Lines.lua`, `Textures\dot.tga`): quit and restart the game once.
- Checked: `test_ledger.lua` 135/0; checked by drawing the page.

## 1.1.3 · 11 Dec 2026
- The *Unlearn* confirmation on the Skills tab opened in the book's own layer (DIALOG) and could stay
  behind the book, so pressing the button seemed to do nothing. It now opens above the book, like
  Innkeeper Rumors' *Abandon* confirmation.

## 1.1.2
- The trade strips were cleaned up (round corners, an edge, a shadow); emblems in a thin gold ring.
  Every round picture is the same size. The large icon on the recipe and skill pages sits exactly in
  its gold frame. Headings in lists (Class Skills, Weapon Skills, Bags ...) sit on a thin strip.

## 1.1.1
- The picture in the ring and the ones beside page headings are the same on every tab (Professions: a
  leather book; an open trade: its round picture; Skills: your class; Reputation: a banner). The strip
  emblems use the trade's same round picture. Large icons' gold frames fit the icon. The ribbon in the
  fold is right (Folio 1.1).

## 1.1
- The Folio look (metal frame, portrait, hanging tabs, spellbook pages, red buttons, thin scroll bars).
  The trades overview as strips, with emblems and spell buttons. The open trade's rank bar on the wooden
  strip. Small pictures for skills. The book is 1000x560.

## 1.0
- First version: Professions, Skills and Reputation in one book.
