# Addons

The AddOns folder of one World of Warcraft 1.12.1 (build 5875) install, played on a Vanilla+ server
with an English (enUS) client, set up for RPG-style play. Every addon here is meant to work alongside
the others.

## Before you start
- **Client mods.** Some addons need a DLL next to the game: **UnitXP SP3** (`UnitXP_SP3.dll`) for RPG
  Camera and UnitXP_SP3_Addon, **SuperWoW** for SuperAPI (and finer movement in RPG Camera), and
  `comfyatmos.dll` for ComfyAtmosphere. Without them those addons stay quiet.
- **Sound files are not in this repository** (`.gitignore` leaves out `*.mp3`, `*.ogg`, `*.wav`). Copy
  them in by hand: Laugh's `bam1-5.ogg` and the VoiceOver data packs' `generated\sounds\...`.
- **New addons with new textures** (Folio and the books built on it) need the game quit and started
  again once; `/reload` is not enough.
- **The WTF folder is not in this repository** (it holds the account name and chat logs). On a new
  computer with an empty WTF, RPG Camera writes its tuned camera settings once at the first login.

## Written for this install
| Addon | What it does |
|---|---|
| [Adventurer's Journal](AdventurersJournal/README.md) | A diary that writes itself as a short story in your character's words |
| [Artisan's Ledger](ArtisansLedger/README.md) | Trades, skills and reputation in one book, in place of Blizzard's windows |
| [AutoXP](AutoXP/README.md) | Sends `.xp 1.0` when you enter the world, for vanilla XP rates |
| [Folio](Folio/README.md) | The shared book-and-metal look of the books (Innkeeper Rumors, the Journal, the Ledger, Looking Glass) |
| [Inner Voice](InnerVoice/README.md) | Your character's thoughts, in your own chat frame only |
| [Innkeeper Rumors](InnkeeperRumors/README.md) | Innkeepers tell you of quests as rumors; quest log, journal and tracker in one book |
| [Lifeblood](Lifeblood/README.md) | Your body at the edges of the screen: wounds, breath, poison, curses, fear |
| [Looking Glass](LookingGlass/README.md) | A character screen on the left half, in the books' look, with your real character turned to face you |
| [Ortala](Ortala/README.md) | Pop-up windows open in the middle of the screen, at any scale |
| [Pet Mood](PetMood/README.md) | Your pet's happiness icon pulses when it should eat |
| [Portrait Feedback](PortraitFeedback/README.md) | The hit text on the target's portrait too (critical hits in red); the blows you avoid in green on yours |
| [RPG Camera](RPGCamera/README.md) | A single-player RPG camera: over the shoulder, centring on targets, swaying with your steps |
| [Sade Ekran](SadeEkran/README.md) | Out of combat the interface fades away and leaves the world on screen |
| [Wayfinder](Wayfinder/README.md) | Your tracking skills behind the minimap's tracking icon: click it and they unfold |

## From others, changed for this install
| Addon | What it does |
|---|---|
| [AI_VoiceOver](AI_VoiceOver/README.md) | AI-made voices for quest givers and NPCs |
| [AlwaysWeapon](AlwaysWeapon/README.md) | Puts your weapon away when a fight ends |
| [Atlas](Atlas/README.md) | Dungeon and raid maps (Vanilla+ build) |
| [AtlasLoot](AtlasLoot/README.md) | Possible drops of bosses, sets, recipes and rewards (Vanilla+ build) |
| [Bag Sorter](BagSorter/README.md) | Moves bag items to set bags by kind |
| [ChatTimer](ChatTimer/README.md) | How long chat lines stay before they fade |
| [Cinematic Travel](CinematicTravel/README.md) | Hides the interface with cinema bands on flights and by a campfire |
| [ComfyAtmosphere](ComfyAtmosphere/README.md) | Fog, light, shadow, water and grass settings for `comfyatmos.dll` |
| [ElegantSubZones](ElegantSubZones/README.md) | An elegant place name at the top of the screen |
| [Fizzwidget Hunter's Helper](GFW_HuntersHelper/README.md) | Which pet abilities a beast teaches; Vanilla+ pet families ([changes](GFW_HuntersHelper/CHANGELOG.md)) |
| [HideErrorFrame](HideErrorFrame/README.md) | Hides the red error lines at the top of the screen |
| [ImmersiveDialogUI](ImmersiveDialogUI/README.md) | Cinematic conversations with NPCs ([changes](ImmersiveDialogUI/CHANGELOG.md)) |
| [Lern2Spell](Lern2Spell/README.md) | Replaces old spell ranks on your bars with new ones |
| [Minimap Button Frame](MinimapButtonFrame/README.md) | Gathers minimap buttons into one frame |
| [Modern Map Markers](ModernMapMarkers/README.md) | Dungeon, raid, world boss and travel marks on the world map |
| [ModernSpellBook](ModernSpellBook/README.md) | A modern spellbook and talent window (Vanilla+ edition) ([changes](ModernSpellBook/CHANGELOG.md)) |
| [NewLevelFrame](NewLevelFrame/README.md) | An ornate "You've Reached Level N" frame |
| [pfQuest](pfQuest/README.md) | Quest helper and database ([changes](pfQuest/CHANGELOG.md)) |
| [pfQuest [Vanilla Plus DB]](pfQuest-vanillaplus/README.md) | Vanilla Plus quests, NPCs and items for pfQuest |
| [ShaguTweaks](ShaguTweaks/README.md) | Small tweaks to the default interface ([changes](ShaguTweaks/CHANGELOG.md)) |
| [ShaguTweaks-extras](ShaguTweaks-extras/README.md) | More ShaguTweaks modules ([changes](ShaguTweaks-extras/CHANGELOG.md)) |
| [ShaguTweaks-mods](ShaguTweaks-mods/README.md) | More ShaguTweaks modules ([changes](ShaguTweaks-mods/CHANGELOG.md)) |
| [SimpleFPS](SimpleFPS/README.md) | A small frame rate counter |
| [SimpleLoot](SimpleLoot/README.md) | Light loot, money and XP notices; auto-loot when alone |
| [SuperAPI](SuperAPI/README.md) | The Lua side of SuperWoW ([changes](SuperAPI/CHANGELOG.md)) |
| [UnitXP_SP3_Addon](UnitXP_SP3_Addon/README.md) | Settings for the UnitXP SP3 mod ([changes](UnitXP_SP3_Addon/CHANGELOG.md)) |
| [WIIIUI](WIIIUI/README.md) | A Warcraft III style interface ([changes](WIIIUI/CHANGELOG.md)) |
| [ZoneIntro](ZoneIntro/README.md) | A cinematic title the first time you enter a land |

## From others, unchanged
| Addon | What it does |
|---|---|
| [Laugh](Laugh/README.md) | A short sound on a critical hit |
| [ReadableBooks](ReadableBooks/README.md) | Books, notes, plaques and letters in a plain, readable font |
| [VoiceOver Data: Vanilla](AI_VoiceOverData_Vanilla/README.md) | Voice pack for AI_VoiceOver |
| [VoiceOver Data: Vanilla Extra](AI_VoiceOverData_VanillaExtra/README.md) | Extra voice pack for AI_VoiceOver |

## How the docs are written
Every addon folder has a `README.md`, and a `CHANGELOG.md` when something changed. Where an addon came
with its own English README from upstream, that file is left as it is and the local changes are in
`CHANGELOG.md`.

**README.md**
1. `# Name`, then one or two plain sentences on what it does.
2. One line at a glance: `**Version** x · **By** author (written for this install | changed for this
   install | unchanged) · **Needs** ... · **Works with** ... · **Saved** \`Variable\` (per character |
   account-wide)`. Write "not given" when the toc does not say.
3. Sections in this order, leaving out any that would be empty: `## What it does`, `## How to use`,
   `## Commands` (a table: Command | What it does), `## With other addons`, `## Notes`, `## Changes`.
   A bigger addon adds sections of its own (keys, windows, tuning) where they read best.
4. `## Changes` says "None in this install." or links to `CHANGELOG.md`.

**CHANGELOG.md**
1. `# Name: changes` (for addons from others: `# Name: changes made in this install`).
2. "Newest first."
3. A heading per version or date: `## 1.2 · 11 Dec 2026: short title`, or `## Before 11 Dec 2026`.
4. Short bullets that keep the why: what was asked or went wrong, the cause, the fix, how it was checked.

**Style.** Plain, short English; "you" and "your"; present tense in READMEs. Text shown in the game is
English too (the game font cannot show letters such as ş, ğ, ı).
