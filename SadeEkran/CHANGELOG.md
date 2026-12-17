# Sade Ekran: changes

Newest first. Written for this install.

## 1.0.11 · 17 Dec 2026
- A timed buff (food, a potion, an elixir, a weapon oil or stone) now fades with the interface. Its icon
  used to stay on screen and only the time left faded. The game sets a timed buff button's transparency
  itself every frame (1, or the blinking before it runs out), and in 1.12 a frame's own transparency
  overrides its parent's fade; the time text belongs to the buff frame, not the button, so it faded.
  The buff and weapon-enchant buttons now fade one by one; a new buff still shows for a few seconds, and
  `/sade buffs off` leaves them alone.

## 1.0.10 · 12 Dec 2026
- The portrait panel's top-right corner is no longer cut off: a leaf with the Night Elf theme, a skull
  with the Undead one. That piece is really the left end of the strip above the action grid; when the
  strip faded, the portrait picture's straight-cut edge showed. While the strip fades, Sade Ekran draws
  that piece alone, in exactly the same place (`art\leaf_nightelf.tga`, `art\skull_undead.tga`: the
  strip's picture with only that piece left). It shows only while the interface is fading or hidden.
  Tied to the strip's place and size, it stays right at any WIIIUI scale (240-270). The Orc and Human
  corners are whole already. With the portrait faded too (`frame` or `map`) nothing is added. New
  picture files: quit and restart the game once.

## 1.0.9 · 11 Dec 2026
- The portrait-camera check looked at every faded part (about 80) every frame; now only while the 3D
  portrait waits for its face camera (`frame` and `map`).
- The timer that looks for new parts ran every frame; now only while a search is due (login, a WIIIUI
  layout rebuild, a pet arriving). Same look and behaviour; both are small performance fixes.

## 1.0.8
- Smart showing and `/sade why`: the pet frame, buff icons and quest tracker show by themselves when
  needed; the rest stays hidden. Pet Mood's pet icon can now be seen when the pet needs you.

## 1.0.7
- The pet's buttons fade like the rest. When the pet arrives a little after login (or you tame a new
  one), WIIIUI moves its ten buttons out of the game's pet bar onto the screen. Sade Ekran had looked at
  them while they were inside the hidden bar and never faded them once moved; it looks again after
  WIIIUI does this.

## 1.0.6
- A separate share for Innkeeper Rumors' quest tracker: `SadeEkran_GetFactor("quests")`. Bags (B), the
  spellbook, the talent window or an item on the cursor bring the bars back but not the tracker. Every
  other reason (a fight, a target, a spell, Alt, the mouse) brings both. `SadeEkran_GetFactor()` works
  as before.

## 1.0.5
- The interface stays while ModernSpellBook's talent window (`ModernTalentTreeFrame`) is open (the
  spellbook was already known).

## 1.0.4
- `SadeEkran_GetFactor()` for other addons: how visible the interface is now (0-1). Innkeeper Rumors'
  quest tracker fades with the interface through it.

## 1.0.3
- New `/sade keep character|frame|map`. Default `character`: the portrait panel (health, mana, XP,
  weapons, armour, ammo) stays with the minimap. The mouse check looks at the part under the mouse, so
  hovering WIIIUI parts without a size (XP bar, weapon icons) also brings the interface back.
  `/sade keep` (with the mouse) keeps any part. The old `mapframe` setting became `keep`; the old
  command still works.

## 1.0.2
- Hidden, only the square minimap stays: its frame and tree art, the buttons beside it, the edge icons
  and addon buttons on the minimap fade too. pfQuest's marks stay on the map. The old `minimapbuttons`
  setting became `mapframe` (the old command still works); 1.0.1 settings are moved over.
  New `/sade add` and `/sade remove`.

## 1.0.1
- Fixed the error repeated at login, `UIParent.lua:1390: attempt to call method 'GetEffectiveScale'`.
  The rest, combat and PvP icons are textures in 1.12, not frames, so the mouse check broke on them. It
  now runs only on real frames; the icons fade and come back as before.

## 1.0
- First version, written for this install.
