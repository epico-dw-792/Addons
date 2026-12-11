--[[
	Slash commands for ModernSpellBook.
	/msb          - Toggle between modern and vanilla spellbook
	/msb talents  - Toggle between modern and vanilla talent tree
	/msb reset    - Reset all settings to defaults
	/msb rescan   - Clear trainer cache (rescan on next trainer visit)
--]]

class "CSlashCommands"
{
	__init = function(self)
		self.enabled = true

		SLASH_MODERNSPELLBOOK1 = "/msb"
		local commands = self
		SlashCmdList["MODERNSPELLBOOK"] = function(msg)
			commands:OnCommand(msg or "")
		end
	end;

	OnCommand = function(self, msg)
		local cmd = string.lower(msg)
		cmd = string.gsub(cmd, "^%s+", "")
		cmd = string.gsub(cmd, "%s+$", "")

		if (cmd == "") then
			self:Toggle()
		elseif (cmd == "talents") then
			self:ToggleTalents()
		elseif (cmd == "reset") then
			self:ResetSettings()
		elseif (cmd == "rescan") then
			self:ClearTrainerCache()
		elseif (cmd == "check") then
			self:CheckTalents()
		else
			self:PrintHelp()
		end
	end;

	-- ======================== TOGGLE =============================

	Toggle = function(self)
		-- Close spellbook first for clean state
		if (SpellBookFrame:IsVisible()) then
			ToggleSpellBook(BOOKTYPE_SPELL)
		end

		if (self.enabled) then
			self:DisableModern()
		else
			self:EnableModern()
		end
	end;

	DisableModern = function(self)
		self.enabled = false

		-- Restore vanilla SpellBookFrame_OnShow
		SpellBookFrame_OnShow = MSB_OriginalSpellBookFrameOnShow

		-- Re-show vanilla children
		for i, region in ipairs( { SpellBookFrame:GetRegions() } ) do
			region:Show()
		end
		for i, child in ipairs({SpellBookFrame:GetChildren()}) do
			local childName = child:GetName()
			if (childName ~= "ModernSpellBookFrame") then
				child:Show()
			end
		end

		-- Hide our frame
		ModernSpellBookFrame:Hide()

		DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00ModernSpellBook:|r Disabled. Using vanilla spellbook.")
	end;

	EnableModern = function(self)
		self.enabled = true

		-- Replace vanilla SpellBookFrame_OnShow (the same function as at login: it also shows
		-- the action bar grids that Blizzard's SpellBookFrame_OnHide hides)
		SpellBookFrame_OnShow = MSB_ModernSpellBookFrameOnShow

		-- Hide vanilla children
		SpellBook:DisableVanillaSpellBook()

		DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00ModernSpellBook:|r Enabled.")
	end;

	-- ====================== TALENTS ==============================

	ToggleTalents = function(self)
		if (not TalentTree) then return end
		TalentTree.enabled = not TalentTree.enabled
		if (TalentTree.enabled) then
			DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00ModernSpellBook:|r Custom talent tree |cff00ff00enabled|r")
		else
			DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00ModernSpellBook:|r Custom talent tree |cffff4444disabled|r (using vanilla)")
			TalentTree.frame:Hide()
		end
	end;

	-- ======================= COMMANDS =============================

	ResetSettings = function(self)
		local dbVersion = ModernSpellBook_DB.dbVersion
		local spells = ModernSpellBook_DB.spells
		local trainerScanned = ModernSpellBook_DB.trainerScanned

		ModernSpellBook_DB = {
			dbVersion = dbVersion,
			spells = spells or {},
			trainerScanned = trainerScanned,
			showPassives = true,
			isMinimized = false,
			showSpellCounter = true,
			rememberPage = true,
			showUnlearned = true,
			fontSize = 11.5,
			showAllRanks = false,
			highlights = { learnedGlow = true, learnedBadge = true, availableGlow = true, availableBadge = true },
			-- also the other defaults OnAddonLoaded/CSettingsMenu set: until the /reload the gear
			-- menu's "Spell icon frame" entries indexed a missing iconFrame table (Lua error)
			iconFrame = { spells = true, passives = true, other = true, unlearned = false },
			showUpcoming = true,
			showContinuationHeaders = true,
		}

		DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00ModernSpellBook:|r Settings reset to defaults. /reload to apply.")
	end;

	ClearTrainerCache = function(self)
		if (ModernSpellBook_DB.trainerScanned) then
			-- Remove all unlearned spell entries
			local keysToRemove = {}
			for key, entry in pairs(ModernSpellBook_DB.spells) do
				if (not entry.learned) then
					table.insert(keysToRemove, key)
				end
			end
			for _, key in ipairs(keysToRemove) do
				ModernSpellBook_DB.spells[key] = nil
			end
			ModernSpellBook_DB.trainerScanned = false
			ModernSpellBook_DB.trainerServiceCount = nil
			DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00ModernSpellBook:|r Trainer cache cleared. Visit a trainer to rescan.")

			if (ModernSpellBookFrame:IsVisible()) then
				SpellBook:DrawPage()
			end
		else
			DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00ModernSpellBook:|r No trainer cache to clear.")
		end
	end;

	-- Vanilla+ setup: what the game itself knows of each talent tree
	CheckTalents = function(self)
		local out = DEFAULT_CHAT_FRAME
		local totalNameless, totalOrphans = 0, 0
		out:AddMessage("|cff00ff00ModernSpellBook|r talent data in your game:")
		for t = 1, (GetNumTalentTabs and GetNumTalentTabs() or 3) do
			local tabName = GetTalentTabInfo(t) or ("Tree " .. t)
			local listed = GetNumTalents(t) or 0
			local named, nameless = 0, 0
			local at = {}
			for i = 1, listed do
				local name, _, tier, column = GetTalentInfo(t, i)
				if (name) then
					named = named + 1
					at[tier .. "," .. column] = true
				else
					nameless = nameless + 1
				end
			end
			local orphans = 0
			for i = 1, listed do
				local name = GetTalentInfo(t, i)
				if (name and GetTalentPrereqs) then
					local pTier, pCol = GetTalentPrereqs(t, i)
					if (pTier and pTier > 0 and not at[pTier .. "," .. pCol]) then orphans = orphans + 1 end
				end
			end
			totalNameless = totalNameless + nameless
			totalOrphans = totalOrphans + orphans
			out:AddMessage(string.format("  %s: %d talents shown, %d listed without a name, %d required talents not there",
				tabName, named, nameless, orphans))
		end
		if (totalNameless > 0 or totalOrphans > 0) then
			out:AddMessage("  The game knows these talents' places but not their spells: its spell data is older"
				.. " than its talent table. Get the current patch-3.MPQ from vanillaplus.org, and check the"
				.. " Data folder for other patch files that may load over it.")
		else
			out:AddMessage("  Every talent the game knows is shown. If a tree still looks short next to the V+"
				.. " talent calculator, your patch-3.MPQ is older than the one the calculator was made from.")
		end
	end;

	PrintHelp = function(self)
		DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00ModernSpellBook|r commands:")
		DEFAULT_CHAT_FRAME:AddMessage("  /msb - Toggle between modern and vanilla spellbook")
		DEFAULT_CHAT_FRAME:AddMessage("  /msb talents - Toggle between modern and vanilla talent tree")
		DEFAULT_CHAT_FRAME:AddMessage("  /msb reset - Reset settings to defaults")
		DEFAULT_CHAT_FRAME:AddMessage("  /msb rescan - Clear trainer cache")
		DEFAULT_CHAT_FRAME:AddMessage("  /msb check - What your game knows of each talent tree")
	end;
}

SlashCommands = CSlashCommands()
