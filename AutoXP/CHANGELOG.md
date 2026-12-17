# AutoXP: changes

Newest first. Written for this install.

## 1.1 · 18 Dec 2026
- The frame is hidden while it has nothing to do, so its OnUpdate runs only during the two seconds
  before sending; 1.0 kept running it every frame for the whole session after sending. What is sent,
  when and how often is the same.
- `.toc`: the note is in English (as all in-game text here) and a version line was added.
- Checked: `test_autoxp.lua` 11/0 (1.0 and 1.1 send the same; only 1.1 stops its OnUpdate); Lua 5.0
  compile, scanner and limit checks clean.

## 1.0 · 15 Dec 2026
- First version: `.xp 1.0` on SAY, two seconds after entering the world, once per session.
