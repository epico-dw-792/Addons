-- Inner Voice: what your character thinks.
-- Simple English, fantasy flavour, lore of World of Warcraft 1.12.
-- Placeholders: {name} your name, {city} your home city, {zone}, {level}, {pet} your pet's name.
-- A category's pool is: the lines for your race + the general lines.

InnerVoice_Lines = { general = {}, races = {}, classes = {} }
local L = InnerVoice_Lines
local G = L.general

-- ============================================================
-- GENERAL (every race)
-- ============================================================

G.firstLogin = {
	"So this is where my story begins.",
	"Everything is new. My heart is beating fast.",
	"I have a long road ahead. Let's take the first step.",
}

G.wakeRested = {
	"I slept well. My body feels new.",
	"A warm bed, a quiet night. I needed that.",
	"I woke up rested. The road can have me again.",
	"No dreams last night. Just deep, good sleep.",
	"Hot soup and a soft bed. That is all a traveler needs.",
	"I slept until the noise of the common room woke me.",
	"My muscles still ache, but my head is clear.",
	"Good sleep. Today feels like a good day for work.",
	"The fire in the hearth was still warm when I woke.",
	"I slept like a stone. I could sleep another day.",
	"Someone sang downstairs last night. It put me right to sleep.",
	"I feel strong this morning. Let's see what the day brings.",
	"A roof over my head and a lock on the door. I slept without fear.",
	"The bed creaked all night, but I did not care.",
	"I woke to the smell of fresh bread. A good start.",
	"Rested and ready. My pack feels lighter today.",
	"My dreams were kind for once.",
	"I listened to the rain on the roof for a while. Then I got up.",
	"Clean sheets. I almost forgot how they feel.",
	"I slept so well, I forgot where I was for a moment.",
}

G.nap = {
	"A short rest, but it helped.",
	"I only closed my eyes for a little while.",
	"Not much sleep, but enough to keep going.",
	"A quick nap by the fire. Back to work.",
	"Just a short break. My feet thank me.",
	"I rested my eyes, nothing more. Time to move.",
	"A little rest is better than none.",
}

G.wakeRough = {
	"I slept on hard ground. My back hates me today.",
	"Bad dreams all night. I woke up tired.",
	"The cold kept me awake. I should have found an inn.",
	"Every sound in the dark woke me. I barely slept.",
	"I dreamed of the things I fought yesterday. They would not stop coming.",
	"Rain dripped on my face all night.",
	"Something moved near my camp in the night. I held my weapon until dawn.",
	"My blanket was wet and my fire went out. A miserable night.",
	"I woke with a stone under my ribs and a bug in my ear.",
	"I had a nightmare. I can't remember it, but my hands are still shaking.",
	"Out here, you sleep with one eye open.",
	"I did not rest well. Next time, a bed.",
	"The wolves howled until morning. I counted every one.",
	"My neck is stiff from sleeping against a tree.",
	"Strange lights in the sky kept me up. Or maybe I dreamed them.",
	"The ground was cold, and so was I.",
	"I woke before the sun, cold and hungry.",
	"No sleep worth the name. Just waiting for light.",
	"An owl screamed right above my head. I jumped out of my blanket.",
	"I dreamed I was falling. I woke with my heart racing.",
}

G.wakeGhost = {
	"I am still a spirit. I need to find my body.",
	"Cold and grey. I am still dead. Let's fix that.",
	"The world looks pale from here. Time to walk back to my body.",
	"Even my thoughts feel grey. I need to return to my body.",
	"Death is quiet. Too quiet. I should go back.",
	"My spirit waited all this time. Now it is time to go home to my body.",
}

G.wakeDungeon = {
	"I slept in the dark, deep under the ground. Not a good place for dreams.",
	"I woke to the sound of dripping water and distant voices. Still in here.",
	"Sleeping inside these walls was a mistake. My dreams were full of shadows.",
	"The air in here is stale. I need to finish this and get out.",
	"I rested with my back to the wall and my weapon in my lap.",
	"No sun in here. I can't tell if it is day or night.",
}

G.level = {
	"I'm getting stronger. I can feel it.",
	"Every fight teaches me something.",
	"A little wiser, a little tougher.",
	"I feel quicker today. My hands know what to do.",
	"The road is making me stronger.",
	"I remember when this was hard. Now it feels easy.",
	"Step by step, I'm becoming who I want to be.",
	"My old teachers would be proud. Maybe.",
	"I feel new strength in my arms.",
	"I should not get too proud. There is always someone stronger.",
}

G.trainer = {
	"I feel ready to learn more. I should visit my trainer in {city}.",
	"My trainer in {city} will have new lessons for me.",
	"I have grown. Time to see my trainer again.",
	"New skills are waiting for me in {city}.",
	"I should find my trainer before I go much further.",
	"There is more to learn. My trainer in {city} will know.",
}

G.trainerCity = {
	"I'm in {city}. I should not leave without seeing my trainer.",
	"My trainer is near. New lessons are waiting.",
	"While I'm here, I should visit my trainer.",
	"I almost forgot. My trainer has something to teach me.",
	"The city is busy, but I must make time for my trainer.",
}

G.mount40 = {
	"I am strong enough to ride now. And maybe rich enough. I should find a riding trainer.",
	"My feet are tired of walking. Time to think about a mount.",
}
G.mount60 = {
	"I could ride a swift mount now, if I had the gold for it.",
	"A faster mount for a true hero. If only it were not so expensive.",
}

G.lowHealth = {
	"This is bad. I need to get out of this.",
	"Not like this. Not here.",
	"I can't take much more.",
	"Focus. Breathe. Fight.",
	"My blood is on the ground. Finish it, quickly.",
	"Too many wounds. Think!",
	"If I fall here, no one will know.",
	"Stay standing. Just stay standing.",
	"Bandages. A potion. Something!",
	"I should have rested before this fight.",
}

G.death = {
	"So this is how it ends... for now.",
	"Darkness. Then cold.",
	"I was careless. I paid for it.",
	"Everything goes quiet...",
	"Not again...",
	"The pain is gone. That is not a good sign.",
	"I made a mistake. I will learn from it.",
}

G.alive = {
	"I'm back. Everything hurts, but I'm back.",
	"Breathe. I'm alive.",
	"That was not my last fight. Not yet.",
	"I can feel my heart again. Good.",
	"Back from the grey. Let's be more careful.",
	"Death did not want me today.",
	"I'm alive. Now, where did I leave my pride?",
	"Warm again. I never want to feel that cold again.",
}

G.armorYellow = {
	"My gear is getting worn. I should find a smith soon.",
	"Small cracks in my armor. They will become big ones.",
	"My equipment has seen better days.",
	"I need a repair soon, or my gear will fail me.",
	"Every hit leaves a mark. My armor needs care.",
}
G.armorRed = {
	"My armor is falling apart! I need a smith right now.",
	"My gear is broken. I'm almost fighting in my underclothes.",
	"This is useless. I must find someone to repair this.",
	"Broken straps, broken plates. I can't fight like this.",
}

G.skull = {
	"That one is far stronger than me. I should stay away.",
	"Every bone in my body says: run.",
	"I'm not ready for that one. Not yet.",
	"Look at the size of it. No. Not today.",
	"That is a fight for a hero. Not for me, not yet.",
	"Even looking at it makes my hands sweat.",
	"I would last two breaths against that.",
	"Some fights are not worth it. This is one.",
}

G.landing = {
	"My legs are stiff from the long flight.",
	"Solid ground again. Good.",
	"The view from up there never gets old.",
	"I was almost asleep in the saddle.",
	"My ears are still full of wind.",
	"That was a long ride. I need to stretch.",
	"Back on my own feet. Let's go.",
	"I could see half the world from up there.",
	"My stomach is still somewhere in the clouds.",
	"Good flight. I should thank the beast.",
}

G.dawn = {
	"The sun is rising. A new day.",
	"Morning light. The world wakes up.",
	"Dawn. The night's dangers go back to their holes.",
	"The sky turns gold. Time to move.",
	"Birds are singing. The night is over.",
	"First light. I can see the road again.",
}
G.dusk = {
	"The sun is going down. The night brings other dangers.",
	"Evening. Soon I won't see far.",
	"The sky turns red. I should think about where to sleep.",
	"Night is coming. Keep your eyes open.",
	"Shadows grow long. The road feels different now.",
	"The first stars. Time to be careful.",
}

-- the companion (a hunter's pet) and the arrows
G.petNew = {
	"{pet}. A name for a new friend. We will learn each other's ways.",
	"It still watches me as if it might run. Give it time.",
	"{pet} follows me now. Whatever it was before, it is mine to look after.",
	"A wild thing that chose to stay. I will not make it regret that.",
}
G.petHurt = {
	"Hold on, {pet}!",
	"{pet} is bleeding. Finish this, quickly.",
	"Not {pet}. Not today.",
	"Stay with me, {pet}.",
}
G.petDead = {
	"{pet}... no.",
	"I was too slow. {pet} paid for it.",
	"Get up, {pet}. Please, get up.",
	"{pet} fell for me. I will not forget it.",
}
G.petRevived = {
	"There you are. Never do that to me again.",
	"Welcome back, {pet}. Shake it off.",
	"{pet} breathes again. So do I.",
}
G.petHungry = {
	"{pet} keeps eyeing my pack. I owe it a meal.",
	"A hungry beast is an unhappy one. Time to feed {pet}.",
	"{pet} has gone sullen. When did I last feed it?",
	"Even loyalty needs a full belly.",
}
G.ammoLow = {
	"My ammunition is running low. Every shot counts now.",
	"Not many shots left. I should restock in the next town.",
	"I can count my shots on a few hands. Not good.",
}
G.ammoOut = {
	"Out of ammunition. A hunter's worst nightmare.",
	"Empty. Not a single shot left.",
}

-- ============================================================
-- RACES (keys are the race tokens of UnitRace: Scourge = Undead)
-- ============================================================

L.races.Human = {
	city = "Stormwind",
	wakeRested = {
		"A proper bed. Just like home in Elwynn.",
		"I slept well. May the Light keep this day as kind.",
		"Good ale, good sleep. Stormwind would be proud of this inn.",
		"I dreamed of the fields of Elwynn. Peaceful and green.",
		"I woke and said a small prayer to the Light. It is a good habit.",
		"The cathedral bells were in my dream. I felt safe.",
		"Rested and ready. For Stormwind, for the Alliance.",
		"My father always said: sleep well, work hard. Today, I did the first part.",
		"I dreamed of a market day in the Trade District. Busy and loud and happy.",
		"Warm bed, warm meal. The little things keep a soldier going.",
	},
	wakeRough = {
		"Cold ground and bad dreams. I miss Stormwind's warm beds.",
		"I dreamed of the Plague. Whole towns, gone. I woke up cold.",
		"Lordaeron fell only a few years ago. Last night it burned again in my dreams.",
		"The Light felt far away last night.",
		"Bandits, wolves, and worse. I slept with my sword in my hand.",
		"I dreamed the Defias were burning the farms again.",
		"No roof, no fire. Not even the Light could keep me warm.",
		"I dreamed of the Dark Portal and the orcs pouring through. Old stories, old fears.",
	},
	level = {
		"The Light gives me strength. I must use it well.",
		"Stronger every day. Stormwind needs people like me.",
		"Another step on the road. My family would be proud.",
	},
	lowHealth = { "Light, give me strength!", "Not here. Stormwind is waiting for me.", "Light, guide my hand. One more blow." },
	death = { "Light... forgive me...", "Mother... I'm sorry..." },
	alive = { "The Light brought me back. I won't waste this." },
	dawn = { "Another morning under the Light.", "The sun rises over the kingdoms of men." },
	dusk = { "Evening. In Stormwind they are lighting the street lamps now.", "Night falls. The Light shines brightest in the dark." },
	skull = { "That is no common beast. Even a knight of Stormwind would think twice." },
	landing = { "Gryphons. I still don't trust them, but they are fast." },
	armorYellow = { "My armor needs a smith. The Dwarven District would fix this in an hour." },
	mount40 = { "A horse of my own. Every child in Elwynn dreams of that. The Eastvale Logging Camp sells good ones." },
}

L.races.Dwarf = {
	city = "Ironforge",
	wakeRested = {
		"Slept like a rock in a mountain. Best kind of sleep.",
		"A good bed and a full belly. A dwarf asks for nothing more. Well, maybe more ale.",
		"I dreamed of the Great Forge in Ironforge. Warm and loud. Lovely.",
		"Woke up with a dry throat. Nothing a mug of Thunderbrew can't fix.",
		"My beard is a mess, but my head is clear. Good sleep.",
		"I snored, I'm sure. Nobody dared complain.",
		"Rested. My hammer arm is ready for work.",
		"The stone walls of this inn reminded me of home.",
		"I dreamed of the Explorers' League finding treasure in old ruins. With me in front, of course.",
		"Good sleep, good stretch, good breakfast. Now, where's the trouble?",
	},
	wakeRough = {
		"Sleeping under the open sky. Unnatural. A dwarf needs stone above his head.",
		"Cold, wet, and no ale. A terrible night.",
		"I dreamed of the Dark Irons. Their fire and their hate.",
		"Too much sky. Too much wind. I miss the mountain.",
		"My beard froze to my blanket. Never again.",
		"I dreamed of the old War of the Three Hammers. I woke up angry.",
		"Not a single tunnel in sight. How do the elves sleep out here?",
	},
	level = {
		"Stronger! Like good steel, I get better with every hit.",
		"King Magni would raise a mug to that.",
		"Another notch on my axe handle.",
	},
	lowHealth = { "By my beard, this is bad!", "Not today! I still have a drink waiting in Ironforge!", "Stone and steel! Hold!" },
	death = { "Tell them... I fought well...", "My ancestors... I'm coming..." },
	alive = { "Back on my feet! Stone doesn't break so easy." },
	dawn = { "The sun's up. Outside the mountain, that matters, I suppose." },
	dusk = { "Evening. Back home they'll be lighting the fire in the Stonefire Tavern." },
	skull = { "Even a dwarf knows when to keep his axe on his back. That one is too much." },
	landing = { "Gryphons. The Wildhammers know their beasts. Good flight." },
	armorYellow = { "My armor needs a smith. A dwarf with dented gear is a sad sight." },
	mount40 = { "A ram of my own! Time to visit Amberstill Ranch in Dun Morogh." },
}

L.races.Gnome = {
	city = "Ironforge",
	wakeRested = {
		"Sleep: complete. Energy: restored. Excellent!",
		"I dreamed of a new invention. I need to write it down before I forget!",
		"Good rest. My brain is ticking like a well-oiled clock.",
		"I slept in a bed made for a much bigger person. Very comfortable, if a bit like a field.",
		"Rested and ready! The world needs more gnomish brilliance today.",
		"I woke up with three new ideas and one old headache. A good trade.",
		"Soft bed, quiet room, no explosions. Perfect conditions.",
		"My gears are all turning again. Off we go!",
		"I dreamed of Tinker Town, all its lights and little noises. Home, for now.",
	},
	wakeRough = {
		"I dreamed of Gnomeregan again. The green poison, the troggs... I woke up shaking.",
		"Sleeping on rocks is bad for gnome bones. Note to self: invent a pocket bed.",
		"Everything is bigger out here, including the bugs.",
		"I dreamed of Thermaplugg laughing in the dark. Traitor.",
		"Cold, damp, and something tried to eat my boot. Terrible.",
		"I calculated the chance of being eaten while asleep. I did not like the number.",
		"I dreamed the radiation was still in my clothes. I checked twice when I woke.",
	},
	level = {
		"Upgrade complete! This version of me is much better.",
		"Smarter, faster, stronger. Mostly smarter.",
		"Gnomeregan will be ours again. Every bit of strength helps.",
	},
	lowHealth = { "This is not going according to plan!", "Abort! Abort!", "I really should have built a better shield." },
	death = { "Oh... that's... not good...", "Note to self... avoid that..." },
	alive = { "Back online! Minor damage. Mostly to my pride." },
	dawn = { "Daylight! Excellent for reading blueprints." },
	dusk = { "It's getting dark. Time for a lamp. Or a very bright invention." },
	skull = { "That creature is roughly forty times my size. Retreat is the scientific choice." },
	landing = { "Wonderful flight! I wonder how fast I could go with a few rockets." },
	armorYellow = { "My gear needs repairs. If only I had my workshop from Gnomeregan." },
	mount40 = { "A mechanostrider! Finally, proper engineering under my feet. Steelgrill's Depot, here I come." },
}

L.races.NightElf = {
	city = "Darnassus",
	wakeRested = {
		"I rested well. Elune's light found me even under a roof.",
		"A calm night. I dreamed of moonwells and quiet water.",
		"I woke at peace. Elune be praised.",
		"The forest was quiet in my dreams. That is a good sign.",
		"I slept lightly, but I feel rested.",
		"I dreamed of Darnassus under the moon. Home.",
		"Rested. The night was gentle, and so was the moon.",
		"I woke to soft green light. For a moment I thought I was in the Emerald Dream.",
		"I dreamed of owls in the branches of Teldrassil, calling softly to the moon.",
		"A good rest. The old songs of the Sentinels were in my head when I woke.",
	},
	wakeRough = {
		"I dreamed of green mist and twisted trees. The Nightmare reaches even sleepers.",
		"The moon hid behind clouds all night. I felt alone.",
		"I dreamed of Nordrassil burning. I can still smell the smoke.",
		"My people carry ten thousand years of memories. Last night they all came back at once.",
		"I dreamed of the Burning Legion. Their fire, their laughter. I woke with my weapon in hand.",
		"A restless night. Even Elune could not calm my thoughts.",
		"The trees here are sick. I could feel their pain in my sleep.",
		"I dreamed of Azshara's palace sinking into the sea. The screams came with it.",
	},
	level = {
		"Elune guides my steps. I grow stronger in her light.",
		"The Sentinels would be proud of me.",
		"Stronger, and still learning. Our people's long war is not over.",
	},
	lowHealth = { "Elune, guard me!", "I will not fall here! For Teldrassil!", "Moon Goddess, give me strength!" },
	death = { "Elune... take me...", "The moonlight... fades..." },
	alive = { "Elune sent me back. There is more for me to do." },
	dawn = { "The sun rises. My people were made for the night, but I will walk on.", "Morning. The moon rests now." },
	dusk = { "The moon rises. Elune watches over us.", "Night falls. This is my time." },
	skull = { "That creature is ancient and strong. Even Tyrande would be careful." },
	landing = { "The hippogryph flew well. I should bring it something sweet next time." },
	armorYellow = { "My gear is worn. A Sentinel always takes care of her weapons, and so must I." },
	mount40 = { "A nightsaber of my own. The great cats of Darnassus are waiting for me." },
	petNew = { "Elune, watch over {pet} as you watch over me." },
	petRevived = { "Elune be thanked. {pet} is back on its feet." },
	petHungry = { "{pet} has the look of a cat that has not eaten under the moon. My fault." },
}

L.races.Orc = {
	city = "Orgrimmar",
	wakeRested = {
		"Good sleep. A warrior must rest to fight well.",
		"I slept like a wolf in its den. Ready for the hunt.",
		"Strong walls, warm fire. Thrall built a good home for us.",
		"I woke rested. Today I earn my honor.",
		"A full belly and a good night. Lok'tar!",
		"I dreamed of Durotar's red rocks. Home.",
		"Rested. My arm is eager for the fight.",
		"No dreams of the camps tonight. A good night.",
		"I dreamed of a great hunt with my ancestors. The spirits ran beside me.",
	},
	wakeRough = {
		"I dreamed of the internment camps. The bars, the guards. I am free now. I am free.",
		"Bad dreams. Green fire and demon voices. That curse is broken, but the memory is not.",
		"Cold ground. A real orc doesn't complain. But it was cold.",
		"I slept with my weapon under my hand. A good habit.",
		"The wind howled all night. Like my ancestors calling.",
		"I dreamed of Grom Hellscream breaking the curse. His roar woke me.",
		"I dreamed of Draenor, the old world. Red sky, burning. I never saw it, but I know it.",
	},
	level = {
		"Stronger! For the Horde!",
		"My ancestors are watching. I will make them proud.",
		"Every battle makes my blood burn hotter.",
	},
	lowHealth = { "Lok'tar ogar! Victory or death!", "I will not die like a dog!", "For the Horde! Stand!" },
	death = { "My ancestors... I come...", "I die... with honor..." },
	alive = { "Back! My blood still burns." },
	dawn = { "The sun rises. A good day to fight." },
	dusk = { "Night falls. In Orgrimmar, the drums are starting." },
	skull = { "That one would crush me. Honor is not the same as stupidity." },
	landing = { "The wind rider flew well. But I prefer my own two feet on the ground." },
	armorYellow = { "My armor is cracked. A warrior with broken armor is a dead warrior." },
	mount40 = { "A wolf of my own. Time to visit the wolf kennels of Orgrimmar." },
}

L.races.Troll = {
	city = "Orgrimmar",
	wakeRested = {
		"Dat was a good sleep, mon.",
		"Slept like a baby raptor. Ready for anything.",
		"De loa let me rest well tonight.",
		"Good bed, good rest. Now let's go find some trouble.",
		"I dreamed of de Echo Isles. One day we take dem back.",
		"Woke up feelin' strong. De spirits be happy today.",
		"A warm hut and a full belly. Life be good, mon.",
		"No bad mojo last night. Good.",
		"I dreamed of de sea and de sand of de islands. Peaceful, mon.",
	},
	wakeRough = {
		"Bad mojo in de air last night. I didn't sleep good.",
		"I dreamed of Zalazane and his voodoo on de Echo Isles. One day, mon. One day.",
		"Hard ground and cold wind. Not like de islands.",
		"De spirits were restless. Me too.",
		"Somethin' was watchin' me all night. I could feel it.",
		"I dreamed of Sen'jin, our old leader. He was sayin' somethin'... I can't remember what.",
		"Too cold for a troll out here, mon.",
	},
	level = {
		"Stronger every day, mon. De Darkspear do not fall.",
		"De loa smile on me today.",
		"Feel dat? Dat be power, mon.",
	},
	lowHealth = { "Not today, mon. Not today!", "De loa be watchin'! I fight on!", "Dis be bad, real bad!" },
	death = { "De spirits... be callin' me...", "De loa... take me..." },
	alive = { "Back from de other side, mon! Dey don't want me there yet." },
	dawn = { "Sun comin' up. Time to hunt." },
	dusk = { "Night time. De spirits get stronger now." },
	skull = { "Dat one too big for me, mon. I come back later. Maybe." },
	landing = { "Flyin' is good, but my legs be happy now." },
	armorYellow = { "My gear be fallin' apart. Need a smith, mon." },
	mount40 = { "Time to get me a raptor! Sen'jin Village has de best ones." },
}

L.races.Tauren = {
	city = "Thunder Bluff",
	wakeRested = {
		"I slept well. The Earth Mother holds me close.",
		"A peaceful night. I dreamed of the plains of Mulgore.",
		"Rested. Walk with the Earth Mother, I tell myself.",
		"I woke to quiet. Even the wind was resting.",
		"Good sleep. My body is strong, my spirit is calm.",
		"I dreamed of the great kodo herds. A good sign.",
		"Mu'sha watched over me while I slept. I feel blessed.",
		"Rested and ready. The plains are wide, and the day is long.",
		"I dreamed of the drums of Thunder Bluff and the smell of cooking fires.",
	},
	wakeRough = {
		"The ground was hard, but the Earth Mother was close. I will not complain.",
		"I dreamed of the centaur raids. Fire and arrows in the night.",
		"Bad dreams. The land here is wounded. I could feel it.",
		"Cold wind all night. I missed the fires of Thunder Bluff.",
		"I dreamed of the Grimtotem. Their hate troubles me.",
		"The spirits were quiet last night. Too quiet.",
		"My horns caught in the branches every time I turned. A long night.",
	},
	level = {
		"The Earth Mother gives me strength.",
		"Cairne would be proud of me.",
		"I grow, like the grass after rain.",
	},
	lowHealth = { "Earth Mother, give me strength!", "I will not fall! Not while I have breath!", "For Thunder Bluff!" },
	death = { "Earth Mother... take me home...", "I return... to the earth..." },
	alive = { "The Earth Mother is not ready to take me back. I walk on." },
	dawn = { "An'she rises. The Earth Mother opens her eye." },
	dusk = { "Mu'sha rises. The night is peaceful." },
	skull = { "That beast is too strong for me. A wise hunter knows when to wait." },
	landing = { "The wind rider flew well. Still, I prefer the earth under my hooves." },
	armorYellow = { "My gear is worn. I must find someone to mend it." },
	mount40 = { "Most mounts are too small for a tauren. But a kodo will carry me. Bloodhoof Village has them." },
}

-- Forsaken do not sleep
L.races.Scourge = {
	city = "Undercity",
	-- the dead do not sleep: for these, only the lines below are used
	only = { wakeRested = true, wakeRough = true, nap = true, wakeDungeon = true, alive = true, firstLogin = true,
		meal = true, drink = true },   -- 1.4: no taste left: their own meal lines only
	wakeRested = {
		"I don't sleep anymore. But I sat in the dark, and my mind was still.",
		"The dead don't need rest. Still, it was good to stop for a while.",
		"A quiet room, no living things staring at me. Pleasant.",
		"I lay down out of habit. Old memories of sleep. Strange.",
		"My body does not tire, but my mind does. It is better now.",
		"Silence. No voice in my head. The Lich King's grip is gone. I am free.",
		"I spent the night thinking. About who I was. About who I am.",
		"Still, quiet, waiting. The Dark Lady's work continues.",
		"The innkeeper did not ask questions. I like that in an inn.",
	},
	wakeRough = {
		"I heard his voice again in the silence. No. I am free. I am free.",
		"Memories of my old life came back. A family, a home. Gone.",
		"I stood in the cold all night. I don't feel cold. But I remember it.",
		"The living stare at me even in the dark. Let them.",
		"Can the dead dream? Something like it. It was about the plague.",
		"A crow sat on my shoulder all night. I think it was waiting for something.",
		"Something sniffed at me in the dark. It decided I was not fresh enough.",
	},
	nap = {
		"A short pause. I don't need more than that.",
		"I stopped for a moment. The dead are patient.",
	},
	level = {
		"Stronger. The Dark Lady will have use for me.",
		"Death made me stronger. Strange, isn't it?",
		"For Sylvanas. For the Forsaken.",
	},
	lowHealth = { "I have died before. I won't make it that easy this time.", "Not yet. Not until the Scourge pays.", "Pain... I remember pain. I don't like it." },
	death = { "Again? How boring.", "Darkness... an old friend..." },
	alive = {
		"Back again. Death is a door I know well.",
		"Death, again. It hardly matters to one like me.",
		"My body walks again. It is used to that by now.",
		"The grey place let me go. It always does, in the end.",
	},
	wakeDungeon = {
		"Darkness and stone. It feels almost like the crypts of home.",
		"I waited in the dark. The dark does not bother me anymore.",
		"Deep under the ground. A good place for one of the dead.",
	},
	dawn = { "The sun. I never liked it after... the change." },
	dusk = { "Night. The living are afraid now. Good." },
	skull = { "Even the dead can be destroyed. That one could do it." },
	landing = { "Flying. One of the few joys left to me." },
	armorYellow = { "My armor is falling apart. Like the rest of me." },
	mount40 = { "A skeletal horse. Fitting. The stables of Brill should have one." },
}
L.races.Undead = L.races.Scourge

-- ============================================================
-- CLASSES: what you think when it is time for your trainer
-- ============================================================

L.classes.WARRIOR = {
	"My weapon feels light. Time for my trainer in {city} to show me new moves.",
	"A warrior never stops training. {city} is calling.",
	"New techniques are waiting. I should visit my trainer.",
	"My arms are strong, but my mind needs more. Trainer, here I come.",
	"I've learned all I can from fighting alone. My trainer will know more.",
}
L.classes.PALADIN = {
	"The Light has more to teach me. I should visit my trainer in {city}.",
	"I feel the Light growing in me. My trainer will help me shape it.",
	"New prayers and new strength. I should see the paladins in {city}.",
	"A servant of the Light must keep learning. Off to {city}.",
}
L.classes.HUNTER = {
	"My aim is better. My trainer in {city} will have new tricks for me.",
	"The wild teaches a lot, but my trainer teaches more.",
	"New ways to track and to trap. I should see my trainer.",
	"Every hunter needs a teacher. Mine is waiting in {city}.",
}
L.classes.ROGUE = {
	"New tricks are waiting in the shadows of {city}.",
	"My trainer will want to see me. Quietly, of course.",
	"Time to learn a few new dirty tricks.",
	"A rogue who stops learning ends up dead. Off to {city}.",
	"My blades are sharp, but my skills could be sharper.",
}
L.classes.PRIEST = {
	"I feel new prayers waiting for me. I should visit my trainer in {city}.",
	"My faith grows stronger. My trainer can teach me how to use it.",
	"New prayers, new healing. Time to go to {city}.",
	"The priests in {city} will have new lessons for me.",
}
L.classes.SHAMAN = {
	"The elements speak louder now. My trainer in {city} will help me listen.",
	"Earth, fire, water and air. There is more to learn from each.",
	"I should see my trainer. The spirits have new gifts for me.",
	"My totems feel stronger. Time to learn more.",
}
L.classes.MAGE = {
	"New spells are waiting. I should visit my trainer in {city}.",
	"My mind is ready for more. The magi in {city} will teach me.",
	"Arcane, fire and frost. There is always more to study.",
	"I've practiced enough. Time for new lessons.",
	"My spellbook has empty pages. Not for long.",
}
L.classes.WARLOCK = {
	"Dark powers are calling. My trainer in {city} has new secrets for me.",
	"My demons grow restless. I should learn more to control them.",
	"New curses, new power. Time to visit {city}.",
	"The fel whispers. I should see my trainer before it whispers louder.",
}
L.classes.DRUID = {
	"Nature has more to teach me. I should visit my trainer in {city}.",
	"The wild calls. My trainer will help me answer.",
	"New forms, new spells. Time to see the druids.",
	"Cenarius' gifts grow with me. My trainer will show me more.",
	"The balance must be kept. And for that, I must keep learning.",
}

-- class mounts: paladins and warlocks learn to call their own
L.classMount40 = {
	PALADIN = {
		"The Light can give me a steed of my own now. My trainer will know how to call it.",
		"A paladin's warhorse. I am ready for that honor. I should see my trainer.",
	},
	WARLOCK = {
		"A steed from the burning hells. My trainer can teach me to summon a felsteed now.",
		"Why buy a horse when I can bind a demon to carry me? Time to see my trainer.",
	},
}
L.classMount60 = {
	PALADIN = {
		"They say a true paladin can earn a charger. A long, holy quest. I am ready.",
	},
	WARLOCK = {
		"A dreadsteed, a steed of pure nightmare. The ritual is dangerous. Good.",
	},
}

-- extra class lines without a city (used at any level)
local function addClass(tok, lines)
	local t = L.classes[tok]
	local i
	for i = 1, table.getn(lines) do table.insert(t, lines[i]) end
end
addClass("WARRIOR", { "I keep making the same mistakes in a fight. A trainer would see that." })
addClass("PALADIN", { "There is more to the Light than I know. I need a teacher.", "My hammer is strong, but my faith must grow too. Time for training." })
addClass("HUNTER", { "My pet and I have grown. We both need new tricks.", "I can hit a rabbit at a hundred paces. I want to hit it at two hundred." })
addClass("ROGUE", { "A new poison, a new trick. My trainer always has something.", "The shadows know more than I do. I should ask the ones who teach." })
addClass("PRIEST", { "My prayers feel small. I know there are greater ones.", "I can heal more than this. I need someone to show me how." })
addClass("SHAMAN", { "The spirits are whispering something new. I need help to understand.", "The elements are ready to give more. Am I ready to take it?" })
addClass("MAGE", { "There is a spell I keep thinking about. I need a teacher to show me.", "Too much power, not enough knowledge. Time to study." })
addClass("WARLOCK", { "My curses are weak. I need darker knowledge.", "The demons laugh at my power. Not for long." })
addClass("DRUID", { "The wild is teaching me, but slowly. A trainer would be faster.", "New shapes are waiting inside me. I need a teacher to find them." })

-- milestone levels
G.level10 = {
	"I finally know what kind of fighter I want to be.",
	"I'm starting to understand my own path. I should think about where I want to grow.",
	"No longer a beginner. The real road starts now.",
}
G.level60 = {
	"I have come so far. Who would have believed it on that first day?",
	"I am as strong as a mortal can be. Now the real legends begin.",
	"I remember my first fight. I was so afraid. Now, the world is afraid of me.",
}

-- first steps for each race
L.races.Human.firstLogin = {
	"Northshire Abbey. The brothers here say I have a long road ahead.",
	"Elwynn Forest is green and quiet. But I hear there are kobolds in the mines.",
}
L.races.Dwarf.firstLogin = {
	"Coldridge Valley. Snow, troggs and a long road. A fine place to start.",
	"Dun Morogh. Cold as a miser's heart. I love it.",
}
L.races.Gnome.firstLogin = {
	"Coldridge Valley. Not Gnomeregan, but it will do for now.",
	"New start, new adventure. Gnomeregan, I will come back for you.",
}
L.races.NightElf.firstLogin = {
	"Shadowglen. Under the great tree, my road begins.",
	"Teldrassil is young and the world is old. Elune, guide me.",
}
L.races.Orc.firstLogin = {
	"The Valley of Trials. Here, every orc proves himself.",
	"Durotar. Hard land for a hard people. Let's begin.",
}
L.races.Troll.firstLogin = {
	"De Valley of Trials. Time to show dem what a Darkspear can do.",
	"New land, new life. De Darkspear will rise again, mon.",
}
L.races.Tauren.firstLogin = {
	"Camp Narache. The elders are watching. I will not let them down.",
	"Mulgore. The grass is tall, and the sky is wide. Walk with the Earth Mother.",
}
L.races.Scourge.firstLogin = {
	"I woke in a grave in Deathknell. My second life begins.",
	"I remember dying. I remember the voice in my head. Now there is only silence. And freedom.",
}

-- the city name used for your trainer reminder, and the zones that count as "home"
L.races.Human.zones = { "Stormwind City", "Stormwind" }
L.races.Dwarf.zones = { "Ironforge" }
L.races.Gnome.zones = { "Ironforge" }
L.races.NightElf.zones = { "Darnassus" }
L.races.Orc.zones = { "Orgrimmar" }
L.races.Troll.zones = { "Orgrimmar" }
L.races.Tauren.zones = { "Thunder Bluff" }
L.races.Scourge.zones = { "Undercity" }

-- more waking thoughts for every race
local function more(tok, cat, lines)
	local t = L.races[tok][cat]
	local i
	for i = 1, table.getn(lines) do table.insert(t, lines[i]) end
end

more("Human", "wakeRested", {
	"I dreamed of Goldshire on a summer evening. The Lion's Pride Inn was full of songs.",
	"Somewhere the Stormwind guards are changing shifts, and I am still in a warm bed. Nice.",
	"Northshire's bells were ringing in my dream. I woke up smiling.",
	"A good night. No orcs, no Scourge, no bandits. Just sleep.",
	"I feel like a new person. The Light was kind to me tonight.",
})
more("Human", "wakeRough", {
	"I dreamed of Westfall's empty farms. The wind was full of dust and sadness.",
	"Every crack of a branch sounded like a gnoll. I did not sleep much.",
	"I dreamed of King Varian. Still missing. Who really leads us now?",
	"Cold and hungry. I would give anything for a bowl of Westfall stew.",
	"Murlocs. I dreamed of murlocs. I still hear that gurgling sound.",
})
more("Dwarf", "wakeRested", {
	"Woke up to the smell of roasting boar. A dwarf's best alarm.",
	"They say our ancestors were made of stone. Last night, I slept like one.",
	"Good sleep. Now, a pint for breakfast? No? Fine. Later, then.",
	"I dreamed of the deep mines of Ironforge, glittering with gold.",
	"A warm hearth and thick walls. Almost as good as home.",
})
more("Dwarf", "wakeRough", {
	"I dreamed of the Dark Iron fires in Blackrock Mountain. Hot, angry, loud.",
	"Troggs scratching in the dark. Or maybe it was just the wind.",
	"My armor clanked every time I turned. Sleeping in mail is no fun.",
	"The night was cold, and so was my stew.",
	"I dreamed the gates of Ironforge were closed to me. A terrible dream.",
})
more("Gnome", "wakeRested", {
	"Rested! Brain at one hundred and twelve percent!",
	"I slept on a pile of soft pillows. The innkeeper laughed. I call it genius.",
	"I dreamed of a giant clockwork chicken. Note to self: build one.",
	"Woke up refreshed. Even my hair feels well-oiled.",
	"A full night of sleep. The world looks much less dangerous now. Probably.",
})
more("Gnome", "wakeRough", {
	"A leaf fell on my face. I thought it was a trogg. I screamed. Quietly.",
	"Too cold, too wet, and far too many legs on that spider.",
	"I dreamed of High Tinker Mekkatorque calling the retreat. The day we lost our home.",
	"My boots were full of ants this morning. Tiny, angry engineers.",
	"Every noise sounded like an explosion. Old habits from home.",
})
more("NightElf", "wakeRested", {
	"I woke as the stars were fading. The perfect hour for my people.",
	"In my dream, Teldrassil hummed softly beneath me.",
	"Elune's silver light touched my face through the window. A blessing.",
	"A deep, calm rest. The world felt young again.",
	"I dreamed of running beside a white stag through Ashenvale.",
})
more("NightElf", "wakeRough", {
	"I dreamed of orcs cutting down Ashenvale. I heard the trees cry.",
	"I dreamed of satyrs laughing in Felwood. That laugh stays with you.",
	"The earth was hard and the night was loud. I miss the quiet of the great tree.",
	"A horn in the dark. A satyr, or a dream? I could not tell.",
	"The moonlight came and went all night, as if Elune could not decide whether to stay.",
})
more("Orc", "wakeRested", {
	"I slept like the Warchief after a victory. Deep and proud.",
	"Strong grog, a warm bed. A good night for a warrior.",
	"I dreamed of the drums of Orgrimmar. My heart still beats with them.",
	"Rested and hungry. Bring me meat.",
	"My ancestors were quiet tonight. They let me rest.",
})
more("Orc", "wakeRough", {
	"The ground is my bed, the sky is my roof. Orcs have slept in worse places.",
	"I dreamed the humans were chasing us into the camps again. Never again.",
	"Centaur drums in the distance. I kept my axe close.",
	"The demon blood is gone from my people. But in the dark, I still feel its hunger.",
	"Cold rain all night and no fire. A bad night, but I am still standing.",
})
more("Troll", "wakeRested", {
	"Slept like a bat in a cave. Feelin' good, mon.",
	"A full belly and a soft hammock. Life be sweet, mon.",
	"I dreamed of de old empires, when trolls ruled dis land. Great times, mon.",
	"No voodoo, no nightmares. Just sleep. Good.",
	"Woke up wit' a smile. Somethin' good gonna happen today.",
})
more("Troll", "wakeRough", {
	"Mosquitoes as big as my fist. Not even a troll can sleep wit' dat.",
	"I dreamed of de murlocs and de sea witch dat drove us from our island.",
	"De spirits were whisperin' all night. Bad signs, mon.",
	"Somethin' big walked past my camp. I pretended to be a rock.",
	"Cold, cold, cold. Trolls be made for de jungle, mon.",
})
more("Tauren", "wakeRested", {
	"The drums in my dreams were slow and calm. A good night.",
	"I slept like a kodo in warm grass.",
	"I woke with An'she's light on my face. The Earth Mother's morning greeting.",
	"My mind is clear and my heart is strong. Thank you, Earth Mother.",
	"A big bed for a big body. The innkeeper knew what I needed.",
})
more("Tauren", "wakeRough", {
	"Quilboar were squealing somewhere in the dark. Ugly dreams followed.",
	"I dreamed of the Venture Company tearing open the earth. The land cried.",
	"The earth was cold and silent. I listened for the Earth Mother, but heard nothing.",
	"A long night. The wind carried strange voices.",
	"I slept with one ear open. An old hunter's habit.",
})
more("Scourge", "wakeRested", {
	"I sat in my room and listened to the living snore. Fascinating, in a way.",
	"The bed was soft. I don't need it, but I remember why the living love it.",
	"Peace and silence. Even the dead need that sometimes.",
	"I spent the night reading by candlelight. The dead have time for books.",
})
more("Scourge", "wakeRough", {
	"Wolves came close in the night. They did not want my flesh. Insulting, really.",
	"I watched the stars all night. Cold and far away, like my old life.",
	"I heard whispers in the dark. Were they mine?",
	"I thought of the Scarlet Crusade and their fires. They burn our kind. They will pay.",
})

-- ============================================================
-- 1.4: A MEAL (sitting down to eat; "drink" when only drinking)
-- ============================================================

G.meal = {
	"Warm food after a long road. Small mercies.",
	"I should eat slower. Nobody is going to steal it out here. Probably.",
	"Bread, a bit of meat, a quiet moment. Enough to keep going.",
	"Funny how good plain food tastes after a fight.",
	"I eat with one eye on the trees. Old habit.",
	"Crumbs on my boots and a full belly. The world can wait a moment.",
	"Whoever cooked this deserves a medal. Or at least a thank you.",
	"A meal on the road always tastes of smoke and dust. I don't mind.",
	"Eat while you can. The road never asks if you're hungry.",
	"My hands are still shaking a little. The food helps.",
	"Sitting down feels better than it has any right to.",
	"One more bite, then back to it.",
}
G.drink = {
	"Cool water. I didn't know how thirsty I was.",
	"A long drink, a deep breath. Better.",
	"The water tastes of the flask. Still the best thing I've had all day.",
	"Slowly. Let it settle the head.",
	"A few quiet sips, and the world stops spinning.",
	"My mind clears with every swallow.",
}

L.races.Human.meal = {
	"Not quite Goldshire's stew, but it'll do.",
	"Mother always said to sit down when you eat. I'm sitting, Mother.",
}
L.races.Human.drink = { "Better than the ale in Goldshire, and that's not saying much." }
L.races.Dwarf.meal = {
	"Needs an ale to wash it down. Everything does.",
	"A dwarf on an empty belly is a sad sight. Not today.",
}
L.races.Dwarf.drink = { "Water? I suppose it'll have to do. Don't tell anyone in Ironforge." }
L.races.Gnome.meal = {
	"Food is fuel. Very tasty fuel, in this case.",
	"I'd build a machine to cook this faster, if I had the parts.",
}
L.races.Gnome.drink = { "Hydration: essential for clear thinking. And for not falling over." }
L.races.NightElf.meal = {
	"The forest gives, and I give thanks to Elune for it.",
	"Moonberries would be nice. This will do.",
}
L.races.NightElf.drink = { "Clear as moonwell water. Almost." }
L.races.Orc.meal = {
	"Meat. Good. Strength for the next fight.",
	"In the camps we ate worse. I never forget it.",
}
L.races.Orc.drink = { "Water, not grog. Pity." }
L.races.Troll.meal = {
	"Dis be good eatin', mon.",
	"A full belly makes a happy troll, mon.",
}
L.races.Troll.drink = { "Cool drink, cool head, mon." }
L.races.Tauren.meal = {
	"The Earth Mother provides. I eat slowly, and give thanks.",
	"A tauren's meal is never rushed.",
}
L.races.Tauren.drink = { "Fresh water, like the springs of Mulgore. The Earth Mother is kind." }
L.races.Scourge.meal = {
	"I chew out of habit. The taste left me long ago.",
	"Food. A ritual of the living I still keep.",
	"The body still asks to be fed. I humor it.",
	"Bread turns to ash in my mouth. I eat it anyway.",
}
L.races.Scourge.drink = {
	"Do I even need this? The body seems to think so.",
	"Water. It probably runs straight out through the cracks.",
	"I drink, and feel nothing. Still, it steadies the hands.",
}

-- 1.5: the body (handed over by Lifeblood)
G.bodyPoison = {
	"Poison. I can feel it crawling under my skin.",
	"My veins burn. Something got in with that bite.",
	"The world tastes of metal. Poison, surely.",
	"Keep moving. The venom is slower than I am.",
	"A bitter heat spreading up my arm. Not good.",
}
G.bodyDisease = {
	"A fever coming on. I can feel it in my joints.",
	"Something foul has taken root in me.",
	"My skin crawls. That wound was not clean.",
	"Cold sweat, aching bones. Sickness.",
}
G.bodyCurse = {
	"A shadow settles on me. Someone has cursed me.",
	"I feel watched from the inside. A curse.",
	"Words of hate cling to me like wet cloth.",
	"Dark magic in my blood. I can feel its weight.",
}
G.bodyMagic = {
	"Something unseen holds me. Magic.",
	"My limbs feel heavy, as if wrapped in frost.",
	"A spell on me. Break it, or outlast it.",
}
G.bodyDrowning = {
	"My chest burns. Air, I need air!",
	"Up. Up! I have to reach the surface.",
	"The light is so far above me...",
	"Don't breathe. Not yet. Not yet.",
}
G.bodyAir = {
	"Air! Sweet, sweet air.",
	"I'm breathing. I'm breathing.",
	"That was too close. Never again so deep.",
	"My lungs ache, but they are full.",
}
G.bodyFear = {
	"Run! My legs move before I can think!",
	"Terror in my bones. This is not my fear!",
	"I can't stop. Something drives me away!",
	"Control yourself! It's only a spell!",
}
G.bodyDazed = {
	"Stars... I see stars.",
	"My head is ringing. Focus!",
	"The ground sways. Stay on your feet.",
	"Dazed. Shake it off.",
}
G.bodyExhausted = {
	"My arms are like lead. Too far from the shore.",
	"I can't swim much longer. Turn back!",
	"The deep water is pulling at me.",
}
