# ComfyAtmosphere

The addon half of comfyatmosphere: settings for fog, light, shadows, water and grass drawn by the
`comfyatmos.dll` client mod. Source: https://github.com/aloofbit/comfyatmosphere, version
v0.17.1-alpha (`addon/ComfyAtmosphere`), GPL-3.0.

**Version** v0.17.1-alpha · **By** comfy-wow (changed for this install) · **Needs** the `comfyatmos.dll` client mod · **Saved** `ComfyAtmosphereDB` (account-wide)

## How to use
- **Minimap button:** left-click opens the settings window, right-click opens its menu.
- On clients with a data-driven options panel the settings are also under Video > Atmosphere. The plain
  1.12 client has no such page; use `/atmos` and the minimap button (chat says so once).
- Key Bindings > ComfyAtmosphere has keys for every action (none bound at first): probe, stats, debug
  panel, reading `comfyatmos.ini` again, sun rays, volumetric light, benchmark, time of day earlier or
  later, day and night.
- The DLL's own keys (F11, F12, Ctrl+PageUp and the rest) are off unless the debug panel's *Developer
  keys* box is ticked.

## Commands
| Command | What it does |
|---|---|
| `/atmos` | Settings and commands, passed to the DLL |
| `/atmos stats` | The DLL's figures on screen, for finding faults |
| `/atmos debug` | A panel of fault-finding buttons, and the time of day |

## Notes
Without the DLL the addon stays quiet: no settings take effect and it does not poll for the DLL.

## Changes
See [CHANGELOG.md](CHANGELOG.md) for the changes made in this install.
