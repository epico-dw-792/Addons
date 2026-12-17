# Laugh

A short sound (a laugh, a "bam") when you land a critical hit.

**Version** 1.0 · **By** author not given (unchanged) · **Needs** its sound files · **Saved** nothing

## What it does
- Reads your own critical hits from the combat log: melee ("You crit ...") and spells or abilities
  ("Your ... crits ..."). A German client is understood too.
- Plays one of `bam1.ogg` ... `bam5.ogg` from its folder, at random.
- After a sound it stays quiet for a second, so area damage does not make a rain of sounds.
- No settings and no commands.

## Sound files
`bam1.ogg` to `bam5.ogg` must be in `Interface\AddOns\Laugh\`. They are not in the git repository:
its `.gitignore` leaves out every `*.ogg`, `*.mp3` and `*.wav` (that is also why AI_VoiceOver's
voices are not there). Make sure they are in the game's `Laugh` folder; without them the addon gives
no error, it just plays nothing.

## With other addons
It only reads the combat log and plays a file; it touches no frame. AI_VoiceOver's voices may play
at the same moment; neither cuts the other off.

## Changes
None in this install. The code was reviewed (11 Dec 2026): it works with 1.12 and is light.
