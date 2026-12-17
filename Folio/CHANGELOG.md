# Folio: changes

Newest first.

## 1.2.4
- The dark backing behind a bar is rounded at the ends too. It was a plain rectangle, and its corners
  showed through the rounded ends. The middle of the fill is drawn from the same picture as the ends,
  so ends and middle match line for line, with no half-pixel step between them.

## 1.2.3
- A progress bar's fill follows the curve of its slot at the ends. The fill is three parts: two round
  ends (the new `bar-ends` picture) and the middle; all three are cut where the progress ends.

## 1.2.2
- The two ends of a progress bar are no longer dark. The bar's round ends were drawn over the fill and
  darkened it; they are under it now. (The fill's own ends were still square; rounded in 1.2.3.)

## 1.2.1
- The icon sits exactly in the middle of its gold frame. The frame's inside had been measured one pixel
  off, so the black line was thicker on the icon's left than on its right. Now it is even all round.

## 1.2
- Every round picture has the same size: on a dark disc, four fifths of the disc (like Adventurer's
  Journal's leather book), whether cut from the game's own icons or the trade and class pictures. The
  gold frame's inside was measured again: the icon sits with an even black line on every side. The
  trade strips were cleaned up: round corners, a dark edge, a thin light line inside and a soft shadow.
  A thin strip for headings in lists.

## 1.1
- The ribbon in the fold is part of the pages' picture now (the separate long ribbon texture looked
  broken in game). The picture next to a page heading is always the one in the window's ring. Round
  pictures for the trades. The gold frame of large icons sits exactly over the icon.

## 1.0
- First version.
