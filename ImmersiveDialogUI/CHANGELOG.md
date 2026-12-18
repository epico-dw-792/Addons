# ImmersiveDialogUI: changes made in this install

Newest first. The code here is ImmersiveDialogUI (by moiianxiv, described in `README.md`) as adapted
locally to 1.12 earlier. The settings (`ImmersiveUIDB`) keep their form; one new key (`KEY_VOICE`) was
added and is filled with its default at the first start.

## 18 Dec 2026: no empty "Quest Timers" window after a timed quest
- **Reported:** after handing in a quest with a timer, an empty "Quest Timers" window stayed on screen.
- **Why:** the game shows that window (`QuestTimerFrame`) while a quest has a timer and hides it when
  none is left; once hidden with no timer it never looks again. The conversation hid it with the rest
  of the interface, the hand-in ended the timer, and when the conversation closed the window was shown
  again as it was before: empty, and nothing hid it.
- **Fix:** after a conversation it comes back only if a quest still has a timer (`GetQuestTimers`), in
  both the quest and the gossip conversations (`quest.frame.lua`, `gossip.frame.lua`), the way the
  target and pet frames already worked.
- Checked: new scenario Z (6 checks: hand-in with no timer left, another timer still running, the same
  through gossip); on the old code it fails 2 (the empty window back). All 134 checks pass.

## 17 Dec 2026: the chosen reward's frame matches the hover frame
- Clicking an item in a quest reward showed a selection frame 10 pixels narrower than the hover frame;
  with both on the same item it looked like two boxes (separate right edges). The selection frame now
  has the same width (`quest.frame.lua`, `DQuestRewardItem_OnClick`); its place was already the same.
- Checked: new scenario Y (192 pixels, against 182 on the old code).

## 12 Dec 2026: what comes back after a conversation
- **Confirmation pop-ups stay shown in conversations.** Group invites, resurrection, "make this inn your
  home" and the like (`StaticPopup1-4`) wait for an answer. Open when a conversation started, they were
  hidden; while hidden their timeouts stopped too, so an old invite came back afterwards. They now stay
  open (Cinematic Travel also leaves them open in flight).
- **No empty pet frame.** If your pet left during a conversation (stabled, died, dismissed), its frame
  came back empty afterwards. Not any more; the target frame already worked this way.

## 12 Dec 2026: the dialog camera on by default
- `IDUI_Defaults.IfCameraMode` 0 to 1: on a new computer with an empty WTF the "Dialog Camera" box
  starts ticked (this computer's setting was already on and was not touched). The dialog and default
  camera views (2 and 5) are written once in a new install by RPG Camera 1.21.

## 11 Dec 2026 review
- The VoiceOver window was dimmed only when a dialog opened. If it first appeared during the dialog
  (e.g. the hand-in voice after "Continue": the progress page has no voice and the window was hidden
  till then; or after a gossip page with no voice), it stayed fully shown over the black bars. Now one
  frame after every dialog page (VoiceOver has handled the same event by then) it is dimmed if shown,
  and restored when the dialog ends (`IDUI_DimVoiceOverLater` in gossip.frame.lua; quest.frame.lua calls
  it too).
- Talking to an NPC with the interface hidden (Alt+Z): in gossip the black bars stayed and were stuck
  on screen when the interface came back; in a quest dialog the window stayed "open but invisible", the
  old page flashed with bars when the interface came back, and the camera jumped to views 2 and 5. Now
  the bars are closed and the quest window hidden at once in that case (camera views untouched).
- `/idui` key binding: while waiting for a key the catcher's mouse was off, so "click to cancel" never
  worked. Even after closing the panel with "Close" the catcher stayed active, and the next key pressed
  (W to walk, say) silently became the Accept / Decline / Skip Voice key. A click now cancels.

## 11 Dec 2026: sliding cinema bars
- The dialog bars slide in and out in 0.25 seconds. Their height is unchanged (18% of the screen);
  Cinematic Travel's flight bars and ZoneIntro use the same height now.
- `ShowBlackBars`/`HideBlackBars` are defined with the same body in two files (gossip and quest); their
  state is in `IDUI_BlackBarSlide` (a new global). The bars are in the HIGH layer (as was already the
  case in effect).

## Before 11 Dec 2026
### A key to skip the voice in dialogs (with AI_VoiceOver)
- With a gossip or quest dialog open, **V** skips the line AI_VoiceOver is reading (the next one, if
  any, starts). The keyboard belongs to the dialog and the VoiceOver window is dimmed, so there was no
  other way to control the voice.
- Change the key at `/idui`, HUD tab, **"Skip Voice"**; "Reset" sets it back to V.
- With no voice playing, or without AI_VoiceOver, the key acts as before.

### Things that broke other addons or Blizzard's interface
- `money.frame.lua` (loaded by the .toc) overwrote Blizzard's `MoneyTypeInfo` and `MoneyFrame_OnLoad`,
  `SmallMoneyFrame_OnLoad`, `MoneyFrame_OnEvent`, `MoneyFrame_SetType`, `SetMoneyFrameColor` for every
  money frame in the game (bags, vendor, mail, trade, auction). They are now defined only if missing;
  the addon's own `DMoneyFrame_UpdateMoney` / `DMoneyFrame_Update` stay.
- `ui.panel.template.lua` overwrote Blizzard's scroll helpers; `ScrollingEdit_OnTextChanged` was an
  empty stub, so scrolling text boxes (mail body, macro editor) did not follow the cursor while typing.
  Now defined only if missing.
- `fonts.xml` defined a font as `GameFontDisable` by mistake: it overwrote Blizzard's font of that name
  (pfQuest's browser uses it too), and `DGameFontDisable`, which the button template looks for, was never
  found. Renamed to `DGameFontDisable`; the inactive "Continue" button is grey now.
- The `<Script file="src\...">` lines in `gossip.frame.xml` and `quest.frame.xml` resolved against the
  XML's own folder and reached no file (a FrameXML.log error). The Lua files load from the .toc anyway,
  so the lines were removed; nothing loads twice.

### Dialog transitions (gossip and quest)
- **When the NPC goes on after a hand-in, the scene no longer closes and reopens.** After taking a
  reward, pressing "Continue" or accepting a quest, the server's answer (the next quest, the reward page,
  the NPC menu) could come later than 150 ms (ping + server). Meanwhile the window closed, the black bars
  went away and the camera left and came straight back. Now the page text disappears at once, and the
  bars and camera wait up to 1 second for the answer: if it comes, the dialog goes on in the same scene;
  if not, the scene closes. `QUEST_FINISHED` no longer cuts this wait to 150 ms.
- The same in gossip: if you pick a quest from the list and the server closes the gossip before the quest
  window opens, it waits up to 1 second. If you close it (R, Escape, Goodbye) or pick a vendor, trainer,
  flight or similar option, it closes at once as before.
- While waiting only Escape / R work, ending the scene at once; other keys do nothing (a quest cannot be
  handed in twice).
- When the NPC menu reopened inside the 150 ms delayed close (gossip to quest, or after a quest reward),
  the closing window brought the whole interface back mid-dialog, lifted the bars and took the camera
  out. The interface now stays hidden while the other dialog window is open; it comes back when the last
  one closes.
- In these transitions the VoiceOver window's "real alpha" could be saved as 0 and restored, leaving the
  window invisible until `/reload`. The real value is now saved once on the frame (`iduiSavedAlpha`).
- If the gossip dialog is still open when the quest window closes, Blizzard's gossip window is not shown
  (two gossip windows appeared).
- After a dialog some frames are no longer shown again blindly: an old NPC tooltip (GameTooltip) hung
  on screen; an empty target frame with no target and open drop-downs (DropDownList) came back.
- If the gossip window is hidden before GOSSIP_CLOSED, the key catcher (`DGossipKeyFrame`) is closed so
  keys are not swallowed.

### Small fixes
- XP bar (GW2 style): with the interface hidden by a dialog or a flight (Cinematic Travel), a quest
  reward's XP made the bar appear over the black bars. Only a setting change or VARIABLES_LOADED shows it
  now; a hidden bar comes back when the dialog or flight ends.
- `SetFontColor` (Innkeeper Rumors uses it too): no error on a nil object or an unknown colour key;
  without a size it uses the `/idui` text size (gossip options stayed 19 points until the first quest
  window opened).
- Gossip option icons: "inn" is matched as a whole word ("beginning", "dinner" no longer get the
  innkeeper icon). The missing `gossipGossipIcon.tga` was added (a speech bubble; Innkeeper Rumors'
  "rumor" option uses it too). `vendorGossipIcon.tga` was 33x34 (1.12 cannot load textures whose sides
  are not powers of two); made 32x32, so the vendor icon shows.

## Unchanged (what other addons rely on)
`DGossipFrameUpdate`, `DGossipTitleButton_OnClick_Direct` (always called by its global name),
`DGossipFrame.buttonIndex`, `DGossipTitleButton1..32` (with their `...GossipIcon` textures),
`NUMGOSSIPBUTTONS`, `SetFontColor(button, "TitleBrown")`, `DGossipFrame_CloseUI()`, the global
`GetQuestReward(choice)` on rewards, `/idui`, `/iduicheck`, `ImmersiveUIDB`, `DGossipKeyFrame`, every
`D*` frame name.

## With other addons in this install
- **Innkeeper Rumors** adds a "rumor" option to the gossip list (through the names above).
- **AI_VoiceOver:** its window is dimmed during dialogs and voices keep playing; V skips a line.
- **Cinematic Travel** hides the interface the same way in flight and uses the `DGossipKeyFrame` name.
- **WIIIUI** owns the bottom bars. The GW2-style XP bar adds a bar at the very bottom; if it clashes with
  WIIIUI, untick "XP bar looks like GuildWars 2" at `/idui`.
