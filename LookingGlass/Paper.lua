--[[
    Looking Glass: what goes on the page. Ink lettering (no shadows, as on the other books), a
    heading with Folio's curled rule under it, a block of figures (a heading and rows: what a figure
    is on the left, the figure on the right, every other row on a faint band so the eye can follow
    it across), a picture in a copper ring for the page's header, and a bar.
--]]

local LG = LookingGlass
local F = Folio
local getn = table.getn
local mmax = math.max

-- lettering in ink: size, colour (LG.INK... ), font (Friz by default)
function LG.Ink(parent, size, color, font, layer)
	local fs = parent:CreateFontString(nil, layer or "OVERLAY")
	color = color or LG.INK
	F.Pen(fs, size or 13, color[1], color[2], color[3], font or LG.FONT)
	return fs
end

function LG.Paint(fs, color)
	fs:SetTextColor(color[1], color[2], color[3])
end

-- a heading: Morpheus, and the curled rule under it
function LG.Heading(parent, text, width, size)
	local h = CreateFrame("Frame", nil, parent)
	h:SetWidth(width or 300)
	h:SetHeight(24)
	h.text = LG.Ink(h, size or 18, LG.INK_TITLE, LG.TITLE_FONT)
	h.text:SetPoint("TOPLEFT", h, "TOPLEFT", 0, 0)
	h.text:SetJustifyH("LEFT")
	h.text:SetText(text or "")
	h.rule = F.Rule(h)
	h.rule:SetPoint("TOPLEFT", h, "TOPLEFT", -4, -19)
	h.rule:SetPoint("TOPRIGHT", h, "TOPRIGHT", 4, -19)
	return h
end

-- ------------------------------------------------------------
-- a block of figures
-- ------------------------------------------------------------

LG.ROWH = 17   -- 1.1.2: 16 with 12-point lettering

local function RowTip()
	if not this.tip then return end
	GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
	GameTooltip:SetText(this.label:GetText() or "", 1, 1, 1)
	GameTooltip:AddLine(this.tip, LG.GOLD[1], LG.GOLD[2], LG.GOLD[3], 1)
	GameTooltip:Show()
end
LG.RowTip = RowTip

local function Row(parent, width)
	local r = CreateFrame("Button", nil, parent)
	r:SetHeight(LG.ROWH)
	r:SetWidth(width)
	r.band = r:CreateTexture(nil, "BACKGROUND")
	r.band:SetTexture(LG.INK[1], LG.INK[2], LG.INK[3], 0.06)
	r.band:SetAllPoints(r)
	r.label = LG.Ink(r, 13, LG.INK_LABEL)
	r.label:SetPoint("LEFT", r, "LEFT", 4, 0)
	r.label:SetJustifyH("LEFT")
	r.value = LG.Ink(r, 13, LG.INK)
	r.value:SetPoint("RIGHT", r, "RIGHT", -4, 0)
	r.value:SetJustifyH("RIGHT")
	r:SetScript("OnEnter", RowTip)
	r:SetScript("OnLeave", function() GameTooltip:Hide() end)
	return r
end

--[[ LG.Block(parent, title, width): a heading and rows under it.
     b:Set(items): items = { { label, value, tip, color }, ... } (color: LG.GREEN, LG.RED or nil)
     b:Height(): how tall it is with its rows. ]]
function LG.Block(parent, title, width)
	local b = CreateFrame("Frame", nil, parent)
	width = width or 344
	b:SetWidth(width)
	b:SetHeight(26)
	b.head = LG.Heading(b, title, width)
	b.head:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
	b.rows = {}
	b.n = 0
	function b:Set(items)
		local i
		for i = 1, mmax(getn(items), getn(self.rows)) do
			local it = items[i]
			local r = self.rows[i]
			if it and not r then
				r = Row(self, width)
				r:SetPoint("TOPLEFT", self, "TOPLEFT", 0, -28 - (i - 1) * LG.ROWH)
				self.rows[i] = r
			end
			if r then
				if it then
					r.label:SetText(it[1])
					r.value:SetText(it[2] or "")
					LG.Paint(r.value, it[4] or LG.INK)
					r.tip = it[3]
					if math.mod(i, 2) == 0 then r.band:Show() else r.band:Hide() end
					r:Show()
				else
					r:Hide()
				end
			end
		end
		self.n = getn(items)
		self:SetHeight(28 + self.n * LG.ROWH)
	end
	function b:Title(text) self.head.text:SetText(text or "") end
	return b
end

-- ------------------------------------------------------------
-- a picture in a copper ring (the header's): a class's picture, a unit's face, a badge
-- ------------------------------------------------------------

local crests = 0
function LG.Crest(parent, size)
	crests = crests + 1
	local c = CreateFrame("Frame", nil, parent)
	size = size or 54
	c:SetWidth(size)
	c:SetHeight(size)
	c.disc = c:CreateTexture(nil, "BACKGROUND")
	c.disc:SetTexture(F.TEX .. "disc")
	c.disc:SetAllPoints(c)
	c.pic = c:CreateTexture("LookingGlassCrest" .. crests, "ARTWORK")
	c.pic:SetPoint("CENTER", c, "CENTER", 0, 0)
	c.ring = c:CreateTexture(nil, "OVERLAY")
	c.ring:SetTexture(F.TEX .. "prof-parts")
	c.ring:SetTexCoord(111 / 256, 185 / 256, 19 / 128, 93 / 128)
	c.ring:SetWidth(size * 1.24)
	c.ring:SetHeight(size * 1.24)
	c.ring:SetPoint("CENTER", c, "CENTER", 0, 0)
	-- a round picture made for a ring (Folio's class pictures)
	function c:Art(path)
		self.pic:SetWidth(size)
		self.pic:SetHeight(size)
		self.pic:SetTexture(path)
		self.pic:SetTexCoord(0, 1, 0, 1)
	end
	-- a unit's face, round (as the game draws portraits)
	function c:Face(unit)
		self.pic:SetWidth(size * 0.86)
		self.pic:SetHeight(size * 0.86)
		if SetPortraitTexture then SetPortraitTexture(self.pic, unit) end
		self.pic:SetTexCoord(0, 1, 0, 1)
	end
	-- a badge or an emblem, smaller on the dark disc
	function c:Badge(path, coords)
		self.pic:SetWidth(size * 0.74)
		self.pic:SetHeight(size * 0.74)
		self.pic:SetTexture(path)
		if coords then self.pic:SetTexCoord(coords[1], coords[2], coords[3], coords[4]) else self.pic:SetTexCoord(0, 1, 0, 1) end
	end
	return c
end

-- the header of a page: the crest, a name in Morpheus, and two small lines under it
function LG.Header(parent)
	local h = CreateFrame("Frame", nil, parent)
	h:SetWidth(LG.CW)
	h:SetHeight(62)
	h.crest = LG.Crest(h, 54)
	h.crest:SetPoint("TOPLEFT", h, "TOPLEFT", 4, -2)
	h.name = LG.Ink(h, 28, LG.INK_TITLE, LG.TITLE_FONT)
	h.name:SetPoint("TOPLEFT", h, "TOPLEFT", 74, -2)
	h.name:SetJustifyH("LEFT")
	h.info = LG.Ink(h, 14, LG.INK_META)
	h.info:SetPoint("TOPLEFT", h, "TOPLEFT", 75, -34)
	h.info:SetJustifyH("LEFT")
	h.more = LG.Ink(h, 13, LG.GREEN)
	h.more:SetPoint("TOPLEFT", h, "TOPLEFT", 75, -51)
	h.more:SetJustifyH("LEFT")
	h.rule = F.Rule(h)
	h.rule:SetPoint("TOPLEFT", h, "TOPLEFT", -6, -68)
	h.rule:SetPoint("TOPRIGHT", h, "TOPRIGHT", 6, -68)
	return h
end

-- a bar in Folio's copper frame; text in it ("Health 980 / 980")
function LG.Bar(parent, width)
	local b = F.Bar(parent, width or 250, 14)
	b.text:SetFont(LG.FONT, 11, "OUTLINE")
	return b
end

-- ------------------------------------------------------------
-- the pages: one at a time on the parchment
-- ------------------------------------------------------------

LG.pages = {}
local PAGES = { "char", "pet", "honor" }
local i
for i = 1, getn(PAGES) do
	local p = CreateFrame("Frame", nil, LG.content)
	p:SetAllPoints(LG.content)
	p:Hide()
	LG.pages[PAGES[i]] = p
end
