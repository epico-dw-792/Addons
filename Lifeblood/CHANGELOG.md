# Lifeblood: changes

Newest first. Written for this install.

## 1.0 · 18 Dec 2026: first version
- **Asked for:** LifeSafer was liked (the red glow and the heartbeat when wounded); could breath under
  water and status effects be added, nicely and in an RPG spirit?
- **Why a new addon:** LifeSafer has no licence, so its code, sounds and textures cannot go into this
  public repository. Lifeblood keeps what was liked (the game's own red glow throbbing with a
  heartbeat at low health, LifeSafer's thresholds and heart rate: 40% and 20%, 0.5 + 2 x health seconds)
  and adds the rest with files of its own.
- **Made:** wounds and mana (the game's own red and blue edge glows); breath under water as the dark
  closing in, bubbles more and more often, throbbing out of breath, clearing on the surface; deep
  water's fatigue; poison, disease, curse and magic as tints creeping in from the edges, a wave when a
  new one takes hold, stronger with stacks; dazed as a white flash and shimmer; fear and charm as a
  dark fast pulse with a racing heart (not a flight); Feign Death as eyes half closed. Everything on
  the world, under the interface. `/lb` settings and `/lb test`.
- **Own files:** `Textures/edge.tga` (a smooth edge) and `Textures/blight.tga` (an uneven, creeping
  edge with faint veins), made with a script; `Sounds/heartbeat.wav` (a "lub-dub" with overtones so
  small speakers carry it) and `Sounds/bubbles1-3.wav` (rising chirps, muffled), synthesized.
- **Inner Voice 1.5** says a thought for each (once in 2 minutes per kind).
- **1.12's own:** `UnitDebuff` gives the kind (BuffFrame.lua); `MIRROR_TIMER_START`/`STOP` and their
  value, maximum and scale as MirrorTimer.lua uses them; `PLAYER_CONTROL_LOST`/`GAINED` as UIParent.lua
  uses them (a taxi excluded); `LowHealthFrame`'s and `OutOfControlFrame`'s textures from UIParent.xml.
- Checked: new `test_lifeblood.lua` 35/0 (heartbeat and glow by health, in and out of a fight, sound
  off, death; mana only in a fight; breath: nothing until half, darker as it runs out, bubbles, the
  drowning and air thoughts, a short dive quiet; poison wave and settling, stacks, curse and disease
  together, cured; dazed; fear and a racing heart, a flight not fear; Feign Death; `/lb test`, parts
  off, all off; without Inner Voice). It also found that `/lb ... off` did nothing (Lua's
  `x and false or nil` is nil), fixed before release. A preview of every effect drawn over a frame of
  your game. Lua 5.0 compile, scanner and limit checks clean. The sounds were checked by their
  waveforms only, not heard; not tested in the game yet.
