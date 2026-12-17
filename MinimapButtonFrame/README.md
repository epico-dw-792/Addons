# Minimap Button Frame

Gathers your addons' minimap buttons into one movable frame. The original description, commands and
history are in [Readme.txt](Readme.txt); this page covers how it behaves in this install.

**Version** 1.12 · **By** Bachlott, laytya (changed for this install) · **Works with** WIIIUI, ShaguTweaks · **Saved** `MBF_Vars`, `MBF_Ignore`, `MBF_Include`, `MBF_FrameLocation` (per character)

## What it gathers here
Every second MBF looks at the **shown, named** children of `Minimap` and `MinimapBackdrop`. It skips
Blizzard's own parts (names starting with `Minimap...`, `ActionButton...` and so on), its protected
list, map pins (`pfMiniMapPin...`, `...Note...`) and whatever is in `MBF_Ignore`. Whatever is in
`MBF_Include` is always gathered.

- **Gathered:** Innkeeper Rumors, BagSorter (`TBS_MinimapButton`), pfQuest (`pfQuestIcon`), Atlas,
  AtlasLoot (if on), ComfyAtmosphere, AI_VoiceOver and UnitXP_SP3 (LibDBIcon buttons), SuperAPI (if it
  has a minimap button).
- **Not gathered:** WIIIUI's action buttons beside the minimap (they hang on UIParent), the zone text
  WIIIUI moved onto the minimap (`MinimapZoneTextButton`), ShaguTweaks' clock / FPS / MS boxes, pfQuest's
  pins. WIIIUI hides `MinimapCluster` and `MinimapBackdrop`, so Blizzard's mail, tracking and zoom
  buttons are not visible; leave "gather Blizzard buttons" off.
- **No clash with WIIIUI:** MBF does not move `Minimap` or `MinimapCluster` or change their parent; it
  only takes the addon buttons that are the minimap's children.

## How to use
- Gathered buttons can be **clicked** in the MBF frame, but their own dragging is off while inside it
  (so a button cannot wander out of the frame). Dragging comes back when a button leaves MBF.
- **To keep a button on the minimap edge** (Innkeeper Rumors', say, to drag around): hover it and type
  `/mbf remove`. It goes back to its place, can be dragged, and goes on `MBF_Ignore` (not gathered
  again). To undo, hover it and type `/mbf add`.
- Keep "Active scanning" on (the default): LibDBIcon buttons are put back in the grid by it.
- The MBF frame is in the LOW layer; WIIIUI puts its chat windows in DIALOG. Do not place the MBF frame
  over the chat, or the chat covers it.
- With ShaguTweaks-mods' "Grylls Restyle" on, MBF's minimap button is locked to the minimap's bottom
  left corner and shows on mouse-over; that is expected.

## Commands
See [Readme.txt](Readme.txt): `/mbf`, `/mbf add`, `/mbf remove`, `/mbf show`, `/mbf hide`, `/mbf info`,
`/mbf scan`, `/mbf config`, `/mbf help` (also `/minimapbuttonframe`).

## Changes
See [CHANGELOG.md](CHANGELOG.md) for the changes made in this install.
