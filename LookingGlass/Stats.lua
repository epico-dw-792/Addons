--[[
    Looking Glass: the pages (Character, Pet, Honor) and the figures.

    1.1: everything at once on the page: the attributes as a chart in the middle of your gear, your
    health, mana (or rage, energy) and experience under it, and under the gear Melee, Ranged, Spell
    and Defense side by side, then the resistances. The pages are the tabs under the window.

    Every figure is the game's own: Blizzard's character window works them out the same way (the
    attributes and their buffs, armor and what it takes off a hit, damage, speed and damage per
    second, attack power, weapon skill, defense, resistances). The crit chance is the one the game
    writes on the spellbook's Attack (and Auto Shot, Shoot or Throw, where it writes one); dodge,
    parry and block are the game's own figures where the client gives them. Hit, spell damage and
    healing, spell hit and crit and mana per 5 seconds have no figure in 1.12: they are added up
    from your gear's own lines and say so. Nothing is estimated.
--]]

local LG = LookingGlass
local F = Folio
local getn, tinsert = table.getn, table.insert
local mfloor, mceil, mmax = math.floor, math.ceil, math.max

local CW = LG.CW
local MID = CW / 2          -- the middle of the page (the chart's column on the Character page)
local RIGHT = 384           -- the right column of blocks
local BLOCK_W = 344

local char, pet, honor = LG.pages.char, LG.pages.pet, LG.pages.honor

-- ------------------------------------------------------------
-- small helpers
-- ------------------------------------------------------------

local function Colour(pos, neg)
	if neg and neg < 0 then return LG.RED end
	if pos and pos > 0 then return LG.GREEN end
	return nil
end

-- "120 (115 +5)": a figure with its buffs, as Blizzard's tooltip writes it
local function WithBuffs(shown, base, pos, neg)
	if (pos or 0) == 0 and (neg or 0) == 0 then return tostring(shown) end
	local s = shown .. " (" .. base
	if (pos or 0) > 0 then s = s .. " +" .. pos end
	if (neg or 0) < 0 then s = s .. " " .. neg end
	return s .. ")"
end

-- base, positive and negative buffs as Blizzard's PaperDollFormatStat shows them
local function Formatted(base, pos, neg)
	local shown = mmax(0, base + pos + neg)
	return shown, WithBuffs(shown, base, pos, neg)
end

local function Pct(v) return string.format("%.2f%%", v) end
local GEAR_TIP = "Added up from your gear's own lines (Equip, Set, enchantments). Talents and buffs are not in it: the game gives no figure for this in 1.12."

local function Place(f, parent, x, y)
	f:ClearAllPoints()
	f:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
	return f
end

-- a heading centred on x
local function MidHeading(parent, text, x, y, width)
	local h = LG.Heading(parent, text, width)
	h.text:SetJustifyH("CENTER")
	h.text:SetWidth(width)
	Place(h, parent, x - width / 2, y)
	return h
end

-- the resistances: the game's own icons, and the figures beside them
local RES = { { 2, 0, 0.11328125 }, { 3, 0.11328125, 0.2265625 }, { 4, 0.33984375, 0.453125 },
	{ 5, 0.453125, 0.56640625 }, { 6, 0.2265625, 0.33984375 } }   -- fire, nature, frost, shadow, arcane
local function Resists(parent, y)
	local f = CreateFrame("Frame", nil, parent)
	f:SetWidth(CW)
	f:SetHeight(26)
	Place(f, parent, 0, y)
	f.title = LG.Ink(f, 16, LG.INK_TITLE, LG.TITLE_FONT)
	f.title:SetPoint("LEFT", f, "LEFT", 4, 0)
	f.title:SetText("Resistances")
	f.icons = {}
	local i
	for i = 1, 5 do
		local b = CreateFrame("Button", nil, f)
		b:SetWidth(96)
		b:SetHeight(24)
		b:SetPoint("LEFT", f, "LEFT", 150 + (i - 1) * 116, 0)
		b.icon = b:CreateTexture(nil, "ARTWORK")
		b.icon:SetTexture("Interface\\PaperDollInfoFrame\\UI-Character-ResistanceIcons")
		b.icon:SetTexCoord(0, 1, RES[i][2], RES[i][3])
		b.icon:SetWidth(22)
		b.icon:SetHeight(22)
		b.icon:SetPoint("LEFT", b, "LEFT", 0, 0)
		b.text = LG.Ink(b, 14, LG.INK)
		b.text:SetPoint("LEFT", b.icon, "RIGHT", 7, 0)
		b.id = RES[i][1]
		b:SetScript("OnEnter", function()
			GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
			GameTooltip:SetText(this.tipText or "", 1, 1, 1)
			GameTooltip:Show()
		end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
		f.icons[i] = b
	end
	function f:Set(unit)
		local k
		for k = 1, 5 do
			local b = self.icons[k]
			local base, total, pos, neg = UnitResistance(unit, b.id)
			total = total or 0
			b.text:SetText(total)
			if neg and pos and math.abs(neg) > pos then LG.Paint(b.text, LG.RED)
			elseif pos and neg and pos > math.abs(neg) then LG.Paint(b.text, LG.GREEN)
			else LG.Paint(b.text, LG.INK) end
			b.tipText = (getglobal("RESISTANCE" .. b.id .. "_NAME") or "") .. " " .. total
		end
	end
	return f
end

-- health and the unit's power, and their bars
local POWER = { [0] = { "Mana", 0.25, 0.50, 1.00 }, [1] = { "Rage", 0.85, 0.12, 0.10 },
	[2] = { "Focus", 1.00, 0.50, 0.25 }, [3] = { "Energy", 1.00, 0.85, 0.10 } }
local function SetBars(health, power, unit)
	local hp, hpMax = UnitHealth(unit) or 0, UnitHealthMax(unit) or 0
	health:SetValue(hp, hpMax)
	health:SetText("Health  " .. hp .. " / " .. hpMax)
	local p = POWER[UnitPowerType(unit) or 0] or POWER[0]
	local mp, mpMax = UnitMana(unit) or 0, UnitManaMax(unit) or 0
	power:SetColor(p[2], p[3], p[4])
	power:SetValue(mp, mpMax)
	power:SetText(p[1] .. "  " .. mp .. " / " .. mpMax)
end

-- ------------------------------------------------------------
-- the figures
-- ------------------------------------------------------------

local STAT_NAME = { "Strength", "Agility", "Stamina", "Intellect", "Spirit" }

-- the spellbook writes some chances on its own spells: "Attack" (melee crit), and for ranged
-- weapons "Auto Shot", "Shoot" or "Throw" where it writes one. Their places are kept until the
-- spellbook changes.
local scan = CreateFrame("GameTooltip", "LookingGlassSpellScan", nil, "GameTooltipTemplate")
local spellAt
local CRIT_SPELLS = { Attack = "melee", ["Auto Shot"] = "ranged", Shoot = "ranged", Throw = "ranged" }
local function SpellCrit(kind)
	if not spellAt then
		spellAt = {}
		local n = 1
		while true do
			local name = GetSpellName(n, BOOKTYPE_SPELL or "spell")
			if not name then break end
			local k = CRIT_SPELLS[name]
			if k and not spellAt[k] then spellAt[k] = n end
			n = n + 1
		end
	end
	local at = spellAt[kind]
	if not at then return nil end
	scan:SetOwner(WorldFrame, "ANCHOR_NONE")
	scan:ClearLines()
	scan:SetSpell(at, BOOKTYPE_SPELL or "spell")
	local j
	for j = 1, scan:NumLines() or 0 do
		local line = getglobal("LookingGlassSpellScanTextLeft" .. j)
		local text = line and line:GetText()
		if text then
			local _, _, v = string.find(text, "([%d%.]+)%% chance to crit")
			if v then return tonumber(v) end
		end
	end
	return nil
end
function LG.ForgetSpells() spellAt = nil end

local function DamageRows(list, unit, ranged)
	local speed, minD, maxD, pos, neg, pct, off
	if ranged then
		speed, minD, maxD, pos, neg, pct = UnitRangedDamage(unit)
	else
		local offS, omin, omax
		speed, offS = UnitAttackSpeed(unit)
		minD, maxD, omin, omax, pos, neg, pct = UnitDamage(unit)
		if offS and omin and omax then off = { omin, omax, offS } end
	end
	if not speed or speed <= 0 or not minD then return end
	pct = pct or 1
	local bmin = (minD / pct) - pos - neg
	local bmax = (maxD / pct) - pos - neg
	local full = ((bmin + bmax) * 0.5 + pos + neg) * pct
	local dps = mmax(full, 1) / speed
	local bonus = full - (bmin + bmax) * 0.5
	local c = bonus > 0 and LG.GREEN or (bonus < 0 and LG.RED) or nil
	tinsert(list, { "Damage", mmax(mfloor(minD), 1) .. " - " .. mmax(mceil(maxD), 1), nil, c })
	tinsert(list, { "Speed", string.format("%.2f", speed) })
	tinsert(list, { "Damage per second", string.format("%.1f", dps) })
	if off then
		local omin = (off[1] / pct) - pos - neg
		local omax = (off[2] / pct) - pos - neg
		local ofull = ((omin + omax) * 0.5 + pos + neg) * pct
		tinsert(list, { "Off hand", mmax(mfloor(off[1]), 1) .. " - " .. mmax(mceil(off[2]), 1),
			string.format("Speed %.2f, %.1f damage per second", off[3], mmax(ofull, 1) / off[3]) })
	end
end

local function Melee()
	local list = {}
	local sum = LG.gearSum or {}
	DamageRows(list, "player", false)
	local base, pos, neg = UnitAttackPower("player")
	local ap, apTip = Formatted(base, pos, neg)
	tinsert(list, { "Attack power", ap, apTip .. "\n" .. string.format(MELEE_ATTACK_POWER_TOOLTIP or "%.1f", ap / (ATTACK_POWER_MAGIC_NUMBER or 14)), Colour(pos, neg) })
	local skill, mod = UnitAttackBothHands("player")
	mod = mod or 0
	if skill then tinsert(list, { "Weapon skill", skill + mod, WithBuffs(skill + mod, skill, mod > 0 and mod or 0, mod < 0 and mod or 0), Colour(mod, mod) }) end
	local crit = SpellCrit("melee")
	if crit then tinsert(list, { "Crit chance", Pct(crit), "The game's own figure, from the spellbook's Attack." }) end
	tinsert(list, { "Hit from gear", "+" .. (sum.hit or 0) .. "%", GEAR_TIP })
	return list
end

local function Ranged()
	local list = {}
	local sum = LG.gearSum or {}
	if not GetInventoryItemTexture("player", 18) then
		tinsert(list, { "Ranged weapon", "none" })
		return list
	end
	DamageRows(list, "player", true)
	local base, pos, neg = UnitRangedAttackPower("player")
	if HasWandEquipped and HasWandEquipped() then
		tinsert(list, { "Attack power", "--" })
	else
		local ap, apTip = Formatted(base, pos, neg)
		tinsert(list, { "Attack power", ap, apTip .. "\n" .. string.format(RANGED_ATTACK_POWER_TOOLTIP or "%.1f", base / (ATTACK_POWER_MAGIC_NUMBER or 14)), Colour(pos, neg) })
	end
	local skill, mod = UnitRangedAttack("player")
	mod = mod or 0
	if skill then tinsert(list, { "Ranged skill", skill + mod, WithBuffs(skill + mod, skill, mod > 0 and mod or 0, mod < 0 and mod or 0), Colour(mod, mod) }) end
	local crit = SpellCrit("ranged")
	if crit then tinsert(list, { "Crit chance", Pct(crit), "The game's own figure, from the spellbook." }) end
	tinsert(list, { "Hit from gear", "+" .. (sum.hit or 0) .. "%", GEAR_TIP })
	return list
end

local function Spell()
	local list = {}
	local sum = LG.gearSum or {}
	tinsert(list, { "Spell damage", "+" .. (sum.spell or 0), GEAR_TIP })
	tinsert(list, { "Healing", "+" .. ((sum.spell or 0) + (sum.heal or 0)), GEAR_TIP .. " Spell damage lines heal too, and are counted here." })
	tinsert(list, { "Hit from gear", "+" .. (sum.spellHit or 0) .. "%", GEAR_TIP })
	tinsert(list, { "Crit from gear", "+" .. (sum.spellCrit or 0) .. "%", GEAR_TIP })
	tinsert(list, { "Mana per 5 sec", sum.mp5 or 0, GEAR_TIP })
	-- one school's own lines (Fire, Frost...): with the lines for all schools, in one row
	if sum.school then
		local names = {}
		local school
		for school in pairs(sum.school) do tinsert(names, school) end
		table.sort(names)
		local short, long = {}, {}
		local i
		for i = 1, getn(names) do
			local v = (sum.spell or 0) + sum.school[names[i]]
			tinsert(short, names[i] .. " +" .. v)
			tinsert(long, names[i] .. " damage: +" .. v)
		end
		tinsert(list, { "Schools", table.concat(short, ", "), GEAR_TIP .. " With the lines for all schools.\n" .. table.concat(long, "\n") })
	end
	return list
end

local function Defense()
	local list = {}
	local base, eff, armor, pos, neg = UnitArmor("player")
	local lvl = UnitLevel("player")
	local red = eff / ((85 * lvl) + 400)
	red = 100 * (red / (red + 1))
	local shown, tip = Formatted(base, pos, neg)
	tinsert(list, { "Armor", shown, tip .. "\n" .. string.format(ARMOR_TOOLTIP or "%d %.1f", lvl, red), Colour(pos, neg) })
	local dbase, dmod = UnitDefense("player")
	dmod = dmod or 0
	if dbase then
		local dshown, dtip = Formatted(dbase, dmod > 0 and dmod or 0, dmod < 0 and dmod or 0)
		tinsert(list, { "Defense", dshown, dtip, Colour(dmod, dmod) })
	end
	if type(GetDodgeChance) == "function" then tinsert(list, { "Dodge", Pct(GetDodgeChance()) }) end
	if type(GetParryChance) == "function" then tinsert(list, { "Parry", Pct(GetParryChance()) }) end
	if type(GetBlockChance) == "function" then tinsert(list, { "Block", Pct(GetBlockChance()) }) end
	return list
end

-- the five attributes of a unit, for a chart
local function Attributes(unit, chart)
	local shown, base, tips, colors = {}, {}, {}, {}
	local k
	for k = 1, 5 do
		local stat, eff, pos, neg = UnitStat(unit, k)
		shown[k] = eff or 0
		base[k] = (stat or 0) - (pos or 0) - (neg or 0)
		tips[k] = WithBuffs(eff, base[k], pos, neg)
		colors[k] = Colour(pos, neg)
	end
	chart:Set(shown, base, tips, colors)
end

-- ------------------------------------------------------------
-- the Character page
-- ------------------------------------------------------------

local C = {}
C.head = LG.Header(char)
Place(C.head, char, 0, 0)
MidHeading(char, "Attributes", MID, -80, 220)
C.chart = LG.Chart(char, 78)
C.chart:SetPoint("CENTER", char, "TOPLEFT", MID, -232)
C.health = LG.Bar(char, 250)
Place(C.health, char, MID - 125, -352)
C.power = LG.Bar(char, 250)
Place(C.power, char, MID - 125, -376)
C.xp = LG.Bar(char, 250)
Place(C.xp, char, MID - 125, -400)
C.xp:SetColor(0.60, 0.25, 0.75)
C.melee = Place(LG.Block(char, "Melee", BLOCK_W), char, 0, -466)
C.ranged = Place(LG.Block(char, "Ranged", BLOCK_W), char, RIGHT, -466)
C.spell = Place(LG.Block(char, "Spell", BLOCK_W), char, 0, -632)
C.defense = Place(LG.Block(char, "Defense", BLOCK_W), char, RIGHT, -632)
C.res = Resists(char, -772)

local function CharBars()
	SetBars(C.health, C.power, "player")
	local xp, xpMax = UnitXP("player") or 0, UnitXPMax("player") or 0
	if xpMax > 0 and UnitLevel("player") < (MAX_PLAYER_LEVEL or 60) then
		local rested = GetXPExhaustion and GetXPExhaustion()
		C.xp:SetValue(xp, xpMax)
		C.xp:SetText("Experience  " .. xp .. " / " .. xpMax .. ((rested and rested > 0) and ("  (+" .. rested .. " rested)") or ""))
		C.xp:Show()
	else
		C.xp:Hide()
	end
end

local function CharPage()
	local _, class = UnitClass("player")
	C.head.crest:Art(F.TEX .. "class-" .. string.lower(class or "warrior"))
	C.head.name:SetText(UnitName("player") or "")
	C.head.info:SetText(string.format(PLAYER_LEVEL or "Level %d %s %s", UnitLevel("player"), UnitRace("player") or "", UnitClass("player") or ""))
	local gname, gtitle = GetGuildInfo("player")
	C.head.more:SetText(gname and ("<" .. gname .. ">" .. (gtitle and ("  " .. gtitle) or "")) or "")
	LG.UpdateGear()
	Attributes("player", C.chart)
	CharBars()
	C.melee:Set(Melee())
	C.ranged:Set(Ranged())
	C.spell:Set(Spell())
	C.defense:Set(Defense())
	C.res:Set("player")
end

-- ------------------------------------------------------------
-- the Pet page
-- ------------------------------------------------------------

local P = {}
P.head = LG.Header(pet)
Place(P.head, pet, 0, 0)
P.about = Place(LG.Block(pet, "Companion", BLOCK_W), pet, 0, -80)
P.xp = LG.Bar(pet, BLOCK_W)
P.xp:SetColor(0.60, 0.25, 0.75)
P.fight = LG.Block(pet, "Combat", BLOCK_W)
MidHeading(pet, "Attributes", RIGHT + BLOCK_W / 2, -80, 220)
P.chart = LG.Chart(pet, 78)
P.chart:SetPoint("CENTER", pet, "TOPLEFT", RIGHT + BLOCK_W / 2, -232)
P.health = LG.Bar(pet, 250)
Place(P.health, pet, RIGHT + BLOCK_W / 2 - 125, -352)
P.power = LG.Bar(pet, 250)
Place(P.power, pet, RIGHT + BLOCK_W / 2 - 125, -376)
P.res = Resists(pet, -430)
P.note = LG.Ink(pet, 15, LG.INK_META)
P.note:SetPoint("TOP", pet, "TOP", 0, -120)
P.note:SetText("You have no companion with you.")

local function PetPage()
	local has = HasPetUI() and UnitExists("pet")
	local kids = { P.head, P.about, P.xp, P.fight, P.chart, P.health, P.power, P.res }
	local i
	for i = 1, getn(kids) do if has then kids[i]:Show() else kids[i]:Hide() end end
	if has then P.note:Hide() else P.note:Show() return end
	local hasUI, canXP = HasPetUI()
	P.head.crest:Face("pet")
	P.head.name:SetText(UnitName("pet") or "")
	P.head.info:SetText(string.format(UNIT_LEVEL_TEMPLATE or "Level %d", UnitLevel("pet")) .. " " .. (UnitCreatureFamily("pet") or ""))
	P.head.more:SetText((GetPetLoyalty and GetPetLoyalty()) or "")
	LG.Paint(P.head.more, LG.INK_META)
	local list = {}
	local happy, dmgPct = GetPetHappiness()
	if happy then
		tinsert(list, { "Happiness", (getglobal("PET_HAPPINESS" .. happy) or happy) .. (dmgPct and ("  (" .. dmgPct .. "% damage)") or ""),
			dmgPct and string.format(PET_DAMAGE_PERCENTAGE or "%d%%", dmgPct) })
	end
	local cur, nxt
	if canXP then
		local total, spent = GetPetTrainingPoints()
		if total then tinsert(list, { "Training points", (total - (spent or 0)) }) end
		cur, nxt = GetPetExperience()
		if cur and nxt then tinsert(list, { "Experience", cur .. " / " .. nxt }) end
	end
	if GetPetFoodTypes and GetPetFoodTypes() then
		tinsert(list, { "Diet", table.concat({ GetPetFoodTypes() }, ", ") })
	end
	P.about:Set(list)
	local y = -80 - 28 - getn(list) * LG.ROWH - 12
	if cur and nxt and nxt > 0 then
		Place(P.xp, pet, 0, y)
		P.xp:SetValue(cur, nxt)
		P.xp:SetText("Experience  " .. cur .. " / " .. nxt)
		P.xp:Show()
		y = y - 34
	else
		P.xp:Hide()
	end
	-- the pet's own figures, as Blizzard's pet window gives them
	local s = {}
	local abase, aeff, aarmor, apos, aneg = UnitArmor("pet")
	local ashown, atip = Formatted(abase, apos, aneg)
	tinsert(s, { "Armor", ashown, atip, Colour(apos, aneg) })
	local base, pos, neg = UnitAttackPower("pet")
	local ap, aptip = Formatted(base, pos, neg)
	tinsert(s, { "Attack power", ap, aptip, Colour(pos, neg) })
	DamageRows(s, "pet", false)
	Place(P.fight, pet, 0, y)
	P.fight:Set(s)
	Attributes("pet", P.chart)
	SetBars(P.health, P.power, "pet")
	P.res:Set("pet")
end

-- ------------------------------------------------------------
-- the Honor page
-- ------------------------------------------------------------

local H = {}
H.head = LG.Header(honor)
Place(H.head, honor, 0, 0)
H.bar = LG.Bar(honor, 400)
Place(H.bar, honor, MID - 200, -84)
H.bar:SetColor(0.85, 0.62, 0.15)
H.today = Place(LG.Block(honor, "Today", BLOCK_W), honor, 0, -116)
H.yesterday = Place(LG.Block(honor, "Yesterday", BLOCK_W), honor, 0, -190)
H.week = Place(LG.Block(honor, "This week", BLOCK_W), honor, 0, -264)
H.last = Place(LG.Block(honor, "Last week", BLOCK_W), honor, RIGHT, -116)
H.life = Place(LG.Block(honor, "Lifetime", BLOCK_W), honor, RIGHT, -222)

local function HonorPage()
	local rankName, rankNumber = GetPVPRankInfo(UnitPVPRank("player"))
	local faction = UnitFactionGroup and UnitFactionGroup("player")
	if rankNumber and rankNumber > 0 then
		H.head.crest:Badge(string.format("%s%02d", "Interface\\PvPRankBadges\\PvPRank", rankNumber))
	else
		H.head.crest:Badge("Interface\\TargetingFrame\\UI-PVP-" .. (faction or "Alliance"), { 0, 0.62, 0, 0.62 })
	end
	H.head.name:SetText(rankName or "No rank")
	H.head.info:SetText((rankNumber and rankNumber > 0) and ("Rank " .. rankNumber .. (faction and ("  -  " .. faction) or "")) or (faction or ""))
	local thk, tdk, high = GetPVPLifetimeStats()
	local hname = high and GetPVPRankInfo(high)
	H.head.more:SetText("Highest rank: " .. (hname or NONE or "None"))
	LG.Paint(H.head.more, LG.INK_META)
	if GetPVPRankProgress then
		local p = GetPVPRankProgress() or 0
		H.bar:SetValue(p, 1)
		H.bar:SetText(string.format("Toward the next rank  %d%%", mfloor(p * 100 + 0.5)))
		H.bar:Show()
	else
		H.bar:Hide()
	end
	local hk, dk = GetPVPSessionStats()
	H.today:Set({ { "Honorable kills", hk or 0 }, { "Dishonorable kills", dk or 0 } })
	local yhk, ydk, ycon = GetPVPYesterdayStats()
	H.yesterday:Set({ { "Honorable kills", yhk or 0 }, { "Honor", ycon or 0 } })
	local whk, wcon = GetPVPThisWeekStats()
	H.week:Set({ { "Honorable kills", whk or 0 }, { "Honor", wcon or 0 } })
	local lhk, ldk, lcon, lrank = GetPVPLastWeekStats()
	H.last:Set({ { "Honorable kills", lhk or 0 }, { "Dishonorable kills", ldk or 0 }, { "Honor", lcon or 0 }, { "Standing", lrank or 0 } })
	H.life:Set({ { "Honorable kills", thk or 0 }, { "Dishonorable kills", tdk or 0 }, { "Highest rank", hname or NONE or "None" } })
end

-- ------------------------------------------------------------
-- the tabs under the window, and showing a page
-- ------------------------------------------------------------

local ORDER = { "char", "pet", "honor" }
local TITLE = { char = "Character", pet = "Pet", honor = "Honor" }
F.Tabs(LG.panel, { "Character", "Pet", "Honor" }, function(id) LG.Open(ORDER[id]) end)

function LG.ShowPage()
	local page = LG.page or "char"
	if page == "pet" and not HasPetUI() then page = "char" end
	LG.page = page
	LG.Portrait()
	F.SetTitle(LG.panel, TITLE[page])
	-- the Pet tab only with a pet; Honor moves up beside Character when it is hidden
	local hasPet = HasPetUI() and true or false
	F.ShowTab(LG.panel, 2, hasPet)
	local tabs = LG.panel.tabs
	if tabs and tabs[3] then
		tabs[3]:ClearAllPoints()
		tabs[3]:SetPoint("TOPLEFT", hasPet and tabs[2] or tabs[1], "TOPRIGHT", -7, 0)
	end
	local i
	for i = 1, getn(ORDER) do
		if ORDER[i] == page then
			F.SelectTab(LG.panel, i)
			LG.pages[ORDER[i]]:Show()
		else
			LG.pages[ORDER[i]]:Hide()
		end
	end
	if page == "pet" then PetPage() elseif page == "honor" then HonorPage() else CharPage() end
	LG.UpdateCursor()
end

-- only the bars (health and mana change all the time: the rest is not read again for them)
function LG.UpdateBars()
	if LG.page == "pet" then
		if UnitExists("pet") then SetBars(P.health, P.power, "pet") end
	elseif LG.page ~= "honor" then
		CharBars()
	end
end

-- ------------------------------------------------------------
-- keeping it up to date (only while it is open)
-- ------------------------------------------------------------

local EVENTS = { "UNIT_INVENTORY_CHANGED", "UPDATE_INVENTORY_ALERTS", "BAG_UPDATE_COOLDOWN", "UNIT_STATS",
	"UNIT_RESISTANCES", "UNIT_DAMAGE", "UNIT_ATTACK_SPEED", "UNIT_RANGEDDAMAGE", "UNIT_ATTACK",
	"UNIT_ATTACK_POWER", "UNIT_RANGED_ATTACK_POWER", "UNIT_MAXHEALTH", "UNIT_MAXMANA", "PLAYER_AURAS_CHANGED",
	"SKILL_LINES_CHANGED", "CHARACTER_POINTS_CHANGED", "PLAYER_LEVEL_UP", "PLAYER_GUILD_UPDATE", "UNIT_PET",
	"UNIT_HAPPINESS", "UNIT_PET_EXPERIENCE", "UNIT_PET_TRAINING_POINTS", "PET_UI_UPDATE",
	"PLAYER_PVP_KILLS_CHANGED", "PLAYER_PVP_RANK_CHANGED", "SPELLS_CHANGED", "LEARNED_SPELL_IN_TAB",
	"ITEM_LOCK_CHANGED", "CURSOR_UPDATE", "UNIT_PORTRAIT_UPDATE" }
-- 1.1: the bars alone
local BARS = { UNIT_HEALTH = true, UNIT_MANA = true, UNIT_RAGE = true, UNIT_ENERGY = true, UNIT_FOCUS = true,
	UNIT_DISPLAYPOWER = true, PLAYER_XP_UPDATE = true, UPDATE_EXHAUSTION = true }
local ev = CreateFrame("Frame")
for i = 1, getn(EVENTS) do ev:RegisterEvent(EVENTS[i]) end
local name
for name in pairs(BARS) do ev:RegisterEvent(name) end
local dirtyAt
ev:SetScript("OnEvent", function()
	if event == "SPELLS_CHANGED" or event == "LEARNED_SPELL_IN_TAB" then LG.ForgetSpells() end
	if not LG.IsOpen() then return end
	if event == "ITEM_LOCK_CHANGED" then LG.UpdateLocks() return end
	if event == "CURSOR_UPDATE" then LG.UpdateCursor() return end
	if BARS[event] then
		if not arg1 or arg1 == "player" or arg1 == "pet" then LG.UpdateBars() end
		return
	end
	dirtyAt = dirtyAt or (GetTime() + 0.1)   -- many come together (a new item): one refresh
	this:Show()
end)
ev:SetScript("OnUpdate", function()
	if not dirtyAt then this:Hide() return end
	if GetTime() < dirtyAt then return end
	dirtyAt = nil
	this:Hide()
	if LG.IsOpen() then LG.ShowPage() end
end)
ev:Hide()
