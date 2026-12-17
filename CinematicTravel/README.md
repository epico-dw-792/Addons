# Cinematic Travel

On a flight path (gryphon, wind rider, hippogryph) the whole interface is hidden and black cinematic
bands close in at the top and bottom of the screen; when you land it all comes back. Sitting down by a
camp fire (the **Cozy Fire** effect) starts a "rest mode": the interface hides, the bands come, and
Innkeeper Rumors' book opens.

**Version** 1.1 · **By** Mert (changed for this install) · **Needs** nothing (Innkeeper Rumors for the camp fire) · **Saved** `CinematicTravelDB`

## How to use
- **Flights:** nothing to do. The mode starts when a flight starts (`UnitOnTaxi`) and ends when you
  land. Your target is cleared at take-off.
- **Camp fire:** with Cozy Fire on you, type `/sit` or press sit/stand (**X** by default). The book
  opens: on "Rumors" if you heard an innkeeper in this land, otherwise on "Taken". The mode ends when
  you close the book (Esc), stand up (`/stand` or X), walk away from the fire (the effect goes), a fight
  starts, or you die.
- **Esc** (1.1): brings the interface back while a mode is on: in flight for that flight only (the
  next flight is cinematic again); at a camp fire it ends the mode. The game menu does not open; a
  second Esc opens it. Only a real Esc (or the menu button) counts: opening the map or a window in
  flight, or Alt+Z, does not end the mode.
- **Sit-by-the-fire button** (1.1): with Cozy Fire on you and standing, a camp fire icon shows a little
  below the middle of the screen; click it to sit and start the rest mode.

## Commands
| Command | What it does |
|---|---|
| `/ctravel` (or `/cinematictravel`) | The emergency button. In flight: the interface back for that flight; again: hidden again. At a camp fire: ends the mode. With no mode on: says the interface is visible (and shows anything left hidden) |
| `/ctravel sitbutton off` · `on` | Hides or brings back the sit-by-the-fire button |

## What is hidden, what is not
- Hidden: every visible child frame of `UIParent` (WIIIUI's frames, action bars, minimap, chat windows,
  unit frames, bags ...) and the icons WIIIUI moves onto UIParent (rest, combat, PvP, leader).
- **Never hidden:** the 3D world, error texts, GameTooltip, confirmation pop-ups (StaticPopup: a group
  invite, a resurrection, a summon ...), ImmersiveDialogUI's key listener (`DGossipKeyFrame`), the rumor
  book (`InnkeeperRumorBoard`), place names (ElegantSubZones, ZoneIntro and the game's own: the lands
  you fly over are still named, cinematically), the game's cut scenes, and timer frames that draw
  nothing (e.g. WIIIUI's low-health warning; hidden, their timers would stop).
- **AI_VoiceOver**'s frames are not hidden, only made invisible (alpha 0), so the voices and the music
  ducking go on. On landing their old transparency comes back, unless AI_VoiceOver changed it meanwhile.
- The bands (1.1) are **18%** of the screen's height, the same as ImmersiveDialogUI's dialog bands and
  ZoneIntro's. They slide in and out in 0.4 seconds.
- The bands are in the **HIGH** layer: the rumor book (DIALOG) and ZoneIntro's scene (FULLSCREEN) show
  above them. WIIIUI puts chat windows in the DIALOG layer; they are hidden during a mode, so they do not
  spill over the bands. Press Enter in flight to type and the edit box shows.

## What comes back
- Only frames the mode hid come back. A frame closed before the flight (by you or another addon) stays
  closed.
- A frame its owner closed during the mode (e.g. someone left the group and a party frame closed) does
  not come back on landing.
- A frame opened during the mode (a bag or the character window opened in flight) stays visible.
- NPC windows (gossip, quest, merchant, taxi, bank, mail, trainer, auction ..., ImmersiveDialogUI's D*
  windows) do not come back: when hidden, the game ends the conversation, and reopened they would be
  empty. Without a target the target frame stays closed too.
- On logout, `/reload` or a lost connection (`PLAYER_LOGOUT`) with a mode on, the interface is brought
  back first, so addons that save their visibility (e.g. pfQuest's tracker) do not save "hidden".
- Every half second a safety check: with no mode on, nothing may stay hidden. An `OnShow` error in one
  frame does not stop the others from coming back.

## The camera
Cinematic Travel never touches the camera: it hides the interface and draws the bands. In flight RPG
Camera runs the camera (1.17): it centres it, draws back slowly after take-off for a wide shot, and on
landing puts back the take-off camera, behind you. One camera, one owner: two addons moving it at once
would spoil the settings. Neither touches ImmersiveDialogUI's saved cameras (views 2 and 5). With RPG
Camera off, or `/rpgcam flight off`, the camera stays as it is in flight.

## With other addons
- **Innkeeper Rumors** (unchanged by this addon): uses `InnkeeperRumors:ShowBoard(zone, silent, fromNpc)`,
  `InnkeeperRumorBoard.tab` (1 Rumors, 2 Taken, 3 Journal, 4 Hidden) and `InnkeeperRumors_DB.heard[zone]`.
  Without Innkeeper Rumors the camp fire mode never starts (the interface is not hidden for nothing).
- **ShaguTweaks** (auto-dismount) calls `SitOrStand()` on "You must be standing to do that" to stand you
  up. Cinematic Travel sees that error, knows you were sitting, and that stand-up does not start the
  mode. The `SitOrStand` and `DoEmote` hooks are chained: the previous function gets all arguments and
  its return values are passed back.
- **ZoneIntro / ElegantSubZones:** a new land in flight shows its intro and name above the bands.
- **WIIIUI:** WIIIUI's own show and hide chains (e.g. `WIIIUI_dummyFrame`) are kept; on landing the
  portrait and bar texts come back.

## Changes
See [CHANGELOG.md](CHANGELOG.md).
