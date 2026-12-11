------------------------------------------------------
-- HuntersHelper_Families.lua
--
-- Vanilla Plus: every pet family has a skill of its own and strengths of its own. The numbers
-- here are the game's own, read from Vanilla Plus' patch-3.MPQ (Spell.dbc and
-- SkillLineAbility.dbc, 2026-12-11): the family skill on each family's skill line, and each
-- family's "Tamed Pet Passive (DND) Hunt" spell for its strengths. (The community wiki's table
-- is one lower on every strength, e.g. Bear +24% health for the game's +25%, and gives Bash and
-- Devour longer cooldowns than the game's 45 sec and 2 min.)
--
-- Shown only when asked for, never on every beast's tooltip:
--   /hh pet            the targeted beast (or your pet), or every family when nothing is targeted
--   /hh pet <family>   one family, e.g. /hh pet bear
--   Beast Lore         two short lines under its tooltip
------------------------------------------------------

FHH_FAMILY_SKILL_LABEL = "Family skill:";
FHH_FAMILY_LABEL = "Family:";

FHH_FAMILY_INFO = {
	["Bat"] = {
		skill = "Sonic Burst",
		text = { "Damages enemies within 10 yards and", "silences them for 4 sec." },
		cd = "1 min", focus = 60,
		stats = "+10% damage, -5% armor, +10% speed",
	},
	["Bear"] = {
		skill = "Bash",
		text = { "Stuns the target for 3 sec." },
		cd = "45 sec", focus = 35,
		stats = "+5% damage, +5% armor, +25% health",
	},
	["Boar"] = {
		skill = "Charge",
		text = { "Charges an enemy and pins it for 1.5 sec;", "the next attack gets +50/100/180/250/390/550", "attack power." },
		ranks = "1, 12, 24, 36, 48, 60",
		cd = "25 sec", focus = 35,
		stats = "-10% damage, +9% armor, +4% health",
	},
	["Carrion Bird"] = {
		skill = "Dispatch",
		text = { "Finishes off a wounded enemy. Only on", "enemies at 20% health or less." },
		focus = 60,
		stats = "+15% damage, +5% armor, -10% health",
	},
	["Cat"] = {
		skill = "Prowl",
		text = { "Stealth, moving 40/35/30% slower. The first", "attack from stealth deals +60/115/175% damage.", "Lasts until cancelled." },
		ranks = "30, 40, 50",
		cd = "10 sec", focus = 40,
		stats = "+10% damage, -5% armor, +5% crit",
	},
	["Crab"] = {
		skill = "Hamstring",
		text = { "Slows the enemy's movement by 40% for 8 sec." },
		cd = "15 sec", focus = 35,
		stats = "-10% damage, +25% armor, +1.5 resist per level",
	},
	["Crocolisk"] = {
		skill = "Devour",
		text = { "Stuns the enemy for 6 sec, damaging it", "while the crocolisk heals." },
		cd = "2 min", focus = 40,
		stats = "+5% damage, +15% armor, +5% health",
	},
	["Gorilla"] = {
		skill = "Thunderstomp",
		text = { "87-101/117-137/150-176 Nature damage to", "enemies within 8 yards, slowing them by 30%", "for 10 sec. High threat." },
		ranks = "30, 40, 50",
		cd = "10 sec", focus = 60,
		stats = "-5% damage, +5% armor, +15% health",
	},
	["Hyena"] = {
		skill = "Pack Tactics",
		text = { "Party members within 15 yards get +15%", "movement and +3% attack speed for 10 sec." },
		cd = "10 sec", focus = 60,
		stats = "+5% damage, +5% armor, +5% health",
	},
	["Owl"] = {
		skill = "Varmint Hunt",
		text = { "Reveals hidden and invisible enemies", "within 30 yards for 10 sec." },
		cd = "2 min", focus = 20,
		stats = "+10% damage, -5% armor, +15% speed",
	},
	["Raptor"] = {
		skill = "Frenzy",
		text = { "+5% attack speed for 15 sec, stacking up", "to 5 times." },
		cd = "10 sec", focus = 60,
		stats = "+15% damage, +3% armor, -5% health",
	},
	["Scorpid"] = {
		skill = "Scorpid Poison",
		text = { "10/15/30/40 Nature damage over 10 sec,", "stacking up to 10 times. High threat." },
		ranks = "8, 24, 40, 56",
		cd = "4 sec", focus = 30,
		stats = "-5% damage, +20% armor, +10% health",
	},
	["Spider"] = {
		skill = "Sticky Web",
		text = { "Roots an enemy for 10 sec. Any damage", "breaks it." },
		cd = "1 min", focus = 25,
		stats = "+15% damage, +5% armor, +10% hit",
	},
	["Tallstrider"] = {
		skill = "Battle Squawk",
		text = { "Group members within 30 yards get +5%", "attack and casting speed for 2 min." },
		cd = "5 min",
		stats = "+5% damage, +20% speed, +15% health",
	},
	["Turtle"] = {
		skill = "Shell Shield",
		text = { "Takes 30% less damage but cannot move.", "Lasts until cancelled." },
		level = 20,
		stats = "-15% damage, +30% armor, +50% block",
	},
	["Wind Serpent"] = {
		skill = "Lightning Breath",
		text = { "13-17/25-32/43-53/62-76/94-110/122-140", "Nature damage to one target." },
		ranks = "1, 12, 24, 36, 48, 60",
		focus = 50,
		stats = "+10% damage, -5% armor, immune to slows",
	},
	["Wolf"] = {
		skill = "Furious Howl",
		text = { "Party members within 15 yards deal", "+12-15/24-30/36-46/58-74 damage on their", "next physical attack (10 sec)." },
		ranks = "10, 24, 40, 56",
		cd = "10 sec", focus = 60,
		stats = "-5% damage, +5% armor, immune to fear",
	},
};

-- other names people use for a family (the wiki's among them), without spaces
FHH_FAMILY_ALIASES = {
	crocodile = "Crocolisk", croc = "Crocolisk",
	scorpion = "Scorpid",
	tailstrider = "Tallstrider", strider = "Tallstrider",
	serpent = "Wind Serpent",
	carrion = "Carrion Bird", vulture = "Carrion Bird", bird = "Carrion Bird",
	gorillas = "Gorilla", wolves = "Wolf", bats = "Bat", bears = "Bear", boars = "Boar", cats = "Cat",
	crabs = "Crab", hyenas = "Hyena", owls = "Owl", raptors = "Raptor", spiders = "Spider", turtles = "Turtle",
};

local GOLD = NORMAL_FONT_COLOR_CODE or "|cffffd100";
local WHITE = HIGHLIGHT_FONT_COLOR_CODE or "|cffffffff";
local CLOSE = FONT_COLOR_CODE_CLOSE or "|r";

local function Plain(text)
	local plain = string.gsub(string.lower(text), "[%s%-]", "");
	return plain;
end

-- the family a name means (its own name in any case, or another name for it), or nil
function FHH_FamilyKey(name)
	if (name == nil or name == "") then return nil; end
	local wanted = Plain(name);
	for family in pairs(FHH_FAMILY_INFO) do
		if (Plain(family) == wanted) then return family; end
	end
	return FHH_FAMILY_ALIASES[wanted];
end

function FHH_FamilyNames()
	local names = {};
	for family in pairs(FHH_FAMILY_INFO) do
		table.insert(names, family);
	end
	table.sort(names);
	return names;
end

-- a family's lines into a tooltip; compact: the two short lines under Beast Lore
function FHH_AddFamilyLines(tooltip, family, compact)
	local info = FHH_FAMILY_INFO[family];
	if (info == nil) then return false; end
	if (compact) then
		local cd = "";
		if (info.cd) then cd = " (" .. info.cd .. " cooldown)"; end
		tooltip:AddLine(GOLD .. FHH_FAMILY_SKILL_LABEL .. CLOSE .. " " .. WHITE .. info.skill .. CLOSE .. cd, 0.8, 0.8, 0.8);
		tooltip:AddLine(GOLD .. FHH_FAMILY_LABEL .. CLOSE .. " " .. info.stats, 0.8, 0.8, 0.8);
		return true;
	end
	tooltip:AddLine(GOLD .. FHH_FAMILY_SKILL_LABEL .. CLOSE .. " " .. WHITE .. info.skill .. CLOSE);
	for i = 1, table.getn(info.text) do
		tooltip:AddLine(info.text[i], 0.9, 0.9, 0.9);
	end
	local costs = {};
	if (info.cd) then table.insert(costs, info.cd .. " cooldown"); end
	if (info.focus) then table.insert(costs, info.focus .. " " .. (FOCUS or "Focus")); end
	if (table.getn(costs) > 0) then
		tooltip:AddLine(table.concat(costs, ", "), 0.6, 0.6, 0.6);
	end
	if (info.ranks) then
		tooltip:AddLine("Ranks at pet level " .. info.ranks, 0.6, 0.6, 0.6);
	elseif (info.level) then
		tooltip:AddLine("From pet level " .. info.level, 0.6, 0.6, 0.6);
	end
	tooltip:AddLine(" ");
	tooltip:AddLine(GOLD .. FHH_FAMILY_LABEL .. CLOSE .. " " .. WHITE .. info.stats .. CLOSE);
	return true;
end

-- the window: ItemRefTooltip, the one a clicked link opens (pfQuest and ShaguTweaks open their
-- quest links there too), so it looks like the rest of the interface, moves and has its close
-- button. The same thing asked for again closes it.
local function Open(key)
	if (ItemRefTooltip:IsVisible() and ItemRefTooltip.fhhKey == key
		and ItemRefTooltipTextLeft1 and ItemRefTooltipTextLeft1:GetText() == ItemRefTooltip.fhhTitle) then
		HideUIPanel(ItemRefTooltip);
		return false;
	end
	ShowUIPanel(ItemRefTooltip);
	ItemRefTooltip:SetOwner(UIParent, "ANCHOR_PRESERVE");
	ItemRefTooltip.fhhKey = key;
	return true;
end

local function Done(title)
	ItemRefTooltip.fhhTitle = title;
	ItemRefTooltip:Show();
end

function FHH_ShowPetInfo(arg)
	arg = string.gsub(arg or "", "^%s*(.-)%s*$", "%1");

	-- a family by name
	if (arg ~= "") then
		local family = FHH_FamilyKey(arg);
		if (family == nil) then
			GFWUtils.Print(GFWUtils.Hilite(arg) .. " is not a pet family. Families: " .. table.concat(FHH_FamilyNames(), ", ") .. ".");
			return;
		end
		if (not Open("family:" .. family)) then return; end
		ItemRefTooltip:AddLine(family, 1, 1, 1);
		ItemRefTooltip:AddLine(" ");
		FHH_AddFamilyLines(ItemRefTooltip, family);
		Done(family);
		return;
	end

	-- the targeted beast, or your pet
	if (UnitExists("target")) then
		local family = UnitCreatureFamily("target");
		local name = UnitName("target");
		if (family == nil or FHH_FAMILY_INFO[family] == nil) then
			GFWUtils.Print(GFWUtils.Hilite(name or "?") .. " has no pet family. " .. GFWUtils.Hilite("/hh pet <family>") .. " shows a family, " .. GFWUtils.Hilite("/hh pet") .. " with nothing targeted shows them all.");
			return;
		end
		if (not Open("target:" .. (name or "") .. ":" .. family)) then return; end
		ItemRefTooltip:AddLine(name, 1, 1, 1);
		local level = UnitLevel("target");
		local template = UNIT_TYPE_LEVEL_TEMPLATE or "Level %d %s";
		local levelLine;
		if (level and level > 0) then
			levelLine = string.format(template, level, family);
		else
			-- a skull: "Level ?? Bear" (the template wants a number)
			levelLine = string.format((string.gsub(template, "%%d", "??")), family);
		end
		ItemRefTooltip:AddLine(levelLine, 0.8, 0.8, 0.8);
		ItemRefTooltip:AddLine(" ");
		FHH_AddFamilyLines(ItemRefTooltip, family);
		-- the abilities Hunter's Helper knows this beast teaches (green: new to you)
		if (not UnitPlayerControlled("target")) then
			local creepName = GFWTable.KeyOf(FHH_Localized, name) or name;
			local abilitiesText = FHH_AbilitiesText(creepName);
			if (abilitiesText) then
				ItemRefTooltip:AddLine(" ");
				ItemRefTooltip:AddLine(GFWUtils.LtY(string.format(PET_SPELLS_TEMPLATE, abilitiesText)), 1, 1, 1);
			end
		end
		Done(name);
		return;
	end

	-- nothing targeted: every family and its skill
	if (not Open("all")) then return; end
	local title = "Pet families";
	ItemRefTooltip:AddLine(title, 1, 1, 1);
	ItemRefTooltip:AddLine(" ");
	local names = FHH_FamilyNames();
	for i = 1, table.getn(names) do
		ItemRefTooltip:AddLine(GOLD .. names[i] .. CLOSE .. "  " .. WHITE .. FHH_FAMILY_INFO[names[i]].skill .. CLOSE);
	end
	ItemRefTooltip:AddLine(" ");
	ItemRefTooltip:AddLine("/hh pet <family> for one family", 0.6, 0.6, 0.6);
	Done(title);
end
