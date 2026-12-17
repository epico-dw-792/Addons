-- Adventurer's Journal: the words.
-- 1.8: written as a traveller would write in a diary at the end of the day: first person, past
-- tense, plain English, with a little feeling. The narrator in Journal.lua joins related things
-- (a task handed in and the next one taken, a chain going on, a run of trainer lessons) so the page
-- reads as a story, not a list.
-- {name} is filled in from the entry. Each list holds variants; one is picked when the entry is
-- written and kept with it, so a day always reads the same.

AdventurersJournal_Texts = {}
local T = AdventurersJournal_Texts

-- a new day without a waking thought from Inner Voice
T.dayStart = {
	morning = {
		"Grey morning light over {zone}. I laced my boots, checked my pack and went out to meet the day.",
		"I woke early in {zone}, before the birds had properly started. The road was quiet, and so was I.",
		"Dew on everything in {zone}. I ate something cold, rolled up my blanket and set off.",
	},
	day = {
		"The sun was already high over {zone} when I set out. Late, but rested.",
		"I started late, with {zone} warm and busy around me. There was no use hurrying the day now.",
		"It was midday in {zone} before I picked up my pack. Better late than never.",
	},
	evening = {
		"The light was going gold over {zone} when my day began. Some of my best work is done at dusk.",
		"I set out from {zone} with the sun low and the shadows long.",
		"Evening in {zone}. Most folk were heading home; I was heading out.",
	},
	night = {
		"It was full dark in {zone} when I took up my pack again. Sleep would not come, so the road would have to.",
		"I set out under the stars of {zone}, the night cool and close around me.",
		"Night over {zone}. I could not sit still, so I did not.",
	},
}
T.firstDay = {
	"My journey began here, in {zone}. I did not know yet how far it would take me.",
	"This is where it all started: {zone}. I was young, and the world was very wide.",
	"I opened this journal in {zone}, with clean pages and no idea what I would fill them with.",
}

-- time of day changes between entries
T.turn = {
	morning = { "The sun came up.", "Dawn broke over {zone}.", "Morning crept in, grey and then gold.", "The night ended, and the birds started up." },
	day = { "The sun climbed high.", "By midday I was on the move again.", "The day grew warm." },
	evening = { "The sun began to set.", "Evening came on.", "The light turned gold, then red." },
	night = { "Night fell.", "The stars came out over {zone}.", "Darkness settled over {zone}." },
}
-- 1.8: a break and a new time of day at once: one line, not two
T.resumeTurn = {
	morning = { "When I came back to the road it was morning in {zone}.", "I slept a while and woke to a new morning in {zone}." },
	day = { "After a rest I took up the road again, the sun high over {zone}.", "It was the middle of the day when I set out again from {zone}." },
	evening = { "When I came back to it, evening had come to {zone}.", "I rested, and the day was nearly gone when I set out again from {zone}." },
	night = { "It was dark when I set out again from {zone}.", "I rested until nightfall, then went back out into {zone}." },
}

-- 1.5: coming back to the journal later the same day
T.resume = {
	"Later that day I took up the road again in {zone}.",
	"After a rest I set out once more from {zone}.",
	"When I came back to it, {zone} was still waiting for me.",
	"I stopped for a while, ate something, and went back out into {zone}.",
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
	"I went back to {zone}.",
	"I returned to {zone}.",
	"Once more I walked the roads of {zone}.",
	"My feet carried me back to {zone}.",
}

T.explore = {
	"I found {sub}.",
	"I came upon {sub}, a place I did not know.",
	"Off the path I found {sub}, and stopped to take it in.",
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

-- quests ---------------------------------------------------------------------------------------
-- {title} is the quest's name. {obj} (1.8) is what I was asked to do, from the quest's own
-- objective, turned to read "bring the fangs to Tenaron" (it is only there for quests taken
-- since 1.8, and only when it reads well).
T.accept = {
	"{npc} asked for my help with something: \"{title}\".",
	"{npc} needed help, and I agreed: \"{title}\".",
	"{npc} had work for me: \"{title}\".",
	"I took on a new task from {npc}: \"{title}\".",
	"{npc} told me about a problem, and I promised to deal with it: \"{title}\".",
}
T.acceptNoNpc = {
	"A new task found me: \"{title}\".",
	"I took on \"{title}\". Somebody had to.",
}
-- 1.8: the objective is known
T.acceptObj = {
	"{npc} asked me to {obj}.",
	"{npc} needed someone to {obj}, and I said I would.",
	"I promised {npc} that I would {obj}.",
	"{npc} had a favour to ask: would I {obj}? I said yes.",
	"There was work with {npc}: I was to {obj}.",
}
-- the objective names the quest giver themself ("bring it to Tenaron"): no need to say it twice
T.acceptObjSelf = {
	"I promised to {obj}.",
	"I gave my word that I would {obj}.",
	"My next task was to {obj}.",
	"I agreed to {obj}.",
}
T.acceptObjNoNpc = {
	"I set myself a new task: to {obj}.",
	"A new task found me: I was to {obj}.",
}
-- another task taken right after the last one
T.acceptMore = {
	"{npc} had a task for me as well: \"{title}\".",
	"Before I could leave, {npc} asked for help with \"{title}\".",
	"Then {npc} came to me about \"{title}\".",
	"Nearby, {npc} had troubles of their own: \"{title}\".",
}
T.acceptMoreObj = {
	"{npc} had something for me too: I was to {obj}.",
	"Before I could leave, {npc} asked me to {obj}.",
	"Then {npc} asked me to {obj}.",
	"Nearby, {npc} needed someone to {obj}. I said I would.",
}
-- the same quest giver, one task after the other
T.acceptSame = {
	"{npc} had more for me: \"{title}\".",
	"{npc} was not done with me yet: \"{title}\".",
	"There was a second job from {npc}: \"{title}\".",
}
T.acceptSameObj = {
	"{npc} also asked me to {obj}.",
	"{npc} was not done with me yet: I was also to {obj}.",
	"On top of that, {npc} wanted me to {obj}.",
}

T.complete = {
	"I went back to {npc}. \"{title}\" was done.",
	"{npc} thanked me. \"{title}\" was finished.",
	"I brought good news to {npc}: \"{title}\" was over.",
	"\"{title}\" was done at last, and {npc} was pleased.",
	"I reported back to {npc}, and that was the end of \"{title}\".",
}
-- handed in soon after it was taken
T.completeQuick = {
	"It did not take long: \"{title}\" was done, and {npc} was pleased.",
	"I was back with {npc} before long. \"{title}\" was done.",
	"That one was quick. \"{title}\" was finished, and {npc} thanked me.",
}
T.completeNoNpc = {
	"\"{title}\" was done.",
	"I finished \"{title}\".",
}
-- 1.8: the quest giver's first words on my return ({say}), as they said them
T.completeSay = {
	"\"{sayc}\" {npc} said when I came back. That was the end of \"{title}\".",
	"I went back to {npc}. \"{say}\" And so \"{title}\" was done.",
	"\"{title}\" was finished. \"{sayc}\" {npc} told me.",
}
-- a run of tasks handed in one after the other
T.completeMore = {
	"Then I went to {npc}: \"{title}\" was done as well.",
	"{npc} was next to hear good news. \"{title}\" was finished.",
	"I also had news for {npc}: \"{title}\" was over.",
	"After that, \"{title}\" for {npc}. Done.",
}
-- handed in, and the same quest giver at once had something new
-- ... and paid me first ({got})
T.handoverGot = {
	"{npc} paid me with {got} for \"{done}\", and at once had something new: \"{title}\".",
	"For \"{done}\" {npc} gave me {got}, then asked me to take on \"{title}\".",
	"{npc} was pleased with \"{done}\" and gave me {got}. Then came more work: \"{title}\".",
}
T.handoverGotObj = {
	"{npc} paid me with {got} for \"{done}\", then asked me to {obj}.",
	"For \"{done}\" {npc} gave me {got}, and then asked me to {obj}.",
	"{npc} was pleased with \"{done}\" and gave me {got}. Then came more work: I was to {obj}.",
}
T.chainGot = {
	"{npc} paid me with {got}, but \"{title}\" was not over yet: there was more to do.",
	"I went back to {npc} and was given {got}, but the matter of \"{title}\" did not end there.",
	"{npc} gave me {got} and sent me straight back out. \"{title}\" went on.",
}
T.chainGotObj = {
	"{npc} paid me with {got}, but \"{title}\" was not over yet: next I was to {obj}.",
	"I went back to {npc} and was given {got}, but there was more to \"{title}\": I was to {obj}.",
	"{npc} gave me {got} and sent me straight back out to {obj}.",
}
T.handover = {
	"{npc} thanked me for \"{done}\" and at once had something new: \"{title}\".",
	"With \"{done}\" finished, {npc} asked me to take on \"{title}\".",
	"{npc} was pleased with \"{done}\". My reward was more work: \"{title}\".",
}
T.handoverObj = {
	"{npc} thanked me for \"{done}\", then asked me to {obj}.",
	"With \"{done}\" finished, {npc} wanted me to {obj}.",
	"{npc} was pleased with \"{done}\". My reward was more work: I was to {obj}.",
}
-- handed in, and the story goes on under the same name (a chain)
T.chain = {
	"I went back to {npc}, but \"{title}\" was not over yet: there was more to do.",
	"{npc} was pleased, but the matter of \"{title}\" did not end there.",
	"I reported to {npc}, who sent me straight back out. \"{title}\" went on.",
}
-- and again, the next step of the same chain right after
T.chainAgain = {
	"And again {npc} sent me back out: \"{title}\" still was not done.",
	"Once more I reported to {npc}, and once more there was more to do.",
	"{npc} had yet another step for me. \"{title}\" was a long road.",
}
T.chainObj = {
	"I went back to {npc}, but \"{title}\" was not over yet: next I was to {obj}.",
	"{npc} was pleased, but there was more to \"{title}\": I was to {obj}.",
	"I reported to {npc}, who sent me straight back out to {obj}.",
}

-- 1.2: with Innkeeper Rumors
T.acceptRumor = {
	"It was {who} who had put me onto it.",
	"I had heard of it from {who}.",
	"{who} had mentioned it over a drink, and here I was.",
}
T.completeGot = {
	"For my trouble I was given {got}.",
	"The reward was {got}.",
	"I walked away with {got}.",
}
T.completeGotNoNpc = {
	"For my trouble I was given {got}.",
	"I walked away with {got}.",
}
T.rumorHeard = {
	"{who} told me what the folk around {zone} needed: {count}.",
	"Over a drink, {who} shared the talk of {zone}. {Count}, by the sound of it.",
	"I asked {who} about work, and heard of {count} around {zone}.",
}
T.rumorNone = {
	"I asked {who} about work in {zone}, but there was no news for me.",
	"{who} had nothing new for me. {zone} was quiet, for now.",
}

T.abandon = {
	"I gave up on \"{title}\". Some roads are not mine to walk.",
	"I let \"{title}\" go. There was no shame in it.",
	"\"{title}\" would have to wait for someone else.",
}

T.level = {
	"I grew stronger. I was level {level} now.",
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

-- {akiller}/{Akiller}: "a Thistle Bear" or a name ("Uruson"); {atplace}: "at Gnarlpine Hold" or "in Darkshore"
T.deathBy = {
	"{Akiller} struck me down {atplace}.",
	"I fell {atplace}. {Akiller} was too strong for me.",
	"Darkness took me {atplace}. The last thing I saw was {akiller}.",
	"I lost a fight to {akiller} {atplace}. I will not forget it.",
}
T.death = {
	"I died {atplace}.",
	"My strength ran out {atplace}, and I fell.",
	"I fell {atplace}. Everything went dark.",
}
T.deathFall = {
	"I fell from a great height {atplace}. A foolish death.",
	"The ground {atplace} was further down than I thought.",
}
T.deathWater = {
	"The water took me {atplace}. I ran out of air.",
	"I swam too far {atplace}, and the water pulled me down.",
}
T.deathFire = {
	"Fire took me {atplace}.",
	"I burned {atplace}. I should have kept my distance.",
}
T.alive = {
	"My spirit found its way back, and I lived again.",
	"I came back from death, weak and cold but alive.",
	"I woke in my own body again and took a long, shaking breath.",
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
		"I brought down {aname}, a mighty foe.",
		"{Aname} was strong, but I was stronger that day.",
		"I defeated {aname}. My arms were still shaking afterwards.",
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
	"From now on I could fly to {node}.",
}
-- {mount}: "the hippogryph", "the gryphon", "the wind rider" (where the flight starts; "the flight"
-- when that is not known)
T.flight = {
	"I flew from {from} to {to}.",
	"{Mount} carried me from {from} to {to}.",
	"I watched the land pass below me on the way from {from} to {to}.",
	"From {from} I took to the air on {mount}, and landed in {to}.",
}

-- {standing} as the game names it; {feeling} (1.8) how it felt
T.rep = {
	"{faction} {feeling}.",
	"My name meant more to {faction} now: {standing}.",
	"{faction} trusted me more these days. {Standing}, they said.",
}
T.repFeeling = {
	Hated = "would see me dead",
	Hostile = "wanted nothing to do with me",
	Unfriendly = "looked at me with cold eyes",
	Neutral = "no longer thought of me as a stranger",
	Friendly = "began to count me as a friend",
	Honored = "spoke my name with honour now",
	Revered = "held me in real esteem now",
	Exalted = "treated me as one of their own",
}
T.home = {
	"I made {place} my home. A bed waits for me there.",
	"I told the innkeeper of {place} that I would be back. It is my home now.",
	"{place} is my home for now. It felt good to say it.",
}
T.skill = {
	"My {skill} reached {value}. Practice was paying off.",
	"I got better at {skill}: {value} now.",
	"Hours of {skill} paid off at last. {value}.",
}
T.skillNew = {
	"I began to learn {skill}.",
	"I took up a new trade: {skill}.",
}
T.money = {
	"I carried {gold} gold for the first time.",
	"My purse grew heavy: {gold} gold.",
	"{gold} gold. I had never been this rich.",
}
T.moneyFirst = "My first gold coin! I held it in my hand for a long time."

-- learning (1.8: ranks and "(Passive)" left out, a trade's lessons and a hunter's pet lessons
-- said on their own)
T.learn = {
	"My trainer taught me {spells}.",
	"I learned something new: {spells}.",
	"Hours of practice gave me {spells}.",
	"At the trainer's I learned {spells}.",
}
-- {spells} with "a stronger" before each new rank of something I knew ("a stronger Raptor Strike")
T.learnTrade = {
	"I took up {trade}, and my first lessons were {recipes}.",
	"I started on {trade}, beginning with {recipes}.",
}
T.learnRecipes = {
	"I learned to make {recipes}.",
	"I learned new recipes: {recipes}.",
}
T.learnPet = {
	"I learned new tricks to teach {pet}: {spells}.",
	"{Pet} and I practised until {spells} came naturally.",
	"I spent the time training {pet}: {spells}.",
}
-- no companion yet
T.learnPetNone = {
	"I learned tricks to teach a companion one day: {spells}.",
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
	"{pet} fell {atplace}. I was too slow to save it.",
	"{atplaceCap}, {pet} went down fighting for me.",
	"{pet} was struck down {atplace}. The silence after was the worst part.",
}

-- small numbers in words: "five tasks"
T.numbers = { "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve" }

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

-- 1.8: which flight beast: Kalimdor's zones (the rest are the Eastern Kingdoms)
T.kalimdor = {
	["Teldrassil"] = true, ["Darnassus"] = true, ["Darkshore"] = true, ["Ashenvale"] = true,
	["Stonetalon Mountains"] = true, ["Desolace"] = true, ["Feralas"] = true, ["Thousand Needles"] = true,
	["Tanaris"] = true, ["Un'Goro Crater"] = true, ["Silithus"] = true, ["Azshara"] = true, ["Felwood"] = true,
	["Winterspring"] = true, ["Moonglade"] = true, ["The Barrens"] = true, ["Durotar"] = true,
	["Mulgore"] = true, ["Orgrimmar"] = true, ["Thunder Bluff"] = true, ["Dustwallow Marsh"] = true,
}

-- 1.8: the last word of a creature's name that makes it one of many ("a Thistle Bear"), not a
-- name of its own ("Uruson", "Mother Fang", "Ursal the Mauler")
T.kinds = {}
do
	local list = "bear wolf boar spider hunter shaman warrior mystic trapper defender raptor crocolisk "
		.. "murloc kobold gnoll bandit thug ghoul skeleton zombie owl cat panther tiger lion stalker prowler "
		.. "strider kodo scorpid basilisk harpy centaur quilboar satyr treant elemental golem ooze wisp "
		.. "furbolg ursa moonkin ape gorilla crab turtle shark naga siren myrmidon guard guardian soldier footman "
		.. "grunt mage priest warlock rogue thief assassin scout sentry watcher lookout brute ogre troll orc "
		.. "gnome trogg worg hyena vulture buzzard bat wasp silithid drake whelp dragonkin imp felhound "
		.. "infernal voidwalker succubus fiend slime lasher flayer ravager reaver crawler lurker nightsaber "
		.. "frostsaber stag deer rat snake serpent hydra yeti wendigo gryphon hippogryph wyvern avenger seer "
		.. "oracle geomancer mauler pillager raider bruiser brawler enforcer overseer taskmaster miner digger "
		.. "worker peon laborer crusader zealot acolyte initiate cultist necromancer apprentice adept invoker "
		.. "conjurer sorcerer channeler berserker champion knight captain sergeant marine sailor pirate "
		.. "buccaneer smuggler poacher tracker ranger archer marksman sniper rifleman sapper engineer "
		.. "mechanic shredder harvester construct sentinel protector keeper warden wanderer beast creeper "
		.. "flyer grub larva beetle scarab tunneler borer burrower scorpion tarantula widow recluse hound "
		.. "mastiff jackal coyote fox cougar leopard jaguar puma lynx saber horror abomination gargoyle "
		.. "banshee spirit spectre specter phantom wraith shade ghost apparition tempest cyclone rager fury "
		.. "giant colossus behemoth devourer swarmer worm mite moth hawk eagle condor gull bloodfeather "
		.. "timberling grell sprite dryad nymph thresher makrura snapjaw tallstrider plainstrider wildkin "
		.. "chimaera thunderhawk dragonhawk mosshide bonepicker skullsplitter axe-thrower headhunter "
		.. "witchdoctor medicine-man shadowcaster pathstrider runner kitten cub pup calf matriarch patriarch "
		.. "alpha lord lieutenant commander soldier rager tusker razormane bristleback"
	local w
	for w in string.gfind(list, "%S+") do T.kinds[w] = true end
end
