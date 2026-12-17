# Artisan's Ledger

Your trades, skills (weapons, armour, languages) and reputation in one open book. It takes the place of
Blizzard's trade-skill window and the Skills and Reputation tabs of the character window.

**Version** 1.2.1 · **By** epico-dw-792 (written for this install) · **Needs** Folio · **Works with** Innkeeper Rumors · **Saved** `ArtisansLedgerDB` (per character)

## What it looks like
The look comes from **Folio** (the same as Innkeeper Rumors): a dark metal frame, a picture in the gold
ring at the top left that follows the tab (the open trade's picture, your class's picture, your
faction's banner), the tab's name on the metal title bar, a red X, tabs hanging below; inside, the two
pages of a spellbook with a ribbon in the fold, and a wooden strip on top (search, filter, counts, the
open trade's rank bar).

Three tabs below the book: **Professions · Skills · Reputation**.

## Keys
| Key | Opens |
|---|---|
| **K** | Skills (the character window's Skills tab comes here too) |
| **U** | Reputation (the character window's Reputation tab comes here too) |
| **Shift+K** | Professions (if the key is free and you gave the trades no key yourself) |
| Opening a trade | Tailoring, Cooking, Enchanting ... from the spellbook, or *Open* in the book |
| Ctrl + mouse wheel | Makes the book bigger or smaller (place and size are remembered) |
| Esc | Closes the book |

Under Esc > Key Bindings > *Artisan's Ledger* you can give each tab any key. Shift+K is given for the
session only; your saved keys are not touched. To make it permanent, bind it yourself.

## Professions
- **With a trade open:** recipes on the left, under the game's own headings (Bags, Cloth ...). Click a
  heading to fold it; folded headings are remembered. The **coloured dot** before each recipe tells how
  much skill it gives, in the game's own colours: orange every time, yellow often, green now and then,
  grey no longer (the tooltip says it in words too). A recipe you lack the reagents for is **faded**;
  otherwise a green **[2]** after it: how many you can make with what you carry.
- **Right page:** the recipe's icon (hover it for the item, Shift-click to link it), the same coloured
  dot before its name, below it a short remark by someone who made it before (every recipe of every
  trade in 1.12 has its own; a recipe the server added gets one of its trade's general lines), how many
  it makes, its cooldown, the tool it needs (red if missing), a description and the reagents. Each
  reagent says *"You have 1 of 2, 1 more needed"*; a missing one is red with a faded icon.
- **Buttons:** `-` `[1]` `+` how many, *Create*, *Create All*, *Your Trades* (closes the trade and goes
  back to your list). *Enchant* for Enchanting.
- **Filter:** *I have the reagents* (what you can make) and *It still teaches me* (not grey).
  Remembered.
- The search box searches recipe names. Counts update by themselves when your bags change.
- **With no trade open:** strips spread over both pages, like the modern trade book. On the left your
  two trades: emblem (its picture in a copper ring), name, rank ("Journeyman Tailoring"), bar, and the
  spells that open it (Tailoring; Enchanting also Disenchant; Mining also Smelting and Find Minerals).
  On the right the secondary skills: Cooking (with Basic Campfire), Fishing, First Aid; not learned
  yet, it says where to learn it. The emblem or a spell button opens that trade.
- Switching tabs does not close an open trade; it is there when you come back. Closing the book closes
  it.
- The hunter's **Beast Training** window stays Blizzard's own.

## Skills
Weapon skills, class skills, trades, secondary trades, armour, languages, each with its small picture
(sword, bow, armour ...), shown larger in a gold frame on the right page. Next to each its rank and cap
and the bonus from gear (**40 / 45 +5**); skills at their cap are gold. On the right page a bar, a
description and a short note. For trades *Open* and *Unlearn* (with the game's own confirmation).

## Reputation
Every faction with its standing (Friendly, Honored ...) in its own colour. On the right page a bar, how
far to the next standing, a description. Buttons: *Watch* (shown under the experience bar; the watched
one is marked `*`), *At War / Make Peace* (for factions you can fight), *Inactive / Active*.

## Commands
| Command | What it does |
|---|---|
| `/ledger` | The Professions tab |
| `/ledger skills`, `/ledger rep` | The other tabs |
| `/ledger classic` | Back to Blizzard's own windows (trades, K, U). Type it again for the ledger |
| `/ledger key` | Turns giving Shift+K to the trades on or off |
| `/ledger reset` | Resets place, size and folded headings |

## With other addons
- **Innkeeper Rumors:** one book open at a time; opening one closes the other. Both are in the DIALOG
  layer, above WIIIUI's chat windows.
- Taking the place of Blizzard's trade windows, it chains their functions, it does not delete them.
  `/ledger classic` puts everything back.
- `ToggleCharacter` is chained for K and U; the character window's other tabs (Character, Pet, Honor)
  are Looking Glass's (or Blizzard's without it).
- **Adventurer's Journal** asks it whether a learned spell is a recipe, to write "I learned to make ...".

## How to install
Install Folio too. A new addon with new textures: **quit the game and start it again**; `/reload` is
not enough.

## Changes
See [CHANGELOG.md](CHANGELOG.md).
