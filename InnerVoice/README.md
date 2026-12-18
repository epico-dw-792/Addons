# Inner Voice

Your character's thoughts, written to **your own** chat frame only. Nothing goes to a channel, a group
or another player; only you see these lines.

```
Elaria thinks: I dreamed of owls in the branches of Teldrassil, calling softly to the moon.
```

**Version** 1.5 · **By** epico-dw-792 (written for this install) · **Needs** nothing · **Works with** Adventurer's Journal, Lifeblood · **Saved** `InnerVoiceDB` (per character)

## What it does
Simple English with a fantasy air. Every race has its own voice and lore: a human prays to the Light
and dreams of the fall of Lordaeron; a dwarf misses Thunderbrew; a gnome cannot forget Gnomeregan's
radiation; a night elf belongs to Elune and the moonlight; an orc remembers the internment camps; a
troll says "mon"; a tauren says An'she and Mu'sha; the Forsaken **never sleep**. Close to 600 lines in
all. A line does not come again until every line of its pool has been said once, and that order is
remembered between sessions.

## When it speaks
| What happened | What you think |
|---|---|
| **Logging in** after at least 20 minutes away | Logged out in an inn or a city: a good sleep. Out in the wild: a bad night, a nightmare. In a dungeon: a dark waking; as a ghost, a cold grey one |
| Logging in after 2-20 minutes | A short-rest line. A `/reload` says nothing |
| A level 1 character's first login | A "first steps" line for the race's starting land |
| An odd level | "I'm getting stronger" |
| An even level | A class line: "I should see my trainer" (before level 10 no city is named: the trainer is in your village then) |
| Entering your race's capital with a trainer visit due | "While I'm here I should see my trainer". It ends when you open a class trainer's window (trade trainers do not count) |
| Levels 10 and 60 | Milestone lines |
| Levels 40 and 60 | A mount thought, once. Names a place for your race; paladins and warlocks think of their summoned mount |
| Under 25% health in a fight | A desperate thought (at most once in 90 seconds) |
| Armour turning yellow or red | "I should find a blacksmith" |
| Targeting a skull-level enemy | "I should stay away from that one" (quiet in dungeons) |
| Landing after a flight | Stiff legs and the like |
| Dawn (06:00) and dusk (20:00) | By the sky you see, outside dungeons: the hour ComfyAtmosphere's sky shows (your computer's clock or a fixed hour), otherwise the server's |
| Death and coming back | A last thought, then relief. Only turning into a ghost does not count as coming back |
| **Companion (1.1):** a new pet's first arrival | A line about the new friend (not for the pet you had when Inner Voice was installed) |
| Your pet under 30% health in a fight | "Hold on, {pet}!" and the like (at most every 2 minutes) |
| Your pet dies / Revive Pet brings it back | Grief, then relief |
| Your pet turns unhappy (red) | "I owe it a meal" and the like (at most every 10 minutes) |
| A hunter's ammo under 100 / run out | Once each; not again until refilled |
| **Your body (1.5, with Lifeblood)** | Poison, disease, a curse or a spell taking hold; running out of breath under water and reaching the air again after a close call; fear taking your control; being dazed; deep water's fatigue. Lifeblood sees it and hands the thought over; each kind at most once in 2 minutes, said at once (it is about the fight) |
| **Sitting down to eat or drink (1.4)** | A short thought at the meal; a drink line when only drinking. A few lines per race (the dwarf misses his ale, the troll says "mon"); the Forsaken have no taste left and think only their own lines. At most every 15 minutes; a `/reload` during a meal is not a new meal |

Level, trainer, armour, flight, sky and meal thoughts wait until a fight is over. They also wait in
flight (Cinematic Travel hides the chat then) and while you talk to someone (ImmersiveDialogUI hides
it). There are at least 2.5 seconds between two thoughts.

## With Adventurer's Journal
The waking thought becomes the first sentence of that day's journal page. Without the journal Inner
Voice works on its own.

## Commands
| Command | What it does |
|---|---|
| `/iv` (or `/innervoice`) | Settings and help |
| `/iv on` · `off` | All thoughts on or off |
| `/iv name` | Whether "Elaria thinks:" comes first |
| `/iv screen` | Also show a thought like a subtitle below the middle of the screen (off by default) |
| `/iv level`, `trainer`, `lowhp`, `armor`, `skull`, `flight`, `sky`, `death`, `companion`, `meal`, `body` | That kind of thought on or off (you can add `on` or `off`) |
| `/iv again` | Today's waking thought again |
| `/iv test [kind]` | A sample thought. Kinds: wakeRested, wakeRough, nap, trainer, skull, landing, dawn, meal, drink, bodyPoison, bodyDrowning, bodyAir, bodyFear ... |
| `/iv reset` | Shuffles the order of the lines again |

Settings and the order of lines are kept per character.

## With other addons
- **ChatTimer:** chat lines fade after 15 seconds, so thoughts do too; scroll up with the mouse wheel to
  see them again.
- **HideErrorFrame** hides the game's red error frame, so `/iv screen` uses a small frame of its own
  (`InnerVoiceScreen`), 200 pixels below the middle so it does not overlap ZoneIntro (middle),
  ElegantSubZones and NewLevelFrame (top).
- **Cinematic Travel:** the landing thought comes after the interface is back.
- **NewLevelFrame, ZoneIntro:** level and city thoughts come a few seconds later, after their show.
- **Lifeblood (1.5):** calls `InnerVoice_Body(kind)` when your body changes (poison, disease, curse,
  magic, drowning, air, fear, dazed, exhausted); `/iv body off` silences these thoughts only.
- **ComfyAtmosphere:** for dawn and dusk the DLL's `comfyTimeShown` value is read (only read).
- **RPG Camera:** its meal camera comes down with you while you eat; the meal thought comes with it.
- It wraps or changes no game function; it only listens to events.

## Changes
See [CHANGELOG.md](CHANGELOG.md).
