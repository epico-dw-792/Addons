# Minimap Button Frame: changes made in this install

Newest first. Global names, frame names, slash commands (`/mbf`, `/minimapbuttonframe`), key bindings
and saved variables are unchanged. `MBFC_Visible`, `MBFButton`, `MBFButtonIcon` and
`MinimapButtonFrame`, used by ShaguTweaks-mods, stay as they were.

## 12 Dec 2026: conversations, flights and Alt+Z
- **Problem:** with "Active scanning" on (as here), MBF checks its gathered buttons every second and
  gives any it cannot see back to the minimap. ImmersiveDialogUI in a conversation, Cinematic Travel in
  flight and Alt+Z hide MBF's panel too, so every button counted as "not shown" and went back to the
  minimap. Giving them back, MBF called `Show()` on their old owner (the minimap), so the minimap
  appeared in the middle of a conversation or flight. Afterwards the buttons scattered round the
  minimap for a moment and were gathered again.
- **Fix:** whether a button is "still there" is judged by its own shown state (`IsShown`), not by the
  panel's. A button hidden by its own addon is still let go as before.

## Before 12 Dec 2026
1. **ShaguTweaks' boxes are no longer gathered** (`MinimapButtonFrame.lua`, the `UserUIProtected`
   list): ShaguTweaks' "MiniMap Clock" (a frame named `Clock`, on by default) and ShaguTweaks-mods'
   "MiniMap Framerate & Latency" boxes (`FPS`, `MS`) are minimap children, so MBF took them for buttons,
   pulled them into its frame and enlarged them. They are protected now.
2. **Ignored buttons are no longer rescaled** (`scaleButtons`): buttons sent back to the minimap with
   `/mbf remove` were set to MBF's scale every second. For addons that place their button from the
   minimap's centre (Innkeeper Rumors, AI_VoiceOver and UnitXP_SP3 via LibDBIcon, ComfyAtmosphere,
   BagSorter ...) that shrank the button and slid it inside the minimap's edge. Each button now keeps
   the size and place its addon gives it.
3. **The "Autohide" setting is saved:** `updateMBFVars` did not write it into `MBF_Vars`, so it was off
   at every login. Old saves read fine (missing = off).
4. **Leaked globals made local:** `button` (AtlasLoot uses the same global name), `startpos`, `endpos`,
   `found`. No addon reads them.
5. **LibDBIcon buttons** (AI_VoiceOver, UnitXP_SP3; UnitXP's button name has spaces:
   `LibDBIcon10_UnitXP SP3 icon`): the library's own `Refresh` / `Unlock` gave the button its drag
   handler back and re-anchored it to the minimap edge, so it became draggable inside MBF. Every scan
   (once a second) now turns the drag start off again (the drag stop is left alone so a running drag
   can finish) and puts the button back in MBF's grid. `/mbf remove` gives both back.
6. **Speed:** active scanning compared every minimap child (pfQuest pins too) with the name lists every
   second, making new lower-case strings each time (thousands a second in tests). The lower-case
   results are cached now; the behaviour is the same.
7. **Fixes:**
   - `/mbf add`, `/mbf remove`, `/mbf info` and their key bindings errored with no frame under the
     mouse, an unnamed frame, or a frame with no parent.
   - A "table index is nil" error when gathering a button with an unnamed child frame (not triggered in
     this install; for addons added later).
   - Dragging the minimap button with an unknown minimap shape or a missing `pfUI_config` field could
     error (pfQuest's stand-in `pfUI` table is right today; only a guard was added).
- Checked: the Lua 5.0 scanner (`lua50_scan.py`) and limit check (`lua50_limits.py`) are clean (the
  `SetClampedToScreen` warning is a false alarm: it exists in 1.12). Gathering, `/mbf remove`, scale,
  the autohide save and the error cases were tried in a test setup like this install (WIIIUI layout,
  ShaguTweaks boxes, 40 pfQuest pins, every addon button). Not tested in the game.
