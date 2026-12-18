# Lifeblood

Your body, felt at the edges of the screen: no bars, no numbers, no text. A red glow that throbs with
your heartbeat when you are wounded, the dark closing in as your breath runs out under water, poison
and curses creeping in from the edges, stars when you are dazed. In the spirit of LifeSafer, made for
this install.

**Version** 1.0 · **By** epico-dw-792 (written for this install) · **Works with** Inner Voice 1.5 · **Saved** `LifebloodDB` (account)

## What it does
| Your body | What you see and hear |
|---|---|
| **Wounded** | Under 40% health the game's own red edge glow throbs with your heartbeat; under 20% harder. Under 50% in a fight (30% out of one) you hear the heartbeat, faster the lower your health (0.5 + 2 x health seconds apart, as LifeSafer measures it) |
| **Low mana**, in a fight | Under 30% the game's blue edge glow pulses slowly, under 15% faster. Out of a fight (drinking) it stays quiet |
| **Breath** under water | Once half your breath is gone the dark closes in from the edges, more as it runs out; air escapes in bubbles, more and more often; out of breath the dark throbs. On the surface it clears |
| **Deep water's fatigue** | The edges dim, drab, the same way |
| **Poison** | A green that creeps in from the edges, unevenly; faint while it lasts, a stronger wave when a new one takes hold, stronger with more stacks |
| **Disease** | The same in a sickly ochre |
| **Curse** | The same in violet shadow |
| **Magic** (a spell's hold) | A cold blue at the edges |
| **Dazed** | A white flash, and the edges shimmer while it lasts ("seeing stars") |
| **Fear, charm** (the game takes your control) | A dark edge pulsing fast, and a racing heart. A flight is not fear |
| **Feign Death** | The edges darken, as eyes half closed |

- Everything is drawn on the world, under the interface: the interface stays clear, and the effects stay
  when it steps aside (Looking Glass, Cinematic Travel, Alt+Z).
- With **Inner Voice 1.5** your character also thinks about it: the poison, the burning chest, the first
  breath of air after a close call, the fear, the stars (each kind at most once in 2 minutes).
- Dead or a ghost: all of it goes.

## Commands
| Command | What it does |
|---|---|
| `/lb` (or `/lifeblood`) | The settings and the commands |
| `/lb on` · `off` | All of it on or off |
| `/lb sound on` · `off` | The heartbeat and the bubbles (the glows stay) |
| `/lb strength <0.5-1.5>` | Everything fainter or stronger |
| `/lb wounds`, `mana`, `breath`, `afflictions`, `daze`, `fear`, `feign` `on` · `off` | One kind on or off |
| `/lb thoughts on` · `off` | Inner Voice's body thoughts |
| `/lb test <kind>` | Shows one for a few seconds: wounds, critical, mana, breath, drowning, exhausted, poison, disease, curse, magic, daze, fear, feign |

## With other addons
- **LifeSafer:** do not use both: they light the same red glow. Lifeblood does what LifeSafer does for
  health (the red glow throbbing with a heartbeat) and mana, and adds the rest.
- **Inner Voice 1.5:** the body thoughts (`/iv body off` silences them there, `/lb thoughts off` here).
- **Sade Ekran, Looking Glass, Cinematic Travel, WIIIUI:** nothing to set; the effects are on the world.

## Notes
- The game's own pieces: the red and blue edge glows (`Interface\FullScreenTextures\LowHealth` and
  `OutOfControl`: Blizzard made them for 1.12 and never turned them on), the debuffs' kinds
  (`UnitDebuff`), breath, fatigue and Feign Death (the game's mirror timers, as its own bars follow
  them), losing control (`PLAYER_CONTROL_LOST`).
- Lifeblood's own pieces: the two edge textures (a smooth one and an uneven, creeping one) and the
  sounds (a heartbeat, three kinds of bubbles), all made for it, so it has no one else's files in it.
- Dazed is known by its icon, which some stuns share: those flash the same way.
- The sounds play at the game's sound effect volume.

## How to install
A new addon: put the `Lifeblood` folder into `Interface\AddOns` and **start the game again** (new
textures and sounds are found only at start).

## Changes
See [CHANGELOG.md](CHANGELOG.md).
