# VoiceOver (AI_VoiceOver)

AI-made voice acting for quest givers and the NPCs you talk to. Upstream: mrthinger/wow-voiceover,
version 1.4.5; this folder is the merged build with 1.12 support. The voices come from separate data
packs: here **AI_VoiceOverData_Vanilla** and **AI_VoiceOverData_VanillaExtra**.

**Version** 1.4.5 · **By** mrthinger and contributors (changed for this install) · **Needs** a VoiceOver data pack · **Saved** `VoiceOverDB` (account-wide)

## What it does
- Recognises quest accept (QUEST_DETAIL), hand-in (QUEST_COMPLETE), quest greeting (QUEST_GREETING) and
  gossip (GOSSIP_SHOW) text and plays the voice when a data pack has it.
- Voices go into a queue. On screen (bottom centre by default) you see the NPC's 3D portrait, name and
  the queued lines; click the portrait to pause or resume, click a line to remove it, and the button
  next to the name skips a gossip line.
- In the quest log (QuestLogFrame) quests with a voice get a play button; click it to hear the accept
  text again.
- The data packs are "LoadOnDemand"; VoiceOver loads them itself at start-up (they show as "out of
  date" in the addon list; that is normal).

## How to use
- Minimap button: left-click for settings, middle-click to play or pause, right-click to clear the
  queue (changeable in the settings; the button can be hidden or locked).
- Useful settings: gossip frequency (once per NPC / once for quest NPCs / always / never), "Stop audio
  on disengage" (stop when the window closes), window scale, layer, hiding the portrait.
- In 1.12 the only way to stop a sound is to turn all sound effects off and on (MasterSoundEffects). So
  pausing or skipping also cuts other effects playing at that moment; with "Auto toggle dialog" on, the
  NPC's own greeting is cut this way on the line that starts as you talk to them (not on later lines).

## Commands
| Command | What it does |
|---|---|
| `/vo options` | The settings window (Esc closes it) |
| `/vo play` · `/vo pause` | Play or pause |
| `/vo skip` | Skips the line playing |
| `/vo clear` | Clears the queue |

## With other addons
- **ImmersiveDialogUI:** shows a cinematic dialog in place of Blizzard's gossip and quest windows.
  Voices follow the events, so they play as usual; the VoiceOver window is kept see-through during
  the dialog. With the dialog open, **V** (ImmersiveDialogUI's "Skip Voice") skips the playing line. The
  window comes back when the dialog closes.
- **Cinematic Travel:** makes frames named "VoiceOver" see-through in flight; the frame name
  `VoiceOverFrame` must not change.
- **pfQuest:** with its "level in the quest log" option on, VoiceOver's play button is laid out again
  after pfQuest's change (added in this install).
- **UnitXP_SP3_Addon:** both carry LibDBIcon-1.0 (minor 44); VoiceOver's 1.12 copy, loaded first, draws
  both minimap buttons, and the tooltip frame (`LibDBIconTooltip`) is made once.
- **Innkeeper Rumors:** play buttons on its Quests tab use VoiceOver's own queue and portrait.
- The compatibility layer (`Compatibility.lua`) defines helpers such as `select`, `strsplit`,
  `hooksecurefunc` and `CreateFrame` only inside VoiceOver's own environment (setfenv); `string.match`,
  `string.gmatch`, `string.trim` and `table.wipe` now live only there too, unseen by other addons.

## Changes
See [CHANGELOG.md](CHANGELOG.md) for the changes made in this install.
