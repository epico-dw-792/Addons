# ReadableBooks

Books, notes you read off the ground, plaques and letters in your mailbox in a plain, readable font.

**Version** not given · **By** author not given (unchanged) · **Needs** nothing · **Saved** nothing

## What it does
The game shows these texts in its ornate Morpheus font. ReadableBooks sets `ItemTextFontNormal` (books,
notes, plaques) and `MailTextFontNormal` (letters) to the game's normal interface font
(`Fonts\FRIZQT__.TTF`), 15 points, without a shadow. The colour stays the material's own (parchment,
stone, marble).

## How to use
Nothing to set; it works while it is on. For another font or size, change `fontPath` and `fontSize`
in the first two lines of `core.lua`.

## With other addons
- No other addon in this install touches these two fonts.
- ShaguTweaks' "Darkened UI", if on, puts a readable backing behind the book; no conflict.
- Cinematic Travel: a book you open during its campfire mode stays open. A book already open when
  the mode starts is closed (the game ends the reading, so it cannot come back).
- ImmersiveDialogUI shows quest and gossip texts itself; ReadableBooks leaves them alone.

## Changes
None in this install. The code was reviewed; no faults found.
