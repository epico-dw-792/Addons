# SimpleFPS

A small frames-per-second counter in the bottom-right corner, without a background.

**Version** 1.0 · **By** Mert (changed for this install) · **Needs** nothing · **Saved** `SimpleFPSDB` (whether it is hidden)

## What it does
- Shows "FPS: 60" in the same font (Morpheus) and gold as ZoneIntro.
- Updates twice a second; very light (it does nothing at all while hidden).
- It cannot be clicked and never gets in the way.

## Commands
| Command | What it does |
|---|---|
| `/sfps` or `/simplefps` | Show or hide |
| `/sfps show` | Show |
| `/sfps hide` | Hide |

Hidden or shown is remembered across `/reload` and logins.

## With other addons
- ShaguTweaks-mods' "MiniMap Framerate & Latency" (off by default) puts FPS and latency boxes under the
  minimap. With both on, the FPS shows twice: pick one.
- Cinematic Travel hides it with the rest of the interface on flights.
- If it overlaps the bottom-right of WIIIUI's bar, hide it with `/sfps hide` (its place is the
  `SetPoint` line in `SimpleFPS.lua`).

## Changes
See [CHANGELOG.md](CHANGELOG.md).
