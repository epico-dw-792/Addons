# Bag Sorter

Moves the items in your bags to set bags, by kind.

**Version** 1.0 · **By** author not given (changed for this install) · **Needs** an English (enUS) client · **Saved** nothing

## What it does
| Item | Goes to |
|---|---|
| Quest item ("Quest Item" in its tooltip) | Bag 2 |
| Grey (junk) item | Backpack (0) |
| Armour and weapons | Bag 1 |
| Trade goods | Bag 3 |
| Anything else | Stays where it is |

- Only the backpack and bags 1-3 are sorted. **Bag 4 (the leftmost) and the keyring are left alone**,
  as a free bag.
- **Special bags are skipped** (quivers, ammo pouches, soul, herb or enchanting bags): their items are
  not touched and nothing is moved into them. If bag 3 is a quiver, trade goods stay where they are.
- One item moves every 0.25 seconds; at the end chat says "Bag sorting complete!".
- Item kinds are recognised by their English names.

## How to use
- **Minimap button** (a bag icon): left-click sorts. Hold the right button and drag to move it (once
  Minimap Button Frame has collected it, dragging is off inside that frame).
- **Key binding:** Key Bindings, "Bag Sorter" - "Sort Bags".
- Started in a fight, or a fight starts while sorting: it waits until the fight is over.
- Holding an item on the cursor: it waits for you to put it down; your item is never dropped.

## With other addons
- WIIIUI moves the bag windows; Bag Sorter only moves items and refreshes open bag windows at the end.
- ShaguTweaks' bag modules (search, free-slot count, item colours) only change the look.
- SimpleLoot looks up icons on bag changes (only while it has a message waiting); no problem.
- Minimap Button Frame collects the minimap button (`TBS_MinimapButton`). To keep it on the minimap,
  hover it and type `/mbf remove`.

## Changes
See [CHANGELOG.md](CHANGELOG.md).
