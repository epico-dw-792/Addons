# Lern2Spell (Ace2)

When you learn a new rank of a spell or ability (from a trainer or a talent), it **replaces the old
ranks on your action bars with the new one**, so you need not drag spells onto the bars again at every
level. Chat tells you with a line such as "Upgrading button #5 to Heal (Rank 3)".

**Version** not given · **By** Tekkub Stoutwrithe (changed for this install) · **Saved** `Lern2SpellDB` (account-wide)

## How to use
It works by itself once installed; nothing to set up.

Careful: a spell you keep at a low rank on purpose (a "downranked" heal, say) on a bar is upgraded too
when a new rank is learned. To keep the low rank, use a macro (`/cast Heal(Rank 1)`); macros are not
touched.

## Commands
The Ace2 standard options, under `/l2s` or `/lern2spell`:

| Command | What it does |
|---|---|
| `/l2s standby` | Pauses or resumes the addon |
| `/l2s debug` | Debug messages |
| `/l2s profile` | Ace2 profile choice (`Lern2SpellDB`) |
| `/l2s about` | About the addon |

## With other addons
- The action bars' layout and look belong to WIIIUI and ShaguTweaks; Lern2Spell only changes the spell
  inside a button and never moves bars. WIIIUI uses action slots 109-117 for its own buttons; an old
  rank there is upgraded like on any bar.
- The Ace2 libraries (AceLibrary, AceOO, AceEvent, AceAddon, AceDB, AceLocale, AceConsole, AceDebug) are
  also in Atlas, AtlasLoot and SuperAPI. AceLibrary uses the newest copy of each, so Lern2Spell's older
  copies do not run in the game (AceConsole and AceDebug are replaced by SuperAPI's newer ones once it
  loads). Gratuity, Compost, Deformat and SpecialEvents-LearnSpell exist only in this addon.
- The colour picker hook (ColorPickerOkayButton) in Lern2Spell's AceConsole copy is set only when a
  colour setting is changed from the console; Lern2Spell has none, and the hook chains the previous
  OnClick anyway.

## Changes
See [CHANGELOG.md](CHANGELOG.md) for the changes made in this install.
