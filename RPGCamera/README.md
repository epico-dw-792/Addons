# RPG Camera

The camera of a single-player RPG (Skyrim and the like) in WoW 1.12.

**Version** 1.27 · **By** epico-dw-792 (written for this install) · **Needs** the UnitXP SP3 client mod · **Works with** SuperWoW, ImmersiveDialogUI, Cinematic Travel, Looking Glass · **Saved** `RPGCameraDB` (per character), `RPGCameraSetup` (account)

## What it does
- **With nothing selected** the camera sits low over your right shoulder; your character is on the left
  of the screen, with the way ahead and to the right open.
- **Select something** (an enemy, an NPC you talk to, a quest board you read) or **start a fight**, and
  in half a second the camera glides behind you to the middle, rises a little and draws back two
  mouse-wheel steps. When it is over it goes back to **the camera you had before**: its angle and
  distance exactly (kept in view 4). Selecting critters (rabbits, squirrels) does not move it.
- **A camera is kept only while it is behind you** (1.20): if it looks at your face or is still
  swinging round when you select something, enter an inn or take a flight, that angle is not kept, so
  the camera never turns to your face by itself later.
- **After a fight** the fight camera stays 5 more seconds (so it does not swing back and forth while you
  loot or pull the next one). Leaving an NPC it waits 1 second. An enemy picked just as your camera is
  coming back waits for it to be in (about a second), so the camera kept for after that fight is yours,
  not the half-way one (1.27).
- **In an inn or a city** (a resting area) the camera comes a little lower; it does **not** come nearer
  (1.22): the distance is always the one you set with the wheel. `/rpgcam restzoom 2` brings the
  nearer inn camera back: then it never comes closer than 4 yards, your camera is kept at the door and
  put back **exactly** when you leave, behind you; a target inside lifts it but does not draw it back.
- **In a conversation** the camera belongs to ImmersiveDialogUI: its dialog camera opens exactly as you
  saved it, your default camera comes back when the conversation ends, and RPG Camera does not touch
  the distance until you leave the person you talked to.
- **Target gone and fight over:** it waits a second (so tabbing from enemy to enemy does not sway it),
  then drifts back over your shoulder. A dead enemy you keep selected to loot does not hold the camera
  in the middle.
- **Riding** (moving at mount speed for a while) it comes nearer the middle, a little higher and three
  steps back. Dismounting undoes the steps; the angle stays as you left it.
- **On a flight path** it stays in the middle and still (cinematic, with Cinematic Travel's bands),
  and draws back slowly for a wide view of the land; when you land your take-off camera comes back,
  behind you. A route flown once is timed, and the next time the camera comes back in before you land.
- **When you die** it goes back over your shoulder.
- **Gathering** a herb, mining a vein or skinning a beast (1.23), the camera comes down to the height
  of your hands; when the work and its loot window are done, it rises again after a moment. Mining the
  same vein again it does not go up and down in between; cut it short by moving and it rises at once.
  Skinning right after a fight it does not wait for the fight camera's 5 seconds. During a fight the
  fight camera stays.
- **Eating or drinking** (1.24) you sit down, and the camera comes down with you, breathing slowly as
  when you stand still. When you stand up (or walk) it goes back. Also with something selected.
- These two **never zoom or tilt**: only the height changes. As they leave the distance alone, the
  put-back problems fixed in 1.22 cannot happen with them.
- **The character screen** (Looking Glass, 1.25): the camera you have is kept whole, then it turns
  round to your face (the game's own turn), comes in to 4 yards and puts you right of the middle,
  beside the screen on the left half. When the screen closes the camera turns round again and your
  camera comes back whole, behind you, also when you close it standing still (1.26). A camera that
  was turned away when it opened is only turned round, and back.

## It moves with you (as in The Witcher or Skyrim)
- **Walking and running** it sways with your steps: a little up and down every step, side to side
  every second step, the head nodding slightly. Faster means a quicker, wider beat; walking is softer.
  It eases in when you start and out when you stop.
- **On a mount** the slower beat of a gallop.
- **Standing still** (no fight, no target) a very slow breathing.
- **A hard hit** (at least 6% of your health; crits and crushing blows more) shakes it for a moment.
- **Landing from a fall** (or a jump, less) it dips and springs back.
- All of it is kept **very light** and does not depend on your frame rate. Too much or too little:
  `/rpgcam sway 0.5` or `/rpgcam sway 1.5`. None at all: `/rpgcam calm`.
- Speed and falls are measured with **SuperWoW** (`UnitPosition`). Without SuperWoW only whether you
  move is known, from your place on the map (1.26): every pace counts as running, falls are not felt,
  and with the world map turned to another zone the steps rest. (Up to 1.25 the movement keys were
  watched by wrapping their functions; in 1.12 those are protected, and wrapped by an addon the key
  is blocked. With SuperWoW that code never ran.)

**Needs** the UnitXP SP3 client mod (`UnitXP_SP3.dll`), which moves the camera sideways, up and down
and tilts it. Without it the addon does nothing and gives no error.

## Tuning it
The camera has several poses, and you tune each with **UnitXP's own buttons** (in the `/unitxp`
window: *Left Player / Right Player, Raise / Lower Camera, CamPitch Up / Down*, or UnitXP's camera keys
in Key Bindings):
- Press them **with nothing selected** and you tune the **shoulder camera**.
- **With something selected**: the **target camera**.
- **Riding**: the **riding camera**.
- **While eating**, or **while gathering** (with the loot window open): **that camera** (1.23/1.24).
  Their first values are my estimate: if it comes down too much or too little, use *Raise / Lower
  Camera*.
- **With the character screen open** (Looking Glass): **its camera** (1.25). Its first side value
  (0.55 to the right) is my estimate, and which way UnitXP's side steps go with the camera turned to
  your face could not be checked: if you stand behind the panel, press *Right Player* (or *Left
  Player*) until you stand where you like.
- UnitXP's **Reset Camera** button puts the camera of the moment back to **RPG Camera's first setting**
  (your chosen shoulder is kept). To centre the camera, use Left/Right Player.

Settings are saved per character (a gnome's shoulder is not where a tauren's is). The first values
(tuned on Naisra since 1.21): shoulder offset 0.88 (eight presses of UnitXP's "Left Player"), target
camera in the middle and 0.33 higher, riding camera 0.308 to the side at shoulder height, inn camera
0.12 lower, gathering 0.44 lower, meals 0.55 lower; three steps back at a target, and centring only on
something you can attack. Height and tilt start from what you had set in UnitXP.

**A new computer (1.21):** if you move only the AddOns folder and the DLLs and start with an empty WTF
folder, RPG Camera writes the tuned camera once at the first login: field of view (FoV 2.1, SuperWoW),
the dialog camera (view 2: distance 2.6, pitch 2, yaw 335), the default camera (view 5: distance 8.5,
pitch 11) and the camera speeds and limits. The game reads saved views only at start-up, so quit and
start the game once (chat says so). Where the camera is already set up (a character with RPG Camera
settings, or an account with UnitXP's shoulder moved) nothing is touched; it runs once per install
(`RPGCameraSetup`).

## Commands
| Command | What it does |
|---|---|
| `/rpgcam` | Settings and help |
| `/rpgcam on` · `off` | On or off (off: the camera stays over your shoulder, still) |
| `/rpgcam swap` | Switch shoulders, right and left (also a key: *RPG Camera, Swap shoulder*) |
| `/rpgcam enemy` | Centre only on something you can attack (the default since 1.21) |
| `/rpgcam all` | Centre on anything you select |
| `/rpgcam speed <0.2-3>` | Seconds to reach the middle (going back takes 1.6 times as long) |
| `/rpgcam wait <0-5>` | Seconds to wait before going back over the shoulder (default 1) |
| `/rpgcam sway <0-2>` | How much it sways with your steps (default 1; 0 off) |
| `/rpgcam breathe on` · `off` | Breathing when you stand still |
| `/rpgcam shake on` · `off` | Shaking on hard hits, dipping on landings |
| `/rpgcam zoom <0-5>` | Mouse-wheel steps back at a target (default 3; 0 off) |
| `/rpgcam ridezoom <0-8>` | Steps back on a mount (default 3) |
| `/rpgcam restzoom <0-3>` | Steps nearer in an inn or a city (default 0: not nearer) |
| `/rpgcam inn on` · `off` | The inn and city camera (lower) |
| `/rpgcam gather on` · `off` | Gathering: down to your hands (1.23, on by default) |
| `/rpgcam meal on` · `off` | Eating or drinking: down with you (1.24, on by default) |
| `/rpgcam mirror on` · `off` | The character screen turns the camera to your face (1.25, on by default) |
| `/rpgcam mirror <2-12>` | Yards from you to the character screen's camera (default 4) |
| `/rpgcam flight <0-15>` · `off` | Steps back on a flight (default 8) |
| `/rpgcam hold <0-15>` | Seconds the fight camera stays after a fight (default 5) |
| `/rpgcam calm` | No motion at all: only the shoulder and the middle |
| `/rpgcam panic` | When the camera is stuck: back to your default view at once (ImmersiveDialogUI's "Set Default Camera"), and everything RPG Camera meant to put back later is forgotten. Also a key: *Camera back to default (panic)* |
| `/rpgcam routes` | The flight routes timed so far |
| `/rpgcam reset` | Back to the first settings |

## With other addons
- **UnitXP_SP3_Addon:** its buttons and keys are hooked; when you press one, the pose of the moment is
  saved. The camera's current values are written into its settings too, so its buttons always start
  from the right place. At login it puts back its own saved camera; RPG Camera takes over half a second
  later. After every loading screen the camera is set back in place.
- **ImmersiveDialogUI:** "Set Dialog Camera" saves to view 2, "Set Default Camera" to view 5. RPG Camera
  never touches those two: it zooms only in a view of its own (3). Before a step it copies the camera
  as it is into view 3 and switches to it (nothing moves), so even if the game updates the open view
  as the camera moves, your two saved cameras do not change. The camera from before you clicked is kept
  in view 4 (paging through views with Home and End you see RPG Camera's in 3 and 4). In a
  conversation, and after ImmersiveDialogUI (or Home/End) switches to a view, RPG Camera leaves the
  distance alone until the target's camera is over. Do not press "Set Default Camera" while drawn back:
  it would save that distance as the default.
- **Cinematic Travel:** in flight the camera stays in the middle; the bands and the hidden interface
  are Cinematic Travel's.
- **Inner Voice:** a thought comes when you sit down to eat, with the meal camera.
- **Looking Glass:** opening the character screen calls `RPGCamera_Mirror(true)`, closing it
  `RPGCamera_Mirror(false)`; the answer says whether RPG Camera turns the camera (if not, Looking
  Glass uses the game's own turn round).
- Not possible in 1.12: changing the field of view live (SuperWoW's FoV needs a `/reload`), switching
  shoulders by the walls, a camera that turns to the target by itself.

## Changes
See [CHANGELOG.md](CHANGELOG.md).
