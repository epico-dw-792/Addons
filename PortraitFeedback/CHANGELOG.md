# Changelog

## 1.0 · 27 Dec 2026
- The target's portrait shows the hit text the game shows on yours (from the game's own
  `UNIT_COMBAT` for "target", drawn by the game's own `CombatFeedback` code: same font, size and
  fading). Critical and crushing hits in red.
- Your portrait: blows that did not reach you in green (the game's text, coloured after it is written;
  only the player frame's, other frames that use the same code are left alone).
- Checked: `test_portraitfeedback.lua` 24/0, with the game's 1.12 CombatFeedback.lua loaded as it is.
