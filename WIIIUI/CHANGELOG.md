# WIIIUI: changes made in this install

Newest first. Original: Fiur's WIIIUI (GitHub master, 5 Nov 2026). Look and settings unchanged unless
noted.

## 18 Dec 2026: the character screen is a scene
- `WIIIUI_SceneUp()` also answers true while Looking Glass (the character screen) is open: it puts
  the interface aside as a conversation or a flight does, so WIIIUI's micro buttons, pet frame and
  aspect bar wait and are placed once it closes. One line in `WIIIUI.lua`.

## 18 Dec 2026: more room between the pet frame and its buttons
- **Asked for:** the pet's buffs and debuffs felt cramped against the pet's buttons.
- **Why:** the aura rows sit beside the pet frame, the lower (debuff) row 8 units above the frame's
  bottom; the buttons' top was only about 3 units below that row.
- **Fix:** the pet frame, with the auras beside it, goes up by 10, and the buttons go down by as much,
  so they stay exactly where they were (clear of the portrait's leaves). The gap is now about 13 units.
  `/petbar gap <0-40>` sets it (default 10); `/petbar gap 0` is the old look; `/petbar reset` resets it.
  A saved `/petbar up` still puts the buttons where it did.
- Checked: `test_petbar_gap.lua` 8/0 (the buttons do not move; frame and auras rise by the gap);
  Lua 5.0 compile, scanner and limit checks clean.

## 12 Dec 2026: "Center UI, no chat area" at the bottom left
- The two layouts without a chat area ("Center UI, no chat area" and "... and no extra inventory") now
  sit at the **bottom left** of the screen: the minimap at the far left (as in MOBA games), the middle
  of the screen empty. That is where WIIIUI builds the whole interface anyway: it builds from the left
  edge at every UI scale and slid it to the middle afterwards in these layouts. That slide is no longer
  done; no part's place was recalculated.
- The pet frame, aspect bar, micro buttons, inventory and XP bar hang on the interface, so they go with
  it. The cast bar stays in the middle.
- `/wc3ui center` goes back to the old centred layout, `/wc3ui left` to the bottom left (then
  `/reload`). The ultra-wide layout is always centred.

## 12 Dec 2026: nothing pops up during conversations, flights and Alt+Z
- **Problem:** WIIIUI re-lays some parts on ordinary events (spells change, the map updates, the action
  bar or pet changes) and calls `Show()` on them while doing so. During a conversation
  (ImmersiveDialogUI), a flight (Cinematic Travel) or Alt+Z, those events made the micro buttons, the
  aspect bar and the pet frame appear mid-scene. With the micro buttons hidden at that moment, chat
  wrongly said "PLEASE RELOAD UI TO DISPLAY MICROBUTTONS AGAIN".
- **Fix:** `WIIIUI_SceneUp()` tells whether a scene is on (a conversation window, a flight, Alt+Z).
  During a scene these three layouts (micro buttons, pet frame, aspect/stance bar) wait and run once
  when it ends. ImmersiveDialogUI already called `WIIIUI_FlushPendingShows` after a conversation, but
  WIIIUI had no such function; now it has. For flights and Alt+Z a small watcher frame notices the end.
  The class bar (aspects) does not show itself during a scene either.

## 12 Dec 2026: the aspect/stance bar no longer slides left
- **Problem:** rarely, e.g. handing in a quest and levelling up while talking to an NPC, the aspect bar
  (stance bar) slid to the far left of the screen; after a while it went back by itself.
- **Cause:** ImmersiveDialogUI hides the whole interface during a conversation (minimap and portrait
  too); Cinematic Travel does the same in flight, and so does Alt+Z. If spells, the map or the action bar
  changed meanwhile (levelling, handing in), WIIIUI placed the bar again; with the minimap not shown, it
  used its "no minimap" place: the far left. The next placement (a map update, say) put it back.
- **Fix:** in position 1 (over the minimap) the bar always hangs on the minimap, in position 2 (over the
  portrait) on the portrait, even while they are hidden for a moment. WIIIUI never hides either itself,
  so the bar is in place the moment the interface comes back. Positions 3, 4 and 5 are unchanged.
- Checked: placing with the interface hidden puts the bar at the left on the old code and keeps it over
  the minimap on the new.

## 11 Dec 2026 review
- **WIIIUI.lua loaded twice:** both the `.toc` and `WIIIUI.xml` (`<Script file="WIIIUI.lua"/>`) loaded it,
  so the 190 KB file was read twice at every login and `/reload` and the first copy was wasted. The `.toc`
  now lists only `WIIIUI.xml`; the file loads once, from inside the XML. The running code is the same (the
  game used the second copy anyway).
- **Low health pulse:** every health change (`UNIT_HEALTH`) below the threshold turned the pulse "towards
  red" again, so in fights the portrait's back flickered near red instead of beating black to red. The
  direction is now set only when the pulse starts; it beats fully in fights too.
- **Rested XP part:** the rested part of the XP bar was redrawn only when rest changed
  (`UPDATE_EXHAUSTION`). Handing in a quest or levelling changed XP but the rested part stayed where it
  was, lost under the XP. It is now redrawn on every XP change and level-up, like the game's own bar.
- **Empty settings boxes:** clearing "Align Castbar", "HP Warning Threshold %", "Black bg chat width" or
  a portrait X/Y box and pressing Enter (or Apply) saved an empty (`nil`) value. The result was a Lua
  error; for the cast bar box it repeated every frame, the layout stopped halfway and stayed broken at
  later logins. An empty box now keeps the saved value and writes it back. Numbers work as before.
- **Apply with "Center UI, no chat area":** that centred layout is built once per session. Apply (or a
  theme change) rebuilt the right part and broke the centred layout until `/reload`. That is unchanged
  (fixing it means rebuilding the layout), but chat now says "PLEASE RELOAD UI TO APPLY CHANGE".

## Before 11 Dec 2026
### Added: the class bar (WIIIUI_ClassBar.lua)
The game's stance bar holds only stances, forms and stealth; warriors, druids and rogues fill it
themselves. Hunters' aspects, paladins' auras, shamans' Ghost Wolf and priests' Shadowform are ordinary
spells in 1.12, so WIIIUI's "Shapeshift/Aura" bar stayed empty for these classes. It is now filled with
those spells:
- It sits in the same place (over the minimap by default) and moves with the same "Shapeshift/Aura Pos."
  button in WIIIUI's settings (position 5 hides it), looking like the game's own stance buttons.
- Click to cast (the highest rank you know); drag to put it on an action bar.
- The active aspect or aura is lit; cooldowns show.
- The "Shapeshift button 1-10" keys in Key Bindings use this bar too.
- If the game has its own stances for the character, this bar never shows.
- Over the minimap and the portrait (positions 1 and 2) it sits 16 units above the game's stance bar,
  in front of the frame's leaves. `/classbar up <number>` moves it up or down (-20 to 80, saved per
  character); `/classbar up reset` restores the default.
- Spell names follow the English client (like the rest of WIIIUI).

### Added: the pet frame and bar (WIIIUI_PetBar.lua)
WIIIUI puts the pet frame over the portrait and its ten buttons below (`AlignPetFrames`). This file runs
after it:
- The pet frame is 130% size. Its bottom left corner stays where WIIIUI put it; it grows up and right.
- Buttons are 75% size and closer together: ten buttons 265 wide instead of 345. Moved 20 right and 10
  up so they do not hit the leaves.
- Beside the frame, the pet's buffs (top row, up to 8) and debuffs (bottom row, up to 8, framed in their
  type's colour), with tooltips. The game showed only 4 buffs there and no debuffs; those 4 icons are
  hidden now.
- Buffs whose duration is in the game data (Vanilla Plus patch-3, Spell.dbc) show the seconds left: Feed
  Pet Effect 20 s, Mend Pet 10, Bestial Wrath 30, Frenzy 15, Dash/Dive 15, Furious Howl 10, Pack Tactics
  10, Battle Squawk 2 min, Eyes of the Beast 3 min. The game does not tell an addon how long a pet's buff
  has left; the time counts from when the buff arrived, and feeding again restarts it with the combat
  log's "... gains Feed Pet Effect." line. A buff from before a `/reload` shows no time until it comes
  again.
- All are children of the pet frame: they come and go with it and fade with SadeEkran.
- Settings (per character, `wc3UI_Options`): `/petbar frame <80-200>` frame size, `/petbar size <50-120>`
  button size, `/petbar right <-40..150>`, `/petbar up <-40..80>`, `/petbar reset`. `/petbar` alone
  prints the current values.

### Fixes
- **"Shapeshift/Aura Pos." positions 3 and 4 for classes without stances** (hunter, mage, priest,
  warlock): WIIIUI tried to measure the last stance button's width and, with no button, errored at
  `WIIIUI.lua:3376` / `3382: attempt to index field '?'`. The error stopped the rest of WIIIUI's layout:
  icons slid, action bars did not come, and the error repeated every frame. With no button the width now
  counts as 0 and the layout completes.
- **The shapeshift/aspect bar slid out of place:** Blizzard's own interface
  (UIParent_ManageFramePositions, ShapeshiftBar_UpdatePosition) re-anchored it to the main menu bar when
  the quest tracker updated, the pet bar opened or closed, the watched reputation or the bottom bars
  changed. The bar left the place chosen in WIIIUI's settings and vanished until the next spell change.
  While WIIIUI places the bar (options 1-4) those re-anchors are ignored. Options 1 and 2 also clear
  earlier anchors, so switching options no longer leaves the bar tied to two points.
- **Off-hand weapon speed:** the weapon icon's tooltip always showed `0` for off-hand speed, and the
  off-hand DPS used the main hand's speed. Both hands' speed and DPS are now right (in the three weapon
  icons in WIIIUI.xml).
- **Talent button:** for characters under level 10 a loop meant to stop after 2 seconds never stopped,
  hiding and showing the button every frame. It stops after 2 seconds now.
- **Low health warning:** after dying and coming back, the red pulse on the portrait might not start
  again. It is reset on death now.
- **Temporary weapon enchant (TempEnchant) icons:** WIIIUI replaced their show/hide scripts, deleting
  whatever was set before. It now calls the previous script too and sets them once.

### Speed
- The weapon and spell power icons rebuilt the whole layout of all three on every buff/debuff change
  (UNIT_AURA) and attack power change. For "Spell power" and "Heal" that meant a tooltip scan of all gear
  and talents each time, dozens of times a second in fights. Events arriving together are merged now,
  and each icon refreshes at most every 0.2 seconds. The ammo counter still updates a second time after 2
  seconds.
- Event registration and the event function were rebuilt on every refresh; now once per icon.

### With other addons
- WIIIUI made some temporaries global by mistake: `r, g, b, a`, `width`, `size`, `spacing`, `children`,
  `editbox`, `top`, `__` and a few layout variables. Other addons (pfQuest, ShaguTweaks, GFW_FeedOMatic)
  use the same names and could read each other's values. They are local inside their functions now.
- New global: `WIIIUI_QueueWeaponFrame` (the weapon icon refresh queue). New pet globals:
  `WIIIUI_PetHidden`, `WIIIUI_PetAuraTip`, `WIIIUI_PetAuras`, `WIIIUI_PetBuff1-8`, `WIIIUI_PetDebuff1-8`,
  `WIIIUI_PetBarEvents`, `/petbar`. `AlignPetFrames` is wrapped.

### Left alone on purpose
- Chat windows stay in the DIALOG layer (WIIIUI's design). Innkeeper Rumors' board moved to DIALOG too,
  so the chat does not cover it.
- The "Server is V+" option adds INT x 0.33 to spell power, a Vanilla Plus rule; unchanged.
- The armour icon's reduction percentage uses the same formula as Blizzard's character window, while the
  tooltip's value is for a level 60 attacker. They differ on purpose.
- The UnitXP_SP3 DLL extends `UnitXP`, but only for SP3 commands with at least two arguments. WIIIUI's
  XP bar uses `UnitXP("player")`, which goes to the game's own function. No change needed.
