# ChatTimer

How long chat lines stay on screen before they fade.

**Version** 1.1 · **By** author not given (changed for this install) · **Needs** nothing · **Saved** `ChatTimerDB` (account-wide)

## What it does
- At login it sets how long lines stay visible in every chat window. The default here is
  **15 seconds** (Blizzard's is 120). Faded lines come back when you scroll up with the mouse wheel.
- You can change the time in game; it is saved and used by all your characters.
- Despite its name it adds **no** timestamps.

## Commands
| Command | What it does |
|---|---|
| `/chattime` or `/chattimer` | Shows the current time and help |
| `/chattime delay <seconds>` | Seconds before lines fade (1-3600), e.g. `/chattime delay 10` |
| `/chattime <seconds>` | The same, shorter: `/chattime 10` |
| `/chattime reset` | Back to 15 seconds |

A change applies to every chat window at once; no `/reload` needed.

## With other addons
- WIIIUI places the chat windows, sets their layer and the mouse-wheel scrolling; ChatTimer only sets
  the fade time. No conflict.
- ShaguTweaks' "Chat Timestamps" and "Chat History" add timestamps and history; they do a different
  job and work alongside.
- Inner Voice's thoughts are chat lines too, so they stay as long as you set here.
- No other addon changes the fade time or uses `/chattime` or `ChatTimerDB`.

## Changes
See [CHANGELOG.md](CHANGELOG.md).
