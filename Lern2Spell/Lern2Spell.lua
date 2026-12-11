
----------------------------
--      Localization      --
----------------------------

local L = AceLibrary("AceLocale-2.2"):new("Lern2Spell")

L:RegisterTranslations("enUS", function() return {
	upgrade = "Upgrading button #%s to %s (%s)", -- GetSpellName already returns "Rank N"
} end)


------------------------------
--      Are you local?      --
------------------------------

-- AceLibrary("SpecialEvents-LearnSpell-2.0") -- Majick line for InBed
local gratuity = AceLibrary("Gratuity-2.0")


-------------------------------------
--      Namespace Declaration      --
-------------------------------------

Lern2Spell = AceLibrary("AceAddon-2.0"):new("AceEvent-2.0", "AceConsole-2.0", "AceDB-2.0", "AceDebug-2.0")
Lern2Spell:RegisterDB("Lern2SpellDB")
Lern2Spell:RegisterChatCommand({"/l2s", "/lern2spell"})


---------------------------
--      Ace Methods      --
---------------------------

function Lern2Spell:OnEnable()
	self:RegisterEvent("SpecialEvents_LearnedSpell")
end


function Lern2Spell:SpecialEvents_LearnedSpell(spell, rank)
	-- never touch the cursor while the player is holding something (an item, a spell
	-- or an action being dragged): it would be dropped or swapped onto a bar
	if CursorHasItem() or CursorHasSpell() then return end

	local i = self:GetSpellIndex(spell, rank)
	if not i then return end
	-- only buttons showing one of this spell's icons need the (comparatively expensive) tooltip
	-- scan, instead of all 120 action slots. Every rank's icon counts: most ranks share one, but
	-- some spells change it by rank (Conjure Water/Food, Spell.dbc), and their old-rank buttons
	-- were skipped when only the new rank's icon was compared. Old ranks stay in the 1.12 spellbook.
	local textures = {}
	local j = 1
	local n = GetSpellName(j, BOOKTYPE_SPELL)
	while n do
		if n == spell then
			local t = GetSpellTexture(j, BOOKTYPE_SPELL)
			if t then textures[t] = true end
		end
		j = j + 1
		n = GetSpellName(j, BOOKTYPE_SPELL)
	end
	local anyTexture = next(textures) == nil

	for btn=1,120 do
		local actionTexture = HasAction(btn) and GetActionTexture(btn)
		if actionTexture and (anyTexture or textures[actionTexture]) then
			local n, r = self:ActionIsSpell(btn)
			if n and n == spell and ((r or "") ~= rank) then
				local n, r = GetSpellName(i,BOOKTYPE_SPELL)
				self:Print(L.upgrade, btn, n, r or "??")
				PickupSpell(i, BOOKTYPE_SPELL)
				PlaceAction(btn)

				-- PlaceAction leaves the replaced action on the cursor. ClearCursor drops it in
				-- one call; the old "repeat PickupSpell(1) until empty" loop could spin forever
				-- if anything but a spell ended up on the cursor.
				if ClearCursor then
					ClearCursor()
				else
					local tries = 0
					while (CursorHasItem() or CursorHasSpell()) and tries < 4 do
						PickupSpell(1, BOOKTYPE_SPELL)
						tries = tries + 1
					end
				end
			end
		end
	end
end


function Lern2Spell:GetSpellIndex(spell, rank)
	assert(spell, "No spell passed")

	local i, n, r = 1
	repeat
		n, r = GetSpellName(i, BOOKTYPE_SPELL)
		if n and n == spell and r == rank then return i end
		i = i+1
	until not n
end


function Lern2Spell:ActionIsSpell(id)
	if not id or GetActionText(id) then return end

	gratuity:SetAction(id)
	return gratuity:GetLine(1)
end


