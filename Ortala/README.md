# Ortala

The pop-up windows of this install open in the middle of the screen, at any scale. ("Ortala" is
Turkish for "centre it".)

**Version** 1.1 · **By** epico-dw-792 (written for this install) · **Needs** nothing · **Saved** `Ortala_DB`

## What it does
- It touches no other addon. It watches the windows in its list; when one opens it is centred, and
  centred once more over the next two frames (some addons move a window to its saved place right after
  opening it).
- The window is anchored by its own centre to the screen's centre, so it stays in the middle when it
  grows or shrinks (Ctrl + mouse wheel, a setting, the interface scale).
- You can drag an open window anywhere; the next time it opens in the middle again. The places addons
  saved are not deleted: with `/ortala off` everything is as before.
- Windows created later (Comfy Atmosphere creates its window when first opened) are watched as soon as
  they exist.

## The list
| Window | What |
|---|---|
| InnkeeperRumorsWindow | Quest log and rumors |
| InnkeeperRumorBoard | The old rumor board (`/rumors board`) |
| AdventurersJournalFrame | Adventurer's Journal |
| ArtisansLedgerWindow | Artisan's Ledger (trades) |
| ModernSpellBookFrame | Spellbook |
| ModernTalentTreeFrame | Talents |
| ItemTextFrame | Books, letters, plaques |
| AtlasFrame, AtlasLootDefaultFrame | Atlas, AtlasLoot |
| pfQuestBrowser, pfQuestJournal | pfQuest's database and journal |
| pfQuestConfig, AtlasOptionsFrame, AtlasLootOptionsFrame, ComfyAtmosphereWindow, AdvancedSettingsGUI (ShaguTweaks), WIIIUI_menu, MBFC (Minimap Button Frame), BMRecLevelOptions, xpsp3Frame (UnitXP SP3) | Settings windows |

Not in the list: ImmersiveDialogUI's dialogs, trackers, the world map, the minimap, tooltips, and the
game's own character, bag, vendor and mail windows.

## Commands
| Command | What it does |
|---|---|
| `/ortala` (or `/center`) | The list and what is on |
| `/ortala on` · `off` | Centring on or off (off: windows open where their addons put them) |
| `/ortala <window name> on` · `off` | One window, e.g. `/ortala AtlasFrame off` |
| `/ortala add` | Adds the window under the mouse to the list |

## Notes
- Open two windows at once and both open in the middle, one on top of the other; drag one aside.
- Its global names: `Ortala_DB`, `OrtalaFrame`, `/ortala`, `/center`.

## Changes
See [CHANGELOG.md](CHANGELOG.md).
