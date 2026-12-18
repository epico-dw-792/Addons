# Looking Glass

A character screen in the spirit of a single-player RPG. Press C: the interface steps aside, the
camera turns round to your face, and your real character stands in the world, right of the middle of
the screen, while a book page with your name, gear and every figure fills the left half. The right
half stays free for your bags, so you can change clothes with the screen open.

**Version** 1.1.2 · **By** epico-dw-792 (written for this install) · **Needs** Folio · **Works with** RPG Camera 1.26, Artisan's Ledger, WIIIUI, ImmersiveDialogUI, Cinematic Travel · **Saved** `LookingGlassDB` (per character)

## What it does
- **The screen** (1.1) is a book like the other books of this install (Folio, as Innkeeper Rumors,
  the Journal and Artisan's Ledger): a dark metal frame with your face in the gold ring and the
  page's name on the title bar, a torn parchment page on dark stone, ink lettering, and the pages as
  tabs hanging under it: **Character · Pet · Honor**. It fills the left half of the screen whatever
  your interface scale.
- **On top:** your class's picture in a copper ring, your name, level, race and class, and your guild.
- **Gear:** down the left edge head to wrist, down the right edge hands to trinkets, the weapons and
  ammo under them (Blizzard's order). Each icon sits in the spellbook's gold frame, with a thin line
  of the item's quality colour from uncommon up; beside it the item's name in its quality's ink, and
  under the name its enchantment (green) or, when the item is worn, its durability (red when broken).
  Empty slots show the slot's name, faded.
- **Attributes,** in the middle of your gear, as a five-pointed chart (1.12 has five attributes):
  the largest reaches the edge, the others in proportion, on a web of thirds. With buffs the shape is
  filled with them and a thin line shows it without them. Each point carries its figure (green with
  a buff, red with a debuff). Under it your **health, mana** (rage, energy) **and experience** as bars,
  with the rested part.
- **Every figure at once** under the gear: **Melee, Ranged, Spell, Defense** side by side, then the
  five **resistances**. Hover a figure to see what it is made of.
- **Pet page:** your pet's face, name, level, family and loyalty; happiness, training points,
  experience (and its bar), diet; its fighting figures, its attributes' chart, health and focus (or
  mana), and its resistances.
- **Honor page:** your rank's badge and name, the bar toward the next rank, and today, yesterday,
  this week, last week and lifetime.
- **The interface steps aside** while it is open, as on a flight with Cinematic Travel. Your bags,
  tooltips, confirmation windows and the red error line stay. A piece hidden stays hidden even if
  its addon shows it meanwhile; when the screen closes everything comes back as its addon wants it.
- **The camera:** with RPG Camera it turns to your face, comes in to 4 yards and puts you right of
  the middle; when the screen closes your own camera comes back whole, behind you (RPG Camera 1.26:
  also when you close it standing still). Without RPG Camera the game only turns the camera round,
  and back.

## How to use
- **C** opens and closes it (so do Blizzard's and WIIIUI's character buttons). The pet key opens the
  Pet page, the honor key the Honor page.
- **Change clothes:** open your bags (they open on the right) and right-click an item, or drag it
  onto a slot. While an item is on the cursor, the slots it fits light up.
- **On a slot:** click to pick the item up (or to put the one on the cursor there), right-click to
  use it, Shift-click to link it in chat, Ctrl-click to try it on.
- **Size:** it is sized to the left half by itself, as tall as the screen allows: that is also the
  largest it gets (1.1.1). Ctrl + mouse wheel down over the window makes it smaller, up brings it
  back (kept). On a narrow screen it may grow past the middle.
- **The camera:** the mouse wheel over the world zooms as usual. To move yourself on the screen, use
  UnitXP's *Left Player / Right Player* buttons (`/unitxp`) while the screen is open: RPG Camera
  keeps that as the screen's camera.
- It closes with Esc, C, the red button, moving away from where you stood, a fight, a flight,
  death, a loading screen, or talking to someone.

## Commands
| Command | What it does |
|---|---|
| `/lg` (or `/lookingglass`) | Opens or closes the screen |
| `/lg pet` · `/lg honor` | Opens it on that page |
| `/lg classic` | C opens Blizzard's character window again (`/lg` still opens this one); again to switch back |
| `/lg ui` | Keeps the interface on screen while it is open (again to let it step aside) |
| `/lg scale <0.7-1.3>` | The window's size, times its own fit to the left half, never taller than the screen (Ctrl + mouse wheel too) |
| `/lg reset` | The window's size back to its fit |

A key binding is in Key Bindings, "Looking Glass".

## With other addons
- **Folio:** the look (frame, parchment, tabs, gold frames, rules, bars). Looking Glass needs it, as
  the other books do.
- **RPG Camera 1.26:** its mirror camera (see its README); `/rpgcam mirror <2-12>` sets the distance,
  `/rpgcam mirror off` leaves the camera to the game.
- **Artisan's Ledger** keeps the Skills (K) and Reputation (U) tabs; Looking Glass takes Character,
  Pet and Honor. Both chain `ToggleCharacter`, so each passes on what is not its own.
- **WIIIUI** counts the open screen as a scene (`WIIIUI_SceneUp`), like a conversation or a flight:
  its bars and buttons wait and are placed once it closes.
- **ImmersiveDialogUI:** a conversation started with the screen open closes it first, so the
  conversation hides, and later gives back, the whole interface.
- **Cinematic Travel** and **Alt+Z:** if another scene hides the screen, what Looking Glass hid comes
  back only once that scene is over.
- **AI_VoiceOver:** its window is made see-through, not hidden (hiding it can crash the game), and
  comes back as it was.

## Notes
- **A new file in 1.1** (`Textures/line.tga`, the chart's line): quit the game and start it again;
  `/reload` is not enough the first time.
- **Every figure is the game's own.** Attributes, armor and what it takes off a hit, damage, speed,
  damage per second, attack power, weapon skill, defense and resistances are worked out the way
  Blizzard's character window does. The crit chance is the one the game writes on the spellbook's
  Attack (and on Auto Shot, Shoot or Throw where it writes one). Dodge, parry and block are the
  game's own figures; a line is left out where the client has no such figure.
- **Added up from your gear, and marked so:** hit, spell damage and healing, spell hit and crit, and
  mana per 5 seconds have no figure in 1.12. They are added up from your gear's own lines (Equip,
  active Set bonuses, enchantments, "of ..." bonuses); talents and buffs are not in them.
- **Not shown:** item level and mana regeneration. 1.12 does not give them, and they would only be
  estimates.

## Changes
See [CHANGELOG.md](CHANGELOG.md).
