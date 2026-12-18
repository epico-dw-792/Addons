--[[
    Looking Glass: the gear. Two columns of slots in Blizzard's order (head to wrist down the left
    edge of the page, hands to trinkets down the right edge, the weapons under them), each with its
    icon in the spellbook's gold frame (a thin line of the item's quality colour inside it from
    uncommon up), its name in the quality's ink, and under the name its enchantment (green) or, when
    it is worn, its durability. The names face the middle of the page, where the attributes are.
    The slots work as Blizzard's do: drag an item onto one, click one with an item on the cursor,
    right-click to use, Shift-click to link, Ctrl-click to try it on. While an item is on the cursor
    the slots it fits light up.

    The same pass over your gear's tooltips adds up the lines the game gives no figure for (hit
    from gear, spell damage and healing, spell hit and crit, mana per 5 seconds): Stats.lua shows
    them, marked as "from your gear".
--]]

local LG = LookingGlass
local F = Folio
local getn = table.getn

local ROW, ICON = 36, 30
local TOP = -80           -- under the page's header
local TEXT_W = 170

local LEFT = { "HeadSlot", "NeckSlot", "ShoulderSlot", "BackSlot", "ChestSlot", "ShirtSlot", "TabardSlot",
	"WristSlot", false, "MainHandSlot", "RangedSlot" }
local RIGHT = { "HandsSlot", "WaistSlot", "LegsSlot", "FeetSlot", "Finger0Slot", "Finger1Slot", "Trinket0Slot",
	"Trinket1Slot", false, "SecondaryHandSlot", "AmmoSlot" }

local gear = CreateFrame("Frame", "LookingGlassGear", LG.pages.char)
gear:SetAllPoints(LG.pages.char)
LG.gear = gear
LG.slots = {}

-- ------------------------------------------------------------
-- reading an item's tooltip
-- ------------------------------------------------------------

local scan = CreateFrame("GameTooltip", "LookingGlassScan", nil, "GameTooltipTemplate")
local DURABILITY = "^" .. string.gsub(DURABILITY_TEMPLATE or "Durability %d / %d", "%%d", "(%%d+)") .. "$"

-- the lines that add to a figure the game does not give (1.12's own English item texts: an
-- item's Equip and Set lines, random "of ..." bonuses and enchantments)
local BONUS = {
	{ "^Equip: Improves your chance to hit by (%d+)%%%.", "hit" },
	{ "^Set: Improves your chance to hit by (%d+)%%%.", "hit" },
	{ "^Equip: Improves your chance to hit with spells by (%d+)%%%.", "spellHit" },
	{ "^Set: Improves your chance to hit with spells by (%d+)%%%.", "spellHit" },
	{ "^Equip: Improves your chance to get a critical strike with spells by (%d+)%%%.", "spellCrit" },
	{ "^Set: Improves your chance to get a critical strike with spells by (%d+)%%%.", "spellCrit" },
	{ "^Equip: Increases damage and healing done by magical spells and effects by up to (%d+)%.", "spell" },
	{ "^Set: Increases damage and healing done by magical spells and effects by up to (%d+)%.", "spell" },
	{ "^Equip: Increases healing done by spells and effects by up to (%d+)%.", "heal" },
	{ "^Set: Increases healing done by spells and effects by up to (%d+)%.", "heal" },
	{ "^Equip: Restores (%d+) mana per 5 sec%.", "mp5" },
	{ "^Set: Restores (%d+) mana per 5 sec%.", "mp5" },
	{ "^%+(%d+) Damage and Healing Spells$", "spell" },
	{ "^%+(%d+) Healing Spells$", "heal" },
	{ "^%+(%d+) mana every 5 sec%.$", "mp5" },
	{ "^Spell Damage %+(%d+)$", "spell" },
	{ "^Healing Spells %+(%d+)$", "heal" },
	{ "^Mana Regen %+(%d+)$", "mp5" },
}
local SCHOOL = { "^Equip: Increases damage done by (%a+) spells and effects by up to (%d+)%.",
	"^Set: Increases damage done by (%a+) spells and effects by up to (%d+)%.", "^%+(%d+) (%a+) Spell Damage$" }

local function Green(r, g, b) return r and r < 0.2 and g > 0.9 and b < 0.2 end

local TRIGGERS = { "^Equip:", "^Use:", "^Chance on hit:", "^Set:", "^%(" }
local function Trigger(text)
	local i
	for i = 1, getn(TRIGGERS) do
		if string.find(text, TRIGGERS[i]) then return true end
	end
	return false
end

-- one slot's enchantment, durability, and what its lines add to `sum`
local function Read(id, sum)
	scan:SetOwner(WorldFrame, "ANCHOR_NONE")
	scan:ClearLines()
	local has = scan:SetInventoryItem("player", id)
	if not has then return nil end
	local enchant, cur, max
	local n = scan:NumLines() or 0
	local i
	for i = 2, n do
		local line = getglobal("LookingGlassScanTextLeft" .. i)
		local text = line and line:GetText()
		if text then
			local _, _, a, b = string.find(text, DURABILITY)
			if a then cur, max = tonumber(a), tonumber(b) end
			local r, g, bl = line:GetTextColor()
			-- an enchantment (a lasting one, or a stone's or a poison's for a while) is a green line
			-- of its own; Equip, Use and Set lines are green too, and are not it
			if not enchant and Green(r, g, bl) and not Trigger(text) then enchant = text end
			if sum then
				local k
				for k = 1, getn(BONUS) do
					local _, _, v = string.find(text, BONUS[k][1])
					if v then sum[BONUS[k][2]] = (sum[BONUS[k][2]] or 0) + tonumber(v) end
				end
				local _, _, s1, s2 = string.find(text, SCHOOL[1])
				if not s1 then _, _, s1, s2 = string.find(text, SCHOOL[2]) end
				if not s1 then
					local _, _, v, school = string.find(text, SCHOOL[3])
					s1, s2 = school, v
				end
				if s1 and s2 then
					sum.school = sum.school or {}
					sum.school[s1] = (sum.school[s1] or 0) + tonumber(s2)
				end
			end
		end
	end
	return true, enchant, cur, max
end

-- ------------------------------------------------------------
-- a slot
-- ------------------------------------------------------------

local function Edge(b, r, g, bl, a)
	local i
	for i = 1, 4 do
		b.edge[i]:SetVertexColor(r, g, bl, a)
		if a > 0 then b.edge[i]:Show() else b.edge[i]:Hide() end
	end
end

-- the spellbook's gold frame (Folio's), turned round for the right column so its leaves are
-- on the outside: 138 x 128 pixels of book-elements, the icon over its 84 x 84 opening
local function GoldFrame(t, icon, mirror)
	F.GoldFrame(t, icon)
	if not mirror then return end
	local x, y, w, h = 877, 141, 138, 128
	t:SetTexCoord((x + w) / 1024, x / 1024, y / 1024, (y + h) / 1024)
	local k = ICON / 84
	t:ClearAllPoints()
	t:SetPoint("TOPLEFT", icon, "TOPLEFT", -17 * k, 15 * k)
	t:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 37 * k, -29 * k)
end

local function OnEnter()
	GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
	local hasItem = GameTooltip:SetInventoryItem("player", this:GetID())
	if not hasItem then GameTooltip:SetText(getglobal(string.upper(this.slotName)) or this.slotName) end
	GameTooltip:Show()
	CursorUpdate()
end

local function OnLeave()
	GameTooltip:Hide()
	ResetCursor()
end

-- as Blizzard's character window does (PaperDollItemSlotButton_OnClick)
local function OnClick()
	local id = this:GetID()
	if arg1 == "LeftButton" then
		if IsControlKeyDown() then
			local link = GetInventoryItemLink("player", id)
			if link and DressUpItemLink then DressUpItemLink(link) end
		elseif IsShiftKeyDown() then
			local link = GetInventoryItemLink("player", id)
			if link and ChatFrameEditBox and ChatFrameEditBox:IsVisible() then ChatFrameEditBox:Insert(link) end
		else
			PickupInventoryItem(id)
		end
	elseif arg1 == "RightButton" then
		UseInventoryItem(id)
	end
end

local function Pick() PickupInventoryItem(this:GetID()) end

local function MakeSlot(name, x, y, right)
	local id, empty = GetInventorySlotInfo(name)
	local b = CreateFrame("Button", "LookingGlass" .. name, gear)
	b:SetID(id)
	b.slotName, b.empty = name, empty
	b:SetWidth(ICON)
	b:SetHeight(ICON)
	b:SetPoint("TOPLEFT", gear, "TOPLEFT", x, y)
	b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	b:RegisterForDrag("LeftButton")

	local ground = b:CreateTexture(nil, "BACKGROUND")
	ground:SetTexture(0.05, 0.04, 0.03, 1)
	ground:SetAllPoints(b)
	b.icon = b:CreateTexture(nil, "BORDER")
	b.icon:SetAllPoints(b)
	b.icon:SetWidth(ICON)    -- the gold frame is fitted to the icon's size, before the frame is laid out
	b.icon:SetHeight(ICON)
	b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	b.frame = b:CreateTexture(nil, "ARTWORK")
	GoldFrame(b.frame, b.icon, right)
	-- a thin line of the item's quality colour just inside the frame (uncommon and up)
	b.edge = {}
	local i
	for i = 1, 4 do
		local t = b:CreateTexture(nil, "OVERLAY")
		t:SetTexture(1, 1, 1, 1)
		b.edge[i] = t
	end
	b.edge[1]:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0) b.edge[1]:SetPoint("TOPRIGHT", b, "TOPRIGHT", 0, 0) b.edge[1]:SetHeight(1.5)
	b.edge[2]:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0) b.edge[2]:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0) b.edge[2]:SetHeight(1.5)
	b.edge[3]:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0) b.edge[3]:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0) b.edge[3]:SetWidth(1.5)
	b.edge[4]:SetPoint("TOPRIGHT", b, "TOPRIGHT", 0, 0) b.edge[4]:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0) b.edge[4]:SetWidth(1.5)
	b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
	local hl = b:GetHighlightTexture()
	if hl then hl:SetBlendMode("ADD") end

	b.count = b:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
	b.count:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -1, 2)
	b.cooldown = CreateFrame("Model", "LookingGlass" .. name .. "Cooldown", b, "CooldownFrameTemplate")
	b.cooldown:SetAllPoints(b)

	-- the name and the line under it, towards the middle of the page
	local side = right and "RIGHT" or "LEFT"
	b.name = LG.Ink(gear, 14, LG.INK)
	b.name:SetJustifyH(side)
	b.name:SetWidth(TEXT_W)
	b.name:SetHeight(17)
	if right then b.name:SetPoint("TOPRIGHT", b, "TOPLEFT", -12, 0) else b.name:SetPoint("TOPLEFT", b, "TOPRIGHT", 12, 0) end
	b.sub = LG.Ink(gear, 12, LG.INK_META)
	b.sub:SetJustifyH(side)
	b.sub:SetWidth(TEXT_W)
	b.sub:SetHeight(14)
	b.sub:SetPoint("TOP" .. side, b.name, "BOTTOM" .. side, 0, -1)

	b:SetScript("OnEnter", OnEnter)
	b:SetScript("OnLeave", OnLeave)
	b:SetScript("OnClick", OnClick)
	b:SetScript("OnDragStart", Pick)
	b:SetScript("OnReceiveDrag", Pick)
	LG.slots[getn(LG.slots) + 1] = b
	return b
end

local function Column(list, x, right)
	local y, i = TOP, 0
	for i = 1, getn(list) do
		if list[i] then
			MakeSlot(list[i], x, y, right)
			y = y - ROW
		else
			y = y - 8   -- a little room before the weapons
		end
	end
	LG.dollBottom = y
end
Column(LEFT, 4)
Column(RIGHT, LG.CW - ICON - 4, true)

-- ------------------------------------------------------------
-- updating
-- ------------------------------------------------------------

local function ItemName(link)
	if not link then return nil end
	local _, _, n = string.find(link, "%[(.-)%]")
	return n
end

local function UpdateSlot(b, sum)
	local id = b:GetID()
	local tex = GetInventoryItemTexture("player", id)
	if tex then
		b.icon:SetTexture(tex)
		b.icon:SetAlpha(1)
		if GetInventoryItemBroken("player", id) then b.icon:SetVertexColor(0.9, 0, 0) else b.icon:SetVertexColor(1, 1, 1) end
		local q = GetInventoryItemQuality("player", id)
		local c = q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
		b.name:SetText(ItemName(GetInventoryItemLink("player", id)) or "")
		LG.Paint(b.name, LG.QUALITY[q or 1] or LG.INK)
		if c and q >= 2 then Edge(b, c.r, c.g, c.b, 0.95) else Edge(b, 0, 0, 0, 0) end
		local n = GetInventoryItemCount("player", id)
		b.count:SetText((n and (n > 1 or b.slotName == "AmmoSlot")) and n or "")
		local _, enchant, cur, max = Read(id, sum)
		if enchant then
			b.sub:SetText(enchant)
			LG.Paint(b.sub, LG.GREEN)
		elseif cur and max and cur < max then
			b.sub:SetText(string.format(DURABILITY_TEMPLATE or "Durability %d / %d", cur, max))
			LG.Paint(b.sub, cur == 0 and LG.RED or LG.INK_META)
		else
			b.sub:SetText("")
		end
	else
		b.icon:SetTexture(b.empty)
		b.icon:SetVertexColor(1, 1, 1)
		b.icon:SetAlpha(0.6)
		b.name:SetText(getglobal(string.upper(b.slotName)) or "")
		LG.Paint(b.name, LG.INK_FADED)
		b.sub:SetText("")
		b.count:SetText("")
		Edge(b, 0, 0, 0, 0)
	end
	local start, duration, enable = GetInventoryItemCooldown("player", id)
	if CooldownFrame_SetTimer and start then CooldownFrame_SetTimer(b.cooldown, start, duration, enable) end
	-- an item being moved is greyed (Blizzard's own SetDesaturation)
	if SetDesaturation then SetDesaturation(b.icon, IsInventoryItemLocked(id) and 1 or nil) end
end

-- every slot; returns what the gear's lines add up to (for Stats.lua)
function LG.UpdateGear()
	local sum = {}
	local i
	for i = 1, getn(LG.slots) do UpdateSlot(LG.slots[i], sum) end
	LG.gearSum = sum
	return sum
end

function LG.UpdateLocks()
	local i
	for i = 1, getn(LG.slots) do
		local b = LG.slots[i]
		if SetDesaturation then SetDesaturation(b.icon, IsInventoryItemLocked(b:GetID()) and 1 or nil) end
	end
end

-- an item on the cursor: the slots it fits light up (as on Blizzard's window)
function LG.UpdateCursor()
	local i
	for i = 1, getn(LG.slots) do
		local b = LG.slots[i]
		if CursorCanGoInSlot and CursorCanGoInSlot(b:GetID()) then b:LockHighlight() else b:UnlockHighlight() end
	end
end
