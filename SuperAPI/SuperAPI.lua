-- No superwow, no superapi
if not SUPERWOW_VERSION then
	DEFAULT_CHAT_FRAME:AddMessage("No SuperWoW detected");
	-- this version of SuperAPI is made for SuperWoW 1.2
	-- can somebody make this warning better?
	return
end

SUPERAPI_ContainerItemsTable = {}

SuperAPI = AceLibrary("AceAddon-2.0"):new("AceEvent-2.0", "AceDebug-2.0", "AceModuleCore-2.0", "AceConsole-2.0", "AceDB-2.0", "AceHook-2.1")
SuperAPI:RegisterDB("SuperAPIDB")
SuperAPI.frame = CreateFrame("Frame", "SuperAPI", UIParent)

function SuperAPI:OnEnable()
	-- Let macro frame allow 511 characters
	if MacroFrame_LoadUI then
		MacroFrame_LoadUI();
	end
	if MacroFrameText then
		MacroFrameText:SetMaxLetters(511);
	end
	MACROFRAME_CHAR_LIMIT = "%d/511 Characters Used";

	-- Change chat bubbles options name
	OPTION_TOOLTIP_PARTY_CHAT_BUBBLES = "Shows whisper, party, raid, and battleground chat text in speech bubbles above characters' heads.";
	PARTY_CHAT_BUBBLES_TEXT = "Show Whisper and Group Chat Bubbles";

	-- install the hooks only once: if OnEnable ran again (standby toggle) the
	-- "original" would be our own hook and every call would recurse forever
	if not SuperAPI.hooksInstalled then
		SuperAPI.hooksInstalled = true

		SuperAPI.SetItemRefOriginal = SetItemRef
		SuperAPI.SpellButton_OnClickOriginal = SpellButton_OnClick
		SuperAPI.SetItemButtonCountOriginal = SetItemButtonCount
		SuperAPI.SetActionOriginal = GameTooltip.SetAction
		SuperAPI.UnitFrame_OnEnterOriginal = UnitFrame_OnEnter
		SuperAPI.UnitFrame_OnLeaveOriginal = UnitFrame_OnLeave

		-- activate hooks
		SetItemRef = SuperAPI.SetItemRef
		SpellButton_OnClick = SuperAPI.SpellButton_OnClick
		SetItemButtonCount = SuperAPI.SetItemButtonCount
		GameTooltip.SetAction = SuperAPI.SetAction
		UnitFrame_OnEnter = SuperAPI.UnitFrame_OnEnter
		UnitFrame_OnLeave = SuperAPI.UnitFrame_OnLeave

		-- Blizzard_CombatText is load-on-demand: it only exists at login when floating
		-- combat text is switched on. Otherwise hook it as soon as it gets loaded.
		if not SuperAPI.HookCombatText() then
			local combatTextWatcher = CreateFrame("Frame")
			combatTextWatcher:RegisterEvent("ADDON_LOADED")
			combatTextWatcher:SetScript("OnEvent", function()
				if arg1 == "Blizzard_CombatText" then
					this:UnregisterEvent("ADDON_LOADED")
					SuperAPI.HookCombatText()
				end
			end)
		end
	end


	-- SuperAPI.frame:RegisterEvent("BAG_UPDATE")
	-- SuperAPI.frame:RegisterEvent("BAG_UPDATE_COOLDOWN")
	SuperAPI.frame:SetScript("OnEvent", SuperAPI.OnEvent)

	-- this chatcommand is empty. It is essential for showing tooltips of macros
	-- the format for showing a tooltip on a macro is EXACTLY this: /tooltip spell:spellid and then skip line
	SLASH_MACROTOOLTIP1 = "/tooltip"
	SlashCmdList["MACROTOOLTIP"] = function(cmd)
	end
	DEFAULT_CHAT_FRAME:AddMessage("|cffffcc00SuperAPI|cffffaaaa Loaded.  Check the minimap icon for options.")
end

function SuperAPI:OnEvent()
	if (event == "BAG_UPDATE_COOLDOWN" or event == "BAG_UPDATE") then
		SUPERAPI_ContainerItemsTable = {}
		for ibag = 0, 4 do
			for islot = 1, GetContainerNumSlots(ibag) do
				local bagitemlink = GetContainerItemLink(ibag, islot)
				if bagitemlink then
					local _, _, bagitemID = strfind(bagitemlink, "item:(%d+)")
					bagitemID = tonumber(bagitemID)
					SUPERAPI_ContainerItemsTable[bagitemID] = { bag = ibag; slot = islot }
				end
			end
		end
	end
end

-- HOOKS --
-- Global function to get a spell link from its exact id
-- (returns nil when the id is unknown or SuperWoW's SpellInfo is missing)
SuperAPI.GetSpellLink = function(id)
	if not id or not SpellInfo then
		return nil
	end
	local spellname = SpellInfo(id)
	if not spellname then
		return nil
	end
	local link = "\124cffffffff\124Henchant:" .. id .. "\124h[" .. spellname .. "]\124h\124r"
	return link
end

-- reformat "Enchant" itemlinks to better supported "Spell" itemlinks
SuperAPI.SetItemRef = function(link, text, button)
	if type(link) == "string" then
		link = gsub(link, "spell:", "enchant:")
	end
	return SuperAPI.SetItemRefOriginal(link, text, button)
end

-- hooking spellbook frame to get a spell link on shift clicking a spell's button with chatframe open
SuperAPI.SpellButton_OnClick = function(drag)
	if ((not drag) and IsShiftKeyDown() and ChatFrameEditBox:IsVisible() and (not MacroFrame or not MacroFrame:IsVisible())) then
		local bookId = SpellBook_GetSpellID(this:GetID());
		local _, _, spellID = GetSpellName(bookId, SpellBookFrame.bookType)
		local link = SuperAPI.GetSpellLink(spellID)
		if link then
			ChatFrameEditBox:Insert(link)
			return
		end
	end
	-- no link (empty slot, unknown id): keep the default behaviour
	return SuperAPI.SpellButton_OnClickOriginal(drag)
end

-- hooking bags item button frames to show uses count
SuperAPI.SetItemButtonCount = function(button, count)
	if not button or not count then
		return SuperAPI.SetItemButtonCountOriginal(button, count)
	end
	local buttonName = button:GetName()
	local countText = buttonName and getglobal(buttonName .. "Count")
	if not countText then
		return SuperAPI.SetItemButtonCountOriginal(button, count)
	end
	if (count < 0) then
		-- SuperWoW reports item charges as a negative count
		button.count = count
		if (count < -999) then
			countText:SetText("*");
		else
			countText:SetText(-count);
		end
		countText:Show();
		countText:SetFontObject(NumberFontNormalYellow);
		button.superAPIChargeFont = true
	else
		-- only undo our own yellow charge font, leave other fonts alone
		if button.superAPIChargeFont then
			countText:SetFontObject(NumberFontNormal);
			button.superAPIChargeFont = nil
		end
		return SuperAPI.SetItemButtonCountOriginal(button, count)
	end
end

-- hooking actionbutton tooltip to show item tooltip on macros
SuperAPI.SetAction = function(this, buttonID)
	--local name, actiontype, macroID = GetActionText(buttonID)
	--if actiontype == "MACRO" then
	--	local _,_, body = GetMacroInfo(macroID)
	--	local _,_, itemID = strfind(body, "^/tooltip item:(%d+)")
	--	if itemID then
	--		itemID = tonumber(itemID)
	--		iteminfo = SUPERAPI_ContainerItemsTable[itemID]
	--		if iteminfo then
	--			return this:SetBagItem(iteminfo.bag, iteminfo.slot)
	--		end
	--	end
	--end
	--
	return SuperAPI.SetActionOriginal(this, buttonID)
end

-- Add Mouseover casting to default blizzard unitframes and all unitframe addons that use the same function
SuperAPI.UnitFrame_OnEnter = function()
	SuperAPI.UnitFrame_OnEnterOriginal()
	if SetMouseoverUnit then
		SetMouseoverUnit(this.unit)
	end
end

SuperAPI.UnitFrame_OnLeave = function()
	SuperAPI.UnitFrame_OnLeaveOriginal()
	if SetMouseoverUnit then
		SetMouseoverUnit()
	end
end

-- Fix scrolling combat text healer name
SuperAPI.CombatText_AddMessage = function(message, scrollFunction, r, g, b, displayType, isStaggered)
	local newMessage = message
	if type(message) == "string" then
		newMessage = gsub(message, "(%s%[)(0x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x)(%])", function(bracket1, hex, bracket2)
			-- own heals: no name (like the default UI); unknown unit (out of range): drop the GUID
			if UnitIsUnit(hex, "player") then return "" end
			local name = UnitName(hex)
			if name then return " [" .. name .. "]" end
			return ""
		end)
	end
	if SuperAPI.CombatText_AddMessageOriginal then
		return SuperAPI.CombatText_AddMessageOriginal(newMessage, scrollFunction, r, g, b, displayType, isStaggered)
	end
end

-- Put the combat text hook on top of the current CombatText_AddMessage (Blizzard's or
-- another addon's hook, e.g. UnitXP_SP3_Addon's). Returns true when the hook is active.
SuperAPI.HookCombatText = function()
	if not CombatText_AddMessage then
		return false
	end
	if CombatText_AddMessage ~= SuperAPI.CombatText_AddMessage then
		SuperAPI.CombatText_AddMessageOriginal = CombatText_AddMessage
		CombatText_AddMessage = SuperAPI.CombatText_AddMessage
	end
	return true
end
