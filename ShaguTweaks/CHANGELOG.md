# ShaguTweaks: changes made in this install

Newest first. Source: https://github.com/shagu/ShaguTweaks (the local copy matched upstream `master` of
15 Aug 2025). Module defaults and setting keys (`ShaguTweaks_config`) are unchanged; your saved
settings work as they were.

## 11 Dec 2026 review
- **mods/nameplate-classcolor.lua** ("Nameplate Class Colors", on): with nameplates shown and no target,
  for every unknown creature name the game quietly targeted that creature for a moment and let go
  (TargetByName + ClearTarget), just to learn whether it was a player. That sent a "target changed"
  event to every addon: RPG Camera swung to the target view and back, Inner Voice and Adventurer's
  Journal saw a target you never chose. With SuperWoW the plate unit's GUID is now read directly:
  player plates still get class colours (unknown players too) and no hidden targeting happens. Without
  SuperWoW, as before.
- **mods/target-castbar.lua** ("Enemy Castbars", on): with SuperWoW an enemy's channelled spells filled
  the bar on the target frame; they now drain like the game's own channel bar.
- **mods/superwow.lua** ("Super WoW Compatibility", on): a record was opened for every nearby unit (GUID)
  that cast, and never removed all session (memory kept growing). Every 30 seconds records whose cast is
  over are now removed; running casts and your own record stay.
- **libs/libspell.lua:** spellbook look-ups were kept all session. After a new spell or rank the book
  order shifts, but the old index was still used: "Macro Icons" could show another spell's icon for
  "/cast Spell(Rank 1)" macros; a spell written in a macro before you learned it was not found until
  `/reload`; debuff timers could read the wrong rank. Look-ups are redone when the book changes.
- **main.lua:** if one module errored while loading, every later module (a random share) never turned
  on. The others now still turn on; the error goes to chat after all have loaded, as before.
- **main.lua:** the same Lua error repeated every frame (a broken OnUpdate) filled chat with dozens of
  red lines a second ("Chat History" kept them too). The same error is now written once, and again only
  after it has stopped for at least a second. Different errors are always written.
- **helpers.lua:** `GetItemLinkByName(nil)` (mail with no item) scanned 25818 item IDs for nothing; it
  returns at once now.
- Checked: Lua 5.0 compile, scanner and limit checks; Lua 5.0 tests in a mock 1.12 setup (each failing
  on the old code and passing on the new). Not tested in the game.

## Before 11 Dec 2026
### mods/worldmap-window.lua ("WorldMap Window"): size and place remembered
- The map reset to scale 0.85 and the screen's middle at every opening; the size set with Ctrl + mouse
  wheel was lost on close. Size, place and transparency are now kept per character in
  `ShaguTweaks_cache.worldmap`, across closing and logging in.
- **Ctrl + wheel:** scales in 0.05 steps (0.4-1.5) around the window's centre (it used 0.1 steps from
  the top left corner and could run off screen).
- **Shift + wheel:** transparency (0.2-1). **Dragging:** the place you drop it is kept.

### Fixes
- **main.lua:** ShaguTweaks replaced Lua's own `error` with a "write to chat and carry on" function. That
  hit every addon relying on `error()` to stop (Ace libraries: AtlasLoot, Atlas, SuperAPI, Lern2Spell,
  AI_VoiceOver, UnitXP_SP3_Addon ...): code went on with bad data after an error. The global `error` is no
  longer replaced; only the error handler (`seterrorhandler`) is custom. What you see is the same: Lua
  errors go to chat as red lines instead of a pop-up.
- **mods/hide-errors.lua** ("Hide Errors"): the same problem, worse: `error()` was made to do nothing.
  Now only the error handler is silenced.
- **helpers.lua:** `ShaguTweaks.rgbhex` wrote temporaries into the globals `_r/_g/_b/_a` (a leak; on bad
  input it returned the previous colour). Local now.
- **libs/libtipscan.lua:** the scanner's `FontString()` and `Color()` read undefined globals
  `rgbhex`/`round` (they would error if called). ShaguTweaks' own functions are bound locally.
- **libs/libnameplate.lua:** the global `regions` leak fixed (a local).
- **mods/target-debufftimer.lua:** the global `parent` leak fixed; a safe exit with no parent frame.
- **mods/vendor-values.lua:** clicking an item link in chat read the sell price from the item under the
  mouse (usually nothing) instead of the clicked link, so the price was missing or another item's. It is
  read from the clicked link now and added only with ItemRefTooltip open. The `SetItemRef` hook (SuperAPI
  and pfQuest hook it too) passes every argument and return value along the chain.
- **mods/item-colors.lua** ("Item Rarity Borders"): bank borders read an undefined global `color` (the
  look is the same; `nil` is passed openly). The bag refresh no longer scans hidden bag frames (only open
  bags on each BAG_UPDATE instead of 12x36 buttons). With ShaguTweaks-mods' "Item Rarity Border Glow" on,
  this module does not paint the same borders a second time (no double work, no flicker).
- **mods/health-color.lua, mods/health-numbers.lua:** a possible error when `GetName()` returns nil on
  unnamed status bars is prevented.

### Clashes with WIIIUI (with WIIIUI loaded, ShaguTweaks skips only the clashing part)
WIIIUI loads after ShaguTweaks; the check is made when modules turn on (VARIABLES_LOADED, after every
addon loaded) with `IsAddOnLoaded("WIIIUI")`. Without WIIIUI everything works as before.
- **minimap-tweaks** ("MiniMap Tweaks", on by default): the minimap mouse wheel (WIIIUI has its own
  zoom) and the zone text's place are left to WIIIUI. Hiding the day/night icon and zoom buttons stays.
- **minimap-square** ("MiniMap Square"): skipped, as WIIIUI uses its own mask texture and layout.
- **chat-tweaks** ("Chat Tweaks", on by default): the chat mouse wheel is left to WIIIUI (sticky
  channels and arrow-key history stay).
- **reduced-actionbar** ("Reduced Actionbar Size"): WIIIUI runs the bottom bars, bag and micro buttons,
  pet and stance bars and the cast bar's place, so this layout is skipped; only switching bags by
  clicking the bag portrait remains.
- **unitframes-bighealth** ("Unit Frame Big Health"): the player's health bar is WIIIUI's HUD bar, so the
  player part (texture, size, locking the colour function) is skipped; WIIIUI's health-based colouring
  is not broken. The target frame part stays.

### Overlaps left alone (harmless)
- "MiniMap Clock": the clock hangs on the Minimap but is placed from MinimapCluster; WIIIUI hides
  MinimapCluster, so the clock shows at the top right (below the default minimap spot). No clash. The
  frame name `Clock` is kept (MinimapButtonFrame protects it by that name).
- "Hide Gryphons", "Darkened UI", "Movable Unit Frames", "Unit Frame Class Colors": they do what WIIIUI
  does or touch frames WIIIUI hides; nothing changes.
- ShaguTweaks still defines the globals `message` and `print` (other addons' `message()` pop-ups go to
  chat; upstream behaviour).
- Checked: Lua 5.0 scanner, limit check (upvalues/locals), syntax check and tests of the changed paths in
  a mock 1.12 setup. Not tested in the game.
