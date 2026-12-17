# NewLevelFrame: changes made in this install

Newest first.

## 1.3 · 11 Dec 2026
- With Cinematic Travel's or ImmersiveDialogUI's black bands on screen the frame is drawn above them
  (DIALOG layer); "You've Reached" used to be hidden behind a band. Without bands it stays in the
  background layer.

## Before 11 Dec 2026
- Removed the UTF-8 BOM at the start of `NewLevelFrame.toc` and `main.lua`. Because of it the client
  could not read the first line (`## Interface: 11200`) and took it for a file to load: the addon could
  count as out of date and `main.lua` could fail to load.
- The level is passed to `%d` as a number (`tonumber`).
- The frame is hidden after fading out (it used to stay open, invisible).
