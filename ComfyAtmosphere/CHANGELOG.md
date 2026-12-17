# ComfyAtmosphere: changes made in this install

Newest first. All in `ComfyAtmosphere.lua`; the settings themselves, the `/atmos` command, the defaults,
the look and the part that talks to the DLL are unchanged.

## 11 Dec 2026 review
- **Polling for nothing without the DLL:** the notice frame (comfyNotice) asked for a CVar that does not
  exist twice a second all session even with no DLL loaded (an error caught by pcall each time). It now
  stops at login when there is no DLL. With the DLL, notices come as before.
- **"No settings page" every login:** the plain 1.12 client (no `GameOptions` table) cannot have an
  Atmosphere page, and "this client's options panel has no page..." went to chat at every login and
  `/reload`. It is now written once (`ComfyAtmosphereDB.noPanelNoticeShown`).
- **Missing CVar guards:** CVars another DLL version may lack are now checked before being read: shadow
  sync (`comfyVolume`, run twice a second, would error every time if missing), dependencies in the
  settings window (a missing one leaves that setting grey), the debug panel's view (`comfyDebugView`;
  missing counts as 0, and ">" and "<" print a short message). On clients without `GetCVarDefault` the
  round shadow falls back to the game's default, 1.
- The DLL that matches this version (v0.17.1) has all these CVars; with it nothing changes.

## Before 11 Dec 2026
- **The minimap button did not answer clicks.** Its right-click menu is built with
  `UIDropDownMenu_CreateInfo`, which came in 2.x and is missing in 1.12. 1.12's
  `UIDropDownMenu_Initialize` builds the menu at once, so the error came at login and the button stopped
  before getting its click handler and its place on the minimap. `MenuInfo()` now gives a plain table
  when that function is missing (1.12 menu rows are plain tables anyway). Left-click opens the settings
  window, right-click the menu.
