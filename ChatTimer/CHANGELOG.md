# ChatTimer: changes made in this install

Newest first.

## 1.1
- New `/chattime delay <seconds>`; the time is saved in `ChatTimerDB`. A broken or out-of-range value
  goes back to 15 seconds.
- The number of chat windows comes from the game's `NUM_CHAT_WINDOWS` instead of a fixed 7 (it is 7
  in 1.12 too).
