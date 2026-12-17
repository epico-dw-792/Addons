# Sade Ekran

Out of combat, WIIIUI's bottom console slowly fades away and leaves the world alone on screen. You
choose what always stays with `/sade keep`. Nothing is moved: everything stays where WIIIUI put it.
Chat windows are not touched; ChatTimer handles them. ("Sade ekran" is Turkish for "plain screen".)

**Version** 1.0.11 · **By** epico-dw-792 (written for this install) · **Needs** WIIIUI · **Saved** `SadeEkranDB`

## What stays: `/sade keep`
| Choice | Always visible |
|---|---|
| `character` (default) | The minimap with its frame and buttons, and the **portrait panel**: 3D portrait, health and mana, name, level and XP bar, weapon damage, armour, ammo, the rest, combat and PvP icons |
| `frame` | The minimap, its frame, the buttons beside it (hearthstone and so on) and the edge icons |
| `map` | Only the square minimap (with pfQuest's marks in it, and the place name if shown) |

A change needs `/reload`. Chat, group frames and the cast bar stay visible with every choice.

## What fades
- The action grid with the vine strip above it and its black background, the inventory slots and the
  right-hand section (with the portrait panel kept, its corner leaf or skull stays whole; see below)
- Action bars (the main bar and the MultiBars), the stance and form bar, the pet bar and pet frame
- Bag buttons, micro-menu buttons, WIIIUI's settings cog
- Buff icons and the target frame (both can be kept)
- With `frame` and `map`: the portrait panel. With `map` also the minimap's frame and tree, the buttons
  beside it, the edge icons (tracking, mail, battleground queue), Minimap Button Frame's red button and
  panel, and addon buttons left on the minimap

### Fine-tuning
Hover a part and type:
- `/sade keep`: that part always stays (after `/reload`)
- `/sade add`: that part fades too (at once)
- `/sade remove <name>`: takes it off the list (after `/reload`)

## When the interface comes back
- A fight starts (your pet's fight counts too)
- You target something (any target by default; `/sade target hostile` for enemies only)
- You cast a spell
- Your health drops under 50%
- You hold **Alt**
- You hover a faded part: action buttons, the grid, inventory, bags; with `map` also WIIIUI parts such
  as the XP bar and weapon icons. Hovering the map itself or the parts that always stay does not.
- Bags or the spellbook are open, or an item is on the cursor (so you can drag it onto a bar). These
  three do not bring back Innkeeper Rumors' quest tracker; it stays hidden.

Three seconds after all of these are over (`/sade delay`) the interface fades out over 1.5 seconds.

### Smart showing (1.0.8)
While the rest is hidden, these parts show by themselves:
- **Pet frame:** your pet is dead, under 50% health (`/sade pethealth`) or not happy. The happiness
  limit follows Pet Mood's setting (`/petmood red`: only when red).
- **Buff icons:** for 6 seconds when a new buff or debuff lands on you.
- **Quest tracker** (Innkeeper Rumors): for 6 seconds when a quest moves on ("Wolf Pelt: 3/10",
  "... (Complete)").

`/sade why` tells you why the interface (or one of these parts) shows right now. `/sade reveal off`
turns smart showing off.

## Commands
| Command | What it does |
|---|---|
| `/sade` | Settings and help |
| `/sade on` · `off` | On or off (off: the interface always shows) |
| `/sade show` | Shows the interface until you turn it off again |
| `/sade alpha <0-1>` | How visible the faded interface is (0 hidden, 0.3 faintly visible) |
| `/sade delay <seconds>` | The wait before fading |
| `/sade target any` · `hostile` · `none` | Which targets bring the interface back |
| `/sade health <0-100>` | Show the interface below this health percentage (0: never) |
| `/sade key alt` · `ctrl` · `shift` · `none` | The key that shows the interface while held |
| `/sade buffs on` · `off` | Whether buff icons fade too (`/reload`) |
| `/sade targetframe on` · `off` | Whether the target frame fades too (`/reload`) |
| `/sade keep character` · `frame` · `map` | What always stays (the table above; `/reload`) |
| `/sade keep` | Keeps the part under the mouse always visible (`/reload`) |
| `/sade add` · `/sade add <name>` | The part under the mouse (or named) fades too |
| `/sade remove <name>` | Takes a part off the list (after `/reload`) |
| `/sade list` | The faded parts (send this when something is wrong) |
| `/sade why` | Why the interface and the smart parts show now |
| `/sade reveal on` · `off` | Smart showing (pet frame, new buffs, quest progress) |
| `/sade pethealth <0-100>` | Show the pet frame below this pet health (0: never) |

Key bindings (Key Bindings, "Sade Ekran"): show or hide the interface now, and Sade Ekran on or off.

## With other addons
- **WIIIUI:** nothing is moved, re-anchored or resized; only transparency is applied. If WIIIUI or
  another addon changes a part's transparency, that value is remembered and used when the interface
  comes back. When WIIIUI rebuilds its layout (AlignUI), new parts are found by themselves.
- **ImmersiveDialogUI and Cinematic Travel** hide the interface in dialogs and in flight themselves; no
  conflict.
- **ShaguTweaks:** modules that set the action bars' transparency multiply with this one; no conflict.
- **Innkeeper Rumors:** its quest tracker fades with the interface through `SadeEkran_GetFactor("quests")`.
- The 3D portrait model does not always follow transparency, so with `frame` and `map` the model is
  hidden when the interface is fully gone, and shown again with its face camera when it comes back.
  With `character` the portrait is never touched.

## Changes
See [CHANGELOG.md](CHANGELOG.md).
