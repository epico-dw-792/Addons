if not VoiceOver or not VoiceOver.DataModules then return end
AI_VoiceOverData_VanillaExtra.GossipLookupByNPCName = {
	["Anduin Wrynn"] = {
		["Welcome to Stormwind, $c."] = "d2cf4c1bba1bec0bcf4bf3a752093089"
	},
	["Nimboya"] = {
		["The trolls of Stranglethorn don't take too kindly to us Darkspear.  I'm not afraid of no Bloodscalp or Skullsplitter, but still... Grom'gol's high walls make me feel safe."] = "8840e1a47fcc91cdebb2854e3fe73dc4",
		["Eh?  You have business with Nimboya?"] = "0a7eb8b87be96bb74cc6324eeed852d5"
	},
	["Hanashi"] = {
		["Heya mon.  You come right place learn how ta wield a new weapon."] = "cc3e350a79b20307088a569e80902909",
		["What you want to learn, mon?"] = "dabd5436eb15ed35034b271ee3a2fde7",
		["Archibald da master of da crossbow. He da weapon master of da Undercity, located in da War Quarter."] = "15357ffda978111a09c38aef0f33f96f",
		["Sayoc, da ugly orc here, teach you daggers. You want teaching in other places, you talk to Ileda in da Farstrider Square of Silvermoon or Archibald in the War Quarter of Undercity, hokay?"] = "bae866eade8cdeffb1c272bad4daf29d",
		["You want to punch things, yah? Talk to Sayoc right here. He teach you."] = "2146ca283b53d8a95bda6d3a66685c9e",
		["Our gunnery instructor, he Ansekhwa, da tauren weapon master on da lower central rise of Thunder Bluff."] = "e757397a798d37b09864e5b701499afe",
		["Maces, they taught by Ansekhwa, found on da lower central rise of Thunder Bluff."] = "4161fa63f69fb37ce4b075cd4fb19ceb",
		["Da Forsaken weapon master Archibald know his way 'round da polearm. He train others in da War Quarter of da Undercity. Ileda, da blood elf weapon master in Farstrider Square in Silvermoon, show you da right techniques too, mon."] = "3464015d839e0bc466fffad2d3e5ce49",
		["Ileda of da blood elves, in Farstrider Square of Silvermoon, train her students in both one and two-handed swords. Archibald, da Undercity's weapon master, also train you, mon. He in da War Quarter."] = "adb28555d90beac1714be25bd7ee4f80"
	},
	["Shenthul"] = {
		["The Shattered Hand's influence dominates these lands. We are the veil which covers Kalimdor: The protectorates, the police, the judges, the jury, and ultimately, the executioners. We see all, we know all.$B$BYou have grown much in the time which you have spent in service of the Hand, $n. The time has come to send you into the field.$B$BAre you prepared to undertake your next mission? "] = "e5b80def6be2f085b63829ee15ec4de0",
		["I don't train your kind $c."] = "6de484f4be256ef1578f9421e15df66b",
		["Through rigorous retraining I have had to break many students of all they had previously learned so that I might teach them anew.  The service I offer becomes increasingly difficult to perform each time it is done.  It is for that reason that it becomes increasingly expensive with each retraining.  Do you desire that I break you of the talents you have learned?"] = "5016339405f25a1000a29e26a0caf19c",
		["Dual Specialization allows you to keep two active Class Specialization, Talent, and Glyph sets and easily switch between them. You also will have separate glyph panes and action bars for each set. Switching between the two sets cannot be done while in combat and will consume your available resources."] = "f97b19f10507105e707356b4e7697433"
	},
	["Zando'zan"] = {
		["Zando'zan of the Shattered Hand. How can Zando'zan help you? He can't! He won't! "] = "278905793296e13c5c606639f4c4456e"
	},
	["Xor'juul"] = {
		["What kin I do for ya, mon?"] = "da08a8de6ae36ba7023d844f7af43f4c",
		["Hey mon, you be needin' to head on over to da $c trainer."] = "3a75f8b0a2ec11bc929978a4d421dc5a",
		["Through rigorous retraining I have had to break many students of all they had previously learned so that I might teach them anew.  The service I offer becomes increasingly difficult to perform each time it is done.  It is for that reason that it becomes increasingly expensive with each retraining.  Do you desire that I break you of the talents you have learned?"] = "5016339405f25a1000a29e26a0caf19c",
		["Dual Specialization allows you to keep two active Class Specialization, Talent, and Glyph sets and easily switch between them. You also will have separate glyph panes and action bars for each set. Switching between the two sets cannot be done while in combat and will consume your available resources."] = "f97b19f10507105e707356b4e7697433"
	},
	["Zel'mak"] = {
		["No matter how much one learns, there is always more to know."] = "8bc0778bec0e114d33292f64dbdda0ad",
		["I can not train you, $c."] = "487097fe0768f7f9448cf92224d94ace",
		["Through rigorous retraining I have had to break many students of all they had previously learned so that I might teach them anew.  The service I offer becomes increasingly difficult to perform each time it is done.  It is for that reason that it becomes increasingly expensive with each retraining.  Do you desire that I break you of the talents you have learned?"] = "5016339405f25a1000a29e26a0caf19c",
		["Dual Specialization allows you to keep two active Class Specialization, Talent, and Glyph sets and easily switch between them. You also will have separate glyph panes and action bars for each set. Switching between the two sets cannot be done while in combat and will consume your available resources."] = "f97b19f10507105e707356b4e7697433"
	},
	["Mangletooth"] = {
		["You! $R! Come here. <snort>$B$BTime is short, and my end <snort> is near. Mangletooth shall win; you will see. <snort>$B$BMy capture can still aid <snort> my people. The Razormane tribe is more powerful than the Bristlebacks!$B$BThe Horde looks to find out who leads the raids on their people. You <snort> shall aid Mangletooth in return for the information only I know. Mangletooth can help you! <snort> But you must help Mangletooth."] = "9e8e282112471db9001dda24206cdc0d",
		["My hatred is strong <snort>, but the time is right to tell you a tale, $r.$B$BLong ago a battle took place between gods. Agamaggan, our great boar god, fell to the earth after being defeated in the War of the Ancients, his blood raining down and his bones torn asunder. <snort>$B$BGreat thorns reached up out of the earth where his blood touched the ground, and his skull adorns one of the caverns to the south."] = "d52ac9f23097ac518acf35410500f4d6",
		["You have <snort> aided Mangletooth more than I would have dreamed, $r.$B$BThank you.$B$BAs long as I remain a captive here, you may bring me blood shards from the Bristleback quilboar and I will bless you with Agamaggan's power."] = "8aeb3b2baac2340138599df1745d85f1"
	},
	["Baron Longshore"] = {
		["What're ye starin' at, $r? Come ta torment the condemned?"] = "de895887d8cdf92af2d7086fea1345d8",
		["<The Baron lifts his manacles.>$B$BCome on then, $c. Do ye trust me?"] = "067ba8a6a8742944123d598ff20dfceb",
		["Well? Don't ye have heads ta roll an' treasure ta dig up?"] = "24f2fe39759b737593c9e99546d2e44e"
	},
	["Kil'hala"] = {
		["Hey mon, what can I be doin' for you?"] = "b9c260f10777917d0aaa23c86b095d93"
	},
	["Ken'jai"] = {
		["You be watchin' yerself, $c. Respect our ways, or a curse be on you and yours."] = "155d8f030ac2a727274571a38fa68153",
		["I do what me can to train you in the priestly ways, if that what you be here for."] = "a30ce7890edb2bb1c5cc75a4b04b8ba3",
		["Through rigorous retraining I have had to break many students of all they had previously learned so that I might teach them anew.  The service I offer becomes increasingly difficult to perform each time it is done.  It is for that reason that it becomes increasingly expensive with each retraining.  Do you desire that I break you of the talents you have learned?"] = "5016339405f25a1000a29e26a0caf19c",
		["Dual Specialization allows you to keep two active Class Specialization, Talent, and Glyph sets and easily switch between them. You also will have separate glyph panes and action bars for each set. Switching between the two sets cannot be done while in combat and will consume your available resources."] = "f97b19f10507105e707356b4e7697433"
	},
	["Draz'Zilb"] = {
		["I will never call Brackenwall Village my home. To do so is to give up hope of reclaiming our rightful lands."] = "31b9465f8ef973671194fb5ad74fb631"
	},
	["Kaelystia Hatebringer"] = {
		["Greetings.  I'm an undead mage trainer, and you're a mage."] = "51b7dfe4aa3991c1df95c84a3b980302",
		["Well met, $c.  My advice to you is this: As you travel the world, be wary of magic for it will burn the untrained."] = "a8b0589bf61ed397ad9362a85f17120a",
		["Through rigorous retraining I have had to break many students of all they had previously learned so that I might teach them anew.  The service I offer becomes increasingly difficult to perform each time it is done.  It is for that reason that it becomes increasingly expensive with each retraining.  Do you desire that I break you of the talents you have learned?"] = "dda200a0ac2a2f4eab22cc03900c8242",
		["Dual Specialization allows you to keep two active Class Specialization, Talent, and Glyph sets and easily switch between them. You also will have separate glyph panes and action bars for each set. Switching between the two sets cannot be done while in combat and will consume your available resources."] = "36cbc6594c3e0a5f0a6e06ff5017eabf"
	},
	["Aelthalyste"] = {
		["Elune be with you, $c."] = "8d6afc23a32724bc744ee7fa02532d71",
		["Yes, $c?"] = "8c4fd0e48d99904740a6644b7952a33b",
		["What can this insignificant servant do for you, $n? Training perhaps?"] = "a1e202fecb1760935ba4eb18b030e074",
		["Through rigorous retraining I have had to break many students of all they had previously learned so that I might teach them anew.  The service I offer becomes increasingly difficult to perform each time it is done.  It is for that reason that it becomes increasingly expensive with each retraining.  Do you desire that I break you of the talents you have learned?"] = "dda200a0ac2a2f4eab22cc03900c8242",
		["Dual Specialization allows you to keep two active Class Specialization, Talent, and Glyph sets and easily switch between them. You also will have separate glyph panes and action bars for each set. Switching between the two sets cannot be done while in combat and will consume your available resources."] = "36cbc6594c3e0a5f0a6e06ff5017eabf"
	},
	["Lady Jaina Proudmoore"] = {
		["I welcome you to Theramore, $n.$B$BI apologize for being abrupt and not having a lot of time to exchange pleasantries, but my city must come first. Too many things threaten our way of life and the sanctity of the Alliance. I must stay ever vigilant against forces outside of our control if I'm to ensure my people remain safe and happy.$B$BPerhaps we'll have more time to speak later."] = "4ebe677965520f1116fef12eaa0de9da",
		["Hendel is in our custody now, $n, thanks to you.$B$BAlthough the questioning goes slowly, I assure you, he will tell us everything he knows.$B$BFor now, please be patient. I will contact you immediately if we have need of your assistance.$B$BUntil then, please, enjoy Theramore and I invite you to stay for as long as you like within our city's walls as a friend of the Alliance."] = "2e2a29f951e3ea0d868ef5d21910af16",
		["Why... that is very sweet of you.  I gather that you are volunteering time for Children's Week, yes $c?  Well, you are to be commended.  It is imperative that we remember those less fortunate - especially the children.$B$BI'd be happy to sign an autograph.  Here you go."] = "1d34c10229e444e94cb1bac475b1f267"
	},
	["Undercity Guardian"] = {
		["Central ring.  You go!"] = "62811462fc802ceec34d2ccba215ad4d",
		["We have one eye and see better than you!  Bank in center of Undercity!"] = "d81ea99810b20a8f8da9ba8c7d04a15d",
		["Bat man on upper level of Trade Quarter."] = "cc2a2ccc0cbc09b39084a02e62e751f0",
		["We join guild?  No?  Ok, you find Guild Master on east platform in Trade Quarter."] = "ac3687dceac261a9dce89597cd8fa5a1",
		["No rest for wicked, but us guess you ok.  You find Innkeeper Norman on upper ring of Trade Quarter."] = "86b0affd40e7adfffae2e83c6715e87c",
		["Us need check to see if our Brain... Brain... Brain Hacker sold at auction.  You find mailbox next to inn on upper ring of Trade Quarter."] = "daeb6d9b7c07da9dc290cc9d5482d207",
		["Us want lots of pets.  Anya Maulray help you take care of them.  You find her at inn, upper ring of Trade Quarter."] = "f41c79a0cf3510c08e1a6f14fb318c76",
		["Little forsaken know all weapons.  Him Archibald.  You find on inner ring of War Quarter."] = "aa23bb6b81638a97c01f42f9be14c07b",
		["Us see balloon north of ruins up above.  It take you to far off places."] = "10386874be9ce5b4bba9850dc2b76d31",
		["Us know where they are!  Skull building in Magic Quarter on outer ring of city."] = "31a5359670380c7fe90659721d74dec0",
		["Uh huh.  Unholies in War Quarter standing around main building on outer ring of city."] = "ef2a4e36ce6cb542a27aecb3cfbd136e",
		["They teach me to sneak good.  You find them in Rogues' Quarter on outer ring of Undercity."] = "a3f529666595ebe700b4e53dd7f59408",
		["Us want felhound for pet.  We feed it and treat it good and teach it play fetch.  You find Warlocks in Magic Quarter on outer ring of city."] = "6f38dc104e29cbdfd2d4e2d8c829e20b",
		["Warrior trainers fight good.  You find them in War Quarter on outer ring of Undercity."] = "6f04582aec2f8c55cc54a7acfb2c4d4b",
		["Doctor Herbert Halsey in The Apothecarium where us was born.  Him could sew you back together better like us."] = "ecf4212d7a97ce7225dc757ab4b70c66",
		["Inner ring of War Quarter where James Van Brunt work.  Him make us good chain."] = "edb8cae8e68c02b6be76da23b8bf551a",
		["Eunice Burch sell leftover parts.  You find her in Trade Quarter."] = "345f06c0a70a2c22c3e42f05f4f102ca",
		["Lady teach you make magic items.  She at inner ring of The Apothecarium."] = "5090eab2e90c25c474bb6838bd1ed70e",
		["Heh, bombs, us like bombs.  Graham Van Talen show you how to make.  He in outer ring of Rogues' Quarter."] = "adee4bdaa352b32c20e52713baeccab9",
		["Lady stitch us up and bandage when we get hit.  You find her in inner ring of Rogues' Quarter."] = "8527bfb7514f0a0cc5cc2cc4c80d8fcf",
		["Armand Cromwell always on dock in Magic Quarter.  Fish in green goo taste extra good.  You try."] = "bbf63ee8fa9b4c74e8ca9a54b810f8de",
		["You need go to The Apothecarium on inner ring.  That where Martha Alliestar teach you how to pick flowers."] = "04e90fc984cb959d7650982c394f29b9",
		["Arthur Moore in Rogues' Quarter inner ring is one who teach leatherworking."] = "06cbae01ea7cd4bc39d4bbd9b25b2fea",
		["Brom Killian teach you how dig up shiny for me.  Him on inner ring of War Quarter."] = "4d39b51791756c5e15a068fe220c3d6f",
		["Us have skinning hook.  We get it from Killian Hagey who teach us how to skin kills.  You have nice skin.  You find him on inner ring of Rogues' Quarter."] = "85b1507fe3c3716c1144148dd0dab440",
		["Hmmm, that good idea.  Maybe we head there to get some stitches replaced?  Him sew good.  You find Josef Gregorian on inner circle of Magic Quarter."] = "a8b7199d91fc3a53a5e273dda21d5f39",
		["What are you looking for?"] = "d13f16a6e22900156ee8eb5d499692c7",
		["We have auction house in central ring."] = "281107e8aec1749cb54fa58f1da948c9",
		["Bank in Trade Quarter central tower.  You not miss it."] = "889305cae8a7b7791d7a1391913df253",
		["Barber? That is Naznik! He on top floor of Trade Quarter, near bank."] = "c646b134589098d3b199aa88e8213bcb",
		["Michael Garrett on upper ring in Trade Quarter."] = "24310f9515d716b780ba861ed9f3a6d4",
		["You go to Royal Quarter. They all there, in circle around room."] = "90e7a5f5be7bf611530b5c8461f404f4",
		["Yep, you looking for Christopher Drakul in Trade Quarter.  He on eastern platform."] = "40fc12eca1d8218bdd6ea91b53dbac38",
		["Innkeeper Norman on upper ring of Trade Quarter is one to talk to."] = "78ec6084c80f6528bed80e6b9f950aba",
		["Him Walter Soref. Work in Rogue District. He make keys."] = "febadf66896c6dab99ebe84e1b158e44",
		["Mailbox in middle of city, Trade Quarter, upper ring... next to inn."] = "f2621121b7edb0881376e14d512d9a50",
		["Anya Maulray at inn on upper ring of Trade Quarter."] = "a5deb7a98fe638360fdd57a5b5a35b85",
		["Archibald who you look for.  He outside weapon merchant shop on inner ring of War Quarter."] = "cbc17792e951b976fa585f07191dcb7b",
		["Little goblin on top of building north of Ruins of Lordaeron.  Leave Undercity and you go there."] = "72041b6993258903ca87eab07e4dc325",
		["Which trainer do you seek?"] = "7a1acf78ad43f3a1046c889d86c3e051",
		["Which profession?"] = "4cf4e734308717b2233b41c5fd636dec",
		["They's in Magic Quarter.  Look for them in scary skull building."] = "ae0bc5eb5bf00ef0da3faa4c93d2604d",
		["Us no like paladins. Elf lady come to city, stay in Royal Quarter. Her paladin. You talk, learn paladin things."] = "6b722b9ad0b61859764bf7dd923d95f2",
		["Priest trainer?  You go to outer ring of War Quarter and look for them there."] = "e59534bde78c06a551b09eb36da50b94",
		["Rogues in building on outer ring of Rogues' Quarter."] = "0dbbfebac85b8329fb01ad7ed8c9d8c1",
		["Warlock trainers in Magic Quarter in building on outer ring with Mages."] = "6e9c4c2eec54081eb9ee217560b09678",
		["In building of War Quarter on outer ring of city."] = "f0ead8a9d0a76ede9b14aa49df267510",
		["You look in The Apothecarium.  That where Doctor Herbert Halsey and Doctor Marsh practice."] = "59c0e31f7ae07c013f39401fba4e2306",
		["James Van Brunt in War Quarter on inner ring."] = "d75e81e49647e9623a9c15344d35d05c",
		["That Eunice Burch in Trade Quarter."] = "2af9e53f214a57ac4edd864ec72df2e6",
		["You go to inner ring of The Apothecarium.  Lavinia Crowe is there."] = "a6f322c033d4dad9ea7cf9b1ff57f4d7",
		["Franklin Lloyd in Rogues' Quarter on outer ring of Undercity."] = "2e1374998592973ff3e9df1d54bd4c0f",
		["Us know her good.  She Mary Edras at inner ring of Rogues' Quarter."] = "6070bcbe60c53387a679fe637f9e17a0",
		["You not miss Armand Cromwell in Magic Quarter.  He stand on dock."] = "ec4e72272ab5c404cf75399ea219bd8b",
		["You look for Martha Alliestar.  She on inner ring of The Apothecarium."] = "2c698cb94b15a3da0b383e19ec93a018",
		["You go find Margaux Parchley. She pretty lady in The Apothecarium."] = "81cb2b8d224ac790182933f8ce1ba32a",
		["Him's at inner ring of Rogues' Quarter."] = "c5086b5c3eabd4b0d7ad03f5325cdbcd",
		["Go to inner ring of War Quarter.  Brom Killian there."] = "003a95411491d6ad9d7092b01aa73eb5",
		["Killian Hagey teach skinning in Rogues' Quarter on inner ring."] = "08b49b553e4fc59a0fbae37571a90a8f",
		["You look for Josef Gregorian.  He in Magic Quarter on inner ring side of green canal."] = "0ac5e9ab742330a2cc42eb54bda92b92"
	},
	["Johnny"] = {
		["The transporter glimmers with a crystalline light."] = "26eacad532735604742658b6971fa551"
	},
	["Slave Worker"] = {
		["Are you... here to save me?"] = "bbd85c3d597c9b1ad2da38dbfa0890cd",
		["Get out of here, before the slavers see you!"] = "4eba7fc4563ea52b09f2c6b9c1188370",
		["Who are you?"] = "19582b4ec0cab8eb972a0b3132abfd9e",
		["Are you; here to save me?"] = "4e2c87b4e62a7de17711291bdba950da"
	},
	["Un'Thuwa"] = {
		["Greetings, $c.  Are you here to learn of the hidden arts?"] = "6b1a193f6fbb18a8cee6d3dd3a706b63",
		["Greetin's, $c.  I be pityin' your kind, for de secrets of true magic are beyond ya..."] = "83d84177feb918172000c70ed16bb56c",
		["Through rigorous retraining I have had to break many students of all they had previously learned so that I might teach them anew.  The service I offer becomes increasingly difficult to perform each time it is done.  It is for that reason that it becomes increasingly expensive with each retraining.  Do you desire that I break you of the talents you have learned?"] = "5016339405f25a1000a29e26a0caf19c",
		["Dual Specialization allows you to keep two active Class Specialization, Talent, and Glyph sets and easily switch between them. You also will have separate glyph panes and action bars for each set. Switching between the two sets cannot be done while in combat and will consume your available resources."] = "f97b19f10507105e707356b4e7697433"
	},
	["Thuul"] = {
		["I do not believe you possess the mental acuity to grasp the nature of portal magic."] = "baf464737a46b2a2c6d3438c27648e04",
		["As a mage, you are one of a select group that can conjure a portal to transport you back to this very place.  I can teach you if you are ready."] = "317be279bffa2ab333006bdd6b42daa4"
	},
	["Zayus"] = {
		["You be watchin' yerself, $c. Respect our ways, or a curse be on you and yours."] = "155d8f030ac2a727274571a38fa68153",
		["I do what me can to train you in the priestly ways, if that what you be here for."] = "a30ce7890edb2bb1c5cc75a4b04b8ba3",
		["Through rigorous retraining I have had to break many students of all they had previously learned so that I might teach them anew.  The service I offer becomes increasingly difficult to perform each time it is done.  It is for that reason that it becomes increasingly expensive with each retraining.  Do you desire that I break you of the talents you have learned?"] = "5016339405f25a1000a29e26a0caf19c",
		["Dual Specialization allows you to keep two active Class Specialization, Talent, and Glyph sets and easily switch between them. You also will have separate glyph panes and action bars for each set. Switching between the two sets cannot be done while in combat and will consume your available resources."] = "f97b19f10507105e707356b4e7697433"
	},
	["X'yera"] = {
		["You be watchin' yerself, $c. Respect our ways, or a curse be on you and yours."] = "155d8f030ac2a727274571a38fa68153",
		["I do what me can to train you in the priestly ways, if that what you be here for."] = "a30ce7890edb2bb1c5cc75a4b04b8ba3",
		["Through rigorous retraining I have had to break many students of all they had previously learned so that I might teach them anew.  The service I offer becomes increasingly difficult to perform each time it is done.  It is for that reason that it becomes increasingly expensive with each retraining.  Do you desire that I break you of the talents you have learned?"] = "5016339405f25a1000a29e26a0caf19c",
		["Dual Specialization allows you to keep two active Class Specialization, Talent, and Glyph sets and easily switch between them. You also will have separate glyph panes and action bars for each set. Switching between the two sets cannot be done while in combat and will consume your available resources."] = "f97b19f10507105e707356b4e7697433"
	},
	["Ur'kyo"] = {
		["You be watchin' yerself, $c. Respect our ways, or a curse be on you and yours."] = "155d8f030ac2a727274571a38fa68153",
		["I do what me can to train you in the priestly ways, if that what you be here for."] = "a30ce7890edb2bb1c5cc75a4b04b8ba3",
		["Through rigorous retraining I have had to break many students of all they had previously learned so that I might teach them anew.  The service I offer becomes increasingly difficult to perform each time it is done.  It is for that reason that it becomes increasingly expensive with each retraining.  Do you desire that I break you of the talents you have learned?"] = "5016339405f25a1000a29e26a0caf19c",
		["Dual Specialization allows you to keep two active Class Specialization, Talent, and Glyph sets and easily switch between them. You also will have separate glyph panes and action bars for each set. Switching between the two sets cannot be done while in combat and will consume your available resources."] = "f97b19f10507105e707356b4e7697433"
	},
	["Azuregos"] = {
		["You seek to harm me, $r?"] = "216fcf72a11e008f7ce7f01e072a997e"
	},
	["Spirit Healer"] = {
		["It is not yet your time. I shall aid your journey back to the realm of the living... for a price."] = "88dc10108257b1a533fe037facfe1537"
	},
	["The Threshwackonator 4100"] = {
		["The machine adjusts to face you.$B$BOn the back of the machine is an empty, oddly misshapen slot with an engraving that reads: 'Propirtee o' Cap'n Gelkak Gyromast'"] = "eed4a42a994691ea2ede64ac50f2ae57",
		["Gelkak's key slides into the vacant slot."] = "264272d399e0a6bc8d34ff1db8efedcf"
	},
	["Zilzibin Drumlore"] = {
		["These are dangerous times, $r.  An ancient evil is rising, and it cares not if you're Horde or Alliance."] = "9fdec023d3ece5864f7f1093641f767e"
	},
	["Wrenix's Gizmotronic Apparatus"] = {
		["The machine comes alive at your touch."] = "263d68b4b5afae1f54bd834b3a650adb"
	},
	["Lore Keeper of Norgannon"] = {
		["Salutations.  My function is to offer access to and, when permissible, insight into information regarding the Creators' synthesis of the Earthen on the world designated as Azeroth.  I am ready to share this information with you now at your leisure."] = "0dc846b9cd3ed2405c51ca92d8fee477",
		["The Earthen are a synthesized race engineered by the Creators, functioning as one of the seed races in the initial population of the world designated as Azeroth.  The Earthen were created to aid the Creators' efforts in shaping the deep regions of this world.$B$BThey are a modification of the standard subterranean being matrix used on other worlds that the Creators have seeded.  The construction of this prototype race created various anomalies that were observed after initial synthesis."] = "653764671d16f819158aa8999ba8082f",
		["It is one of the synthesis matrices the Creators use when seeding a world.  Each synthesis matrix is used to achieve the Creators' goals.  For Azeroth, a subterranean being matrix was modified to create a being with increased durability with an affinity for deep region shaping; the Earthen are the product of this modification.$B$BAfter the Earthen had been put into service for the Creators, unforeseen anomalies were discovered that affected their synthesis matrix due to high-stress environments."] = "c5b77180a0025e53eb7008752cfc404a",
		["Additional background information on the Earthen must be given to you before this question may be answered properly.$B$BProcessing.$B$BTo understand the anomalies of the Earthen, it is first important to understand what the Earthen represent in their design intent.  The Earthen represent the Creators' attempt at improving the survivability paradigm of the standard subterranean being matrix.  This was done by incorporating a resilient foundation of construction inherent to the world into said matrix."] = "c89cd99a37afa065184fecdf27ec3c06",
		["It is the baseline material used in race synthesis.  A cross-section of Azeroth's crust was used as the foundation for the Earthen's synthesis rather than the typical biomass construction foundation used by the Creators.$B$BResearch on the world's composition led the Creators to theorize that an enhanced being could be synthesized that would epitomize the resiliency of this world's essence.  This was accomplished by choosing to use a blend of Azeroth's various stone core compounds as the foundation."] = "6009a3f12dfd62e69f0af2239e3dfa59",
		["Simply stated, this is correct.$B$BThe Earthen's physical features are that of a smaller stature humanoid, though their composition is that of Azeroth's various stone core compounds.  Their design maximizes strength and stamina without sacrificing cognitive processing power.  Their skin and musculature are nearly impervious to physical damage, and with very minor modifications the Earthen display a remarkable resiliency to unwanted magical forces."] = "b752b9c58ca8a008ad995bf20e896566",
		["It is integral to the assimilation of this data that it is understood that the Creators wanted to synthesize a race that would long be an integral part of this world's development cycle after they had departed.  This race would be instrumental in fulfilling the Creators' long-term development objectives for Azeroth.  $B$BAs an ancillary note, the nomenclature 'Earthen' was deemed apropos for the new race by the Creators, based on the Earthen's composition."] = "3471b7cad7bcef9aadfaeea6437b24db",
		["The Earthen's only anomaly in synthesis is the tendency for matrix destabilization while being utilized in high-stress environments.$B$BAddendum: deep earth sculpting was naturally suited to the new matrix design and thus never met the qualifications of duplicating a high-stress environment.$B$BDestabilization was not discovered until well into the Earthen's primary service cycle for the Creators.  The Creators began work on post-synthesis modification, rather than recall and re-synthesis."] = "3cf3c45f17a0e5d45ea10b4ad9347a1f",
		["[There is a noticeable pause after you ask this question.]$B$BThe information you request is not currently available in this repository's data cycling.  I sincerely apologize for this omission.$B$BPlease request this information after a data cycling update has been performed on this information repository.  You may also request this information from another information repository located on Azeroth."] = "1c8a08705dfe7235f714e13f92bb88e7",
		["There are two potential results when the Earthen's synthesis matrix destabilizes.  Initiating visual aid representation number one.$B$BThe first variant matrix is a degenerative product of synthesis, hereby designated with the common nomenclature of 'Trogg'.  This variant maintains strength and stamina comparable to the Earthen, but its cognitive processing power has been almost completely compromised.  Force of will and a strong sense of cunning are the only driving factors in the psyche of the trogg."] = "3ed4162c20bb14be5a3ba07ab25c2c9e",
		["I am unable to process your chronological reference in comparison to the recording of this data, my apologies.$B$BThe trogg retains some composition of Azeroth's various stone core compounds, but the loss of cognitive power makes this variant unacceptable to the Creators.$B$BThe trogg procreates as per a standard biomass.  By default it consumes stone and anything else it can acquire, including other troggs.  Cannibalism is considered unacceptable by the Creators."] = "7fa50a309a303c60afb9aff5e11833a0",
		["Initiating visual aid representation number two.$B$BThe second resultant variance of the Earthen matrix retains many desired elements when compared to the standard subterranean matrix.  The common nomenclature for this variant is 'Dwarf'.$B$BThis variant retains strength and stamina inherent to the Earthen.  In some cases, the dwarf even exceeds the cognitive powers of the Earthen's matrix.  The dwarf, however, retains none of the physical composition of Azeroth's various stone core compounds."] = "88f5670cd05f3eeba0ea234d32e56eb6",
		["The data stored in this repository does indeed correlate with your astute proclamation.$B$BThe dwarf maintains an affinity for the stone composition of Azeroth, but due to the high-stress environmental anomaly within the Earthen's synthesis matrix, the dwarf reverts to a default biomass composition as seen in the standard subterranean matrix.$B$BErgo, the dwarf variant does synthesize from the degeneration of the Earthen creation matrix, as you inferred with your query."] = "c6083bc37dfdfc274e197feff8c7ef3b",
		["I am unable to process your chronological reference in comparison to the recording of this data, my apologies.$B$BThough the dwarf maintains most of the Earthen's mental attunement to Azeroth's stone composition, the reversion back into living biomass remains the main degeneration of the matrix.  Dwarves eat and procreate through means typical to other standard biomasses.$B$BThe Creators view the dwarf as an acceptable variant, worthy of genesis in its own right."] = "1fa73ce076ffd46fa020f671c6e6995e",
		["The Creators are... the Creators.$B$BThey are the beings that seeded and shaped this world by their own design.  They are the reason for this world's existence, as well as many other worlds.  They are the wellspring from which Azeroth flows."] = "41a21209cdd91d747b78127649deebe1",
		["The Creators are cognizant of the magnitude of the information housed in this repository.  Subsequently, a portable copy of the data stored here will be made available to you once you are attuned with the Discs of Norgannon.$B$BPlease consider your cursory requirements for the assimilation of this knowledge to be complete.  At your leisure, access the Discs of Norgannon to begin synthesis of your discs."] = "05b95403bc7acf6b15f784b1cb8d7135"
	},
	["Uthel'nay"] = {
		["Greetings, $c.  Are you here to learn of the hidden arts?"] = "6b1a193f6fbb18a8cee6d3dd3a706b63",
		["Greetin's, $c.  I be pityin' your kind, for de secrets of true magic are beyond ya..."] = "83d84177feb918172000c70ed16bb56c",
		["Through rigorous retraining I have had to break many students of all they had previously learned so that I might teach them anew.  The service I offer becomes increasingly difficult to perform each time it is done.  It is for that reason that it becomes increasingly expensive with each retraining.  Do you desire that I break you of the talents you have learned?"] = "5016339405f25a1000a29e26a0caf19c",
		["Dual Specialization allows you to keep two active Class Specialization, Talent, and Glyph sets and easily switch between them. You also will have separate glyph panes and action bars for each set. Switching between the two sets cannot be done while in combat and will consume your available resources."] = "f97b19f10507105e707356b4e7697433"
	},
	["Kum'isha the Collector"] = {
		["It's fascinating... I have heard orcs proclaim the odor of humans to be sickening and I have heard humans proclaim the odor of orcs to be wretched; yet, to me, all of the races of these lands give off the same odor: The foul, dizzying scent of greed.$B$BDo you doubt the validity of my claim? Do you not see these things that run your life as merely runoff from the greed which dictates your every decision?$B$BSo be it. As it was greed that displaced me from my home, it shall be greed that takes me back."] = "d3303a884628aa7f1bc0651f8b76fd2f",
		["So you have returned to help Kum'isha, $r? Do not worry, the pang that you feel in the pit of your stomach is merely your willpower collapsing.$B$BThankfully, you will not need willpower for this collection. I am certain that you will enjoy the trinkets I will have waiting for you upon your return with the item. "] = "3859ba4c80e8a65fd20c794d9a66fc15"
	},
	["Se'Jib"] = {
		["How you doin' mon!"] = "6e6caea26767043589a962c9cf10b835",
		["Forgetting tribal leatherworking is not something to do lightly.  If you choose to abandon it you will forget all recipes that require tribal leatherworking as well!"] = "2d8cfbb3d312e369eb7bc64fbc8f0079"
	},
	["Zjolnir"] = {
		["And a good day to ya, brave $c.  I know ya be lookin' for a fine steed.  There's no finer steed than a raptor under your reigns, lemme tell you $g mon : sis;!  Take a look at the ones I got to offer - bred from the fiercest stock anywhere."] = "2429cd9dc5d70eefd9b0308799bd8d64",
		["I'm sorry $g mon : sis;, but I won't be sellin' my raptors to someone who hasn't proven themselves to be exalted to the Darkspear tribe.  When ya make a stand and show yourself to be no less than exalted to us, then I'll make my raptors available to ya."] = "24ae77aab73cc857fb3bef8cc78e74d1"
	},
	["Witch Doctor Uzer'i"] = {
		["Incredible power can be found in the spirits or 'muisek' of the creatures that we battle against.$B$BLook inside yourself; learn to harness the power of your own spirit, and you will be more powerful than you ever imagined."] = "48f9d9ec946770bdc62b7cf862bfbd1f",
		["Existing in this area are many creatures considered allies of the night elves. The elves have had access to the power within each of these creatures; it is time that the horde be allowed this same satisfaction. I have devised a way that this power can be captured and used for our benefit.$B$BDo not doubt what I tell you, $n. Help me, and you shall see that I speak truth."] = "da8a1f5eba022a30ad8c3b4a69e03d12"
	},
	["Raze"] = {
		["What want from Raze??"] = "8a3a8b64647d7542107a234d0c50055d"
	},
	["Yeh'kinya"] = {
		["Through my studies, I see that defeating the god Hakkar's avatar has weakened him.  But the bulk of his strength remains, lurking at the far end of the Nether.$B$BYou have defeated his avatar once, $n.  Perhaps if you defeat it again you can further weaken the god so that, one day, we might face his true self.$B$BI have prepared a spell that you may use to again summon an avatar of Hakkar within the Sanctum of the Fallen God.  Do you want to confront it once again?"] = "aa551472a784dfcc7f33fa069f619438",
		["Greetings, $c.  Though time and drink have dulled my outer senses, my inner eyes remain strong."] = "bfbfb8887e0db34733a0a6ad237b1e46"
	},
	["Screecher Spirit"] = {
		["This spirit hovers over its fallen body.  Its ghostly eyes pierce through you as it gazes beyond..."] = "4993c11b18e0a57badeafb819bab9acd"
	},
	["Jes'rimon"] = {
		["I give you warm greetin's, $c, as does the Shattered Hand.$B$BDo not look so surprised, $n. There be shadows even on the highest perches of Orgrimmar--somethin' must hide there. The Shattered Hand take that role willingly. Thrall, even in his good heart, acknowledge that the Hand be necessary to ensure orc and troll safety.$B$BBut you not here to talk 'bout my business, you here for somethin' else."] = "300f5696e7561e85ca08484375c77012"
	},
	["Sah'rhee"] = {
		["Thank you, little $r!"] = "b71f9f45b3cbfa840db9d15726a7e65c"
	},
	["Deathly Usher"] = {
		["I am bound eternally to this cursed world. What is it you desire, mortal?"] = "d916b3ac7cfcc35040aeb1ca062c9b47"
	},
	["Hilary"] = {
		["I think my necklace fell in the lake.  My daddy got it for me, and he's gonna be mad now."] = "226aacd403012cb65353d14751cfbd82",
		["Thank you $g mister : miss; for finding my necklace!  You're the best!"] = "a857f002f8b3a5c0f6d47621a04fdef5",
		["I think my necklace fell in the lake. My daddy got it for me, and he's gonna be mad now. "] = "5cf5e775d663d00d99dbe31cd04e4e5e"
	},
	["Shawn"] = {
		["Hello there $g mister : ma'am;... do you have a little time that you could help us out?  Please?"] = "2f8a1746356f57522a8ac94425c862af"
	},
	["Cyrus Therepentous"] = {
		["Only a fool would dare disturb me in my lair."] = "7c2eca74467b11d3598acb6395f2afb1",
		["<Cyrus's eyes glow brightly>$B$BDo I devour you whole or do I allow you to live?$B$BPerhaps you could still be of some use...$B$BChallenge my minion, $r. Survive and return proof of your victory to me."] = "130d8692c83924313b8f65d961c76db9"
	},
	["Miblon Snarltooth"] = {
		["Grumble, grumble..."] = "ebecceafb89ef159ed7ba6cc66c7294f"
	},
	["Mistress Nagmara"] = {
		["My master, Plugger Spazzring, is a good boss.  And he makes a lot of money.  His pockets are bursting!"] = "603bf1f12616ba00d9621c7bffa1d70f",
		["Be sure to try our Dark Iron Ale.  I hear the dwarves around here can't get enough of it."] = "43c649a239a42dbd3649efe85819ad46",
		["Welcome to the Grim Guzzler!"] = "7a70b1e75525a5e556b1507e9ff938d9",
		["Thanks again, $n.  Rocknot and I are really hitting it off!"] = "414ae55e3e95a11069d13c9b4ce711f7"
	},
	["Phalanx"] = {
		["I do not enjoy conversation."] = "d18d64e788c773e2472c962250bd017a"
	},
	["Arei"] = {
		["The corruption of Felwood has trapped my spirit here... I may never rest..."] = "7722c50ae2a0390ea195163b505146ba",
		["I have suffered, but now I can feel it slowly fading from me. I feel... free."] = "ed00125f63fa133cc06e6aef012c0670"
	},
	["Common Kitten"] = {
		["Grrr..."] = "f83b7f35a50ae225d78cca137aa623a9"
	},
	["Xon'cha"] = {
		["Hey der, mon.$B$BDid ya want ta be stablin' yer pets, or were ya lookin' for a lost companion?"] = "7ffa57ec5497c80b0e6c692c1b54a1f2",
		["Hey der, mon.$B$BDid ya need help recoverin' a lost companion?"] = "5b5610e8f47f3b278a3a10542c40f654",
		["Greetings, $c. I can assist you in recovering lost companions."] = "f751c5bafb56e623245a60f42259cb73"
	},
	["Corrupted Saber"] = {
		["Grrr..."] = "f83b7f35a50ae225d78cca137aa623a9"
	},
	["Ribbly's Crony"] = {
		["Don't bother me while I'm partying..."] = "be9d61d931560a93f3074abf148cd50d",
		["I think Plugger filled one of his kegs too much.  It looks like it's about to blow!"] = "f85bd951c3aa0755cff0ab158e1d261b",
		["I'll take a pint of Dark Iron ale.  Oh, you're not the $gwaiter:waitress;?"] = "e52f59e5f53cbdeeadfe575ab9f95b1a",
		["You looking at me, $gladdy:lassy;?"] = "74fec410f05cdc4e4f0a9e7100a7ad5d"
	},
	["Xao'tsu"] = {
		["You've come for training in order to pass it on to your pets?"] = "3e8648aa82161723a67251338bf73c39",
		["Ah friend, I only help hunters and their pets."] = "219bae0db1dc3bac08b33887cbea7f96",
		["Just like hunters, pets can choose specializations. Ferocious pets, like cats, can dish out damage but can't take it as well. Tenacious pets, like turtles, are more defensive and can occupy an enemy's attention while you stay at range. Cunning pets, like spiders, have a mix of offensive and defensive abilities and are particularly useful in Battlegrounds and Arenas.$b$bEach pet comes with a default specialization, but you can change it if you like."] = "e4f59cc794e787df534dd8f25d0eab62",
		["You can't teach an old dog new tricks.  At least that's what someone once told me.  Lucky for you, I've discovered it to be untrue.$b$bNow then, would you like your pet to unlearn talents?"] = "7fb99d90c397a151a215f9a8614a2717"
	},
	["Lady Sylvanas Windrunner"] = {
		["Speak quickly; I don't have time to waste on idle chatter. The Forsaken have become a force to be reckoned with, but there is still much to do in a given day. This city doesn't run itself.$b$bWhat do you want?"] = "cabe7f28afd2369926a3c1b92ab9f922"
	},
	["Vectus"] = {
		["Have you come from the Burning Steppes?  Do you have my black dragon eggs?"] = "91bbd3c0344346a10d4e18b3187bec99",
		["Be silent!  Do you think our plagued dragons will hatch and train themselves?"] = "ff4607d4a850714edc47ab6d53e52bcb",
		["What, may I ask, are you doing here?  Put on your student's attire, and study!"] = "e4418f54b01f4b2ed37322781b03916b"
	},
	["Scholomance Student"] = {
		["Did you bring your text books?  Can I look on with you?"] = "c3a55b3f2ba6b26f3c4f616e729f7e27",
		["Watch your step in here, $gboy:girl;.  The master sees all..."] = "1fd9b903939588a0071dd649d75f09cd",
		["Did you finish yesterday's assignment?  If so, then sit by me!"] = "75c96591c33139385ec2978f931902ae",
		["Did you forget your student's attire?  Do you think fashion is more vital than the Scourge's domination?"] = "605bd34028ebe9a85fb1d537113b43ae",
		["Be silent!  I cannot afford to miss even a moment of this lecture!"] = "748a221a1a86b187162fa03c889c37ff",
		["We must focus if we are to spawn our dragonflight!"] = "531020e15a8d801375589ff4e817c21d",
		["Spend less time rattling and more time listening."] = "bb6bf3f4ca796780aee01e17dbb99b5f",
		["Be quiet!  Can't you see the master is speaking?"] = "435cdd956e1ce9f4f8815d0c116c836b"
	},
	["Vol'jin"] = {
		["Another hero? The fates smile upon us on this day, $n. "] = "338258b5813dc7f296031f51d31b00c9"
	},
	["Bom'bay"] = {
		["Heya mon.  Once I get my hands on a few more supplies, I fix ya right up!"] = "b4f49d6a25232d1191d543e609392474",
		["Dis here volunteer work be my way of gettin through Witch Doctor School.  Since you help me, I help ya for free.  Whatcha need fixin?"] = "f8d099e5ae0e2c5eae577ce07585c7c1"
	},
	["Gryfe"] = {
		["Where would you like to fly to?"] = "8d5a94fecd48af8f93d9d75d365ea743"
	},
	["Gordo"] = {
		["Johaan say Gordo need a tailor to fix Gordo tummy."] = "1babe902b83df3e74ab7995c58f166a3",
		["It drafty out here."] = "a93ffb2e23deac141294f7c79a2e6501",
		["Gordo like picking flowers.  Pick flowers kind of like killing."] = "6195191cc8182355398158af70f812a2",
		["Simmer say Gordo got guts, but got no brains.  Why he mean?"] = "240103f54bd7c21680891e9fc44a4d6b"
	},
	["Remorseful Highborne"] = {
		["Such sssorrow... The passst cannot be undone..."] = "91d271033e35a658c7414ef695d3f4de",
		["I will not forrrget what you have done...$B$BPleassse, leave meee..."] = "657ac278ab424bf3c1ce3c6d336d5fc6"
	},
	["Awbee"] = {
		["I... I am badly injured... "] = "fa378d099fd1ea6142dc442cf27cc4af",
		["Listen, $r. Listen well...$B$BThe dragon riders came in the night, mounted atop the black flight. They struck fast and with deadly precision, taking young whelps - such as me - and escaping under the veil of darkness.$B$BI watched in horror as they used my brothers and sisters in their experiments. From our essence would be created the chromatic flight."] = "8cfd4d70978d8b18fba25eedd40d8d6c",
		["Nefarian had ordered that unsuitable subjects be destroyed immediately, but these retched beasts would not do so without first inflicting an 'ample' amount of torture.$B$BWhen we were thoroughly 'broken,' they would round up what remained and throw us to these thugs. Our bodies used as instruments in their sick game: thrown into the lava or worse; to the open and waiting arms of the bloodthirsty legion below."] = "0f7735c2ffb5a4af57bda1397d9032bf",
		["You came along just as they were about to throw me to the fiends below - for that, I thank you. Perhaps, I - rather - we, of the blue flight, can assist you further?$B$BYou have come this far, $r, risked much. Will you go a ways further to battle Nefarian and his legion of Blackrock? "] = "fd8fa92060b719efda631ef0691680a1"
	},
	["Lorax"] = {
		["Test not my patience, mortal."] = "009ed7eae6e237cb37f5ef206bfc4057",
		["Bite your tongue, $r, lest I rip it from your skull case and use it as a horn warmer."] = "76cc9967ca97fe84cfaa7f02425f47b7",
		["What it is that I do, of course. I brood. I lament. I hate. I plot. When that cycle is complete, I brood again. What is it you want from me? I have much on my mind."] = "fcd25cd92150c069f73c2c88b3c6b2aa",
		["You?$B$B<Lorax laughs.>$B$BThat is doubtful.$B$BI stand in these ruins and dream. Dream of the day that I catch that miserable thief, Goraluk Anvilcrack.$B$BWe had a deal, him and I. A deal that he broke. Betrayed."] = "17eef134bf43a3d65be1df5d5e037872",
		["I would teach him how to demon forge in exchange for his soul. The soul of a Blackrock orc is worth very little but in these trying times, a soul, any soul, is better than none at all."] = "47bb86b4be3b7153566fc31701367a07",
		["He took the unforged rune covered breastplate, used in the making of the demon forged breastplate and ran away without making payment. A fool, I am not, however... the unforged chest piece is useless without knowledge or the recipe to apply said knowledge.$B$BI wonder... does he sit safely in his city of Blackrock Spire and attempt to create the item from the raw material? I know he dare not leave! "] = "deb0bc101f655a84551abfff486ddb61"
	},
	["Kilram"] = {
		["I am Kilram, master of the axe."] = "9bd36faf52beb6ae72539e0731c74b9d"
	},
	["Jinar'Zillen"] = {
		["Hey mon! You've ever been diving deep in the ocean? I'll let you in on a little secret, eh. Deep in the ocean you can find bubbly fissures; they'll allow you to breathe air while underwater.  Let's keep this secret between you and me though, eh. I don't need no competition for me shellfish traps elsewhere... if you get my drift! "] = "4e6ffc14d0d8a4483a2dcdfc8694ccbf"
	},
	["Var'jun"] = {
		["I be seeking someone, $c. Please, leave me be... it is important I find them."] = "139d2506ed562303b66f560b7502291c"
	},
	["Gordok Brute"] = {
		["I cause you no trouble, boss."] = "9a1daf0349da373f508addbd344487b6",
		["Old king got dead?  That's unpossible!"] = "19971ac2c8ca4a86005b3e79956d126b",
		["I am so smart!  S-M-R-T!"] = "2d2f01a2387ce039bd50fd1c48b11a6b",
		["So long as you stay here with us, you da king.  You take off, and some other ogre will take your place.  That's da way of da Gordok!"] = "2b2f0d92e1a9a09dfb54b0fce049c841",
		["We a lot cleaner than da ogres in Tanaris.  All over da desert as far as da eye can see - ogre poo.  Not here, no $g sir : ma'am;!"] = "a74db251d8d4c15e002af1d2bc2f25f2",
		["Dem other ogres was dumb to attack you, boss!  Dat's why I'm still alive - I'm smart and stuff!"] = "ce3d3ed75590394c2d0452bb05aaf4a2",
		["When I scowled at you before you became da new king... um... I was just joking.$B$BYeah!"] = "b8a33513ed16a8ade47aa89325d0e3e5",
		["Hail to da new king!"] = "5dee5ca3cdef9f35f8e4a3307dbf1e3d"
	},
	["Gordok Mage-Lord"] = {
		["I cause you no trouble, boss."] = "9a1daf0349da373f508addbd344487b6",
		["Old king got dead?  That's unpossible!"] = "19971ac2c8ca4a86005b3e79956d126b",
		["I am so smart!  S-M-R-T!"] = "2d2f01a2387ce039bd50fd1c48b11a6b",
		["So long as you stay here with us, you da king.  You take off, and some other ogre will take your place.  That's da way of da Gordok!"] = "2b2f0d92e1a9a09dfb54b0fce049c841",
		["We a lot cleaner than da ogres in Tanaris.  All over da desert as far as da eye can see - ogre poo.  Not here, no $g sir : ma'am;!"] = "a74db251d8d4c15e002af1d2bc2f25f2",
		["Dem other ogres was dumb to attack you, boss!  Dat's why I'm still alive - I'm smart and stuff!"] = "ce3d3ed75590394c2d0452bb05aaf4a2",
		["When I scowled at you before you became da new king... um... I was just joking.$B$BYeah!"] = "b8a33513ed16a8ade47aa89325d0e3e5",
		["Hail to da new king!"] = "5dee5ca3cdef9f35f8e4a3307dbf1e3d"
	},
	["Old Ironbark"] = {
		["Helpless... powerless... restore... must restore... Zevrim controls... end this torment..."] = "f29c214da02b1a5aac3c38a5705f47ab"
	},
	["Grazle"] = {
		["We are the last of the furbolg race... The Timbermaw tribe remains uncorrupted, yet we face the same hostility from outsiders; most believe that it is not possible... that there could actually be furbolg that escaped the corruption...$B$BAngry at those that strive to make enemies too quickly, my brethren now attack any that draw near; they trust no one.$B$BBut perhaps, if you strive to make your presence peaceful with them, they might look upon you as an ally."] = "d97041cc0f53e735e47a24c21791c59a",
		["You must find a way to show that you both are fighting for the same side. Although the Timbermaw may attack you now, if you are diligent, you will find a way.$B$BYou must remember that any attacks on the Timbermaw furbolg directly will greatly hinder your chances of gaining them as an ally.$B$BA good place to start would be the Deadwood furbolg found in many parts of Felwood. These furbolg are the enemy of the Timbermaw tribe, and slaying them would greatly improve your standing with the Timbermaw."] = "085b9c40b68f39c452533794bae5101c"
	},
	["Gorn One Eye"] = {
		["Yes, yes. I see you.$B$BBe on your way. You may have earned the trust of a few, but it will take more than that to prove it to me!"] = "3dc0aea72e5e2630ddd23df2d8b8d9d5"
	},
	["Salfa"] = {
		["The Winterfall furbolg that reside here in Winterspring were once our allies... But one day, that all changed.$B$BDriven by the strange demands of their high chief, they began to attack all others that they came in contact with, including our tribe. They keep to themselves now..."] = "3e7cf96485c9cfc5009139776ea88680",
		["We Timbermaw can grant you safe passage through the hold; however, you must prove yourself worthy of our aid. "] = "6cf5fd190f29c29cb8e8cbc994e3b95e"
	},
	["Meilosh"] = {
		["If you prove that you are a true ally, I might consider training you..."] = "cadab941ec212738c7e8a2db9e42437b",
		["Welcome, adventurer! Are you interested in training in tailoring?"] = "3af373e61a1712b56055d2eb076adaed"
	},
	["Kernda"] = {
		["What do you seek, $c?"] = "beb9829be369f8fff088288c6b0da7cd"
	},
	["Mor'vek"] = {
		["It takes a lot of dedication to train and ride a Venomhide."] = "06f4b34e1fad7c95c1e0ae86aea23677"
	},
	["Keeper Remulos"] = {
		["The Emerald Dream has become a dangerous place. I grow increasingly concerned for those who have sacrificed their waking life in Azeroth in hopes of saving it."] = "c7c00c0693319b0f4a1210adf0d8ef5a"
	},
	["Great Bear Spirit"] = {
		["The bear looks at you calmy and patiently, but says nothing."] = "bd272add8688ffbff6bddc14946ecf79",
		["I represent the strength which bolsters you as a young druid.  You have come to me to learn this strength, young one, and I will teach this to you.  I will teach you all that is the spirit bear, provided you will listen and understand.$B$BIn order to know what it means to draw upon my spirit, you need to understand the importance of the strength of the body, as well as the strength of the heart."] = "58f24c2241c71e7df2a408b81cfa9c87",
		["Strength of the body is the power and swiftness of action.  You must keep yourself fit at all times, both physically and mentally.  The bear's girth highlights its strength, as it is a ferocious foe in combat.  The bear's girth, however, belies its lithe agility and sharp mind.  These are surprises you will use to your advantage.$B$BYou must rely on the strength of the bear's body in order to master the way of the Claw."] = "9455536b02570fdbda74631bae62ae76",
		["Strength of the heart is what gives you the resolve to take action... action that is rooted in intents that are pure and forthright.  To keep the balance is not to be complacent or banal.$B$BYou must show resolve for that which you believe in, and you must be willing to fight for it.  The mother bear shows endless conviction in protecting her young, as does an elder bear protecting his den.  It is this resolve, this strength of heart, which you must come to know if you are to master the way of the Claw."] = "fbf44cf83eb047329a0e1aab49d85f8c",
		["It remains to be seen if you are ready, young one.  Even the wisest and oldest of druids are never truly ready when their ultimate time of testing comes.$B$BYou have heard my words, and now you must move on.  Heed what I have taught you.  There will be a time when you will have your strength tested.  You must face your foe as the bear would - with strength of body and with strength of heart.  Learn from the fight, young one.  Go... with my blessings."] = "8b99cffac565fc3461eed59d42c50b38"
	},
	["Lunaclaw Spirit"] = {
		["The slain spirit of Lunaclaw stares at you intently, as though wanting something from you."] = "539d664caa4ff7b08bfd7e0a62504be6",
		["The spirit looks intently into your eyes and grasps your hand.  You feel a warmth shoot through your body, almost knocking you to your knees.$B$BAs the warmth passes, you feel the slight presence of an ursine spirit within your being... bolstering your resolve."] = "bd84c49032fd87f0820a90c4ee7cfd6d"
	},
	["Zaetar's Spirit"] = {
		["I greet you, $r."] = "d13fb3bfdae9f0dbf1d1ce92a9d7a5a4"
	},
	["Vendor-Tron 1000"] = {
		["My programming will not allow me to lower the cost of any items."] = "aff9e0bb0c968edf226c87fd008a81af"
	},
	["Super-Seller 680"] = {
		["I am the latest incarnation of automated vendors... we will rule the world one day... don't tell my boss that I am skimming money off his merchandise..."] = "3a0e9e8d8228de8045d730838a6f49c8"
	},
	["Drulzegar Skraghook"] = {
		["If you seek to hunt naga, then you will need all the help you can get. Deep in the water you can find bubbly fissures that produce enough air bubbles that will allow you to breath underwater. Swim up close so that you can use the bubbles."] = "3c57610ceaac598ea2221dac45d2551c"
	},
	["Je'neu Sancrea"] = {
		["The elements speak to us, $c.  They share knowledge that we must learn, and they share secrets that must be kept."] = "0a8aa26eccc0242964a89762467e5241"
	},
	["Vaelastrasz the Corrupt"] = {
		["I... I have failed, $n. The Lord of Bla... The Lord of Blackrock is too powerful. He consumed my energy with... with ease. I turn... I... kill me... you must... you must kill me."] = "a99f84d61b1a6ecd527552ebae24ae5c",
		["I perform one final service. I pray it is sufficient..."] = "1de39a57d4ebe1a521e28437a2f74c4d",
		["It's simple really. Allow me to summarize... "] = "50e3f9f2f6af23640c19cebe88a0a60b"
	},
	["Duke Hydraxis"] = {
		["I am Hydraxis, Duke of the Waterlords.  You are not an elemental and so cannot understand our struggle, but perhaps we can strike a deal that will benefit us both..."] = "939ef27085b7f6a1aa408804ee7530af",
		["$n, it is good to see you.  Our war with the other elemental lords yet rages, but your efforts help ensure our victory."] = "aac7665c445744a72ce331bf20bdda59",
		["$n, you are ready for the ultimate task.  The fiery runes etched on the floor of the molten core are conduits to the realm of fire, and their presence is both an affront to us and a source of power for the Firelords.  They must be extinguished!$B$BTo extinguish a rune, take a vial of aqual quintessence.  Pour it on the rune and its flame will go out, rendering it useless and weakening our enemy!"] = "b18fc6f6c183f10d0172f5c65bc39a69",
		["You've served our cause with great loyalty, $n.  Allow me to present you with an unending source of our elemental quintessence."] = "4401ced994b92c8bad815b8ea2a1702b",
		["Welcome back, $n.  You've proven a worthy ally against Ragnaros and your presence is always welcome among us."] = "2d67eb9bd6ec46165f5360c60dcce555"
	},
	["Hydraxian Honor Guard"] = {
		["Speak not your vulgar language to me!  Only Hydraxis can stand it."] = "1d668755281766e48e9d18f9d57ef044",
		["You have no business with me, little one."] = "10072ac439bc99197bf19ce3a6e9db9d",
		["Speak with Hydraxis."] = "2824b551cca3904d5f0739daa1f9b7b6"
	},
	["Cavindra"] = {
		["This place... it's cursed.$B$BI barely managed to escape, and I cannot bear to go down through the tunnels again.$B$BMy brother, and sisters though... They were not as fortunate. Trapped inside, they are feverish with the corrupted haze that flows from the evil garden growing there.$B$BPlease, you must help."] = "6adc96ab36eaaf0a90d7a9e8723325a3"
	},
	["Keeper Marandis"] = {
		["May Cenarius guide you, $c.$B$BI am here in this corrupt land with my sisters on a mission of great importance to the Cenarion Circle. But only those who are powerful enough I ask speak to me about such matters--to send a lesser being would be folly."] = "b8afcde25b0b0980f04983990b8c5206"
	},
	["Selendra"] = {
		["My sisters and I have come down from the Stonetalon Mountains to put to rest a tragedy from ages past. Unfortunately, we are not powerful enough to accomplish our goals on our own and now seek mortals such as yourself to aid us.$B$BIf you are powerful enough, then we have much to discuss, $c. If you are not, then, for your safety, I will leave the details of my mission out of our conversation."] = "779a7062b06c43fd9213c4565eb756c6"
	},
	["Celebras the Redeemed"] = {
		["At last, I am free of the corruption that once bound me to this place..."] = "d47befd77160caee1bd4258917181801",
		["Long ago, my dryad sisters and I entered these caves to free the tortured spirit of my uncle, Zaetar. However, the corruption that had already spread through these caverns soon overcame us, and we too fell.$B$BWe were destined to wander these passages; the toxins poisoning our minds...$B$BAlthough my spirit may now be at rest, I know that I have failed in my mission. It is a great sadness I must bear..."] = "7de446ebddf45b56cbf7eaee14c70f1d",
		["Ah, Zaetar... <Celebras looks away.>$B$BMy father, Remulos, tried to stop him...$B$BZaetar was headstrong, and when he fell for an earthen elemental princess, my father knew that their union was cursed, but Zaetar refused to listen.$B$BThe centaur are the result of his mistake. They were born misshapen and hateful; my uncle Zaetar was killed by his own kin...$B$BThe evil princess, Theradras, still guards his remains here in the crystal caverns."] = "5810e90feeda6f30ea95fe35dd358f75",
		["You ask of the Sons of Cenarius, Remulos and Zaetar.$B$BMy father, Remulos, was strong and beautiful, and my uncle, Zaetar, very cunning and slight of build. While they were respected quite equally, Zaetar always felt as if he could never quite compare to the glory and attention he thought Remulos had.$B$BAfter my sisters and I were born, Zaetar, blinded by jealousy, set out to outdo his brother... He was the creator of his own end. The sadness it brings me has never lessened, even as time passes..."] = "d28d4e81ca17c6dde4cc347bde52c983",
		["My scepter; after so many years you have recovered it! You shall truly be the savior of this place. Please listen to me carefully. The head and the rof of the scepter may only be reunited into one at the Stone of Maraudon."] = "2f6443d648096bae9788f60ad06fe61a"
	},
	["Centaur Pariah"] = {
		["I need no home to know I still have a place in this world, $c. The tribes will see... all of them. They fight amongst one another, and for what? Scraps left over by vultures... lands infested by the Legion... bah!$B$BThe centaur should be proud of their heritage--it is just as noble as any Night elf's or orc's--it is time we started acting like it!"] = "958b734e41c4c3450d9971232c7ef98f"
	},
	["Ironbark the Redeemed"] = {
		["Thank you, mortal. There is but one service that I may offer to you before I return to the Dream.$B$BThe door to Zevrim's master, Alzzin, blocks your path. I shall act as your instrument of destruction. The door will be opened, I merely await your command."] = "527ec81579e3144226a578a5bdd1a9a3"
	},
	["Human Orphan"] = {
		["If you try to fail and succeed, what did you just do?"] = "00d3e1c7940ca76f3315cd0138dbfad8",
		["Do fish ever get thirsty?"] = "2e14a994220d5ab66a84d2b12c9a0907",
		["What happens if your snot freezes in your nose?"] = "f36c2338b475dceaf4421d070d8b1fdf",
		["If overalls are held up by the snaps at the top, then why do they have belt loops?"] = "be279a69b78cc18cb55449a51b3bbc95",
		["Mushrooms always grow in damp places and so they look like umbrellas."] = "9bfd76d5461fdf7a7163d27826e753d4",
		["I've been to Ironforge before.  It smells funny there."] = "47686532f39e11ae621b3d9c28f74bd5",
		["When I grow up, I wanna be the king of Stormwind!"] = "43ed348119d3a4c29aff440804ce9635",
		["Did you just come out of a dungeon?  Did you get me anything?"] = "907ba3b70186c2ef4363c95c862055b1"
	},
	["Guard Fengus"] = {
		["You da man now, dog!"] = "f951e7cd65d443f5753c3c23dd8d91a3",
		["Fengus make you fierce!  Crazed!  RAR!"] = "2e87c5405a00a15ac8972b6b343d611d"
	},
	["Stomper Kreeg"] = {
		["You da boss now, yeah?  Long live da new king!$B$BKreeg let you look at Gordok hooch.  Ogre hooch best of all hooch, and Gordok hooch best of all ogre hooch!  Maybe you buy some from me, ya boss?!"] = "a5b8785f700475a6cbb2223a642aecc4"
	},
	["Guard Slip'kik"] = {
		["You got me good boss!  How you get by Slip'kik??  I smart though, I watch next time!  Har har!$B$BNobody get by Slip'kik no more. Slip'kik promise!"] = "2a7f0c524712f48206d6c87fc756a7f5",
		["I show you how smart I am, boss!  You be extra smart with mighty magic mojo now!$B$BUm... maybe Slip'kik use magic on self. Dat would be good idea..."] = "10a4f813915f8096eec34d7f2cd6af8d"
	},
	["Cho'Rush the Observer"] = {
		["Uh... I sorry I attack you boss.  You no kill me, please OK!?  You da king now, and I help make your tribute better!"] = "4caad15f7dffcede372017717f618670",
		["If you not talk to Mizzle, you not become da king!  Talk to Mizzle da Crafty!"] = "855d4bae199712a60cbca7d53d75de17"
	},
	["Captain Kromcrush"] = {
		["What you doin' wanderin' around here?  Why them small fries not in da shackles?!"] = "cdc76bc40a9ce2e36e65e7d1f897ed6a",
		["You da strong one now!  All hail to da new king of da Gordok!"] = "1643278c6274d6479354539359dce2ae",
		["Do I see them with weapons still?  Why you let them keep their weapons?!"] = "4774049e54e5b253c5a9e0ac88e13e11"
	},
	["Guard Mol'dar"] = {
		["You are da king of the Gordok!  You're A-number-one!"] = "49c68a763b64c356f1d289eb2b3464ce",
		["I heard you was dead... well, you won't be easy to make dead after this!"] = "12d7e225e6201009cea2f2a9228d1c57"
	},
	["Mizzle the Crafty"] = {
		["You big boss now!  You king!  All hail King $n, King of Gordok!$B$BNow that you da boss, all henchmen will give you tribute!  You left some alive, yeah boss?"] = "cf8ead9541fa60fff2b543876438cbe3",
		["OK boss, when you ready for da tribue from your henchmen, you let me know!"] = "861f1358805c47287faa683299bf8435",
		["Um, you kill king, yeah?  That means you take his place.  That make you da new boss!  Hail to da king!"] = "2d926a415417de06f3d49ea2807f6359",
		["All henchmen of da boss - Stomper Kreeg, all three of da Guards, Captain Kromcrush, and da Observer - give tribute to da new boss.  If you kill a henchman, then that henchman can't give tribute!  Each one you keep alive will give you more tribute.  Keep all of them alive and you get da BIG tribute!$B$BYeah!"] = "4cf1eea2d2b534b5214fe8a946abf682"
	},
	["Pusillin"] = {
		["I hold the key to lands of free! Chase me and you'll see!"] = "085a9df99e28cd5e8a25b898701a42dc",
		["Do you want to play a game, stinky?"] = "4b4b6e9c80842d615490f8e5ea18c435",
		["If you want the key, you'll have to catch me!"] = "cb8d68626310a1879d924c98f49fefa2",
		["I hold the key to lands of free! Catch me and you'll see!"] = "bf51a34a5c59aecc4f66ec796a57604e",
		["Chase me if you dare! I run without a care!"] = "2bc49c8dc930a598fd53beb6d192fd0a",
		["Still alive? You do surprise. Watch me as I flee!"] = "de471987af62c909c453d44505ae47e7",
		["Why would you ever want to harm me!? Come. Friends we can be!"] = "e49444df8d6cda29544d57b5c5ded89b",
		["Turn that frown upside down!"] = "039279f989d8fa97ad3df62ede24f6e2",
		["Die?! You make Pusillin cry!"] = "79dff64fcdddc30eca8ec51ecddb130a",
		["This is the end of the line, no friend of mine!"] = "118a308c1e768cada38723d5f7d9b618",
		["Say hello to my little friends!"] = "d8d95d6c68c48559bc699c193296fcd5"
	},
	["Precious"] = {
		["*GRRRR* *RUFF* *RUFF*"] = "51263da3c99047105d9c1b6fde4742f6"
	},
	["Lard"] = {
		["Lard keep peace here. Lard also sell fish. Want fish?"] = "04e4383abd93bf0df0591a3a27f977a2"
	},
	["Sayge"] = {
		["I have long known you'd seek me out, $n.$B$BEvery sentient being in this world is driven by the choices they make.  Choices beget further choices, and these in turn make someone who they are.  This is where your fortune is drawn from - who you are, and the choices you make.$B$BAre you ready to discover where your fortune lies?"] = "ffc0e5a989f2121fa6507a9710ef4d1b",
		["Very well then...$B$BYou have been tasked by your liege to guard his fields of corn from poachers and thieves.  One night on patrol, you stumble across a haggard man in thread-bare clothing stealing corn from the field.  You quickly confront him, and he immediately begs for his life.  He claims he is stealing the corn to feed his family since the lord of the land - your liege - demands too much in taxes.  Your liege is indeed known for his harsh taxes throughout the land.$B$BMake your choice."] = "31d1913bc622fe704585cab3b687edd2",
		["Your next choice awaits.$B$BYou are the sworn executioner for your liege.  A man has been sent to you for execution as a traitor of the liege and your people.  You know this individual as a close, virtuous friend who mysteriously vanished one day.  You also know that the man's crimes for which he was convicted supposedly caused the deaths of many innocent civilians.  Upon seeing you he begs for his life, claiming he was framed by a higher authority.$B$BMake your choice."] = "4eb9271494c89014e8bd578d81057cc1",
		["Your next choice awaits.$B$BYou are on a diplomatic mission for your liege to a cruel country that is currently at war with yours.  The war has been costly on both sides.  Your mission is to secure a peace that is honorable to both peoples.$B$BAt a diplomatic dinner, you overhear the ruler of the opposing land viciously insult your benevolent liege.  You are fairly certain the ruler meant to say it out of your earshot, but nonetheless he has besmirched your liege's honor.$B$BMake your choice."] = "80a3051735494f9c68e499a8cfc9bab5",
		["Your next choice awaits.$B$BYour brother seeks to join the ranks of the prestigious military order you are already a part of.  While you are sure of his commitment and loyalty, his talent and ability to perform the arduous tasks of the order is what you question.  While you are not certain he will be able to rise to the challenge of the order - putting you and others in danger - you are certain that your word alone would allow him in or keep him out.$B$BMake your choice."] = "73e1a7f7827202ea470fb2bd083d12d6",
		["Your next choice awaits.$B$BYou alone have defeated a terrible beast that has been ravaging the countryside, taking its ear as a trophy.  You later learn that your liege had offered a reward for the beast's death, and that a kind but destitute knight who you know is trying to support a family by meager means claims the beast's kill as his own.  You have no real need for money yourself, but you know that the destitute knight is lying for his own personal gain.$B$BMake your choice."] = "f46e1546b8277b043fa551a09d391ab1",
		["Your fortune is cast, $c.  For the next few hours, you will find your spirit in tune with your true nature.  Be careful, as your fortune - and your fate - are never as clear as you might think them to be.$B$BIf you would like a small glimpse of something to ponder in your future, by all means let me know.  I'd be happy to give you a written fortune, provided you have room in your inventory.  It is one drawn from the insight you have shown in answering my questions."] = "ee877a0798084091f071a19e0f87d089",
		["Here is your fortune, adventurer; may it serve you well"] = "3a6694aaeec70a612ba54a4aa7570711"
	},
	["Burth"] = {
		["Unlike most ogres, I do know what an outhouse is for - giving you a swirlie.  Now beat it."] = "7553378b70f3ffed0071880696d048ab",
		["I lived in Dire Maul for a little bit.  That was fun.  Really."] = "cbded609896573f791cf552b906ab7f3",
		["I need a second head like I need to lose my first one."] = "4f78b70a8aed6265ba580f546599a1f7",
		["You mess with Silas, you mess with me.  Have a nice day."] = "8673b36116f617e8a07feed4c658a007",
		["In case it wasn't obvious, I'm not here for customer relations."] = "d0ef954cf8f63392c9857b8006ea0a40",
		["If you're trying to be friendly, save your breath.  Better yet, just stop breathing all together."] = "585d229f68633051d8dcfdf6c0cd42a2",
		["This ain't a ride, clem.  Beat it."] = "79a3756e99d2c2656a6e5df51f87981a",
		["Move along, rube."] = "9610cb6715b051a351840784f52958de"
	},
	["Rinling"] = {
		["Hello!  And welcome!  I'm afraid my booth is not open... many repairs are needed...$B$BBut I am still bound by blood oath to put a smile on your face.  So please, smile, or I must cut off my hand and consume no living flesh until it regenerates..."] = "dcf71fd938957989dca86c245fa95f64"
	},
	["Flik"] = {
		["Frogs and leather balls for sale!"] = "f046116068fc4d1e9e457e15a748f10a",
		["Get back here!"] = "08987dcbd2c60ebaceddbe453b076532",
		["It's getting away!"] = "3aaecbaa61c058540a7d4b56beda045e",
		["Hey, someone help me catch this thing!"] = "956e57d432d20f95c80a752a9d07a848"
	},
	["Flik's Frog"] = {
		["Kiss me."] = "08a25b153f7e1c9f3527f1961e34b1fb",
		["Ribbit."] = "f570dc84f7eeeda220750b80a6917f8c"
	},
	["Molthor"] = {
		["If you have come to save the world then you have come to the right place. The faceless one - the Blood God, Hakkar - has been brought back into our world!"] = "36ed78ad0299f724a3f13e2686290432"
	},
	["Jin'rokh the Breaker"] = {
		["I am Jin'rokh the Breaker, envoy of Mugamba: Fist of Rastakhan!$B$BMy dealings are with warriors and heathens."] = "a46367cc86625cea805d07b70aa707b6"
	},
	["Al'tabim the All-Seeing"] = {
		["I am Al'tabim the All-Seeing - an envoy of King Rastakhan.$B$BMy dealings are with priests, mages, and warlocks."] = "c28cac378192770c4a9166d049115821"
	},
	["Falthir the Sightless"] = {
		["Sightless I may be, but vision I have.$B$BMy primary dealings are with hunters and rogues, $r."] = "ec7eecf7af72db521e56383587d7714a"
	},
	["Exzhal"] = {
		["Greetings, $c.  I am Exzhal, Servitor of Rastakhan."] = "e7cdb9be91ab5ee24261c54b7949c919"
	},
	["Rin'wosho the Trader"] = {
		["Hail, adventurer. I am Rin'wosho, trader of Zuldazar. I come from the South Seas and bring many exotic goods and items from my homeland.$B$BPerhaps if you prove your worth to my tribe, I shall barter.  If you have any of my tribe's Honor Tokens, then perhaps we shall barter even more."] = "aca6701e63f56de998a1cc492839d1c2"
	},
	["Zanza the Restless"] = {
		["I am Zanza, a Loa of Zandalar. I have come in this ethereal form from Zandalar to help my people. Hakkar has no dominion over my soul.$B$BI help those that have helped the Zandalarian people."] = "c8103fbcbe2d18f0cdfa4d909fa00e81",
		["A friend of the Zandalrian! You have ventured deep into the lair of the Blood God, $c. You will do well to listen to what I have to say.$B$BMany thousands of years ago, while the indigenous trolls of the Zul'Aman empire were battling the invading high elf heathens, great magic was stolen from Zanza. This magic was used by the high elves to enchant their weapons and armor to assist in conquering the trolls of the region."] = "4ac21e5139c32c1e66826abe3382f829",
		["Have you? Then you know how weak and pathetic the high elf version of troll magic was?$B$BThe high elves could not understand why a people with their magical affinity could not contend with the powers of troll voodoo. This was an inconceivable notion for the pale skins to understand. They were resigned to using the bastardized version of troll enchantments. I believe they called them 'Arcanum.' "] = "0f2be05ebc4b746b42891e97a2db2629",
		["Zanza can create the ancient troll enchantments with the right components. This magic will help you in defeating Hakkar and his minions.$B$BI only ask that you bring me two items."] = "422211fe9697e4c260bda5b4ed73aa57",
		["The first is a primal token that must be taken from the most powerful of the Hakkari lieutenants: Jin'do and the Bloodlord.$B$BThe second is a punctured voodoo doll. These can be found in the piles of refuse that litter this foul place. Look inside the jinxed Hoodoo piles.$B$BBring me these things and I will create a powerful enchantment for you!"] = "5951443b219460226c4b5ed7e2d1b85d"
	},
	["Zandalarian Emissary"] = {
		["We, the Zandalarian trolls, traveled here from distant islands, for we cannot ignore the threat that now faces our world.$B$BThe leader of our expedition, Molthor, brought us to the Yojamba Isle, along the northern coasts of Stranglethorn, and even now recruits brave heroes to venture into the ancient troll city... Zul'Gurub."] = "2b07aacfb7ec7aa8d2c6dc58fbefae37",
		["We, the Zandalarian trolls, traveled here from distant islands, for we cannot ignore the threat that now faces our world."] = "1f1240f397272066c8c27e743889f53c"
	},
	["Fishbot 5000"] = {
		["*Whirr* *CLANK* I have been instructed to accept high quality rare fish and return valuable Nat Pagle fishing accessories.   Fish Requested. *THUMP* *Buzz* "] = "c2623fabc9fad7a6c1f934fd35782b88"
	},
	["Qeeju"] = {
		["Greetings, $c. I can help stable your pets or assist you in recovering lost companions."] = "ed642b9484f9501b200c90d72260f950",
		["Greetings, $c. I can assist you in recovering lost companions."] = "f751c5bafb56e623245a60f42259cb73"
	},
	["Anachronos"] = {
		["It is we who must make the first strike. We cannot be allowed to repeat the mistakes of the past..."] = "a9f22c5df4d63c6e4bedddf079001171"
	},
	["Nafien"] = {
		["Only those who have proven themselves to not be hostile toward the Timbermaw may pass through the Hold without fear of being attacked.  Have you made an effort to earn our trust, outsider?"] = "a44f0bb1a217bc2dfd7ef659d46d08e1"
	},
	["Spirit of Azuregos"] = {
		["My watch is eternal, mortal."] = "2bf0e3648b26738a7bf6e7d7823be52f",
		["You seek the scepter shard charged to the protection of the Blue Flight?$B$B<Azuregos appears to be smiling.>"] = "9e7b7b42e1613cdf4dcfa1f37fc77d00",
		["Shouldn't you be saving the world?"] = "377bf4ef63e885a98f3dd1ca83cf8ec6",
		["Of course I do not have the shard. That would be asinine. I walk amongst savages in this cursed land! I cannot take five steps without some crazed orc or human trying to thrust a sharp stick into my hide. At any given time you could very well be speaking to my ghostly spirit.$B$BAnyhow... I hid it.$B$BGo on... ask me where."] = "2e13942ba6f94b995534216cf82418e6",
		["You are going to love this story, $r. See, here is the thing. As soon as Malygos charged me with protecting the scepter shard, I knew I was in for an eternity of headache and pain.$B$BAll I want to do is study these magic rich shorelines and take in what artifacts might remain from the Sundering. You know, there was once a thriving Highborne civilization here! You don't have to tell me that there is going to be some solid magical items around here, $r. I can smell it!"] = "436488639e2cc3ae4ac47da206b71b83",
		["As I was saying, I held onto that scepter shard for a good five-hundred years and it was nothing but trouble. It attracted all kinds of attention - the wrong kind of attention. I want to be left alone to my studies not babysit some would be hero's ticket to glory. So... I gave it to the fish."] = "3dc5c0e4b351c5b64aa819d5d3928aba",
		["Not just any fish, mortal. This fish was a minnow. A very special minnow."] = "367122b574ac17ee8c68648a02b55f90",
		["Exactly!"] = "5b20ac7c020d0194210227d8a836bfa4",
		["Genius, I know... It will never be found; but, in case it is found, I gave the minnow some special powers."] = "7f5c4f2e3a2697a63865d73319874c62",
		["Correct. You've been listening! This minnow is really quite a terrible creature of my own creation. When I am relaxing I like to think of the unlucky fishermen who have run into this minnow and been devoured whole. I bet they were quite surprised!$B$B<Azuregos laughs.>"] = "c57635a8260cecfb9be646d8a45a9182",
		["Genius is often misunderstood, $r. Now, about the scepter shard... If you want that shard and do not wish to spend the next ten thousand years searching for it, you are going to have to listen very carefully."] = "eda9a414e72f86503ee048b63c667de5",
		["Two words: Arcanite buoy."] = "7c287ab602a7e14a1fb9f3f5bc42af9b",
		["Right then... You have to build an arcanite buoy and place it in the ocean. My minnow will be attracted to the magical emanations. When he gets near the buoy - BLAMO! It will explode in a glorious pulse of arcane energy, revealing the minnow's true form. Also, you may or may not incur the wrath of Neptulon. A 50/50 chance I would say."] = "7a556295fa58d581ede3422f364006c5",
		["If I did not know better I would think that you were mocking me, mortal; but yes, that is mostly correct. You may remain fully clothed."] = "ac823cafc6ef807803856a24f4a9ca95",
		["Take this ledger to an old acquaintance of mine in Tanaris. His name is Narain Soothfancy - terrible, terrible, psychic but an amazing engineer! He should be able to make sense of it all.$B$BNo need to thank me, $n. It's the least I could do.$B$BGood day!"] = "599ef7db0afb6ffa75db3a2fb50f7f28"
	},
	["Meridith the Mermaiden"] = {
		["It's so lovely to see you again, $n! I really can't thank you enough for delivering that message to my dear little gnome.$B$BWould you like to hear a song? It will make traveling in the rough seas much easier!"] = "fdd0891a6be06b63cd5dbb71f1d437cb",
		["I find the ocean floor to be very peaceful."] = "4e3aaa281117f3fae81170f3a6b3a244"
	},
	["Metzen the Reindeer"] = {
		["Around this reindeer's neck is a tag with the Smokywood Pastures logo on it and a name - 'Metzen'.$B$BMetzen looks at you with sad, forlorn eyes.  It is almost as if the reindeer has been immobilized by some unseen force."] = "059e51a26487d7b50241e7fa81fcaceb"
	},
	["Vi'el"] = {
		["What? No, I don't do armor repairs. Everlook is about a mile to the north, $g brother : sister;.$B$BNow buy something, or move along before I summon my warlock to deal with you!"] = "3a586f50219038aefe090b641cd3429f",
		["Here for the rod? Or, maybe you're simply stocking up on runes?$B$BWait a minute! Are you just trying to offload a whole bunch of junk on me?! Curse my never-ending compulsion to buy, buy, buy!"] = "3b913103c8cb150e49f8501df421b4aa",
		["Very clever how you got in here like that, $n.$B$BWhat? Surprised that I know your name? I'm a demon, that's what we do. I also know your true name, so you'd better buy something expensive."] = "7e53e703edb44c23096f289d037337a8",
		["What?! How did you sneak past my jail...er, minion out there? Well, I suppose it's for the best. Sales have been a little slow lately.$B$BHow may I fulfill your infernal needs, $c?"] = "5c680a3d820e2815d797978628045a07"
	},
	["Bragok"] = {
		["Where would you like to fly to?"] = "8d5a94fecd48af8f93d9d75d365ea743"
	},
	["Captain Grayson"] = {
		["Do not be alarmed, $r.  I have long since passed from this land but I intend no harm to your kind.  I have witnessed too much death in my time.  My only wish now is for peace.  Perhaps you can help my cause."] = "cbcf8bb7275c408bc59b2e8ba9eade97"
	},
	["Kin'weelay"] = {
		["Hello!  The spirits say you here to aid my chief.  Say it loud, they do."] = "6f5ff1f2ed3e78c31865768b038c8f38"
	},
	["Fleet Master Firallon"] = {
		["Yarrr... ye best not be trifling with my time, matey!"] = "2e154a5ef4265eca328f1dcd11bf65d2"
	},
	["Tor'gan"] = {
		["Thanks to the Warchief, even here in the ruins of our former prison, some hope remains, and the Horde rises anew."] = "62f25048cff79799b91776151d213cfe"
	},
	["Master Gadrin"] = {
		["There is something you wish to discuss, $c... come, sit by me."] = "8fab4b98eabf03f2b411cfb45b3056eb"
	},
	["Onu"] = {
		["The wind whispers to those who listen...$B$BDo you hear it?"] = "f820d846d9f2d2ab96c712de2e94cfe3"
	},
	["Witch Doctor Jin'Zil"] = {
		["The spirits are restless!"] = "a2380d4bc1c690524a4e17f50282ac0d"
	},
	["Overlord Mok'Morokk"] = {
		["Overlord Mok'Morokk boss. You do what I say."] = "fd3356f459b3fb05b946d135bc3a7cb0"
	},
	["Atal'ai Exile"] = {
		["What do you ask of me?"] = "50a7d3d633d3c3c49b0644e320fb4902"
	},
	["Canaga Earthcaller"] = {
		["I welcome you back, $n."] = "a5262ee327e3456eeb1ea714309bb837"
	},
	["Jarkal Mossmeld"] = {
		["Whatcha need, $c?  I trust that you've come out to this wasteland for a reason other than idle chit chat."] = "94572dd474bd447b83639680504a2a33"
	},
	["Emberstrife"] = {
		["<Emberstrife acknowledges your presence.>"] = "09f8a420a66c59a6c64c90603e6a5931"
	},
	["Pamela Redpath"] = {
		["I never feel warm anymore..."] = "e69d85762a155abf2a9f3b4851885d3e"
	},
	["Tsunaman"] = {
		[""] = "44daa6e46b89afee785d1e91462375b9"
	},
	["Festival Flamekeeper"] = {
		["Greetings, $c. I am the Flamekeeper. During the Midsummer Fire Festival, it is my duty to keep this fire beside me burning brightly. It is an honor to be selected for such a task, I fill it gladly.$b$b How can I help you?"] = "6321a4fa08e15c753b95e23d7b1e8d8b"
	},
	["Vyrin Swiftwind"] = {
		["Get that head and it's sure to give Daryl a fright. Not that he doesn't deserve it, the bloody arrogant fool; but ha! I can't wait to see the look on his face when you show it to him. "] = "265ef365b8cfa1ad9d5e1abfa8942bf9",
		["Welcome to the Farstrider Lodge, Adventurer!"] = "fc39020f4117af0274a076d467bd78a6",
		["You're always welcome here, Adventurer. Thanks for the laugh, and don't worry about Daryl, he had one coming!"] = "3129c7dbe4203d9e80cadc827b7294c5"
	},
	["Alanndarian Nightsong"] = {
		["Hello $r, it is a pleasure to make your acquaintance."] = "064823250204d0a1850511a1215bc780",
		["Were you sent by the Cenarion Circle? We've quite the crisis in our hands regarding the wildlife."] = "1f8341c453a48c5d0b5332cc7ddb9848"
	},
	["Magtoor"] = {
		["We spent so much of our lives in fight, memories of peaceful times grow evermore distant."] = "790238194b6079e6e8da6abc22f18436"
	},
	["Captain Thalo'thas Brightsun"] = {
		["This had better be good…"] = "b8a13fef6cfe646d9e0faf2ab4f1beee"
	},
	["Itharius"] = {
		["The fact that you are here is a first step... a correct choice if you will, in aiding Ysera's Dragonflight.  You may be here for purely the lure of personal gain, or you may be here because you are morally compelled. Neither reason is important on its own, but both are in fact critical to this end: The agony that Eranikus endures is what rousted me from my Dream, and it is now my charge to see his torment ended. I now ask you to aid me in this quest. "] = "1d3f66d5cbb728af7e161664fbbc07e0",
		["The god that the Ata-lai trolls had brought forth is to blame for this. We destroyed the god's physical manifestation and sunk the temple but the god was so much stronger than even we had anticipated. Its seed of corruption ran deep twisting everything in its path.  Eranikus was charged to watch over the sunken temple to ensure that neither the simple Atal'ai nor their god would rise again. He was an unwitting victim of this corruption, and we in underestimating its potency. "] = "df3db7c1acf109114d5d4ff23483e059",
		["You know I do, mortal; I am abandoning a fair number of pretenses here, and I recommend you do the same.  You have come here clearly because you know that what you possess, garnered from your actions within the Sunken Temple of the Atal'ai, has brought you to me for a purpose. The purpose is to put my associate... my brother, to rest. He is trapped within a nightmare within the Dream itself. He cannot break free alone. "] = "5f6a24e8ee13a5093ae863ed0c47fe56",
		["I know who you are, adventurer; fate and forces beyond have brought you to me for a reason, and it is one I take no pleasure in being a part of. There are many decisions you will make in the coming times, and I hope you are wise enough to make the correct ones. Believe me, traveler, when I tell you this: there are correct choices."] = "0583c2b9bc239611140d461255dd1bab",
		["I give unto you cordial salutations. You've come far off the beaten path merely to speak to someone dwelling inside a cave. I trust there is a reason for your strange, yet not unforeseen visit here. Yes?"] = "475a658c53870fde6cd0cf536c955c77",
		["You are quite inquisitive, though such inquisitiveness belies a general lack of understanding. I say this because were you to have a definite purpose in being here, the question you ask would seem pointless. With that, I bid you good day."] = "279f3a3bd08eeb50a22f3f1c443fadc9"
	},
	["Bloodmage Drazial"] = {
		["The beasts of these blasted lands exhibit preternatural attributes, heretofore unseen in nature.  We have theorized that the energy which was released upon the opening of the Dark Portal, infused into their physical being and forced the creatures to evolve into their current forms.  Fearsome beasts they are, no doubt, but we also believe that they could prove to be quite useful in our studies.  Perhaps you would be interested in assisting us in the study of these beasts, <name>? "] = "0d6ae8d972689b778679b86969556759"
	},
	["Bloodmage Lynnore"] = {
		["While my brother, Drazial, focuses his analysis on the more physical nature of the beasts of the blasted lands, I tend to focus on the more cerebral and spiritual aspects of the wildlife.  It is true that the beasts exhibit extremely unusual strength, agility, and stamina, but some of them also possess great intelligence and regenerative abilities, untied to their physical being.  Perhaps you would be interested in helping advance my research, <race>? "] = "2d33f9f1b6a0d79420b2f60aac174920"
	},
	["Fallen Hero of the Horde"] = {
		["It's hard to imagine that so much death and despair could be confined to such a small area; yet beyond the swamp is a land plagued by chaos and destruction.$B$BWatch your step, adventurer. The Blasted Lands are the final resting place to far greater beings than you."] = "3df1e6bc0bb085364a05607f4fcd932b",
		["Would you believe that in my darkest hour, at the apex of my being, I failed.$B$BAs I fled from the wanton destruction of the forces that overwhelmed us, the only sounds I could hear were the screams of my soldiers and the rapid beat of my own heart.$B$BA short while later, I returned to the Blasted Lands in hopes of rescuing my men and restoring my honor. Instead I was captured and beaten until dead.$B$BWhat I found out during my inquisition and subsequent torture was horrifying."] = "7e860e6ffee6f60c2945a58e828890a1",
		["Thrall's Grasp they called us: Twenty of Thrall's most accomplished and honored soldiers.$B$BI had ordered the regiment to build an encampment here, on the border of the Blasted Lands, while we waited for our orders to arrive from Orgrimmar. Weeks passed without word from the warchief; the men grew restless.$B$BIt was a judgment call, $n. I was young and ambitious, afraid of nothing. The battalion would set forth into the Blasted Lands under my command.$B$BA decision I would later regret."] = "246b857180cfb8d95954fa06f7183c80",
		["My captors were cruel beyond measure, $n. They would alternate between Lieutenant Kirith and I, torturing one while the other watched. During a lull in the activity of an especially brutal day, Kirith told me what had happened to my men and a plan he had been formulating to free them from their masters.$B$BThey suffered a fate far worse than death, or even the pain Kirith and I  endured."] = "17112182a94dae91af72cf8bb58dde4b",
		["Regret. It is all I have now. One bad decision resulting in several horrible outcomes. If only I had waited for those orders. Maybe they would have detailed the horrors that awaited us in those cursed lands! Maybe they were to redirect us to another detail? Ultimately, it was my fault. All of it was my fault."] = "bde2d9c0c5ebfdc5d27951fa01622b41",
		["Neither you nor I could possibly imagine the pain an individual suffers when their soul is ripped from their body. They are not dead and by no means are they alive. Instead, they walk the land, servants of those that bind them to this world.$B$BLord Razelikh, demonic overlord of these lands, enslaved them all. Nine he took for his own, placing stones of binding near the Dark Portal. The remaining nine were divided up between his subordinates."] = "e80fa3ad4ec81953dd42b32b58f4bb3d",
		["The archmage Allistarj of the Shadowsworn was granted three. Lady Sevine, warlock of the Shadowsworn was also granted three. The remaining three were given to Grol the Destroyer, lord of the Dreadmaul ogres of these blasted lands.$B$BYou see, $n, without a soul, the body cannot be killed. The remnants of my men are now indestructible fighting units. Thankfully, they are bound in how far they can travel by the stones of binding."] = "7c2918df60afd41688a7500c519a965f",
		["They are exactly what you need to destroy in order to free the regiment! As I had told you earlier, Kirith had a plan.$B$BEach of the servants does have a weakness. Punish their physical form in proximity of their stones until they are near the state of disintegration. It is at that point, and that point alone, that the stones of binding are vulnerable to attack. You must hurry to destroy the stones, however, as once the enslaved regain their composure, they will be invulnerable to harm once more."] = "3a9fc293da7b2666f2755c04e234a703",
		["I wish it were true, $n, but it will take more than you alone to overcome the forces of Razelikh and his subordinates.$B$BGather a suitable group of adventurers and would-be heroes and free my men of their eternal torture! Eighteen stones you must shatter.$B$BFight hard and die with honor, $n."] = "5e971f209953fa012b86635a05f6932d"
	},
	["Lothos Riftwaker"] = {
		["The fabric of which our world is woven is most delicate. It merely takes some knowledge and the application of said knowledge to tear the fabric. It is thusly that rifts are born. "] = "b31018acd6dd56a681e6c8a148317ac6"
	},
	["Royal Historian Archesonus"] = {
		["Greetings, $n. Have you come to learn of the history of Ironforge?"] = "c953388b7de863c335ced6fcb4fac55f",
		["Notify me when you are ready to listen to the story."] = "adf38cda6fa6748990bab76d2b44d039",
		["Hundreds of years ago, the great city of Thaurissan stood proudly in a lush expanse of land that is now the dilapidated Burning Steppes.$B$BThaurissan was home to the nation of Dark Iron dwarves and at the time, in the midst of a civil war among the dwarven nation at large.$B$BYou see, that area of the world was at one point in time part of the Redridge Mountains - until the day that Thaurissan was consumed by a gigantic explosion. The city lay in ruin, the surrounding areas reduced to an ashy wasteland. "] = "d0574bdb32ceed44b19308184401ca58",
		["We do not know.$B$BThe Dark Irons that did survive made their way into the mountain and began rebuilding their city.$B$BFrom the ashes of Thaurissan then rose Blackrock Spire and the new Dark Iron nation. Additional fortifications were made within the Searing Gorge, in the area known as the Cauldron.$B$BStories of an ancient evil that controlled the kingdom of Dark Irons began to circulate. "] = "3fcf709a27150e930f5c92364ba9d425",
		["Recently, the Dark Irons have been seen on the surface world with greater regularity. Fortresses have been built in the Badlands. Massive exploratory forces have been sent into the depths of Uldaman in search of ancient lore. They have even invaded our own homeland, striking at our dam near the loch."] = "c58041c0e998cc37148ac9980716a3cb",
		["We need adventurers to assist us, $n. Will you help?"] = "a851590e6c0cd1d2105749d6e3f4f117"
	},
	["Stone Watcher of Norgannon"] = {
		["    The Plates of Uldum are discs synthesized by the Creators that allow access into the Uldum compound. These discs house and store specific data related to the Creators' activities here.     Physically, they are nearly identical in circumference to the disc set you currently possess. Their markings, however, are directly related to information on Uldum as opposed to the Uldaman complex."] = "bdeb6f17beec84ea2419b265d0f01542",
		["    Several sets of the Plates of Uldum have been synthesized by the Creators for their expressed use. The Creators control the distribution of said discs for all complexes on this world. As such, Azeroth has been rescheduled for visitation, and therefore future discs may enter circulation at that time.     Existing discs have been fully distributed to those parties with appropriate security clearance."] = "923aea4ecc5c471cbdbfcad3f60bac5a",
		["    The Creators use visitation as a means to reestablish control over seeded worlds when forces, both external and internal, upset the matrix dynamics associated with it. Such tactics are not to be taken lightly when executed by the Creators.     For additional information on this world's scheduled visitation, please consult the appropriate data repository that fields all Creator-related scheduling considerations."] = "643a70b976a08bd012e1e4dcd7b35caa",
		["    Uldum is a research facility for the Creators in their continuing efforts to enhance the biosphere of Azeroth. Specific information regarding their work as it relates to Uldum is restricted to those individuals who possess the Plates of Uldum in their disc sets.     Data repositories inside the Uldum complex have been programmed to address specific experiments and data compilations: please refer to them for detailed information."] = "283f5d07e750cf1d1b2c1935a1720489",
		["Salutations; I am a guardian of entry. Unless you have the Plates of Uldum already integrated with your disc set, I will not allow for entry into the Uldum compound."] = "746be7c7fa089602316fec9205684ca2"
	},
	["Gregan Brewspewer"] = {
		["I saw it with me own two eyes! The biggest Makura you ever seen, bigger than a mountain giant's fist it was, clawed its way right up to the side of one of them twin colossals. I dunno how  yeh plan on getting up there, but the beast's sure to have a load of treasure if you do."] = "70f6f21594bb5ffa512738ce61f39cb0"
	},
	["Mathredis Firestar"] = {
		["They are lost; Librams written by the elven masters. Scattered across the world when the Scourge was unleashed upon Quel'Thalas.  Now we search for these librams. Search to find the secrets they hold - to restore power once had.  I search for the ten written by Master Kariel Winthalus. Should you find a libram, allow me to absorb its magical properties and for you I shall craft an amalgamation of power... of course, all things come at some cost. You will find my cost to be high; but pay you shall. "] = "4d402d61207ac911dc90b6fc73d948c0"
	},
	["Niby the Almighty"] = {
		["Bow in my presence, insect! Surely you can feel the power I hold over you."] = "283fc5c382b274b565983a110dfbcccc",
		["So you have come to Niby to learn the secrets of calling down an infernal servant from the Nether.$B$BSilence! Niby knows all!$B$BNiby is not so quick to part with such knowledge. First, you must assist Niby with a very important task."] = "35284cfba5849c0b76c8dffde030b428",
		["There is a powerful infernal named Kroshius northeast of this camp. It is why Niby is here. Kroshius is a greater infernal - an infernal that has lasted longer than expected. You see, nub, an infernal crashes down into the earth with great intensity to serve its master but this intensity fades fast. Once the blazing flames have died down, the infernal crumbles."] = "1d846f3de3583986c12a82cbfed8b313",
		["Do not interrupt Niby, fool! I shall rend the flesh from your bones and use your skeletal remains as a coat rack. Now where was I? Oh yes, so, Kroshius lasted nearly ten times longer than any ordinary infernal. I am not sure why but I am confident that with enough study, I could find out.$B$BI need you to recover Kroshius' Infernal Core."] = "71cbe27cb3eb26c72fce94d8e5036a76",
		["If I am to teach you the secrets of summoning an infernal servant, you must destroy Kroshius and bring me the infernal core from his burning remains. This, however, is not as easy as it sounds. Kroshius has all but burned out completely. You must reignite his corpse and raise him from the rubble. To do this, however, you must gather some components from other demonic entities.$B$BMy imp, Impsy, shall set you on your way."] = "0f171e609c3286086cdc7254621214ab"
	},
	["Sanath Lim-yo"] = {
		["  There was a time when I could ask whatever I wished from those who sought out my master. But now, he takes pretty much anyone in as an apprentice and they can pass through his portals all they please.  It is upsetting to me, but I do not question his orders. I can only take enjoyment in making fun of the ridiculous clothes you wear or the pathetic look on your face. Even that bores me...  Even this rambling bores me! Go. Be gone. Share your depressing sense of style with someone else."] = "605194cd124cac4c029052e2c938ec84"
	},
	["Aurora Skycaller"] = {
		["Please, leave this place, <name>. You know nothing of what troubles us... "] = "94b220b5f547bf042cde77c1442a5f0b",
		["Leave me, <race>. You know not what troubles us. "] = "ea4370204169d5339623be8c2c719f4e",
		["My people, they are as shattered as the relic you seek to repair."] = "bafe0196edd4feb9e3c7cacd71d8c4f4",
		["Why have you come here, adventurer?"] = "e17d43bfe9f5a994e44ef88c040e449f"
	},
	["Tirion Fordring"] = {
		["Race does not dictate honor, $r. While you remain on my farmstead, I ask that you remember and respect this credo.$B$BI have known orcs who have been as honorable as the most noble of knights and humans who have been as vile as the most ruthless of Scourge.$B$BBut I shall not bore you with tales of my youth! There is much work to be done - if that is what you desire. "] = "da8d51ad6b190d0e4ebeee411858fb14",
		["Sit and listen to my story, $r."] = "9bbd45c8ec045ee83374773f963ec27c",
		["I must apologize for not being entirely truthful with you in regards to my identity. I had to be certain that you could be trusted - few people would have selflessly lent assistance to an old and forgotten hermit.$B$BYou have proven yourself as one of those people: A person of integrity and honor."] = "c140d7f6c311b75cf50828eb829cf9fd",
		["My son, Taelan, was only a child when I was found guilty of treason and banished from the Alliance to live a life in exile. I chose to remain here so that I could watch over him; to somehow insure that he would grow up an honorable man.$B$BAs I had hoped, he took my place as lord of Mardenholde; but in a cruel twist of fate, joined the ranks of the Scarlet Crusade. He is now their Highlord, $r."] = "9f1b29d378ef6d96e7efc0f960de367e",
		["Indeed. The Scarlet Crusade are an aberration of the Order of the Silver Hand.$B$BYou must believe me, $r; Taelan is a good man. He needs guidance. He needs to remember... remember what it is to be noble and honorable. I know that in his heart, he knows what he does is wrong. Will you help him? Will you help him remember?"] = "01d7a5fdbf10f6ad784bf833b5258593"
	},
	["Thrall"] = {
		["All members of the Horde are equal in my eyes, $n. We have all suffered many burdens, and if it were not for wisdom and honor, then we would be no better than the Scourge or my people while our blood was tainted by the demon Mannoroth.$B$BIt is your duty to aid the Horde and to defend our way of life. But it is also your duty to know when quarter and compassion should be given to friend and foe alike.$B$BUnderstand this well. This is the new Horde, not some demon-spawned army who lack freewill."] = "9fdeb82237b72e8801030487901e690f",
		["The Shattered Hand has been able to place spies throughout the upper citadel of Blackrock. Though the information gathering process has been slow, we have made discoveries that cannot be ignored."] = "acb7f455459071212f789dd2f7374d82",
		["It would appear as if the influence of the Black Dragonflight had extended beyond the borders of the Burning Steppes and into the kingdom of Stormwind itself! The usurper has since been unmasked and ousted."] = "656b974c364b6b98a0e3c251f8c80d6d",
		["Indeed. The brood mother of the Black Dragonflight had used illusion and trickery to disguise herself as a member of the royal court. Worse yet, she had assumed control of the current Highlord of Stormwind, Bolvar Fordragon.$B$BIt is no wonder that such foolish military decisions had been made. The movement of the Alliance forces as of late had left us scratching our heads. We now understand that the Black Flight was attempting to divide the empire - destroy it from within."] = "0dffdc856101982122f927ec598e0d13",
		["<Thrall laughs.>$B$BSo much to learn still, $r.$B$BYou are too young to remember the wars and bloodshed of ages past. Too young to remember the burden of the curse carried by our people.$B$BOur position with the Alliance right now is a tenuous one. Skirmishes and smaller battles do take place, but there is peace - something our people have not known for millennia. Would you give this up and plunge us into the maw of chaos again but against a new foe? One that will not rest until we are all destroyed?"] = "694b0c97e3b67e685f1271af1647e677",
		["No, $n, you did not. I do not fault you, however, as yours is a mind much like mine was as a youth: Impetuous, rebellious, and often without a single coherent thought! Traits I can no longer afford to express.$B$BEnough lamenting. $R, I have a task for you; one that you may not survive. "] = "5aec396019fcdfa270db2683b7040e77",
		["<Thrall laughs.>$B$BNoted... Now pay attention, $n. The Black Dragonflight brood mother, Onyxia, has been flushed out from her position of power in Stormwind. She has escaped, fleeing to her lair in Dustwallow Marsh.$B$BShe cannot be allowed to live in such close proximity to our capital cities. We must strike before being struck!$B$BI want her destroyed, $n. "] = "b241537b75e65a8257b769bec9de42b7"
	},
	["Grull Hawkwind"] = {
		["Be prepared. Today, we will teach the quilboar much regret, sorrow, and fear, in the name of our Greatmother."] = "dbfb4983c3aa0ad0ce41b36f61793ab8"
	},
	["Chief Hawkwind"] = {
		["Hail, adventurer; in my years I have seen many eager tauren who wish to prove their worth to the tribe. It should not be forgotten that eagerness is no substitute for wisdom and experience. "] = "e4a255f686a8ced1d214a1d6ea3f6c3b"
	},
	["Baine Bloodhoof"] = {
		["The land has been good to our people, adventurer. We must be thankful for our good fortune. "] = "1314d31d43533978dca8f85566ad89bd"
	},
	["Sergra Darkthorn"] = {
		["The land, the water and the sky are all as one. It is your eyes that deceive you with such separation. The Earthmother is all those things and more. "] = "2fc8ab7b6bf26752af58e7290451345e"
	},
	["Shadow Priest Allister"] = {
		["Information; with our scouts and agents, we control the flow of information in Lor-deron. Scourge movements, their holdings, all underneath our watchful eye…"] = "9fc8a3911c5cc84ffc4793c3e2d2dd93"
	},
	["Master Apothecary Faranell"] = {
		["The Royal Apothecary Society shall heed the Dark Lady's call to uncover the New Plague and drive Arthas and his heathen Scourge Army from the world; once and for all. "] = "af3cf41a11a8b9977b59e084be620216"
	},
	["Mankrik"] = {
		["What kind of a Horde are we if we refuse to deliver justice? The cowards all turned their backs on me in my time of need, adventurer. At the crossroads, they claimed I was blinded by my own rage, that I was acting rash and reckless… They did not see what I have seen; have never lost what I have lost. I will not rest until I have my vengeance. "] = "fd9d653d1850f9080e76c7f1d1bdd162"
	},
	["Jediga"] = {
		["    Greetings; I see you've come from Orgrimmar to aid us. I'm glad. I want to be out of this forsaken forest as quickly as possible. I'd much rather be spending my time in Orgrimmar with a good ale.      Although I cannot wait to hear how Belgrom talked you into coming out here."] = "3565c3249e95894b325e6bd0612f9ec7"
	},
	["Tog'thar"] = {
		["Marlghen; one of the jailors. He has the key to my bonds."] = "dc02b0bde6b71bc0a6600b60bb74c6f9"
	},
	["Apothecary Lydon"] = {
		["We are but so close to developing the New Plague that our Dark Lady desires with such fervor."] = "b0fb7d099f84ef48fe38ad143b5ea191"
	},
	["High Executor Darthalia"] = {
		["In order to serve the Dark Lady and Varimathras we need to advance the front on the Human Infestation."] = "981d973c642e05e6577ae07a20a77254"
	},
	["Huntsman Markhor"] = {
		["Zool-jin shall return one day; Mark my words. Until then, we all hold our positions and do what we can do keep the forest troll population intact.  With that said, as master huntsman of the Revantusk Village, it is my responsibility to ensure that the world around us is safe for habitation.  The beasts of this area must be kept in check.  Are you looking for work? "] = "afc833816c379395eda29f7412854b3d"
	},
	["Otho Moji'ko"] = {
		["I've got all the cooking supplies you'll ever need, mon!"] = "c7327c44d6426ff5c6df14952cdcd98e"
	},
	["Mystic Yayo'jin"] = {
		["Mystical goods and commodities is my business, stranger."] = "bb2054685b1a042e53a7a2362476274c"
	},
	["Katoom the Angler"] = {
		["Fishing is just so pleasant, mon. You know? I owe my state of bliss to my mentor, the greatest angler in the whole world - Nat Pagle. Have you heard of him, mon?$B$BIf you be looking for enlightenment, Nat Pagle be the one who gonna show you the way. "] = "3972c43d4381083fbd6f3734c680f4f3"
	},
	["Primal Torntusk"] = {
		["Welcome to Revantusk Village, stranger. I am Primal Torntusk, leader of the Revantusk trolls."] = "b92a5565a1763e2abf60f5aa437da0c0"
	},
	["Elder Torntusk"] = {
		["Get the key and unlock these chains! Hitah'ya the Keeper holds it... back of cave... "] = "927544d8493b455ed768889c4e29afa3"
	},
	["Mai'Lahii"] = {
		["I should find some hired help; I don't like sitting here all day selling fish supplies. I'd much rather go fishing, and then sell supplies."] = "6c9f3fe4497da2c378cdd9d41104d24e"
	},
	["Nazeer Bloodpike"] = {
		["We may not be in open war with the Alliance, but blood is still shed between us."] = "36b7a513c0f640991018d8fcdd4d51cd"
	},
	["Maywiki of Zuldazar"] = {
		["What you be expectin', mon?  Maywiki only be dealin' with the druids and shaman. "] = "4c9c1f39abc2dc7f2fb37629b74ab9e1",
		["    The Paragons of Power are remnants from the ancient Gurubashi Empire. We Zandalar seek them - not only are they of tremendous collectible value to us, but we believe that they also hold the strongest of mojo used by the old Empire.     Ya can expect to be findin' three kinds of Paragons in Zul'Gurub: coins, bijous, and primal items. Bring them to us in the quantities that we seek, and you'll be rewarded with some of the finest items we Zandalar have ever crafted.     Count on it, mon!"] = "a36968e803dedad78f63d051c1d7dbfc"
	},
	["Borgosh Corebender"] = {
		["Forgetting your Weaponsmithing skill is not something to do lightly. If you choose to abandon it, you will forget all recipes that require Weaponsmithing to create!"] = "2ddb423314ba39b2167fab34d90dcf23"
	},
	["Ironus Coldsteel"] = {
		["Forgetting your Weaponsmithing skill is not something to do lightly. If you choose to abandon it, you will forget all recipes that require Weaponsmithing to create!"] = "c9d8ec4a71226cc3bbe40a46f5bbef8d"
	},
	["Magatha Grimtotem"] = {
		["You must listen, young $c.  Listen to the whisperings in the darkness, for they offer guidance in these troubled times."] = "e10a9d93f61681ba04ed6a169b28b92a"
	},
	["Orcish Orphan"] = {
		["If you're a real hero of the Horde, then I wanna see you fight a dragon! Yeah!"] = "1a26b56451132874e074c6816e76b9ce",
		["If your glove is too big, does it still fit like a glove?"] = "c0a4092713913a877599c2b5e5bedb01",
		["When lightning strikes the ocean why don't all the fish die?"] = "60413895dc9093fad1cbf847d62bfc9c",
		["Would a fly without wings be called a walk?"] = "d47674404aaab3bfdd231fec684ea8b2",
		["Your armor looks scary. Are you scary too?"] = "22cb5a03d8bf21a8f314d56b4c572434",
		["What does 'zug zug' mean?"] = "f340c627fa1cb7a7c37814865822880e",
		["If a turtle doesn't have a shell, is he homeless or naked?"] = "06fb88f5bfdcd5b9c14027c4ef68e074",
		["I have a rock in my nose."] = "135996a505dbd4a97a010a90de5eb330"
	},
	["Cairne Bloodhoof"] = {
		["Ah, a young warrior to be no doubt!  I take it you are participating in Children's Week, yes?  It warms these weary bones to hear that you are setting the example by which others will be sure to follow.$B$BI'd be delighted to oblige you and the young lad.  Hrmm... what advice should I give to him?  Listen to the spirits, yes... maybe something about eating all of his vegetables too..."] = "b7a8229dca2676591932185ee439b12b"
	},
	["Highlord Demitrian"] = {
		["Look to this ravaged field and know the power that the elements hold, $r."] = "c249a2eaed40f813e602ee17f9452029",
		["<Demitrian falls to his knees.>$B$BYou have recovered my Master's eternal prison!$B$BOh long have I waited for this day and finally, it is realized.$B$BHe must be released!"] = "c7d0d5f0497c7bbd94f17ecb262de67c",
		["I know much, listen and be educated, $r."] = "7624b1b9032ec89ab17724443dfdadf7",
		["<Demitrian laughs.>$B$BYour reward is a quick and painful death, fool!"] = "c6c892dcc9a95f0b111608dfcf84c37b",
		["I hold the vessel of his rebirth. Should you be prepared to take on this task, you will be required to fortify the vessel and ultimately, break the hold of Ragnaros himself!"] = "0ba174f63cc2f24d23e0cfd845eb7767",
		["In the time before time, what the usurpers would later call the First Age of Creation, my master and his siblings ruled over this world. It was they, the Old Gods, who created all.$B$BAnd it was they who would ultimately be cast down by those that would call themselves Shapers. "] = "c09678227a9af6c89356887b10213442",
		["The vessel of rebirth must be fortified with elementium. I know of only one source of the mineral: the elemental planes, at the core of our world.$B$BThere is one, an Earthshaper, who may know more than I about the acquisition of such things. You must find this Earthshaper!"] = "df4e9cd871fca0c53d2e4b158280e34f",
		["Their manifest forms weak from eons of battle, imprisoned beneath the world - the world that they themselves created - the corruption of the Titan Shapers would permeate through the surface and befoul the Old Gods.$B$BIt was then and there that the brothers did turn. For five millennia a battle was fought at the core of this world. "] = "c3df5cd0dcec466f8c0f5df4b18f5778",
		["The corporeal form of Ragnaros must be destroyed. From the remnants, his essence shall emerge. In this weakened state, Ragnaros' grip on the prison of Thunderaan is loosed. The essence itself acting as a key..."] = "367f05e456b6a76006091647e119a824",
		["It was during the Elemental Sundering that the Firelord, Ragnaros, would seek to consume my Lord, Thunderaan, Prince of Air.$B$B<Demitrian bows his head, his face contorted in rage.>$B$BSpeak his name and I shall decorate this ravaged camp with your entrails. Be silent and listen. "] = "3c68b84890ff85616d98587fcb79722c",
		["It was the Lieutenants of Ragnaros, Geddon and Garr, who would perpetrate the betrayal against my Lord. Thunderaan was caught unaware."] = "95a34dbc84fe0dbe175240f3ab72667f",
		["The Firelord's advances were wholly unknown to Thunderaan. Before my Lord could react, Sulfuras, legendary hammer of Ragnaros, would strike an unmerciful blow. Thunderaan fell, utterly defeated.$B$BThe Firelord feasted upon the essence of my Lord, but was unable to consume him entirely."] = "e102fa0f9aa47c2f42746046e41a2b68",
		["What little remained of Thunderaan's essence was stored within a talisman of elemental binding. Ragnaros then shattered the talisman in two flawless pieces. The pieces assigned to his Lieutenants... "] = "7c45d7a2e7d8583c1a973293c5feecd4"
	},
	["Frankal Stonebridge"] = {
		["You're telling me! It's even stranger considering between Brann, Rutgar, me and the monkey, we know 38 different languages including a touch of Titan - both Vanir and Aesir.$B$BSo anyway, whatever she was click clacking about, it definitely wasn't with anyone 'present.' She then nodded and went on the offensive! Attacked us outright!"] = "86d25b257a6e22384810cb2de77de42a",
		["Listen $g sonny:missy;, I'll have you know that whatever attacked us was no priestess of nothin'! Her eyes were aglow with something evil and she was genuinely frothing at the mouth! She came in, did some kind of crazy scream that sent us all runnin' in separate directions then started flayin' our minds one by one. I'd be hearin' shadowy words in my head, watchin' the other's periodically black out here and there. It was madness! We would have been done for if not for the damned monkey."] = "0c9010e208fa0e5318f1df6b031376d3",
		["What's there to ask? He's a monkey you crazy fool. Anyhow, so yea, the monkey went into a frenzy after seein' ol' Brann flop into the sand face first. Nothin' the night elf could do was stopping Glibb here from poundin' on her noggin."] = "4419b499451d23fb555f4bbd5d1f3c98",
		["I'll tell you 'then what.' She went runnin' straight for the hive. And you know what's crazier? Not a single damned bug got in her way or tried to stop her. She ran through them all as if she'd been best friends with 'em for centuries."] = "c0ef1cc2e7bf63b3d68034c42fac68b9",
		["Yep."] = "bdd49ea534b3881187f934c773214283"
	},
	["Rutgar Glyphshaper"] = {
		["We took her to the Commander with hopes that the druids of the Circle could fix her up. Sure enough, they were able to wake her up. We figured our business with the Circle was done and we could get back to work.$B$BA few weeks passed and everything was going fine. Brann was still around back then so we had a bit of order in our work structure. Then one day, out of the blue, she appeared back at our camp. "] = "9e37db370c5a046827955e725e64bdd6",
		["Are you daft? Who else would I be talking about? Yes, the girl - Mistress Mar'alith. Anyhow, she was back and not in too good of a mood. That's when the demands started flowing. "] = "f4f1a740165dadb30985d1c5fa11c8d0",
		["She demanded that we immediately head back to Hive'Regal! Brann would have none of that sass. He told her that there's no way we would go back into those hives without an army backing us up. It had gotten far too dangerous. The number of those stinking insects seemed to have tripled from when we first ventured into 'em.$B$BThat's when Natalia lost it!"] = "dbc0e1601ec22d24527260ff9249b2e7",
		["What do you mean what do I mean? She went nutso! The girl went straight crazy on us. Now ordinarily I don't hit girls but after I recovered from the blackout, I was pretty damned angry. Brann, Rutgar, me and the monkey went positively orc on her! It's a miracle we were able to fend her off. She seemed almost possessed!"] = "9192ce03c16bdad9e3e38652c3d3ce23",
		["Who knows? Anyhow, that was the last I saw of her. Maybe Frankal can give you better information.$B$BNot to steer off topic here as I'm sure the work you're doing for the Commander is important, but we're onto something huge here. HUGE! Our requests to Ironforge for an army have so far fallen on deaf ears. Apparently we're stretched too thin in protecting the realm or some such nonsense. Once you take your report back to the Commander, come back down here with some friends. We need your help!"] = "79a7627417347a9a902c1c8ff3a006dd"
	},
	["Cenarion Scout Azenel"] = {
		["Don't get me wrong, I'd rather not be in a tunnel filled with silithid day in and day out, but if hiding here and watching these creatures' movements is going to help us win the war then I'll do it for as long as it takes. "] = "5b118283c8360420a7d1d12bee4c687a"
	},
	["Beaten Corpse"] = {
		["The body is that of a female orc warrior.$B$BIt is clear that she died in battle, probably against the quilboar in the area."] = "3b33513dae45313b3f3adfa0fe9a92e2",
		["You turn the body over and see the marks from blades and spells upon the deceased orc--her armor all but destroyed, her hair matted to her face.$B$BBased on Mankrik's description of her, there is no doubt in your mind that this was his wife.$B$BHe will be upset by the news, but you are sure he should know the truth."] = "234801d843bf8cf2c310d7552c3d58d3"
	},
	["Neeru Fireblade"] = {
		["Ah, one of our own. It is good to see our numbers are growing so rapidly that I can no longer keep track of the faces of our members.$B$BThat fool Thrall thinks I am working hard to cleanse the image of warlocks and prove we are his servants. Idiot! The Burning Legion will make ash of this entire world after it drains it completely."] = "b8b755fa02767f4b1ab4edb5fb08b0d4",
		["Naive fool. The Burning Blade IS the Shadow Council! There are many cults and organizations under the Council's rule, but all of them are just extensions of their will. I may lead the Burning Blade, but I am still just as much a pawn to the Council as you are to me!$B$BLook at the Searing Blade--most of them think they are becoming the next rising group of powerful warlocks that they will replace the Shadow Council."] = "9d30b90a514baebe7e41278776ffc316",
		["Haha! Save for their leaders--the satyr, Bazzalan, and the warlock Jergosh--yes, all of them. That is why I constantly send Thrall's worshippers at them. It gives Thrall the impression that I am weeding out the evil in the bowels of his great city. The victory is in reality two-fold: kill Thrall's faithful and test the strength of those in the Searing Blade to see if they are truly worthy of joining me."] = "928454d2578950fa6fb82aada645bbc0",
		["I will make it known to you. You are obviously already proving yourself in our ranks to become a lieutenant so quickly. Perhaps you can return to me later and I will have tasks for you. The council adores those skilled in the arcane, but servants of all kinds are always welcome, no matter their profession."] = "3ab46d5a9682d81751ca9dfa2e99a0bc"
	},
	["Blastmaster Emi Shortfuse"] = {
		["Thank the light you are here! I'd accept help from a two-headed ogre at this point.  The city has been overrun by troggs! The attempts to wipe them out resulted in mass contamination. But there is still hope.  Our scientists who evacuated to Ironforge are working on a cure for the fallout sickness. Meanwhile, if you can help me stop the trogg invasion, perhaps the city can be retaken. "] = "567cc64af8964f2881db6cdc97d5f0d3"
	},
	["Haleh"] = {
		["What is it you ask of the blue flight?"] = "24e41c11b4a2698629595a2f99adb6e1"
	},
	["Darkmoon Faire Carnie"] = {
		["Won't be long now until the Darkmoon Faire opens.  Come back later and check to see if we're done."] = "b215cd3da028d82a960135e448a6ee53",
		["The Darkmoon Faire is the greatest event on all of Azeroth!"] = "92dde6215159befb5d71c45e44a02e01",
		["That's right friend!  The Darkmoon Faire is going to be right here.  Just as soon as I unload those huge wagons, put up all the tents, erect the zoo and pour the drinks.  Make sure you come back!"] = "12cbc0805967e9e4955dcd17b15914aa",
		["Don't forget to buy refreshments and souvenirs!"] = "f38a13d098ee9c79bbcb43c4c858bcb2",
		["Faire's a coming!"] = "bfb0124c25fe8a2e586f74e67bf12992",
		["Having a good time?"] = "03257da534747347984ca400a40f41bf",
		["Can't you see I've got work to do here?"] = "ef7c961bff16d2d0edb2d70f3f0bcb4d",
		["Sure are a lot of litter bugs around here."] = "44702a43d3303538220841e64d6de9ef"
	},
	["Stormwind City Guard"] = {
		["Gryphons, eh? Never really cared for the beasts but to each their own.  You can find Dungar Longdrink on the rampart in the Trade District."] = "4f582465de2b067187f92f0d922d15d4",
		["Lookin' to take a gryphon ride, eh? Dungar keeps his birds up on the rampart in the Trade District. Just remember to hold on tight! "] = "e5def2bab2e9d79327e522c63082a253",
		["Ahhh, Stormwind Visitor's Center is what you are looking for then. It's the first building on the left as you walk through the front gates from the Valley of Heroes."] = "d572c4b660dcba4b1c3e5fdfd3a75209",
		["A child of nature are we? Then you need look no further then the moonwell in the Park."] = "6d841da53375ba316d440dea94dae55c",
		["Sounds like you want to talk to Maginor Dumas! You can usually find him in the Wizard's Sanctum in the Mage Quarter. Course, you never know when or where those magi will portal off to."] = "1a5607217c42e249fcf2eaab15c82390",
		["I would suggest looking in the Cathedral of Light in Cathedral Square."] = "0bb10f9d518ec6f9a49a8e117015139f",
		["Old Town is where you should go if you want to find rogues. It's in the northeast corner of Stormwind."] = "a60b41cd7fbd68701364ed21a87e783a",
		["Check around Old Town at the Barracks or the Pig and Whistle Tavern. If you go to the tavern, be sure to sample some of the fine brews. Puts the dwarven ales to shame, I tell ya."] = "9aa4dffc32f8c68b8b7e5378e6bd8c14",
		["Another entrepreneur, eh? Well, the Auction House can be found in the Trade District.  Not far from the bank. "] = "2203b98f9ab5f6b3cb1d0800dd547b98",
		["Stormwind Counting House is located by the front gates in the Trade District of Stormwind. And when you get tired of counting your money, be sure to stop by the Gilded Rose for a drink."] = "f33d9caac3e88c2b9e6a6653bdbfd2c3",
		["You've heard about the Tram have you?  What a ride that thing is!  You'll find it in the Dwarven District towards the back.  Oh, and be sure to keep your arms and legs inside the tram while the tram is in motion."] = "4aa83b66ad3865b319de5ebbbe94205a",
		["Ah, The Gilded Rose... with its soft down beds and warm baths... just thinking about that Inn makes me want to... ::yawn:: Lucky you if you're heading over there...  you will find it in the west side of the Trade District.   ...nice soft pillows, warm blankets.  ::yawn::"] = "853c9048ed5d8f7f4562f740d7f3ddf8",
		["Ahhh, you are looking for Dungar Longdrink. He has some of the fastest gryphons this side of Khaz Modan! You can find him up on the ramparts in the Trade District."] = "0b43a90fae2ed2caa803b45eb6ecaa3c",
		["Gonna make a guild, are ya? Good luck to ya then!  Talk to Aldwin Laughlin in the Stormwind Vistor's Center. It's in the Trade District right as you come in from the Valley of Heroes."] = "8931524e9776e979211dd2d9e1d1e791",
		["I don't know how they do it...  those mailboxes must be magic portals or something.  Why I see people gathered around the mailbox next to the bank all day pulling swords and shields and various armor all from that small box!"] = "3d4a5d010f4b025ce313dc59ce7a9248",
		["If you need to house your pet while you're training another, then you should talk to Jenova Stoneshield over in the Dwarven District."] = "c9fa371f66a71e040bab49c959864575",
		["Master Woo Ping has mastered nearly every weapon known to man.  He is especially deadly with his sword techniques.  He spends a good deal of time over in the Weller's Arsenal waiting on new shipments of weapons to arrive if you need some training."] = "d555dc1254045f51bbf19e931d2b0f13",
		["Well, well, moving up in the world are we? You're looking for the Champions' Hall, and you'll find it on the southeast end of Old Town. If you're an officer you can enter the hall, otherwise you can still speak to Officer Areyn standing outside. Good luck!"] = "c915e50c2da7eaec5c7676b3899685c8",
		["And I wish I could join you $n. Head over to Stormwind Keep. You'll find Thelman Slatefist in the King's audience chamber. He will aid you in getting to Alterac Valley."] = "c071d4ab2564c7910403d37fbd38d7b3",
		["It's admirable what The League of Arathor is attempting to do in Arathi Basin.  Too bad those undead abominations and their Horde friends are standing in the way.  Head over to Stormwind Keep.  Lady Hoteshem awaits you in the King's audience chamber.  She can help you to get to Arathi Basin."] = "5d1f1571064274e900efc4cd6ef54516",
		["The Silverwing Sentinels can use all the help they can get in their fight against the Warsong Outriders. $n, go to Stormwind Keep and speak with Elfarran if you wish to assist them."] = "e0134b25c5659386fd3c8672e36afd10",
		["The Park is where you want to go if you are looking for druid trainers. Theridan and Maldryn can usually be found by the moonwell in the center of the district."] = "d9cca3b03454c4b44c134d616a49b1fe",
		["A Hunter is it?  Well, then you will want to speak with Thorfin Stoneshield over in the Dwarven District.    Oh, and you be sure to tell him that if I step in his pet's business one more time, he's going to be training other hunters from behind bars in the Stockade!"] = "22dbbcba45661be1488074ba377c739d",
		["Oh, looking for some arcane enlightenment are you? No place better then then Wizard's Sanctum in the Mage Quarter."] = "79c4cc9ac31c1185d49727b027287e5e",
		["Laurena is the High Priestess of Stormwind. You can find her in the Catheral of Light in Cathedral Square."] = "61169ba433d9f7306d2c8a8d693912b8",
		["Bah, rogues have done nothing but make our job here in Stormwind harder. I wish I could drag both Osborne and Mathias both out of Old Town and right to the Stockade."] = "853c535698745211fa7100a33e9daa69",
		["Warlocks, eh.  Well, you didn't hear it from me, but I've heard rumors that those types gather at a bar called the Slaughtered Lamb in the Mage Quarter.  "] = "69e5d471a655ac26c65a7269c69cf5ca",
		["Looking for some training, eh? I could train you better then anyone in Stormwind but the guard prohibits it. I guess you will have to settle for one of those has beens hanging out around the Barracks or at the Pig and Whistle Tavern in Old Town."] = "4050be42aac8de33e55123ef227284cf",
		["Tucked away in the Mage Quarter, there is a little shop called Alchemy Needs.  You're bound to see all sort of strange shops on your way through the Mage Quarter, but if you stick to the outer rim you'll be sure to find it."] = "11a7abc342ad1e4347f45bb5b21adabd",
		["You mean you can't smell the smoke of the Dwarven forges from here?  Well, you will be looking for Therum Deepforge if you want to learn blacksmithing.  He's over in the Dwarven District which is just north of the Cathedral Square."] = "0f5940bc701bc82ab02b377067c2c25c",
		["There's a great cook who works at the Pig and Whistle Tavern in Old Town.  I've watched him use a knife when he cooks and just between you and me, I don't think he's always been a cook.  Don't get me wrong... if you still want to learn, he's the best we have."] = "5471deb7010888c073d5f22d9b4ed9b8",
		["Ah, you're looking for Lucan Cordell.  He runs a shop on the outside of the Magic Quarter on your way to the Stockade.  "] = "f2c06c08de4287fe3638a916d39a91bf",
		["Hey, that reminds me, I need to have my rocket boots repaired.  Word to the wise my friend, rocket boots and gryphons don't mix.    Oh, but you need directions...  just head on over to the Dwarven District, you'll find Lilliam Sparkspindle towards the back."] = "a67ce17e17e1424c84833b45059513cf",
		["No better place to learn First Aid than under the watchful eye of Shaina Fuller at the Cathedral of Light.    To get there, just look for the yellow rooftops, or the towering spire of the Cathedral itself which you can see from almost anywhere in the city."] = "9411d67e8da6d5534aea52c000cd44bc",
		["That bum Leland... all he does is sit out on the dock outside the Trade District and fish all day.  I sure hope he's good at it for all the time he spends fishing.  If you want to learn, why don't you go talk to him?"] = "8c2c580daf5e33c434eec0825423ec39",
		["There's nothing quite like communing with nature... or at least that's what the night elves tell me.  I'm not much for talking to flowers and trees, but I'm sure Tannysa could help you out.  She's over in the Mage Quarter outside of Alchemy Needs."] = "7e9b7f5fc9f686f59c8781eb5eb21ac5",
		["You're into leather, eh?  Sounds like you should talk to Simon Tanner over in Old Town.  He runs a shop there called the Protective Hide."] = "31eda895c7586a2baf66f2277be187bb",
		["Leave it to the dwarves to send a mining specialist from Ironforge to tell us how to mine.  How hard is it to take a pick and chip away at some rock?  Well, since he's here, he's probably the one you should see anyhow.  His name is Gelman and he resides over in the Dwarven District."] = "2d8c8b6fe3ff37bb2f7ce5464dccd1e5",
		["You know, I could run an orc through or slice up a troll.  I could even carve my initials in an ogre's flank, but I just can't stand to skin an animal.  Go figure, eh.    Well, if you have the stomach for it, then go see Maris Granger at the Protective Hide in Old Town."] = "f2de9c4eaf3b03caf79d3fb4f2970b49",
		["A tailor is it?  Well, if you hang out here long enough you'll eventually hear word of mouth about Georgio Bolero.  He's been setting the trends for some months now.  If you wish to learn from him, you can find him over in the Mage Quarter in the outer rim."] = "da857786e41c5749f23a21f9f1db6bf7",
		["What do you need directions to?"] = "57642ea9fd30985f4233529733e8c934",
		["It is located in the Trade District citizen.  It is nearly straight on from the entrance of Stormwind."] = "35690743f9fb7f836a46ef2e8dc98f1b",
		["The Bank of Stormwind is located in the Trade District just northwest of the city gates. Here, let me show you on your map."] = "f0ebdf3d4a7d6ae97726043262a2bb65",
		["You don't have the stomach for the gryphon ride, huh.  Well lucky for you, we have an alternative where you can keep your feet on the ground... more or less.  It's the gnomish mover of people, the Deeprun Tram.  Conveniently located in the back of the Dwarven District."] = "d6fd45468adcc381d016b0687da3dc71",
		["There are many establishments where you can get a drink in Stormwind, but only one will let you spend the night. Head over to the Gilded Rose in the Trade District. I've heard the cost of a room is reasonable and the sheets are clean. "] = "50350eb63f8d7c35916f6c7d6225ee40",
		["You can find the gryphon master on the northeast rampart overlooking the Valley of Heroes."] = "d73f4c07febf12d6258fb312d346139c",
		["You can find Aldwin Laughlin at the Stormwind Vistor's Center in the Trade District."] = "9d3457968f922ead0392f43c74292d4f",
		["There is a mailbox located conveniently right between the Stormwind Bank and The Gilded Rose Inn in the Trade District."] = "717bb0728027a3bbeec7df00843c80f7",
		["Jenova Stoneshield over in the Dwarven District is the one you're looking for.  She tends to hunters' pets while they seek training from her father."] = "55b603b8161ccc7d2806189e549de189",
		["Woo Ping's stamina is simply astounding.  Watching him practice his weapon techniques for hours on end, I felt sorry for the practice dummy afterward.  I can't think of anyone better suited to train you in armed combat."] = "6f12e63d28cd113b0102efd2daec5b54",
		["All of a sudden you're a 'Defender of the Alliance' are you?! Well, I suppose you'll be wanting to head to the Champions' Hall now. It's over in Old Town, but they won't let you in unless you're an officer, so you might just have to settle for talking to Officer Areyn outside. Move along now."] = "53a097d2baed416fbe139c9bf2c7f311",
		["Which battleground are you interested in?"] = "b6520e33f086305457ba706034aea691",
		["Which class trainer are you looking for?"] = "a7c5a8217d1b93e3dcae9cdddcb5ddcd",
		["Which profession trainer are you looking for?"] = "d2eb97a4c4ac24729619b4f0905c19f6",
		["Then it is Thelman Slatefist that you wish to speak to. You can find him in the presence of the King at Stormwind Keep."] = "48aa88279678c074f58ad9cd5eae26de",
		["In the King's audience chamber you will find the Lady Hoteshem.  She can assist you in getting to Arathi Basin where The League of Arathor is in need of assistance against The Defilers."] = "93fb88105be3a9ffa1f3d8c90ce3efe9",
		["Indeed, Silverwing Hold is in need of your assistance. Speak with Elfarran in the audience chamber at Stormwind Keep."] = "c63d092dd45ff45766e0a25b6eb10a6b",
		["Well, you can find Theridan or Maldryn by the moonwell in the Park.  Just head to the western area of Stormwind, north of the Mage District, but west of the Cathedral Square."] = "5db7f985944b4ad99c65924ba886a1ed",
		["Thorfin Stoneshield came to us all the way from Ironforge to bring us his expertise in hunting.  If you don't mind breathing the smoke filled air of the Dwarven District then you'll find him at his house in the northeast area of the district."] = "3ef435eda35e618631d367041bfa1f8d",
		["The magi congregate in the Wizard's Sanctum in the Mage Quarter. Quite a tower they have there. Makes our barracks look like peasant hovels."] = "a1692de2d434f5862d2fb4a3069715b8",
		["If you are looking to become a mighty paladin, there is no better teacher then Lord Grayson Shadowbreaker. He can be found in the Cathedral of Light in Cathedral Square."] = "6ca6c60b6e7e8b1c3d398983127da5da",
		["The Cathedral of Light in Cathedral Square is home to the priests of Stormwind. There you will find High Priestess Laurena."] = "7ac58db89bb076d913fa8b6e88e7b5a4",
		["You want to talk to Osborne then. No finer teacher of the stealth arts than him in Stormwind. Look for him over in Old Town."] = "ac76da20472f6731d0e09d3c7e2d44fe",
		["What? I don't know of any warlock trainers in Stormwind.   Although... There have been some sightings of demonic activity over by The Slaughtered Lamb in the Mage Quarter. I suppose you could check there."] = "464dbbc6631bf5f097815f1da7563e40",
		["Warriors can usually be found either at the Pig and Whistle Tavern or the Barracks in Old Town. Tell ya though, the tavern is probably a better place look."] = "364399238bc8747800bd71cba6b4f459",
		["If you need training in alchemy, there is only one place in Stormwind you need to go... Alchemy Needs. You can find it in the Mage Quarter along the outer rim of shops."] = "3ebfb20a8fc7d381b563c896e752d38c",
		["Therum Deepforge is the dwarf you want to talk to. One of the finest blacksmiths around if you ask me. You can find him in the heart of the Dwarven District."] = "8415ee34292037edd7c257463499e0a8",
		["If you are looking to become a great cook, venture over to the Pig and Whistle Tavern in Old Town and talk to Stephen Ryback. That man knows how to cook up a rack of ribs like no other.  Man... now you got me hungry for some of his famous ribs. Don't count on him teaching you that recipe though!"] = "940ebb5632baa5101ed0152c225ffc94",
		["Lucan Cordell has a small shop on the canal by the Stockade. I am sure he will be able to teach you the art of enchanting."] = "059531fd25127b4f166e22a961b32b69",
		["Stormwind's resident engineer trainer is an ingenious gnome by the name of Lilliam Sparkspindle. He can be found in the back of the Dwarven District."] = "1668c6cd4a17f59f859f9f0282d23b68",
		["The Cathedral of Light is the center of all the healing practices of Stormwind. There you can find Shaina Fuller to help you learn this craft."] = "ef27a9d7a618524ee5f1fef99eff2a06",
		["Nothing like spending a day down at Crystal Lake fishing. Arnold Leland is the man that taught me. You can usually find him out on the dock in the Canal District just fishing the day away.   Oh, and don't believe any of the stories he tells you about monsters in the canals either."] = "b253458ff664cd8721bcd14a5452db7e",
		["You can find Tannysa standing outside Alchemy Needs in the Mage Quarter."] = "554465032277d42e5b4e264012bba40e",
		["Want to learn leatherworking, eh? Simon Tanner would be able to teach you. He can be found in Old Town at the Protective Hide."] = "60bf817b5f86985ee290eaeab092c41b",
		["Gelman Stonehand would be the one to talk to. I think he has a house over in the Dwarven District but I can't remember exactly. I would check over there."] = "5a6bf8735521cd38585b33ed770d6c84",
		["You are gonna want to head over to Old Town and drop by the Protective Hide if you are lookin' to learn skinning."] = "bfe7e5307d68ffa9a8cadeac75b25bf8",
		["Duncan's Textiles employs one of the finest tailors in Stormwind, Georgio Bolero. Look for the shop over in the Mage Quarter."] = "83437eb17224b97387b2e8e7311e4f6a",
		["Seek out Catarina Stanford in the canals southwest of The Stockade."] = "7ab5a20f499a96eef4bebf8010e00816"
	},
	["Stormwind Guard"] = {
		["Oh, you must mean the Stormwind Counting House.  It's not far from the gates after you enter Stormwind."] = "daf7b63a0d5350749e96e969658a6484",
		["The gryphon master oversees the gryphon flights from within Stormwind.  If you're looking to take a ride, then that's where you should be headed."] = "322d412e11f94de49db845b0e7ad5288",
		["All that official business is handled up in Stormwind these days.  You could stop by the Stormwind Visitor's Center if you want to start a guild."] = "780d32602a291ba655733cd5b8a4b110",
		["The Lion's Pride Inn in Goldshire is as good as any inn you will find around these parts.  Drop in and let Innkeeper Farley make you feel at home."] = "b8340d1a6bc3c7c097e64a0df0796171",
		["Erma does all the caring for animals around here.  She's right outside the Lion's Pride Inn if you need to speak with her."] = "a85d21b68784916b3b52baad3ee908b4",
		["I don't know much about magic, but there's a mage named Zaldimar who is staying at the Lion's Pride Inn that could probably assist you."] = "3211beb18f70b93d777d9defd2e99e4b",
		["Brother Wilhelm often trains with Lyria Du Lac out in back of the smithy in Goldshire.  You could probably learn a thing or two about being a paladin from him."] = "920fe0be3d8c867ca00d9fad039523b5",
		["I bet Josetta would be more than happy to teach you some new spells.  She is probably up in her room at the Lion's Pride Inn."] = "bfdeaed42738e08b1d6ffe16db88725d",
		["I'd wager Keryn Sylvius knows the type you're looking for. The company Keryn keeps is less than honorable. She usually hangs out in the Lion's Pride Inn."] = "ed65c0996480594ae1441eeef8a3225c",
		["A warlock?  Well, if I was a warlock, I would probably be in the darkest place around here... which would be the Lion's Pride Inn basement.  That's where you should look first."] = "da08abad558e5c353fc8794469bc8867",
		["Lyria's the one you should talk to if you need some training.  She can usually be found out behind the smithy waiting for some armor or weapon to be finished."] = "0f5784cca5f65a01d3ef2331966ea151",
		["There is an alchemist that lives up in the hills between Northshire and Stormwind that might be of some help.  Why don't you go pay him a visit?"] = "97b6dd098ceecdddf4adf3344765304d",
		["You must be looking for Smith Argus.  He's usually overseeing the forge in Goldshire if you need some training."] = "2705f227bdc37b76d692f636049895e1",
		["Why don't you try looking in the Lion's Pride Inn?  The cook there might be able to teach you a few good recipes."] = "1bf067e772343bec2761f796c6517884",
		["Hmmm... only enchanters I know of around here work out of Stormwind.  Why don't you ask one of the guards up in Stormwind?"] = "0ab339b829d7c0aee3b924eaf8baea3c",
		["There is bound to be a gnome in Stormwind that can teach you the profession.  I'm sure one of the Stormwind Guards could point you in the right direction."] = "e3bac0fe9ab7a06b6308cbbe4d74383a",
		["Michelle Belle's bedside manner is remarkable!  While she might not be able to teach you that, she surely could teach you some proper First Aid.  She currently resides in the Lion's Pride Inn."] = "7ca5170ee53a2b3aab8bf205bb97ada9",
		["Lee's caught some pretty odd things up at Crystal Lake.  He told me a story about this weird mask he fished up some months ago.  If you ask me, I think he just had one too many at the Lion's Pride that night."] = "bd0a08224e837046a38a4c6869e12611",
		["There's an herbalist that lives in the hills east of Stormwind with our alchemist. Quite the handy pairing don't you think?"] = "ac0d69d8bbf45159c50a2776d16b9a23",
		["Adele Fielder has made a name for herself as a leatherworker around Elwynn.  You can find her working out of her home up by Crystal Lake."] = "2707dc30e761a8c80ed9f379d04ed93b",
		["I think you'll have better luck looking in Stormwind.  Ask a guard up there and they'll point you in the right direction."] = "e56fbba3aaacea08d9dfa03d94edd4be",
		["There's an excellent skinner that lives up in the house by Crystal Lake.  She's bound to be able to show you how to get started in the skinner's profession."] = "d786633e619a5e7a1cd0b9d78d196b18",
		["You want to learn to be a tailor?  Hmmm... I believe there's a tailor over in the Eastvale Logging Camp that may be able to get you started.  "] = "d9a74da724b395addae1224cf97d7de1",
		["What are you looking for?"] = "32804d7b61e20c8a7dbe63e37a5d93b6",
		["A bank?  Well, the closest bank around here is The Stormwind Counting House.  It's just up the road in Stormwind not far from the gates."] = "c780522afd903d84a4541785f1f886a6",
		["Well there's a gryphon master up in Stormwind if you need to fly somewhere.  You should be able to see the gryphons landing on your right as you walk through the Valley of Heroes."] = "dae98831f64ff91824f3aa63547cabc9",
		["I believe Aldwin Laughlin is still the resident Guild Master of Stormwind.  Look for his residence on your left as you pass the inner gate of Stormwind."] = "fa928016f4e4a55bb62fe83b79ff09b9",
		["Look no further than the Lion's Pride Inn in Goldshire.  With a wide selection of ales and soft down beds you, couldn't ask for a better place to rest."] = "8b6019594884e1e8e6eafc0d56532554",
		["Good ol' Erma, she's been taking care of the local animals for years now.  I'm sure she'd be happy to take care of any you'd like to put up.  She can be found right outside of the Lion's Pride Inn."] = "ed031f37540fc56924142fa781b75416",
		["There are quite a few trainers available in Elwynn.  Which one are you looking for?"] = "ba3de9eac20a4ca4a70f0602dbe6f71d",
		["I know of a few people around here that practice a profession or two.  What profession do you have in mind?"] = "704ab8d481693da0da582ff10d2eb0f0",
		["Druids?  I haven't seen any druids around here.  Although there is a district in Stormwind that the night elves have made their own."] = "26bc523a99e2f2c178ae59ab226615f6",
		["I've heard that there's a dwarf in Stormwind who has achieved some fame for his hunting skill.  Maybe you should go see if he could help you."] = "353d95e78c996f1c11a51888d4ff807f",
		["Zaldimar could probably teach you some new spells.  He has recently taken a liking to staying at the Lion's Pride Inn, you might want to check one of the rooms and see if he's in."] = "09ab0c428fc525ab626fa1290d8a5364",
		["You can usually find Brother Wilhelm in back of the smithy trading stories with Lyria.  He's always up for teaching fellow paladins new skills."] = "4b5c279fa74e7260eedebb0b4d2d5a1f",
		["Josetta has been a blessing to this town with her aid of the local guards.  If you seek her for training in the ways of a priest, you can find her in the Lion's Pride Inn."] = "f6b6c706c13bd579e13a28aa896caaca",
		["A rogue?  Hmmm... well, I've heard that Keryn Sylvius hangs around those shady types.  You might want to talk to her and see what you can learn."] = "828b020a2f436725fa7dfb6370eb384e",
		["Oh... one of those types.  Well, Maximillian is the only one around here that knows about the dark arts.  You can probably find him in the dark of the Lion's Pride Inn basement."] = "be3cc6ffe95cff8063928bb620c64e0e",
		["Few around here are as skilled with a blade as Lyria Du Lac.  Check for her out behind the smithy and see if she's in the mood to teach you something new."] = "8ea1111b274257b0355b719221599666",
		["That hermit Mallory is known to concoct some potions for the local townsfolk on occasion.  He has a cottage in the hills between Stormwind and Northshire."] = "86bbb01c13a664888c2dc1216e30d906",
		["Argus is the resident blacksmith of Goldshire.  I'm sure he could teach you the Blacksmith's profession."] = "ee91548caac2341a768beb574821f6d4",
		["Tomas may not be the best cook around, but he has a few dishes that hit the spot.  He's currently working in the Lion's Pride Inn if you'd like to learn the profession."] = "7adbe098da190fe506349b03af9e0495",
		["Nope, don't think there are any Enchanters here in Elwynn Forest.  There's a guy named Lucan who runs a shop up in Stormwind though.  You could check with him and see if he will train you."] = "29ddc9047ad11dd47b6beb2a40335833",
		["I usually leave that sort of thing to the gnomes.  If you want to take up the profession, I'm sure you could find some gnomes hanging out in Stormwind that would train you."] = "1dfb9039116d77b43ba09a688542c417",
		["I had a bad encounter with some of the Defias around here recently, but Michelle Belle fixed me up pretty well.  Check with her in the Lion's Pride Inn and see if she'll teach you."] = "a3d0880130ff5c556ecfe1a7f24f2110",
		["Lee Brown spends the whole day fishing up by Crystal Lake.  He's probably got some stories to tell and some tips he could teach you."] = "f516fa631a5eb9d53bb8348ab9e6bfd3",
		["Ms. Pomeroy gathers herbs for an Alchemist who lives up in the hills between Northshire and Stormwind.  Check for her at his cottage and see if she'll show you the profession."] = "8e76ce698845fda25b670eef34cbbd60",
		["Over by Crystal Lake there lives a lady named Adele Fielder.  She makes patches for the local guards with the extra leather she gets from the local skinner, Helene.  She would probably be the one to see if you're interested in learning the profession."] = "d3779e595efbbe3db4edf77eb3345def",
		["You best head up to Stormwind in the Dwarven District if you want to learn to mine.  Surely one of the dwarves there can teach you the profession."] = "87df3f11cbe0e4714738f37e47f4a011",
		["Helene Peltskinner has had years of experience skinning animals for Adele Fielder to make leather items.  You can find Helene in her house by Crystal Lake."] = "32da09ec0b46538d84f88d5fda3b7f3b",
		["Eldrin is the only one in Elwynn Forest that I would call a tailor.  You can find him at the Eastvale Lumber Camp if you're interested in learning the profession."] = "a36c907c90f1fc1fedfc23b076bc80a5"
	},
	["Stormpike Emissary"] = {
		["I'm afraid ye would not survive long in Alterac Valley, $c.  Come back and see us when you have a few more seasons under your belt."] = "f0dd42ea230ae80cf2a6a61d2e79aac5",
		["$n, the Stormpike Guard is in need of your aid in the battle against the Frostwolf Clan in Alterac Valley, now more than ever.  The opportunities for honor and repute are greater than ever as well! Will you join the battle?"] = "652b981993757876fc31ffb1c317b7e2"
	},
	["Ironforge Mountaineer"] = {
		["The Vault in Ironforge is the closest bank ye'll find in these parts."] = "0a458a8ce29f14328fcabdfd47465864",
		["The closest gryphon master is located up in Ironforge near The Great Forge itself.  Ye'll need to head to Ironforge if ye want to travel by gryphon."] = "6305fe6a707e427afab2f360b1207c14",
		["If ye need to get yer hands on some guild creation papers ye'll have to head up to Ironforge and visit the Ironforge Visitor's Center."] = "df16ab95e00ffb92b3fed9ef52d44b97",
		["Oooh, an Inn is it?  Well, ye just can't beat the Thunderbrew Distillery.  Rest if ye must, but be sure to have an ale or two while ye're there."] = "faccba89ef46051a5379645c564e3839",
		["Shelby Stoneflint houses a good deal of pets for the local hunters.  She can be found over by the Thunderbrew Distillery if ye need her to look after a pet."] = "0c655b7e4b51016d75c260e3814778a6",
		["If ye ask me, I think Grif spends a little too much time with the animals.  Still, nobody else knows the hunter's path quite like he does.  Look for him outside the smithy in Kharanos."] = "e065e6ffbd85c69cf4065d6e6b66f353",
		["Ye sure ye don't want to learn to be a warrior?  Well, it's yer hide on the battlefield.  If ye really want to learn to waggle yer finger, ye best talk to Magis Sparkmantle in the Thunderbrew Distillery."] = "7a06bc28fb12ba20a5675e5411b6fe9b",
		["Ye need some training?  Well, Azar Stronghammer is always up for showing the younger paladins a thing or two.  Why don't ye go see him in the Thunderbrew Distillery."] = "11995b9db35dcc041a69901ec848f69f",
		["Ye'll surely find Maxan Anvol tossin' back a few in the Thunderbrew Distillery.  Why don't ye go have yerself a pint and see if he'll teach ye something new."] = "715708ba36f18b5a3fbfb8686883db9e",
		["Ye looking for Hogral?  Well did ye check the tavern?  Och!  If yer looking for a rogue, and a dwarf one at that, ye should start in the Inn!  Go have a look already."] = "899fb8890366bc8523184f4390958a8a",
		["That kind of magic is just bad news, I tell ye.  I don't know why that Grimrizz has been allowed to set up outside the Thunderbrew Distillery of all places!  You stay away from him, you here!"] = "463502c56847ed7243d50dd9d7dfe996",
		["That Granis Swiftaxe could drink a fish under the table and yet his axe still swings true.  However, if yer looking for training, ye best catch him while ye can understand him."] = "b3eb25da18983fdf212771948dd2ead9",
		["I hear there's a shop up in Ironforge run by the gnomes that specializes in alchemy.  You should go have a look."] = "7001a21e963d74424808d69f17d668f5",
		["Ye can probably hear Tognus beating away on the anvil when yer in Kharanos.  Although, if ye haven't cleared the wax out of yer ears recently, then why don't ye just have a look in the smithy."] = "2e06426e30248977c8c20eb4332316c6",
		["Gremlock doesn't always have the best of luck with cooking, but he does have some tasty recipies worth learning.  Go chat him up in the Thunderbrew Distillery and see what he'll teach ye."] = "15ad84e66e4c58eea9cd9c0ed333b1f5",
		["Ye should take a look in Ironforge if ye have yer mind set on enchanting.  I think I saw a shop over by the gryphon master last time I was up there."] = "4109a0c5207a8b28fc00626b2e4222c3",
		["With all the screws that Bronk has been tightening, I think he's let a few of his own go if ye get me.  All the same he's still got a good head for engineering the darndest devices.  Ye should go pay him a visit over at Steelgrill's Depot."] = "ba9d6c2edc06e3ac18095540f49eded4",
		["Good ol' Thamner bandaged me up just the other day when I had a run in with a nasty trogg.  I'm good as new I tell ye!  I'm sure Thamner would be happy to show ye how to make a good bandage."] = "d31bc075c7dd96f30d85a96af073b884",
		["Only a few spots to get any fishing done around here.  Paxton knows them all and probably a few he won't tell ya about.  Why don't ye go over to Iceflow Lake and see what he will tell ya."] = "bfa3e99f5447c0613e58f162697277c8",
		["Nope, nobody who can teach ye herbalism out here.  I think ye'll have better luck in Ironforge though."] = "cab6e4ab27cf26be06df311db8ddc605",
		["Ironforge is going to be your best bet for leatherworkers.  If memory servers, there's a shop by The Great Forge that should meet yer needs."] = "19739972cca12dced26e5d93759ddab1",
		["A miner?  Ye don't need to ask if $glad : lass;, only where!  Yarr is who yer looking for, and I think ye can find him hiding out over in Steelgrill's Depot."] = "51e9e220aa1363fc4467d6474936feec",
		["The skinners usually take all their hides into Ironforge to dry out.  Why don't you head there and see if you can find one to train ye?"] = "ec0c07dcf4ff205521d2f5d0a1068949",
		["Well, ye won't have much luck with finding a tailor out here.  Ironforge is home to a quite a few talented tailors though.  Why don't ye go ask a guard there."] = "4b0a2e9278f03926eef7d0759b777510",
		["What do ye need directions to?"] = "d388655d9228134e7b31d1853f043c46",
		["The nearest bank ye'll find is The Vault in Ironforge, $glad : lass;. "] = "08c9ceafdad651bbbebbd3cb6b0da276",
		["Ye won't find a gryphon master just anywhere around Dun Morogh, $glad : lass;.  Ye're going to have to go to Ironforge if ye want to take a gryphon somewhere."] = "d0c05565ac77b541571d995b15b938ac",
		["All those official types reside in Ironforge.  Ye'll be wanting to check out the Ironforge Visitor's Center for guild creation papers."] = "22cf5f4470c34fdfceb62617022d8818",
		["The Thunderbrews run a fine Inn in Kharanos which bears their name.  Stop in for a pint and a bit of rest."] = "aab9b5fec69dbc10d53c8cad83e75885",
		["Well $glad : lass;, ye can find Shelby Stoneflint right outside the Thunderbrew Distillery in Kharanos.  She'll take good care of any pets ye might have."] = "1a2d71850eb88001be897a78dd054b56",
		["Which class trainer might ye be looking for?"] = "9b595586ad3950bc13ea91b62909e02a",
		["Which profession trainer would ye be looking for?"] = "d749a37c4ce4aff92ff3d1043c365314",
		["There's only one hunter around here I would have ye talk to, and that would be Grif Wildheart.  Ye'll find him standing just outside the smithy in Kharanos."] = "5c5fe1d86ad4b031fa84cfd353313a03",
		["There's a mage at the Thunderbrew Distillery who might be able to teach you some new spells.  I believe his name is Magis Sparkmantle."] = "e1b53b46c35628bcdedb2790d26f015f",
		["Och... a paladin?  Well $glad : lass;, ye're in luck!  Azar Stronghammer is back from training and is currently staying at the Thunderbrew Distillery in Kharanos."] = "033b8bdb60295b45c231207cd9543a0c",
		["Oh, a priest is it?  Well good ol' Maxan is sure to be found having a drink in the Thunderbrew Distillery if ye need a bit of training."] = "fdf9faecf793a21b32e39022a05eb4c8",
		["Well then, it seems we're both looking for Hogral Bakkan.  He's a dwarf to be sure, so sooner or later he'll be heading for the Thunderbrew Distillery for an ale -- he might even be there now."] = "e68bada53f5fa97995506dff73ad5ed0",
		["Warlocks... I don't care for their lot.  Like that Grimrizz who's set up shop outside the Thunderbrew Distillery. The ale will probably go flat there because of him!  Warlocks... bah!"] = "92d4459148dbbf362eaa5bb606cfca2b",
		["Och!  Now ye're talkin'!  I bet Granis Swiftaxe could show ye a thing or two about swinging steel.  He's over in the Thunderbrew Distillery in Kharanos at the moment."] = "edb27f0d96c3518284636aa70e0e5090",
		["Nope, no alchemists out here in Dun Morogh.  Ye best take a look in Ironforge for them... try the gnomes in Tinker Town."] = "2a3641e85aeb84f1ade37c52f41f4389",
		["Och!  Now that's a skill worth knowing.  Tognus beats the anvil with a fury ye don't see often.  Why don't ye go talk him up and see what he can teach ye?"] = "d4027d81c3fda31335fb60590d1580ff",
		["A Thunderbrew ale and a bit of Gremlock's cooking makes for a nice meal indeed.  Ye really should hit him up for some training if ye want to be a cook."] = "041936041e8c95901a54a5af104934a9",
		["There aren't any enchanters out here in Dun Morogh that I know of.  Ye're going to have to visit Ironforge if ye want to learn the enchanter's profession."] = "02c74a6a6a8473c04a7871ada5ef68ef",
		["Ye should check over at Steelgrill's Depot for Bronk.  When he's not tinkering with some odd device, he's usually chatting up the pilots about their steam tanks."] = "6827d7fa9354fe5b3d5ee5e4ec994c05",
		["First Aid may not make up for a priest's healing, but it's handy in a pinch.  I recommend ye go talk to Thamner in the Thunderbrew Distillery and learn what ye can."] = "97ef7fee53ac4b1676b6521925e5daa4",
		["Not much fishing to be had around here, but what little there is to be had is Paxton's ye can be sure.  Ye can find him fishing out on Iceflow Lake."] = "63b417fb72c82246bb2fb6d436430390",
		["Amazing to see little flowers persist in the cold of Dun Morogh...  but ye won't find any herbalists out here.  Ye'll have to go to Ironforge to get some training in that profession."] = "fb81348f1025aa16ca00e034981a4072",
		["If ye're looking to learn the profession of leatherworking, ye're gonna need to travel to Ironforge.  I hear there's a nice shop near the Great Forge where ye can learn the profession."] = "a22f46b9e130e7ea7bbc0cdcb720369d",
		["Surely ye didn't think ye would find a town without a resident miner about, did ye?  Yarr can usually be found over at Steelgrill's Depot just outside of Kharanos."] = "ee1de3a15b90702726734a7d600b5af6",
		["Ye won't find any skinners out in here Dun Morogh $glad : lass;, they're mostly to be found in Ironforge if ye're looking to be trained."] = "092466019a99f26ac94b02b85f65c7f1",
		["Ah, Stonebrow doesn't leave Ironforge much these days so if ye're looking to learn the tailor's profession ye'll have to go to see him up in Ironforge."] = "575ae34b59f3449de7632556741f13ea"
	},
	["Mounted Ironforge Mountaineer"] = {
		["The bank?  Oh, ye mean The Vault!  No safer place to store yer valuables than The Vault. Ye'll find it just northeast of the entrance to Ironforge. "] = "170f0ad20d1e765b36ca698763505953",
		["Oh, the tram, the tram...  everyone wants to ride the tram.  What happened to the good ol' days of flying on the back of a gryphon, gripping the saddle for dear life as you flew up high in the sky above?    Bah!  You go take the tram then... it's over in Tinker Town with the rest of the gnomish contraptions."] = "d362305393cadd0c5bf1df5a675f5734",
		["Ah, nothing quite like a ride on a gryphon, is there?  The night elves can keep those hippo's of theirs, just give me a gryphon and the wind in me hair!    Well now, I won't keep ye any longer, just head over to Gryth Thurden on the east side of The Great Forge and he'll get ye on yer way."] = "19cacf4a57ca724462595452a90fb92b",
		["Well now, ye'll need papers to form a guild, and Jondor Steelbrow can help you get started with the process.  He can be found over at the Ironforge Visitor's Center when yer ready to get started."] = "d4dab71cc4778ca4c75a996321562dfd",
		["If yer of need of an Inn, The Stonefire Inn is where ye should be.  Ye'll find it just to the left of the entrance to Ironforge if ye be coming, or to the right if ye be going.  $B$BOh, and if yer going that way, then tell them to have a tankard ready for me."] = "3b11014c4f30759fde4d03d8ab7cea9b",
		["Bah!  Mailboxes...  all I get is junk mail lately!    Increase the size of this... decrease the size of that... act now for your free Sword of Dragonslaying.  I have to change my mailbox number every other month!    Well, ye can't say I didn't warn ye.  If you're looking for the mailbox it's just outside the Stonefire Tavern."] = "eb0c660377baacacb4351050b36a5825",
		["Over in the Hall of Arms you can find our resident stable master, Ulbrek Firehand.  He'll make sure any pets ye have are well fed and rightly cared for."] = "c0f4624eae052dcc4002dc0fa7fad6e5",
		["Yer looking to learn how to use a new weapon are ye?  Well, ye should be talking to Bixi or Buliwyf over at the Timberline Arms weapon shop then $glad : lass;.  They know their weapons from axes to... uh... zweihanders."] = "b896dbfc244d0ba3589524b64b6d6f7e",
		["Ah, Alterac Valley, I have fine memories I tell ya.  <sigh>  Well, I cannot join ya, but do me proud just the same!  To get there you'll be wanting to speak with Glordrum Steelbeard at the Hall of Arms here in Ironforge."] = "1b10f42f5965aec4e7cc4f206375e491",
		["The League of Arathor is trying to reclaim their ancestral holdings in Arathi Basin from the Forsaken.  If you would aid them $n speak to Donal Osgood in the Hall of Arms."] = "a2e000f295e3d59b7ef4996aed73a8c1",
		["Any chance to fight against the Horde, especially orcs, is a good time if you ask me. You'll find plenty of battle in Warsong Gulch, that you will. Head on over to the Hall of Arms and speak with Lylandris. She'll set you on your way."] = "ddbf8e79322e260cb314ffc1e84ebfcd",
		["Do ye have the potential to be a skilled hunter?  Well $gladdie : lassie;, only time will tell.  Just don't ye go shooting at apples atop peoples' heads till ye've spoken with Regnus o'er in the Hall of Arms."] = "365c5ea3867380d03740089228c8c1cb",
		["Well ye'd be sure to find some training in the magical arts over in the Hall of Mysteries, north of the gates of Ironforge.  Juli Stormkettle can always be found there with her nose in a book."] = "00a67b0e864da594141c54d4a5c48d1a",
		["Ah, good ol' Brandur Ironhammer.  There's no doubt he'll provide ye with the guidance ye seek, $glad : lass;.  Ye'll find him in the Hall of Mysteries north of the gates of Ironforge."] = "3f5ccf01119b2a73606f1e2715ec44ed",
		["Ah, nothing better than a priest to cure what ails ye.  Of course a nice tall pint cures a lot of what ails ye too, but I don't think Braenna Flintcrag teaches brewing.  I guess ye'll have to settle for some priest training over in the Hall of Mysteries instead."] = "d52e9758fa97a7a97c39b3d2ae249942",
		["All the roguish types hang out in The Forlorn Cavern, north of the gates of Ironforge.  I'd wager ye'll find Fenthwick there, no doubt counting the coin of another cut purse.  I'll catch him one of these days!    In the meantime I'll have my eye on you as well, $glad : lass;."] = "37de5a8c1f7a3ed3669ddb81ddde1262",
		["A warlock, eh...  Well, if you've got a mind to be doing that sort of thing around here then ye best keep yer demons on a leash $gboyo : girlie;.  I don't like demons, but I love putting mah axe to them.  Ye get me?    Now you just leave me be and go get lost in The Forlorn Cavern.  That's where you'll find that warlock, Thistleheart."] = "525b23eb329f7993049b9999eaa1b82a",
		["Kelstrum is a loudmouth and a braggart... and if that weren't enough he's also one of the most skilled warriors ye'll ever meet!    I tell ye, if ye're looking to be trained in the ways of a warrior, that's who ye should be talking to.  I'm sure he can be found over in the Hall of Arms east of the Gates of Ironforge."] = "9d9a9bf0606d197b4333fc83c69a766c",
		["Yer looking for an Alchemy trainer are ye?  Just came from there, I did.  Ye'll find Ms. Berryfizz over in Tinker Town where the gnomes gather.    ::sigh:: ...why o' why didn't I take the blue potion."] = "ec2ad9612a5d6036b56365c1fe8493b8",
		["Are ye really askin' me where the Blacksmith is?  Have ye not heard of The Great Forge!?  All our best blacksmiths gather there to craft their weapons and armor!    It's dead smack in the middle of Ironforge, and that's where you'll find one of our most brilliant blacksmiths, Bengus Deepforge.  "] = "a1bba56500683dbea7f4436b36a07546",
		["Och!  That Daryl Riknussun is a brilliant cook!  He makes a chilli so hot ye could temper steel with it!  I don't think he'll teach ye the recipe, but he'll certainly help ye to become a good cook.  Ye'll find him at the Bronze Kettle o'er on the northeastern side of The Great Forge."] = "dc2a1da34f78d1dcea6b551b3935677a",
		["Och!  Ye should be careful what ye get enchanted $glad : lass;.  I had me mug enchanted so it wouldn't spill a drop, but now I can't drink from it!  Such a tragedy.    You be sure to heed me advice when ye see Gimble.  He'll be in his shop right by the Gryphon Master at The Great Forge."] = "b35e36d720f1907e70ce4cc27b4984ba",
		["Oh, you're looking for Springspindle Fizzlegear then.  Why that little gnome and his gadgets...  Let me tell you, if you're going to his shop in Tinker Town, keep your hands to yourself and don't pet any of his mechanical sheep!    Exploding sheep... now why would you even make such a thing!?"] = "25b783effc93265d9cffab734084da46",
		["First Aid?  Well ye don't look hurt to me.  If yer really interested in learning First Aid, then Nissa Firestone is the one to learn from.  Go see her over by The Great Forge in her shop, The Ironforge Physician."] = "bad259638c7889b623341931257c6e45",
		["I once heard ol' Grimnur say he fished up a sword.  Or was it a swordfish?  Damn that Grimnur, he's told so many fish tales I can't remember which is which.  Well, why don't you go see him over in The Forlorn Cavern and have him tell you what it was."] = "5acfe8c059f8da6058ce41edb759694f",
		["Oh, ye want to learn to pick some daisies do ye?  Ha!  I'm just teasing ye $gladdie : lass;.    A fine profession it is, and Reyna Stonebranch can show ye how it's done.  She works at the Ironforge Physician on the southern side of The Great Forge."] = "f16d2c204dae4651a3e21b6f9b0ce619",
		["Sure ye don't want to be a Blacksmith?  Well, if yer heart is set on Leatherworking, then you best talk to Fimble Finespindle over at his shop on the northwest side of The Great Forge."] = "379c1088a74587ebd2b1f2a0e42ade84",
		["Well well!  You've come to the right place to learn Mining, $gboyo : girlie;!  Geofram Bouldertoe himself resides at the Deepmountain Mining Guild.  Ye couldn't ask for a better instructor than him."] = "337f5dae00b34ba17cc65a98591bab70",
		["Skinning?  The only thing ye look like ye could skin is yer own knee!  Ha!  Now why don't you go see Balthus Stoneflayer so he can teach you how to properly skin some animals.  You'll find him in Finespindle's Leather Goods on the northern side of The Great Forge."] = "2f60d332e0656dda294f45b4638fc80d",
		["Ye might not know it, but in addition to being a skilled tailor, Jormund is also a slayer of giants!  Why he must have overheard a few of us sharing stories when he shouted that he'd killed seven with one blow!    Ye should pay him a visit at his store on the north side of The Great Forge an' see if he'll tell ye the tale!"] = "6fba159d28b7db750cb088c17e35fa00",
		["What do ye need directions to?"] = "d388655d9228134e7b31d1853f043c46",
		["Where is the Auction House?  Why it's right by the gates of Ironforge as you enter our fine city.  Ye'll find it just across from The Vault."] = "071a7ba5c0c05a4b2aa5be6f9e526a33",
		["Do ye have some new treasures that ye want to keep safe n' sound?  Then ye'll be wanting to store them at The Vault with the Stonemantles.    Ye'll find The Vault just a hammer's throw northeast from the entrance to Ironforge."] = "c6e41d037e698afd537bf40bb66ab773",
		["Aye, everyone wants to ride the tram, it's a real hoot and a half.  Well, if ye want to find the tram, it's located over in Tinker Town just east of the gates of Ironforge."] = "5b9558306f55392ff6f033eecf8731d6",
		["Looking to take a ride on a gryphon, now are ye?  Gryth Thurden is the one ye'll want to be seeing about that.    Ye can find him on the eastern side of The Great Forge in the middle of Ironforge."] = "f890a0f9e7ab60fa0e6d7455fc3a3bd7",
		["If yer thinking about forming a guild, then ye'll need to put it past Jondor Steelbrow o'er in the Ironforge Visitor's Center.  Just head southeast from the gates of Ironforge to see him."] = "2ab571189ae6854015988ac24bb99609",
		["The Inn?  Ah, ye looking to toss back some of the best ales Ironforge has to offer?  The Stonefire Tavern is where ye'll want to go.  $B$BYe'll find it just to the left of the entrance to Ironforge if ye be coming, or to the right if ye be going."] = "a86fce8b0fe90351239f8e92da128c18",
		["You can find a mailbox right o'er by The Stonefire Tavern.  It's just north of the gates of Ironforge."] = "0facc34aaf2bee5fc28552e651a7fde0",
		["Taking care of animals is something that Ulbrek Firehand takes quite seriously.  He usually hangs out with the hunters at the Hall of Arms if ye want him to look after a pet or two."] = "c6695c4031af544b871d162bb130fa96",
		["Between Bixi and Buliwyf, there ain't many weapons they haven't had the pleasure of slashing or smashing an orc with.  You can find them hanging out at the Timberline Arms weapon shop if ye need some training."] = "c722829279f315f0e858e9ac98b20463",
		["Aye, and which battleground be ye looking for?"] = "4bf727c7761c8b2802ab8093441ce921",
		["Which class trainer might ye be looking for?"] = "9b595586ad3950bc13ea91b62909e02a",
		["Which profession trainer would ye be looking for?"] = "d749a37c4ce4aff92ff3d1043c365314",
		["So $g lad : lass;, you think you have what it takes to defend the Alliance against the Horde in Alterac Valley?  Very well then, you will want to speak with our very own Glordrum Steelbeard here in Ironforge.  You'll find him strategizing over the war table in the Hall of Arms."] = "f3d7e16c971a515334c06ea62380f9be",
		["The humans are in need of your assistance in their fight against The Forsaken at Arathi Basin.  Go to the Hall of Arms and speak with their representative, Donal Osgood."] = "39d0e174827325a12028bc1f37a4ce33",
		["Warsong Gulch you say? Well then, you'll be wanting to speak with fair Lylandris over in the Hall of Arms."] = "fbc8c00fd09aae4c7684d266793bc3cd",
		["I overheard Regnus Thundergranite in the Hall of Arms bragging about a new trophy for his den the other day.  If yer looking for training from a skilled hunter, Regnus is the one to see."] = "28572608859cde8195ccefe9e2c40429",
		["That wee wizardly lass, Bink, over in the Hall of Mysteries would probably be able to help ye out with any magical needs you have.    The Hall of Mysteries is just north of the gates of Ironforge."] = "2875cff50b233e6dbde49f14020c6751",
		["Brandur Ironhammer would be the one ye'd want to see.  Ye can find him in the Hall of Mysteries north of the gates of Ironforge."] = "0569692ec656024c36708e537990bc15",
		["Ah, Braenna Flintcrag.  She has magic hands, that one.  Braenna is the one to see about Priestly matters.    Ye'll want to travel north from the gates of Ironforge to the Hall of Mysteries.  That's where ye'll find her."] = "d4d7b031e05a212b19839c79dfdff99a",
		["Now why would ye be needing the services of one of those types?  We get enough trouble out of that rogue, Hulfdan Blackbeard, over in The Forlorn Cavern, do I need to be turning my eye to you as well?"] = "1e8e60f003486b5a6298fe88457c3051",
		["Where better to look for a dark and brooding lot, than the dark section of Ironforge, aptly named The Forlorn Cavern.  Thistleheart is sure to be found there, likely summoning some manner of vile creature to do his bidding."] = "5f3282eaf86494ae0dd35783328f3882",
		["Och! Ye seek training in the way of the warrior, do ye?  Kelstrum Stonebreaker will put ye through yer paces!  Just march yerself over to the Hall of Arms east of the gates of Ironforge. "] = "54fb85b2e842a4a99dfb1aa29ff7e3ec",
		["An Alchemy trainer is what you need?  Well, I just came from there, I did.  Ye'll find Ms. Berryfizz over in Tinker Town where the gnomes gather."] = "6881b94c1fa76ded17407ae7d8fad9af",
		["Ye've come to the right place $glad : lass;!  People come here from all o'er the world to train to be a blacksmith.  Ye'll find Bengus Deepforge hammering away at an anvil in the middle of our fine city by The Great Forge itself."] = "8cedc1cd0b2229561de3baa3f3e734a0",
		["A Cooking trainer is it?  Well then, get yerself over to the Bronze Kettle on the northeastern side of The Great Forge.  Daryl Riknussun will teach ye to make a mighty fine dish that's sure to put the life back in ye!"] = "c6d68fc320e0602332b88b3dd7a118a0",
		["Ah, I believe Gimble Thistlefuzz is who ye'll be needing if yer looking to learn the Enchanter's profession.  Ye'll find Gimble in his shop, Thistlefuzz Arcanery, right by the Gryphon Master at The Great Forge."] = "7613c76e8ec13cd8ef02fee4ac5ad9f6",
		["The tinkerer's craft for you is it?  No doubt ye'll want to go see Springspindle Fizzlegear in Tinker Town.    Just head east from the gates of Ironforge, or follow the sound of the explosions."] = "7079a4b7f0f211cf321e17b5075ecbfe",
		["A valuable skill First Aid is.  Our resident trainer, Nissa Firestone, can show ye how it's done.  Look for her on the southern side of The Great Forge at the Ironforge Physician."] = "90df48fc458f4a8b28ab4bde23f35b26",
		["Grimnur Stonebrand will tell ye some whoppers about the one that got away, but he's still one o' the best fishermen around.  He's got a shop set up in The Forlorn Cavern called the Traveling Fisherman."] = "04477486ff5613c98f72e2e1c25cbb41",
		["Flowers and seeds and such?  That would be Reyna Stonebranch's area of expertise.  Ye can find her tending to her plants over at the Ironforge Physician on the southern side of The Great Forge."] = "9e6a7528d4dbb83d7fea4d89c44d23ff",
		["Fimble Finespindle has a shop set up on the northwest side of The Great Forge.  I wager he could show ye how to make some fine armor."] = "246dc0509910b20142f1125069f24e1a",
		["Do we have Mining trainers here?  Where do ye think ye are!?    Why you'll find one o' the best miners in all Dun Morogh at the Deepmountain Mining Guild on the northern side of The Great Forge.  There, Geofram Bouldertoe will show ye the true art of mining."] = "0b68d5d9d2cc5fd35e2ef9a969c28528",
		["Balthus Stoneflayer is the one to see about Skinning.  If it can be skinned, he can teach ye how.  Just walk yerself over to Finespindle's Leather Goods on the northern side of The Great Forge."] = "53faab53e3e45cfa56df5c275007752d",
		["That Jormund Stonebrow has a knack for the needle, he does.  Should you be needing some training, then you'll find him at Stonebrow's Clothier on the northern side of The Great Forge."] = "710e2a29f06435721029a54b941f07df"
	},
	["Ironforge Guard"] = {
		["The bank?  Oh, ye mean The Vault!  No safer place to store yer valuables than The Vault. Ye'll find it just northeast of the entrance to Ironforge. "] = "726ce72b8aa754ecf613d9315fa35780",
		["Oh, the tram, the tram...  everyone wants to ride the tram.  What happened to the good ol' days of flying on the back of a gryphon, gripping the saddle for dear life as you flew up high in the sky above?    Bah!  You go take the tram then... it's over in Tinker Town with the rest of the gnomish contraptions."] = "b6f01b7cfb83b6af6ea28d402cd03b91",
		["Ah, nothing quite like a ride on a gryphon, is there?  The night elves can keep those hippo's of theirs, just give me a gryphon and the wind in me hair!    Well now, I won't keep ye any longer, just head over to Gryth Thurden on the east side of The Great Forge and he'll get ye on yer way."] = "cb6734d0257007705c4566a44b980164",
		["Well now, ye'll need papers to form a guild, and Jondor Steelbrow can help you get started with the process.  He can be found over at the Ironforge Visitor's Center when yer ready to get started."] = "7b31a92e46c77d8643368a8d82916e89",
		["If yer of need of an Inn, The Stonefire Inn is where ye should be.  Ye'll find it just to the left of the entrance to Ironforge if ye be coming, or to the right if ye be going.  $B$BOh, and if yer going that way, then tell them to have a tankard ready for me."] = "9678dcc90aee99c0461684dd12aa5a6d",
		["Bah!  Mailboxes...  all I get is junk mail lately!    Increase the size of this... decrease the size of that... act now for your free Sword of Dragonslaying.  I have to change my mailbox number every other month!    Well, ye can't say I didn't warn ye.  If you're looking for the mailbox it's just outside the Stonefire Tavern."] = "cc8d5bdde66d34c96aeda15e29b244e5",
		["Over in the Hall of Arms you can find our resident stable master, Ulbrek Firehand.  He'll make sure any pets ye have are well fed and rightly cared for."] = "8417670da6e88a3c0046fbf19a284faf",
		["Yer looking to learn how to use a new weapon are ye?  Well, ye should be talking to Bixi or Buliwyf over at the Timberline Arms weapon shop then $glad : lass;.  They know their weapons from axes to... uh... zweihanders."] = "fc659204f3f853f42dd60c81107e99b8",
		["Ah, Alterac Valley, I have fine memories I tell ya.  <sigh>  Well, I cannot join ya, but do me proud just the same!  To get there you'll be wanting to speak with Glordrum Steelbeard at the Hall of Arms here in Ironforge."] = "e06fd55d9c7b155fdb8e8ed8c2d4b286",
		["The League of Arathor is trying to reclaim their ancestral holdings in Arathi Basin from the Forsaken.  If you would aid them $n speak to Donal Osgood in the Hall of Arms."] = "44b04e19a4aa4b719b00c378a9acd900",
		["Any chance to fight against the Horde, especially orcs, is a good time if you ask me. You'll find plenty of battle in Warsong Gulch, that you will. Head on over to the Hall of Arms and speak with Lylandris. She'll set you on your way."] = "fa89dafc6960a6d66ea3bc3288a08a03",
		["Do ye have the potential to be a skilled hunter?  Well $gladdie : lassie;, only time will tell.  Just don't ye go shooting at apples atop peoples' heads till ye've spoken with Regnus o'er in the Hall of Arms."] = "4ee53decdddf5b8264e87b7865aae7ab",
		["Well ye'd be sure to find some training in the magical arts over in the Hall of Mysteries, north of the gates of Ironforge.  Juli Stormkettle can always be found there with her nose in a book."] = "7e98ceebc9414083a4cc3fb3ae42f394",
		["Ah, good ol' Brandur Ironhammer.  There's no doubt he'll provide ye with the guidance ye seek, $glad : lass;.  Ye'll find him in the Hall of Mysteries north of the gates of Ironforge."] = "63f213a9fe7d396bded4b0fcdb6f51b1",
		["Ah, nothing better than a priest to cure what ails ye.  Of course a nice tall pint cures a lot of what ails ye too, but I don't think Braenna Flintcrag teaches brewing.  I guess ye'll have to settle for some priest training over in the Hall of Mysteries instead."] = "c813addf44eeb3041f9442747e4f19b7",
		["All the roguish types hang out in The Forlorn Cavern, north of the gates of Ironforge.  I'd wager ye'll find Fenthwick there, no doubt counting the coin of another cut purse.  I'll catch him one of these days!    In the meantime I'll have my eye on you as well, $glad : lass;."] = "9528aea502ae9f7db96fe57bfe2c7e48",
		["A warlock, eh...  Well, if you've got a mind to be doing that sort of thing around here then ye best keep yer demons on a leash $gboyo : girlie;.  I don't like demons, but I love putting mah axe to them.  Ye get me?    Now you just leave me be and go get lost in The Forlorn Cavern.  That's where you'll find that warlock, Thistleheart."] = "8dd3f0d79f6df157dda9178efcf166dd",
		["Kelstrum is a loudmouth and a braggart... and if that weren't enough he's also one of the most skilled warriors ye'll ever meet!    I tell ye, if ye're looking to be trained in the ways of a warrior, that's who ye should be talking to.  I'm sure he can be found over in the Hall of Arms east of the Gates of Ironforge."] = "cbf2a15cc62d3fbd23d5f088837de2bf",
		["Yer looking for an Alchemy trainer are ye?  Just came from there, I did.  Ye'll find Ms. Berryfizz over in Tinker Town where the gnomes gather.    ::sigh:: ...why o' why didn't I take the blue potion."] = "10124c09c298bee683297933e30e1865",
		["Are ye really askin' me where the Blacksmith is?  Have ye not heard of The Great Forge!?  All our best blacksmiths gather there to craft their weapons and armor!    It's dead smack in the middle of Ironforge, and that's where you'll find one of our most brilliant blacksmiths, Bengus Deepforge.  "] = "79bd37ced9c62943a531dbe47af6053b",
		["Och!  That Daryl Riknussun is a brilliant cook!  He makes a chilli so hot ye could temper steel with it!  I don't think he'll teach ye the recipe, but he'll certainly help ye to become a good cook.  Ye'll find him at the Bronze Kettle o'er on the northeastern side of The Great Forge."] = "5a9c20e893c2fd018c67b13bea773ae2",
		["Och!  Ye should be careful what ye get enchanted $glad : lass;.  I had me mug enchanted so it wouldn't spill a drop, but now I can't drink from it!  Such a tragedy.    You be sure to heed me advice when ye see Gimble.  He'll be in his shop right by the Gryphon Master at The Great Forge."] = "5906a29765d2173d53b9ab776005d62b",
		["Oh, you're looking for Springspindle Fizzlegear then.  Why that little gnome and his gadgets...  Let me tell you, if you're going to his shop in Tinker Town, keep your hands to yourself and don't pet any of his mechanical sheep!    Exploding sheep... now why would you even make such a thing!?"] = "cb4411cf05a5193ed1592cf994d7a1e6",
		["First Aid?  Well ye don't look hurt to me.  If yer really interested in learning First Aid, then Nissa Firestone is the one to learn from.  Go see her over by The Great Forge in her shop, The Ironforge Physician."] = "acbd5104f14dbadffa1e4f40e28a6ffd",
		["I once heard ol' Grimnur say he fished up a sword.  Or was it a swordfish?  Damn that Grimnur, he's told so many fish tales I can't remember which is which.  Well, why don't you go see him over in The Forlorn Cavern and have him tell you what it was."] = "b4e38865182ec7942e86379c3c9fcdf9",
		["Oh, ye want to learn to pick some daisies do ye?  Ha!  I'm just teasing ye $gladdie : lass;.    A fine profession it is, and Reyna Stonebranch can show ye how it's done.  She works at the Ironforge Physician on the southern side of The Great Forge."] = "9ba6396c2f8ca0fde5f32bf5810ac783",
		["Sure ye don't want to be a Blacksmith?  Well, if yer heart is set on Leatherworking, then you best talk to Fimble Finespindle over at his shop on the northwest side of The Great Forge."] = "a3b00fdf92a61d7b9b93fae27791e95f",
		["Well well!  You've come to the right place to learn Mining, $gboyo : girlie;!  Geofram Bouldertoe himself resides at the Deepmountain Mining Guild.  Ye couldn't ask for a better instructor than him."] = "57c3f67ebbf0020b5e1987aa2869782f",
		["Skinning?  The only thing ye look like ye could skin is yer own knee!  Ha!  Now why don't you go see Balthus Stoneflayer so he can teach you how to properly skin some animals.  You'll find him in Finespindle's Leather Goods on the northern side of The Great Forge."] = "5a0adca7c8c31d843cea219178821576",
		["Ye might not know it, but in addition to being a skilled tailor, Jormund is also a slayer of giants!  Why he must have overheard a few of us sharing stories when he shouted that he'd killed seven with one blow!    Ye should pay him a visit at his store on the north side of The Great Forge an' see if he'll tell ye the tale!"] = "c8b7cc29723f78c9a33d40dd94b43a31",
		["What do ye need directions to?"] = "411e9efc17c0fa67fa3a65ddbceb693f",
		["Where is the Auction House?  Why it's right by the gates of Ironforge as you enter our fine city.  Ye'll find it just across from The Vault."] = "d6e64cdc436665776809311fd999e5cd",
		["Do ye have some new treasures that ye want to keep safe n' sound?  Then ye'll be wanting to store them at The Vault with the Stonemantles.    Ye'll find The Vault just a hammer's throw northeast from the entrance to Ironforge."] = "d3430aba4fb0b400b8dca87cf1df8b15",
		["Aye, everyone wants to ride the tram, it's a real hoot and a half.  Well, if ye want to find the tram, it's located over in Tinker Town just east of the gates of Ironforge."] = "e151e5a6629ea4a4c716bafbf9cf9641",
		["Looking to take a ride on a gryphon, now are ye?  Gryth Thurden is the one ye'll want to be seeing about that.    Ye can find him on the eastern side of The Great Forge in the middle of Ironforge."] = "818c80ba62a6062182774f0d488d44b8",
		["If yer thinking about forming a guild, then ye'll need to put it past Jondor Steelbrow o'er in the Ironforge Visitor's Center.  Just head southeast from the gates of Ironforge to see him."] = "67bc72e3f75682dc138f1d22ef089d92",
		["The Inn?  Ah, ye looking to toss back some of the best ales Ironforge has to offer?  The Stonefire Tavern is where ye'll want to go.  $B$BYe'll find it just to the left of the entrance to Ironforge if ye be coming, or to the right if ye be going."] = "886fa9ce5bf2e50d6df39dca00c5e72c",
		["You can find a mailbox right o'er by The Stonefire Tavern.  It's just north of the gates of Ironforge."] = "164f8858641d9fa2782d051756979421",
		["Taking care of animals is something that Ulbrek Firehand takes quite seriously.  He usually hangs out with the hunters at the Hall of Arms if ye want him to look after a pet or two."] = "02f503b66aaa06ff7cf2372c215ba1f0",
		["Between Bixi and Buliwyf, there ain't many weapons they haven't had the pleasure of slashing or smashing an orc with.  You can find them hanging out at the Timberline Arms weapon shop if ye need some training."] = "96990add552d311d4fe9f5b1e0e496d4",
		["Aye, and which battleground be ye looking for?"] = "495cb758f46f91069a540dc47968d5b3",
		["Which class trainer might ye be looking for?"] = "dcadd0f33e63218ef70a191c145117f6",
		["Which profession trainer would ye be looking for?"] = "cf38911600ac02c04cb72aafa6596e66",
		["So $g lad : lass;, you think you have what it takes to defend the Alliance against the Horde in Alterac Valley?  Very well then, you will want to speak with our very own Glordrum Steelbeard here in Ironforge.  You'll find him strategizing over the war table in the Hall of Arms."] = "f0b32b90ead935933c43bb1468fa3f95",
		["The humans are in need of your assistance in their fight against The Forsaken at Arathi Basin.  Go to the Hall of Arms and speak with their representative, Donal Osgood."] = "a551a630e051c403297c7c5b9ebba84b",
		["Warsong Gulch you say? Well then, you'll be wanting to speak with fair Lylandris over in the Hall of Arms."] = "65538115404a72c45137bf80f3f5572c",
		["I overheard Regnus Thundergranite in the Hall of Arms bragging about a new trophy for his den the other day.  If yer looking for training from a skilled hunter, Regnus is the one to see."] = "d93d0f3b1e5ea15a5dd989a27017ef56",
		["That wee wizardly lass, Bink, over in the Hall of Mysteries would probably be able to help ye out with any magical needs you have.    The Hall of Mysteries is just north of the gates of Ironforge."] = "8d292d1b067d993333147a509e6e409c",
		["Brandur Ironhammer would be the one ye'd want to see.  Ye can find him in the Hall of Mysteries north of the gates of Ironforge."] = "31c78e407d6e78277f84d7122edc2533",
		["Ah, Braenna Flintcrag.  She has magic hands, that one.  Braenna is the one to see about Priestly matters.    Ye'll want to travel north from the gates of Ironforge to the Hall of Mysteries.  That's where ye'll find her."] = "59e9a008fc9fe41cf912bf06861683df",
		["Now why would ye be needing the services of one of those types?  We get enough trouble out of that rogue, Hulfdan Blackbeard, over in The Forlorn Cavern, do I need to be turning my eye to you as well?"] = "36ac17a15ff106629b6c52dbefcd7203",
		["Where better to look for a dark and brooding lot, than the dark section of Ironforge, aptly named The Forlorn Cavern.  Thistleheart is sure to be found there, likely summoning some manner of vile creature to do his bidding."] = "205d885c660f13d010f41ecd69423cc6",
		["Och! Ye seek training in the way of the warrior, do ye?  Kelstrum Stonebreaker will put ye through yer paces!  Just march yerself over to the Hall of Arms east of the gates of Ironforge. "] = "740a72f70d8805a7b803e0d29dbe0d05",
		["An Alchemy trainer is what you need?  Well, I just came from there, I did.  Ye'll find Ms. Berryfizz over in Tinker Town where the gnomes gather."] = "76c8e36d99bf968b0318157d711f4ce3",
		["Ye've come to the right place $glad : lass;!  People come here from all o'er the world to train to be a blacksmith.  Ye'll find Bengus Deepforge hammering away at an anvil in the middle of our fine city by The Great Forge itself."] = "2ffc912f1ac294a9f6bb188522b88c70",
		["A Cooking trainer is it?  Well then, get yerself over to the Bronze Kettle on the northeastern side of The Great Forge.  Daryl Riknussun will teach ye to make a mighty fine dish that's sure to put the life back in ye!"] = "f62abc611ce83aa205cd0e2b5918cc10",
		["Ah, I believe Gimble Thistlefuzz is who ye'll be needing if yer looking to learn the Enchanter's profession.  Ye'll find Gimble in his shop, Thistlefuzz Arcanery, right by the Gryphon Master at The Great Forge."] = "6e1942115134fa4728a8bd01469f0ee2",
		["The tinkerer's craft for you is it?  No doubt ye'll want to go see Springspindle Fizzlegear in Tinker Town.    Just head east from the gates of Ironforge, or follow the sound of the explosions."] = "6edc9f2da8079aff91202f55fb3e3dc7",
		["A valuable skill First Aid is.  Our resident trainer, Nissa Firestone, can show ye how it's done.  Look for her on the southern side of The Great Forge at the Ironforge Physician."] = "aa54bc8510198f4330f29e9a0b3eae00",
		["Grimnur Stonebrand will tell ye some whoppers about the one that got away, but he's still one o' the best fishermen around.  He's got a shop set up in The Forlorn Cavern called the Traveling Fisherman."] = "0ddcbbb7af1ef15099416e16690edff4",
		["Flowers and seeds and such?  That would be Reyna Stonebranch's area of expertise.  Ye can find her tending to her plants over at the Ironforge Physician on the southern side of The Great Forge."] = "9341074330c1dbc19f8fdf714badbebf",
		["Fimble Finespindle has a shop set up on the northwest side of The Great Forge.  I wager he could show ye how to make some fine armor."] = "e6b5bccb2a9112e11e11306a28cbcb09",
		["Do we have Mining trainers here?  Where do ye think ye are!?    Why you'll find one o' the best miners in all Dun Morogh at the Deepmountain Mining Guild on the northern side of The Great Forge.  There, Geofram Bouldertoe will show ye the true art of mining."] = "75e0a88cc8fcf68c42a9c9a4f31ea193",
		["Balthus Stoneflayer is the one to see about Skinning.  If it can be skinned, he can teach ye how.  Just walk yerself over to Finespindle's Leather Goods on the northern side of The Great Forge."] = "19d7a62aa644748c5d13eaad7341a221",
		["That Jormund Stonebrow has a knack for the needle, he does.  Should you be needing some training, then you'll find him at Stonebrow's Clothier on the northern side of The Great Forge."] = "759b920689d00afab4a880a03c8bd208",
		["Elise Brightletter is near the Great Forge adjacent to the Flight Master."] = "f89d765a8aba4c514d5c8a338e114d29"
	},
	["Darnassus Sentinel"] = {
		["Oh, the ever-present obsession with material wealth.  Well, fortune smiles on you, as you can find the auction house in the Tradesman's Terrace."] = "d90f95e047a57954e455f354c946ef06",
		["Another material $gboy : girl; are we?  Well, if you are obsessed with your precious items then you will probably want to store them at the Darnassus Bank in the center of our city."] = "c45c7553069860089340adb456de7764",
		["It is Vesprystus that you seek.  He watches over the hippogryphs that come and go from the base of Teldrassil.  You will find him through the portal in western Darnassus that will take you to Rut'theran Village."] = "21666b1c2ab2afe583fd533d9f03402b",
		["Lysheana can offer you the proper documents, she resides in the Craftsmen's Terrace in northeasten Darnassus.  May your fellowship bring glory to the Night Elves!"] = "3eb0dbc4dec391944ba49aa445235c37",
		["Has the sun risen already?  There are just never enough hours in the night!  Well, Saelienne will take good care of you.  You can find her tending to her guests over in the Craftsmen's Terrace in northeastern Darnassus."] = "4a2ffe6ddb889c11783a240b6fbb5753",
		["A mailbox?  You have a letter to send, or perhaps have received one?  I hope it's something good!  There's a mailbox right outside of the Bank in the center of Darnassus."] = "4f8593ba9dc0933eabfbe1601c8a4af6",
		["For many hundreds of years Alassin has cared for the animals that our hunters befriend.  His care of animals is highly sought for by the hunters around here.  If you seek him as well, then look for him in the Cenarion Enclave."] = "417a4e706b4f46ae4fb091d34eec2534",
		["I received the majority of my weapons training from Ilyenia Moonfire in the Warrior's Terrace.  You would do well to seek her out if you desire to learn the use of a new weapon.  "] = "3fdb5882d52420a10cedda5c6704aa3b",
		["The Stormpike Guard is in need of your assistance in the fight against the Frostwolf Clan, $n. Speak to Brogun Stoneshield on the Warrior's Terrace and he will help you find your way to Alterac Valley. Elune be praised!"] = "a3be30c0db4f2d4b202783dd948834c7",
		["If that is your wish $c, then you will need to speak to Keras Wolfheart on the Warrior's Terrace.  He is a representative of The League of Arathor and can help you to get to Arathi Basin."] = "f59a17baa98d87d57ad047e9e528c0a0",
		["It is no light endeavor upon which you embark $n.  To get to Warsong Gulch you will want to speak to Aethalas, the Battlemaster of the Silverwing Sentinels.  She will guide your way.  Blessings of the Goddess be with you!"] = "6fb5236e00160c864eb6347215bab509",
		["In grizzly times a druid can be a dear friend to those around them.  Ask any of the druids in the Cenarion Enclave and they will tell you the same."] = "f818dab29f5921c495fafd0e54c105fe",
		["Jocaste was the greatest of Hunters of her time.  These days you can find her over in the Cenarion Enclave where she teaches those who are just starting down the Hunter's path."] = "00076a2f6e55d2922d9773ef70577aa5",
		["The power of Elune compels you!  The power of Elune compels you!    Go now!  Seek out Jandria in the central hall of the Temple of the Moon in the southern section of Darnassus!"] = "fe788e668631819d89ea6f47c42c2f9e",
		["There are those that attempt to follow the path of the Rogue, but only the night elves are truly embraced by the night.  If you seek to walk the shaded path then find Syurna in the Cenarion Enclave."] = "9955006745f984da2926e3193c72c1bf",
		["Sildinair has trained many of the Sentinels who guard our beloved city.  I am certain she can make a warrior out of the likes of you.  Seek her out at the Warrior's Terrace near the entrance to our city."] = "2fe98252b42a97d60efb568891e47919",
		["An alchemist?  No trouble at all $c.  Ainethil, in all her labor and toil, has become the most accomplished alchemist in the Craftsmen's Terrace.  I would head over there on the double if I were you. On the double!  Now off with you!"] = "dd479dae533f32a3992c77a3d1aa7f7e",
		["The dishes that Alegorn whips up are to die for.  He's always busy preparing new delicacies over in the Craftsman's Terrace.  Be sure to try his Cenarion Green recipe if he has any left.    Now, if you don't mind, I must investigate this rash of missing deer. "] = "7a065b152cd98b50e6ec1647535c2bc0",
		["I'm flattered, but really I'm not interested... What?  You want to know where to learn enchanting?  Oh, how embarrassing!  Well, you should...  I'm sure you could... go see, um...  Taladan!  Yes, see Taladan over in the Craftsmen's Terrace!"] = "8efec801651f3192ea4b39d9178f4ff8",
		["Astaia has fished up some curious treasures over the ages she has spent fishing.  Why don't you go see her over in the Tradesman's terrace and have her show you some of them."] = "bd5332cda23cfb988a28235b91583693",
		["A budding herbalist are we?  Then you should visit with Firodren Mooncaller over in the Temple Gardens.  He may have some tricks of the trade to impart with you."] = "ffcf7d3fc05ebc9a1303d2c59a697fcc",
		["We plant the vegetables.  Our vegetables are eaten by the rabbit.  The rabbit is devoured by the wolf.  The wolf is slain by us.  We take the meat and hide from the wolf's corpse.  It's that Magic Circle of life, or whatever you call it.    Now go see Telonis in the Cenarion Enclave to get started and let me return to my duties."] = "86a6b22447f3864053114200f5749bbf",
		["As a culture we believe in letting nothing go to waste.  When we are forced to slay a creature we take what we can to make sure its sacrifice was not in vain.    If you wish to learn the proper way to take the skin of a slain beast, then seek out Eladriel in the Craftsmen's Terrace."] = "c96f29161dcade9647c6f8707b27e20c",
		["With the garments that Me'Lynn tailors, one might think that her needle was blessed by Elune herself.  Unless your needle is so blessed, you best pay her a visit and listen to her teachings.  You can find her in The Craftsmen's Terrace in northeastern Darnassus."] = "df79484b5472d76db96b41898d02b9b7",
		["Of all the wondrous places within Darnassus, which would you have me direct you to?"] = "5f49a0ce5b3654379f0db519a20b64a4",
		["One has opened up on the Tradesman's Terrace.  If you take the path leading Southeast from the bank, it should be easy to find."] = "9053576b60544f166b688a294bcea667",
		["You may find storage for your worldly goods at the bank of Darnassus, which lies in the center of our wondrous city."] = "8eb9ba45b797263e4803382aebcf7ae3",
		["Vesprystus' hippogryphs will bear you swiftly to your destination.  Seek him out in Rut'theran Village, through the portal which lies in the western section of Darnassus."] = "6d0616990747b3cf281cc9641375724d",
		["If you desire to form a fellowship then it is the guild master, Lysheana, that you must see.  You will find her in the Craftsmen's Terrace in the northeastern section of Darnassus."] = "36a062f0dc1636d9af51d4236918fc7a",
		["Though I find the cool grass which covers Teldrassil as good a bed as any, the beds which Saelienne keeps at the Inn in Craftsman's Terrace are quite suitable for those with a taste for luxury."] = "5573d0a9c052f20b0f5fb6476dc53256",
		["There is a mailbox outside of the Bank which you'll find in the center of Darnassus."] = "f051b310bb2a6de52b45a40b67fd3a3f",
		["You can trust any pets you have to be well taken care of by Alassin.  He resides in the Cenarion Enclave where the hunters gather."] = "59d50b4f9dac8cf71ca0cfbdeaec5833",
		["Through the milennia, Ilyenia Moonfire has mastered numerous weapons and now offers to train others in their use.  You can find her at the Warrior's Terrace if you desire training."] = "9a3ffcf5f60258c99f20760ca3d68d55",
		["There are several battlegrounds from which to choose.  To which battlemaster shall I send you?"] = "bc8107859019ab2e37a4c010332b9f07",
		["Here in Darnassus you will find skilled trainers who have perfected the skills of their chosen class through ages of training and dedication.  I will guide you to one who can become your mentor, you have but to name your chosen path."] = "05f41dc20d172bc58dcbca463c852a7a",
		["Here among the craftsmen of Darnassus, there is a millenium of knowledge for the benefit of your chosen craft.  Now tell me, which craft do you find the most intriguing?"] = "b653ff673ce5e58760ed8282427e63d7",
		["I know just the one that you speak of $c. You must seek out Brogun Stoneshield on the Warrior's Terrace."] = "fde3cbd79786d9234392c6be3a040901",
		["The humans definitely need all of our help in Arathi Basin.  The one that you wish to speak to is named Keras Wolfheart.  He stands ready to assist you on the Warrior's Terrace."] = "6307e625367c135b351d633c760f9a2e",
		["Elune be praised!  You seek out our Warsong Gulch Battlemaster?  Her name is Aethalas, and she stands ready to greet you near the warrior trainers."] = "3b431228797b39bb81cdc82774f643d5",
		["Ever vigilant in their protection of the natural world, the druids are guided by Arch Druid Fandral Staghelm who resides in the Cenarion Enclave.  You will find him and the other Druid trainers in the northern section of Darnassus."] = "1050e24a7181b4781e75952eb85b3d9a",
		["You are fortunate to have come to Darnassus where you can find such an accomplished Hunter as Jocaste among our trainers.  I encourage you to visit her over in the Cenarion Enclave and seek her tutelage."] = "d15a97ec9abacddad8435f5774a0eb2c",
		["The Temple of the Moon is home to the priests of Elune.  There you will find Jandria and Lariia, who will provide you with further guidance in the path of priesthood."] = "5963595e8e789ae76d21d76349020da9",
		["It is Syurna that you seek if you are to follow the rogue's path.  She dwells in the Cenarion Enclave down the spiraling path within the western most tree."] = "75e196ec78d6cb7a83a96b0b2894c9b7",
		["You will find Sildinair at the Warrior's Terrace among the guards, her keen eyes scanning the forest for enemies that might dare to enter our fair city.  "] = "f44318c049c218b57b0e409073bd7f96",
		["If you truly have the desire to learn this profession, then I would point you in the direction of Ainethil, a skilled alchemist at the Craftsmen's Terrace in northern Darnassus."] = "92c77d24eda0e89d883523e9617dfaab",
		["Alegorn is a masterful chef who has had centuries with which to perfect his cooking.  You should consider yourself blessed should he decide to teach you.  If you believe you are worthy, you can find him in the Craftsmen's Terrace."] = "ed3705061b45f850ff33561c67657b78",
		["Because the blade can never be too sharp nor the armor too tough a talented enchanter will always be needed.  Such an enchanter is Taladan, who can show you how to properly weave enchantments to improve your weapons and armor.  Seek him out in the Craftsmen's Terrace."] = "244792d6c2e0f82f39ae6c0a4b8bc872",
		["When you have not a healer to tend to your wounds, the knowledge of First Aid can be a lifesaver.  I would consult Dannelor over at the Craftsmen's Terrace for instruction on this skill."] = "6fd835875fbe8020422ad312f515153d",
		["A time consuming, yet rewarding skill.  Speak with Astaia in the Tradesman's Terrace and maybe you'll learn something useful."] = "04597ac6ff8258c56c07b668a4c288ac",
		["The gathering and knowledge of herbs is a specialty of Firodren Mooncaller.  Seek him out in the Temple Gardens in the southwestern area of Darnassus."] = "1e49a3cf6e73b8db88f365f3278429d3",
		["The skill with which Telonis crafts armor is beyond compare.  You should be grateful that he does not charge more for the knowledge he passes to others.  Go now and seek him out in the Craftsmen's Terrace in the northeast section of Darnassus."] = "460a90211acc699941f3d86d6b4ff971",
		["In death, the animals of the world bestow both life and protection unto us.  If you feel that you can offer the appropriate respect for their sacrifice, then the skinner's profession may suit you.  Speak with Eladriel in the Craftsman's Terrace in northern Darnassus to learn more."] = "d56f05ee073017a9143e842d802a0700",
		["You would certainly be looking for Me'Lynn if you have any hope of learning to be a tailor.  She resides at the Craftsmen's Terrace in northeastern Darnassus."] = "244b2695394eae58d2ff7f21af8ec998",
		["Feyden Darkin is  on the second floor in the center of the Crasftsman's Terrace"] = "d0c22ee2e66ea6d570a4722bf8ccae31"
	},
	["Tamed Kodo"] = {
		["This kodo sure looks nothing like the beast I originally lured! I wonder if the kombobulator can be used on me."] = "40ca67582856620fd88c82fd94965d20",
		["Why is it that small creatures such as goblins are always fascinated with larger creatures?"] = "eb037b854e0df014ac8fc26a32239732",
		["How do the goblins ever manage to secure packs to these beasts? Kodos are ten times the size!"] = "8ec175a76f9cde38c4c4ff65c61a477d"
	},
	["Ravenholdt Guard"] = {
		["Brash. Master Ravenholdt does not like brash."] = "49ad2454fd595d2a26f3ad3986036907",
		["The Syndicate is made up of a bunch of hacks - disorganized, unskilled, and lazy... "] = "341cd0b50e1eea22197a509f1820147b",
		["I believe Simone was looking for you earlier, $n. Have you spoken with her yet?"] = "ccfcb24f3624df4784c721fdadfc7a5e",
		["Ravenholdt Manor does not recognize you, $c."] = "0324519f9d7a1d0c7c2e7a38f4a166ed",
		["Greetings, $c. Have you spoken with Fahrad yet?"] = "7c931952a8fd8091bcf339b00069b42b",
		["An honor to see you again, $n."] = "b23f3c0e44c3850ce27dad102eba8f61",
		["Watch your back, stranger."] = "601982158604224824cf9d8db1a27101",
		["It is good to see you again, $n."] = "b479a124d836889529cbc0e39bfe9da9",
		["You have truly grown more cunning, $n."] = "381fd6ab8f1105f807e605fc388ffd76"
	},
	["Myrokos Silentform"] = {
		["We are all pieces of a much larger puzzle, adventurer. Just as you guide the piece of a puzzle to its destination, so too are we guided by another.  And perhaps they who guide us are themselves guided by an even greater force. "] = "1fd6917f4b8b7e77f265481181001609"
	},
	["Xizk Goodstitch"] = {
		["Welcome to my shop, $c. What is it the Goodstitch brothers can do for you?"] = "99c06dc6ce2b538a25922d66ed241e64",
		["Ah, one of my favorite customers. You look to be of a warlock of some power, $n. I am pleased to meet you. If there is anything I can do for you, please, just ask.$B$BMy brother and I feel that it will be your kind who lead us into the next great era. One with such power... such control... it's only a matter of time before the Legion itself bends to your will.$B$BI am but a little envious."] = "dfd92d7ff973be700d5eaab3126b732b"
	},
	["Gryphon Master Talonaxe"] = {
		["What do you want? I'd be a whole lot happier up in the skies than grounded and yapping with a $r right now.$b$bGuess we can't all get what we want."] = "110a618aa8a6af2a1ccead234dc47357",
		["Welcome to Aerie Peak, home of the Wildhammer Clan. With High Thane Falstad in Ironforge, you'll be dealing with me. "] = "c6e0956546c4069d001904da9c239a46"
	},
	["Franclorn Forgewright"] = {
		["Greetings, $r. I am Franclorn Forgewright. Are you here to learn of the Spire and of Dark Iron?"] = "ee11d419f725f323959cf1466840e61b",
		["I had no choice, or so I thought. I would endure the destruction of Thaurissan and stand by the side of my king and his people.$B$BUnder the control of Ragnaros, King Dagran Thaurissan tore out the heart of this mountain and erected Blackrock Spire. We worked tirelessly to build a dwarven city mightier than any city or fortress that came before... or would come after."] = "17e21be1e50dc9c08937a3456cfb470b",
		["I stood by and watched the corruption of Ragnaros seep through the hearts and minds of the Dark Iron nation. This once honorable race, driven to madness... to evil.$B$BWhen the construction of the Spire was complete, my will to live amongst my people gave way. I passed as a hero of the new nation of Dark Iron. This tomb was placed here - at the entrance to the city I planned and built - in honor of my efforts."] = "42970ea1c51bac4df67fd4dc66fc91bf",
		["My great hammer, Ironfel, was handed down to the new chief architect, Fineous Darkvire: A man of despicable motive and little talent.$B$BThis is where you come in, $n. I want him stopped. He is too inept to harness the true power of Ironfel, but should one come after him with the aptitude to use Ironfel to its full potential, the destruction they could cause with their creations would be disastrous to this world. "] = "2c2818dcbcbdbda227ed1e41d7b52a77",
		["You will find Fineous Darkvire beyond the ring of law, in the hall of crafting. Kill the miserable cur and recover ironfel; take ironfel to the shrine of thaurissan and place the hammer in its rightful place: in the hands of the statue erected in my honor. when this is done, the compartment in which i stored the master key will open. more importantly, ironfel will remain forever in my grasp. should they make  an attempt to remove the hammer, both the statue and the hammer will shatter, lost forever."] = "b70123f472a77503f95da34010888e58"
	},
	["Kharan Mighthammer"] = {
		["Get it over with you filthy $r.$B$B<Kharan lowers his head, exposing his stubby neck.>"] = "581c2c35bf04fb2d52fc1f0b35728cc0",
		["All is lost..."] = "bc07b7581d2615d19b9330c3df7eb939",
		["Do I look stupid to you, $r? I may as well sign her death warrant myself! Why should I trust you? "] = "db7ed4a5a553fd42836a5513fd9c8d2a",
		["Then listen well, $r.$B$BSeveral months ago, the Magistrate of Lakeshire sent envoys to Ironforge, pleading with the King for assistance with the Blackrock incursions coming from Redridge and the Burning Steppes.$B$BPrincess Moira volunteered to help, against my pleadings. I was assigned twenty elite guardsmen to protect the Princess through the perilous journey from the Loch to Lakeshire."] = "93b9b434b02f7bb9a2588ae09d531eae",
		["<Kharan sighs.>$B$BI suppose... I suppose you are right.$B$BGor'shak told me that your Warchief has big plans. Plans that may change the way the Alliance and Horde interact. What do you know about this?"] = "2a2b5ea32d04677b8b6c1b4d28f1a377",
		["<Kharan clears his throat.>$B$BWe made our way through the Searing Gorge tunnel and into the ravaged wasteland comprising the gorge. In retrospect, things were eerily quiet. The only dangers we ran across were the wildlife of the region: Creatures that my men easily dispatched.$B$BWe reached Blackrock Mountain with relative ease and made our way through the stonewrought construction without so much as a hiccup."] = "e1e6605df1bc6199e98f74408dedd4c1",
		["As we were making our way across the Burning Steppes, we were ambushed. It must have been a hundred of them... Dark Iron dwarves! They were shifting out of the walls, from the rocks in the Steppes; out of every crevice, nook, and cranny in sight. They swarmed us, overwhelming the guards and the few brave heroes that had agreed to assist us on this mission.$B$BOne thing was clear: This was a highly orchestrated ambush. It was as if they knew every move we would make before we made them..."] = "09b00faf9376acf6a5163297eb7f4701",
		["How else could this have happened? Someone must have tipped the Dark Irons off.$B$B<Kharan shakes his fist at you.>$B$BSo help me, if I ever get out of here, I will spend the rest of my days finding the traitor."] = "8aa1b4bf97916334997cc9a3311863e8",
		["Where was I? Oh yes, so we were captured. My elite guardsmen were executed on the spot. They spared me and took the princess away by way of ram. I was taken to the detention halls of the Slag Pit and then transferred to this prison.$B$BI can only assume I am still alive because they wish to extract a ransom for my pitiful life. Or maybe out of cruelty, as a way to let me forever play back the events that transpired in my mind. Regret is the cruelest jailor of all, $r."] = "8b0aeb3f8c3d9ef518842fbbf79e2a64",
		["She now resides at the side of Emperor Thaurissan. He has her under some sort of powerful thought altering spell... and here I sit, completely helpless. "] = "32931a4effdc1fa04623fd283e5a7e38"
	},
	["Guzzling Patron"] = {
		["I have duty in an hour, but until then... bottom's up!"] = "a10a786bf6bd17c6d1cf15cf0b1c6013",
		["Have you tried that Thunderbrew Lager?  It's good stuff!"] = "80ba2b73a758c62a1c4f03423acef3e4",
		["My father told me there'd be days like this, where a stranger would talk to me and I'd have to restrain myself from killing $ghim:her;."] = "ba7f085cf46480a64f6dce47c7c61558",
		["It's all guns and flames until someone loses and dies."] = "61ff5f50f13ea455d5506bfc0d9d023f"
	},
	["Grim Patron"] = {
		["If Hydraxis recruits more in his war, then it might shift the balance of power..."] = "7dc0b9ecf8a7d1a8712b9d683a1321b9",
		["The Waterlord Hydraxis hides off in Azshara, on an island in the Bay of Storms.  What kind of threat can the fool muster from there?"] = "489ca364ca95971a8ba012fbb916935d",
		["I heard that a noble among the water elementals, Hydraxis, wages war with the servants of fire.  Let's hope he loses!"] = "f851013fe968c596288a38fb78e173bb",
		["The water elementals are at war with the fire elementals, which sort of means they're at war with us.  One of their leaders, Hydraxis, is mustering agents for his cause..."] = "f065ca77720ae1b3ddc8f4d95704b57b",
		["If it weren't for the Grim Guzzler, I'd probably spend my free time pulling the wings off dragon whelps."] = "96b46778fb7d49a32fd4dec7d3399cab",
		["If it weren't for the Grim Guzzler, I'd spend my free time pulling the wings off dragon whelps."] = "013427dbbe819b4a9ec26a1e19d7b958",
		["Have a drink, $c.  It might be your last!"] = "f367a2c46a79725be5adf402348a9164",
		["Ragnaros will reign supreme!"] = "f973255e9b95eea5896be03a7230a8d6"
	},
	["Hammered Patron"] = {
		["Don't bother me while I'm partying..."] = "27f65adc2a495048165708db4a7f3012",
		["I think Plugger filled one of his kegs too much.  It looks like it's about to blow!"] = "a7e3a2bc915db11970a5ea1f89675ef5",
		["I'll take a pint of Dark Iron ale.  Oh, you're not the $gwaiter:waitress;?"] = "4c4d776ed0f2b62adf1b1e5a6bfc296d",
		["You looking at me, $gladdy:lassy;?"] = "037bf9eb9b77485e46c89458d5b4c30a"
	},
	["Doom'rel"] = {
		["Our fate is the doom of all who face the Great Fire."] = "f0457cce2f9f2f1bd8cea54c70a5306c",
		["your will is strong, and your intent is clear; perhaps you are worthy."] = "a7d25c579837b124b6de03544ba2ca4a"
	},
	["Argent Medic"] = {
		["I've got too much to do and not enough time to do it in, $r! Please, get out of my way."] = "ad54eaaa4ca0280bed454a9f06dcecce",
		["I've got too much to do and not enough time to do it in, $r! Please, get out of my way.$B$BIf you're infected with the maggot slime or ghoul rot, I might be able to help you."] = "218eab9563ccad3ae7e7d45229fa4659"
	},
	["Darrowshire Spirit"] = {
		["Ah!  Please, if you see a survivor of Darrowshire, tell them I am free!"] = "e5197c96e7614bc1233a4c5b8938ae41",
		["Thank you!  The battle for Darrowshire doomed me, but you have set me free!"] = "aa6f15fe8c59b0602c5d143fe420711c",
		["At last, my soul is free!"] = "e46502c8d8cac5f22321b71669eb5a5e",
		["Oh, thank you!  I have been trapped in this nightmare for so long..."] = "8980fc45c38a73d0d85264326dfd45c8",
		["Thank you!  You freed me!"] = "801a6c7d094d9a9be09c8347048301ad"
	},
	["Wynd Nightchaser"] = {
		["Welcome to Starfall village, traveler; have you come to assist us?"] = "21a5672eb14a9e5b382a771031fd93bc"
	},
	["Rabine Saturna"] = {
		["Don't listen to the hearts of the world - the answer lies within.  You know the truth."] = "f4177bd0951c2f715a697139a8a7c918",
		["Aye, but I know it by its true name - Eldre'Thalas. It was a bastion of magical power for the night elves many, many years ago. You know of Eldre'Thalas, young one? One might say that is coincidental to my current plight... but I am one not to believe in coincidence."] = "c4d5209873c07e18b8f678e0a6b29bf6",
		["Agents of the Cenarion Circle have uncovered disturbing information pertaining to the current situation in Eldre'Thalas. I am at an impasse as to what to do about it, and I will no doubt soon seek the aid of able bodied beings capable of handling themselves in a fight; To properly take action in Eldre'Thalas, however, is to understand the lore of an object known as the Fruit of Fertility."] = "610be66f8aff8787fced901d67876b56",
		["In ages past, Eldre'Thalas was a nexus of magical power, and those who dwelt within its hallowed halls wielded immense power. One such night elf was Millicent Serene - a naturalist who willed the power of nature itself into potent artifacts she forged. The Fruit of Fertility was her crowning achievement; she used a specially prepared moonwell to grow an exotic and vibrant vine that was imbued with an aura of protection and growth. All of Eldre'Thalas flourished from its existence."] = "03c8882134b0a8844d0a79afd586e6a5",
		["Alas it always seems like it does. I - as did the rest of the Cenarion Circle - had assumed that Milli's creation was destroyed during the War of the Ancients. This, as I have come to learn, is far from correct. The Fruit of Fertility survived; though now it is known as the Felvine; It is being corrupted by the demonic lord of that section of Eldre'Thalas, Al-zin the Wild-shaper."] = "241387ef23ca4949b21c23ef34f8af01",
		["I; cannot begin to imagine, adventurer; All I know is that I am not going to allow it to happen. It will be destroyed - if not for our continued safety from demonic taint, then for the memory of Millicent Serene; Milli;This, my friend, this is where I hope you will come in."] = "42956452ca476d5d8f88fd4ec4cd7e5d"
	},
	["Loramus Thalipedes"] = {
		["Can you see them, mortal? No... I did not think you could. Sighted but sightless - it is your gift and your curse."] = "f00870b9a046eed91eb4d0128f2dcee7",
		["In the age of war, Razelikh the Defiler served as the most fearsome of Lord Kazzak's lieutenants. When the Legion was defeated and Kazzak forced back into the Tainted Scar, Razelikh was tasked by his master to secure the Blasted Lands.$B$BWhile the Alliance fought petty battles with the Horde over territory outside of the Blasted Lands, Razelikh was uniting the differing Shadow Council sects and the brutish Dreadmaul ogres of the land."] = "d1af7e5517ae83c4c66dff4c1ff060ca",
		["Tragically, it was Thrall's wisdom that finally sealed the bond between the demon lord and his minions. It was Trebor's regiment that served as the catalyst to unite the demon lord, the shadowsworn sects and the ogres. The lure of nearly unlimited power and the granting of immortal shock troops to each respective leader sealed the deal in blood. "] = "3726dcf3467f198a1a4e87d1350ab5d0",
		["What Sevine, Allistarj, and Grol did not realize was that just as their servants were bound to the land, so would they be... You see, the price for their own immortality was also imprisonment and eternal servitude under the command of Razelikh. The cruel cunning of Razelikh had emerged the victor once again. "] = "1d4b8f39810a29599c94b8d4568dc49f",
		["Their minds are now tainted, $r. Yes, even more so than before. They live only to serve and protect Razelikh. The amulet fragments they each hold are the key to summoning the demon lord. What you do not understand is that none of them can be harmed through any conventional means."] = "8d0a66ad0cd5f9f1896db2efcf7f3e6d",
		["Then let us pretend that you undergo the long and arduous task of creating the bane necessary to break through the demonic wards placed upon the triad. What would be your next course of action? To face the Defiler in his lair?$B$B<Loramus laughs.> "] = "f7c5603af9e4752420d6a1a348affa8e",
		["You freed Kirith from his suffering? Inconceivable; and now Trebor has sent you here to learn of demons and their minions? HA HA HA; be thankful the arcane pangs have finally dissipated, traveler. "] = "95c6699912b2514bb831b541821e0c2d"
	},
	["Finkle Einhorn"] = {
		["Whew... I need a smoke and the touch of a fine gnomish woman - not particularly in that order!$B$BI've been stuck inside the belly of that thing for months! What day is it anyway? Ah, nevermind. All that matters is that I'm finally out.$B$BWOOO HOOO!"] = "5f1f0e28e348cf72010f73f014cb9b70",
		["How?? Well, it's a long story."] = "6e90d3077653ad699d905c6ebe2aaf4e",
		["Alrighty then! So I was down at the lava pits of the Molten Span, testing out my lava suit. Everything was going great. I was even able to swim around in that stuff without suffering a single injury!$B$BSo there I am, minding my own business, doing a few backstrokes, when out of nowhere this thing swallows me up whole! Had it not been for my lava suit and built in food pellet dispenser, I would have been done for!"] = "7e23ebd49115fad0274189ded663c258",
		["Say, I sense a measure of disbelief in your voice - but yes, that's how it happened."] = "1d5dcce8ac2f04731c454fbfd07ec7a4",
		["I'm not out of the belly of this beast for more than two minutes and someone is already asking me about my bathroom behavior??? $G Mister:Missy;, I'd have smacked you silly for that question had you not been the one to rescue me!$B$BAnyhow! I'm grateful for the assistance. Maybe I can pay you back?"] = "71b68e27db937dc7dcf4766a94966110",
		["Well, maybe 'pay' isn't the best word to use. See, when I was stuck in the belly of that thing, I got to thinking:$B$BThis creature lives in hot, flaming magma and yet it doesn't take a lick of damage from the fire!$B$BIf only I could find a pristine hide from one of these beasts. I could take it back to my dear friend, Malyfous Darkhammer, in Everlook. If anyone could do anything with the hide of a beast like this, it would be him.  "] = "12bce043b0d0ba91f429d223b8e97e54",
		["So how about you deliver a message for me?"] = "22ee28d189fa3b49336e5fd6ae19e0a2"
	},
	["Vaelan"] = {
		["In decades past - of now ancient wars and conflicts - our kind was driven to the brink of extinction. Much we have endured, $r.$B$BThe onslaught of the Burning Legion. The Demon Soul. The Aspects divided. The ascension of Deathwing. The enslavement of our Queen, Alexstrasza, by the Dragonmaw.$B$BThrough it all, we have been the unshakable will of the dragons - the undaunted force that has fought to represent our waning existence in this world."] = "70ff6628453819c5b1c1d6d5eed119e7",
		["Do not bring it any closer, mortal. I can sense the evil coursing through the seal from where I stand.$B$BGive me a moment to inspect the item - hold it firmly."] = "0958c9f61564c247675031fbb4a44632",
		["Indeed. I stand before you in a form that you can comprehend, mortal. Surely, you could not bear to stand in the presence of the dragon known as Vaelastrasz.$B$B<Vaelan laughs.>$B$BShall I continue?"] = "8333270249e46a72656aa0258ec27a0a",
		["Perhaps I should tell you why I am here.$B$BDo you know of the Aspect, Deathwing? Or of his progeny, Nefarian and Onyxia?"] = "8e2703518fe6096cd0cf2fb34cc39fc7",
		["Deathwing, or Neltharion as he was once known, was the Aspect that embodied the strength of the world - granted almost limitless power over this mortal realm by the Titan shaper known as Khaz'goroth: Forger of the world.$B$BThrough treachery and deceit, the foul one convinced the four other Aspects to imbue an item, known as the Demon Soul, with their powers - greatly weakening them, forcing a division among the once great Aspects.  "] = "aad11ec70dd5748c7f88eda6509fec54",
		["Indeed. The item was ultimately destroyed and Deathwing nearly slain by the combined and renewed power of the four remaining Aspects. Where Deathwing is now is unknown. What we do know, however, is that one of his progeny, Nefarian, rules this citadel and wishes to continue where his father left off."] = "283edf106300c079a0397d8d37162308",
		["Before his banishment, Deathwing was attempting to create impure offspring. Half breeds that would not only be immune to the innate natural powers and abilities of their Aspects but also under the complete control of Deathwing.$B$BIt seems that where his father failed, Nefarian may have succeeded - at least partially.$B$BIt was Ysera, Aspect of Dreams, who saw the abominations and forced us to act. If these 'Chromatic' dragonkin exist, they must be destroyed."] = "7e08d0e98d66a73f420ce04d31cf6d67",
		["It is not our way, nor would it be possible. Nefarian is guarded by ancient wards, as old as the Aspects themselves. It is what prevents me from entering the inner sanctum of this citadel. The dark magic prevents any of the other flight to enter without being ordained... unless."] = "cfcdfa8b51b68b1a378949e2188ddecc",
		["It is possible for one, not of dragon kind, to obtain the Adorned Seal of Ascension and pass through the protected barrier. While possession of such an item would surely destroy me, perhaps you could utilize it and lower the barrier. "] = "6df067091aa33b9e13c67c654d250c87",
		["You must find one amongst the wretch in the lower portion of this citadel that has attained an Unadorned Seal of Ascension. It is a great honor for one of the lesser beings to obtain this item, as it is the first step in gaining access to the upper citadel and becoming one of Nefarian's elite guardsmen - the Blackhand legion. Find such an item and return it to me so that I may examine its properties. I will know how to proceed once my inspection of the seal is complete."] = "3665f98f37757be019cc201ddc735e97",
		["Be warned, mortal, it is exceptionally rare that one of the lesser clans in this citadel would hold such an item. Your search could take decades. I recommend you destroy these beasts without impunity."] = "c68826894514cd6d1e1162359ae8dbdd"
	},
	["Duthorian Rall"] = {
		["You will be tested many times by the darkness that surrounds our lands, $N. But to ensure you are always prepared, we will often ask tasks of you so you are at the height of your own power.$B$BGo with the Light, and remain virtuous."] = "e4250e1c3c43688f9b3d2e1a364a3df8"
	},
	["Aendel Windspear"] = {
		["The ghostly figure looks at you with mistrust in her eyes and remains silent. "] = "4061c55367c27adc0ed226af12745b9e",
		["I've come back to my old home so my knowledge may be passed on; Unlike the mindless undead around me, I've chosen this unlife for my own reasons.  The silithid are formidable opponents, adventurer. I've learned to respect them as much as I despise them.  Much of their deadliness comes from the strength and lightness of their chitin, which I've learned to work into armor; As we seem to have a common enemy I shall teach you my trade. "] = "7f5d30542c67e3589ac96d1203e198cd"
	},
	["Orgrimmar Grunt"] = {
		["Go to the Valley of Strength and look for the Bank of Orgrimmar to the south of the Sky Tower."] = "de018d301b4e085249577fc8a89d67e3",
		["Where did you think the Wind Rider Master would be?  Head to the top of The Sky Tower in the Valley of Strength!"] = "cc4117ef9993d932cfdf5c2d5a0aac94",
		["The Horde Embassy is in the Valley of Strength on the west side."] = "ad7770becb12827f26b1d5b82a4ff2cc",
		["Look for Innkeeper Grishka in the Valley of Strength.  Her inn is on the east side, north of the main city gates."] = "00b633d75ae1fa912014c48b4d72a8d9",
		["You can pick up your love letters outside the bank in the middle of the Valley of Strength."] = "fb937719904534d239772b47c9691613",
		["Your voice is hoarse from yelling huh?  Find the Orgrimmar Auction House in the Valley of Strength."] = "417370286b151c1e6b627c40033486ca",
		["Look for the Zeppelin Landing Tower outside of the city to the southeast."] = "a8b0e310b7ea81d891b881456c1b4b85",
		["Look for Sayoc and Hanashi at the Valley of Honor inside Arms of Legend.  Watch your tongue around them or Sayoc may decide to give a piece of you as a snack to Grinning Dog."] = "f14e7a16a04173f66ec54208b8075d5c",
		["Xon'cha will stable your extra pets.  Find him in the Valley of Honor at the stables between the arena and the Hunter's Hall.  Now begone!"] = "3b628861bb8d914e155855b588d14140",
		["You want the Hall of Legends. It's high above the Valley of Strength on the west side. If you're not an officer you can't get in, but you can still talk to Sergeant Ba'sha outside."] = "850ac64f7f167d902f2719a7a264e1cb",
		["How I yearn to join you in glorious battle, but instead I am stuck here on duty. Go to the Hall of the Brave in Orgrimmar's Valley of Honor and speak to Kartra Bloodsnarl. She will help you get to Alterac Valley. Make us proud $n!"] = "c27e0e605c808fe35bf8d463fcb93fbf",
		["You wish to help the Forsaken with their fight against the humans in Arathi Basin?  Then go to the Hall of the Brave and speak with Deze Snowbane."] = "957def183572c0ff0be47f3b6d97357b",
		["The Silverwing Sentinels are hardly what I would call honorable opponents. But if you are intent upon their slaughter $c, then seek out Brakgul Deathbringer in the Hall of the Brave."] = "366325a8cf5c601494582b95e291b2ea",
		["Shoot straight to the northwest section of the Valley of Honor.  There you will find the Hunter's Hall."] = "344a85e5f4a3c4c0738d729e077cd283",
		["What, you can't port there?  Go to the Darkbriar Lodge next to the lake in the Valley of Spirits, up above and to the west of the Valley of Strength."] = "0480a24b3e5541cef7fdcfa7e924deab",
		["Healing is for those who cannot endure pain.  However if you must, seek out the Spirit Lodge on the lake in the Valley of Spirits, up and above the Valley of Strength to the west."] = "1fa3c586ced557c3bdaea631e8cfb7ad",
		["Your search is almost completed.  Seek your truth in the entrance room of Thrall's Fortress in the Valley of Wisdom."] = "4c4de0e6ac7f3039bca0cbd2670d0cb8",
		["Don't let me catch you stealing anything!  Look for Shenthul and his Shadowswift Brotherhood in the underground Cleft of Shadow.  Find the tunnel leading down into it south of the Valley of Wisdom."] = "3419b9d9c140852751e092702d4189c0",
		["Didn't we just break free of the Burning Legion, and here you are messing with demons again?  Seek out the Darkfire Enclave in the underground cavern known as the Cleft of Shadow.  You'll find a tunnel down into it from The Drag."] = "6ca526bae354b66bd1503bce7976aa42",
		["Find the Hall of the Brave in the Valley of Honor and speak to Grezz Ragefist.  Let them know that I'll be reporting back in after my shift here."] = "5a9488292906cf0ad31d93ffe25beb12",
		["Potions and oils, these are things that Yelmak will teach you of if you are worthy.  Look for his shop in the middle of The Drag."] = "7b0772ebc9a5b235565acbb9ca7e647f",
		["Maybe Saru Steelfury will teach you to make an axe as good as mine some day.  Find him at The Burning Anvil in the Valley of Honor down the path to the right past Red Canyon Mining."] = "5b102304df6a5972309678eaa5a18e8b",
		["You'll want to learn from Zamja.  Head to Borstan's Firepit on the upper level of The Drag by taking the stairs on the left as you enter from the Valley of Strength."] = "44a2763d4f680bc0001187fa6341a692",
		["Can you enchant my axe?  I'll want a permanent.  Maybe later then.  Find Godan's Runeworks on the west end of The Drag near the Valley of Wisdom."] = "bf25367e52832564efb1dd6caa21d1c8",
		["You'll find that goblin and his toy shop in the Valley of Honor."] = "165d8a841850891e70fc714ffd1c96c4",
		["I guess someone needs to bandage us warriors up after the fighting.  Seek out Arnok at the Survival of the Fittest hut next to the Spirit Lodge in the Valley of Spirits.  Look up above and to the west of the Valley of Strength for a lake.  That's where he's at."] = "33f0cfbdedfb4540b75760e6e465a734",
		["Fishing is a sport for the old who have not died in battle!  Go find Lumak on the lake in the Valley of Honor."] = "92b7540e175ef2c3b49c54c673b9d465",
		["Ya man, you be wantin Jandi's Arboretum.  Did I just say that?  Glok'tar I must be tired!  Follow the wooden steps behind Asoran's Market in the Valley of Wisdom up into The Drag and you'll find Jandi's there on the upper level."] = "3671c2d0ba4effe6e38660426dbe0683",
		["Kodohide Leatherworkers is what you want.  Find it in the middle of The Drag."] = "e111a45dd1b4ebafd9df1ca761956498",
		["Makaru can be found day and night at Red Canyon Mining in the Valley of Honor, just off the lake."] = "88853fb8636d9394f72b0a90a6a91807",
		["It is good that you wish to honor your kills by putting their bodies to use.  Find Thuwd inside the Kodohide Leatherworks in the middle of The Drag."] = "d4b14b8c0f9d15bcced07f145ecb836c",
		["Clothing!?  That won't help you against good steel!  Bah, if you're sure you want to be a tailor go find Magar's Cloth Goods in The Drag."] = "baf1a758d45b8985d1030251537be382",
		["What are you looking for?"] = "8266cd096d9a7d4dd711797d8f2e5a97",
		["The Bank of Orgrimmar is in the Valley of Strength. Look for it north of the main entrance to the city."] = "212e40d6ce80b2898cb4fdfe269d8fc8",
		["Find the Wind Rider Master at the top of The Sky Tower in the Valley of Strength. Doras will make sure you find your way to the battle you seek."] = "93a2f22e1f33f3ffdce47cbbaf61d194",
		["You're looking for Urtrun Clanbringer in the Horde Embassy.  Find it on the west side of the Valley of Strength."] = "03ceedc5860622b707780ddc0511c9a2",
		["That's the second building on the right in the Valley of Strength north of the main city entrance.  Speak to Innkeeper Gryshka."] = "1de41f4e965cfc94d22343d0475a0f3d",
		["You'll find one of those outside the Bank of Orgrimmar in the middle of the Valley of Strength."] = "542c14614dfbd3390312467be541ca3d",
		["The Orgrimmar Auction House is in the Valley of Strength.  Look for it on the east side next to Boomstick Imports."] = "93d5501792fd7bf00086f5e8721832df",
		["Just outside the city's main gate is a signpost.  It will point you toward the zeppelin tower.  Speak to Zeppelin Master Frezza at the top of the tower."] = "474d8bad0a99fba5521a66f33ae95fbd",
		["Looking to learn how to use a new weapon?  Find Sayoc and Hanashi inside Arms of Legend in the Valley of Honor."] = "5b463270eaf8fe0cdc8999055fe2863b",
		["Go to the Valley of Honor and seek out Xon'cha near the stables."] = "385531b7454aebebc6629c7388c7e701",
		["Look for it high up on the west side of the Valley of Strength. They'll only let you in if you're an officer! Talk to Sergeant Ba'sha outside otherwise."] = "46cb8a389a5a9d73e0352ab8b4c21cdd",
		["Which battleground do you seek your glory in?"] = "1066a6b5a3b1549e992273d39339bc01",
		["Which trainer do you seek?"] = "435e0978ea935317a6ec45d3f61aeeb2",
		["Which profession?"] = "259ab151e0038a1a95938da40b06e30d",
		["If you are going to Alterac Valley then go speak to Kartra Bloodsnarl. You will find her inside the Hall of the Brave in the Valley of Honor."] = "06a3216259e7764bb8a396017059bef7",
		["Go to the Hall of the Brave.  You will find The Defiler, Deze Snowbane there to assist you in getting to Arathi Basin."] = "75c115b3dd217cf62f375238f7c1dfa3",
		["We must eliminate the elves and their cowardly Alliance from Warsong Gulch. Go to the Hall of the Brave in the Valley of Honor and speak with Brakgul Deathbringer if you have what it takes to aid the Horde."] = "03ca71bcffd2b34a7fadb0f99a4bb302",
		["Go to the Hunter's Hall in the Valley of Honor, west of the Coliseum.  Talk to Ormak Grimshot there."] = "aacc21678ac59705cafb28680f6364ab",
		["Speak to Pephredo at the Darkbriar Lodge in the Valley of Spirits, up above and to the west of the Valley of Strength."] = "bace675290d03c6a2b503572ec4cdd93",
		["Zayus and his priests are in the Spirit Lodge, which is in the Valley of Spirits.  Look for it on the lake up above and to west of the Valley of Strength."] = "14da5ae96a8bfd487274a88b73d94fa9",
		["You seek Kardris Dreamseeker.  She and the other shaman are in the entrance room to Thrall's Fortress in the Valley of Wisdom."] = "ebbefc3420f3bc944a14be4919fd1cfc",
		["Looking for Shenthul of the Shadowswift Brotherhood, huh?  In The Drag across from Droffers and Son Salvage look for a tunnel leading down into the Cleft of Shadow."] = "8e45d17b00de6c3c1c94a6cac4c7799f",
		["You seek Grol'dar and the Darkfire Enclave?  Find them in the underground cavern called the Cleft of Shadow.  There are two tunnels leading down into that cave, one just south of the Valley of Wisdom and the other from The Drag."] = "7e431d7cffa4d9b2dbb74f3ef9080447",
		["Speak to Grezz Ragefist in the Hall of the Brave, which is in the Valley of Honor.  Put in a good word for me!"] = "cf3a3acf39bd62ec559ce746e3f32fb9",
		["Look for Yelmak's Alchemy and Potions.  Find it in the middle of The Drag, west of the huge tree."] = "f33dbb86513908163e30e1f092e2cc19",
		["Talk to Saru Steelfury at The Burning Anvil.  Go to the Valley of Honor.  It's at the end of the path to the right of Red Canyon Mining."] = "a6622c6977802a3edb26edf4867ad1bb",
		["You want Zamja at Borstan's Firepit on the upper level of The Drag.  Go up the stairs on the left as you enter The Drag from the Valley of Strength."] = "f743b893dc4619ddf5a05cfc11910a62",
		["Godan's Runeworks is where you'll go.  Look for it on the west end of The Drag, right next to the Valley of Wisdom."] = "835abab3b623c29722deb24c552e5543",
		["Look for Nogg's Machine Shop in the Valley of Honor northeast of Red Canyon Mining."] = "ff5bd7ac4f5e6ae8280b728ff9382b71",
		["Arnok makes good bandages.  Find him at the Survival of the Fittest hut on the shore of the lake next to Spirit Lodge in the Valley of Spirits.  It's above and to the west of the Valley of Strength."] = "716695ed9c7f515b4ebb3edf37ea71d9",
		["That Lumak... always fishing instead of fighting.  You'll find him out on his dock on the lake in the Valley of Honor.  While you're there say hi to Shankys for me."] = "96df6f18aa4b33b9c1bbd0c31d0e6bf4",
		["Herbs... you need to speak to Jandi at her arboretum in The Drag.  There are some wooden steps behind Asoran's Market in the Valley of Wisdom.  Follow them to the upper level of The Drag and you'll find her."] = "129c4ab6d49d6f50c527167147e528ff",
		["Go to Kodohide Leatherworkers in The Drag. Ask for Kamari."] = "498db97c9535e29979704a4778eaf066",
		["Find Red Canyon Mining northeast of the lake in the Valley of Honor.  Speak to Makaru there."] = "7326db8251985f9c5b051a84eeb640c6",
		["Thuwd will show you how to skin your kills.  Look for him at Kodohide Leatherworkers in The Drag."] = "767a2d17ace785c4bde801ec49c65f59",
		["Magar's Cloth Goods is in The Drag.  Find him south of the huge tree next to the Kodohide Leatherworks."] = "c10aa5ec5fa6e5e96167f629e2799127"
	},
	["Bluffwatcher"] = {
		["You may shed yourself of your worldly possessions at the Thunder Bluff Bank on the lower rise."] = "bb2889c7bfa57a143417bd9b1f197fc1",
		["Ah, to soar with the great birds of the sky.  Seek out Tal at the top of the Winder Rider Roost.  He will steer you toward where you're going."] = "a71221b80997e8993fe99d8f65940c87",
		["A fellowship of kindred spirits can be a powerful force.  Krumn will help you to achieve this.  You will find him at the Thunder Bluff Civic Information center on the lower rise next to the lifts."] = "7428818296fb57ab2ba6a762f2e0d2d1",
		["Innkeeper Pala will help you rest your body and spirit.  You can find her in the building just south of the bank on the lower rise."] = "a76e86e6fc61fee2e4a3508cf1d715f5",
		["I believe I noticed a new shipment of mail being delivered not too long ago.  You'll find the mailbox just outside the Thunder Bluff Bank on the lower rise."] = "4953668f5dcca129474b758d1d23b145",
		["The auction house can be found on the central spire of Thunder Bluff.  Search near the bottom of the Windrider's Tower. May your ancestors watch over you."] = "a4a9ad83a2b44afa7328bfec39dea3c7",
		["None are as skilled in the use of weapons as Ansekhwa.  It is said that he is guided by the spirits of the finest warriors of our honored ancestors.  Seek him out on the lower rise and he will teach you what you want to know."] = "4113d427578d33dd0d7cc5960d9e551b",
		["The concern that you show for the welfare of your animal companions is commendable.  Bulrug, on the lower rise, can help you with that.  Seek him out between the bank and the inn."] = "d7325e94b3d82c25fc436cfe7d51f3f0",
		["There is one that I know of here in Thunder Bluff that can aid you in your journey to Alterac Valley. On the Hunter Rise look for Taim Ragetotem. May you find what you are looking for $n."] = "32652d64d7ec3c956ec22966227d3aad",
		["You wish to aid The Defilers in their fight against The League of Arathor in Arathi Basin?  Very well, you should ask Martin Lindsey for his assistance then.  Look for him in the Pools of Vision."] = "da5ea3194230fd515aa40fc906d898ab",
		["Such needless strife, but if the elves of Silverwing Hold will not speak to us in peace, then what alternative do they leave us? Seek out the aid of Kergul Bloodaxe on the Hunter Rise to get to Warsong Gulch."] = "7b590df5fa47f42b00a668a61d2d41b9",
		["Greetings honored one.  Turak Runetotem and the other druids have been expecting you at the Hall of Elders on Elder Rise."] = "5756887f0cd1cbab07deea21bfd1aeb8",
		["Any friend of the animals is a friend of mine.  The Hunter's Hall is what you seek.  It sits atop the Hunter Rise."] = "cd34633c29559796c6ebc619f7cdc14a",
		["Very sad to think what has befallen those poor undead souls.  You can find Archmage Shymm reflecting near the Pools of Vision under the Spirit Rise."] = "625f49a102fa08e5850ceb7e193dfaaf",
		["Despite their tragedy the Undead have come all this way to aid us.  I only hope that we can be as helpful to them.  Seek out Father Cobb near the Pools of Vision under the Spirit Rise."] = "90d649ee3e1d08c27a8665c6bdeff359",
		["The Earth Mother calls and you answer.  You will find the Hall of Spirits on the Spirit Rise."] = "dfd2bbc7b4882c8ae2435868f54dce8f",
		["Strong of body and spirit.  There can be no stronger combination!  Find your destiny with Sark Ragetotem in the Hunter's Hall."] = "9f80018ebca95bca3d012c9885917333",
		["The herbs found in nature can be a powerful ally when combined with respect.  You will want to seek out Bena at her alchemy shop on the middle rise to further your training."] = "599c6d8be27d0c47d6ed586b58d5e540",
		["Metal, as with all things, should be used in balance with nature.  Karn Stonehoof has a smithy setup near the pond on the lower rise.  Seek out his wisdom."] = "e6ee92e9034e719f370e30f576c15eda",
		["You honor the spirits of the animals you must slay by not letting them go to waste.  Aska Mistrunner will show you how.  She has a kitchen on the high rise."] = "9e2f8a46117e84f56a1520a66a6bde35",
		["The profession of Enchanting displays the cycle of destruction and creation that is at the heart of nature.  Teg at the Dawnstrider Enchanters on the middle rise will show you how."] = "c88c9780cf6c0a23744737daab1c43fe",
		["Life is a struggle, and the saying that which does not kill you makes you stronger is not always true.  Sometimes wounds act slowly, which is why we have bandages.  Pand Stonebinder of the Spirit Rise can teach you the art of First Aid."] = "4d9ce77b1fd1d043523dd81e104c633b",
		["Kah Mistrunner at Mountaintop Bait & Tackle on the high rise will show you the way to find inner peace and serenity while fishing for your next meal."] = "c00a4b671e155d6fa7a2d4aa63e871fb",
		["Nature provides all that we need.  Speak to Komin Winterhoof at Holistic Herbalism on the middle rise."] = "0e3a1c24f70f1c359a96057de011b71d",
		["There is a symmetry in the idea of the hide of your enemy providing you with protection.  To further your leatherworking skills look for Una inside the Thunder Bluff Armorers on the middle rise."] = "a1d048a682603a6da0676d45f85019cb",
		["The Earth Mother holds many secrets and Brek Stonehoof can help you to discover some of them.  You will find him on the lower rise at Stonehoof Geology."] = "9c03014605b27c25c059f0223bc21ad6",
		["Every scrap used makes us less wasteful and brings us closer to the Earth Mother.  Mooranta can show you the way.  Seek her just outside the Thunder Bluff Armorers on the middle rise."] = "1697153761e0b67c57f1cdd4dc2f2c12",
		["Clothing the tribe is as important a job as any other.  You should look for Tepa inside Thunder Bluff Armorers.  She has a natural way with the needle."] = "63954ad79a181f4bdebcb1e87ea78d14",
		["What are you looking for?"] = "b3d11178772212cc804676804bb92ca1",
		["The Thunder Bluff Bank can be found on the lower rise."] = "625203147fa733c66de63ce3f3252013",
		["The Wind Rider Roost is atop the totem stairway in the center of town."] = "16b85a7fda02544a6b24467f4130d30f",
		["Krumn is the bull you are looking for. He can be found on the lower rise at Thunder Bluff Civic Information."] = "0c6cb2a334460da852eecdbb7a3eb5c1",
		["Look for Innkeeper Pala in the building just south of the Thunder Bluff Bank on the lower rise."] = "8f087943366a3acf764b32af4c3ded23",
		["You can find a mailbox just outside the Thunder Bluff Bank on the lower rise."] = "0be0166409128e852e0cf07097c3b1cc",
		["It is found on the lowest section of Thunder Bluff.  Search near the bank.  It is not far from there."] = "959837cc6b3520206fd7ffcd50a3fc7a",
		["Ah, you seek the wisdom of Ansekhwa.  Look for him on the lower rise at Thunder Bluff Weapons."] = "1289a558c033b0924050a149cd96fe87",
		["It is the assistance of Bulrug that you need.  You will find him outside on the lower rise standing between the inn and the Thunder Bluff Bank."] = "5249bd4ce3fc5b36c84b65c6cdbaac96",
		["And to which battleground do you wish to journey?"] = "1d738815ffbfa1178b5cebf27d5e3cf0",
		["Which trainer do you seek?"] = "c5fec459a17d0b54dc8cfb9f0c9066ae",
		["Which profession?"] = "4a850dc32d00c265e503622c595cebf4",
		["Then it is to Taim Ragetotem that you must speak. Seek him out on the Hunter Rise."] = "b26bc8fc22a99ad20945a9589f5b955d",
		["You may seek out Martin Lindsey inside the Pools of Vision, underneath the Spirit Rise.  He will assist you on your way to Arathi Basin."] = "3de798b62a6a7c9477fb4ead6227ff5c",
		["Kergul Bloodaxe on the Hunter Rise stands ready to help you get to Warsong Gulch."] = "8dd5ae8dd52efbfbadf578cc9ba63982",
		["Seek out Turak Runetotem in the Hall of Elders on the Elder Rise."] = "f32f1f8317df644d79d3324fc75752ef",
		["Ahh, you will need to make your way over to the Hunter's Hall then. Several great hunters like Holt Thunderhorn can be found there on the Hunter Rise."] = "ec41eb4745bf50e326e8e13f25e45b8f",
		["A follower of the arcane are you?  Hmph!  Very well then... you can find them around the Pools of Vision underneath the Spirit Rise."] = "337db40ce448a7dc218d2910d441596a",
		["Father Cobb will be the one you want to talk to. He can be found under the Spirit Rise in the Pools of Vision cave."] = "764977ab49461a0e2f73e5c89e64d7bb",
		["The Hall of Spirits is where our shamans call home.  You can find it on the Spirit Rise.  May your ancestors watch over you."] = "26cdb9ef81f934c56123ecd5f8f82223",
		["Aspiring to join our ranks one day?  Sark Ragetotem can help you on your way.  He's in the Hunter's Hall."] = "da0f47520f4f0e59ff8825cae6d258b6",
		["Then head over to Bena's Alchemy on the middle rise and talk to Bena herself.  She will be able to help you master the art of potion brewing."] = "9c3a8733672857571a79608e45334e15",
		["Looking to learn how to work an anvil and hammer, eh?  Karn Stonehoof can teach you how.  He has a smithy set up on the lower rise by the pond."] = "b3ac26184e7b679b5f3a5fd050ceed51",
		["There is no finer cook in Thunder Bluff than Aska Mistrunner.  Mmmmm, I can smell what she is cooking from here.  Head over to her kitchen located on the high rise.  Drat... now I am hungry."] = "f62291a619a18dcacc69b5f64e8dc599",
		["Check out Dawnstrider Enchanters on the middle rise then.  Teg will be more than happy to help you in whatever way he can."] = "9daecfcdaaa5812a8e8e882f46b515a2",
		["First Aid is always a nice skill to have.  Many a time during battle has it saved my hide.  Visit Spiritual Healing on the Spirit Rise.  Pand Stonebinder can teach you all you need to know to save your hide as well."] = "404195be7635731d800fe49c72496fde",
		["Don't blame you for taking up fishing.  Mulgore has some the best fishing spots in Southern Kalimdor and Mountaintop Bait & Tackle on the high rise has all of the gear you'll need to take advantage of it.  Tell Kah Mistrunner that I sent ya!"] = "fedcf5e7226755c1e4b423ea45d0b484",
		["Komin Winterhoof at Holistic Herbalism is the one you want to talk to then.  He can be found on the middle rise."] = "83473bcdaf1b33eec50ef89c07b8748c",
		["Go see Una at Thunder Bluff Armorers then.  It can be found on the middle rise."] = "3ae20e97dad81c4d151a6d8c0b8448c7",
		["Brek Stonehoof can be found at Stonehoof Geology on the lower rise and can teach you the proper way to harvest precious ores and gems."] = "ab35cc7d314a40c2e9345c2f6bd27c2f",
		["Mooranta can help you learn skinning.  She can be found just outside the Thunder Bluff Armorers on the middle rise."] = "e7af07864db4b2551b191f075ac7869a",
		["Tepa is renown for her clothwork.  She can be found at Thunder Bluff Armorers on the middle rise."] = "2a0854c8bb2974724fa986a879759c63"
	}
}
