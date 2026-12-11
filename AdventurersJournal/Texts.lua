-- Adventurer's Journal: the words.
-- Simple English, first person, past tense. {name} is filled in from the entry.
-- Each list holds variants; one is picked when the entry is written and kept with it.

AdventurersJournal_Texts = {}
local T = AdventurersJournal_Texts

-- a new day without a waking thought from Inner Voice
T.dayStart = {
	morning = {
		"Morning came to {zone}, and I was ready to go.",
		"I woke early in {zone}. The light was soft and grey.",
		"A new morning in {zone}. I packed my things and set out.",
	},
	day = {
		"The day was already bright when I set out in {zone}.",
		"I started late, with the sun high over {zone}.",
		"Midday in {zone}. Time to get moving.",
	},
	evening = {
		"The sun was low over {zone} when my day began.",
		"Evening light fell on {zone} as I set out.",
		"I began my day as the sky over {zone} turned red.",
	},
	night = {
		"It was dark in {zone} when I took up my pack again.",
		"I set out under the night sky of {zone}.",
		"The stars were out over {zone}. I could not sit still.",
	},
}
T.firstDay = {
	"My journey began here, in {zone}. I did not know yet how far it would take me.",
	"This is where it all started: {zone}. I was young, and the world was wide.",
}

-- time of day changes between entries
T.turn = {
	morning = { "The sun came up.", "Dawn broke over {zone}.", "A new morning came.", "The night ended, and the birds began to sing." },
	day = { "The sun climbed high.", "By midday I was on the move again.", "The day grew warm." },
	evening = { "The sun began to set.", "Evening came.", "The light turned gold, then red." },
	night = { "Night fell.", "The stars came out over {zone}.", "Darkness settled over {zone}." },
}

-- 1.5: coming back to the journal later the same day
T.resume = {
	"Later that day I took up the road again in {zone}.",
	"After a rest I set out once more from {zone}.",
	"When I came back to it, {zone} was still waiting for me.",
	"I had stopped for a while. Now {zone} called me back.",
}

T.zoneNew = {
	"I set foot in {zone} for the first time.",
	"My road led me into {zone}. I had never been here before.",
	"I crossed into {zone}. New land, new dangers.",
	"{zone}. I had heard the name, and now I saw it with my own eyes.",
}
T.zoneArrive = {
	"My road led me into {zone}.",
	"I came to {zone}.",
	"I crossed into {zone}.",
	"I made my way to {zone}.",
}
T.zoneBack = {
	"I traveled back to {zone}.",
	"I returned to {zone}.",
	"Once more I walked the roads of {zone}.",
	"My feet carried me back to {zone}.",
}

T.explore = {
	"I found {sub}.",
	"I came upon {sub}, a place I did not know.",
	"Exploring, I discovered {sub}.",
	"My wandering brought me to {sub}.",
	"I stood for a while at {sub} and looked around.",
}

T.dungeonNew = {
	"I went down into {zone}. Nothing in my life had prepared me for it.",
	"I entered {zone} for the first time. The air was cold and heavy.",
	"The gates of {zone} closed behind me. I held my weapon tight.",
}
T.dungeonBack = {
	"I went back into {zone}.",
	"Once again I walked into {zone}.",
	"I returned to the depths of {zone}.",
}

T.accept = {
	"{npc} asked for my help. The task: \"{title}\".",
	"I agreed to help {npc} with \"{title}\".",
	"{npc} gave me a task: \"{title}\".",
	"I took on a new task from {npc}: \"{title}\".",
	"{npc} told me about a problem. I promised to deal with it: \"{title}\".",
}
T.acceptNoNpc = {
	"I picked up a new task: \"{title}\".",
	"A new task found me: \"{title}\".",
}
T.complete = {
	"I finished \"{title}\" and returned to {npc}.",
	"{npc} thanked me. \"{title}\" was done.",
	"I brought good news to {npc}. \"{title}\" was over.",
	"\"{title}\" was finished. {npc} was pleased.",
	"I reported back to {npc}. Another task done: \"{title}\".",
}
T.completeNoNpc = {
	"I finished \"{title}\".",
	"\"{title}\" was done.",
}
-- 1.2: with Innkeeper Rumors
T.acceptRumor = {
	"It was {who} who had put me onto it.",
	"I had heard of it from {who}.",
	"{who} had mentioned it over a drink, and here I was.",
}
T.completeGot = {
	"For my trouble I was given {got}.",
	"{npc} paid me with {got}.",
	"I walked away with {got}.",
}
T.completeGotNoNpc = {
	"For my trouble I was given {got}.",
	"I walked away with {got}.",
}
T.rumorHeard = {
	"{who} told me what the folk around {zone} needed: {count}.",
	"Over a drink, {who} shared the talk of {zone}. {count}, by the sound of it.",
	"I asked {who} about work. There was {count} in {zone}.",
}
T.rumorNone = {
	"I asked {who} about work in {zone}, but there was no news for me.",
}

T.abandon = {
	"I gave up on \"{title}\". Some roads are not mine to walk.",
	"I let \"{title}\" go.",
	"\"{title}\" would have to wait for someone else.",
}

T.level = {
	"I grew stronger. I am now level {level}.",
	"Level {level}. I could feel the change in my bones.",
	"My skills sharpened. I reached level {level}.",
	"Another step forward: level {level}.",
	"I felt more sure of myself today. Level {level}.",
}
T.levelSpecial = {
	[10] = "Level 10. I was no longer a beginner, and the world began to notice me.",
	[20] = "Level 20. The roads felt shorter now, and my enemies looked smaller.",
	[30] = "Level 30. I had seen a lot of the world. There was still much more.",
	[40] = "Level 40. Old warriors started to nod at me when I passed.",
	[50] = "Level 50. The great dangers of the world were now within my reach.",
	[60] = "Level 60. I had become what I trained for. Now the real road begins.",
}

T.deathBy = {
	"{killer} struck me down at {place}.",
	"I fell at {place}. {killer} was too strong for me.",
	"Darkness took me at {place}. The last thing I saw was {killer}.",
	"{killer} won our fight at {place}. I will not forget that name.",
}
T.death = {
	"I died at {place}.",
	"My strength ran out at {place}, and I fell.",
	"I fell at {place}. Everything went dark.",
}
T.deathFall = {
	"I fell from a great height at {place}. A foolish death.",
	"The ground at {place} was further down than I thought.",
}
T.deathWater = {
	"The water took me at {place}. I ran out of air.",
	"I swam too far at {place}, and the water pulled me down.",
}
T.deathFire = {
	"Fire took me at {place}.",
	"I burned at {place}. I should have kept my distance.",
}
T.alive = {
	"My spirit found its way back. I lived again.",
	"I came back from death, weak but alive.",
	"I woke in my own body again and took a long breath.",
}

T.kill = {
	rare = {
		"I hunted down {name}, a rare beast few have seen.",
		"{name} crossed my path. Few people ever find it. I defeated it.",
		"I tracked and killed {name}. A story to tell at the inn.",
	},
	rareelite = {
		"{name} was rare and dangerous. I won anyway.",
		"I fought {name}, a rare and mighty foe, and lived to write about it.",
	},
	elite = {
		"I defeated {name}, a mighty foe.",
		"{name} was strong, but I was stronger today.",
		"I brought down {name}. My arms still shake.",
	},
	worldboss = {
		"{name} fell. I will remember this day for a long time.",
		"We brought down {name}. The ground still shakes in my memory.",
	},
}

T.loot = {
	[3] = {
		"I found {item}. A fine piece.",
		"Luck smiled on me: {item}.",
		"I got my hands on {item}. It was worth the trouble.",
	},
	[4] = {
		"{item}! Something truly special.",
		"I could not believe my eyes: {item}.",
	},
	[5] = {
		"{item}. A legend in my own hands.",
	},
}

T.taxiNew = {
	"I learned the flight path to {node}.",
	"The flight master marked {node} on my map.",
	"Now I can fly to {node}.",
}
T.flight = {
	"I flew from {from} to {to}.",
	"The flight carried me from {from} to {to}.",
	"I watched the land pass below me on the way from {from} to {to}.",
	"From {from} I took to the air. I landed in {to}.",
}

T.rep = {
	"I am now {standing} with {faction}.",
	"My name means more to {faction} now. They see me as {standing}.",
	"{faction} trusts me more these days: {standing}.",
}
T.home = {
	"I made {place} my home. A bed waits for me there.",
	"I told the innkeeper of {place} that I would return. It is my home now.",
	"{place} is my home for now. It felt good to say it.",
}
T.skill = {
	"My {skill} skill reached {value}.",
	"I got better at {skill}. Now {value}.",
	"Practice paid off: {skill} {value}.",
}
T.skillNew = {
	"I began to learn {skill}.",
	"I started a new trade: {skill}.",
}
T.money = {
	"I carried {gold} gold for the first time.",
	"My purse grew heavy: {gold} gold.",
	"{gold} gold. I had never been this rich.",
}
T.moneyFirst = "My first gold coin! I held it in my hand for a long time."
T.learn = {
	"My trainer taught me: {spells}.",
	"I learned new things today: {spells}.",
	"Hours of practice gave me something new: {spells}.",
}
T.noteIntro = "I wrote down:"

-- 1.x: the companion (a hunter's pet). {pet} its name, {family} what it is (wolf, cat ...)
T.petNew = {
	"I tamed {pet}, a {family}, in {zone}. It watched me a long time before it trusted me.",
	"A {family} chose to follow me in {zone}. I named it {pet}.",
	"{pet} joined me today, a {family} from {zone}. We will learn each other's ways.",
}
T.petFirst = {
	"{pet} the {family} has walked at my side for some time now. It deserves a place in these pages.",
	"I should have written about {pet} sooner. My {family} has been with me on every road so far.",
}
T.petDeath = {
	"{pet} fell at {place}. I was too slow to save it.",
	"At {place}, {pet} went down fighting for me.",
	"{pet} was struck down at {place}. The silence after was the worst part.",
}

-- the first time you arrive somewhere: a short impression (simple English)
T.zoneFlavor = {
	-- Kalimdor
	["Teldrassil"] = "The great tree hummed softly under my feet, and the forest glowed with purple light.",
	["Darnassus"] = "White stone and quiet water. The city of the Kaldorei felt calm and very old.",
	["Darkshore"] = "Grey waves and a long, sad coast. Old night elf towns lay in ruins along the shore.",
	["Ashenvale"] = "Tall old trees and deep green shadows. Somewhere in the woods, axes were ringing.",
	["Stonetalon Mountains"] = "High peaks and wind. In the valleys, the land was cut and burned by goblin machines.",
	["Desolace"] = "Bones, dust and grey earth. Centaur drums sounded far away.",
	["Feralas"] = "Giant trees, warm rain and ruins of an old elven city lost in the green.",
	["Thousand Needles"] = "Rock towers rose from the canyon floor like spears.",
	["Tanaris"] = "Sand to the edge of the sky. Only Gadgetzan's walls promised water.",
	["Un'Goro Crater"] = "Steam, giant ferns and the roar of beasts from another age.",
	["Silithus"] = "The sand itself seemed alive. Something waited under it.",
	["Azshara"] = "Red leaves and empty ruins. The ghosts of an old empire still walked here.",
	["Felwood"] = "The forest was sick. Green slime ran in the rivers and the trees were twisted.",
	["Winterspring"] = "Snow, silence and the cold light of the moon on the hills.",
	["Moonglade"] = "Peace. Even the wind was quiet in the druids' valley.",
	["The Barrens"] = "Dry grass and endless plains under a hot sun.",
	["Durotar"] = "Red rock, hard sun and spiky orc towers.",
	["Mulgore"] = "Green hills and a big sky. Kodo walked slowly through the grass.",
	["Orgrimmar"] = "Fire, iron and drums. The orc city was loud and proud.",
	["Thunder Bluff"] = "Wooden bridges between high cliffs, and the wind singing through them.",
	["Dustwallow Marsh"] = "Wet ground, black water and the smell of the swamp.",
	-- Eastern Kingdoms
	["Elwynn Forest"] = "Green fields, quiet farms and the white walls of Stormwind in the distance.",
	["Stormwind City"] = "Stone streets full of people. The city of men stood strong behind its walls.",
	["Westfall"] = "Empty farms and dry fields. Bandits watched from the hills.",
	["Redridge Mountains"] = "Red hills around a calm lake. Smoke rose from orc camps in the hills.",
	["Duskwood"] = "Dark trees that never saw the sun. Something howled in the night.",
	["Stranglethorn Vale"] = "Hot jungle, loud birds and the sound of something big moving in the trees.",
	["Dun Morogh"] = "Snow on every hill and the smell of smoke and ale from dwarven chimneys.",
	["Ironforge"] = "A city inside the mountain, full of hammers, fire and loud laughter.",
	["Loch Modan"] = "A great blue lake held back by a stone dam.",
	["Wetlands"] = "Rain, mud and old stone. Crocolisks waited in the reeds.",
	["Arathi Highlands"] = "Wide grassy hills and the old stones of a lost kingdom.",
	["Hillsbrad Foothills"] = "Green farmland with a cold war hanging over it.",
	["Alterac Mountains"] = "Cold peaks and the bitter ruins of a traitor kingdom.",
	["Silverpine Forest"] = "Grey pines and fog. Wolves and worse moved between the trees.",
	["Tirisfal Glades"] = "Dead trees, cold mist and the silence of a land that died once.",
	["Undercity"] = "Green light in the tunnels under a fallen capital. The dead walked here as citizens.",
	["Western Plaguelands"] = "The plague still lay over this land like a sickness in the air.",
	["Eastern Plaguelands"] = "Nothing here was alive the way it should be.",
	["The Hinterlands"] = "Wild green hills, gryphon nests and troll ruins.",
	["Badlands"] = "Cracked earth, hot wind and the bones of great beasts.",
	["Searing Gorge"] = "Black rock, hot air and the noise of the Dark Iron forges.",
	["Burning Steppes"] = "The ground burned and the sky was full of ash.",
	["Blasted Lands"] = "Red earth and a broken sky. The Dark Portal stood in the distance.",
	["Swamp of Sorrows"] = "Grey water and dead trees. The name fit the place.",
	["Deadwind Pass"] = "Dead trees and a cold wind. Karazhan's tower watched over the pass.",
}
T.dungeonFlavor = {
	["Ragefire Chasm"] = "Hot tunnels under Orgrimmar, full of the smell of sulfur.",
	["The Deadmines"] = "Dark mine tunnels, and the sound of hammers deep below.",
	["Wailing Caverns"] = "Damp caves full of strange green light and the voices of sleeping druids.",
	["Shadowfang Keep"] = "Cold halls, howls in the dark and the smell of wolves.",
	["Blackfathom Deeps"] = "Black water and old temple stones under the sea.",
	["The Stockade"] = "Stone cells, angry prisoners and the noise of a riot.",
	["Gnomeregan"] = "Broken machines, poison air and the sad remains of a great gnome city.",
	["Razorfen Kraul"] = "A maze of thorns, and the grunts of the quilboar everywhere.",
	["Scarlet Monastery"] = "Red banners and cold eyes. The Crusade did not like visitors.",
	["Razorfen Downs"] = "Thorns, bones and the cold touch of the Scourge.",
	["Uldaman"] = "Old stone halls built by hands much older than the dwarves.",
	["Zul'Farrak"] = "A troll city in the sand, full of drums and old gods.",
	["Maraudon"] = "Crystal caves, poison water and the grave of the father of the centaurs.",
	["The Temple of Atal'Hakkar"] = "A sunken temple, half under water, full of dark troll magic.",
	["Blackrock Depths"] = "A whole city of fire and iron inside the mountain.",
	["Blackrock Spire"] = "The orc fortress at the top of the black mountain. Dragons were near.",
	["Dire Maul"] = "Huge elven ruins, ogres in the halls and old magic in the walls.",
	["Scholomance"] = "A school for necromancers. The books whispered.",
	["Stratholme"] = "A burning city of the dead. I still remember the smell.",
	["Zul'Gurub"] = "Jungle temples of the blood god. The air itself felt hungry.",
	["Molten Core"] = "Rivers of fire under the mountain, and the heat of an angry god.",
	["Onyxia's Lair"] = "Bones and gold in the dragon's cave.",
	["Blackwing Lair"] = "Black dragons and cruel experiments at the top of the spire.",
	["Naxxramas"] = "A flying fortress of the dead. Cold to the bone.",
}
