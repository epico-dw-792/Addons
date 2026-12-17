# Lern2Spell: changes made in this install

Newest first.

## 11 Dec 2026 review
- `Lern2Spell.lua`: spells whose icon changes by rank (Conjure Water, Conjure Food) are upgraded again.
  The earlier speed-up looked only at buttons with the new rank's icon, so a button with a different
  old icon was skipped. The icons of every rank of the spell in your book now count (the scan is still
  limited to those buttons).

## Before 11 Dec 2026
- `Lern2Spell.lua`:
  - Nothing is changed while you hold something on the cursor (an item, a dragged spell); before, what
    you held could be dropped onto a bar.
  - After a change the cursor is emptied with one `ClearCursor()`. The old "PickupSpell(1) until the
    cursor is empty" loop could spin forever if something other than a spell stayed on the cursor (the
    old way is kept, at most 4 tries, where ClearCursor is missing).
  - Only buttons showing the learned spell's icon are scanned with the tooltip (all 120 slots were
    scanned on every lesson).
  - Fixed the repeated "(Rank Rank 3)" in the chat line: now "(Rank 3)".
- `Libs/SpecialEvents-LearnSpell-2.0`:
  - If the spellbook was still empty while the addon loaded, the first `SPELLS_CHANGED` counted every
    known spell as "just learned" and could change every low-rank button at login. Changes are now
    reported only when an earlier snapshot exists.
  - The leaked global function `activate` made local.
- `Libs/AceConsole-2.0`: the `s` and `desc` globals leaking from the usage output made local (the same
  bug is in SuperAPI's newer copy, the one that runs in the game).
- Globals: `activate`, `s`, `desc` removed; none added. `Lern2Spell`, `Lern2SpellDB` and the commands are
  the same.
