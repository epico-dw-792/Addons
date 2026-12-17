# SimpleLoot: changes made in this install

Newest first.

## 1.0.2 · 12 Dec 2026
- Loot that came while Alt+Z hid the interface took the notices on screen for "free" and wrote over
  them (a notice vanished, the order got mixed). Whether a notice is free is now judged by its own
  state.

## 1.0.1 · 11 Dec 2026
- **Free space:** empty slots in quivers, ammo pouches and soul, herb or enchanting bags counted as free.
  With a hunter's normal bags full, autoloot was still tried, notices came for items that could not be
  taken, "Inventory is Full!" did not show, and the loot window appeared only a second later. Now only
  the backpack and ordinary bags count. If a bag cannot be read, it counts as before.

## Before 11 Dec 2026
- **Lua 5.0:** the file used `string.match`, which WoW 1.12 does not have; it only worked thanks to a
  patch AI_VoiceOver adds (without AI_VoiceOver every loot or experience message raised an error). It
  uses `string.find` now.
- **Other players' loot is not shown:** every `CHAT_MSG_LOOT` message was shown, so in a group "X
  receives loot", rolls ("Greed Roll ...") and "You have selected Greed" came up as if they were yours.
  Only your own ("You receive loot / item", "You create") are shown now.
- **Count and icon:** for items from a chat message the count ("x5") was never read, and because 1.12's
  `GetItemInfo` takes neither a full link nor a name, the icon stayed empty until the item was found in
  the bags. It is asked by item number now.
- **Invisible loot window:** when something could not be taken during autoloot (bags full, a bind
  confirmation, a unique item), the loot window stayed open but invisible. If something is still there
  after a second, the window becomes visible.
- No more leaking of a global `_`.
- Waiting notices are not re-placed every frame.
