# Inner Voice: changes

Newest first. Written for this install.

## 1.5 · 18 Dec 2026: the body (with Lifeblood)
- New with Lifeblood, which shows your body at the edges of the screen: it hands a thought over when a
  poison, disease, curse or spell takes hold, when you run out of breath under water, when you reach
  the air after a close call, when fear takes your control, when you are dazed, and in deep water's
  fatigue. A new public function, `InnerVoice_Body(kind)`, for it; each kind at most once in 2
  minutes; said at once, not held back by the fight (it is about the fight).
- 35 lines for everyone (`bodyPoison`, `bodyDisease`, `bodyCurse`, `bodyMagic`, `bodyDrowning`,
  `bodyAir`, `bodyFear`, `bodyDazed`, `bodyExhausted`); `/iv body` turns them off and on;
  `/iv test bodyPoison` and the others show one.
- Checked: through `test_lifeblood.lua` (the drowning, air and poison thoughts said, the short dive
  quiet); `test_voice_14.lua` 11/0, `test_companion.lua` 23/0, `test_voice.lua` as before (57/1, the
  old expectation).

## 1.4 · 18 Dec 2026: meals
- Found in the review of all addons: RPG Camera 1.24 brings the camera down with you at a meal, but
  the character thought nothing then. Now a thought comes when you sit down to eat or drink.
- A meal is the game's own "Food" and "Drink" effects (their names read from a hidden tooltip, as in
  RPG Camera and Cinematic Travel). Eating: the `meal` pool; only drinking: the `drink` pool.
- 12 meal and 6 drink lines for everyone; 2 meal lines and 1 drink line for each race; the Forsaken get
  only their own 4 meal and 3 drink lines (they taste nothing). The thought is ambient: it waits during
  a fight, a flight and a conversation.
- `/iv meal on|off`; `/iv test meal`, `/iv test drink`.
- Checked: new `test_voice_14.lua` 11/0 (10 fail on 1.3); the older tests unchanged.

## 1.3 · 12 Dec 2026
- Ambient thoughts (landing, dawn, dusk ...) also wait while you talk to an NPC. ImmersiveDialogUI hides
  the chat during a conversation, so a thought written then was never seen. They already waited during
  fights and flights; the thought comes when the conversation is over.

## 1.2 · 11 Dec 2026
- **Dawn and dusk at the sky's hour:** these thoughts always used the server's hour. ComfyAtmosphere
  (comfyatmos.dll) can show the sky by your computer's clock or a fixed hour; this install uses the
  computer's clock (as saved on 10 Dec). "The sun is rising" could come under a night sky. Inner Voice
  now reads the DLL's `comfyTimeShown`: with the computer's clock, that hour; with a fixed hour, that
  hour (the sky does not move, so no dawn or dusk thought); on server time or without the DLL, the
  server's hour as before. The value is only read; without the DLL it is asked once and never again.

## 1.1
- Companion thoughts (see the README). `{pet}` is filled with your pet's name; a few night elf lines
  mention Elune. `/iv companion off` turns them off; try them with `/iv test petHungry` and the like.

## 1.0
- First version, written for this install.
