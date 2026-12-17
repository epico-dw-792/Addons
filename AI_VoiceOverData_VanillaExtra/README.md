# VoiceOver Data: Vanilla Extra (AI_VoiceOverData_VanillaExtra)

An extra voice and data pack for **AI_VoiceOver** (version 1.6). It holds quest and gossip voices that
the Vanilla pack lacks or that were redone, and the lookups for quests started from items and objects
(such as notice boards). It does nothing alone and has no commands or settings.

**Version** 1.6 · **By** the VoiceOver project (unchanged) · **Needs** AI_VoiceOver · **Saved** nothing

## How it works
- A `LoadOnDemand` pack; AI_VoiceOver loads it at start-up and registers it with
  `VoiceOver.DataModules:Register`. Its priority (101) is above the Vanilla pack's (100), so when both
  have a line, this pack's is used.
- `## Interface: 30300,100000` is on purpose; "out of date" in the addon list is normal.
- Without VoiceOver every file exits at its first line, doing nothing.
- The `multi_speaker_*.lua` tables are not used by this VoiceOver version (harmless, only memory).

## With other addons
It talks only to AI_VoiceOver; its one global is the `AI_VoiceOverData_VanillaExtra` table.

## Changes
None in this install (data and sound paths as they came).
