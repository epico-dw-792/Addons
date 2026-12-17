# AlwaysWeapon: changes made in this install

Newest first.

## Before 11 Dec 2026
- Sheathes only when the weapon was drawn in that fight (melee auto-attack, Auto Shot or a wand).
  Before, a spell-only character had its weapon pulled out at the end of every fight, because
  `ToggleSheath` flips whatever state the weapon is in.
- Back-to-back fights: a fight that starts during the half-second wait cancels it (the weapon used to
  go away at the start of the new fight).
- Nothing is done while dead or a ghost.
- Removed the `function(self, elapsed)` form, which 1.12 does not use (the time passed is in `arg1`).
