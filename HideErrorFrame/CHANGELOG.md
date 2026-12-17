# HideErrorFrame: changes made in this install

Newest first.

## 1.1 · 11 Dec 2026
- The frame is no longer hidden as a whole. The game's own error, info and system lines
  (`UI_ERROR_MESSAGE`, `UI_INFO_MESSAGE`, `SYSMSG`) are taken off it; other addons' lines stay hidden.
  Only quest progress and discoveries that match the game's own strings (GlobalStrings) are shown, in
  yellow. Setting saved in `HideErrorFrameDB`.

## Before 11 Dec 2026
- The old code typed `/script UIErrorsFrame:Hide()` into `DEFAULT_CHAT_FRAME.editBox` and sent it
  through chat. `editBox` belongs to later clients (1.12 has a single `ChatFrameEditBox`), so in 1.12 it
  most likely raised a Lua error and hid nothing; the `function(self, event, ...)` form did not fit
  1.12 either. The frame is now hidden directly.
