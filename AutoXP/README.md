# AutoXP

Sends `.xp 1.0` to the server for you each time you enter the world, so you never have to type it. On
this server `.xp 1` sets your experience gains to the original (vanilla) rates; this was tried in the
game.

**Version** 1.1 · **By** epico-dw-792 (written for this install) · **Needs** the Vanilla+ server's `.xp` command · **Saved** nothing

## What it does
- Two seconds after you enter the world it sends `.xp 1.0` on SAY. The server takes it as a command;
  nobody around you sees it said.
- It sends once per session: loading screens (instances, flights, boats) do not send it again.
- A `/reload` starts Lua afresh, so it sends once more then. That is harmless; the server's answer just
  shows in chat again.
- It works on every character on the account.

## How to use
Nothing to do. To stop it, turn AutoXP off in the addon list at the character screen.

## With other addons
- No other addon here sends `.xp`.
- ShaguTweaks-extras' "Macro Tweaks" wraps `SendChatMessage` (it drops only `#showtooltip` lines) and
  passes `.xp 1.0` on unchanged.

## Changes
See [CHANGELOG.md](CHANGELOG.md).
