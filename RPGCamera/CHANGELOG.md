# RPG Camera: changes

Newest first. Written for this install.

## 1.27 · 18 Dec 2026: a fight picked up as the camera comes back keeps your camera, not the half-way one
- **Reported:** the camera works well, but sometimes, after killing a creature and moving on, it came
  back behind you looking from a little higher than before.
- **Why (found in the code):** when a fight begins, the camera you have is kept, to be put back when it
  is over. That one place did not wait while the camera was still coming back from the last fight (a
  view just put back, or the steps back in still zooming), as every other place that keeps a camera
  does (1.10, 1.22). A new enemy picked in that second or so kept the camera half-way out as "yours":
  after that fight the camera came back there, farther and so higher, a little more with each fight
  picked up so. It needs the next enemy just as the camera comes back, which fits "sometimes" and
  moving on from one creature to the next.
- **Fix:** a fight that begins then waits for the next look, once the camera is in (at most the glide
  back, about a second); its steps out already waited for that. Nothing else changes.
- **Not certain:** this is the one fault in the code that gives this picture; whether moving plays a
  part of its own (the game's camera following) cannot be seen from here. If it still happens with
  1.27, the camera's other paths will be looked at, not this one again.
- Checked: new `test_rpgcamera_127.lua` 14/0; on 1.26 it fails 8 (back at 11.2 yards instead of 8.5,
  then 14.2 after the next fight). The old suites pass (163 + 25 + 21 + 23 + 15 + 36 + 29 + 34).

## 1.26 · 18 Dec 2026: the mirror turns back when closed standing still; no movement keys wrapped
- **Reported:** the character screen closed with Esc, the camera went back out to its distance but
  stayed at your face; pressing C again (and closing it walking away) put it behind you.
- **Why:** 1.25 left the turn back to the camera view it put back (`SetView`). The game brings a view's
  distance and height back at once, but its angle only as you walk: the camera following turns to it
  (the same thing 1.16 met). Standing still, nothing turned the camera round again. It was not Esc as
  such: C or the close button standing still did the same; walking away hid it.
- **Fix:** `MirrorBack` turns the camera round first, always, with the game's own `FlipCameraYaw(180)`,
  then puts the kept view back. Whether the view turns the camera or not, it ends behind you. Panic
  with the screen open undoes the turn too.
- **Without SuperWoW:** 1.0-1.25 wrapped the movement keys' functions (`MoveForwardStart` and the
  others) to know when you walk. In 1.12 they are protected: wrapped by an addon, a key is blocked
  ("blocked from an action only available to the Blizzard UI"; Looking Glass 1.0 met it on W). With
  SuperWoW that code never ran. Now, without SuperWoW, your place on the map tells whether you move
  (every pace counts as running, as the keys did).
- Checked: new `test_rpgcamera_126.lua` 34/0. Its camera turns to a view's angle only when you walk,
  as the game did in your video; on it 1.25 fails 10 (the camera left at your face, as you saw; the
  keys wrapped). The old suites pass (163 + 25 + 21 + 23 + 15 + 36 + 29).

## 1.25 · 18 Dec 2026: the character screen's camera (the mirror)
- **Asked for:** a character screen with your real character in the world, as in a video of a retail
  addon; the screen fills the left half (Looking Glass).
- **How:** `RPGCamera_Mirror(on)`, called by Looking Glass. A new mode, "mirror", above a target's
  camera and below a flight or death. On opening, the camera you have is kept whole in the one of RPG
  Camera's views that is not on (as the flight camera keeps it; only a camera behind you, 1.20); then
  the game's own `FlipCameraYaw(180)` (1.12's key bindings use it) turns it round to your face, and
  it comes in to `DB.mirrorDist` yards (4), read from the view just kept (a step, as for a target).
  The pose `DB.mirror` puts you right of the middle (side -0.55); height and pitch are the shoulder
  camera's. On closing, the view kept is put back: distance, height and the turn come back with it,
  behind you; once a step still running is over (1.22). A camera turned away is not kept: then it is
  only turned round, and turned back.
- **Not touched:** the steps are not counted in `DB.zoomed`; a target's camera gives your camera back
  before the mirror keeps it, and takes it again after; an inn camera kept at the door comes back
  first (its view is the one the mirror uses); nothing moves while you talk to someone. Panic drops
  the mirror; a `/reload` while it is up puts your camera back.
- **Settings:** UnitXP's buttons with the screen open tune its camera; `/rpgcam mirror on|off`,
  `/rpgcam mirror <2-12>`; `/rpgcam reset` keeps a mirror going on.
- **Not checked:** which way UnitXP's side steps go with the camera turned round (its source could
  not be read). If the first side value puts you behind the panel, *Right Player* / *Left Player*
  with the screen open moves you, and is kept.
- Checked: new `test_rpgcamera_125.lua` 29/0 (open and close from the shoulder, closed mid-step,
  tuning, the distance command, over a target's camera, a camera turned away, RPG Camera or the
  mirror off, panic, a /reload); the old suites (163 + 25 + 21 + 23 + 15 + 36) pass.

## 1.24 · 18 Dec 2026: eating and drinking
- **Asked for:** when eating or drinking your character sits, so the camera should come down to sitting
  height, like a rest by the campfire, and go back when you stand.
- **How it knows:** eating and drinking are the "Food" and "Drink" effects (by those names in the game's
  own spell list: 40 food and 16 drink spells). The effect names are read through a hidden tooltip (as
  Cinematic Travel does for its campfire) on every `PLAYER_AURAS_CHANGED`. Standing up or walking
  removes the effect and the camera goes back. Also checked after a `/reload` or a loading screen.
- **Camera:** `DB.meal` = five UnitXP height steps (0.55) below the shoulder camera; side and tilt the
  same. The slow breathing goes on. Not in fights or conversations; also with something selected. It
  never touches the distance: nothing is put back and no step is taken (with the nearer inn camera on,
  the inn camera is kept; tested).
- **Settings:** while eating, UnitXP's buttons tune this camera; `/rpgcam meal on|off`; `swap` and
  `reset` cover it.

## 1.23 · 18 Dec 2026: herbs, mining, skinning
- **Asked for:** while gathering a herb, mining or skinning, the camera should come down and look at
  your hands, and go back when the work is done.
- **How it knows:** these are spells with a cast time: "Herb Gathering", "Mining", "Skinning" (their
  names in the game's spell list). `SPELLCAST_START` gives the spell's name (1.12 addons use it so too,
  e.g. ShaguTweaks' libcast). At `SPELLCAST_STOP` the loot window opens; the camera stays down until it
  closes and 1.2 seconds more (so it does not bob between two swings at the same vein). Cut short
  (`SPELLCAST_INTERRUPTED`/`FAILED`) it rises in 0.3 seconds. If the end is never heard (a `/reload`) it
  rises by itself 10 seconds after the cast time. Another loot window (an enemy's) does not hold it.
- **Camera:** `DB.gather` = four height steps (0.44) below the shoulder camera. **No zoom and no tilt:**
  the direction of UnitXP's `cameraPitch` could not be verified (its source could not be opened, and it
  was never used on Naisra), so it was not guessed. Coming down puts your hands in the frame. Tilt can
  be added with the *CamPitch* buttons.
- **Priority:** not in fights or conversations; works with a target selected (the beast you skin); does
  not wait for the fight camera's 5 seconds.
- **Settings:** `/rpgcam gather on|off`; with the loot window open UnitXP's buttons tune this camera.
- Checked: new `test_rpgcamera_124.lua` 36/0 (on 1.22, 10 of the first 13 checks fail); the old suites
  (163 + 25 + 21 + 23 + 15 + 11) pass.

## 1.22 · 17 Dec 2026: no zooming by itself
- **Reported:** after a flight the camera came very close; walking in a city or entering a city or an
  inn it came closer; talking to NPCs it was sometimes nearer or farther than usual. Selecting targets
  and standing still were fine.
- **Cause 1, city and inn zoom:** in a resting area the camera came `restZoom` (2.5 steps) closer. That
  was by design, but entering a city, landing in one or passing a resting area's edge it looked like
  zooming by itself; leaving, the camera kept at the door came back and the distance you had set with
  the wheel was lost. **Fix:** `REST_ZOOM = 0`, set once on every character (`DB.fix122`). With
  `restZoom` 0 the door camera is neither kept nor put back. `/rpgcam restzoom <1-3>` turns it on as
  before. The slightly lower inn/city pose stays.
- **Cause 2, putting back during a step:** if the game does not stop a running zoom when a view is set
  (`SetView`), the rest of it is added to the new view. On a known route the camera starts 8 steps
  closer before landing; if you landed early the take-off camera was put back and the rest of the
  zoom-in landed on top (2.9 yards instead of 8.5 in the test model). **Fix:** the take-off, the
  before-target and the inn-door cameras are put back only after the running step ends
  (`speedUntil`); a second look when the step ends puts it back even if RPG Camera was turned off.
- **Cause 3, a conversation in the middle of a step:** when ImmersiveDialogUI opened the dialog camera
  (`SetView(2)`) during a step, the zoom speed stayed slow and the rest of the step was added to the
  dialog camera (4.6 instead of 2.6 in the model). **Fix:** when someone else's view arrives, the zoom
  speed is restored at once; when the step's time is up and that view is still open, it is opened once
  more (`reView`). Nothing is added when no step is running.
- Checked: new `test_rpgcamera_122.lua` (a worst-case model where the game zooms slowly and adds the rest
  on a view change) 15/0; 8 checks fail on 1.21. Old inn checks run with `restzoom 2.5`; two checks wait
  for the step to end. 163 + 25 + 21 + 23 + 11 pass.

## 1.21 · 12 Dec 2026: camera settings travel with the addons
- **Asked for:** moving only the addons and the DLLs to a new computer (not the WTF folder) should bring
  the camera settings too.
- **Defaults:** a new character's settings are the ones tuned on Naisra: shoulder 0.88 (was 0.66),
  riding camera at shoulder height (was 0.2 up), 3 steps at a target (was 2), centre only on enemies
  (was on every selection). The rest was already the same (inn 0.12 lower, 3 on a mount, 8 in flight,
  5 s after a fight, sway 1).
- **Empty WTF:** at the first login, if the camera is not set up yet (this character has no RPG Camera
  settings and UnitXP's shoulder was never moved), the camera settings in `Config.wtf` are written once:
  `FoV` 2.1, view 2 (dialog) 2.6/2/335, views 3-5 8.5/11/0, `cameraView` 5, `cameraDistanceMax` 50,
  `cameraDistanceMaxFactor` 2, `cameraYawMoveSpeed` 180, `cameraYawSmoothSpeed` 190,
  `cameraCustomViewSmoothing` 1, `cameraSmoothTrackingStyle` 0, `cameraBobbing` 1,
  `cameraWaterCollision` 0. The game reads saved views only at start-up, so quit and start it once
  (chat says so). Once per install (`RPGCameraSetup`, account-wide).
- Existing characters and settings on this computer are not touched.
- ImmersiveDialogUI's "Dialog Camera" box now starts on in a new install (changed there).

## 1.20 · 12 Dec 2026: the camera no longer turns to your face
- **Reported:** sometimes, even walking with WASD, the camera turned by itself to the front of the
  character.
- **Cause:** keeping your camera (selecting a target, a fight starting, entering an inn, taking a
  flight, the quiet switch to its own view) kept its angle too. If the camera was facing you or still
  turning, that angle came back and the game's "smart" follow camera turned to it as you walked. 1.16's
  fix (zeroing `cameraYawB/C` first) did not work: the game keeps saved views inside; that setting is
  only the copy written for the next session.
- **Fix:** right after `SaveView` the angle the game wrote (`cameraYawB/C`) is read back. If the camera
  is more than 15 degrees off your back, that view is not used: the switch and the inn/flight keep wait
  for the next look (when the camera is behind you), and the step back at a target is undone in steps,
  not by a view.
- Checked: a new test with the game's real behaviour (the setting does not change the view) shows the bug
  on 1.19 (the camera turns to 150 degrees after a target) and passes on 1.20.

## 1.19 · 11 Dec 2026 review
- `/reload` (or a loading screen) in an inn with someone selected: an old 1.10 conversion wrote "view 4"
  for the target camera, so when the target was gone the camera jumped to the outside camera kept at
  the door. The conversion no longer runs in an inn; the near inn camera stays.
- `/rpgcam reset` carried 1.9's "switch to view 5 once" mark into the new settings, so the next login
  jumped to the default view. The mark is now cleared.

## 1.18
- `/rpgcam panic` (and a key): back to the default view at once, nothing owed; in flight, no wide shot
  for the rest of it. A route picked from the flight map is timed once flown (not under 15 seconds); on
  that route the camera comes back in slowly about 5 seconds before landing. Safety: a step count that
  makes no sense is forgotten, and a zoom speed left changed over 10 seconds is restored.

## 1.17
- A wide shot in flight: at take-off the camera draws back 8 steps in 4 seconds (it stops at the game's
  farthest). The take-off camera is kept in a view RPG Camera is not using and comes back on landing,
  behind you. `/rpgcam flight <0-15>` sets the distance, `/rpgcam flight off` turns it off.

## 1.16
- The camera no longer turns to the side or your face when you walk by clicking: the game's Smart
  follow turns to the angle saved in the open view, and RPG Camera kept the angle of the moment. Every
  view it switches to is now made "behind you" first. (1.15's extra step was removed; it was a wrong
  guess.)

## 1.15 (replaced by 1.16)
- Re-took the view, thinking the follow had stopped.

## 1.14
- Entering an inn by clicking, the camera no longer stops following: saving the open view stops the
  game's follow until another view is chosen. The distance is now read from the view kept at the door.

## 1.13
- Leaving an inn no longer pushes the camera a little farther each time: the camera from the entrance is
  kept and put back exactly, made "behind you" first.

## 1.12 (replaced by 1.13)
- Tried measuring the distance on leaving and closing the gap; the walls shortened the measurement.

## 1.11
- Leaving an inn the camera goes back exactly to the one you had when entering (kept in RPG Camera's
  idle view). A target inside lifts it but does not draw it back.

## 1.10
- Drawing back and coming in start together with rising and falling, not late and sudden. The switch
  to RPG Camera's own view happens at a quiet moment; the target camera keeps yours in whichever of 3
  and 4 is free. The half-second wait on friendly targets was removed.

## 1.9
- 1.8 reverted: the game counts every zoom call as at least a full step, so the camera went to its
  farthest at targets and into the character in inns. 1.9 switches to the default view once and clears
  what 1.8 left.

## 1.8 (reverted)
- Tried zooming in small pieces every frame.

## 1.7
- ImmersiveDialogUI's two cameras (dialog and default) never change any more: RPG Camera steps only in
  its own view (3) and leaves conversations alone; the camera from before you clicked is kept in view 4.

## 1.6
- The inn and city camera comes 2.5 steps closer (1.5's one step was hard to see), never closer than 4
  yards. In conversations the dialog camera draws back two steps as well.

## 1.5
- Two steps back at a target, then back to the camera from before you clicked (angle too). 5 seconds'
  wait after a fight, critters ignored, drawing back as fast as rising. Three steps back on a mount; in
  inns and cities one step closer and a little lower.

## 1.4
- Drawing back reduced to one wheel step (2.5 was too much). Afterwards the default view (view 5) comes
  back instead of the same steps in, which drifted.

## 1.3
- At a target (selected or in a fight) the camera also draws back a little; the steps are saved, since
  1.12 cannot read the camera's distance. `/rpgcam zoom` sets it.

## 1.2
- Swaying less than half as strong. UnitXP's Reset Camera button goes to RPG Camera's first setting, not
  the middle.

## 1.1
- Swaying with your steps, a gallop on mounts, breathing when still, shaking on hard hits, a springy
  landing; the riding camera. `/rpgcam sway | breathe | shake | calm`.

## 1.0
- First version.
