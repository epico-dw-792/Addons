# Bag Sorter: changes made in this install

Newest first.

## Before 11 Dec 2026
- **The key binding did not work:** `Bindings.xml` called `TBS_StartSorting()`, which did not exist (a
  Lua error on every press). The function was added, with `BINDING_HEADER_BAGSORTER` and
  `BINDING_NAME_BAGSORTER_SORT` for the Key Bindings menu.
- **Endless loop fixed:** when the target bag was a special bag (e.g. bag 3 a quiver) the item could
  not go in, and the same move was tried every 0.25 s for ever. Special bags are skipped now; a
  refused move is tried at most 3 times and a sort takes at most 200 steps. A locked item (waiting for
  the server) is waited for at most about 5 seconds.
- **Quest items are recognised again:** the hidden tooltip lost its owner after it was first hidden,
  so later scans came back empty. Its owner is set before every scan; the "Quest Item" text comes from
  the game's own `ITEM_BIND_QUEST`.
- **Faster:** a tooltip was read for every item at every step; now once per kind of item per sort. The
  engine stops completely when not sorting.
- Sorting pauses in a fight; an item held on the cursor is never thrown back.
