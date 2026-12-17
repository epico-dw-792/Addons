# VoiceOver Data: Vanilla (AI_VoiceOverData_Vanilla)

A voice and data pack for **AI_VoiceOver** (version 0.1, the 1.12-era pack). It holds the lookup tables
for classic (Vanilla) quest and gossip voices and the sound files under `generated\sounds\...`. It does
nothing alone and has no commands or settings.

**Version** 0.1 · **By** the VoiceOver project (unchanged) · **Needs** AI_VoiceOver · **Saved** nothing

## How it works
- A `LoadOnDemand` pack. AI_VoiceOver finds it at start-up through its `X-VoiceOver-DataModule-*` lines
  and loads it; the pack registers with `VoiceOver.DataModules:Register`.
- `## Interface: 100000` in the `.toc` is high on purpose: VoiceOver turns "load out of date addons"
  on and off while loading it. "Out of date" in the addon list is normal; you need not enable it
  separately.
- `OptionalDeps: AI_VoiceOver_112, AI_VoiceOver`: `AI_VoiceOver_112` is the old name of the 1.12 build;
  it need not exist (if the old folder is there, VoiceOver turns it off and warns).
- Without VoiceOver every file exits at its first line, doing nothing.
- If a pack with higher priority has the same line (VanillaExtra, priority 101), that one is used.

## With other addons
It talks only to AI_VoiceOver; its one global is the `AI_VoiceOverData_Vanilla` table.

## Changes
None in this install (data and sound paths as they came).
