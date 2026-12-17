# Pet Mood

Your pet's happiness icon pulses softly when the pet should eat. It never feeds the pet: that is up to
you. It replaces Feed-O-Matic.

**Version** 1.0 · **By** epico-dw-792 (written for this install) · **Needs** a hunter's pet · **Saved** `PetMood_Config`

## What it does
- The happiness icon on the pet frame is the game's own: green happy, yellow content, red unhappy.
  Hovering it shows the game's own tooltip (happiness, damage done, loyalty going up or down).
- Pet Mood only makes that icon **pulse slowly**, while all three are true:
  1. the pet is not happy (yellow or red; with `/petmood red` only red),
  2. you are out of combat (a pet cannot be fed in a fight),
  3. the pet is not already eating (no Feed Pet Effect).
- It stops the moment you feed the pet; if the pet is still not green when the meal ends, it starts
  again.

## Commands
| Command | What it does |
|---|---|
| `/petmood` | What it is doing now |
| `/petmood on` · `off` | Pulsing on or off |
| `/petmood yellow` | Pulse when yellow or red (default) |
| `/petmood red` | Pulse only when red |
| `/petmood test` | Pulse for a few seconds, to see it |

## How to install
1. Delete the `GFW_FeedOMatic` folder (Pet Mood takes its place).
2. Put the `PetMood` folder into `Interface\AddOns`.

## With other addons
- Sade Ekran hides the pet frame out of combat, so you see the icon only while the interface shows
  (Alt and the like). Showing the pet frame while the pet is unhappy is Sade Ekran's smart-show job.
- Feed-O-Matic's food lines in tooltips ("your pet will eat this") and feeding by clicking the icon
  are gone.
- It only changes the transparency of `PetFrameHappiness`, and sets it back to full when it stops.
- Its global names: `PetMood_Config`, `PetMoodFrame`, `PetMoodTip`, `/petmood`.

## Changes
None since 1.0.
