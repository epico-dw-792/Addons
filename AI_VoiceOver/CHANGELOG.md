# VoiceOver: changes made in this install

Newest first. The data packs and sound paths are unchanged.

## 11 Dec 2026 review
- `VoiceOver.lua`: NPCs have no GUID in 1.12, so "I heard this NPC's greeting" was saved under one
  `unknown` key for every NPC. With the default "Play Once for Quest NPCs", after the first greeting no
  quest giver's greeting played again ("Play Once for All NPCs": no NPC's at all). The key is now the
  NPC's name, so each NPC's greeting plays once as set. The old `unknown` entry stays, harmless.
- `SoundQueue.lua`, `Compatibility.lua`: with "Mute Vocal NPCs Greetings" on (the default), 1.12 turned
  "Enable All Sound" off and on at the start of every line, which restarts every sound: music, ambience
  and combat effects. It also happened when the next queued line started and when resuming from pause.
  It now happens only on the line that starts as you talk to the NPC (to cut its own greeting); skip
  and pause stop the sound as before.
- `Compatibility.lua`: in 1.12 the button texture helpers (`SetNormalTexture` and the like) made a new
  texture object on every call, and those are never freed. The gossip skip button added 3 on every queue
  update and each quest log play button one on every quest log refresh (memory growing all session);
  the button's highlight and pushed looks were lost on the first update. The first texture is now
  reused (as newer clients do).

## Before 11 Dec 2026
- `Compatibility.lua`: the 1.12 `string.gmatch/match/trim` and `table.wipe` are no longer written into
  the shared `string`/`table` tables but kept in tables private to VoiceOver (other addons used those
  names to tell Lua 5.0 from 5.1). The `string.match` stand-in returned nothing for patterns without
  captures; it now returns the whole match like Lua 5.1 and honours the 3rd (start) argument.
- `Compatibility.lua`: for quests started from an item `UnitName("npc")` can be empty, so `GetQuestID`
  could error; it now safely returns 0 (that quest stays silent).
- `Compatibility.lua`: with pfQuest's "level in the quest log" option on, the play button sat on the
  "[level]" text; it is laid out again after pfQuest.
- `SoundQueue.lua`: in 1.12 "stop sound" was called also when a line ended by itself, toggling
  MasterSoundEffects and cutting every effect playing (combat, ambience, other addons). Not any more for
  lines that end by themselves (skip and pause as before).
- `1.12/Libs/AceCore-3.0/AceCore-3.0.lua`: `beg` in `strsplit` leaked into the globals
  (`beg = beg or 1`); made local. This copy is the one UnitXP_SP3_Addon runs too.
