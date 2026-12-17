# ShaguTweaks-mods: changes made in this install

Newest first. Source: https://github.com/GryllsAddons/ShaguTweaks-mods (it could not be reached from
here, so no comparison was made). Module defaults and setting keys are unchanged.

## 11 Dec 2026 review
- **item-colors-glow** ("Item Rarity Border Glow", on) and **item-colors-extended** ("Item Rarity Borders
  Extended", on): with the Craft window empty or no row selected (a hunter's "Beast Training" window with
  nothing to teach yet, or a selection left outside a shrunken list), they asked for the reagents of a
  row that was not selected: when `GetCraftNumReagents` returned no number, "'for' limit must be a
  number" followed. The game itself asks nothing then; these modules now skip painting without a valid
  selection (the same fix as the earlier tradeskill one). With a valid selection all is as before.
- Checked: Lua 5.0 compile, scanner and limit check; a Lua 5.0 test in a mock 1.12 setup (error on the
  old code, none on the new). Not tested in the game.

## Before 11 Dec 2026
### .toc
- `mods\actionbar-macros.lua` did not exist; the line was commented out. `actionbar-macro-icons.lua` in
  the folder was left out on purpose: it has the same name as ShaguTweaks-extras' "Macro Icons" and
  would overwrite it.

### Fixes
- **skip-gossip** ("Skip Gossip Text", off by default):
  - The string `"\*...\*"` became `"*...*"` (Lua 5.0 made the same value; newer parsers errored).
  - Gossip is never skipped when the NPC offers or takes a quest (a vendor or trainer option was picked
    and quests went by unseen).
  - With Innkeeper Rumors loaded, innkeepers' and flight masters' gossip (a "binder"/"taxi" option, or an
    innkeeper or flight master name in pfQuest's data) is never skipped; the "rumors" option stays
    visible in both GossipFrame and ImmersiveDialogUI.
  - At most one option is picked (several `SelectGossipOption` calls could happen at once).
  - Patterns are matched against each option's own title (it was always the first); non-Latin (Russian)
    titles no longer shrink to an empty string that matches everything.
  - The NPC's name is read with `UnitName("npc")` (with ImmersiveDialogUI on, Blizzard's GossipFrame is
    not updated).
  - With ImmersiveDialogUI: for an NPC to skip, the dialog may open and close for a moment; the two
    addons never pick the same option twice.
- **mouseover** ("Mouseover Cast"): if an error happened while `PlaySound` was muted (no mouse focus, or
  another addon's frame with a table in its `label` field), the global `PlaySound` stayed muted; the
  look-up now runs in `pcall` and `PlaySound` is always restored. /stcasthelp and /stcastharm do not error
  when no unit is found.
- **move-unitframes-extended** ("Movable Unit Frames Extended"): with the Minimap moved to UIParent by
  another interface (WIIIUI), Ctrl+Shift dragging moved all of UIParent, the whole interface, and saved
  its place. The minimap is now moved only through the default MinimapCluster. The `ShaguTweaks_config`
  table is not changed; only its own key is added.
- **unitframes-target-buffs** ("Target Buffs Extended"): it replaced `TargetDebuffButton_Update` without
  chaining, so depending on module order ShaguTweaks' "Debuff Timer" and "Grylls Restyle" hooks were
  lost. Chained now. The global `debuffApplications` leak (a typo) fixed.
- **unitframes-energy-tick:** it read an undefined global `width` (it could get WIIIUI's value); the
  spark uses the mana bar's real width.
- **item-colors-glow** ("Item Rarity Border Glow"):
  - The look-up of a link by item name (scanning 25818 item IDs) is cached; hitches in the craft and
    buyback windows are gone.
  - The loot timer used `(self, elapsed)` arguments that 1.12 lacks, making an OnUpdate that never
    stopped. The loot event handler never saw LOOT_CLOSED because of its `event` argument.
  - Mail attachment quality is read with a hidden scanning tooltip instead of the visible GameTooltip.
  - While on, ShaguTweaks' "Item Rarity Borders" does not paint the same borders again; hidden bags are
    not scanned.
  - With no recipe selected in the trade skill window yet (opened on a heading, or the list refreshed
    after a skill-up), `GetTradeSkillItemLink(nil)` was called and errored "Usage:
    GetTradeSkillItemLink" (line 849). The game's own selection is checked now; with none, or outside
    the list, nothing is painted.
- **item-colors-extended:** the same name cache; the read of an undefined global `color` removed (the look
  is the same). The same `GetTradeSkillItemLink(nil)` error in the trade skill window is fixed here too.
- **improved-castbar** ("Improved Castbar"): long spell names ("Recipe: Brilliant Smallfish") ran under
  the countdown on the right. The name stays centred while it fits; otherwise it starts at the left and
  is cut with "..." before the countdown. One line.
- **actionbar-range-color** ("Range Color"):
  - A button coming back into range stayed red when the game counted it unusable at that moment (not
    enough mana, a dead target ...); only the "usable" state cleared the red. A button coming into range
    now always takes the game's own colour (white, blue on low mana, grey if unusable). Dead targets are
    not painted red.
  - The module reset the game's range timer every frame: the game's own red key text never worked and
    the check ran every frame. It now runs on its own timer, 10 times a second, after the game's update;
    the key text turns red out of range again.
  - When the game repaints a button on an event (mana, target, cooldown), an out-of-range button no
    longer flashes white.
- **worldmap-reveal** ("WorldMap Reveal", on by default): turns itself off while ShaguTweaks-extras'
  "Reveal World Map" is on (the default); the two painted the map twice and showed two sets of discovery
  marks. pfUI's global name `pfMapOverlayData` is local now.
- **restyle-grylls** ("Grylls Restyle"): with Debuff Timer on, the target debuff time text fix is always
  set up (it almost never was at the first login); a nil button guard.
- **actionbar-improved-expbar:** the frame name `"exp"` overwrote Lua's global `exp()` maths function; the
  frame is unnamed now.
- **auction-search-timer:** the global `RemainingTimer` leak fixed.
- **hide-world-chat:** WORLD_MAP_UPDATE comes very often, and the "world" channel was rejoined every
  time; it now leaves or joins only when you enter or leave an instance.
- **hide-unit-frames:** no error on frames without OnEnter/OnLeave scripts.
- **nameplate-lowhealth:** the `== ("A" or "B")` logic error fixed (friendly players get blue too).
- **central-windows:** the hooks on Blizzard window functions pass extra arguments along.

### Clashes with WIIIUI (skipped with WIIIUI loaded)
- **central-ui:** the player frame, minimap (MinimapCluster) and buff positions are skipped; target, party
  and chat layout stay.
- **restyle-grylls:** the minimap layout (zone text, mail, tracking and battleground icons), placing and
  locking the chat windows and the reduced action bar layout (cast bar lock too) are skipped.
- **move-unitframes-extended:** moving the minimap and the buff / weapon buff frames is skipped (WIIIUI
  places them); party frames stay movable.
- **minimap-framerate-latency:** does not move the battleground icon (WIIIUI places it). The global
  `GetColorGradient` and the frame names `FPS`/`MS` are kept (MinimapButtonFrame looks for them).
- **bags-reduced-actionbar / microbuttons-reduced-actionbar:** bag and micro buttons are left to WIIIUI.
- **actionbar-mouseover-bar-bottomleft / -bottomright:** showing on mouse-over stays; placing the pet and
  stance bars and the cast bar is left to WIIIUI.
- **lowhealth** ("Unit Frame Low Health"): the player's health bar is left to WIIIUI's colouring; the
  target part stays.
- **hide-unit-frames:** skipped, as the player bars are WIIIUI's HUD.

### Overlaps left alone (harmless)
- "Unit Frame White Mana" and ShaguTweaks' "Unit Frame Health Colors" hook the same function, chained;
  with both on, the mana text colour may differ a little depending on order.
- "Chat Timestamps" overrides ShaguTweaks-extras' in the settings list (one version runs).
- With both "Item Rarity Borders Extended" and "Item Rarity Border Glow" on, both paint the same borders
  (no error).
- "Modifier Actions" takes the quest reward through the global `GetQuestReward` (Innkeeper Rumors' hook
  works).
- Checked: Lua 5.0 scanner, limit check, syntax check and tests in a mock 1.12 setup. Not tested in the
  game.
